# New warfare and economy mechanics

Design proposal, 2026-12-27. A draft mod exists and has never been loaded in the game. The players asked for food supply (first drafted as supply lines), field medics, simpler pillaging, War Caravans, early forts, the unit roles, the Commander, weaker barbarians and the siege works experiment. Pack 1's other four mechanics and the bridges are still open. Scripts are on hold: the players want only mechanics that need none for now, so pack 2 and two-unit tiles wait. The one script already in the draft, medic shared damage, stays off by default.

## Recommendation

Build pack 1 first: five data-only changes covering airlift, radar, earlier merged units, food supply and commerce raiding. They add no scripts, so they carry the lowest desync risk. True multi-unit tiles should stay a separate experiment until the tests below pass.

| Order | Mechanic | How it is made | Risk |
| --- | --- | --- | --- |
| Pack 1 | Airlift with Advanced Flight | Data | Low; one engine unknown |
| Pack 1 | Radar sight and submarine detection | Data | Low |
| Pack 1 | Corps and armies earlier | Data | Low |
| Pack 1 | Food supply: hungry armies and Supply Wagons | Data, borrowed art | Medium; new unit, human-only rule |
| Pack 1 | Commerce raiding | Data | Low |
| Medics | Field medics from the Classical Era | Data | Medium; changes early war balance |
| Medics | Medics share the damage of their unit (off by default) | Gameplay script | Low to medium |
| Pillaging | Tiles give health or gold | Data | Low |
| War Caravans | Connected cities gain production, isolated cities lose it | Data | Medium; changes production balance |
| War Caravans | Distant ore needs a caravan from the capital | Data | Medium; new use of a known effect |
| Forts | Armory, engineers and forts in the Classical Era | Data | Low to medium |
| Unit roles | Flanking, scouts, spearmen, cavalry and siege | Data | Low; the fort rules need a test |
| Commander | A trained leader with +3 strength nearby, who recruits at barbarian camps | Data, borrowed art | Medium; new unit |
| Barbarians | Weaker barbarians with slower technology, scouts that can fight them | Data | Low |
| Siege works | Engineers build a ram and a siege tower from Woods (off by default) | Data | Medium; new use of known effects |
| Bridges | Pontoon bridges by Military Engineers | Data, plus art | Medium; several engine unknowns |
| Pack 2 | Radar blips on the map | Interface script | Medium |
| Pack 2 | Naval blockade | Gameplay script | Medium |
| Experiment | Two combat units per tile | Data, interface and gameplay scripts | High |

Nothing here has been loaded in the game. The whole draft ran without errors against a copy of a real game database, which confirms the names and links but not the behaviour in play. That database used Rise and Fall rules without Better Balanced Game.

## Unit stacking

**Use the game's own merging as the safe form of stacking.** Two units become a corps and three become an army, so combat, interface, saves and computer players already support it.

- Corps and fleets move from Nationalism (Industrial) to Exploration (Renaissance).
- Armies and armadas move from Mobilization (Modern) to Scorched Earth (Industrial).
- Spain (at sea) and the Zulu (on land) still merge earlier than everyone else, at Mercenaries and Nationalism, but their lead shrinks.
- The trade-off for players: a merged unit is stronger, but it holds one tile, attacks once and dies all at once.

**Keep true stacking as an experiment.** The game has a units-per-tile setting, and raising it from 1 to 2 allows two of each kind. Players of earlier stacking mods report these problems:

- Units [swap places instead of stacking](https://forums.civfanatics.com/threads/multiple-units-per-tile.603861/) unless an interface file is changed.
- Computer players [do not appear to use stacks](https://forums.civfanatics.com/threads/multiple-units-per-tile.657776/latest).
- Putting ranged units in their own class made them [die when attacked](https://forums.civfanatics.com/threads/combat-and-stacking-overhaul.608292/page-4) after a 2017 patch.

If we try it, the rules would be: two combat units at most, one attack per unit, and splash damage to the second unit whenever the first is hit. Drop the idea if any of these fail:

1. Units stack and unstack reliably without swapping.
2. The defender is predictable, and killing it leaves the other unit alive.
3. Capturing cities, buying units and embarking all work with stacks.
4. Two players complete 50 turns, a save, a reload and a rejoin with no desync.

## Airlift with Advanced Flight

**Airlift arrives with the same technology as Fighters and Bombers.** Both cities still need an Aerodrome with an Airport, so it takes investment and gives the enemy a target.

The game's help says airlift needs the [Rapid Deployment civic](https://www.civilopedia.net/rise-and-fall/civics/civic_rapid_deployment), an Atomic Era unlock. The Airport itself already comes with [Advanced Flight](https://www.civilopedia.net/rise-and-fall/buildings/building_airport). In the database we checked, the airlift command lists no requirement at all, so the civic rule may be built into the game's code.

- **Test first:** reach Advanced Flight without Rapid Deployment, build two Airports and try an airlift.
- **If it works:** the data change is enough. The help text needs updating to match.
- **If it is blocked:** add our own airlift button through a gameplay script. That moves airlift to pack 2.

## Radar

**Radar starts with the Radio technology and has two layers.**

- **Pack 1, longer sight:** Battleships, Destroyers, Missile Cruisers, Aircraft Carriers, Anti-Air Guns and Mobile SAMs see 2 tiles further. Carriers and Missile Cruisers also detect submarines, as Destroyers already do.
- **Pack 2, radar blips:** enemy ships and aircraft within 6 tiles of a radar unit appear as a marker, without revealing the tile or unit type. Submarines stay hidden. The marker is drawn on each player's own screen and changes nothing in the shared game, so it should not cause a desync.

Two things need checking in the game: whether longer sight shows aircraft based on a tile, and whether an interface script can read units the player cannot see. If the second fails, pack 1 is the whole radar feature.

Counterplay is to sink the picket ship, use submarines, or strike from outside radar range.

## Food supply

**From the Classical Era, your land units go hungry in enemy and neutral land unless food is near.** This replaces the earlier supply lines rule. Data only, with its own switch. Computer players are exempt, so their invasions do not weaken.

| Where the unit stands | Effect |
| --- | --- |
| Your own land | None |
| Land of an ally, or of a city-state you are suzerain of | None, if the game's check covers it |
| Enemy or neutral land, on or next to a Farm | Fed |
| Enemy or neutral land, on or next to a Supply Wagon's tile | Fed |
| Any other enemy or neutral land | Hungry: no free healing and -5 strength |

**The Supply Wagon** unlocks with The Wheel, before hunger starts. It costs 80 production and 1 population, moves 2 tiles and cannot fight. It is a civilian unit like the Builder, so it can share a tile with a combat unit and a Medic, and link with the combat unit. An enemy who reaches it captures it and can use it.

- **Neutral land** means unowned land and the land of anyone you are at peace with. Unowned land has almost no farms, so a wagon is the only food there.
- **Never hungry:** scouts and other recon units, units at sea, ships and aircraft.
- **Computer players and barbarians** are exempt. With weaker barbarians on, a hungry unit still meets barbarians on even terms, because -5 and +5 cancel out.
- **Reach:** one wagon feeds its own tile and the 6 around it, so at most 7 combat units. Several wagons do not add up.
- **What -5 means:** in an even fight, a fed unit does about 37 damage and takes 25. Before healing and terrain, 5 fed units roughly match 6 hungry ones. Hunger punishes a big army without making it useless.
- **Deep raids:** Horsemen outrun a wagon. They can stay fed by moving from farm to farm, and pillaging a farm still gives 50 health.
- **Captured cities:** their land becomes yours, so units there are fed. Forts do not feed anyone, so a fort outside your borders needs a wagon. Without one, hunger outweighs the fort's +4 defense.
- **Medics** still heal hungry units. The Battlefield Medicine card still works too.
- **The Commander** cuts the penalty to -2, because its own +3 counts against the -5.
- **Burned farms:** data has no test for a pillaged tile, so a burned farm probably still feeds units. Only the game can confirm it.
- **Look:** the wagon uses the Trader's model, with the later one from the Modern Era, and the Sumerian War Cart's icon.

## Field medics

**The Medic moves from the Industrial Era to the Classical Era and starts weak.** It unlocks with the Military Training civic. Keeping the existing unit means no new art and a role computer players already know.

| Health a turn for a resting unit | No medic | Next to a medic | On the medic's tile |
| --- | --- | --- | --- |
| Enemy or neutral territory, hungry | 0 | 5 | 10 |
| Enemy territory, from Military Science | 0 | 15 | 20 |
| Friendly territory, before Military Science | 15 | 20 | 25 |

- **Against hunger:** 10 health a turn means a badly hurt unit still needs several turns of rest, close to an enemy who can attack it. The medic slows the drain and does not remove it.
- **Linking:** Medics are support units, so they can already share a tile with a combat unit and link with it. The extra 5 health on the shared tile rewards that.
- **Range:** one tile. Two medics near the same unit do not add up.
- **Cost:** 110 production, 15 more for each one built, and 2 gold a turn. Better Balanced Game's Medic costs 300.
- **Movement bonus:** Better Balanced Game's Medic also gives nearby infantry +1 movement. That now waits for Military Science.
- **Healing charges:** the game's data has charges only for religious healing, so a limited number of heals would need a script. Rising cost and short range do that job instead.
- **Watch the Battlefield Medicine card:** it adds another 10 health a turn in enemy territory and unlocks with the same civic. With a linked medic that makes 20. If early invasions feel too comfortable, cut the card first.

Rams and siege towers now upgrade into Supply Convoys instead of Medics, so an early Medic does not make them obsolete. The Medic keeps its modern model, which will look out of place on a Classical battlefield.

**Optional: medics share the damage of their unit.** When the unit on a medic's tile loses health in combat, the medic loses the same amount and can die from it. Without this, players [report](https://steamcommunity.com/app/289070/discussions/0/6918175214323786911) that support units take no damage from their stack's fights.

- **Why a script:** the game's data offers no way to copy damage from one unit to another, so this is the draft's only gameplay script. It has its own switch and is off by default.
- **Desync risk:** low to medium. It uses no randomness and stores its memory on the units, and Better Balanced Game's multiplayer script relies on the same combat, turn and pillage events. It still changes shared game state, unlike the data-only parts.
- **Accuracy:** the combat event does not say how much damage was dealt, so the script compares health with its last note. Healing between notes, such as a promotion, can make the medic lose less than it should.
- **If the unit dies:** the game's own rules decide what happens to the medic.
- **Balance:** a front-line medic can now be worn down, so use this with the cheap early medic. It also applies to computer players.

## Pillaging for health or gold

**Every pillaged tile gives either health or gold, set by the tile.**

| Reward | Tiles | Amount |
| --- | --- | --- |
| Health | Farms, fishing boats, pastures, camps, plantations and a few unique food tiles | 50 |
| Gold | Mines, quarries, lumber mills, wells and all other improvements | 35, before the game's own scaling |

Pastures, camps, plantations and quarries used to give faith. Districts keep science, culture, faith and gold, so raiding a Campus still differs from raiding a farm. Amounts match Better Balanced Game's lower pillage values. Forts and airstrips still give nothing.

Pillaging becomes the invader's main source of health while it is hungry, so defenders have a reason to guard the tiles near the front.

- **Pillaging twice:** a pillaged tile has to be repaired first, and we found no data setting that changes this. It needs a script. More healing tiles near most cities is the simple substitute.
- **Choosing each time:** also a script, plus a new button on Better Balanced Game's unit panel. It would replace the game's own pillage action, so the risk of desyncs is medium.
- **Automatic choice:** a smaller script could give health to a hurt unit and gold to a healthy one, with no button. Better Balanced Game already listens for the same pillage event in multiplayer. Try this first if fixed rewards feel too rigid.

## Commerce raiding

**Foreign trade routes earn 3 more gold, and raiders steal 50% more.** The bonus applies to Privateers, submarines and light cavalry. Rich routes become worth escorting, and a navy can hurt an economy without taking a city. The bonus may also apply to pillaging tiles, which Better Balanced Game deliberately weakened, so 50% is a starting value to tune.

## War Caravans

**Connected cities get stronger, isolated cities get weaker, and distant ore reaches you only on a caravan from your capital.** "Distant" means a city 10 or more tiles from your capital. Everything here is data only, in two switches.

### War Caravans switch: production

| | Effect |
| --- | --- |
| City that sends a route to a distant city | Per kind of strategic resource improved there: +2 production for horses or iron, +3 niter, +4 coal, +5 oil or aluminum, +6 uranium |
| Distant city that receives it | +3 production per route, +5 from the Industrial Era |
| Every city except the capital | 15% less production from the Classical Era, once it reaches 5 population |
| Traders | Half cost (20), and the cost rises half as much over the game |
| Trade routes | One extra each at Foreign Trade, Medieval Faires and Colonialism, and a shorter minimum length |
| Plundering | 50% more, or 100% for raiding ships and light cavalry |

Data cannot see whether a city has a route, so connected cities show the 15% loss too. The route pays back more than it takes. The loss is 15% because at 20%, a late city trading for a single resource would lose out even while connected.

### Caravans Haul Ore switch: the stockpile

- **On its own, a distant mine sends nothing home.**
- **While a trader built in your capital is within 3 tiles of the city, each mine there sends 6 a turn.**
- **Traders can no longer move to another city.** The button is hidden.

This closes the frontier loophole. A trader can only start a route from the city it stands in, and [the route ends only when it is back there](https://forums.civfanatics.com/threads/trade-route-length-formula.648856/). A trader built in the capital that cannot be moved is therefore always running between the capital and somewhere else. A trader built on the frontier carries no ore.

| Capital to mine | Ore a turn, per mine, one caravan | Two caravans |
| --- | --- | --- |
| 10 tiles | 2.1 | 3.5 |
| 12 tiles | 1.7 | 3.0 |
| 14 tiles | 1.5 | 2.6 |
| No caravan | 0 | 0 |

A normal mine sends 2, or 3 for coal and later. This option sets every mine to 2 for all players, so that a cut-off mine sends exactly 0.

### Worked example

A Medieval core city makes 16 production. It trades with a town 12 tiles away that makes 12 and has one horse and one iron deposit.

| | Connected | Cut off |
| --- | --- | --- |
| Core city | 17.6, plus the normal route yields | 13.6 |
| Distant town | 13.2 | 10.2 |
| Horses and iron, if the caravan is from the capital | About 1.7 of each a turn | 0 |

Plundering ends the route payments and the ore at once. The raider takes the gold. A new trader needs about 9 turns on the road before a mine 12 tiles away ships again. Units that lack their resource [fight worse and cannot heal](https://www.gamepressure.com/sidmeierscivilization6/strategic-resources-gs/zfbf52).

### Ways to cheat it

| Attempt | Result |
| --- | --- |
| Route between two distant cities | Closed. No ore, though both cities still gain production |
| Move a capital trader to the frontier | Closed, once the hidden button is confirmed in the game |
| Short route from a town just inside the 10-tile line | Closed. Only the capital's traders carry ore |
| Capital trader on a safe route inside the core | Closed in practice. It strayed into range of a distant city in 1 of 1,000 random layouts |
| Many caravans to one mine | Capped at 6 a turn |
| Capital trader passing one distant city on the way to another, or abroad | Works while it is within 3 tiles. It still runs from the capital and can be raided |
| Lose the capital | The core moves with the Palace. Old traders stop carrying ore |
| Settle 9 tiles out | Works. That city counts as core |
| God of Craftsmen pantheon | Leaks 1 a turn per mine |
| Ore from Barracks, policies or deals | Works. It never came from a distant mine |

### What data cannot do

- **Faster traders.** Their pace is [fixed at one tile a turn](https://forums.civfanatics.com/threads/i-cant-for-the-life-of-me-find-a-way-to-make-traders-be-quicker-ive-asked-in-a-bunch-of-places-but-no-answers-is-it-literally-impossible.685237/) and ignores movement points. Half cost and a shorter minimum route are the available levers.
- **Health from plundering a caravan.** Only tiles and districts have a health reward. The nearest thing is the pillaging option: a farm beside the road gives 50 health.
- **Stop other riches.** Luxuries, gold and science still serve the whole empire.
- **Computer players** skip the 15% loss and the ore rule, so neither can cripple them.

### What only the game can settle

1. Whether a trader's area effect reaches cities. If not, distant mines stay cut off even with a caravan, so turn the ore switch off. The production switch does not depend on it.
2. Whether the game accepts "2 less a turn". If not, distant mines leak their normal 2.
3. Whether traders bought with gold in the capital count as built there.
4. Whether hiding the move button also affects other units, such as Great Admirals.
5. Whether a distant city is paid for routes that arrive from your own cities.
6. The human-only parts carry the same desync risk as food supply when a computer takes over a seat.

## Early forts and engineers

**The Armory, Military Engineers and forts all arrive with Engineering, in the Classical Era.** Data only, with its own switch.

| | Better Balanced Game today | With this option |
| --- | --- | --- |
| Armory | Military Engineering, 195 production | Engineering, 110 |
| Military Engineer | Engineering, needs a Barracks or Stable, 170 | Engineering, needs an Armory, 120 |
| Fort | Military Engineering | Engineering |
| Airstrip | Flight | Flight |

- **Outside borders:** forts and airstrips can already be built there, and Better Balanced Game keeps that. Builders still cannot build forts.
- **Price of the first fort:** Encampment, Barracks, Armory and engineer come to about 374 production at Standard speed. Each engineer has 3 charges, so later forts cost 40 each.
- **Terrain:** unchanged. Forts go on flat land and hills, never on woods, rainforest or other features. A hill fort adds both defense bonuses. Enemies can use a fort they capture.
- **What else an early Armory brings:** 25% more experience for units trained there, 2 production, great general points, and an earlier Gunpowder boost.
- **Rome keeps its edge:** Legions still build a fort without an Armory or an engineer.
- **Pontoon bridges** stay at Military Engineering.

## Unit roles

**Five small changes give each unit type a clearer job.** Data only, each with its own switch.

| Switch | Better Balanced Game today | With this option |
| --- | --- | --- |
| Stronger Flanking | 2 strength per friendly unit next to the target | 3 |
| Sharp-eyed Scouts | Scout sees 2 tiles; later recon units already see further | Scout sees 3 |
| Cheap Spearmen | 65 production | 50, also for the Greek Hoplite |
| Cavalry Raids | Chariots get -5 against cities until the Classical Era | All mounted units get -5 against cities, encampments and units in forts, in every era |
| Siege Breaks Forts | Siege units lose 17 strength against any unit | No loss against units in forts |

- **How they fit together:** forts stop cavalry, siege breaks forts, and cavalry runs down siege in the open.
- **Siege in numbers:** a Catapult does about 19 damage to a Swordsman in a fort, up from 10. An Archer does about 13.
- **A fort is a fixed target:** once siege arrives, the garrison does better by coming out to attack it.
- **Spearmen are escorts, so they get the early city penalty.** Better Balanced Game gives -5 against cities to other early units until the Classical Era, but not to Spearmen. At 50 production they would be the best early rush.
- **Tanks and helicopters are exempt** from the cavalry rule, so they can still break a city.
- **Flanking still starts with Military Tradition.** The support bonus stays at 2, so surrounding a unit beats standing in a line.
- **How forts are detected:** the game has no direct test for an enemy standing in a fort. The bonus sits on the defender instead, and counts only while it defends on a fort, Roman Fort, Great Wall, Pa or Alcázar. The result should be the same, but only the game can confirm it.

## The Commander

**A leader you train in a city with an Armory. It fights like the light cavalry of its era and gives nearby land units +3 strength.** Data only, with its own switch.

| | Commander | Great General |
| --- | --- | --- |
| How you get it | Trained, about 250 production in the Classical Era and rising as the game goes on | Great person points |
| Bonus within 2 tiles | +3 strength, in every era | +5 strength and +1 movement, for units of two eras |
| Fights | Yes, and can be killed | No |
| Tile | Takes the combat unit's place | Stands with a combat unit |

- **Strength and moves by era:** it copies Horseman, Courser, Cavalry, Tank and Modern Armor as you learn their technologies. It never needs an upgrade or horses.
- **No adding up:** two Commanders count once, and a unit with a Great General's bonus gets nothing extra from a Commander.
- **Recruiting:** the first time it stands next to a barbarian camp, the era's basic infantry joins you at your nearest city. It can do this once per era, with no button and no religion. It is the effect tribal villages use to hand out a Builder.
- **Why not convert the barbarian itself:** the game's button for that belongs to Apostles and their religious charges. The other route, a Great General's effect, would keep converting every barbarian the Commander meets.
- **Hunger:** with Food supply on, its +3 cuts the -5 to -2 for the units around it. The Commander gets no +3 itself, so it needs food too.
- **Weak spots:** it counts as light cavalry, so Spearmen beat it. With Cavalry Raids on, it also gets -5 against cities.
- **Look:** Horseman's model with the Great General's icon and portrait. The Great General's model probably has no attack animation. The model stays on horseback in later eras.

Four things need the game to confirm them:

1. Both new units show their borrowed models. New units can appear as Warriors, or not at all, when the art links fail.
2. Strength and moves rise with each technology.
3. The recruit arrives once per era, and saving and reloading does not bring another.
4. A unit near both a Commander and a Great General gets +5, not +8.

## Weaker barbarians

**Every unit fights barbarians at +5, recon units at +10, and barbarians learn technologies later.** Data only, with its own switch. It balances hunger, which hits armies in the neutral land where barbarians live. City-states and computer players get the same +5.

| Early fight against barbarians, in the open | Better Balanced Game today | With this option |
| --- | --- | --- |
| Warrior against a Warrior | Even: 30 damage each | Deals 37, takes 25 |
| Warrior against a camp's Spearman | Deals 25, takes 37 | Even: 30 damage each |
| Scout against a Warrior | Deals 20, takes 45 | Even: 30 damage each |
| Hungry Warrior against a Warrior | Deals 25, takes 37 | Even: 30 damage each |

- **Technology:** barbarians get a technology when all major civilizations know it, up from half of them. A lower share could change nothing in a two-player game, because it may round down to one player.
- **The price of that rule:** the slowest civilization, often a computer player, sets the pace.
- **What still comes early:** Spearmen, galleys and mounted raiders do not wait for the players, so camps near horses stay dangerous.
- **With the Discipline card:** Better Balanced Game gives it +10, so the total is +15. A Warrior then kills a barbarian Warrior in 2 attacks instead of 3. A camp's Spearman still takes 3, so camps are cheaper but not free.
- **After Political Philosophy,** Better Balanced Game gives melee and anti-cavalry units 4 more strength. Barbarians should miss it, which widens the gap further.
- **Cities** get no bonus. Barbarians attack them at full strength.
- **The Commander** reaches camps more safely, so its free infantry comes easier. Which infantry it gets depends on your technology, not theirs.

## Field siege works (experiment)

**A Military Engineer standing in Woods outside your borders can build a Battering Ram and a Siege Tower on the spot.** Data only, off by default. It works in unowned and enemy land, because nothing is placed on the map.

1. Move the engineer into Woods in unowned or enemy land.
2. Click its promotion button and choose **Build a Battering Ram** or **Build a Siege Tower**.
3. The unit appears and the engineer spends one build charge.

- **One of each per engineer.** With 3 charges, that leaves one for a fort or a road. Unlimited copies are unsafe: without a script, nothing would stop an engineer from repeating the trick for free.
- **Price:** no extra cost, because the engineer already costs production.
- **Technology:** the ram needs Masonry and the tower Construction. Both end with Military Science, when Better Balanced Game retires them.
- **Woods stay standing.** Only a script could clear them outside your borders.
- **Why a promotion:** it is the one button that data can add to a unit. Apostles already choose a promotion as soon as they are trained, and Great Generals already create units on their own tile.

Four things need the game to confirm them:

1. The ram appears, although it and the engineer are both support units and normally cannot share a tile.
2. The charge is spent and stays spent.
3. An engineer can pick both promotions. Apostles start with one, and no unit we found starts with two.
4. Saving and reloading does not create a second ram.

## Naval blockade (pack 2)

**Two enemy warships next to a Harbor cut that city's gold and trade income by half until driven off.** It needs a gameplay script that checks once at the start of each turn. Better Balanced Game already uses the same kind of script. The Harbor owner can break it with ships, aircraft or ranged land units.

## Pontoon bridges

**The game's data appears to allow a bridge that Military Engineers build on unowned water and ships pass through, with no gameplay script.** It is untested. Units still cross as embarked units, at no extra shore cost. They do not walk over the water.

A walk-over crossing exists in the game, but it belongs to a building: the [Golden Gate Bridge](https://www.civilopedia.net/gathering-storm/wonders/building_golden_gate_bridge). The [BridgeSpan mod](https://github.com/civs6-mods/BridgeSpan) uses the same building flag for its bridges. Both need a city that owns the water, and BridgeSpan's script switches itself off in multiplayer.

| Rule | Draft value |
| --- | --- |
| Builder | Military Engineer, one charge per tile |
| Where | Coast and lake tiles without resources, inside or outside borders |
| Technology | Military Engineering |
| Length | Any number of tiles in a row; 3 charges make a 3-tile bridge |
| Effect | Land units on or next to it pay no extra movement to embark or disembark, and ignore cliffs |
| Who can use it | Everyone, including the enemy |

- **Weak point for armies:** troops on the bridge count as embarked, so they defend poorly. Guard the crossing with ships and ranged units.
- **Limit:** troops still need Shipbuilding to embark. Before that, nobody crosses.
- **Missing:** the draft has no bridge model, so the bridge may be invisible on the map. It needs art before real use.
- **Script fallback:** if the game refuses the improvement on unowned water, a custom engineer button could place it. That adds desync risk.

Check these in the game before relying on bridges:

1. An embarked engineer can build on unowned coast, and on the middle tile of a 3-tile crossing.
2. Ships of both players sail through. Note whether a ship parked on a one-tile bridge blocks troops, and whether troops on it block ships.
3. The movement saving applies at both shores and on the bridge itself, and stops when a unit leaves.
4. Pillaging: whether it is possible, and whether it stops the effect while an army is crossing.
5. Computer players do not litter the coast with bridges. Count them on turn 100.
6. A save, a reload and a rejoin with a bridge on the map cause no desync.

## Later ideas

| Idea | What it adds | Why it waits |
| --- | --- | --- |
| War bonds | A city project that trades production for a larger sum of gold, at the cost of amenities | Needs balancing against existing city projects |
| Strategic embargo | Ending a resource deal costs the seller too, so dependence becomes leverage | Trade deals may not be open to modding |
| Air interdiction | Bombers damage rail and road links | Needs airlift and radar settled first |

## Compatibility

- **Better Balanced Game 7.5.1:** we found no change of its own to the general merge or airlift commands, or to base healing in enemy territory. It does replace the unit panel, so a new airlift button must build on its version.
- **Trailing player:** every rule applies equally to both human players, and none helps whoever is behind.
- **Desyncs:** pack 1 is data only. Pack 2 gameplay scripts must avoid local randomness, clocks and interface state.

| Mechanic | Expected effect on computer players |
| --- | --- |
| Corps and armies earlier | Uses a built-in command; how well they use the earlier timing is untested |
| Airlift | Assume they do not use it |
| Radar sight | Applies automatically |
| Radar blips | No benefit, because blips are drawn only for humans |
| Food supply | Exempt from hunger. They may capture wagons, but should rarely build them |
| Field medics | Can use them, but two medics may take the slots of a ram or siege tower in an attack |
| Pillaging | The same rewards apply |
| Commerce raiding | The same rules apply, but they may not seek routes out |
| War Caravans | The ore rule and the production loss skip them. They get the route bonus, cheaper traders and extra routes |
| Early forts and engineers | May build Armories and engineers earlier. Whether they place forts well is unknown |
| Unit roles | The same rules apply. They will not know to keep cavalry away from forts |
| Commander | They can train and use it as cavalry. They will not know to keep it near other units |
| Weaker barbarians | They get the same +5, so they lose less to camps |
| Field siege works | They may choose the promotions at random moments, which is harmless |
| Pontoon bridges | May build stray ones, and may not plan routes over them. Give each a likely target on its own landmass |
| Two units per tile | Assume they cannot use it well |

## Test order

1. Load pack 1 with Better Balanced Game in a solo Gathering Storm game and check the logs for errors.
2. Start in the Atomic Era and check airlift, radar sight, submarine detection, healing and plunder. Check the merge timing in an earlier start.
3. Play 50 turns online with one save, one reload and one rejoin.
4. Repeat the rejoin with the computer holding the empty seat. The food supply rule and the War Caravans penalties depend on who is human, so they are the likeliest desyncs.
5. Check medics: healing in enemy territory matches the table, two medics do not add up, and the medic links with a combat unit. Watch a computer attack on a walled city and count medics against rams.
6. Turn on shared medic damage only after that passes. Check attacks and defences by melee and ranged units, a medic's death, and a unit that advances after a kill. Then repeat the save, reload and rejoin test.
7. Pillage one tile of each kind and note the reward and whether health scales.
8. Check War Caravans in this order. A distant mine sends nothing home. It sends 6 a turn while a trader built in the capital is within 3 tiles, and stops when that trader is plundered. A trader built elsewhere changes nothing. Then check the production paid at both ends of a route.
9. Check the unit roles with the combat preview: a siege unit and a mounted unit against a unit in a fort, a mounted unit against a city, and an attack with two flanking units.
10. Check that the Commander and the Supply Wagon show their models. Then check hunger next to a farm, next to a wagon and away from both, in enemy land, unowned land and an ally's land, and run the Commander's four checks.
11. Fight a barbarian with a Warrior and a Scout, and check the +5 and +10. Note when barbarian Archers and Swordsmen first appear.
12. Turn on field siege works only after that passes, and run its four checks.
13. Start pack 2 only after pack 1 passes.

## Draft data

Not loaded in the game. Each part is a separate file in the draft mod, with its own on/off option in game setup.

```sql
-- 1. Airlift with Advanced Flight. Both cities still need an Airport.
UPDATE UnitCommands SET PrereqTech='TECH_ADVANCED_FLIGHT', PrereqCivic=NULL
WHERE CommandType='UNITCOMMAND_AIRLIFT';

-- 2. Radar: with Radio, anti-air units, warships and carriers see 2 tiles further.
INSERT INTO Tags (Tag, Vocabulary) VALUES ('CLASS_CIVVI_RADAR', 'ABILITY_CLASS');
INSERT INTO Types (Type, Kind) VALUES ('ABILITY_CIVVI_RADAR', 'KIND_ABILITY');
INSERT INTO TypeTags (Type, Tag) VALUES ('ABILITY_CIVVI_RADAR', 'CLASS_CIVVI_RADAR');
INSERT INTO TypeTags (Type, Tag)
SELECT UnitType, 'CLASS_CIVVI_RADAR' FROM Units WHERE UnitType IN
('UNIT_BATTLESHIP', 'UNIT_BRAZILIAN_MINAS_GERAES', 'UNIT_DESTROYER', 'UNIT_MISSILE_CRUISER',
 'UNIT_AIRCRAFT_CARRIER', 'UNIT_ANTIAIR_GUN', 'UNIT_MOBILE_SAM');
INSERT INTO UnitAbilities (UnitAbilityType, Name, Description) VALUES
('ABILITY_CIVVI_RADAR', 'LOC_ABILITY_CIVVI_RADAR_NAME', 'LOC_ABILITY_CIVVI_RADAR_DESCRIPTION');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
('CIVVI_REQUIRES_RADIO', 'REQUIREMENT_PLAYER_HAS_TECHNOLOGY');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_REQUIRES_RADIO', 'TechnologyType', 'TECH_RADIO');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('CIVVI_HAS_RADIO', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('CIVVI_HAS_RADIO', 'CIVVI_REQUIRES_RADIO');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
('CIVVI_RADAR_SIGHT', 'MODIFIER_PLAYER_UNIT_ADJUST_SIGHT', 'CIVVI_HAS_RADIO');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES ('CIVVI_RADAR_SIGHT', 'Amount', '2');
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
('ABILITY_CIVVI_RADAR', 'CIVVI_RADAR_SIGHT');
-- Carriers and Missile Cruisers also detect submarines, as Destroyers already do.
INSERT OR IGNORE INTO TypeTags (Type, Tag) VALUES
('UNIT_AIRCRAFT_CARRIER', 'CLASS_REVEAL_STEALTH'), ('UNIT_MISSILE_CRUISER', 'CLASS_REVEAL_STEALTH');

-- 3. Safe stacking: merge two units at Exploration, three at Scorched Earth.
UPDATE UnitCommands SET PrereqCivic='CIVIC_EXPLORATION' WHERE CommandType='UNITCOMMAND_FORM_CORPS';
UPDATE UnitCommands SET PrereqCivic='CIVIC_SCORCHED_EARTH' WHERE CommandType='UNITCOMMAND_FORM_ARMY';

-- 4. Food supply: from the Classical Era, land units of human players go hungry outside friendly territory,
-- in enemy land and in neutral land alike. Hungry units lose their free healing and fight at -5. On or next to a farm or a
-- Supply Wagon they are fed. Friendly land is your own and, if the game's check covers it, that of allies and city-states
-- you are suzerain of. Scouts and other recon units, and units at sea, are never hungry.
-- Computer players are exempt, so their invasions do not weaken.
INSERT INTO Types (Type, Kind) VALUES
('UNIT_CIVVI_SUPPLY_WAGON', 'KIND_UNIT'), ('ABILITY_CIVVI_HUNGRY', 'KIND_ABILITY');

-- The Supply Wagon: a civilian like the Builder. It shares a tile with a combat unit, links with it, and can be captured
-- and used by the enemy. It costs 1 population, as a Settler does, and needs the same city size.
INSERT INTO Units (UnitType, Name, Description, BaseSightRange, BaseMoves, Domain, FormationClass, Cost, PopulationCost, PrereqPopulation,
  CanCapture, PurchaseYield, Maintenance, PrereqTech, AdvisorType)
SELECT 'UNIT_CIVVI_SUPPLY_WAGON', 'LOC_UNIT_CIVVI_SUPPLY_WAGON_NAME', 'LOC_UNIT_CIVVI_SUPPLY_WAGON_DESCRIPTION',
  2, 2, 'DOMAIN_LAND', 'FORMATION_CLASS_CIVILIAN', 80, 1, PrereqPopulation, 0, 'YIELD_GOLD', 1, 'TECH_THE_WHEEL', 'ADVISOR_CONQUEST'
FROM Units WHERE UnitType = 'UNIT_SETTLER';
INSERT INTO UnitCaptures (CapturedUnitType, BecomesUnitType) VALUES ('UNIT_CIVVI_SUPPLY_WAGON', 'UNIT_CIVVI_SUPPLY_WAGON');
INSERT INTO TypeTags (Type, Tag) VALUES
('UNIT_CIVVI_SUPPLY_WAGON', 'CLASS_LANDCIVILIAN'), ('ABILITY_CIVVI_HUNGRY', 'CLASS_ALL_COMBAT_UNITS');

-- Who and when: human players, once the game reaches the Classical Era.
INSERT INTO Requirements (RequirementId, RequirementType, Inverse) VALUES
('CIVVI_FOOD_HUMAN', 'REQUIREMENT_PLAYER_IS_HUMAN', 0),
('CIVVI_FOOD_CLASSICAL', 'REQUIREMENT_GAME_ERA_ATLEAST_EXPANSION', 0),
-- Which units: land units that are not recon units and not embarked.
('CIVVI_FOOD_LAND_UNIT', 'REQUIREMENT_UNIT_DOMAIN_MATCHES', 0),
('CIVVI_FOOD_NOT_RECON', 'REQUIREMENT_UNIT_PROMOTION_CLASS_MATCHES', 1),
('CIVVI_FOOD_NOT_EMBARKED', 'REQUIREMENT_UNIT_EMBARKED', 1),
-- Where: outside your own land and friendly land, away from farms and wagons.
('CIVVI_FOOD_NOT_OWN_LAND', 'REQUIREMENT_UNIT_IN_OWNER_TERRITORY', 1),
('CIVVI_FOOD_NOT_FRIENDLY_LAND', 'REQUIREMENT_PLOT_ADJACENT_FRIENDLY_TERRITORY', 1),
('CIVVI_FOOD_NOT_ON_FARM', 'REQUIREMENT_PLOT_IMPROVEMENT_TYPE_MATCHES', 1),
('CIVVI_FOOD_NO_FARM_NEAR', 'REQUIREMENT_PLOT_ADJACENT_IMPROVEMENT_TYPE_MATCHES', 1),
('CIVVI_FOOD_NO_WAGON_NEAR', 'REQUIREMENT_PLOT_ADJACENT_FRIENDLY_UNIT_TYPE_MATCHES', 1);
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_FOOD_CLASSICAL', 'EraType', 'ERA_CLASSICAL'),
('CIVVI_FOOD_LAND_UNIT', 'UnitDomain', 'DOMAIN_LAND'),
('CIVVI_FOOD_NOT_RECON', 'UnitPromotionClass', 'PROMOTION_CLASS_RECON'),
('CIVVI_FOOD_NOT_FRIENDLY_LAND', 'MinRange', '0'), ('CIVVI_FOOD_NOT_FRIENDLY_LAND', 'MaxRange', '0'),
('CIVVI_FOOD_NOT_ON_FARM', 'ImprovementType', 'IMPROVEMENT_FARM'),
('CIVVI_FOOD_NO_FARM_NEAR', 'ImprovementType', 'IMPROVEMENT_FARM'),
('CIVVI_FOOD_NO_WAGON_NEAR', 'UnitType', 'UNIT_CIVVI_SUPPLY_WAGON'), ('CIVVI_FOOD_NO_WAGON_NEAR', 'IncludeCenter', '1');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('CIVVI_FOOD_RULE_ACTIVE', 'REQUIREMENTSET_TEST_ALL'), ('CIVVI_FOOD_UNIT_HUNGRY', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('CIVVI_FOOD_RULE_ACTIVE', 'CIVVI_FOOD_HUMAN'), ('CIVVI_FOOD_RULE_ACTIVE', 'CIVVI_FOOD_CLASSICAL'),
('CIVVI_FOOD_UNIT_HUNGRY', 'CIVVI_FOOD_LAND_UNIT'), ('CIVVI_FOOD_UNIT_HUNGRY', 'CIVVI_FOOD_NOT_RECON'),
('CIVVI_FOOD_UNIT_HUNGRY', 'CIVVI_FOOD_NOT_EMBARKED'),
('CIVVI_FOOD_UNIT_HUNGRY', 'CIVVI_FOOD_NOT_OWN_LAND'), ('CIVVI_FOOD_UNIT_HUNGRY', 'CIVVI_FOOD_NOT_FRIENDLY_LAND'),
('CIVVI_FOOD_UNIT_HUNGRY', 'CIVVI_FOOD_NOT_ON_FARM'), ('CIVVI_FOOD_UNIT_HUNGRY', 'CIVVI_FOOD_NO_FARM_NEAR'),
('CIVVI_FOOD_UNIT_HUNGRY', 'CIVVI_FOOD_NO_WAGON_NEAR');

-- What: an ability named Hungry, so the player sees it on the unit. It comes and goes as the unit moves, like a Great
-- General's bonus. Several wagons cannot add up, because being fed only takes Hungry away. Medics heal hungry units as usual.
INSERT INTO UnitAbilities (UnitAbilityType, Name, Description, Inactive, Permanent) VALUES
('ABILITY_CIVVI_HUNGRY', 'LOC_ABILITY_CIVVI_HUNGRY_NAME', 'LOC_ABILITY_CIVVI_HUNGRY_DESCRIPTION', 1, 0);
INSERT INTO Modifiers (ModifierId, ModifierType, OwnerRequirementSetId, SubjectRequirementSetId) VALUES
('CIVVI_FOOD_GRANT_HUNGRY', 'MODIFIER_PLAYER_UNITS_GRANT_ABILITY', 'CIVVI_FOOD_RULE_ACTIVE', 'CIVVI_FOOD_UNIT_HUNGRY'),
('CIVVI_FOOD_HUNGRY_STRENGTH', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', NULL, NULL),
('CIVVI_FOOD_HUNGRY_HEALING_ENEMY', 'MODIFIER_PLAYER_UNIT_ADJUST_HEAL_PER_TURN', NULL, NULL),
('CIVVI_FOOD_HUNGRY_HEALING_NEUTRAL', 'MODIFIER_PLAYER_UNIT_ADJUST_HEAL_PER_TURN', NULL, NULL);
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_FOOD_GRANT_HUNGRY', 'AbilityType', 'ABILITY_CIVVI_HUNGRY'),
('CIVVI_FOOD_HUNGRY_STRENGTH', 'Amount', '-5'),
('CIVVI_FOOD_HUNGRY_HEALING_ENEMY', 'Type', 'ENEMY'), ('CIVVI_FOOD_HUNGRY_HEALING_NEUTRAL', 'Type', 'NEUTRAL');
-- Take away exactly what the land gives for free: 5 a turn in enemy land, 10 in neutral land.
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'CIVVI_FOOD_HUNGRY_HEALING_ENEMY', 'Amount', '-' || Value FROM GlobalParameters WHERE Name = 'COMBAT_HEAL_LAND_ENEMY'
UNION ALL
SELECT 'CIVVI_FOOD_HUNGRY_HEALING_NEUTRAL', 'Amount', '-' || Value FROM GlobalParameters WHERE Name = 'COMBAT_HEAL_LAND_NEUTRAL';
INSERT INTO ModifierStrings (ModifierId, Context, Text) VALUES
('CIVVI_FOOD_HUNGRY_STRENGTH', 'Preview', 'LOC_CIVVI_FOOD_HUNGRY_PREVIEW');
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
('ABILITY_CIVVI_HUNGRY', 'CIVVI_FOOD_HUNGRY_STRENGTH'),
('ABILITY_CIVVI_HUNGRY', 'CIVVI_FOOD_HUNGRY_HEALING_ENEMY'), ('ABILITY_CIVVI_HUNGRY', 'CIVVI_FOOD_HUNGRY_HEALING_NEUTRAL');
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES ('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_FOOD_GRANT_HUNGRY');

-- 5. Commerce raiding: foreign routes earn 3 more gold, raiders plunder 50% more.
-- OR IGNORE: WarCaravans.sql adds the same raider ability.
INSERT OR IGNORE INTO Modifiers (ModifierId, ModifierType) VALUES
('CIVVI_FOREIGN_ROUTE_GOLD', 'MODIFIER_PLAYER_ADJUST_TRADE_ROUTE_YIELD_FOR_INTERNATIONAL'),
('CIVVI_RAIDER_PLUNDER', 'MODIFIER_PLAYER_UNIT_ADJUST_PLUNDER_YIELDS');
INSERT OR IGNORE INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_FOREIGN_ROUTE_GOLD', 'YieldType', 'YIELD_GOLD'),
('CIVVI_FOREIGN_ROUTE_GOLD', 'Amount', '3'),
('CIVVI_RAIDER_PLUNDER', 'Amount', '50');
INSERT OR IGNORE INTO TraitModifiers (TraitType, ModifierId) VALUES
('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_FOREIGN_ROUTE_GOLD');
INSERT OR IGNORE INTO Types (Type, Kind) VALUES ('ABILITY_CIVVI_RAIDER', 'KIND_ABILITY');
INSERT OR IGNORE INTO TypeTags (Type, Tag) VALUES
('ABILITY_CIVVI_RAIDER', 'CLASS_NAVAL_RAIDER'), ('ABILITY_CIVVI_RAIDER', 'CLASS_LIGHT_CAVALRY');
INSERT OR IGNORE INTO UnitAbilities (UnitAbilityType, Name, Description) VALUES
('ABILITY_CIVVI_RAIDER', 'LOC_ABILITY_CIVVI_RAIDER_NAME', 'LOC_ABILITY_CIVVI_RAIDER_DESCRIPTION');
INSERT OR IGNORE INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
('ABILITY_CIVVI_RAIDER', 'CIVVI_RAIDER_PLUNDER');

-- 6. Pontoon bridges: a water improvement built by Military Engineers, one charge per tile, also outside borders.
-- Ships should still sail through. Land units still embark on the bridge tile, but pay no embark or disembark cost.
INSERT INTO Types (Type, Kind) VALUES ('IMPROVEMENT_CIVVI_PONTOON_BRIDGE', 'KIND_IMPROVEMENT');
INSERT INTO Improvements (ImprovementType, Name, Description, Icon, PrereqTech, Buildable, PlunderType,
  CanBuildOutsideTerritory, Domain, Workable) VALUES
('IMPROVEMENT_CIVVI_PONTOON_BRIDGE', 'LOC_IMPROVEMENT_CIVVI_PONTOON_BRIDGE_NAME',
 'LOC_IMPROVEMENT_CIVVI_PONTOON_BRIDGE_DESCRIPTION', 'ICON_IMPROVEMENT_FORT', 'TECH_MILITARY_ENGINEERING', 1,
 'NO_PLUNDER', 1, 'DOMAIN_SEA', 0);
INSERT INTO Improvement_ValidTerrains (ImprovementType, TerrainType) VALUES
('IMPROVEMENT_CIVVI_PONTOON_BRIDGE', 'TERRAIN_COAST');
INSERT INTO Improvement_ValidBuildUnits (ImprovementType, UnitType) VALUES
('IMPROVEMENT_CIVVI_PONTOON_BRIDGE', 'UNIT_MILITARY_ENGINEER');
-- Any player's land unit on or next to a bridge crosses the shore freely, cliffs included.
-- Same pattern as Better Balanced Game's Golden Gate Bridge cliff fix.
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
('CIVVI_REQUIRES_NEAR_BRIDGE', 'REQUIREMENT_PLOT_ADJACENT_IMPROVEMENT_TYPE_MATCHES'),
('CIVVI_REQUIRES_BRIDGE_LAND_UNIT', 'REQUIREMENT_UNIT_DOMAIN_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_REQUIRES_NEAR_BRIDGE', 'ImprovementType', 'IMPROVEMENT_CIVVI_PONTOON_BRIDGE'),
('CIVVI_REQUIRES_NEAR_BRIDGE', 'MinRange', '0'), ('CIVVI_REQUIRES_NEAR_BRIDGE', 'MaxRange', '1'),
('CIVVI_REQUIRES_BRIDGE_LAND_UNIT', 'UnitDomain', 'DOMAIN_LAND');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('CIVVI_LAND_UNIT_NEAR_BRIDGE', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('CIVVI_LAND_UNIT_NEAR_BRIDGE', 'CIVVI_REQUIRES_NEAR_BRIDGE'),
('CIVVI_LAND_UNIT_NEAR_BRIDGE', 'CIVVI_REQUIRES_BRIDGE_LAND_UNIT');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
('CIVVI_BRIDGE_SHORES', 'MODIFIER_ALL_UNITS_ATTACH_MODIFIER', 'CIVVI_LAND_UNIT_NEAR_BRIDGE'),
('CIVVI_BRIDGE_CLIFFS', 'MODIFIER_ALL_UNITS_ATTACH_MODIFIER', 'CIVVI_LAND_UNIT_NEAR_BRIDGE');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_BRIDGE_SHORES', 'ModifierId', 'AMPHIBIOUS_BONUS_IGNORE_SHORES'),
('CIVVI_BRIDGE_CLIFFS', 'ModifierId', 'COMMANDO_BONUS_IGNORE_CLIFF_WALLS');
INSERT INTO GameModifiers (ModifierId) VALUES ('CIVVI_BRIDGE_SHORES'), ('CIVVI_BRIDGE_CLIFFS');

-- 7. Field medics: the existing Medic arrives at Military Training and starts weak.
-- Each copy costs more, so armies cannot be padded with cheap medics late in the game.
UPDATE Units SET PrereqTech=NULL, PrereqCivic='CIVIC_MILITARY_TRAINING', Cost=110, Maintenance=2,
  CostProgressionModel='COST_PROGRESSION_PREVIOUS_COPIES', CostProgressionParam1=15
WHERE UnitType='UNIT_MEDIC';
-- Rams and siege towers used to upgrade into the Medic. Skip it, so an early Medic does not make them obsolete.
UPDATE UnitUpgrades SET UpgradeUnit='UNIT_SUPPLY_CONVOY'
WHERE UpgradeUnit='UNIT_MEDIC' AND Unit IN ('UNIT_BATTERING_RAM', 'UNIT_SIEGE_TOWER');
-- Healing a turn: 5 within one tile, plus 5 on the medic's own tile, plus 10 within one tile from Military Science.
-- Two medics do not add up. Supply Convoys share these numbers.
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
('CIVVI_REQUIRES_SAME_TILE', 'REQUIREMENT_PLOT_ADJACENT_TO_OWNER'),
('CIVVI_REQUIRES_MODERN_MEDICINE', 'REQUIREMENT_PLAYER_HAS_TECHNOLOGY');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_REQUIRES_SAME_TILE', 'MinDistance', '0'), ('CIVVI_REQUIRES_SAME_TILE', 'MaxDistance', '0'),
('CIVVI_REQUIRES_MODERN_MEDICINE', 'TechnologyType', 'TECH_MILITARY_SCIENCE');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('CIVVI_MEDIC_SAME_TILE', 'REQUIREMENTSET_TEST_ALL'), ('CIVVI_MEDIC_MODERN', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('CIVVI_MEDIC_SAME_TILE', 'CIVVI_REQUIRES_SAME_TILE'),
('CIVVI_MEDIC_MODERN', 'ADJACENT_UNIT_REQUIREMENT'), ('CIVVI_MEDIC_MODERN', 'CIVVI_REQUIRES_MODERN_MEDICINE');
UPDATE ModifierArguments SET Value='5' WHERE ModifierId='MEDIC_INCREASE_HEAL_RATE' AND Name='Amount';
UPDATE Modifiers SET SubjectStackLimit=1 WHERE ModifierId='MEDIC_INCREASE_HEAL_RATE';
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId, SubjectStackLimit) VALUES
('CIVVI_MEDIC_SAME_TILE_HEAL', 'MODIFIER_PLAYER_UNITS_ADJUST_HEAL_PER_TURN', 'CIVVI_MEDIC_SAME_TILE', 1),
('CIVVI_MEDIC_MODERN_HEAL', 'MODIFIER_PLAYER_UNITS_ADJUST_HEAL_PER_TURN', 'CIVVI_MEDIC_MODERN', 1);
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_MEDIC_SAME_TILE_HEAL', 'Type', 'ALL'), ('CIVVI_MEDIC_SAME_TILE_HEAL', 'Amount', '5'),
('CIVVI_MEDIC_MODERN_HEAL', 'Type', 'ALL'), ('CIVVI_MEDIC_MODERN_HEAL', 'Amount', '10');
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
('ABILITY_MEDIC_HEAL', 'CIVVI_MEDIC_SAME_TILE_HEAL'), ('ABILITY_MEDIC_HEAL', 'CIVVI_MEDIC_MODERN_HEAL');
-- Better Balanced Game's Medic also gives nearby infantry +1 movement. Hold that back until Military Science.
-- Does nothing without Better Balanced Game.
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
SELECT DISTINCT m.SubjectRequirementSetId, 'CIVVI_REQUIRES_MODERN_MEDICINE'
FROM UnitAbilityModifiers a JOIN Modifiers m ON m.ModifierId=a.ModifierId
WHERE a.UnitAbilityType='BBG_MEDIC_MOVEMENT_AOE_MELEE_ANTICAV_RANGE_ABILITY' AND m.SubjectRequirementSetId IS NOT NULL;

-- 8. Tile pillaging gives health or gold only. Tiles that feed people or keep animals heal, everything else pays.
-- Healing tiles keep their amount (50). Districts and their buildings keep science, culture, faith and gold.
UPDATE Improvements SET PlunderType='PLUNDER_HEAL',
  PlunderAmount=(SELECT PlunderAmount FROM Improvements WHERE ImprovementType='IMPROVEMENT_FARM')
WHERE ImprovementType IN ('IMPROVEMENT_PASTURE', 'IMPROVEMENT_CAMP', 'IMPROVEMENT_PLANTATION');
UPDATE Improvements SET PlunderType='PLUNDER_GOLD',
  PlunderAmount=(SELECT PlunderAmount FROM Improvements WHERE ImprovementType='IMPROVEMENT_MINE')
WHERE PlunderType IN ('PLUNDER_FAITH', 'PLUNDER_SCIENCE', 'PLUNDER_CULTURE');

-- 9. War Caravans: connected cities gain Production, isolated cities lose it.
-- "Distant" means 10 or more tiles from your capital.
-- Any of your trade routes into a distant city pays the city that sent it Production for each kind
-- of strategic resource improved there. Later resources are worth more, so the value moves from
-- iron towns to oil towns. The payment is part of the route, so it ends when the route is plundered.
INSERT OR IGNORE INTO Requirements (RequirementId, RequirementType) VALUES
('CIVVI_WC_REQUIRES_DISTANT', 'REQUIREMENT_PLOT_NEAR_CAPITAL');
INSERT OR IGNORE INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_WC_REQUIRES_DISTANT', 'MinDistance', '10'),
('CIVVI_WC_REQUIRES_DISTANT', 'MaxDistance', '999');

CREATE TABLE CivviCaravanGoods (ResourceType TEXT PRIMARY KEY, Production INTEGER NOT NULL);
INSERT INTO CivviCaravanGoods (ResourceType, Production) VALUES
('RESOURCE_HORSES', 2), ('RESOURCE_IRON', 2), ('RESOURCE_NITER', 3), ('RESOURCE_COAL', 4),
('RESOURCE_OIL', 5), ('RESOURCE_ALUMINUM', 5), ('RESOURCE_URANIUM', 6);

INSERT INTO Requirements (RequirementId, RequirementType)
SELECT 'CIVVI_WC_REQUIRES_' || ResourceType, 'REQUIREMENT_CITY_HAS_RESOURCE_TYPE_IMPROVED' FROM CivviCaravanGoods;
INSERT INTO RequirementArguments (RequirementId, Name, Value)
SELECT 'CIVVI_WC_REQUIRES_' || ResourceType, 'ResourceType', ResourceType FROM CivviCaravanGoods;
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
SELECT 'CIVVI_WC_DISTANT_' || ResourceType, 'REQUIREMENTSET_TEST_ALL' FROM CivviCaravanGoods;
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
SELECT 'CIVVI_WC_DISTANT_' || ResourceType, 'CIVVI_WC_REQUIRES_DISTANT' FROM CivviCaravanGoods
UNION ALL
SELECT 'CIVVI_WC_DISTANT_' || ResourceType, 'CIVVI_WC_REQUIRES_' || ResourceType FROM CivviCaravanGoods;

-- The same effect gives Magnus his bonus for domestic routes ending in his city.
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
SELECT 'CIVVI_WC_GOODS_' || ResourceType, 'MODIFIER_PLAYER_CITIES_ADJUST_TRADE_ROUTE_YIELD_TO_OTHERS', 'CIVVI_WC_DISTANT_' || ResourceType
FROM CivviCaravanGoods;
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'CIVVI_WC_GOODS_' || ResourceType, 'YieldType', 'YIELD_PRODUCTION' FROM CivviCaravanGoods
UNION ALL
SELECT 'CIVVI_WC_GOODS_' || ResourceType, 'Amount', Production FROM CivviCaravanGoods
UNION ALL
SELECT 'CIVVI_WC_GOODS_' || ResourceType, 'Domestic', '1' FROM CivviCaravanGoods;
INSERT INTO TraitModifiers (TraitType, ModifierId)
SELECT 'TRAIT_LEADER_MAJOR_CIV', 'CIVVI_WC_GOODS_' || ResourceType FROM CivviCaravanGoods;
DROP TABLE CivviCaravanGoods;

-- The distant city gains too: 3 Production for each of your routes that arrives, 5 from the Industrial Era.
INSERT INTO Requirements (RequirementId, RequirementType, Inverse) VALUES
('CIVVI_WC_REQUIRES_HUMAN', 'REQUIREMENT_PLAYER_IS_HUMAN', 0),
('CIVVI_WC_REQUIRES_CLASSICAL', 'REQUIREMENT_GAME_ERA_ATLEAST_EXPANSION', 0),
('CIVVI_WC_REQUIRES_INDUSTRIAL', 'REQUIREMENT_GAME_ERA_ATLEAST_EXPANSION', 0),
('CIVVI_WC_REQUIRES_5_POP', 'REQUIREMENT_CITY_HAS_X_POPULATION', 0),
('CIVVI_WC_REQUIRES_NO_PALACE', 'REQUIREMENT_CITY_HAS_BUILDING', 1);
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_WC_REQUIRES_CLASSICAL', 'EraType', 'ERA_CLASSICAL'),
('CIVVI_WC_REQUIRES_INDUSTRIAL', 'EraType', 'ERA_INDUSTRIAL'),
('CIVVI_WC_REQUIRES_5_POP', 'Amount', '5'),
('CIVVI_WC_REQUIRES_NO_PALACE', 'BuildingType', 'BUILDING_PALACE'),
('CIVVI_WC_REQUIRES_NO_PALACE', 'MustBeFunctioning', '0');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('CIVVI_WC_DISTANT_CITY', 'REQUIREMENTSET_TEST_ALL'),
('CIVVI_WC_FROM_INDUSTRIAL', 'REQUIREMENTSET_TEST_ALL'),
('CIVVI_WC_HUMAN_FROM_CLASSICAL', 'REQUIREMENTSET_TEST_ALL'),
('CIVVI_WC_GROWN_CITY', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('CIVVI_WC_DISTANT_CITY', 'CIVVI_WC_REQUIRES_DISTANT'),
('CIVVI_WC_FROM_INDUSTRIAL', 'CIVVI_WC_REQUIRES_INDUSTRIAL'),
('CIVVI_WC_HUMAN_FROM_CLASSICAL', 'CIVVI_WC_REQUIRES_HUMAN'),
('CIVVI_WC_HUMAN_FROM_CLASSICAL', 'CIVVI_WC_REQUIRES_CLASSICAL'),
('CIVVI_WC_GROWN_CITY', 'CIVVI_WC_REQUIRES_5_POP'),
('CIVVI_WC_GROWN_CITY', 'CIVVI_WC_REQUIRES_NO_PALACE');
INSERT INTO Modifiers (ModifierId, ModifierType, OwnerRequirementSetId, SubjectRequirementSetId) VALUES
('CIVVI_WC_ARRIVAL', 'MODIFIER_PLAYER_CITIES_ADJUST_TRADE_ROUTE_YIELD_FROM_OTHERS', NULL, 'CIVVI_WC_DISTANT_CITY'),
('CIVVI_WC_ARRIVAL_LATE', 'MODIFIER_PLAYER_CITIES_ADJUST_TRADE_ROUTE_YIELD_FROM_OTHERS', 'CIVVI_WC_FROM_INDUSTRIAL', 'CIVVI_WC_DISTANT_CITY'),
('CIVVI_WC_ISOLATED', 'MODIFIER_PLAYER_CITIES_ADJUST_CITY_YIELD_MODIFIER', 'CIVVI_WC_HUMAN_FROM_CLASSICAL', 'CIVVI_WC_GROWN_CITY');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_WC_ARRIVAL', 'YieldType', 'YIELD_PRODUCTION'), ('CIVVI_WC_ARRIVAL', 'Amount', '3'),
('CIVVI_WC_ARRIVAL', 'Domestic', '1'),
('CIVVI_WC_ARRIVAL_LATE', 'YieldType', 'YIELD_PRODUCTION'), ('CIVVI_WC_ARRIVAL_LATE', 'Amount', '2'),
('CIVVI_WC_ARRIVAL_LATE', 'Domestic', '1'),
-- Isolation: every city except the capital loses 15% Production, from the Classical Era of the game and
-- from 5 population. Data cannot see routes, so connected cities show it too. The routes above pay back
-- more than it takes. Human players only.
('CIVVI_WC_ISOLATED', 'YieldType', 'YIELD_PRODUCTION'), ('CIVVI_WC_ISOLATED', 'Amount', '-15');
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_WC_ARRIVAL'),
('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_WC_ARRIVAL_LATE'),
('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_WC_ISOLATED');

-- One extra trade route each at Foreign Trade, Medieval Faires and Colonialism.
INSERT INTO Modifiers (ModifierId, ModifierType) VALUES
('CIVVI_WC_CAPACITY_1', 'MODIFIER_PLAYER_ADJUST_TRADE_ROUTE_CAPACITY'),
('CIVVI_WC_CAPACITY_2', 'MODIFIER_PLAYER_ADJUST_TRADE_ROUTE_CAPACITY'),
('CIVVI_WC_CAPACITY_3', 'MODIFIER_PLAYER_ADJUST_TRADE_ROUTE_CAPACITY'),
('CIVVI_WC_PLUNDER', 'MODIFIER_PLAYER_UNITS_ADJUST_PLUNDER_YIELDS');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_WC_CAPACITY_1', 'Amount', '1'),
('CIVVI_WC_CAPACITY_2', 'Amount', '1'),
('CIVVI_WC_CAPACITY_3', 'Amount', '1'),
('CIVVI_WC_PLUNDER', 'Amount', '50');
INSERT INTO CivicModifiers (CivicType, ModifierId) VALUES
('CIVIC_FOREIGN_TRADE', 'CIVVI_WC_CAPACITY_1'),
('CIVIC_MEDIEVAL_FAIRES', 'CIVVI_WC_CAPACITY_2'),
('CIVIC_COLONIALISM', 'CIVVI_WC_CAPACITY_3');
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_WC_PLUNDER');

-- Traders start at half cost and their cost rises half as much over the game. The minimum length of a
-- route drops by 10 turns before game speed is applied. Trader pace is fixed by the game: one tile a turn
-- on a route, whatever its Movement.
UPDATE Units SET Cost = 20, CostProgressionParam1 = 200 WHERE UnitType = 'UNIT_TRADER';
UPDATE GlobalParameters SET Value = '10' WHERE Name = 'TRADE_ROUTE_TURN_DURATION_BASE';

-- Raiders plunder 100% more in total: 50% above and 50% here. This is the same ability as in
-- CommerceRaiding.sql, so having both options on does not add it twice.
INSERT OR IGNORE INTO Types (Type, Kind) VALUES ('ABILITY_CIVVI_RAIDER', 'KIND_ABILITY');
INSERT OR IGNORE INTO TypeTags (Type, Tag) VALUES
('ABILITY_CIVVI_RAIDER', 'CLASS_NAVAL_RAIDER'), ('ABILITY_CIVVI_RAIDER', 'CLASS_LIGHT_CAVALRY');
INSERT OR IGNORE INTO UnitAbilities (UnitAbilityType, Name, Description) VALUES
('ABILITY_CIVVI_RAIDER', 'LOC_ABILITY_CIVVI_RAIDER_NAME', 'LOC_ABILITY_CIVVI_RAIDER_DESCRIPTION');
INSERT OR IGNORE INTO Modifiers (ModifierId, ModifierType) VALUES
('CIVVI_RAIDER_PLUNDER', 'MODIFIER_PLAYER_UNIT_ADJUST_PLUNDER_YIELDS');
INSERT OR IGNORE INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_RAIDER_PLUNDER', 'Amount', '50');
INSERT OR IGNORE INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
('ABILITY_CIVVI_RAIDER', 'CIVVI_RAIDER_PLUNDER');

-- 10. Caravans Haul Ore: a distant mine fills the stockpile only while a caravan from the capital visits.
-- "Distant" means 10 or more tiles from your capital. Human players only; computer players keep the
-- normal rule. CaravanOreRates.sql belongs to this option too.
-- The game's data cannot ask where a trade route starts or ends. A Trader can only start a route from the
-- city it stands in, and it always finishes back there. So a Trader built in the capital, which cannot be
-- moved to another city, is always on a route that starts and ends at the capital.
INSERT OR IGNORE INTO Requirements (RequirementId, RequirementType) VALUES
('CIVVI_WC_REQUIRES_DISTANT', 'REQUIREMENT_PLOT_NEAR_CAPITAL');
INSERT OR IGNORE INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_WC_REQUIRES_DISTANT', 'MinDistance', '10'),
('CIVVI_WC_REQUIRES_DISTANT', 'MaxDistance', '999');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
('CIVVI_ORE_REQUIRES_HUMAN', 'REQUIREMENT_PLAYER_IS_HUMAN'),
('CIVVI_ORE_REQUIRES_TRADER', 'REQUIREMENT_UNIT_TYPE_MATCHES'),
('CIVVI_ORE_REQUIRES_CARAVAN_NEAR', 'REQUIREMENT_PLOT_ADJACENT_TO_OWNER');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_ORE_REQUIRES_TRADER', 'UnitType', 'UNIT_TRADER'),
('CIVVI_ORE_REQUIRES_CARAVAN_NEAR', 'MinDistance', '0'),
('CIVVI_ORE_REQUIRES_CARAVAN_NEAR', 'MaxDistance', '3');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('CIVVI_ORE_HUMAN', 'REQUIREMENTSET_TEST_ALL'),
('CIVVI_ORE_TRADER', 'REQUIREMENTSET_TEST_ALL'),
('CIVVI_ORE_DISTANT_CITY', 'REQUIREMENTSET_TEST_ALL'),
('CIVVI_ORE_VISITED_CITY', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('CIVVI_ORE_HUMAN', 'CIVVI_ORE_REQUIRES_HUMAN'),
('CIVVI_ORE_TRADER', 'CIVVI_ORE_REQUIRES_TRADER'),
('CIVVI_ORE_DISTANT_CITY', 'CIVVI_WC_REQUIRES_DISTANT'),
('CIVVI_ORE_VISITED_CITY', 'CIVVI_WC_REQUIRES_DISTANT'),
('CIVVI_ORE_VISITED_CITY', 'CIVVI_ORE_REQUIRES_CARAVAN_NEAR');

INSERT INTO Types (Type, Kind) VALUES ('ABILITY_CIVVI_CARAVAN', 'KIND_ABILITY');
INSERT INTO TypeTags (Type, Tag) VALUES ('ABILITY_CIVVI_CARAVAN', 'CLASS_TRADER');
INSERT INTO UnitAbilities (UnitAbilityType, Name, Description, Inactive) VALUES
('ABILITY_CIVVI_CARAVAN', 'LOC_ABILITY_CIVVI_CARAVAN_NAME', 'LOC_ABILITY_CIVVI_CARAVAN_DESCRIPTION', 1);

-- IDLE: every improved strategic resource of a distant city sends 2 less a turn, which leaves 0.
-- GRANT: the Palace marks Traders built in its city as royal caravans.
-- VISIT: a royal caravan within 3 tiles makes the city send 6 a turn. Two caravans do not add up.
INSERT INTO Modifiers (ModifierId, ModifierType, OwnerRequirementSetId, SubjectRequirementSetId, SubjectStackLimit) VALUES
('CIVVI_ORE_IDLE', 'MODIFIER_PLAYER_CITIES_ATTACH_MODIFIER', 'CIVVI_ORE_HUMAN', 'CIVVI_ORE_DISTANT_CITY', NULL),
('CIVVI_ORE_IDLE_AMOUNT', 'MODIFIER_SINGLE_CITY_ADJUST_EXTRA_ACCUMULATION', NULL, NULL, NULL),
('CIVVI_ORE_GRANT', 'MODIFIER_SINGLE_CITY_GRANT_ABILITY_FOR_TRAINED_UNITS', 'CIVVI_ORE_HUMAN', 'CIVVI_ORE_TRADER', NULL),
('CIVVI_ORE_VISIT', 'MODIFIER_PLAYER_CITIES_ATTACH_MODIFIER', NULL, 'CIVVI_ORE_VISITED_CITY', 1),
('CIVVI_ORE_VISIT_AMOUNT', 'MODIFIER_SINGLE_CITY_ADJUST_EXTRA_ACCUMULATION', NULL, NULL, NULL);
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_ORE_IDLE', 'ModifierId', 'CIVVI_ORE_IDLE_AMOUNT'),
('CIVVI_ORE_IDLE_AMOUNT', 'Amount', '-2'),
('CIVVI_ORE_GRANT', 'AbilityType', 'ABILITY_CIVVI_CARAVAN'),
('CIVVI_ORE_VISIT', 'ModifierId', 'CIVVI_ORE_VISIT_AMOUNT'),
('CIVVI_ORE_VISIT_AMOUNT', 'Amount', '6');
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
('ABILITY_CIVVI_CARAVAN', 'CIVVI_ORE_VISIT');
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_ORE_IDLE');
INSERT INTO BuildingModifiers (BuildingType, ModifierId) VALUES
('BUILDING_PALACE', 'CIVVI_ORE_GRANT');

-- Hide the button that moves a Trader to another city, so a royal caravan cannot be based on the frontier.
UPDATE UnitOperations SET VisibleInUI = 0 WHERE OperationType = 'UNITOPERATION_TELEPORT_TO_CITY';

-- Part of Caravans Haul Ore. Every improved strategic resource gives 2 a turn for every player, so taking
-- away 2 leaves exactly 0. Without this, Coal, Oil, Aluminum and Uranium would still leak 1 a turn.
-- Gathering Storm only: other rules have no such table. Kept apart so an error here stops nothing else.
UPDATE Resource_Consumption SET ImprovedExtractionRate = 2 WHERE ImprovedExtractionRate > 2;

-- 11. Early Forts and Engineers: field works from the Classical Era.
-- Better Balanced Game already moves Military Engineers to Engineering and gives them 3 charges, but asks
-- only for a Barracks or Stable. Here they need an Armory again, and the Armory comes with the same tech.
UPDATE Buildings SET PrereqTech = 'TECH_ENGINEERING', PrereqCivic = NULL, Cost = 110 WHERE BuildingType = 'BUILDING_ARMORY';
UPDATE Units SET PrereqTech = 'TECH_ENGINEERING', PrereqCivic = NULL, Cost = 120 WHERE UnitType = 'UNIT_MILITARY_ENGINEER';
DELETE FROM Unit_BuildingPrereqs WHERE Unit = 'UNIT_MILITARY_ENGINEER';
INSERT INTO Unit_BuildingPrereqs (Unit, PrereqBuilding) VALUES ('UNIT_MILITARY_ENGINEER', 'BUILDING_ARMORY');

-- Forts come with Engineering. Forts and airstrips can already stand outside borders in the base game;
-- the last line only makes sure of it. Airstrips stay at Flight, and forts keep their terrain rules.
UPDATE Improvements SET PrereqTech = 'TECH_ENGINEERING', PrereqCivic = NULL WHERE ImprovementType = 'IMPROVEMENT_FORT';
UPDATE Improvements SET CanBuildOutsideTerritory = 1 WHERE ImprovementType IN ('IMPROVEMENT_FORT', 'IMPROVEMENT_AIRSTRIP');

-- 12. Stronger flanking: 3 strength for each friendly unit next to the target, up from 2.
-- Better Balanced Game leaves this value alone. The support bonus stays at 2, so surrounding beats lining up.
-- Both bonuses still start with Military Tradition.
UPDATE GlobalParameters SET Value = '3' WHERE Name = 'COMBAT_FLANKING_BONUS_MODIFIER';

-- 13. Sharp-eyed Scouts: the Scout and its unique versions see 3 tiles, up from 2.
-- Better Balanced Game already gives every later recon unit more sight and leaves only the Scout at 2.
UPDATE Units SET BaseSightRange = 3 WHERE PromotionClass = 'PROMOTION_CLASS_RECON' AND BaseSightRange < 3;

-- 14. Cheap Spearmen: 50 production, down from 65. The Hoplite keeps the same price as the Spearman.
UPDATE Units SET Cost = 50 WHERE Cost > 50 AND (UnitType = 'UNIT_SPEARMAN'
OR UnitType IN (SELECT CivUniqueUnitType FROM UnitReplaces WHERE ReplacesUnitType = 'UNIT_SPEARMAN'));

-- Better Balanced Game gives the other early units -5 against cities until their player reaches the Classical
-- Era, but not Spearmen. At 50 production they would be the best early rush, so they get the same -5.
-- Without Better Balanced Game the tag does not exist and nothing is added.
INSERT OR IGNORE INTO TypeTags (Type, Tag)
SELECT u.UnitType, t.Tag FROM Units u JOIN Tags t ON t.Tag = 'CLASS_MALUS_CITY_CENTER'
WHERE u.UnitType = 'UNIT_SPEARMAN'
OR u.UnitType IN (SELECT CivUniqueUnitType FROM UnitReplaces WHERE ReplacesUnitType = 'UNIT_SPEARMAN');

-- 15. Cavalry raids: mounted units get -5 when they attack cities, encampments and units in forts.
-- Mounted means light and heavy cavalry from before the Modern Era. Tanks and helicopters are exempt.
INSERT INTO Tags (Tag, Vocabulary) VALUES ('CLASS_CIVVI_MOUNTED', 'ABILITY_CLASS');
INSERT INTO TypeTags (Type, Tag)
SELECT UnitType, 'CLASS_CIVVI_MOUNTED' FROM Units
WHERE PromotionClass IN ('PROMOTION_CLASS_LIGHT_CAVALRY', 'PROMOTION_CLASS_HEAVY_CAVALRY')
AND COALESCE(PrereqTech, '') NOT IN (SELECT TechnologyType FROM Technologies
WHERE EraType NOT IN ('ERA_ANCIENT', 'ERA_CLASSICAL', 'ERA_MEDIEVAL', 'ERA_RENAISSANCE', 'ERA_INDUSTRIAL'));
-- Better Balanced Game gives chariots -5 against cities until the Classical Era. Ours replaces it, so they never add up.
DELETE FROM TypeTags WHERE Tag = 'CLASS_MALUS_CITY_CENTER'
AND Type IN (SELECT Type FROM TypeTags WHERE Tag = 'CLASS_CIVVI_MOUNTED');

-- Cities and encampments: on the mounted unit itself.
INSERT INTO Types (Type, Kind) VALUES
('ABILITY_CIVVI_MOUNTED', 'KIND_ABILITY'), ('ABILITY_CIVVI_FORT_VS_MOUNTED', 'KIND_ABILITY');
INSERT INTO TypeTags (Type, Tag) VALUES
('ABILITY_CIVVI_MOUNTED', 'CLASS_CIVVI_MOUNTED'), ('ABILITY_CIVVI_FORT_VS_MOUNTED', 'CLASS_ALL_COMBAT_UNITS');
INSERT INTO UnitAbilities (UnitAbilityType, Name, Description) VALUES
('ABILITY_CIVVI_MOUNTED', 'LOC_ABILITY_CIVVI_MOUNTED_NAME', 'LOC_ABILITY_CIVVI_MOUNTED_DESCRIPTION'),
('ABILITY_CIVVI_FORT_VS_MOUNTED', NULL, NULL);
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('CIVVI_ATTACKING_CITY', 'REQUIREMENTSET_TEST_ALL'), ('CIVVI_FORT_VS_MOUNTED', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('CIVVI_ATTACKING_CITY', 'PLAYER_IS_ATTACKER_REQUIREMENTS'),
('CIVVI_ATTACKING_CITY', 'OPPONENT_IS_DISTRICT');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
('CIVVI_MOUNTED_VS_CITY', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', 'CIVVI_ATTACKING_CITY'),
('CIVVI_FORT_VS_MOUNTED', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', 'CIVVI_FORT_VS_MOUNTED');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_MOUNTED_VS_CITY', 'Amount', '-5'), ('CIVVI_FORT_VS_MOUNTED', 'Amount', '5');
INSERT INTO ModifierStrings (ModifierId, Context, Text) VALUES
('CIVVI_MOUNTED_VS_CITY', 'Preview', 'LOC_CIVVI_MOUNTED_VS_CITY_PREVIEW'),
('CIVVI_FORT_VS_MOUNTED', 'Preview', 'LOC_CIVVI_FORT_VS_MOUNTED_PREVIEW');
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
('ABILITY_CIVVI_MOUNTED', 'CIVVI_MOUNTED_VS_CITY'), ('ABILITY_CIVVI_FORT_VS_MOUNTED', 'CIVVI_FORT_VS_MOUNTED');

-- The game has no test for "the enemy stands in a fort", so the bonus sits on the defender: every combat unit
-- carries a hidden ability that only counts while it defends on a tile with a defensive improvement.
-- That covers Forts, Roman Forts, the Great Wall, the Pa and the Alcazar. OR IGNORE: SiegeForts.sql adds the same rows.
INSERT OR IGNORE INTO Requirements (RequirementId, RequirementType)
SELECT 'CIVVI_REQUIRES_IN_' || ImprovementType, 'REQUIREMENT_PLOT_IMPROVEMENT_TYPE_MATCHES' FROM Improvements WHERE DefenseModifier > 0;
INSERT OR IGNORE INTO RequirementArguments (RequirementId, Name, Value)
SELECT 'CIVVI_REQUIRES_IN_' || ImprovementType, 'ImprovementType', ImprovementType FROM Improvements WHERE DefenseModifier > 0;
INSERT OR IGNORE INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('CIVVI_IN_FORT', 'REQUIREMENTSET_TEST_ANY');
INSERT OR IGNORE INTO RequirementSetRequirements (RequirementSetId, RequirementId)
SELECT 'CIVVI_IN_FORT', 'CIVVI_REQUIRES_IN_' || ImprovementType FROM Improvements WHERE DefenseModifier > 0;
INSERT OR IGNORE INTO Requirements (RequirementId, RequirementType) VALUES
('CIVVI_REQUIRES_IN_FORT', 'REQUIREMENT_REQUIREMENTSET_IS_MET');
INSERT OR IGNORE INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_REQUIRES_IN_FORT', 'RequirementSetId', 'CIVVI_IN_FORT');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
('CIVVI_REQUIRES_OPPONENT_MOUNTED', 'REQUIREMENT_OPPONENT_UNIT_TAG_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_REQUIRES_OPPONENT_MOUNTED', 'Tag', 'CLASS_CIVVI_MOUNTED');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('CIVVI_FORT_VS_MOUNTED', 'PLAYER_IS_DEFENDER_REQUIREMENTS'),
('CIVVI_FORT_VS_MOUNTED', 'CIVVI_REQUIRES_IN_FORT'),
('CIVVI_FORT_VS_MOUNTED', 'CIVVI_REQUIRES_OPPONENT_MOUNTED');

-- 16. Siege breaks forts: siege units hit units in forts at full strength.
-- They normally lose 17 strength against any unit, which makes them weaker than archers against a fort.
-- Here the defender loses 17 instead, which cancels that. The fort's own defence still counts.
INSERT INTO Types (Type, Kind) VALUES
('ABILITY_CIVVI_FORT_BREAKER', 'KIND_ABILITY'), ('ABILITY_CIVVI_FORT_VS_SIEGE', 'KIND_ABILITY');
INSERT INTO TypeTags (Type, Tag) VALUES
('ABILITY_CIVVI_FORT_BREAKER', 'CLASS_SIEGE'), ('ABILITY_CIVVI_FORT_VS_SIEGE', 'CLASS_ALL_COMBAT_UNITS');
-- Fort Breaker is only the text on the siege unit; the other ability does the work.
INSERT INTO UnitAbilities (UnitAbilityType, Name, Description) VALUES
('ABILITY_CIVVI_FORT_BREAKER', 'LOC_ABILITY_CIVVI_FORT_BREAKER_NAME', 'LOC_ABILITY_CIVVI_FORT_BREAKER_DESCRIPTION'),
('ABILITY_CIVVI_FORT_VS_SIEGE', NULL, NULL);
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
('CIVVI_FORT_VS_SIEGE', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', 'CIVVI_FORT_VS_SIEGE');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES ('CIVVI_FORT_VS_SIEGE', 'Amount', '-17');
INSERT INTO ModifierStrings (ModifierId, Context, Text) VALUES
('CIVVI_FORT_VS_SIEGE', 'Preview', 'LOC_CIVVI_FORT_VS_SIEGE_PREVIEW');
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES ('ABILITY_CIVVI_FORT_VS_SIEGE', 'CIVVI_FORT_VS_SIEGE');

-- The game has no test for "the enemy stands in a fort", so the penalty sits on the defender: every combat unit
-- carries a hidden ability that only counts while it defends on a tile with a defensive improvement.
-- That covers Forts, Roman Forts, the Great Wall, the Pa and the Alcazar. OR IGNORE: Cavalry.sql adds the same rows.
INSERT OR IGNORE INTO Requirements (RequirementId, RequirementType)
SELECT 'CIVVI_REQUIRES_IN_' || ImprovementType, 'REQUIREMENT_PLOT_IMPROVEMENT_TYPE_MATCHES' FROM Improvements WHERE DefenseModifier > 0;
INSERT OR IGNORE INTO RequirementArguments (RequirementId, Name, Value)
SELECT 'CIVVI_REQUIRES_IN_' || ImprovementType, 'ImprovementType', ImprovementType FROM Improvements WHERE DefenseModifier > 0;
INSERT OR IGNORE INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('CIVVI_IN_FORT', 'REQUIREMENTSET_TEST_ANY');
INSERT OR IGNORE INTO RequirementSetRequirements (RequirementSetId, RequirementId)
SELECT 'CIVVI_IN_FORT', 'CIVVI_REQUIRES_IN_' || ImprovementType FROM Improvements WHERE DefenseModifier > 0;
INSERT OR IGNORE INTO Requirements (RequirementId, RequirementType) VALUES
('CIVVI_REQUIRES_IN_FORT', 'REQUIREMENT_REQUIREMENTSET_IS_MET');
INSERT OR IGNORE INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_REQUIRES_IN_FORT', 'RequirementSetId', 'CIVVI_IN_FORT');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('CIVVI_FORT_VS_SIEGE', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('CIVVI_FORT_VS_SIEGE', 'PLAYER_IS_DEFENDER_REQUIREMENTS'),
('CIVVI_FORT_VS_SIEGE', 'CIVVI_REQUIRES_IN_FORT'),
('CIVVI_FORT_VS_SIEGE', 'OPPONENT_SIEGE_REQUIREMENT');

-- 17. Field siege works (experiment, off by default): a Military Engineer builds a Battering Ram and a Siege Tower
-- from woods outside its own territory, one build charge each. Works in unowned and enemy land, because
-- nothing is placed on the map. The woods stay: data cannot remove them.
-- The button is a promotion. Like Apostles, engineers start with promotions to choose: one of each kind.
INSERT INTO Types (Type, Kind) VALUES
('PROMOTION_CLASS_CIVVI_ENGINEER', 'KIND_PROMOTION_CLASS'),
('PROMOTION_CIVVI_BUILD_RAM', 'KIND_PROMOTION'), ('PROMOTION_CIVVI_BUILD_TOWER', 'KIND_PROMOTION');
INSERT INTO UnitPromotionClasses (PromotionClassType, Name) VALUES
('PROMOTION_CLASS_CIVVI_ENGINEER', 'LOC_PROMOTION_CLASS_CIVVI_ENGINEER_NAME');
INSERT INTO UnitPromotions (UnitPromotionType, Name, Description, Level, PromotionClass) VALUES
('PROMOTION_CIVVI_BUILD_RAM', 'LOC_PROMOTION_CIVVI_BUILD_RAM_NAME', 'LOC_PROMOTION_CIVVI_BUILD_RAM_DESCRIPTION', 1, 'PROMOTION_CLASS_CIVVI_ENGINEER'),
('PROMOTION_CIVVI_BUILD_TOWER', 'LOC_PROMOTION_CIVVI_BUILD_TOWER_NAME', 'LOC_PROMOTION_CIVVI_BUILD_TOWER_DESCRIPTION', 1, 'PROMOTION_CLASS_CIVVI_ENGINEER');
UPDATE Units SET PromotionClass = 'PROMOTION_CLASS_CIVVI_ENGINEER', InitialLevel = 3, NumRandomChoices = 2
WHERE UnitType = 'UNIT_MILITARY_ENGINEER';

-- Where and when: in woods, outside the owner's territory, with the unit's own technology, before Military Science.
INSERT INTO Requirements (RequirementId, RequirementType, Inverse) VALUES
('CIVVI_REQUIRES_RAM_TECH', 'REQUIREMENT_PLAYER_HAS_TECHNOLOGY', 0),
('CIVVI_REQUIRES_TOWER_TECH', 'REQUIREMENT_PLAYER_HAS_TECHNOLOGY', 0),
('CIVVI_REQUIRES_NO_MILITARY_SCIENCE', 'REQUIREMENT_PLAYER_HAS_TECHNOLOGY', 1);
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_REQUIRES_NO_MILITARY_SCIENCE', 'TechnologyType', 'TECH_MILITARY_SCIENCE');
INSERT INTO RequirementArguments (RequirementId, Name, Value)
SELECT 'CIVVI_REQUIRES_RAM_TECH', 'TechnologyType', PrereqTech FROM Units WHERE UnitType = 'UNIT_BATTERING_RAM'
UNION ALL SELECT 'CIVVI_REQUIRES_TOWER_TECH', 'TechnologyType', PrereqTech FROM Units WHERE UnitType = 'UNIT_SIEGE_TOWER';
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('CIVVI_CAN_BUILD_RAM', 'REQUIREMENTSET_TEST_ALL'), ('CIVVI_CAN_BUILD_TOWER', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('CIVVI_CAN_BUILD_RAM', 'PLOT_IS_FOREST_REQUIREMENT'),
('CIVVI_CAN_BUILD_RAM', 'REQUIRES_UNIT_NOT_IN_OWNER_TERRITORY'),
('CIVVI_CAN_BUILD_RAM', 'CIVVI_REQUIRES_NO_MILITARY_SCIENCE'),
('CIVVI_CAN_BUILD_RAM', 'CIVVI_REQUIRES_RAM_TECH'),
('CIVVI_CAN_BUILD_TOWER', 'PLOT_IS_FOREST_REQUIREMENT'),
('CIVVI_CAN_BUILD_TOWER', 'REQUIRES_UNIT_NOT_IN_OWNER_TERRITORY'),
('CIVVI_CAN_BUILD_TOWER', 'CIVVI_REQUIRES_NO_MILITARY_SCIENCE'),
('CIVVI_CAN_BUILD_TOWER', 'CIVVI_REQUIRES_TOWER_TECH');

-- The unit comes from the same effect Great Generals use to raise one. RunOnce and Permanent as they have it,
-- so each promotion pays out once and the spent charge does not come back when the engineer moves on.
INSERT INTO Modifiers (ModifierId, ModifierType, RunOnce, Permanent, SubjectRequirementSetId) VALUES
('CIVVI_BUILD_RAM', 'MODIFIER_PLAYER_UNIT_GRANT_UNIT_WITH_EXPERIENCE', 1, 1, 'CIVVI_CAN_BUILD_RAM'),
('CIVVI_BUILD_RAM_CHARGE', 'MODIFIER_UNIT_ADJUST_BUILDER_CHARGES', 1, 1, 'CIVVI_CAN_BUILD_RAM'),
('CIVVI_BUILD_TOWER', 'MODIFIER_PLAYER_UNIT_GRANT_UNIT_WITH_EXPERIENCE', 1, 1, 'CIVVI_CAN_BUILD_TOWER'),
('CIVVI_BUILD_TOWER_CHARGE', 'MODIFIER_UNIT_ADJUST_BUILDER_CHARGES', 1, 1, 'CIVVI_CAN_BUILD_TOWER');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_BUILD_RAM', 'UnitType', 'UNIT_BATTERING_RAM'), ('CIVVI_BUILD_RAM', 'Experience', '0'),
('CIVVI_BUILD_RAM', 'UniqueOverride', '1'),
('CIVVI_BUILD_TOWER', 'UnitType', 'UNIT_SIEGE_TOWER'), ('CIVVI_BUILD_TOWER', 'Experience', '0'),
('CIVVI_BUILD_TOWER', 'UniqueOverride', '1'),
('CIVVI_BUILD_RAM_CHARGE', 'Amount', '-1'), ('CIVVI_BUILD_TOWER_CHARGE', 'Amount', '-1');
INSERT INTO UnitPromotionModifiers (UnitPromotionType, ModifierId) VALUES
('PROMOTION_CIVVI_BUILD_RAM', 'CIVVI_BUILD_RAM'), ('PROMOTION_CIVVI_BUILD_RAM', 'CIVVI_BUILD_RAM_CHARGE'),
('PROMOTION_CIVVI_BUILD_TOWER', 'CIVVI_BUILD_TOWER'), ('PROMOTION_CIVVI_BUILD_TOWER', 'CIVVI_BUILD_TOWER_CHARGE');

-- 18. The Commander: one trained leader who fights like the cavalry of the era, gives nearby land units +3
-- (a Great General gives +5) and recruits at barbarian camps. Needs an Armory.
INSERT INTO Types (Type, Kind) VALUES
('UNIT_CIVVI_COMMANDER', 'KIND_UNIT'),
('ABILITY_CIVVI_COMMANDER', 'KIND_ABILITY'), ('ABILITY_CIVVI_COMMANDER_STRENGTH', 'KIND_ABILITY');
INSERT INTO Tags (Tag, Vocabulary) VALUES ('CLASS_CIVVI_COMMANDER', 'ABILITY_CLASS');

-- Starts as a Horseman without the horses, and arrives with the Armory's technology.
-- The price rises with the game: about 250 in the Classical Era, 400 in the Industrial Era and 600 at the end.
INSERT INTO Units (UnitType, Name, Description, BaseSightRange, BaseMoves, Combat, Domain, FormationClass, PromotionClass,
  ZoneOfControl, Cost, CostProgressionModel, CostProgressionParam1, PurchaseYield, Maintenance, PrereqTech, AdvisorType)
SELECT 'UNIT_CIVVI_COMMANDER', 'LOC_UNIT_CIVVI_COMMANDER_NAME', 'LOC_UNIT_CIVVI_COMMANDER_DESCRIPTION',
  h.BaseSightRange, h.BaseMoves, h.Combat, h.Domain, h.FormationClass, h.PromotionClass,
  1, 180, 'COST_PROGRESSION_GAME_PROGRESS', 250, 'YIELD_GOLD', 4,
  (SELECT PrereqTech FROM Buildings WHERE BuildingType = 'BUILDING_ARMORY'), 'ADVISOR_CONQUEST'
FROM Units h WHERE h.UnitType = 'UNIT_HORSEMAN';
INSERT INTO Unit_BuildingPrereqs (Unit, PrereqBuilding) VALUES ('UNIT_CIVVI_COMMANDER', 'BUILDING_ARMORY');
INSERT INTO UnitAiInfos (UnitType, AiType) VALUES
('UNIT_CIVVI_COMMANDER', 'UNITAI_COMBAT'), ('UNIT_CIVVI_COMMANDER', 'UNITTYPE_LAND_COMBAT'),
('UNIT_CIVVI_COMMANDER', 'UNITTYPE_MELEE'), ('UNIT_CIVVI_COMMANDER', 'UNITTYPE_CAVALRY');
-- Light cavalry in every way: promotions, training bonuses and anti-cavalry weaknesses. If Cavalry Raids is on, that rule too.
INSERT INTO TypeTags (Type, Tag) VALUES
('UNIT_CIVVI_COMMANDER', 'CLASS_LIGHT_CAVALRY'), ('UNIT_CIVVI_COMMANDER', 'CLASS_CIVVI_COMMANDER'),
('ABILITY_CIVVI_COMMANDER', 'CLASS_CIVVI_COMMANDER');
INSERT OR IGNORE INTO TypeTags (Type, Tag)
SELECT 'UNIT_CIVVI_COMMANDER', Tag FROM Tags WHERE Tag = 'CLASS_CIVVI_MOUNTED';
INSERT INTO UnitAbilities (UnitAbilityType, Name, Description, Inactive, Permanent) VALUES
('ABILITY_CIVVI_COMMANDER', 'LOC_ABILITY_CIVVI_COMMANDER_NAME', 'LOC_ABILITY_CIVVI_COMMANDER_DESCRIPTION', 0, 1),
('ABILITY_CIVVI_COMMANDER_STRENGTH', 'LOC_UNIT_CIVVI_COMMANDER_NAME', 'LOC_ABILITY_CIVVI_COMMANDER_STRENGTH_DESCRIPTION', 1, 0);

-- Technologies used below, as "has it" and "does not have it yet". Read from the units, so other mods' changes carry over.
INSERT INTO Requirements (RequirementId, RequirementType, Inverse)
SELECT DISTINCT 'CIVVI_COMMANDER_HAS_' || PrereqTech, 'REQUIREMENT_PLAYER_HAS_TECHNOLOGY', 0 FROM Units WHERE PrereqTech IS NOT NULL AND UnitType IN
('UNIT_COURSER', 'UNIT_CAVALRY', 'UNIT_TANK', 'UNIT_MODERN_ARMOR', 'UNIT_SWORDSMAN', 'UNIT_MAN_AT_ARMS', 'UNIT_MUSKETMAN', 'UNIT_LINE_INFANTRY', 'UNIT_INFANTRY', 'UNIT_MECHANIZED_INFANTRY')
UNION SELECT DISTINCT 'CIVVI_COMMANDER_LACKS_' || PrereqTech, 'REQUIREMENT_PLAYER_HAS_TECHNOLOGY', 1 FROM Units WHERE PrereqTech IS NOT NULL AND UnitType IN
('UNIT_SWORDSMAN', 'UNIT_MAN_AT_ARMS', 'UNIT_MUSKETMAN', 'UNIT_LINE_INFANTRY', 'UNIT_INFANTRY', 'UNIT_MECHANIZED_INFANTRY');
INSERT INTO RequirementArguments (RequirementId, Name, Value)
SELECT RequirementId, 'TechnologyType', REPLACE(REPLACE(RequirementId, 'CIVVI_COMMANDER_HAS_', ''), 'CIVVI_COMMANDER_LACKS_', '')
FROM Requirements WHERE RequirementId LIKE 'CIVVI_COMMANDER_HAS_%' OR RequirementId LIKE 'CIVVI_COMMANDER_LACKS_%';

-- Strength and moves follow Horseman, Courser, Cavalry, Tank and Modern Armor. Each step adds the difference to the
-- one before, as soon as the player knows the technology. No upgrade to pay for.
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
SELECT 'CIVVI_COMMANDER_AGE_' || UnitType, 'REQUIREMENTSET_TEST_ALL' FROM Units
WHERE UnitType IN ('UNIT_COURSER', 'UNIT_CAVALRY', 'UNIT_TANK', 'UNIT_MODERN_ARMOR');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
SELECT 'CIVVI_COMMANDER_AGE_' || UnitType, 'CIVVI_COMMANDER_HAS_' || PrereqTech FROM Units
WHERE UnitType IN ('UNIT_COURSER', 'UNIT_CAVALRY', 'UNIT_TANK', 'UNIT_MODERN_ARMOR');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
SELECT 'CIVVI_COMMANDER_COMBAT_' || UnitType, 'MODIFIER_UNIT_ADJUST_BASE_COMBAT_STRENGTH', 'CIVVI_COMMANDER_AGE_' || UnitType FROM Units
WHERE UnitType IN ('UNIT_COURSER', 'UNIT_CAVALRY', 'UNIT_TANK', 'UNIT_MODERN_ARMOR');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'CIVVI_COMMANDER_COMBAT_' || u.UnitType, 'Amount', u.Combat - (SELECT MAX(p.Combat) FROM Units p WHERE p.Combat < u.Combat
  AND p.UnitType IN ('UNIT_HORSEMAN', 'UNIT_COURSER', 'UNIT_CAVALRY', 'UNIT_TANK', 'UNIT_MODERN_ARMOR'))
FROM Units u WHERE u.UnitType IN ('UNIT_COURSER', 'UNIT_CAVALRY', 'UNIT_TANK', 'UNIT_MODERN_ARMOR');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
SELECT 'CIVVI_COMMANDER_MOVES_' || u.UnitType, 'MODIFIER_PLAYER_UNIT_ADJUST_MOVEMENT', 'CIVVI_COMMANDER_AGE_' || u.UnitType
FROM Units u WHERE u.UnitType IN ('UNIT_COURSER', 'UNIT_CAVALRY', 'UNIT_TANK', 'UNIT_MODERN_ARMOR')
AND u.BaseMoves > (SELECT MAX(p.BaseMoves) FROM Units p WHERE p.Combat < u.Combat
  AND p.UnitType IN ('UNIT_HORSEMAN', 'UNIT_COURSER', 'UNIT_CAVALRY', 'UNIT_TANK', 'UNIT_MODERN_ARMOR'));
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'CIVVI_COMMANDER_MOVES_' || u.UnitType, 'Amount', u.BaseMoves - (SELECT MAX(p.BaseMoves) FROM Units p WHERE p.Combat < u.Combat
  AND p.UnitType IN ('UNIT_HORSEMAN', 'UNIT_COURSER', 'UNIT_CAVALRY', 'UNIT_TANK', 'UNIT_MODERN_ARMOR'))
FROM Units u WHERE 'CIVVI_COMMANDER_MOVES_' || u.UnitType IN (SELECT ModifierId FROM Modifiers);

-- The aura: +3 to land units within 2 tiles, in every era, without a movement bonus. Two Commanders do not add up,
-- a Commander does not boost another one or itself, and a unit that already has a Great General's +5 gets nothing extra.
INSERT INTO TypeTags (Type, Tag)
SELECT 'ABILITY_CIVVI_COMMANDER_STRENGTH', Tag FROM TypeTags WHERE Type = 'ABILITY_GREAT_GENERAL_STRENGTH';
INSERT INTO Requirements (RequirementId, RequirementType, Inverse) VALUES
('CIVVI_COMMANDER_NEAR', 'REQUIREMENT_PLOT_ADJACENT_TO_OWNER', 0),
('CIVVI_COMMANDER_LAND', 'REQUIREMENT_UNIT_DOMAIN_MATCHES', 0),
('CIVVI_COMMANDER_NOT_ITSELF', 'REQUIREMENT_UNIT_TAG_MATCHES', 1),
('CIVVI_COMMANDER_NO_GENERAL', 'REQUIREMENT_UNIT_HAS_ABILITY', 1);
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_COMMANDER_NEAR', 'MinDistance', '0'), ('CIVVI_COMMANDER_NEAR', 'MaxDistance', '2'),
('CIVVI_COMMANDER_LAND', 'UnitDomain', 'DOMAIN_LAND'),
('CIVVI_COMMANDER_NOT_ITSELF', 'Tag', 'CLASS_CIVVI_COMMANDER'),
('CIVVI_COMMANDER_NO_GENERAL', 'UnitAbilityType', 'ABILITY_GREAT_GENERAL_STRENGTH');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('CIVVI_COMMANDER_AURA', 'REQUIREMENTSET_TEST_ALL'), ('CIVVI_COMMANDER_AURA_ALONE', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('CIVVI_COMMANDER_AURA', 'CIVVI_COMMANDER_NEAR'), ('CIVVI_COMMANDER_AURA', 'CIVVI_COMMANDER_LAND'),
('CIVVI_COMMANDER_AURA', 'CIVVI_COMMANDER_NOT_ITSELF'),
('CIVVI_COMMANDER_AURA_ALONE', 'CIVVI_COMMANDER_NO_GENERAL');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId, SubjectStackLimit) VALUES
('CIVVI_COMMANDER_AURA', 'MODIFIER_PLAYER_UNITS_GRANT_ABILITY', 'CIVVI_COMMANDER_AURA', 1),
('CIVVI_COMMANDER_STRENGTH', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', 'CIVVI_COMMANDER_AURA_ALONE', NULL);
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_COMMANDER_AURA', 'AbilityType', 'ABILITY_CIVVI_COMMANDER_STRENGTH'), ('CIVVI_COMMANDER_STRENGTH', 'Amount', '3');
INSERT INTO ModifierStrings (ModifierId, Context, Text) VALUES
('CIVVI_COMMANDER_STRENGTH', 'Preview', 'LOC_CIVVI_COMMANDER_STRENGTH_PREVIEW');

-- Recruiting: the first time in each era that a Commander stands next to a barbarian camp, the era's basic infantry
-- joins at the player's nearest city. This is the effect tribal villages use to hand out a builder. RunOnce keeps it to
-- one unit for each step from Warrior to Mechanized Infantry.
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
('CIVVI_COMMANDER_AT_CAMP', 'REQUIREMENT_PLOT_ADJACENT_IMPROVEMENT_TYPE_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_COMMANDER_AT_CAMP', 'ImprovementType', 'IMPROVEMENT_BARBARIAN_CAMP');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
SELECT 'CIVVI_COMMANDER_RECRUIT_' || UnitType, 'REQUIREMENTSET_TEST_ALL' FROM Units WHERE UnitType IN
('UNIT_WARRIOR', 'UNIT_SWORDSMAN', 'UNIT_MAN_AT_ARMS', 'UNIT_MUSKETMAN', 'UNIT_LINE_INFANTRY', 'UNIT_INFANTRY', 'UNIT_MECHANIZED_INFANTRY');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
SELECT RequirementSetId, 'CIVVI_COMMANDER_AT_CAMP' FROM RequirementSets WHERE RequirementSetId LIKE 'CIVVI_COMMANDER_RECRUIT_%'
UNION SELECT 'CIVVI_COMMANDER_RECRUIT_' || UnitType, 'CIVVI_COMMANDER_HAS_' || PrereqTech FROM Units WHERE PrereqTech IS NOT NULL
AND 'CIVVI_COMMANDER_RECRUIT_' || UnitType IN (SELECT RequirementSetId FROM RequirementSets)
UNION SELECT 'CIVVI_COMMANDER_RECRUIT_' || u.UnitType, 'CIVVI_COMMANDER_LACKS_' || better.PrereqTech FROM Units u JOIN Units better ON better.Combat > u.Combat
WHERE 'CIVVI_COMMANDER_RECRUIT_' || u.UnitType IN (SELECT RequirementSetId FROM RequirementSets)
AND 'CIVVI_COMMANDER_RECRUIT_' || better.UnitType IN (SELECT RequirementSetId FROM RequirementSets);
INSERT INTO Modifiers (ModifierId, ModifierType, RunOnce, Permanent, OwnerRequirementSetId)
SELECT RequirementSetId, 'MODIFIER_SINGLE_CITY_GRANT_UNIT_IN_NEAREST_CITY', 1, 1, RequirementSetId
FROM RequirementSets WHERE RequirementSetId LIKE 'CIVVI_COMMANDER_RECRUIT_%';
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT ModifierId, 'UnitType', REPLACE(ModifierId, 'CIVVI_COMMANDER_RECRUIT_', '') FROM Modifiers WHERE ModifierId LIKE 'CIVVI_COMMANDER_RECRUIT_%'
UNION SELECT ModifierId, 'Amount', '1' FROM Modifiers WHERE ModifierId LIKE 'CIVVI_COMMANDER_RECRUIT_%';

-- Everything the Commander does hangs on its one visible ability.
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId)
SELECT CASE ModifierId WHEN 'CIVVI_COMMANDER_STRENGTH' THEN 'ABILITY_CIVVI_COMMANDER_STRENGTH' ELSE 'ABILITY_CIVVI_COMMANDER' END, ModifierId
FROM Modifiers WHERE ModifierId LIKE 'CIVVI_COMMANDER_%';

-- 19. Weaker Barbarians: every civilization and city-state fights them at +5, scouts at +10, and they learn technologies
-- later. It balances Food Supply, which leaves armies hungry (-5) in the neutral land where barbarians live.

-- +5 for all units, attacking or defending: the effect of the Discipline card, which still adds its own bonus on top.
INSERT INTO Modifiers (ModifierId, ModifierType) VALUES
('CIVVI_BARBARIANS_WEAKER', 'MODIFIER_PLAYER_UNITS_ADJUST_BARBARIAN_COMBAT');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES ('CIVVI_BARBARIANS_WEAKER', 'Amount', '5');
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_BARBARIANS_WEAKER'), ('MINOR_CIV_DEFAULT_TRAIT', 'CIVVI_BARBARIANS_WEAKER');

-- Another +5 for scouts and later recon units, so a Scout (10) meets a barbarian Warrior (20) as an equal.
INSERT INTO Types (Type, Kind) VALUES ('ABILITY_CIVVI_SCOUT_VS_BARBARIANS', 'KIND_ABILITY');
INSERT INTO TypeTags (Type, Tag) VALUES ('ABILITY_CIVVI_SCOUT_VS_BARBARIANS', 'CLASS_RECON');
INSERT INTO UnitAbilities (UnitAbilityType, Name, Description) VALUES
('ABILITY_CIVVI_SCOUT_VS_BARBARIANS', 'LOC_ABILITY_CIVVI_SCOUT_VS_BARBARIANS_NAME',
 'LOC_ABILITY_CIVVI_SCOUT_VS_BARBARIANS_DESCRIPTION');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
('CIVVI_SCOUT_VS_BARBARIANS', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', 'REQUIREMENTS_OPPONENT_IS_BARBARIAN');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES ('CIVVI_SCOUT_VS_BARBARIANS', 'Amount', '5');
INSERT INTO ModifierStrings (ModifierId, Context, Text) VALUES
('CIVVI_SCOUT_VS_BARBARIANS', 'Preview', 'LOC_CIVVI_SCOUT_VS_BARBARIANS_PREVIEW');
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
('ABILITY_CIVVI_SCOUT_VS_BARBARIANS', 'CIVVI_SCOUT_VS_BARBARIANS');

-- Barbarians use a technology once this share of the major civilizations knows it: all of them, up from half.
-- With two players, anything below 100 may round down to one player, which is no change.
UPDATE GlobalParameters SET Value = '100' WHERE Name = 'BARBARIAN_TECH_PERCENT';
```
