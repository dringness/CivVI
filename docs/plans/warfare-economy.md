# New warfare and economy mechanics

Design proposal, 2026-12-27. A draft mod exists and has never been loaded in the game. Supply lines are approved, with field medics and simpler pillaging added around them. The other mechanics are still open.

## Recommendation

Build pack 1 first: five data-only changes covering airlift, radar, earlier merged units, supply lines and commerce raiding. They add no scripts, so they carry the lowest desync risk. True multi-unit tiles should stay a separate experiment until the tests below pass.

| Order | Mechanic | How it is made | Risk |
| --- | --- | --- | --- |
| Pack 1 | Airlift with Advanced Flight | Data | Low; one engine unknown |
| Pack 1 | Radar sight and submarine detection | Data | Low |
| Pack 1 | Corps and armies earlier | Data | Low |
| Pack 1 | Supply lines | Data | Low |
| Pack 1 | Commerce raiding | Data | Low |
| Medics | Field medics from the Classical Era | Data | Medium; changes early war balance |
| Medics | Medics share the damage of their unit (off by default) | Gameplay script | Low to medium |
| Pillaging | Tiles give health or gold | Data | Low |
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

## Supply lines

**Human players' land units stop healing for free in enemy territory** (5 health a turn becomes 0). Computer players are exempt, so their invasions do not weaken. An invasion then needs Medics, captured ground, promotions or rotation home. Better Balanced Game's Battlefield Medicine card, which adds 10 healing there, becomes a real choice.

## Field medics

**The Medic moves from the Industrial Era to the Classical Era and starts weak.** It unlocks with the Military Training civic. Keeping the existing unit means no new art and a role computer players already know.

| Health a turn for a resting unit | No medic | Next to a medic | On the medic's tile |
| --- | --- | --- | --- |
| Enemy territory, supply lines on | 0 | 5 | 10 |
| Enemy territory, from Military Science | 0 | 15 | 20 |
| Friendly territory, before Military Science | 15 | 20 | 25 |

- **Against supply lines:** 10 health a turn means a badly hurt unit still needs several turns of rest, close to an enemy who can attack it. The medic slows the drain and does not remove it.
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

Pillaging becomes the invader's main source of health under supply lines, so defenders have a reason to guard the tiles near the front.

- **Pillaging twice:** a pillaged tile has to be repaired first, and we found no data setting that changes this. It needs a script. More healing tiles near most cities is the simple substitute.
- **Choosing each time:** also a script, plus a new button on Better Balanced Game's unit panel. It would replace the game's own pillage action, so the risk of desyncs is medium.
- **Automatic choice:** a smaller script could give health to a hurt unit and gold to a healthy one, with no button. Better Balanced Game already listens for the same pillage event in multiplayer. Try this first if fixed rewards feel too rigid.

## Commerce raiding

**Foreign trade routes earn 3 more gold, and raiders steal 50% more.** The bonus applies to Privateers, submarines and light cavalry. Rich routes become worth escorting, and a navy can hurt an economy without taking a city. The bonus may also apply to pillaging tiles, which Better Balanced Game deliberately weakened, so 50% is a starting value to tune.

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
| Supply lines | None, because the rule applies only to human players |
| Field medics | Can use them, but two medics may take the slots of a ram or siege tower in an attack |
| Pillaging | The same rewards apply |
| Commerce raiding | The same rules apply, but they may not seek routes out |
| Pontoon bridges | May build stray ones, and may not plan routes over them. Give each a likely target on its own landmass |
| Two units per tile | Assume they cannot use it well |

## Test order

1. Load pack 1 with Better Balanced Game in a solo Gathering Storm game and check the logs for errors.
2. Start in the Atomic Era and check airlift, radar sight, submarine detection, healing and plunder. Check the merge timing in an earlier start.
3. Play 50 turns online with one save, one reload and one rejoin.
4. Repeat the rejoin with the computer holding the empty seat. The supply line rule depends on who is human, so it is the likeliest pack 1 desync.
5. Check medics: healing in enemy territory matches the table, two medics do not add up, and the medic links with a combat unit. Watch a computer attack on a walled city and count medics against rams.
6. Turn on shared medic damage only after that passes. Check attacks and defences by melee and ranged units, a medic's death, and a unit that advances after a kill. Then repeat the save, reload and rejoin test.
7. Pillage one tile of each kind and note the reward and whether health scales.
8. Start pack 2 only after pack 1 passes.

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

-- 4. Supply lines: land units of human players heal 5 less a turn in enemy territory,
-- which cancels the free healing. Computer players keep it, so their invasions do not weaken.
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
('CIVVI_REQUIRES_HUMAN', 'REQUIREMENT_PLAYER_IS_HUMAN'),
('CIVVI_REQUIRES_LAND_UNIT', 'REQUIREMENT_UNIT_DOMAIN_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_REQUIRES_LAND_UNIT', 'UnitDomain', 'DOMAIN_LAND');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('CIVVI_IS_HUMAN', 'REQUIREMENTSET_TEST_ALL'), ('CIVVI_IS_LAND_UNIT', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('CIVVI_IS_HUMAN', 'CIVVI_REQUIRES_HUMAN'), ('CIVVI_IS_LAND_UNIT', 'CIVVI_REQUIRES_LAND_UNIT');
INSERT INTO Modifiers (ModifierId, ModifierType, OwnerRequirementSetId, SubjectRequirementSetId) VALUES
('CIVVI_NO_ENEMY_LAND_HEAL', 'MODIFIER_PLAYER_UNITS_ADJUST_HEAL_PER_TURN', 'CIVVI_IS_HUMAN', 'CIVVI_IS_LAND_UNIT');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_NO_ENEMY_LAND_HEAL', 'Type', 'ENEMY'), ('CIVVI_NO_ENEMY_LAND_HEAL', 'Amount', '-5');
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_NO_ENEMY_LAND_HEAL');

-- 5. Commerce raiding: foreign routes earn 3 more gold, raiders plunder 50% more.
INSERT INTO Modifiers (ModifierId, ModifierType) VALUES
('CIVVI_FOREIGN_ROUTE_GOLD', 'MODIFIER_PLAYER_ADJUST_TRADE_ROUTE_YIELD_FOR_INTERNATIONAL'),
('CIVVI_RAIDER_PLUNDER', 'MODIFIER_PLAYER_UNIT_ADJUST_PLUNDER_YIELDS');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_FOREIGN_ROUTE_GOLD', 'YieldType', 'YIELD_GOLD'),
('CIVVI_FOREIGN_ROUTE_GOLD', 'Amount', '3'),
('CIVVI_RAIDER_PLUNDER', 'Amount', '50');
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_FOREIGN_ROUTE_GOLD');
INSERT INTO Types (Type, Kind) VALUES ('ABILITY_CIVVI_RAIDER', 'KIND_ABILITY');
INSERT INTO TypeTags (Type, Tag) VALUES
('ABILITY_CIVVI_RAIDER', 'CLASS_NAVAL_RAIDER'), ('ABILITY_CIVVI_RAIDER', 'CLASS_LIGHT_CAVALRY');
INSERT INTO UnitAbilities (UnitAbilityType, Name, Description) VALUES
('ABILITY_CIVVI_RAIDER', 'LOC_ABILITY_CIVVI_RAIDER_NAME', 'LOC_ABILITY_CIVVI_RAIDER_DESCRIPTION');
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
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
```
