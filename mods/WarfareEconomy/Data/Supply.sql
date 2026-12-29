-- Supply, the headline rule. Outside its own land, a human player's army needs supply from the Classical Era on.
-- Cut off, a unit fights at -10 and gets no free healing. Supplied, it gets +13: an invader that keeps its supply fights at +3,
-- and one that loses it at -10. Supply comes from:
--   a Supply Column within 3 tiles,
--   any boat within 2 tiles (embarked land units are not boats),
--   a friendly land unit holding a Fort or Airstrip, for itself and for units next to it.
-- Light cavalry ("riders" below) lives off the land between the players: it needs supply in enemy land only.
-- Recon units, helicopters, aircraft and boats never need supply. Computer players are exempt, because they do not know how
-- to use Supply Columns. The land of allies and the open sea count as abroad: an army there needs a source too.
INSERT INTO Types (Type, Kind) VALUES
('UNIT_CIVVI_SUPPLY_WAGON', 'KIND_UNIT'),
('ABILITY_CIVVI_CUT_OFF', 'KIND_ABILITY'), ('ABILITY_CIVVI_SUPPLIED', 'KIND_ABILITY'),
('ABILITY_CIVVI_CUT_OFF_RIDERS', 'KIND_ABILITY'), ('ABILITY_CIVVI_SUPPLIED_RIDERS', 'KIND_ABILITY'),
('ABILITY_CIVVI_SUPPLY_WAGON', 'KIND_ABILITY'), ('ABILITY_CIVVI_SUPPLY_BOAT', 'KIND_ABILITY'),
('ABILITY_CIVVI_SUPPLY_BASE', 'KIND_ABILITY'), ('ABILITY_CIVVI_FORWARD_BASE', 'KIND_ABILITY');

-- The Supply Column: a civilian like the Builder. Its ids still say SUPPLY_WAGON, the name it had before.
-- It shares a tile with a combat unit, links with it, and can be captured
-- and used by the enemy. Its price rises with the game, so an average city needs 2 to 3 turns for it in any era: near 45 in the
-- Classical Era, 75 in the Medieval, 115 in the Industrial and 170 in the Atomic. That is a third to half of an infantry unit.
-- Easy to train, and still a loss: the army drops from +3 to -10 on the spot. At a flat price, spares would be free later on.
INSERT INTO Units (UnitType, Name, Description, BaseSightRange, BaseMoves, Domain, FormationClass, Cost,
  CostProgressionModel, CostProgressionParam1, CanCapture, PurchaseYield, Maintenance, PrereqTech, AdvisorType) VALUES
('UNIT_CIVVI_SUPPLY_WAGON', 'LOC_UNIT_CIVVI_SUPPLY_WAGON_NAME', 'LOC_UNIT_CIVVI_SUPPLY_WAGON_DESCRIPTION',
  2, 2, 'DOMAIN_LAND', 'FORMATION_CLASS_CIVILIAN', 20,
  'COST_PROGRESSION_GAME_PROGRESS', 1000, 0, 'YIELD_GOLD', 1, 'TECH_THE_WHEEL', 'ADVISOR_CONQUEST');
INSERT INTO UnitCaptures (CapturedUnitType, BecomesUnitType) VALUES ('UNIT_CIVVI_SUPPLY_WAGON', 'UNIT_CIVVI_SUPPLY_WAGON');

-- Who is who. The lists are read from the units, so units added by other mods are included. An ability only ever goes to
-- units that carry its class. A unit is in CLASS_CIVVI_NEEDS_SUPPLY, or in CLASS_CIVVI_HORSES (the riders), or in neither and
-- never cut off. Never in both, or it would pay twice.
INSERT INTO Tags (Tag, Vocabulary) VALUES
('CLASS_CIVVI_SUPPLY_WAGON', 'ABILITY_CLASS'), ('CLASS_CIVVI_SUPPLY_BOAT', 'ABILITY_CLASS'),
('CLASS_CIVVI_FORT_HOLDER', 'ABILITY_CLASS'),
('CLASS_CIVVI_NEEDS_SUPPLY', 'ABILITY_CLASS'), ('CLASS_CIVVI_HORSES', 'ABILITY_CLASS');
INSERT INTO TypeTags (Type, Tag) VALUES
('UNIT_CIVVI_SUPPLY_WAGON', 'CLASS_LANDCIVILIAN'), ('UNIT_CIVVI_SUPPLY_WAGON', 'CLASS_CIVVI_SUPPLY_WAGON'),
('ABILITY_CIVVI_SUPPLY_WAGON', 'CLASS_CIVVI_SUPPLY_WAGON'), ('ABILITY_CIVVI_SUPPLY_BOAT', 'CLASS_CIVVI_SUPPLY_BOAT'),
('ABILITY_CIVVI_SUPPLY_BASE', 'CLASS_CIVVI_FORT_HOLDER'), ('ABILITY_CIVVI_FORWARD_BASE', 'CLASS_CIVVI_FORT_HOLDER'),
('ABILITY_CIVVI_CUT_OFF', 'CLASS_CIVVI_NEEDS_SUPPLY'), ('ABILITY_CIVVI_SUPPLIED', 'CLASS_CIVVI_NEEDS_SUPPLY'),
('ABILITY_CIVVI_CUT_OFF_RIDERS', 'CLASS_CIVVI_HORSES'), ('ABILITY_CIVVI_SUPPLIED_RIDERS', 'CLASS_CIVVI_HORSES');
INSERT INTO TypeTags (Type, Tag)
SELECT UnitType, 'CLASS_CIVVI_SUPPLY_BOAT' FROM Units WHERE Domain = 'DOMAIN_SEA'
UNION SELECT UnitType, 'CLASS_CIVVI_FORT_HOLDER' FROM Units WHERE Domain = 'DOMAIN_LAND' AND FormationClass = 'FORMATION_CLASS_LAND_COMBAT'
UNION SELECT UnitType, 'CLASS_CIVVI_NEEDS_SUPPLY' FROM Units WHERE Domain = 'DOMAIN_LAND' AND FormationClass = 'FORMATION_CLASS_LAND_COMBAT'
  AND IFNULL(PromotionClass, '') NOT IN ('PROMOTION_CLASS_RECON', 'PROMOTION_CLASS_LIGHT_CAVALRY') AND UnitType <> 'UNIT_HELICOPTER'
UNION SELECT UnitType, 'CLASS_CIVVI_HORSES' FROM Units WHERE PromotionClass = 'PROMOTION_CLASS_LIGHT_CAVALRY' AND UnitType <> 'UNIT_HELICOPTER';

INSERT INTO Requirements (RequirementId, RequirementType, Inverse) VALUES
-- Who and when: human players, once the game reaches the Classical Era.
('CIVVI_SUPPLY_HUMAN', 'REQUIREMENT_PLAYER_IS_HUMAN', 0),
('CIVVI_SUPPLY_CLASSICAL', 'REQUIREMENT_GAME_ERA_ATLEAST_EXPANSION', 0),
-- Where. See "How it is built" below.
('CIVVI_SUPPLY_NOT_OWN_LAND', 'REQUIREMENT_UNIT_IN_OWNER_TERRITORY', 1),
('CIVVI_SUPPLY_ENEMY_LAND', 'REQUIREMENT_UNIT_IN_ENEMY_TERRITORY', 0),
-- How far supply reaches.
('CIVVI_SUPPLY_WAGON_REACH', 'REQUIREMENT_PLOT_ADJACENT_TO_OWNER', 0),
('CIVVI_SUPPLY_BOAT_REACH', 'REQUIREMENT_PLOT_ADJACENT_TO_OWNER', 0),
('CIVVI_SUPPLY_NEXT_TO', 'REQUIREMENT_PLOT_ADJACENT_TO_OWNER', 0),
('CIVVI_SUPPLY_ON_FORT', 'REQUIREMENT_PLOT_IMPROVEMENT_TYPE_MATCHES', 0),
('CIVVI_SUPPLY_ON_ROMAN_FORT', 'REQUIREMENT_PLOT_IMPROVEMENT_TYPE_MATCHES', 0),
('CIVVI_SUPPLY_ON_AIRSTRIP', 'REQUIREMENT_PLOT_IMPROVEMENT_TYPE_MATCHES', 0);
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_SUPPLY_CLASSICAL', 'EraType', 'ERA_CLASSICAL'),
('CIVVI_SUPPLY_WAGON_REACH', 'MinDistance', '0'), ('CIVVI_SUPPLY_WAGON_REACH', 'MaxDistance', '3'),
('CIVVI_SUPPLY_BOAT_REACH', 'MinDistance', '0'), ('CIVVI_SUPPLY_BOAT_REACH', 'MaxDistance', '2'),
('CIVVI_SUPPLY_NEXT_TO', 'MinDistance', '1'), ('CIVVI_SUPPLY_NEXT_TO', 'MaxDistance', '1'),
('CIVVI_SUPPLY_ON_FORT', 'ImprovementType', 'IMPROVEMENT_FORT'),
('CIVVI_SUPPLY_ON_ROMAN_FORT', 'ImprovementType', 'IMPROVEMENT_ROMAN_FORT'),
('CIVVI_SUPPLY_ON_AIRSTRIP', 'ImprovementType', 'IMPROVEMENT_AIRSTRIP');
-- On dry land, for healing: any terrain that is not water.
INSERT INTO Requirements (RequirementId, RequirementType)
SELECT 'CIVVI_SUPPLY_ON_' || TerrainType, 'REQUIREMENT_PLOT_TERRAIN_TYPE_MATCHES' FROM Terrains WHERE Water = 0;
INSERT INTO RequirementArguments (RequirementId, Name, Value)
SELECT 'CIVVI_SUPPLY_ON_' || TerrainType, 'TerrainType', TerrainType FROM Terrains WHERE Water = 0;

INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('CIVVI_SUPPLY_RULE_ACTIVE', 'REQUIREMENTSET_TEST_ALL'),
('CIVVI_SUPPLY_AWAY', 'REQUIREMENTSET_TEST_ALL'), ('CIVVI_SUPPLY_RIDERS_AWAY', 'REQUIREMENTSET_TEST_ALL'),
('CIVVI_SUPPLY_ON_LAND', 'REQUIREMENTSET_TEST_ANY'),
('CIVVI_SUPPLY_NEAR_WAGON', 'REQUIREMENTSET_TEST_ALL'), ('CIVVI_SUPPLY_NEAR_BOAT', 'REQUIREMENTSET_TEST_ALL'),
('CIVVI_SUPPLY_NEIGHBOR', 'REQUIREMENTSET_TEST_ALL'), ('CIVVI_SUPPLY_ON_BASE', 'REQUIREMENTSET_TEST_ANY');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('CIVVI_SUPPLY_RULE_ACTIVE', 'CIVVI_SUPPLY_HUMAN'), ('CIVVI_SUPPLY_RULE_ACTIVE', 'CIVVI_SUPPLY_CLASSICAL'),
('CIVVI_SUPPLY_AWAY', 'CIVVI_SUPPLY_NOT_OWN_LAND'), ('CIVVI_SUPPLY_RIDERS_AWAY', 'CIVVI_SUPPLY_ENEMY_LAND'),
('CIVVI_SUPPLY_NEAR_WAGON', 'CIVVI_SUPPLY_WAGON_REACH'), ('CIVVI_SUPPLY_NEAR_BOAT', 'CIVVI_SUPPLY_BOAT_REACH'),
('CIVVI_SUPPLY_NEIGHBOR', 'CIVVI_SUPPLY_NEXT_TO'),
('CIVVI_SUPPLY_ON_BASE', 'CIVVI_SUPPLY_ON_FORT'), ('CIVVI_SUPPLY_ON_BASE', 'CIVVI_SUPPLY_ON_ROMAN_FORT'),
('CIVVI_SUPPLY_ON_BASE', 'CIVVI_SUPPLY_ON_AIRSTRIP');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
SELECT 'CIVVI_SUPPLY_ON_LAND', 'CIVVI_SUPPLY_ON_' || TerrainType FROM Terrains WHERE Water = 0;

-- How it is built, and why. The -10 and Supplied were seen working in a new game on 2026-12-29, when Supplied gave +10.
-- The first version handed the penalty out by whose land a unit stood on, and nearly every unit had it, at home too. So:
-- 1. A human player's land units carry Needs Supply all the time, from the Classical Era on. The -10 itself asks where the fight is.
-- 2. A source hands out Supplied to the units in reach. Supplied gives +13 under the same question as the -10, so a supplied
--    unit ends at +3, and at home it gets nothing. The fight preview shows both lines. Why +13: in our simulations of battles in the
--    defender's land, +3 makes equal spending an even fight in the open and still not enough against a walled city, which falls at
--    about 1.4 to 2 times the defender's spending. At +5 the invader won most battles against equal spending.
-- 3. An ability that is handed out (Inactive 1) has Permanent 1, the game's default, like every ability in the game that is handed
--    out with a condition on its strength. It still ends when the source leaves, as with the Byzantine Tagma. What would make it
--    stick is Permanent 1 on the MODIFIER that hands it out.
-- 4. Riders have a copy of the two abilities, with another question: is this enemy land?
-- 5. Whose land is it? The question is asked twice, and both answers must be "away". As SubjectRequirementSetId it looks at the tile
--    under attack, so on its own it punished a Swordsman at home for hitting a unit just outside (seen on 2026-12-29). As
--    OwnerRequirementSetId it looks at the tile the unit itself stands on. Better Balanced Game cured the same fault of the Cossack
--    that way. So a unit at home may attack across the border, at any range, and a unit abroad may attack into its own land.
-- Before you add a condition to a strength bonus, check the list of conditions that work, in AGENTS.md, How Civ VI mods work.

INSERT INTO UnitAbilities (UnitAbilityType, Name, Description, Inactive, Permanent) VALUES
('ABILITY_CIVVI_CUT_OFF', 'LOC_ABILITY_CIVVI_CUT_OFF_NAME', 'LOC_ABILITY_CIVVI_CUT_OFF_DESCRIPTION', 1, 1),
('ABILITY_CIVVI_SUPPLIED', 'LOC_ABILITY_CIVVI_SUPPLIED_NAME', 'LOC_ABILITY_CIVVI_SUPPLIED_DESCRIPTION', 1, 1),
('ABILITY_CIVVI_CUT_OFF_RIDERS', 'LOC_ABILITY_CIVVI_CUT_OFF_RIDERS_NAME', 'LOC_ABILITY_CIVVI_CUT_OFF_RIDERS_DESCRIPTION', 1, 1),
('ABILITY_CIVVI_SUPPLIED_RIDERS', 'LOC_ABILITY_CIVVI_SUPPLIED_RIDERS_NAME', 'LOC_ABILITY_CIVVI_SUPPLIED_DESCRIPTION', 1, 1),
('ABILITY_CIVVI_SUPPLY_WAGON', 'LOC_UNIT_CIVVI_SUPPLY_WAGON_NAME', 'LOC_ABILITY_CIVVI_SUPPLY_WAGON_DESCRIPTION', 1, 1),
('ABILITY_CIVVI_SUPPLY_BOAT', 'LOC_ABILITY_CIVVI_SUPPLY_BOAT_NAME', 'LOC_ABILITY_CIVVI_SUPPLY_BOAT_DESCRIPTION', 1, 1);
-- No name and no text, so it stays out of the unit panel: every land unit has it.
INSERT INTO UnitAbilities (UnitAbilityType, Inactive, Permanent) VALUES ('ABILITY_CIVVI_SUPPLY_BASE', 1, 1);

INSERT INTO Modifiers (ModifierId, ModifierType, OwnerRequirementSetId, SubjectRequirementSetId) VALUES
-- One switch for the whole rule: a human player, from the Classical Era on.
('CIVVI_SUPPLY_GRANT_CUT_OFF', 'MODIFIER_PLAYER_UNITS_GRANT_ABILITY', 'CIVVI_SUPPLY_RULE_ACTIVE', NULL),
('CIVVI_SUPPLY_GRANT_WAGON', 'MODIFIER_PLAYER_UNITS_GRANT_ABILITY', 'CIVVI_SUPPLY_RULE_ACTIVE', NULL),
('CIVVI_SUPPLY_GRANT_BOAT', 'MODIFIER_PLAYER_UNITS_GRANT_ABILITY', 'CIVVI_SUPPLY_RULE_ACTIVE', NULL),
('CIVVI_SUPPLY_GRANT_BASE', 'MODIFIER_PLAYER_UNITS_GRANT_ABILITY', 'CIVVI_SUPPLY_RULE_ACTIVE', NULL),
-- The sources. No stack limit, as with the Comandante General: a unit has Supplied or it does not, so two sources do not add up, and
-- it keeps Supplied when one of them leaves.
('CIVVI_SUPPLY_FROM_WAGON', 'MODIFIER_PLAYER_UNITS_GRANT_ABILITY', NULL, 'CIVVI_SUPPLY_NEAR_WAGON'),
('CIVVI_SUPPLY_FROM_BOAT', 'MODIFIER_PLAYER_UNITS_GRANT_ABILITY', NULL, 'CIVVI_SUPPLY_NEAR_BOAT'),
-- The unit on the Fort or Airstrip is supplied by the tile. Its neighbors are supplied by the unit, while it stands there.
-- An empty or enemy-held Fort gives you nothing.
('CIVVI_SUPPLY_BASE_HOLDER', 'MODIFIER_PLAYER_UNITS_GRANT_ABILITY', 'CIVVI_SUPPLY_RULE_ACTIVE', 'CIVVI_SUPPLY_ON_BASE'),
('CIVVI_SUPPLY_FROM_BASE', 'MODIFIER_PLAYER_UNITS_GRANT_ABILITY', 'CIVVI_SUPPLY_ON_BASE', 'CIVVI_SUPPLY_NEIGHBOR'),
-- Fighting: the same two questions for both, so where one counts, the other does too. First: is the unit away? Second: is the tile under attack away?
('CIVVI_SUPPLY_CUT_OFF_STRENGTH', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', 'CIVVI_SUPPLY_AWAY', 'CIVVI_SUPPLY_AWAY'),
('CIVVI_SUPPLY_FULL_STRENGTH', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', 'CIVVI_SUPPLY_AWAY', 'CIVVI_SUPPLY_AWAY'),
('CIVVI_SUPPLY_CUT_OFF_STRENGTH_RIDERS', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', 'CIVVI_SUPPLY_RIDERS_AWAY', 'CIVVI_SUPPLY_RIDERS_AWAY'),
('CIVVI_SUPPLY_FULL_STRENGTH_RIDERS', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', 'CIVVI_SUPPLY_RIDERS_AWAY', 'CIVVI_SUPPLY_RIDERS_AWAY'),
-- Healing: these name the land they work in, so a unit at home never feels them. At sea a land unit heals nothing anyway, and
-- taking 10 from nothing would hurt it, so they work on dry land only. The game asks for terrain the same way (Longship).
('CIVVI_SUPPLY_CUT_OFF_HEAL_ENEMY', 'MODIFIER_PLAYER_UNIT_ADJUST_HEAL_PER_TURN', NULL, 'CIVVI_SUPPLY_ON_LAND'),
('CIVVI_SUPPLY_CUT_OFF_HEAL_NEUTRAL', 'MODIFIER_PLAYER_UNIT_ADJUST_HEAL_PER_TURN', NULL, 'CIVVI_SUPPLY_ON_LAND'),
('CIVVI_SUPPLY_FULL_HEAL_ENEMY', 'MODIFIER_PLAYER_UNIT_ADJUST_HEAL_PER_TURN', NULL, 'CIVVI_SUPPLY_ON_LAND'),
('CIVVI_SUPPLY_FULL_HEAL_NEUTRAL', 'MODIFIER_PLAYER_UNIT_ADJUST_HEAL_PER_TURN', NULL, 'CIVVI_SUPPLY_ON_LAND');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_SUPPLY_GRANT_CUT_OFF', 'AbilityType', 'ABILITY_CIVVI_CUT_OFF'),
('CIVVI_SUPPLY_GRANT_WAGON', 'AbilityType', 'ABILITY_CIVVI_SUPPLY_WAGON'),
('CIVVI_SUPPLY_GRANT_BOAT', 'AbilityType', 'ABILITY_CIVVI_SUPPLY_BOAT'),
('CIVVI_SUPPLY_GRANT_BASE', 'AbilityType', 'ABILITY_CIVVI_SUPPLY_BASE'),
('CIVVI_SUPPLY_FROM_WAGON', 'AbilityType', 'ABILITY_CIVVI_SUPPLIED'),
('CIVVI_SUPPLY_FROM_BOAT', 'AbilityType', 'ABILITY_CIVVI_SUPPLIED'),
('CIVVI_SUPPLY_BASE_HOLDER', 'AbilityType', 'ABILITY_CIVVI_SUPPLIED'),
('CIVVI_SUPPLY_FROM_BASE', 'AbilityType', 'ABILITY_CIVVI_SUPPLIED'),
('CIVVI_SUPPLY_CUT_OFF_STRENGTH', 'Amount', '-10'),
('CIVVI_SUPPLY_FULL_STRENGTH', 'Amount', '13'),
('CIVVI_SUPPLY_CUT_OFF_STRENGTH_RIDERS', 'Amount', '-10'),
('CIVVI_SUPPLY_FULL_STRENGTH_RIDERS', 'Amount', '13'),
('CIVVI_SUPPLY_CUT_OFF_HEAL_ENEMY', 'Type', 'ENEMY'), ('CIVVI_SUPPLY_CUT_OFF_HEAL_NEUTRAL', 'Type', 'NEUTRAL'),
('CIVVI_SUPPLY_FULL_HEAL_ENEMY', 'Type', 'ENEMY'), ('CIVVI_SUPPLY_FULL_HEAL_NEUTRAL', 'Type', 'NEUTRAL');
-- Healing: take away exactly what the land gives for free, 5 a turn in enemy land and 10 in neutral land, and give it back.
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'CIVVI_SUPPLY_CUT_OFF_HEAL_ENEMY', 'Amount', '-' || Value FROM GlobalParameters WHERE Name = 'COMBAT_HEAL_LAND_ENEMY'
UNION ALL
SELECT 'CIVVI_SUPPLY_CUT_OFF_HEAL_NEUTRAL', 'Amount', '-' || Value FROM GlobalParameters WHERE Name = 'COMBAT_HEAL_LAND_NEUTRAL'
UNION ALL
SELECT 'CIVVI_SUPPLY_FULL_HEAL_ENEMY', 'Amount', Value FROM GlobalParameters WHERE Name = 'COMBAT_HEAL_LAND_ENEMY'
UNION ALL
SELECT 'CIVVI_SUPPLY_FULL_HEAL_NEUTRAL', 'Amount', Value FROM GlobalParameters WHERE Name = 'COMBAT_HEAL_LAND_NEUTRAL';
INSERT INTO ModifierStrings (ModifierId, Context, Text) VALUES
('CIVVI_SUPPLY_CUT_OFF_STRENGTH', 'Preview', 'LOC_CIVVI_SUPPLY_CUT_OFF_PREVIEW'),
('CIVVI_SUPPLY_FULL_STRENGTH', 'Preview', 'LOC_CIVVI_SUPPLY_FULL_PREVIEW'),
('CIVVI_SUPPLY_CUT_OFF_STRENGTH_RIDERS', 'Preview', 'LOC_CIVVI_SUPPLY_CUT_OFF_PREVIEW'),
('CIVVI_SUPPLY_FULL_STRENGTH_RIDERS', 'Preview', 'LOC_CIVVI_SUPPLY_FULL_PREVIEW');

-- With Combustion the Supply Column becomes a truck: 4 moves, so it keeps up with a modern army.
INSERT INTO Requirements (RequirementId, RequirementType) VALUES ('CIVVI_SUPPLY_HAS_TRUCKS', 'REQUIREMENT_PLAYER_HAS_TECHNOLOGY');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES ('CIVVI_SUPPLY_HAS_TRUCKS', 'TechnologyType', 'TECH_COMBUSTION');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES ('CIVVI_SUPPLY_TRUCK_AGE', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES ('CIVVI_SUPPLY_TRUCK_AGE', 'CIVVI_SUPPLY_HAS_TRUCKS');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
('CIVVI_SUPPLY_TRUCK_MOVES', 'MODIFIER_PLAYER_UNIT_ADJUST_MOVEMENT', 'CIVVI_SUPPLY_TRUCK_AGE');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES ('CIVVI_SUPPLY_TRUCK_MOVES', 'Amount', '2');

-- Forward base: the unit holding a Fort or Airstrip heals 10 more a turn outside friendly land. A good unit in a fort then
-- outlasts a probing party, and still falls in two turns to a real assault. For every player, in every era.
INSERT INTO UnitAbilities (UnitAbilityType, Name, Description, Inactive, Permanent) VALUES
('ABILITY_CIVVI_FORWARD_BASE', 'LOC_ABILITY_CIVVI_FORWARD_BASE_NAME', 'LOC_ABILITY_CIVVI_FORWARD_BASE_DESCRIPTION', 1, 1);
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
('CIVVI_SUPPLY_GRANT_FORWARD_BASE', 'MODIFIER_PLAYER_UNITS_GRANT_ABILITY', 'CIVVI_SUPPLY_ON_BASE'),
('CIVVI_SUPPLY_FORWARD_HEAL_ENEMY', 'MODIFIER_PLAYER_UNIT_ADJUST_HEAL_PER_TURN', NULL),
('CIVVI_SUPPLY_FORWARD_HEAL_NEUTRAL', 'MODIFIER_PLAYER_UNIT_ADJUST_HEAL_PER_TURN', NULL);
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_SUPPLY_GRANT_FORWARD_BASE', 'AbilityType', 'ABILITY_CIVVI_FORWARD_BASE'),
('CIVVI_SUPPLY_FORWARD_HEAL_ENEMY', 'Type', 'ENEMY'), ('CIVVI_SUPPLY_FORWARD_HEAL_ENEMY', 'Amount', '10'),
('CIVVI_SUPPLY_FORWARD_HEAL_NEUTRAL', 'Type', 'NEUTRAL'), ('CIVVI_SUPPLY_FORWARD_HEAL_NEUTRAL', 'Amount', '10');

INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
('ABILITY_CIVVI_FORWARD_BASE', 'CIVVI_SUPPLY_FORWARD_HEAL_ENEMY'), ('ABILITY_CIVVI_FORWARD_BASE', 'CIVVI_SUPPLY_FORWARD_HEAL_NEUTRAL'),
('ABILITY_CIVVI_CUT_OFF', 'CIVVI_SUPPLY_CUT_OFF_STRENGTH'), ('ABILITY_CIVVI_CUT_OFF', 'CIVVI_SUPPLY_CUT_OFF_HEAL_ENEMY'),
('ABILITY_CIVVI_CUT_OFF', 'CIVVI_SUPPLY_CUT_OFF_HEAL_NEUTRAL'),
('ABILITY_CIVVI_SUPPLIED', 'CIVVI_SUPPLY_FULL_STRENGTH'), ('ABILITY_CIVVI_SUPPLIED', 'CIVVI_SUPPLY_FULL_HEAL_ENEMY'),
('ABILITY_CIVVI_SUPPLIED', 'CIVVI_SUPPLY_FULL_HEAL_NEUTRAL'),
('ABILITY_CIVVI_CUT_OFF_RIDERS', 'CIVVI_SUPPLY_CUT_OFF_STRENGTH_RIDERS'), ('ABILITY_CIVVI_CUT_OFF_RIDERS', 'CIVVI_SUPPLY_CUT_OFF_HEAL_ENEMY'),
('ABILITY_CIVVI_SUPPLIED_RIDERS', 'CIVVI_SUPPLY_FULL_STRENGTH_RIDERS'), ('ABILITY_CIVVI_SUPPLIED_RIDERS', 'CIVVI_SUPPLY_FULL_HEAL_ENEMY'),
('ABILITY_CIVVI_SUPPLY_WAGON', 'CIVVI_SUPPLY_FROM_WAGON'), ('ABILITY_CIVVI_SUPPLY_WAGON', 'CIVVI_SUPPLY_TRUCK_MOVES'),
('ABILITY_CIVVI_SUPPLY_BOAT', 'CIVVI_SUPPLY_FROM_BOAT'), ('ABILITY_CIVVI_SUPPLY_BASE', 'CIVVI_SUPPLY_FROM_BASE');
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_SUPPLY_GRANT_CUT_OFF'), ('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_SUPPLY_GRANT_WAGON'),
('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_SUPPLY_GRANT_BOAT'), ('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_SUPPLY_GRANT_BASE'),
('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_SUPPLY_BASE_HOLDER'), ('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_SUPPLY_GRANT_FORWARD_BASE');

-- The riders' copies: whatever hands out Needs Supply or Supplied above also hands out the riders' version.
-- A unit takes only the one of its class.
INSERT INTO Modifiers (ModifierId, ModifierType, OwnerRequirementSetId, SubjectRequirementSetId)
SELECT m.ModifierId || '_RIDERS', m.ModifierType, m.OwnerRequirementSetId, m.SubjectRequirementSetId
FROM Modifiers m JOIN ModifierArguments a ON a.ModifierId = m.ModifierId AND a.Name = 'AbilityType'
WHERE a.Value IN ('ABILITY_CIVVI_CUT_OFF', 'ABILITY_CIVVI_SUPPLIED');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT ModifierId || '_RIDERS', Name, Value || '_RIDERS' FROM ModifierArguments
WHERE Name = 'AbilityType' AND Value IN ('ABILITY_CIVVI_CUT_OFF', 'ABILITY_CIVVI_SUPPLIED');
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId)
SELECT UnitAbilityType, ModifierId || '_RIDERS' FROM UnitAbilityModifiers
WHERE ModifierId LIKE 'CIVVI_SUPPLY_%' AND ModifierId || '_RIDERS' IN
  (SELECT ModifierId FROM Modifiers WHERE ModifierType = 'MODIFIER_PLAYER_UNITS_GRANT_ABILITY');
INSERT INTO TraitModifiers (TraitType, ModifierId)
SELECT TraitType, ModifierId || '_RIDERS' FROM TraitModifiers
WHERE ModifierId LIKE 'CIVVI_SUPPLY_%' AND ModifierId || '_RIDERS' IN
  (SELECT ModifierId FROM Modifiers WHERE ModifierType = 'MODIFIER_PLAYER_UNITS_GRANT_ABILITY');

-- Captured cities, for human players: a supplied garrison holds the city, a garrison without supply does not. The game gives
-- 8 loyalty a turn for a garrison in an occupied city, and nearby citizens pull up to 20 the other way. So 22 more decides it,
-- also after a peace deal ends the occupation and its 8.
-- A garrison in a city you founded gives 10. Before the Classical Era supply does not exist, and any garrison holds.
-- It is built so that a failure is harmless. The first line gives the 22 to every garrison, in a way the game uses itself (Shaka).
-- Then the unit in the city center takes 22 away again (ABILITY_CIVVI_SUPPLY_BASE, on every land combat unit from the Classical Era
-- on), and Supplied gives them back. No ability in the game touches a city like that. If it does nothing, every garrison holds.
-- Recon units and helicopters are never Supplied, so a Scout cannot hold a conquest.
INSERT INTO Requirements (RequirementId, RequirementType, Inverse) VALUES
('CIVVI_SUPPLY_CITY_FOUNDED', 'REQUIREMENT_CITY_IS_ORIGINAL_OWNER', 0),
('CIVVI_SUPPLY_CITY_CAPTURED', 'REQUIREMENT_CITY_IS_ORIGINAL_OWNER', 1),
('CIVVI_SUPPLY_CITY_GARRISONED', 'REQUIREMENT_CITY_HAS_GARRISON_UNIT', 0),
('CIVVI_SUPPLY_IN_THE_CITY', 'REQUIREMENT_PLOT_ADJACENT_TO_OWNER', 0);
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_SUPPLY_IN_THE_CITY', 'MinDistance', '0'), ('CIVVI_SUPPLY_IN_THE_CITY', 'MaxDistance', '0');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('CIVVI_SUPPLY_HUMAN_ONLY', 'REQUIREMENTSET_TEST_ALL'), ('CIVVI_SUPPLY_GARRISON_AT_HOME', 'REQUIREMENTSET_TEST_ALL'),
('CIVVI_SUPPLY_GARRISON_ABROAD', 'REQUIREMENTSET_TEST_ALL'), ('CIVVI_SUPPLY_CITY_IT_HOLDS', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('CIVVI_SUPPLY_HUMAN_ONLY', 'CIVVI_SUPPLY_HUMAN'),
('CIVVI_SUPPLY_GARRISON_AT_HOME', 'CIVVI_SUPPLY_CITY_FOUNDED'), ('CIVVI_SUPPLY_GARRISON_AT_HOME', 'CIVVI_SUPPLY_CITY_GARRISONED'),
('CIVVI_SUPPLY_GARRISON_ABROAD', 'CIVVI_SUPPLY_CITY_CAPTURED'), ('CIVVI_SUPPLY_GARRISON_ABROAD', 'CIVVI_SUPPLY_CITY_GARRISONED'),
('CIVVI_SUPPLY_CITY_IT_HOLDS', 'CIVVI_SUPPLY_CITY_CAPTURED'), ('CIVVI_SUPPLY_CITY_IT_HOLDS', 'CIVVI_SUPPLY_IN_THE_CITY');
INSERT INTO Modifiers (ModifierId, ModifierType, OwnerRequirementSetId, SubjectRequirementSetId) VALUES
('CIVVI_SUPPLY_LOYALTY_AT_HOME', 'MODIFIER_PLAYER_CITIES_ADJUST_IDENTITY_PER_TURN', 'CIVVI_SUPPLY_HUMAN_ONLY', 'CIVVI_SUPPLY_GARRISON_AT_HOME'),
('CIVVI_SUPPLY_LOYALTY_ABROAD', 'MODIFIER_PLAYER_CITIES_ADJUST_IDENTITY_PER_TURN', 'CIVVI_SUPPLY_HUMAN_ONLY', 'CIVVI_SUPPLY_GARRISON_ABROAD'),
('CIVVI_SUPPLY_LOYALTY_CUT_OFF', 'MODIFIER_PLAYER_CITIES_ADJUST_IDENTITY_PER_TURN', NULL, 'CIVVI_SUPPLY_CITY_IT_HOLDS'),
('CIVVI_SUPPLY_LOYALTY_SUPPLIED', 'MODIFIER_PLAYER_CITIES_ADJUST_IDENTITY_PER_TURN', NULL, 'CIVVI_SUPPLY_CITY_IT_HOLDS');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_SUPPLY_LOYALTY_AT_HOME', 'Amount', '10'), ('CIVVI_SUPPLY_LOYALTY_ABROAD', 'Amount', '22'),
('CIVVI_SUPPLY_LOYALTY_CUT_OFF', 'Amount', '-22'), ('CIVVI_SUPPLY_LOYALTY_SUPPLIED', 'Amount', '22');
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
('ABILITY_CIVVI_SUPPLY_BASE', 'CIVVI_SUPPLY_LOYALTY_CUT_OFF'),
('ABILITY_CIVVI_SUPPLIED', 'CIVVI_SUPPLY_LOYALTY_SUPPLIED'), ('ABILITY_CIVVI_SUPPLIED_RIDERS', 'CIVVI_SUPPLY_LOYALTY_SUPPLIED');
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_SUPPLY_LOYALTY_AT_HOME'), ('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_SUPPLY_LOYALTY_ABROAD');
