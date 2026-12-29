-- Three exceptions for unique units, picked by the owner. Everything else about these units follows the normal rules.
-- It loads after UniqueUnits.sql, which would take them away again. A unit from content a player doesn't own is skipped.

-- 1. Horse archers live off the land: the Keshig and the Saka Horse Archer need supply in enemy land only, like light cavalry.
INSERT OR IGNORE INTO TypeTags (Type, Tag)
SELECT UnitType, 'CLASS_CIVVI_HORSES' FROM Units WHERE UnitType IN ('UNIT_MONGOLIAN_KESHIG', 'UNIT_SCYTHIAN_HORSE_ARCHER');
-- A unit has one of the two classes, never both, or it would pay twice.
DELETE FROM TypeTags WHERE Tag = 'CLASS_CIVVI_NEEDS_SUPPLY' AND Type IN ('UNIT_MONGOLIAN_KESHIG', 'UNIT_SCYTHIAN_HORSE_ARCHER');

-- 2. Elephants carry the baggage: the Varu and the Domrey give the units next to them half supply, as a Tank does.
-- They need supply themselves, and several do not add up.
INSERT OR IGNORE INTO TypeTags (Type, Tag)
SELECT UnitType, 'CLASS_CIVVI_SUPPLY_TANK' FROM Units WHERE UnitType IN ('UNIT_INDIAN_VARU', 'UNIT_KHMER_DOMREY');

-- 3. The Viking Longship supplies land units within 3 tiles, where other boats reach 2. This replaces the ability of other boats.
INSERT INTO Types (Type, Kind) VALUES ('ABILITY_CIVVI_SUPPLY_LONGSHIP', 'KIND_ABILITY');
INSERT INTO Tags (Tag, Vocabulary) VALUES ('CLASS_CIVVI_SUPPLY_LONGSHIP', 'ABILITY_CLASS');
INSERT INTO TypeTags (Type, Tag) VALUES ('ABILITY_CIVVI_SUPPLY_LONGSHIP', 'CLASS_CIVVI_SUPPLY_LONGSHIP');
INSERT INTO TypeTags (Type, Tag)
SELECT UnitType, 'CLASS_CIVVI_SUPPLY_LONGSHIP' FROM Units WHERE UnitType = 'UNIT_NORWEGIAN_LONGSHIP';
DELETE FROM TypeTags WHERE Type = 'UNIT_NORWEGIAN_LONGSHIP' AND Tag = 'CLASS_CIVVI_SUPPLY_BOAT';
INSERT INTO UnitAbilities (UnitAbilityType, Name, Description, Inactive, Permanent) VALUES
('ABILITY_CIVVI_SUPPLY_LONGSHIP', 'LOC_ABILITY_CIVVI_SUPPLY_BOAT_NAME', 'LOC_ABILITY_CIVVI_SUPPLY_LONGSHIP_DESCRIPTION', 1, 1);
INSERT INTO Requirements (RequirementId, RequirementType) VALUES ('CIVVI_SUPPLY_LONGSHIP_REACH', 'REQUIREMENT_PLOT_ADJACENT_TO_OWNER');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_SUPPLY_LONGSHIP_REACH', 'MinDistance', '0'), ('CIVVI_SUPPLY_LONGSHIP_REACH', 'MaxDistance', '3');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES ('CIVVI_SUPPLY_NEAR_LONGSHIP', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES ('CIVVI_SUPPLY_NEAR_LONGSHIP', 'CIVVI_SUPPLY_LONGSHIP_REACH');
INSERT INTO Modifiers (ModifierId, ModifierType, OwnerRequirementSetId, SubjectRequirementSetId) VALUES
('CIVVI_SUPPLY_GRANT_LONGSHIP', 'MODIFIER_PLAYER_UNITS_GRANT_ABILITY', 'CIVVI_SUPPLY_RULE_ACTIVE', NULL),
('CIVVI_SUPPLY_FROM_LONGSHIP', 'MODIFIER_PLAYER_UNITS_GRANT_ABILITY', NULL, 'CIVVI_SUPPLY_NEAR_LONGSHIP'),
('CIVVI_SUPPLY_FROM_LONGSHIP_RIDERS', 'MODIFIER_PLAYER_UNITS_GRANT_ABILITY', NULL, 'CIVVI_SUPPLY_NEAR_LONGSHIP');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_SUPPLY_GRANT_LONGSHIP', 'AbilityType', 'ABILITY_CIVVI_SUPPLY_LONGSHIP'),
('CIVVI_SUPPLY_FROM_LONGSHIP', 'AbilityType', 'ABILITY_CIVVI_SUPPLIED'),
('CIVVI_SUPPLY_FROM_LONGSHIP_RIDERS', 'AbilityType', 'ABILITY_CIVVI_SUPPLIED_RIDERS');
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
('ABILITY_CIVVI_SUPPLY_LONGSHIP', 'CIVVI_SUPPLY_FROM_LONGSHIP'), ('ABILITY_CIVVI_SUPPLY_LONGSHIP', 'CIVVI_SUPPLY_FROM_LONGSHIP_RIDERS');
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES ('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_SUPPLY_GRANT_LONGSHIP');
