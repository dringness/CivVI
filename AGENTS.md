# Instructions for coding agents

This file is for any coding agent. It assumes no earlier context.

## The project

We are building a Civilization VI mod package for online games between exactly two human players. Players should be able to install all of it from this GitHub repository in one step. The work has three parts:

1. Package the best existing mods, where their authors allow it.
2. Tune them for two players.
3. Add a few new mods of our own.

Read `docs/status.md` before you start. It separates what is decided from what is open. Do not treat an open item as decided.

## Requirements

- **Target Gathering Storm.** Both players own Rise and Fall and Gathering Storm. Ownership of any other DLC is unconfirmed, so flag anything that needs it.
- **Put Steam on macOS first.** Both players use it. Windows support is useful but secondary.
- **Keep both players identical.** Both must have the same mod files and versions. Never design a gameplay change that only one player installs.
- **Never put random or machine-dependent values into gameplay.** See "Avoiding desyncs" in `docs/modding-reference.md`.
- **Keep installation simple.** Don't add a step for the player, or a dependency they must install, without raising it first.
- **Don't damage a player's setup.** Tools must not delete or overwrite mods, saves or settings that this package did not create.

## Files

The installer is written but not in the repository yet. If `install.sh` is missing, the rows marked with * describe files that are still to come.

| Path | Contents |
| --- | --- |
| `README.md` | Introduction, and install steps once the installer is added |
| `install.sh`, `install.ps1` * | The installer for Mac and Linux, and for Windows |
| `mods/` * | The package. Each folder in it is one mod, and the installer copies every one of them |
| `VERSION` * | The package version |
| `tests/run.sh` * | Installer tests, which use throwaway folders only |
| `CONTRIBUTING.md` | Setup and workflow for the two contributors |
| `docs/status.md` | Decisions, work in progress and open questions |
| `docs/mods.md` | The chosen mods: versions, licenses, game settings, known problems and future additions |
| `licenses/` | License and notice files of the mods we include |
| `docs/modding-reference.md` | How Civ VI mods work, where files live, how to avoid desyncs |
| `docs/testing.md` | How to test a mod, alone and online |

After an install, players compare a short match code computed from the installed mod files. `install.sh` and `install.ps1` must compute the same code, so change them together. Line endings affect the code, so leave `.gitattributes` as it is.

## Working rules

- Work on a branch and open a pull request. Don't push to `main` directly or force-push shared branches. The installer downloads `main`, so it must always work.
- Keep each change to one purpose. Another person and their agent are working in this repository too.
- The repository is public. Don't commit secrets, personal data, saves, logs, or files from the game or its DLC.
- Don't add third-party mod files without a license or permission that allows redistribution. Record the source, author, version and permission.
- Keep a mod's `id` the same forever once it is released. Raise the mod's `version`, and the package's `VERSION`, whenever mod files change.
- Run `tests/run.sh` after changing the installer. The Windows script is only covered when PowerShell (`pwsh`) is available.
- Report what you actually tested. Checking the XML and SQL is not the same as loading the game, and loading the game alone is not the same as a two-player online test.
- Update `docs/status.md` when your change settles or opens a question.
