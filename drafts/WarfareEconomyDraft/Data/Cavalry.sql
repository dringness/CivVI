-- Spears against horses: every anti-cavalry unit, from the Spearman to the Modern AT Crew, gets +14 against cavalry instead of
-- +10. That is 17% more damage dealt and 15% less taken, in every era, against tanks and helicopters too. A home army that is
-- one quarter spears now stops an army of nothing but Horsemen, which won four fights in ten before. Three Horsemen still ride
-- down a lone Spearman, but each loses half its health doing it. Text/Cavalry.xml says the new number.
UPDATE ModifierArguments SET Value = '14' WHERE ModifierId = 'ANTI_CAVALRY_COMBAT_BONUS' AND Name = 'Amount';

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
