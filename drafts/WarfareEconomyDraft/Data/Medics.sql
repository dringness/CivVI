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
-- Enemies can capture a Medic that stands without a combat unit, like a Builder. Without this row the game destroys
-- it instead. It stays a support unit, so it still shares a tile with a combat unit and links with it.
INSERT INTO UnitCaptures (CapturedUnitType, BecomesUnitType)
SELECT UnitType, UnitType FROM Units WHERE UnitType IN ('UNIT_MEDIC', 'UNIT_SUPPLY_CONVOY');
