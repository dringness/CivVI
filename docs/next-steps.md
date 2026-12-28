# Next steps

Last updated: 2026-12-28. Work from the top. When you finish a step, remove it here and update [status.md](status.md) in the same pull request.

**Where things stand:** the installer, four plans and six draft mods are written. Nothing in this repository has been loaded in Civilization VI, because no Mac with the game installed was available. The first game session is the biggest unknown, and every new mechanic adds to what it must settle. The players want no new scripts for now.

## Steps that don't need the game

An agent can do steps 1 and 2 with this repository, Python 3, Lua and an internet connection.

| Order | Step | Done when |
| --- | --- | --- |
| 1 | **Check the pinned mods for updates.** See whether Better Balanced Game has released the barbarian fix ([pull request 690](https://github.com/CivilizationVIBetterBalancedGame/BetterBalancedGame/pull/690)). If so, propose the new version. README.md, "For maintainers", explains how to change a pin. | `docs/mods.md` says what you found |
| 2 | **Rebuild the map test.** Write a stand-in for the game's map functions, so that a changed Rivals script can be checked without the game. The two sides are no longer mirrored, so measure the finished maps against the plan's [fairness limits](plans/map-1v1.md#fairness). Use made-up terrain and resource rules, not the game's files. The [map plan](plans/map-1v1.md#tests-so-far) lists what to check. | A test in `tests/` generates maps from many seeds, finds no broken map, gets the same map from the same seed, and reports any that miss a fairness limit |
| 3 | **Players: answer the open questions** in [status.md](status.md#open-questions). | Each answer is under "Decided" |

## Steps that need a Mac with the game

Do these in order. The [play test guide](play-test.md) is written for the players, and [testing](testing.md) has the technical details.

| Order | Step | Players | Done when |
| --- | --- | --- | --- |
| 4 | **[First game session](testing.md#first-game-session).** Install the package and confirm that the game loads it. | 1 | We know which `Mods` folder the game reads, and one game with the three chosen mods has been saved and reloaded |
| 5 | **Solo check of our own mods.** Follow the [play test guide](play-test.md#1-solo-check). It starts with the [Border War](play-test.md#test-the-rules-quickly-border-war) scenario. | 1 | The Game 1 mods and Border War load, their options appear, and a save loads |
| 6 | **[Game 1](play-test.md#4-game-1-the-core), online.** The map, food and wagons, medics, forts, weaker barbarians and unit changes. | 2 | 20 turns, a save, a reload and a rejoin with no desync, and the notes are in `drafts/README.md` |
| 7 | **[Game 2](play-test.md#5-game-2-caravans-and-the-commander), online.** War Caravans, the Commander and Sharper AI. Then try the [later options](play-test.md#6-later) one or two at a time. | 2 | The same, for each addition |
| 8 | **Mark it as tested.** Move the draft to `mods/`, raise `VERSION`, run `tests/run.sh --real`, and both run the install line again. | 2 | Both Macs show the same match code |

**Where this is heading:** one package that acts as a single switch. Once the options are proven in real games, merge the drafts into one mod and drop the separate options, so that players turn on one thing. Don't merge any yet, because the options are how we find out which rule caused a problem.

If step 4, 5 or 6 fails, fix that before anything else. After step 8, look at the [future additions](mods.md#future-additions-to-test) and pack 2 of the [warfare plan](plans/warfare-economy.md). Pack 2 needs scripts, so ask the players first.
