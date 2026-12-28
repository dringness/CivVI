# Warfare and Economy, draft mod

Untested draft. Nobody has loaded it in the game. Only Supply Lines, Field Medics, Pillage for Health or Gold and Medics Share Damage are chosen so far. Keep it out of `mods/`, because the installer copies everything there.

Each mechanic has its own on/off option in game setup. All are on by default except Medics Share Damage. To remove one for good, delete its `UpdateDatabase` block, its `File` line and its file in `Data/`, then its row in `Config/Options.sql`.

| Option | File | Change |
| --- | --- | --- |
| Airlift with Advanced Flight | `Data/Airlift.sql` | Airlift asks for Advanced Flight. Airports are still needed. |
| Radar | `Data/Radar.sql` | +2 sight for major warships, carriers and anti-air units with Radio. Carriers and Missile Cruisers detect submarines. |
| Early Corps and Armies | `Data/Merging.sql` | Corps at Exploration, armies at Scorched Earth. |
| Supply Lines | `Data/SupplyLines.sql` | Human land units heal 5 less a turn in enemy territory. Computer players are exempt. |
| Commerce Raiding | `Data/CommerceRaiding.sql` | +3 Gold on foreign routes, +50% plunder for naval raiders and light cavalry. |
| Pontoon Bridges | `Data/Bridges.sql` | Military Engineers build bridges on coast and lake tiles, also outside borders. Land units nearby pay no extra movement to embark or disembark. No bridge model yet. |
| Field Medics | `Data/Medics.sql`, `Text/Medics.xml` | Medics at Military Training. Resting units heal 5 more a turn next to one, 10 more on its tile, and 10 on top from Military Science. |
| Medics Share Damage | `Scripts/MedicDamage.lua` | Off by default. A Medic loses as much health in combat as the unit it shares a tile with. The only gameplay script in the draft. |
| Pillage for Health or Gold | `Data/Pillage.sql` | Pillaged tiles give health or gold only. Districts are unchanged. |

## Checked outside the game

- All files parse, and the file list matches the folder.
- The setup options load into a copy of a real setup database.
- All 255 combinations of the eight data switches load into a copy of a real Rise and Fall game database.
- All eight data files load after Better Balanced Game 7.5.1's core SQL on that copy. 225 of its 4,563 statements failed, as some expect Gathering Storm or other content.
- The damage-sharing script passes a stand-in test outside the game, including repeat fights, healing between fights and deaths.

## Check in the game

1. The nine options appear in game setup, and turning one off removes its effect. In a lobby, both players see the host's choice.
2. Airlift works before Rapid Deployment. If it does not, the rule is in the game's code and needs a script. The in-game help still names Rapid Deployment.
3. A human land unit heals 0 in enemy territory, never loses health, and still heals with a Medic.
4. With Supply Lines on, one player drops out so the computer takes the seat, then rejoins. Check for a desync, because the rule depends on who is human.
5. Radar adds 2 sight only after Radio. Note whether aircraft on a tile become visible.
6. The 50% plunder bonus: note whether it also applies to pillaging tiles.
7. Bridges: run the six checks in the "Pontoon bridges" section of the plan.
8. Medics: a resting unit in enemy territory heals 5 next to a Medic and 10 on its tile with Supply Lines on. Two Medics do not add up. Rams and siege towers can still be built once Medics unlock.
9. An AI attack on a walled city in the Classical or Medieval Era: count Medics against rams and siege towers.
10. Pillage a pasture (health) and a quarry (gold), and note the amounts.
11. Medics Share Damage, tested last: the Medic loses the same health as its unit when attacking and defending, dies at 0, and is handled when its unit advances or dies. Then save, reload and rejoin, and check for a desync.
