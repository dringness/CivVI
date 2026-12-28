# Warfare and Economy, draft mod

Untested draft. Nobody has loaded it in the game. The players asked for most of these rules. They still have to judge Pontoon Bridges and the three Late Game rules by playing. Keep the mod out of `mods/` until it passes the levels in [docs/testing.md](../../docs/testing.md).

There are four on/off options in game setup, all on by default. No rule runs a gameplay script.

**To turn off a single rule for debugging,** delete its `UpdateDatabase` block in `WarfareEconomyDraft.modinfo`. Every player needs the same edited copy. Two rules have more than one block: Caravans Haul Ore (`CaravanOre` and `CaravanOreRates`) and Field Medics (data and text).

### Trade and Caravans

| Rule | File | Change |
| --- | --- | --- |
| War Caravans | `Data/WarCaravans.sql` | Routes into a distant city (10+ tiles from the capital) pay production to both ends. Other cities than the capital lose 15% production from the Classical Era at 5 population (humans only). Half-cost traders, 3 extra routes, 50% more plunder for all units. |
| Caravans Haul Ore | `Data/CaravanOre.sql`, `Data/CaravanOreRates.sql` | Distant mines fill the stockpile only while a trader built in the capital is within 3 tiles of their city. Traders cannot move to another city. Humans only, except that every mine gives 2 a turn for all players. |
| Pillage for Health or Gold | `Data/Pillage.sql` | Pillaged tiles give health or gold only. Districts are unchanged. |
| Commerce Raiding | `Data/CommerceRaiding.sql` | Naval raiders and light cavalry plunder another 50% more, 100% in total. |

### Army Logistics

| Rule | File | Change |
| --- | --- | --- |
| Food Supply | `Data/FoodSupply.sql`, `Data/FoodSupplyIcons.xml`, `ArtDefs/Units.artdef` | From the Classical Era, human land units in enemy or neutral territory lose their free healing and get -5, unless a Farm or a Supply Wagon is on their tile or next to it. Recon units and units at sea never go hungry. Adds the Supply Wagon (The Wheel, 80 production, 1 population, civilian, can be captured). Computer players are exempt. |
| Field Medics | `Data/Medics.sql`, `Text/Medics.xml` | Medics at Military Training. Resting units heal 5 more a turn next to one, 10 more on its tile, and 10 on top from Military Science. An enemy can capture a Medic or Supply Convoy that stands without a combat unit. |
| Early Forts and Engineers | `Data/Forts.sql` | Armory (110), Military Engineer (120, needs an Armory) and Fort all at Engineering. Airstrips stay at Flight. Both can stand outside borders. |
| Commander | `Data/Commander.sql`, `Data/CommanderIcons.xml`, `ArtDefs/Units.artdef` | A trained leader (Armory, about 250 production in the Classical Era). Fights like the light cavalry of its era, gives land units within 2 tiles +3, and recruits infantry once per era at a barbarian camp. |
| Pontoon Bridges | `Data/Bridges.sql` | Military Engineers build bridges on coast and lake tiles, also outside borders. Land units nearby pay no extra movement to embark or disembark. No bridge model yet. |

### Combat

| Rule | File | Change |
| --- | --- | --- |
| Stronger Flanking | `Data/Flanking.sql` | 3 strength per friendly unit next to the target, up from 2. |
| Sharp-eyed Scouts | `Data/Scouts.sql` | Scouts see 3 tiles, up from 2. Better Balanced Game already gives later recon units more sight. |
| Cheap Spearmen | `Data/Spearmen.sql` | Spearmen and Hoplites cost 50, down from 65. They also get Better Balanced Game's early -5 against cities. |
| Cavalry Raids | `Data/Cavalry.sql` | Mounted units get -5 when attacking cities, encampments and units in forts. Tanks and helicopters are exempt. |
| Siege Breaks Forts | `Data/SiegeForts.sql` | Siege units hit units in forts at full strength, without their usual -17 against units. |
| Weaker Barbarians | `Data/Barbarians.sql` | All units, also those of computer players and city-states, fight barbarians at +5, and recon units at +10. Barbarians learn a technology only when every major civilization knows it, up from half of them. |

### Late Game

| Rule | File | Change |
| --- | --- | --- |
| Airlift with Advanced Flight | `Data/Airlift.sql` | Airlift asks for Advanced Flight. Airports are still needed. |
| Radar | `Data/Radar.sql` | +2 sight for major warships, carriers and anti-air units with Radio. Carriers and Missile Cruisers detect submarines. |
| Early Corps and Armies | `Data/Merging.sql` | Corps at Exploration, armies at Scorched Earth. |

### Parked: Field Siege Works

`Data/SiegeWorks.sql` and `Data/SiegeWorksIcons.xml` stay in the folder, and nothing loads them. In that rule, Military Engineers build one Battering Ram and one Siege Tower from Woods outside their own territory, one charge each. To try it, copy the two Commander blocks in the `.modinfo` (`UpdateDatabase` and `UpdateIcons`) and give the copies new ids and these file names.

## Checked outside the game

- All files parse, and the file list matches the folder.
- The setup options load into a copy of a real setup database.
- The nineteen rules, parked one included, load into a copy of a real Rise and Fall game database: each alone, every pair in both orders, every three, all but one, and all together (1,351 cases).
- The four options load on that database in all 15 combinations, in the order the `.modinfo` gives.
- All data files load after Better Balanced Game 7.5.1's core SQL on that copy. 225 of its 4,563 statements failed, as some expect Gathering Storm or other content.

## Check in the game

1. The four options appear in game setup, and turning one off removes its effect. In a lobby, both players see the host's choice.
2. Airlift works before Rapid Deployment. If it does not, the rule is in the game's code and needs a script. The in-game help still names Rapid Deployment.
3. Food Supply: in the Classical Era, a human land unit in unowned land, and one deep in enemy territory, show Hungry, heal 0 and get -5 in the combat preview. They lose Hungry on or next to a Farm, next to a Supply Wagon, and in your own land. A Scout and an embarked unit never show it. Then stand in an ally's land and in the land of a city-state you are suzerain of: the unit should be fed. If it is Hungry there, the game's friendly-land check covers only your own land. It still heals with a Medic. Before the Classical Era, nothing happens.
4. With Food Supply on, one player drops out so the computer takes the seat, then rejoins. Check for a desync, because the rule depends on who is human.
5. Radar adds 2 sight only after Radio. Note whether aircraft on a tile become visible.
6. The 50% plunder bonus: note whether it also applies to pillaging tiles.
7. Bridges: run the six checks in the "Pontoon bridges" section of the plan.
8. Medics: a resting unit in enemy or unowned territory heals 5 next to a Medic and 10 on its tile with Food Supply on and no food nearby. Two Medics do not add up. Rams and siege towers can still be built once Medics unlock.
9. An AI attack on a walled city in the Classical or Medieval Era: count Medics against rams and siege towers.
10. Pillage a pasture (health) and a quarry (gold), and note the amounts.
11. Medic capture: move a combat unit onto an enemy Medic that stands alone. It should change sides, heal for its new owner and link with a combat unit. Do it again right after killing the unit that guarded a Medic. If the Medic is destroyed instead, the game captures civilian units only. That is its normal rule for support units, so change the option and unit texts to match. The alternative is `FormationClass` = `FORMATION_CLASS_CIVILIAN`, but then a Medic can no longer share a tile with a Supply Wagon.
12. Caravans Haul Ore, tested first of the caravan pair. Improve a mine in a city 10 or more tiles from the capital. Its income should be 0. Check coal or oil too: 0 there proves that `CaravanOreRates.sql` loaded. In `Database.log`, look for errors naming `Resource_Consumption`.
13. Build a Trader in the capital. Its unit panel should list Royal Caravan. Send it to the distant city. Income should become 6 a turn per mine while it is within 3 tiles, and 0 after it leaves. Two at once should still give 6. If nothing changes, the area effect does not reach cities. Plan B: a new modifier type that joins `COLLECTION_UNIT_NEAREST_OWNER_CITY` (used by goody huts) with `EFFECT_ATTACH_MODIFIER`.
14. Repeat with a Trader bought in the capital with gold, one built in another core city and one built in a distant city. Only the first should have a chance of Royal Caravan. Run a route between two distant cities: no ore.
15. Select an idle Trader: the button to move to another city should be gone. Check Great Admirals and other great people for a missing button. Let a route finish and confirm that the Trader is back in the capital.
16. Let an enemy plunder a Royal Caravan inside the 3 tiles. Income should fall to 0 by the next turn.
17. War Caravans: a route into the distant city pays both ends as in the option text. A route to a nearby city pays no bonus. If the distant city gets nothing, the `Domestic` argument does not work on that effect. Check a city with two kinds of resource, two deposits of one kind, and a pillaged mine.
18. Check that the 15% loss starts in the Classical Era at 5 population, skips the capital and skips computer players.
19. Check the extra routes at Foreign Trade, Medieval Faires and Colonialism, the Trader cost early and late, how long routes last on Online speed, and plunder: 50% more for a Swordsman, 100% more for a Horseman.
20. Repeat test 4 with Trade and Caravans on, because it also depends on who is human.
21. Early Forts: with Engineering, a city with an Armory can train a Military Engineer, and a city with only a Barracks cannot. Build a fort outside your borders, on flat land and on a hill. Woods should be refused. Check Macedon and Mongolia, whose own Barracks and Stable must still lead to an Armory.
22. Watch whether computer players build early engineers, and where they put forts.
23. Siege Breaks Forts and Cavalry Raids, tested together: put a unit in a fort and hover a Catapult over it. The preview should show -17 for the defender. Hover a Horseman: it should show +5. Then check a unit on open ground and an attack made from inside a fort: neither line should appear. If they never appear, swap `REQUIREMENT_PLOT_IMPROVEMENT_TYPE_MATCHES` for the base game's `UNIT_IS_OCCUPYING_DEFENSE_IMPROVEMENT`, which its Garrison promotion uses.
24. Hover a Horseman over a city and an encampment: -5. Let a city shoot at it: no penalty. Before the Classical Era, a Heavy Chariot should show one -5, not two.
25. After Military Tradition, attack with two friendly units next to the target and note the flanking bonus. The in-game help may still say 2.
26. A Scout sees 3 tiles. A Spearman costs 50 and, before the Classical Era with Better Balanced Game, shows -5 against a city.
27. New units and art, first check for both: train a Commander and a Supply Wagon. The Commander should look like Horsemen, the wagon like a Trader. If either shows as Warriors or nothing, the art link failed; look for `WarfareEconomyDraft.dep` in `Modding.log`. In the Modern Era the wagon should change to the later Trader model. If only that one fails, delete `UNIT_CIVVI_SUPPLY_WAGON_MODERN` from `ArtDefs/Units.artdef`. Check the icons at every size: city list, unit flag, unit panel and Civilopedia.
28. Supply Wagon: training it takes 1 population. It shares a tile with a combat unit and a Medic, and links with the combat unit. Let an enemy capture it, and check that it feeds the new owner.
29. Pillage a Farm next to a hungry unit and note whether the burned farm still feeds it. Then capture a city and check that units inside its borders are fed.
30. Commander: strength and moves match a Horseman, then rise with Castles, Military Science, Combustion and Composites. The cost is near 250 in the Classical Era.
31. A unit within 2 tiles shows +3. Two Commanders still give 3. With a Great General it shows +5 only. The Commander itself gets no +3.
32. Move the Commander next to a barbarian camp. Infantry should appear at the nearest city, once. Save, reload and come back: no second unit in the same era. If nothing appears, Plan B is the effect Mongolia uses, where a barbarian beaten by the Commander may join: `MODIFIER_UNIT_ADJUST_COMBAT_UNIT_CAPTURE` with an opponent-is-barbarian requirement.
33. Weaker Barbarians: in the combat preview against a barbarian, a Warrior shows +5 and a Scout +5 twice. With the Discipline card, the Warrior should show +15 in total. If it shows only +10, the two do not add up.
34. A hungry Warrior in neutral land fights a barbarian Warrior on even terms.
35. Barbarian technology: note when barbarian Archers and Swordsmen first appear, and which players know the technology by then. If they never appear, lower `BARBARIAN_TECH_PERCENT` from 100 to 80. In a two-player game, 80 may be the same as the usual 50.

## If Field Siege Works comes back

1. A new Military Engineer shows a promotion button. Move it into Woods in unowned land and choose the ram. A Battering Ram should appear on or next to the tile, and the engineer should drop from 3 charges to 2. If no ram appears, the engineer and the ram cannot share a tile. Plan B: `FormationClass` = `FORMATION_CLASS_CIVILIAN` for the engineer, then check what happens when an enemy captures it.
2. Then choose the tower in enemy Woods. If the button is gone after one promotion, `InitialLevel` 3 gives only one choice.
3. Choose a promotion outside Woods, then walk into Woods. Note whether the unit appears then. Leave the Woods and return: no second unit, and no charge given back.
4. Save, reload and rejoin next to the Woods: no second unit. Check that an engineer with one charge left behaves after spending it this way.
