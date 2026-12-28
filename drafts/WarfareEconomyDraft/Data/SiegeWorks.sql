-- 17. Field siege works. PARKED: no action in the .modinfo loads this file.
-- A Military Engineer builds a Battering Ram and a Siege Tower from woods outside its own territory, one build charge each. Works in unowned and enemy land, because
-- nothing is placed on the map. The woods stay: data cannot remove them.
-- The button is a promotion. Like Apostles, engineers start with promotions to choose: one of each kind.
INSERT INTO Types (Type, Kind) VALUES
('PROMOTION_CLASS_CIVVI_ENGINEER', 'KIND_PROMOTION_CLASS'),
('PROMOTION_CIVVI_BUILD_RAM', 'KIND_PROMOTION'), ('PROMOTION_CIVVI_BUILD_TOWER', 'KIND_PROMOTION');
INSERT INTO UnitPromotionClasses (PromotionClassType, Name) VALUES
('PROMOTION_CLASS_CIVVI_ENGINEER', 'LOC_PROMOTION_CLASS_CIVVI_ENGINEER_NAME');
INSERT INTO UnitPromotions (UnitPromotionType, Name, Description, Level, PromotionClass) VALUES
('PROMOTION_CIVVI_BUILD_RAM', 'LOC_PROMOTION_CIVVI_BUILD_RAM_NAME', 'LOC_PROMOTION_CIVVI_BUILD_RAM_DESCRIPTION', 1, 'PROMOTION_CLASS_CIVVI_ENGINEER'),
('PROMOTION_CIVVI_BUILD_TOWER', 'LOC_PROMOTION_CIVVI_BUILD_TOWER_NAME', 'LOC_PROMOTION_CIVVI_BUILD_TOWER_DESCRIPTION', 1, 'PROMOTION_CLASS_CIVVI_ENGINEER');
UPDATE Units SET PromotionClass = 'PROMOTION_CLASS_CIVVI_ENGINEER', InitialLevel = 3, NumRandomChoices = 2
WHERE UnitType = 'UNIT_MILITARY_ENGINEER';

-- Where and when: in woods, outside the owner's territory, with the unit's own technology, before Military Science.
INSERT INTO Requirements (RequirementId, RequirementType, Inverse) VALUES
('CIVVI_REQUIRES_RAM_TECH', 'REQUIREMENT_PLAYER_HAS_TECHNOLOGY', 0),
('CIVVI_REQUIRES_TOWER_TECH', 'REQUIREMENT_PLAYER_HAS_TECHNOLOGY', 0),
('CIVVI_REQUIRES_NO_MILITARY_SCIENCE', 'REQUIREMENT_PLAYER_HAS_TECHNOLOGY', 1);
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_REQUIRES_NO_MILITARY_SCIENCE', 'TechnologyType', 'TECH_MILITARY_SCIENCE');
INSERT INTO RequirementArguments (RequirementId, Name, Value)
SELECT 'CIVVI_REQUIRES_RAM_TECH', 'TechnologyType', PrereqTech FROM Units WHERE UnitType = 'UNIT_BATTERING_RAM'
UNION ALL SELECT 'CIVVI_REQUIRES_TOWER_TECH', 'TechnologyType', PrereqTech FROM Units WHERE UnitType = 'UNIT_SIEGE_TOWER';
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('CIVVI_CAN_BUILD_RAM', 'REQUIREMENTSET_TEST_ALL'), ('CIVVI_CAN_BUILD_TOWER', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('CIVVI_CAN_BUILD_RAM', 'PLOT_IS_FOREST_REQUIREMENT'),
('CIVVI_CAN_BUILD_RAM', 'REQUIRES_UNIT_NOT_IN_OWNER_TERRITORY'),
('CIVVI_CAN_BUILD_RAM', 'CIVVI_REQUIRES_NO_MILITARY_SCIENCE'),
('CIVVI_CAN_BUILD_RAM', 'CIVVI_REQUIRES_RAM_TECH'),
('CIVVI_CAN_BUILD_TOWER', 'PLOT_IS_FOREST_REQUIREMENT'),
('CIVVI_CAN_BUILD_TOWER', 'REQUIRES_UNIT_NOT_IN_OWNER_TERRITORY'),
('CIVVI_CAN_BUILD_TOWER', 'CIVVI_REQUIRES_NO_MILITARY_SCIENCE'),
('CIVVI_CAN_BUILD_TOWER', 'CIVVI_REQUIRES_TOWER_TECH');

-- The unit comes from the same effect Great Generals use to raise one. RunOnce and Permanent as they have it,
-- so each promotion pays out once and the spent charge does not come back when the engineer moves on.
INSERT INTO Modifiers (ModifierId, ModifierType, RunOnce, Permanent, SubjectRequirementSetId) VALUES
('CIVVI_BUILD_RAM', 'MODIFIER_PLAYER_UNIT_GRANT_UNIT_WITH_EXPERIENCE', 1, 1, 'CIVVI_CAN_BUILD_RAM'),
('CIVVI_BUILD_RAM_CHARGE', 'MODIFIER_UNIT_ADJUST_BUILDER_CHARGES', 1, 1, 'CIVVI_CAN_BUILD_RAM'),
('CIVVI_BUILD_TOWER', 'MODIFIER_PLAYER_UNIT_GRANT_UNIT_WITH_EXPERIENCE', 1, 1, 'CIVVI_CAN_BUILD_TOWER'),
('CIVVI_BUILD_TOWER_CHARGE', 'MODIFIER_UNIT_ADJUST_BUILDER_CHARGES', 1, 1, 'CIVVI_CAN_BUILD_TOWER');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_BUILD_RAM', 'UnitType', 'UNIT_BATTERING_RAM'), ('CIVVI_BUILD_RAM', 'Experience', '0'),
('CIVVI_BUILD_RAM', 'UniqueOverride', '1'),
('CIVVI_BUILD_TOWER', 'UnitType', 'UNIT_SIEGE_TOWER'), ('CIVVI_BUILD_TOWER', 'Experience', '0'),
('CIVVI_BUILD_TOWER', 'UniqueOverride', '1'),
('CIVVI_BUILD_RAM_CHARGE', 'Amount', '-1'), ('CIVVI_BUILD_TOWER_CHARGE', 'Amount', '-1');
INSERT INTO UnitPromotionModifiers (UnitPromotionType, ModifierId) VALUES
('PROMOTION_CIVVI_BUILD_RAM', 'CIVVI_BUILD_RAM'), ('PROMOTION_CIVVI_BUILD_RAM', 'CIVVI_BUILD_RAM_CHARGE'),
('PROMOTION_CIVVI_BUILD_TOWER', 'CIVVI_BUILD_TOWER'), ('PROMOTION_CIVVI_BUILD_TOWER', 'CIVVI_BUILD_TOWER_CHARGE');
