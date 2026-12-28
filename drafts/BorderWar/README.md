# Border War, a play test scenario

A small fixed map where two players start with an army, gold and a rival 12 tiles away. Most of the new warfare and economy rules can be tried within about ten turns.

**Untested draft.** It passed checks outside the game and has never been loaded in the game. It runs no script during play. The map file runs once, when the map is created, and makes no random choices of its own.

![The map. West and east are the same land turned by 180 degrees](../../docs/border-war-map.png)

## Start it

1. Enable this mod and Warfare and Economy (draft), besides the usual mods. Both players need the same set.
2. Create a game with Gathering Storm rules and pick the map **Border War (play test)**.
3. Check that the start era says **Medieval**. The map sets it. If it did not, set it by hand, because the armies depend on it.
4. Two players, no city-states. Alone, you play against one computer player.
5. Field Siege Works and Medics Share Damage are off by default. Turn them on in game setup to test them.

If the map does not load, set **Ready-made Tiles** to Off and try again.

## What each player gets

| | Medieval start | Information start |
| --- | --- | --- |
| New units | Commander, 2 Supply Wagons, Medic, Military Engineer | The same |
| Army | 2 Horsemen, 2 Swordsmen, Spearman, Archer, Catapult, Battering Ram, Scout | 3 AT Crews, Tank, Artillery, Anti-Air Gun |
| Civilians | 2 Settlers, 2 Builders, a Trader with a new city | 2 Settlers, 3 Builders, Traders with new cities |
| Gold | 2,000 | 8,000 |
| Free with a district | Barracks and Armory with an Encampment, walls in each city | Barracks and Armory with an Encampment, Hangar and Airport with an Aerodrome |

The Medieval start covers most rules. Use the Information start for airlift, radar, corps and armies. A unit whose option is off is left out.

## The first turns

The west player's far city site is 10 tiles north of the capital. The east player's is 10 tiles south. It is a hill beside a small lake, with two iron mines and a horse pasture next to it.

1. **Turn 1.** Found the capital where you stand. Send the other Settler, with an escort, to the far city site. Move the Commander towards the barbarian camp, 6 tiles behind the capital. It goes hungry there, so it won't heal unless one of the two Supply Wagons comes along.
2. **Turns 2 and 3.** Stop the Commander next to the camp. A Swordsman should appear in your capital.
3. **Turns 3 to 5.** March on the rival's border with the other wagon, and declare war once you have met.
4. **Turns 5 and 6.** Found the far city. Build or buy a Trader in the capital and send it there.
5. Save the game once both sides are in place. That save is a test position to reload, as long as the mods stay the same.

## What to try where

| Rule | How |
| --- | --- |
| Hunger | Leave your borders without a wagon, or enter the rival's border on the side without farms: no healing and -5. Step next to a farm: both go away. The Scout is never hungry |
| Supply Wagon | Bring one along and the hunger ends. Let your rival capture it, and it should feed them |
| Commander | Units within 2 tiles show +3 in the combat preview |
| Medics | Rest a hurt unit beside the Medic, then on its tile |
| Pillaging | The pasture facing the rival gives health, the quarry gives gold |
| Early forts, Siege Breaks Forts, Cavalry Raids | Build a fort in the open middle. Hover a Catapult and a Horseman over the unit inside |
| Field Siege Works | Take the engineer into the woods north or south of the middle lake |
| Pontoon bridges | The middle lake, after researching Military Engineering |
| Weaker Barbarians | Hover a Swordsman, then the Scout, over a barbarian: +5, and +5 twice |
| Stronger flanking, Scouts, Spearmen | Check the combat preview, the Scout's sight and the Spearman's cost |
| Caravans Haul Ore | The far city's iron should pay nothing until a Trader **built in the capital** is within 3 tiles. The free Trader may not count |
| War Caravans | Routes to the far city pay production at both ends. The far city starts at 5 population, where the 15% loss begins |
| Commerce Raiding | Plunder a Trader with a Horseman |
| Corps and armies (Information) | Merge the three AT Crews |
| Airlift (Information) | Build an Aerodrome in both cities, then airlift a unit |
| Radar (Information) | The Anti-Air Gun sees 2 tiles further. The far city is on the coast, so buy a Destroyer there |

It does not cover Sharper AI, the Rivals map or the lobby preset. Those need a normal game.

## Unproven until it is loaded

1. That the map appears in game setup, sets the Medieval start and offers one size.
2. That about 18 starting units fit around the capital. If some are missing, lower the numbers in `Data/Start.sql`.
3. That farms, mines and pastures placed before anyone owns them work once a border covers them. If an iron mine gives nothing even in a city near the capital, repair or rebuild it with a Builder first.
4. That the placed barbarian camp counts for the Commander. It may stay empty of barbarians. The game also adds its own camps.
5. That `Tiles` in `StartEras` makes the first borders larger.
6. That the free buildings arrive with their districts.
7. In the Information start, tanks and other units may be short of fuel until a Builder improves the oil near the capital.
