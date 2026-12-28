-- 10. Caravans Haul Ore: a distant mine fills the stockpile only while a caravan from the capital visits.
-- "Distant" means 10 or more tiles from your capital. Human players only; computer players keep the
-- normal rule. CaravanOreRates.sql belongs to this option too.
-- The game's data cannot ask where a trade route starts or ends. A Trader can only start a route from the
-- city it stands in, and it always finishes back there. So a Trader built in the capital, which cannot be
-- moved to another city, is always on a route that starts and ends at the capital.
INSERT OR IGNORE INTO Requirements (RequirementId, RequirementType) VALUES
('CIVVI_WC_REQUIRES_DISTANT', 'REQUIREMENT_PLOT_NEAR_CAPITAL');
INSERT OR IGNORE INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_WC_REQUIRES_DISTANT', 'MinDistance', '10'),
('CIVVI_WC_REQUIRES_DISTANT', 'MaxDistance', '999');
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
('CIVVI_ORE_REQUIRES_HUMAN', 'REQUIREMENT_PLAYER_IS_HUMAN'),
('CIVVI_ORE_REQUIRES_TRADER', 'REQUIREMENT_UNIT_TYPE_MATCHES'),
('CIVVI_ORE_REQUIRES_CARAVAN_NEAR', 'REQUIREMENT_PLOT_ADJACENT_TO_OWNER');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_ORE_REQUIRES_TRADER', 'UnitType', 'UNIT_TRADER'),
('CIVVI_ORE_REQUIRES_CARAVAN_NEAR', 'MinDistance', '0'),
('CIVVI_ORE_REQUIRES_CARAVAN_NEAR', 'MaxDistance', '3');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('CIVVI_ORE_HUMAN', 'REQUIREMENTSET_TEST_ALL'),
('CIVVI_ORE_TRADER', 'REQUIREMENTSET_TEST_ALL'),
('CIVVI_ORE_DISTANT_CITY', 'REQUIREMENTSET_TEST_ALL'),
('CIVVI_ORE_VISITED_CITY', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('CIVVI_ORE_HUMAN', 'CIVVI_ORE_REQUIRES_HUMAN'),
('CIVVI_ORE_TRADER', 'CIVVI_ORE_REQUIRES_TRADER'),
('CIVVI_ORE_DISTANT_CITY', 'CIVVI_WC_REQUIRES_DISTANT'),
('CIVVI_ORE_VISITED_CITY', 'CIVVI_WC_REQUIRES_DISTANT'),
('CIVVI_ORE_VISITED_CITY', 'CIVVI_ORE_REQUIRES_CARAVAN_NEAR');

INSERT INTO Types (Type, Kind) VALUES ('ABILITY_CIVVI_CARAVAN', 'KIND_ABILITY');
INSERT INTO TypeTags (Type, Tag) VALUES ('ABILITY_CIVVI_CARAVAN', 'CLASS_TRADER');
INSERT INTO UnitAbilities (UnitAbilityType, Name, Description, Inactive) VALUES
('ABILITY_CIVVI_CARAVAN', 'LOC_ABILITY_CIVVI_CARAVAN_NAME', 'LOC_ABILITY_CIVVI_CARAVAN_DESCRIPTION', 1);

-- IDLE: every improved strategic resource of a distant city sends 2 less a turn, which leaves 0.
-- GRANT: the Palace marks Traders built in its city as royal caravans.
-- VISIT: a royal caravan within 3 tiles makes the city send 6 a turn. Two caravans do not add up.
INSERT INTO Modifiers (ModifierId, ModifierType, OwnerRequirementSetId, SubjectRequirementSetId, SubjectStackLimit) VALUES
('CIVVI_ORE_IDLE', 'MODIFIER_PLAYER_CITIES_ATTACH_MODIFIER', 'CIVVI_ORE_HUMAN', 'CIVVI_ORE_DISTANT_CITY', NULL),
('CIVVI_ORE_IDLE_AMOUNT', 'MODIFIER_SINGLE_CITY_ADJUST_EXTRA_ACCUMULATION', NULL, NULL, NULL),
('CIVVI_ORE_GRANT', 'MODIFIER_SINGLE_CITY_GRANT_ABILITY_FOR_TRAINED_UNITS', 'CIVVI_ORE_HUMAN', 'CIVVI_ORE_TRADER', NULL),
('CIVVI_ORE_VISIT', 'MODIFIER_PLAYER_CITIES_ATTACH_MODIFIER', NULL, 'CIVVI_ORE_VISITED_CITY', 1),
('CIVVI_ORE_VISIT_AMOUNT', 'MODIFIER_SINGLE_CITY_ADJUST_EXTRA_ACCUMULATION', NULL, NULL, NULL);
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_ORE_IDLE', 'ModifierId', 'CIVVI_ORE_IDLE_AMOUNT'),
('CIVVI_ORE_IDLE_AMOUNT', 'Amount', '-2'),
('CIVVI_ORE_GRANT', 'AbilityType', 'ABILITY_CIVVI_CARAVAN'),
('CIVVI_ORE_VISIT', 'ModifierId', 'CIVVI_ORE_VISIT_AMOUNT'),
('CIVVI_ORE_VISIT_AMOUNT', 'Amount', '6');
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
('ABILITY_CIVVI_CARAVAN', 'CIVVI_ORE_VISIT');
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES
('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_ORE_IDLE');
INSERT INTO BuildingModifiers (BuildingType, ModifierId) VALUES
('BUILDING_PALACE', 'CIVVI_ORE_GRANT');

-- Hide the button that moves a Trader to another city, so a royal caravan cannot be based on the frontier.
UPDATE UnitOperations SET VisibleInUI = 0 WHERE OperationType = 'UNITOPERATION_TELEPORT_TO_CITY';
