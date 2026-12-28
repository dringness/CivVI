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
