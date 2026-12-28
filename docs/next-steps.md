# Next steps

Last updated: 2026-12-28. Work from the top. When you finish a step, remove it here and update [status.md](status.md) in the same pull request.

**Where things stand:** the installer, four plans and five draft mods are written. Nothing in this repository has been loaded in Civilization VI, because no Mac with the game installed was available. The first game session is the biggest unknown, and every new mechanic adds to what it must settle. The players want no new scripts for now.

## Steps that don't need the game

An agent can do steps 1 and 2 with this repository, Python 3, Lua and an internet connection.

| Order | Step | Done when |
| --- | --- | --- |
| 1 | **Check the pinned mods for updates.** See whether Better Balanced Game has released the barbarian fix ([pull request 690](https://github.com/CivilizationVIBetterBalancedGame/BetterBalancedGame/pull/690)). If so, propose the new version. README.md, "For maintainers", explains how to change a pin. | `docs/mods.md` says what you found |
| 2 | **Rebuild the map test.** Write a stand-in for the game's map functions, so that a changed Rivals script can be checked without the game. The two sides are no longer mirrored, so measure the finished maps against the plan's [fairness limits](plans/map-1v1.md#fairness). Use made-up terrain and resource rules, not the game's files. The [map plan](plans/map-1v1.md#tests-so-far) lists what to check. | A test in `tests/` generates maps from many seeds, finds no broken map, gets the same map from the same seed, and reports any that miss a fairness limit |
| 3 | **Players: answer the open questions** in [status.md](status.md#open-questions). | Each answer is under "Decided" |

## Steps that need a Mac with the game

Do these in order. [Testing](testing.md) has the instructions.

| Order | Step | Players | Done when |
| --- | --- | --- | --- |
| 4 | **[First game session](testing.md#first-game-session).** Install the package and confirm that the game loads it. | 1 | We know which `Mods` folder the game reads, and one game with the three chosen mods has been saved and reloaded |
| 5 | **First online game** with the three chosen mods and no drafts, following [Play it online](testing.md#3-play-it-online-with-two-people). | 2 | 20 turns, a save, a reload and a rejoin with no desync |
| 6 | **Try each draft alone, solo.** Suggested order: TwoPlayerPreset, PolicyCardValues, SharperAI, Rivals1v1, WarfareEconomyDraft. In the last one, test Caravans Haul Ore before War Caravans, and turn on Medics Share Damage last, because it is the only gameplay script. The test lists are in the plans, and in the drafts' READMEs for PolicyCardValues and [WarfareEconomyDraft](../drafts/WarfareEconomyDraft/README.md#check-in-the-game). | 1 | The result is recorded in `drafts/README.md` |
| 7 | **Try each draft that passed, online,** one at a time. | 2 | It passes level 3 in testing.md |
| 8 | **Release it.** Move the draft to `mods/`, raise `VERSION`, run `tests/run.sh --real`, and both run the install line again. | 2 | Both Macs show the same match code |

If step 4 or 5 fails, fix that before anything else. After step 8, look at the [future additions](mods.md#future-additions-to-test) and pack 2 of the [warfare plan](plans/warfare-economy.md). Pack 2 needs scripts, so ask the players first.
