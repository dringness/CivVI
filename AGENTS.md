# Instructions for coding agents

This file is for any coding agent. It assumes no earlier context.

## The project

We are building a Civilization VI overhaul for online games between exactly two human players, who install all of it from this GitHub repository in one step. The work has two parts:

1. **Our own mods, the heart of the package:** the Rivals map, new rules of war and trade, sharper computer players, a lobby preset and a test map. They are in `drafts/`. `README.md` introduces them.
2. **The foundation:** the best existing mods, where their authors allow it, installed unmodified.

## Start here

1. Read `docs/status.md`. It separates what is decided, and by whom, from what is open. Do not treat an open item as decided.
2. Read `docs/next-steps.md` and take the first step that nobody is working on. It marks the steps that don't need the game.
3. Read the plan or document that the step links to.

Everything you need is in this repository and the public pages it links to. If something is missing, add it here.

## Requirements

- **Target Gathering Storm.** Both players own Rise and Fall and Gathering Storm. Ownership of any other DLC is unconfirmed, so flag anything that needs it.
- **Build for Steam on macOS.** Both players use it.
- **Don't favor the player who is behind.** The players usually compete, and catch-up bonuses were rejected.
- **Keep both players identical.** Both must have the same mod files and versions. Never design a gameplay change that only one player installs.
- **Never put random or machine-dependent values into gameplay.** See "Avoiding desyncs" in `docs/modding-reference.md`.
- **Build toward ONE package.** The end goal is a single package that acts as one switch: on or off. The separate mods and the few options exist for play testing. Don't add an option per rule: the players want as few menu choices as possible. Merge the rest only once they are proven in the game, and not before the players ask.
- **Add no scripts for now.** The players want mechanics that work through the game's data alone, and no draft runs a gameplay script today. Ask them before writing any Lua that changes gameplay.
- **Keep installation simple.** One line installs the whole package, our own mods included. Everything should come through the installer, without the Steam Workshop. Don't add a step for the player, or a dependency they must install, without raising it first.
- **Don't damage a player's setup.** Tools must not delete or overwrite mods, saves or settings that this package did not create.

## Files

| Path | Contents |
| --- | --- |
| `README.md` | What we built, then install, update and uninstall steps for players, and notes for maintainers. Update "What we built" when a feature is added or changed |
| `install.sh` | The installer, for Steam on Mac only. It must work with the bash 3.2 that macOS includes |
| `mods.list` | Mods downloaded from their authors, each pinned to a commit and a fingerprint |
| `workshop.list` | Mods that players must subscribe to on Steam. Empty, and it should stay that way if possible |
| `mods/` | Our own mods that have passed testing, one folder each. It does not exist until we have one |
| `VERSION` | The package version |
| `tests/run.sh` | Installer tests, which use throwaway folders only |
| `tests/check_mods.py` | Checks our own mods without the game |
| `.github/workflows/checks.yml` | Runs both of those for every pull request, the installer tests on a Mac |
| `CONTRIBUTING.md` | Setup and workflow for the two contributors |
| `docs/status.md` | Decisions, what is built and open questions |
| `docs/next-steps.md` | The ordered to-do list |
| `docs/mods.md` | The chosen mods: versions, licenses, game settings, known problems and future additions |
| `licenses/` | Copies of the license and notice files of the mods the installer downloads, and of the guide's typeface |
| `docs/modding-reference.md` | How Civ VI mods work, where files live, how to avoid desyncs |
| `drafts/` | Our own mods that haven't passed testing in the game. The installer gives them to players, so every change here reaches players once it is on `main` |
| `docs/plans/` | Designs for our own mods, and pictures of the map. A plan is a proposal until `docs/status.md` says otherwise |
| `docs/testing.md` | How to test a mod, alone and online |
| `docs/play-test.md` | For the players: which mods and options to use in the first games |
| `docs/the-front.png` | The README's picture of the Rivals map, taken from the interactive guide |
| `docs/border-war-map.png` | Picture of the play test scenario's map, used by its README and the guide |
| `docs/cheat-sheet.md` | For the players: the new rules on one page. Update it whenever a rule or number changes |
| `docs/game-guide.html` | For the players: the same rules as one interactive page. Update it together with the cheat sheet |

After an install, players compare a short match code computed from all the mods in the package, plus any in `workshop.list`. Line endings affect the code, so leave `.gitattributes` as it is. Use plain ASCII file names in our own mods, because macOS `tar` can store accented names differently and change the code.

## Working rules

- Work on a branch and open a pull request. Don't push to `main` directly or force-push shared branches. The installer downloads `main`, so it must always work.
- Keep each change to one purpose. Another person and their agent are working in this repository too.
- The repository is public. Don't commit secrets, personal data, saves, logs, or files from the game or its DLC.
- Don't add third-party mod files without a license or permission that allows redistribution. A mod without one may only be downloaded from its author's own repository through `mods.list`, never from someone else's copy. Record the source, author, version and permission.
- Keep a mod's `id` the same forever once it is released. Raise the mod's `version`, and the package's `VERSION`, whenever mod files change.
- Run `python3 tests/check_mods.py` after changing a mod.
- Run `tests/run.sh` after changing the installer, on a Mac if you can. It uses temporary folders only and needs a working `python3`. Before publishing, run `tests/run.sh --real`, which also downloads the real mods.
- Report what you actually tested. Checking the XML and SQL is not the same as loading the game, and loading the game alone is not the same as a two-player online test.
- Update `docs/status.md` when your change settles or opens a question, and `docs/next-steps.md` when it finishes or adds a step.
