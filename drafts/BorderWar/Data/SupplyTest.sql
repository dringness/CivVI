-- TEMPORARY. Eight test lines in the fight preview, +1 each, on the Border War map only. Delete this file, its action in the
-- .modinfo and the texts LOC_CIVVI_TEST_... once the answers are known.
-- What a missing or present line means is in AGENTS.md, under "The test letters".
-- Each line is one way of giving a unit a strength bonus, or one question asked in the fight:
--   A  a built-in ability, outside own land. The Militia's way, so it must show. If it doesn't, this file did not load.
--   B  as A, only for human players from the Classical Era on, checked on the bonus.
--   C  no ability at all: a bonus on the leader's trait, outside own land, for the same players.
--   D  a handed-out ability, in enemy land.
--   E  a handed-out ability, outside own land and not in an ally's land.
--   F  a handed-out ability, outside own land and without Supplied.
--   G  a handed-out ability without any question in the fight, handed out by a Supply Column within 3 tiles.
--   H  a handed-out ability, where the fight is on a Fort.
INSERT INTO Tags (Tag, Vocabulary) VALUES ('CLASS_CIVVI_TEST', 'ABILITY_CLASS');
INSERT INTO TypeTags (Type, Tag)
SELECT UnitType, 'CLASS_CIVVI_TEST' FROM Units WHERE Domain = 'DOMAIN_LAND' AND FormationClass = 'FORMATION_CLASS_LAND_COMBAT';

CREATE TABLE CivviTest (Letter TEXT NOT NULL, BuiltIn INTEGER NOT NULL);
INSERT INTO CivviTest (Letter, BuiltIn) VALUES ('A', 1), ('B', 1), ('D', 0), ('E', 0), ('F', 0), ('G', 0), ('H', 0);
INSERT INTO Types (Type, Kind) SELECT 'ABILITY_CIVVI_TEST_' || Letter, 'KIND_ABILITY' FROM CivviTest;
INSERT INTO TypeTags (Type, Tag) SELECT 'ABILITY_CIVVI_TEST_' || Letter, 'CLASS_CIVVI_TEST' FROM CivviTest;
INSERT INTO UnitAbilities (UnitAbilityType, Inactive, Permanent)
SELECT 'ABILITY_CIVVI_TEST_' || Letter, 1 - BuiltIn, 1 FROM CivviTest;

-- The questions, the same as in the warfare mod's Data/Supply.sql.
INSERT INTO Requirements (RequirementId, RequirementType, Inverse) VALUES
('CIVVI_TEST_HUMAN', 'REQUIREMENT_PLAYER_IS_HUMAN', 0),
('CIVVI_TEST_CLASSICAL', 'REQUIREMENT_GAME_ERA_ATLEAST_EXPANSION', 0),
('CIVVI_TEST_NOT_OWN_LAND', 'REQUIREMENT_UNIT_IN_OWNER_TERRITORY', 1),
('CIVVI_TEST_ENEMY_LAND', 'REQUIREMENT_UNIT_IN_ENEMY_TERRITORY', 0),
('CIVVI_TEST_NOT_ALLIED_LAND', 'REQUIREMENT_PLOT_ADJACENT_FRIENDLY_TERRITORY', 1),
('CIVVI_TEST_NOT_SUPPLIED', 'REQUIREMENT_UNIT_HAS_ABILITY', 1),
('CIVVI_TEST_COLUMN_REACH', 'REQUIREMENT_PLOT_ADJACENT_TO_OWNER', 0),
('CIVVI_TEST_FORT', 'REQUIREMENT_PLOT_IMPROVEMENT_TYPE_MATCHES', 0);
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_TEST_CLASSICAL', 'EraType', 'ERA_CLASSICAL'),
('CIVVI_TEST_NOT_ALLIED_LAND', 'MinRange', '0'), ('CIVVI_TEST_NOT_ALLIED_LAND', 'MaxRange', '0'),
('CIVVI_TEST_NOT_SUPPLIED', 'UnitAbilityType', 'ABILITY_CIVVI_SUPPLIED'),
('CIVVI_TEST_COLUMN_REACH', 'MinDistance', '0'), ('CIVVI_TEST_COLUMN_REACH', 'MaxDistance', '3'),
('CIVVI_TEST_FORT', 'ImprovementType', 'IMPROVEMENT_FORT');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('CIVVI_TEST_WHO', 'REQUIREMENTSET_TEST_ALL'), ('CIVVI_TEST_AWAY', 'REQUIREMENTSET_TEST_ALL'),
('CIVVI_TEST_D', 'REQUIREMENTSET_TEST_ALL'), ('CIVVI_TEST_E', 'REQUIREMENTSET_TEST_ALL'),
('CIVVI_TEST_F', 'REQUIREMENTSET_TEST_ALL'), ('CIVVI_TEST_H', 'REQUIREMENTSET_TEST_ALL'),
('CIVVI_TEST_NEAR_COLUMN', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('CIVVI_TEST_WHO', 'CIVVI_TEST_HUMAN'), ('CIVVI_TEST_WHO', 'CIVVI_TEST_CLASSICAL'),
('CIVVI_TEST_AWAY', 'CIVVI_TEST_NOT_OWN_LAND'), ('CIVVI_TEST_D', 'CIVVI_TEST_ENEMY_LAND'),
('CIVVI_TEST_E', 'CIVVI_TEST_NOT_OWN_LAND'), ('CIVVI_TEST_E', 'CIVVI_TEST_NOT_ALLIED_LAND'),
('CIVVI_TEST_F', 'CIVVI_TEST_NOT_OWN_LAND'), ('CIVVI_TEST_F', 'CIVVI_TEST_NOT_SUPPLIED'),
('CIVVI_TEST_H', 'CIVVI_TEST_FORT'), ('CIVVI_TEST_NEAR_COLUMN', 'CIVVI_TEST_COLUMN_REACH');

INSERT INTO Modifiers (ModifierId, ModifierType, OwnerRequirementSetId, SubjectRequirementSetId) VALUES
('CIVVI_TEST_LINE_A', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', NULL, 'CIVVI_TEST_AWAY'),
('CIVVI_TEST_LINE_B', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', 'CIVVI_TEST_WHO', 'CIVVI_TEST_AWAY'),
('CIVVI_TEST_LINE_C', 'MODIFIER_PLAYER_UNITS_ADJUST_COMBAT_STRENGTH', 'CIVVI_TEST_WHO', 'CIVVI_TEST_AWAY'),
('CIVVI_TEST_LINE_D', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', NULL, 'CIVVI_TEST_D'),
('CIVVI_TEST_LINE_E', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', NULL, 'CIVVI_TEST_E'),
('CIVVI_TEST_LINE_F', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', NULL, 'CIVVI_TEST_F'),
('CIVVI_TEST_LINE_G', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', NULL, NULL),
('CIVVI_TEST_LINE_H', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', NULL, 'CIVVI_TEST_H'),
('CIVVI_TEST_FROM_COLUMN', 'MODIFIER_PLAYER_UNITS_GRANT_ABILITY', NULL, 'CIVVI_TEST_NEAR_COLUMN');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT ModifierId, 'Amount', '1' FROM Modifiers WHERE ModifierId LIKE 'CIVVI_TEST_LINE_%';
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES ('CIVVI_TEST_FROM_COLUMN', 'AbilityType', 'ABILITY_CIVVI_TEST_G');
INSERT INTO ModifierStrings (ModifierId, Context, Text)
SELECT ModifierId, 'Preview', REPLACE(ModifierId, 'CIVVI_TEST_LINE_', 'LOC_CIVVI_TEST_') FROM Modifiers WHERE ModifierId LIKE 'CIVVI_TEST_LINE_%';
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId)
SELECT 'ABILITY_CIVVI_TEST_' || Letter, 'CIVVI_TEST_LINE_' || Letter FROM CivviTest;
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId)
SELECT UnitAbilityType, 'CIVVI_TEST_FROM_COLUMN' FROM UnitAbilities WHERE UnitAbilityType = 'ABILITY_CIVVI_SUPPLY_WAGON';

-- D, E, F and H are handed out exactly like Needs Supply.
INSERT INTO Modifiers (ModifierId, ModifierType, OwnerRequirementSetId)
SELECT 'CIVVI_TEST_GRANT_' || Letter, 'MODIFIER_PLAYER_UNITS_GRANT_ABILITY', 'CIVVI_TEST_WHO'
FROM CivviTest WHERE BuiltIn = 0 AND Letter <> 'G';
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT ModifierId, 'AbilityType', REPLACE(ModifierId, 'CIVVI_TEST_GRANT_', 'ABILITY_CIVVI_TEST_') FROM Modifiers
WHERE ModifierId LIKE 'CIVVI_TEST_GRANT_%';
INSERT INTO TraitModifiers (TraitType, ModifierId)
SELECT 'TRAIT_LEADER_MAJOR_CIV', ModifierId FROM Modifiers
WHERE ModifierId LIKE 'CIVVI_TEST_GRANT_%' OR ModifierId = 'CIVVI_TEST_LINE_C';
DROP TABLE CivviTest;
