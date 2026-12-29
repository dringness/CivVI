#!/usr/bin/env python3
"""Check our own mods without the game. Needs only Python 3.

    python3 tests/check_mods.py                     every mod in drafts/ and mods/
    python3 tests/check_mods.py drafts/SharperAI    one mod

Two options also run a mod's SQL against your own copy of the game's databases.
The files are opened read-only and all changes stay in memory. AGENTS.md
says where to find them. Never commit them.

    --gameplay PATH/DebugGameplay.sqlite
    --config PATH/DebugConfiguration.sqlite

Passing here does not mean that a mod works in the game.
"""
import argparse
import itertools
import os
import pathlib
import re
import sqlite3
import sys
import xml.etree.ElementTree as ET

ROOT = pathlib.Path(__file__).resolve().parent.parent


def texts(node, tag):
    return [(f.text or "").strip() for f in node.iter(tag)] if node is not None else []


def quoted_numbers(sql):
    """Yield (line number, line) where a number is written as text, such as '1'.

    The lobby reads such a value back as a number, finds no matching choice and
    refuses to create a game.
    """
    for number, line in enumerate(sql.splitlines(), 1):
        if re.search(r"'\s*-?\d+\s*'", line.split("--")[0]):
            yield number, line.strip()


# These two work in the game with Permanent 0: nothing they do has a condition.
WORKS_WITH_0 = {"ABILITY_CIVVI_COMMANDER_STRENGTH", "ABILITY_CIVVI_WIN_BARBARIANS"}


def dead_abilities(sql):
    """Yield (line number, ability) for abilities that are handed out (Inactive 1) with Permanent 0.

    Every such ability in the game with a condition on its strength has Permanent 1, and so do ours that work. AGENTS.md says more.
    """
    for number, line in enumerate(sql.splitlines(), 1):
        for ability in re.findall(r"\('(ABILITY_\w+)'(?:, *'\w*')*, *1, *0\)", line.split("--")[0]):
            if ability not in WORKS_WITH_0:
                yield number, ability


def load_orders(mod, actions):
    """Yield (label, files) for each combination of setup options that load different files.

    Actions tied to different values of one option never load in the same game.
    """
    needs = {}
    for criteria in mod.findall("ActionCriteria/Criteria"):
        needs[criteria.get("id")] = [
            (match.findtext("ConfigurationId", "").strip(), match.findtext("Value", "").strip())
            for match in criteria.iter("ConfigurationValueMatches")
        ]
    steps = [
        ([need for name in texts(action, "Criteria") for need in needs.get(name, [])], texts(action, "File"))
        for action in (actions if actions is not None else [])
    ]
    values = {}
    for step, _ in steps:
        for option, value in step:
            values.setdefault(option, set()).add(value)
    choices = [[(option, v) for v in sorted(found)] for option, found in sorted(values.items()) if len(found) > 1]
    for chosen in itertools.product(*choices):
        setup = dict(chosen)
        files = [n for step, names in steps if all(setup.get(o, v) == v for o, v in step) for n in names]
        yield ", ".join("%s=%s" % pair for pair in chosen), files


# The owner's exceptions, in Data/UniqueSupply.sql: these units differ from the unit they replace on purpose.
EXCEPTIONS = {
    ("UNIT_KHMER_DOMREY", "CLASS_CIVVI_SUPPLY_TANK"),
    ("UNIT_NORWEGIAN_LONGSHIP", "CLASS_CIVVI_SUPPLY_LONGSHIP"),
    ("UNIT_NORWEGIAN_LONGSHIP", "CLASS_CIVVI_SUPPLY_BOAT"),
}


def unlike_their_base(db):
    """Yield (unit, class) where a unique unit and the unit it replaces do not share one of our classes."""
    tags = lambda unit: {t for t, in db.execute("SELECT Tag FROM TypeTags WHERE Type = ? AND Tag LIKE 'CLASS_CIVVI_%'", (unit,))}
    for unique, base in db.execute("SELECT CivUniqueUnitType, ReplacesUnitType FROM UnitReplaces").fetchall():
        for tag in sorted(tags(unique) ^ tags(base)):
            if (unique, tag) not in EXCEPTIONS:
                yield unique, tag


def run_sql(database, files):
    """Run the files on an in-memory copy. Returns (rows changed, new broken links, unique units our rules missed)."""
    source = sqlite3.connect(pathlib.Path(database).resolve().as_uri() + "?mode=ro", uri=True)
    db = sqlite3.connect(":memory:")
    source.backup(db)
    source.close()
    # Some tables call the game's own hash function when rows are added.
    db.create_function("Make_Hash", 1, lambda s: hash(s) & 0x7FFFFFFF)
    broken = lambda: len(db.execute("PRAGMA foreign_key_check").fetchall())
    before, changes = broken(), db.total_changes
    for path in files:
        db.executescript(path.read_text(encoding="utf-8"))
    rows, links = db.total_changes - changes, broken() - before
    has_units = db.execute("SELECT 1 FROM sqlite_master WHERE name = 'UnitReplaces'").fetchone()
    return rows, links, list(unlike_their_base(db)) if has_units else []


def check(folder, options):
    problems, notes = [], []
    infos = list(folder.glob("*.modinfo"))
    if len(infos) != 1:
        return ["expected one .modinfo file, found %d" % len(infos)], notes, None
    try:
        mod = ET.parse(infos[0]).getroot()
    except ET.ParseError as error:
        return ["%s: %s" % (infos[0].name, error)], notes, None

    # os.walk gives the names as stored, so upper and lower case are compared exactly.
    present = {
        pathlib.Path(base, name).relative_to(folder).as_posix()
        for base, _, names in os.walk(folder) for name in names if name != ".DS_Store"
    }
    listed = set(texts(mod.find("Files"), "File"))
    for name in sorted(listed - present):
        problems.append("listed under Files but missing: " + name)
    for name in sorted(present - listed):
        if not name.endswith((".modinfo", ".md")):
            problems.append("not listed under Files: " + name)
    for name in sorted(n for n in present if not n.isascii()):
        problems.append("file name is not plain ASCII: " + name)
    for name in sorted(n for n in present if n.endswith(".xml")):
        try:
            ET.parse(folder / name)
        except ET.ParseError as error:
            problems.append("%s: %s" % (name, error))

    for name in sorted(n for n in present if n.endswith(".sql")):
        for number, ability in dead_abilities((folder / name).read_text(encoding="utf-8")):
            problems.append("%s line %d: %s needs Permanent 1" % (name, number, ability))

    for section, database, label in (
        ("FrontEndActions", options.config, "config"),
        ("InGameActions", options.gameplay, "gameplay"),
    ):
        actions = mod.find(section)
        used = texts(actions, "File")
        for name in sorted(set(used) - listed):
            problems.append("used in %s but not listed under Files: %s" % (section, name))
        if section == "FrontEndActions":
            for name in sorted(n for n in set(used) if n.endswith(".sql") and n in present):
                for number, line in quoted_numbers((folder / name).read_text(encoding="utf-8")):
                    problems.append("%s line %d: quoted number in a lobby option: %s" % (name, number, line))
        if not any(n.endswith(".sql") and n in present for n in used):
            continue
        if not database:
            notes.append("%s SQL not run (no --%s)" % (label, label))
            continue
        for setup, names in load_orders(mod, actions):
            title = "%s SQL%s" % (label, " with " + setup if setup else "")
            try:
                rows, broken, missed = run_sql(database, [folder / n for n in names if n.endswith(".sql") and n in present])
                notes.append("%s ran, %d row changes" % (title, rows))
                if broken > 0:
                    problems.append("%s adds %d broken links" % (title, broken))
                for unit, tag in missed:
                    problems.append("%s: %s and the unit it replaces differ in %s" % (title, unit, tag))
                if rows == 0:
                    problems.append("%s changed nothing" % title)
            except (sqlite3.Error, OSError) as error:
                problems.append("%s failed: %s" % (title, error))
    return problems, notes, mod.get("id", "").lower()


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("mods", nargs="*", type=pathlib.Path)
    parser.add_argument("--gameplay")
    parser.add_argument("--config")
    options = parser.parse_args()
    folders = options.mods or sorted(
        p for top in ("drafts", "mods") for p in (ROOT / top).glob("*") if p.is_dir()
    )
    failed, ids = False, {}
    for folder in folders:
        problems, notes, mod_id = check(folder, options)
        if mod_id is not None:
            if not mod_id:
                problems.append("the mod has no id")
            elif mod_id in ids:
                problems.append("same mod id as " + ids[mod_id])
            ids[mod_id] = folder.name
        print("%-4s %s%s" % ("FAIL" if problems else "ok", folder.name, " (%s)" % "; ".join(notes) if notes else ""))
        for problem in problems:
            print("     - " + problem)
        failed = failed or bool(problems)
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
