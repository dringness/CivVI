-- 16. Siege breaks forts: against siege units a fort gives no protection.
-- Siege units normally lose 17 strength against any unit, and a fort gives its garrison 10 (4 from its walls and 6 from
-- instant fortification). Here the defender loses 27 instead, which cancels both. Without it a fort in a pass, where
-- nobody can flank it, holds almost forever against an equal army.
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
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES ('CIVVI_FORT_VS_SIEGE', 'Amount', '-27');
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
