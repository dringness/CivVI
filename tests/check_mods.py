#!/usr/bin/env python3
"""Check our own mods without the game. Needs only Python 3.

    python3 tests/check_mods.py                     every mod in drafts/ and mods/
    python3 tests/check_mods.py drafts/SharperAI    one mod

Two options also run a mod's SQL against your own copy of the game's databases.
The files are opened read-only and all changes stay in memory. docs/testing.md
says where to find them. Never commit them.

    --gameplay PATH/DebugGameplay.sqlite
    --config PATH/DebugConfiguration.sqlite

Passing here does not mean that a mod works in the game.
"""
import argparse
import os
import pathlib
import sqlite3
import sys
import xml.etree.ElementTree as ET

ROOT = pathlib.Path(__file__).resolve().parent.parent


def texts(node, tag):
    return [(f.text or "").strip() for f in node.iter(tag)] if node is not None else []


def run_sql(database, files):
    """Run the files on an in-memory copy. Returns (rows changed, new broken links)."""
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
    return db.total_changes - changes, broken() - before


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

    for section, database, label in (
        ("FrontEndActions", options.config, "config"),
        ("InGameActions", options.gameplay, "gameplay"),
    ):
        actions = mod.find(section)
        used = texts(actions, "File")
        for name in sorted(set(used) - listed):
            problems.append("used in %s but not listed under Files: %s" % (section, name))
        sql = [folder / n for n in used if n.endswith(".sql") and n in present]
        if not sql:
            continue
        if not database:
            notes.append("%s SQL not run (no --%s)" % (label, label))
            continue
        try:
            rows, broken = run_sql(database, sql)
            notes.append("%s SQL ran, %d row changes" % (label, rows))
            if broken > 0:
                problems.append("%s SQL adds %d broken links" % (label, broken))
            if rows == 0:
                problems.append("%s SQL changed nothing" % label)
        except (sqlite3.Error, OSError) as error:
            problems.append("%s SQL failed: %s" % (label, error))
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
