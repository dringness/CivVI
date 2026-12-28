# Warfare and Economy, draft mod

Untested draft. Nobody has loaded it in the game. The players still have to choose whether to keep Airlift, Radar, Early Corps and Armies, Commerce Raiding and Pontoon Bridges. They asked for the rest. Keep it out of `mods/`, because the installer copies everything there.

Each mechanic has its own on/off option in game setup. All are on by default except Medics Share Damage. To remove one for good, delete its `UpdateDatabase` block, its `File` line and its file in `Data/`, then its row in `Config/Options.sql`.

| Option | File | Change |
| --- | --- | --- |
| Airlift with Advanced Flight | `Data/Airlift.sql` | Airlift asks for Advanced Flight. Airports are still needed. |
| Radar | `Data/Radar.sql` | +2 sight for major warships, carriers and anti-air units with Radio. Carriers and Missile Cruisers detect submarines. |
| Early Corps and Armies | `Data/Merging.sql` | Corps at Exploration, armies at Scorched Earth. |
| Supply Lines | `Data/SupplyLines.sql` | Human land units heal 5 less a turn in enemy territory. Computer players are exempt. |
| Commerce Raiding | `Data/CommerceRaiding.sql` | +3 Gold on foreign routes, +50% plunder for naval raiders and light cavalry. |
| War Caravans | `Data/WarCaravans.sql` | Routes into a distant city (10+ tiles from the capital) pay production to both ends. Other cities than the capital lose 15% production from the Classical Era at 5 population (humans only). Half-cost traders, 3 extra routes, bigger plunder. |
| Caravans Haul Ore | `Data/CaravanOre.sql`, `Data/CaravanOreRates.sql` | Distant mines fill the stockpile only while a trader built in the capital is within 3 tiles of their city. Traders cannot move to another city. Humans only, except that every mine gives 2 a turn for all players. |
| Early Forts and Engineers | `Data/Forts.sql` | Armory (110), Military Engineer (120, needs an Armory) and Fort all at Engineering. Airstrips stay at Flight. Both can stand outside borders. |
| Stronger Flanking | `Data/Flanking.sql` | 3 strength per friendly unit next to the target, up from 2. |
| Sharp-eyed Scouts | `Data/Scouts.sql` | Scouts see 3 tiles, up from 2. Better Balanced Game already gives later recon units more sight. |
| Cheap Spearmen | `Data/Spearmen.sql` | Spearmen and Hoplites cost 50, down from 65. They also get Better Balanced Game's early -5 against cities. |
| Cavalry Raids | `Data/Cavalry.sql` | Mounted units get -5 when attacking cities, encampments and units in forts. Tanks and helicopters are exempt. |
| Siege Breaks Forts | `Data/SiegeForts.sql` | Siege units hit units in forts at full strength, without their usual -17 against units. |
| Pontoon Bridges | `Data/Bridges.sql` | Military Engineers build bridges on coast and lake tiles, also outside borders. Land units nearby pay no extra movement to embark or disembark. No bridge model yet. |
| Field Medics | `Data/Medics.sql`, `Text/Medics.xml` | Medics at Military Training. Resting units heal 5 more a turn next to one, 10 more on its tile, and 10 on top from Military Science. |
| Medics Share Damage | `Scripts/MedicDamage.lua` | Off by default. A Medic loses as much health in combat as the unit it shares a tile with. The only gameplay script in the draft. |
| Pillage for Health or Gold | `Data/Pillage.sql` | Pillaged tiles give health or gold only. Districts are unchanged. |

## Checked outside the game

- All files parse, and the file list matches the folder.
- The setup options load into a copy of a real setup database.
- The sixteen data switches load into a copy of a real Rise and Fall game database: each alone, every pair in both orders, every three, all but one, and all together (834 cases).
- All data files load after Better Balanced Game 7.5.1's core SQL on that copy. 225 of its 4,563 statements failed, as some expect Gathering Storm or other content.
- The damage-sharing script passes a stand-in test outside the game, including repeat fights, healing between fights and deaths.

## Check in the game

1. The seventeen options appear in game setup, and turning one off removes its effect. In a lobby, both players see the host's choice.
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
12. Caravans Haul Ore, tested first of the caravan pair. Improve a mine in a city 10 or more tiles from the capital. Its income should be 0. Check coal or oil too: 0 there proves that `CaravanOreRates.sql` loaded. In `Database.log`, look for errors naming `Resource_Consumption`.
13. Build a Trader in the capital. Its unit panel should list Royal Caravan. Send it to the distant city. Income should become 6 a turn per mine while it is within 3 tiles, and 0 after it leaves. Two at once should still give 6. If nothing changes, the area effect does not reach cities. Plan B: a new modifier type that joins `COLLECTION_UNIT_NEAREST_OWNER_CITY` (used by goody huts) with `EFFECT_ATTACH_MODIFIER`.
14. Repeat with a Trader bought in the capital with gold, one built in another core city and one built in a distant city. Only the first should have a chance of Royal Caravan. Run a route between two distant cities: no ore.
15. Select an idle Trader: the button to move to another city should be gone. Check Great Admirals and other great people for a missing button. Let a route finish and confirm that the Trader is back in the capital.
16. Let an enemy plunder a Royal Caravan inside the 3 tiles. Income should fall to 0 by the next turn.
17. War Caravans: a route into the distant city pays both ends as in the option text. A route to a nearby city pays no bonus. If the distant city gets nothing, the `Domestic` argument does not work on that effect. Check a city with two kinds of resource, two deposits of one kind, and a pillaged mine.
18. Check that the 15% loss starts in the Classical Era at 5 population, skips the capital and skips computer players.
19. Check the extra routes at Foreign Trade, Medieval Faires and Colonialism, the Trader cost early and late, how long routes last on Online speed, and plunder with War Caravans and Commerce Raiding both on.
20. Repeat test 4 with both caravan options on, because they also depend on who is human.
21. Early Forts: with Engineering, a city with an Armory can train a Military Engineer, and a city with only a Barracks cannot. Build a fort outside your borders, on flat land and on a hill. Woods should be refused. Check Macedon and Mongolia, whose own Barracks and Stable must still lead to an Armory.
22. Watch whether computer players build early engineers, and where they put forts.
23. Siege Breaks Forts and Cavalry Raids, tested together: put a unit in a fort and hover a Catapult over it. The preview should show -17 for the defender. Hover a Horseman: it should show +5. Then check a unit on open ground and an attack made from inside a fort: neither line should appear. If they never appear, swap `REQUIREMENT_PLOT_IMPROVEMENT_TYPE_MATCHES` for the base game's `UNIT_IS_OCCUPYING_DEFENSE_IMPROVEMENT`, which its Garrison promotion uses.
24. Hover a Horseman over a city and an encampment: -5. Let a city shoot at it: no penalty. Before the Classical Era, a Heavy Chariot should show one -5, not two.
25. After Military Tradition, attack with two friendly units next to the target and note the flanking bonus. The in-game help may still say 2.
26. A Scout sees 3 tiles. A Spearman costs 50 and, before the Classical Era with Better Balanced Game, shows -5 against a city.
