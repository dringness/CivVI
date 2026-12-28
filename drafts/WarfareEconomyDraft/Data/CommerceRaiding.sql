-- 5. Commerce raiding: naval raiders and light cavalry plunder 50% more, on top of the 50% that
-- WarCaravans.sql gives every unit.
INSERT INTO Modifiers (ModifierId, ModifierType) VALUES
('CIVVI_RAIDER_PLUNDER', 'MODIFIER_PLAYER_UNIT_ADJUST_PLUNDER_YIELDS');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_RAIDER_PLUNDER', 'Amount', '50');
INSERT INTO Types (Type, Kind) VALUES ('ABILITY_CIVVI_RAIDER', 'KIND_ABILITY');
INSERT INTO TypeTags (Type, Tag) VALUES
('ABILITY_CIVVI_RAIDER', 'CLASS_NAVAL_RAIDER'), ('ABILITY_CIVVI_RAIDER', 'CLASS_LIGHT_CAVALRY');
INSERT INTO UnitAbilities (UnitAbilityType, Name, Description) VALUES
('ABILITY_CIVVI_RAIDER', 'LOC_ABILITY_CIVVI_RAIDER_NAME', 'LOC_ABILITY_CIVVI_RAIDER_DESCRIPTION');
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
('ABILITY_CIVVI_RAIDER', 'CIVVI_RAIDER_PLUNDER');
