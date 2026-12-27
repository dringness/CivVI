-- Draft "Warfare and Economy, pack 1". Data only, no Lua. NOT yet loaded in the game.
-- Load after Better Balanced Game (LoadOrder 300000000).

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

-- 4. Supply lines: no free healing for land units in enemy territory.
UPDATE GlobalParameters SET Value='0' WHERE Name='COMBAT_HEAL_LAND_ENEMY';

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
