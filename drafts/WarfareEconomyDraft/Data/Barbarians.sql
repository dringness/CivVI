-- 19. Weaker Barbarians: every civilization and city-state fights them at +5, and at +10 from the Classical Era. That matches
-- the -10 of an army without supply, so clearing a camp in neutral land needs no Supply Column. Scouts get another +5, and barbarians
-- learn technologies later.

-- +5 for all units, attacking or defending: the effect of the Discipline card, which still adds its own bonus on top.
INSERT INTO Modifiers (ModifierId, ModifierType) VALUES
('CIVVI_BARBARIANS_WEAKER', 'MODIFIER_PLAYER_UNITS_ADJUST_BARBARIAN_COMBAT');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES ('CIVVI_BARBARIANS_WEAKER', 'Amount', '5');
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_BARBARIANS_WEAKER'), ('MINOR_CIV_DEFAULT_TRAIT', 'CIVVI_BARBARIANS_WEAKER');

-- Another +5 once the game reaches the Classical Era, when the supply rule starts.
INSERT INTO Requirements (RequirementId, RequirementType) VALUES ('CIVVI_BARBARIANS_CLASSICAL', 'REQUIREMENT_GAME_ERA_ATLEAST_EXPANSION');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES ('CIVVI_BARBARIANS_CLASSICAL', 'EraType', 'ERA_CLASSICAL');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES ('CIVVI_BARBARIANS_FROM_CLASSICAL', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES ('CIVVI_BARBARIANS_FROM_CLASSICAL', 'CIVVI_BARBARIANS_CLASSICAL');
INSERT INTO Modifiers (ModifierId, ModifierType, OwnerRequirementSetId) VALUES
('CIVVI_BARBARIANS_WEAKER_STILL', 'MODIFIER_PLAYER_UNITS_ADJUST_BARBARIAN_COMBAT', 'CIVVI_BARBARIANS_FROM_CLASSICAL');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES ('CIVVI_BARBARIANS_WEAKER_STILL', 'Amount', '5');
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_BARBARIANS_WEAKER_STILL'), ('MINOR_CIV_DEFAULT_TRAIT', 'CIVVI_BARBARIANS_WEAKER_STILL');

-- And another +5 for scouts and later recon units, so a Scout (10) meets a barbarian Warrior (20) as an equal.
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
