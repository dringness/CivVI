-- 4. Food supply: from the Classical Era, land units of human players go hungry outside friendly territory,
-- in enemy land and in neutral land alike. Hungry units lose their free healing and fight at -5. On or next to a farm or a
-- Supply Wagon they are fed. Friendly land is your own and, if the game's check covers it, that of allies and city-states
-- you are suzerain of. Scouts and other recon units, and units at sea, are never hungry.
-- Computer players are exempt, so their invasions do not weaken.
INSERT INTO Types (Type, Kind) VALUES
('UNIT_CIVVI_SUPPLY_WAGON', 'KIND_UNIT'), ('ABILITY_CIVVI_HUNGRY', 'KIND_ABILITY');

-- The Supply Wagon: a civilian like the Builder. It shares a tile with a combat unit, links with it, and can be captured
-- and used by the enemy. It costs 1 population, as a Settler does, and needs the same city size.
INSERT INTO Units (UnitType, Name, Description, BaseSightRange, BaseMoves, Domain, FormationClass, Cost, PopulationCost, PrereqPopulation,
  CanCapture, PurchaseYield, Maintenance, PrereqTech, AdvisorType)
SELECT 'UNIT_CIVVI_SUPPLY_WAGON', 'LOC_UNIT_CIVVI_SUPPLY_WAGON_NAME', 'LOC_UNIT_CIVVI_SUPPLY_WAGON_DESCRIPTION',
  2, 2, 'DOMAIN_LAND', 'FORMATION_CLASS_CIVILIAN', 80, 1, PrereqPopulation, 0, 'YIELD_GOLD', 1, 'TECH_THE_WHEEL', 'ADVISOR_CONQUEST'
FROM Units WHERE UnitType = 'UNIT_SETTLER';
INSERT INTO UnitCaptures (CapturedUnitType, BecomesUnitType) VALUES ('UNIT_CIVVI_SUPPLY_WAGON', 'UNIT_CIVVI_SUPPLY_WAGON');
INSERT INTO TypeTags (Type, Tag) VALUES
('UNIT_CIVVI_SUPPLY_WAGON', 'CLASS_LANDCIVILIAN'), ('ABILITY_CIVVI_HUNGRY', 'CLASS_ALL_COMBAT_UNITS');

-- Who and when: human players, once the game reaches the Classical Era.
INSERT INTO Requirements (RequirementId, RequirementType, Inverse) VALUES
('CIVVI_FOOD_HUMAN', 'REQUIREMENT_PLAYER_IS_HUMAN', 0),
('CIVVI_FOOD_CLASSICAL', 'REQUIREMENT_GAME_ERA_ATLEAST_EXPANSION', 0),
-- Which units: land units that are not recon units and not embarked.
('CIVVI_FOOD_LAND_UNIT', 'REQUIREMENT_UNIT_DOMAIN_MATCHES', 0),
('CIVVI_FOOD_NOT_RECON', 'REQUIREMENT_UNIT_PROMOTION_CLASS_MATCHES', 1),
('CIVVI_FOOD_NOT_EMBARKED', 'REQUIREMENT_UNIT_EMBARKED', 1),
-- Where: outside your own land and friendly land, away from farms and wagons.
('CIVVI_FOOD_NOT_OWN_LAND', 'REQUIREMENT_UNIT_IN_OWNER_TERRITORY', 1),
('CIVVI_FOOD_NOT_FRIENDLY_LAND', 'REQUIREMENT_PLOT_ADJACENT_FRIENDLY_TERRITORY', 1),
('CIVVI_FOOD_NOT_ON_FARM', 'REQUIREMENT_PLOT_IMPROVEMENT_TYPE_MATCHES', 1),
('CIVVI_FOOD_NO_FARM_NEAR', 'REQUIREMENT_PLOT_ADJACENT_IMPROVEMENT_TYPE_MATCHES', 1),
('CIVVI_FOOD_NO_WAGON_NEAR', 'REQUIREMENT_PLOT_ADJACENT_FRIENDLY_UNIT_TYPE_MATCHES', 1);
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_FOOD_CLASSICAL', 'EraType', 'ERA_CLASSICAL'),
('CIVVI_FOOD_LAND_UNIT', 'UnitDomain', 'DOMAIN_LAND'),
('CIVVI_FOOD_NOT_RECON', 'UnitPromotionClass', 'PROMOTION_CLASS_RECON'),
('CIVVI_FOOD_NOT_FRIENDLY_LAND', 'MinRange', '0'), ('CIVVI_FOOD_NOT_FRIENDLY_LAND', 'MaxRange', '0'),
('CIVVI_FOOD_NOT_ON_FARM', 'ImprovementType', 'IMPROVEMENT_FARM'),
('CIVVI_FOOD_NO_FARM_NEAR', 'ImprovementType', 'IMPROVEMENT_FARM'),
('CIVVI_FOOD_NO_WAGON_NEAR', 'UnitType', 'UNIT_CIVVI_SUPPLY_WAGON'), ('CIVVI_FOOD_NO_WAGON_NEAR', 'IncludeCenter', '1');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('CIVVI_FOOD_RULE_ACTIVE', 'REQUIREMENTSET_TEST_ALL'), ('CIVVI_FOOD_UNIT_HUNGRY', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('CIVVI_FOOD_RULE_ACTIVE', 'CIVVI_FOOD_HUMAN'), ('CIVVI_FOOD_RULE_ACTIVE', 'CIVVI_FOOD_CLASSICAL'),
('CIVVI_FOOD_UNIT_HUNGRY', 'CIVVI_FOOD_LAND_UNIT'), ('CIVVI_FOOD_UNIT_HUNGRY', 'CIVVI_FOOD_NOT_RECON'),
('CIVVI_FOOD_UNIT_HUNGRY', 'CIVVI_FOOD_NOT_EMBARKED'),
('CIVVI_FOOD_UNIT_HUNGRY', 'CIVVI_FOOD_NOT_OWN_LAND'), ('CIVVI_FOOD_UNIT_HUNGRY', 'CIVVI_FOOD_NOT_FRIENDLY_LAND'),
('CIVVI_FOOD_UNIT_HUNGRY', 'CIVVI_FOOD_NOT_ON_FARM'), ('CIVVI_FOOD_UNIT_HUNGRY', 'CIVVI_FOOD_NO_FARM_NEAR'),
('CIVVI_FOOD_UNIT_HUNGRY', 'CIVVI_FOOD_NO_WAGON_NEAR');

-- What: an ability named Hungry, so the player sees it on the unit. It comes and goes as the unit moves, like a Great
-- General's bonus. Several wagons cannot add up, because being fed only takes Hungry away. Medics heal hungry units as usual.
INSERT INTO UnitAbilities (UnitAbilityType, Name, Description, Inactive, Permanent) VALUES
('ABILITY_CIVVI_HUNGRY', 'LOC_ABILITY_CIVVI_HUNGRY_NAME', 'LOC_ABILITY_CIVVI_HUNGRY_DESCRIPTION', 1, 0);
INSERT INTO Modifiers (ModifierId, ModifierType, OwnerRequirementSetId, SubjectRequirementSetId) VALUES
('CIVVI_FOOD_GRANT_HUNGRY', 'MODIFIER_PLAYER_UNITS_GRANT_ABILITY', 'CIVVI_FOOD_RULE_ACTIVE', 'CIVVI_FOOD_UNIT_HUNGRY'),
('CIVVI_FOOD_HUNGRY_STRENGTH', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', NULL, NULL),
('CIVVI_FOOD_HUNGRY_HEALING_ENEMY', 'MODIFIER_PLAYER_UNIT_ADJUST_HEAL_PER_TURN', NULL, NULL),
('CIVVI_FOOD_HUNGRY_HEALING_NEUTRAL', 'MODIFIER_PLAYER_UNIT_ADJUST_HEAL_PER_TURN', NULL, NULL);
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_FOOD_GRANT_HUNGRY', 'AbilityType', 'ABILITY_CIVVI_HUNGRY'),
('CIVVI_FOOD_HUNGRY_STRENGTH', 'Amount', '-5'),
('CIVVI_FOOD_HUNGRY_HEALING_ENEMY', 'Type', 'ENEMY'), ('CIVVI_FOOD_HUNGRY_HEALING_NEUTRAL', 'Type', 'NEUTRAL');
-- Take away exactly what the land gives for free: 5 a turn in enemy land, 10 in neutral land.
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'CIVVI_FOOD_HUNGRY_HEALING_ENEMY', 'Amount', '-' || Value FROM GlobalParameters WHERE Name = 'COMBAT_HEAL_LAND_ENEMY'
UNION ALL
SELECT 'CIVVI_FOOD_HUNGRY_HEALING_NEUTRAL', 'Amount', '-' || Value FROM GlobalParameters WHERE Name = 'COMBAT_HEAL_LAND_NEUTRAL';
INSERT INTO ModifierStrings (ModifierId, Context, Text) VALUES
('CIVVI_FOOD_HUNGRY_STRENGTH', 'Preview', 'LOC_CIVVI_FOOD_HUNGRY_PREVIEW');
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
('ABILITY_CIVVI_HUNGRY', 'CIVVI_FOOD_HUNGRY_STRENGTH'),
('ABILITY_CIVVI_HUNGRY', 'CIVVI_FOOD_HUNGRY_HEALING_ENEMY'), ('ABILITY_CIVVI_HUNGRY', 'CIVVI_FOOD_HUNGRY_HEALING_NEUTRAL');
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES ('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_FOOD_GRANT_HUNGRY');
