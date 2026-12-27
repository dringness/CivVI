# Next steps

Last updated: 2026-12-27. Work from the top. When you finish a step, remove it here and update [status.md](status.md) in the same pull request.

**Where things stand:** the installer, four plans and three draft mods are written. Nothing in this repository has been loaded in Civilization VI, because no Mac with the game installed was available. The first game session is the biggest unknown, so add no new mechanics before it.

## Steps that don't need the game

An agent can do steps 1, 2 and 4 with this repository, Python 3, Lua and an internet connection.

| Order | Step | Done when |
| --- | --- | --- |
| 1 | **Build the Two Player Preset.** Turn the two files in [its plan](plans/two-player-preset.md) into `drafts/TwoPlayerPreset/`. Its first version keeps the plan's settings, because the capital question below is still open. | `python3 tests/check_mods.py` passes and the draft is listed in `drafts/README.md` |
| 2 | **Check the pinned mods for updates.** See whether Better Balanced Game has released the barbarian fix ([pull request 690](https://github.com/CivilizationVIBetterBalancedGame/BetterBalancedGame/pull/690)). If so, propose the new version. README.md, "For maintainers", explains how to change a pin. | `docs/mods.md` says what you found |
| 3 | **Repository owner: require the automatic checks.** They run on every pull request, but GitHub still allows a merge when they fail. Under Settings > Rules > Rulesets, add a rule for `main` that requires a pull request and the checks `Installer tests` and `Mod checks`. | GitHub blocks merging a pull request whose checks fail |
| 4 | **Rebuild the map test.** Write a stand-in for the game's map functions, so that a changed Rivals script can be checked without the game. The two sides are no longer mirrored, so measure the finished maps against the plan's [fairness limits](plans/map-1v1.md#fairness). Use made-up terrain and resource rules, not the game's files. The [map plan](plans/map-1v1.md#tests-so-far) lists what to check. | A test in `tests/` generates maps from many seeds, finds no broken map, gets the same map from the same seed, and reports any that miss a fairness limit |
| 5 | **Players: answer the open questions** in [status.md](status.md#open-questions). | Each answer is under "Decided" |

## Steps that need a Mac with the game

Do these in order. [Testing](testing.md) has the instructions.

| Order | Step | Players | Done when |
| --- | --- | --- | --- |
| 6 | **[First game session](testing.md#first-game-session).** Install the package and confirm that the game loads it. | 1 | We know which `Mods` folder the game reads, and one game with the four chosen mods has been saved and reloaded |
| 7 | **First online game** with the four chosen mods and no drafts, following [Play it online](testing.md#3-play-it-online-with-two-people). | 2 | 20 turns, a save, a reload and a rejoin with no desync |
| 8 | **Try each draft alone, solo.** Suggested order: TwoPlayerPreset, SharperAI, Rivals1v1, WarfareEconomyDraft. Each plan has its own test list. | 1 | The result is recorded in `drafts/README.md` |
| 9 | **Try each draft that passed, online,** one at a time. | 2 | It passes level 3 in testing.md |
| 10 | **Release it.** Move the draft to `mods/`, raise `VERSION`, run `tests/run.sh --real`, and both run the install line again. | 2 | Both Macs show the same match code |

If step 6 or 7 fails, fix that before anything else. After step 10, look at the [future additions](mods.md#future-additions-to-test) and pack 2 of the [warfare plan](plans/warfare-economy.md).
