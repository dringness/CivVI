# Warfare and Economy, draft mod

Untested draft. Nobody has loaded it in the game, and the mechanics are not chosen yet. Keep it out of `mods/`, because the installer copies everything there.

Each mechanic has its own on/off option in game setup, on by default. To remove one for good, delete its `UpdateDatabase` block, its `File` line and its file in `Data/`, then its row in `Config/Options.sql`.

| Option | File | Change |
| --- | --- | --- |
| Airlift with Advanced Flight | `Data/Airlift.sql` | Airlift asks for Advanced Flight. Airports are still needed. |
| Radar | `Data/Radar.sql` | +2 sight for major warships, carriers and anti-air units with Radio. Carriers and Missile Cruisers detect submarines. |
| Early Corps and Armies | `Data/Merging.sql` | Corps at Exploration, armies at Scorched Earth. |
| Supply Lines | `Data/SupplyLines.sql` | Human land units heal 5 less a turn in enemy territory. Computer players are exempt. |
| Commerce Raiding | `Data/CommerceRaiding.sql` | +3 Gold on foreign routes, +50% plunder for naval raiders and light cavalry. |
| Pontoon Bridges | `Data/Bridges.sql` | Military Engineers build bridges on coast and lake tiles, also outside borders. Land units nearby pay no extra movement to embark or disembark. No bridge model yet. |

## Checked outside the game

- All files parse, and the file list matches the folder.
- The setup options load into a copy of a real setup database.
- All 63 combinations of switches load into a copy of a real Rise and Fall game database.
- All six load after Better Balanced Game 7.5.1's core SQL on that copy. 225 of its 4,563 statements failed, as some expect Gathering Storm or other content.

## Check in the game

1. The six options appear in game setup, and turning one off removes its effect. In a lobby, both players see the host's choice.
2. Airlift works before Rapid Deployment. If it does not, the rule is in the game's code and needs a script. The in-game help still names Rapid Deployment.
3. A human land unit heals 0 in enemy territory, never loses health, and still heals with a Medic.
4. With Supply Lines on, one player drops out so the computer takes the seat, then rejoins. Check for a desync, because the rule depends on who is human.
5. Radar adds 2 sight only after Radio. Note whether aircraft on a tile become visible.
6. The 50% plunder bonus: note whether it also applies to pillaging tiles.
7. Bridges: run the six checks in the "Pontoon bridges" section of the plan.
