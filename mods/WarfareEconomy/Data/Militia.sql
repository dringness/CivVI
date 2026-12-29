-- The Militia: a citizen with a spear. It costs 1 population and very little production, is weak in a fight, and guards the
-- home land against raids: an enemy next to it cannot pillage. It answers small raids and nothing else. Infantry, archers
-- and knights walk over it, and a raid on two sides gets around it. It fights better at home and worse everywhere else. The citizen never comes
-- back, so in exchange it can work: it repairs what raiders burned, or builds one Fort.
INSERT INTO Types (Type, Kind) VALUES
('UNIT_CIVVI_MILITIA', 'KIND_UNIT'),
('ABILITY_CIVVI_MILITIA', 'KIND_ABILITY'), ('ABILITY_CIVVI_RAID_BLOCKED', 'KIND_ABILITY'), ('ABILITY_CIVVI_CARAVAN_GUARDED', 'KIND_ABILITY'),
('MODIFIER_CIVVI_UNIT_CHANGE_OPERATION', 'KIND_MODIFIER');
INSERT INTO Tags (Tag, Vocabulary) VALUES ('CLASS_CIVVI_MILITIA', 'ABILITY_CLASS');

-- The Settler's rules for population: the city needs 2 and loses 1. The price rises with the game, so an average city needs 2 to 3
-- turns for one in any era: 20 at the start (a Warrior is 40), near 50 in the Classical Era, 85 in the Medieval, 135 in the
-- Industrial, 165 in the Modern and 200 in the Atomic. So a guard has to be planned: called after the raiders arrive, it saves
-- one tile in seven. It is not a cheap wall either, because each one costs a citizen. No zone of control: armies march past it.
INSERT INTO Units (UnitType, Name, Description, BaseSightRange, BaseMoves, Combat, Domain, FormationClass, PromotionClass,
  ZoneOfControl, Cost, CostProgressionModel, CostProgressionParam1, PopulationCost, PrereqPopulation, PurchaseYield, Maintenance, BuildCharges, AdvisorType)
VALUES ('UNIT_CIVVI_MILITIA', 'LOC_UNIT_CIVVI_MILITIA_NAME', 'LOC_UNIT_CIVVI_MILITIA_DESCRIPTION',
  2, 2, 10, 'DOMAIN_LAND', 'FORMATION_CLASS_LAND_COMBAT', 'PROMOTION_CLASS_MELEE',
  0, 20, 'COST_PROGRESSION_GAME_PROGRESS', 1200, 1, 2, 'YIELD_GOLD', 1, 1, 'ADVISOR_CONQUEST');
-- One build charge, like the Roman Legion. The game lets any unit that still has a charge repair pillaged tiles without using
-- it, so the charge is a choice: keep it and go on repairing, or spend it on a Fort (or on clearing a forest) and only fight.
INSERT INTO Improvement_ValidBuildUnits (ImprovementType, UnitType) VALUES ('IMPROVEMENT_FORT', 'UNIT_CIVVI_MILITIA');
-- No corps or armies: three citizens would otherwise fight better than the era's infantry. Only for full civilizations.
INSERT INTO Units_XP2 (UnitType, CanFormMilitaryFormation, MajorCivOnly) VALUES ('UNIT_CIVVI_MILITIA', 0, 1);
-- No rows in UnitAiInfos on purpose: computer players would trade their cities' growth for units they cannot use well.

-- Its own class only. Bonuses for trained soldiers (Great Generals, the Commander, government and card bonuses) pass it by.
INSERT INTO TypeTags (Type, Tag) VALUES
('UNIT_CIVVI_MILITIA', 'CLASS_CIVVI_MILITIA'), ('ABILITY_CIVVI_MILITIA', 'CLASS_CIVVI_MILITIA'),
('ABILITY_CIVVI_CARAVAN_GUARDED', 'CLASS_TRADER'), ('ABILITY_CIVVI_RAID_BLOCKED', 'CLASS_ALL_COMBAT_UNITS');
-- An ability only reaches units that carry one of its classes, so the block lists every class a land or naval unit can have.
INSERT OR IGNORE INTO TypeTags (Type, Tag)
SELECT DISTINCT 'ABILITY_CIVVI_RAID_BLOCKED', t.Tag FROM TypeTags t JOIN Units u ON u.UnitType = t.Type
WHERE u.Combat > 0 AND u.Domain IN ('DOMAIN_LAND', 'DOMAIN_SEA');
-- With the Supply option on it needs supply abroad and can hold a fort or a city, like any land unit.
INSERT OR IGNORE INTO TypeTags (Type, Tag) SELECT 'UNIT_CIVVI_MILITIA', Tag FROM Tags
WHERE Tag IN ('CLASS_CIVVI_NEEDS_SUPPLY', 'CLASS_CIVVI_FORT_HOLDER');
INSERT INTO UnitAbilities (UnitAbilityType, Name, Description, Inactive, Permanent) VALUES
('ABILITY_CIVVI_MILITIA', 'LOC_ABILITY_CIVVI_MILITIA_NAME', 'LOC_ABILITY_CIVVI_MILITIA_DESCRIPTION', 0, 1),
('ABILITY_CIVVI_RAID_BLOCKED', 'LOC_ABILITY_CIVVI_RAID_BLOCKED_NAME', 'LOC_ABILITY_CIVVI_RAID_BLOCKED_DESCRIPTION', 1, 1),
('ABILITY_CIVVI_CARAVAN_GUARDED', 'LOC_ABILITY_CIVVI_CARAVAN_GUARDED_NAME', 'LOC_ABILITY_CIVVI_CARAVAN_GUARDED_DESCRIPTION', 1, 1);

-- Strength: 15 below the infantry of the era, as soon as the player knows its technology. No upgrade to pay for.
INSERT INTO Requirements (RequirementId, RequirementType)
SELECT 'CIVVI_MILITIA_KNOWS_' || UnitType, 'REQUIREMENT_PLAYER_HAS_TECHNOLOGY' FROM Units WHERE PrereqTech IS NOT NULL AND UnitType IN
('UNIT_SWORDSMAN', 'UNIT_MAN_AT_ARMS', 'UNIT_MUSKETMAN', 'UNIT_LINE_INFANTRY', 'UNIT_INFANTRY', 'UNIT_MECHANIZED_INFANTRY');
INSERT INTO RequirementArguments (RequirementId, Name, Value)
SELECT 'CIVVI_MILITIA_KNOWS_' || UnitType, 'TechnologyType', PrereqTech FROM Units
WHERE 'CIVVI_MILITIA_KNOWS_' || UnitType IN (SELECT RequirementId FROM Requirements);
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
SELECT 'CIVVI_MILITIA_AGE_' || UnitType, 'REQUIREMENTSET_TEST_ALL' FROM Units
WHERE 'CIVVI_MILITIA_KNOWS_' || UnitType IN (SELECT RequirementId FROM Requirements);
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
SELECT 'CIVVI_MILITIA_AGE_' || UnitType, 'CIVVI_MILITIA_KNOWS_' || UnitType FROM Units
WHERE 'CIVVI_MILITIA_KNOWS_' || UnitType IN (SELECT RequirementId FROM Requirements);
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
SELECT 'CIVVI_MILITIA_COMBAT_' || UnitType, 'MODIFIER_UNIT_ADJUST_BASE_COMBAT_STRENGTH', 'CIVVI_MILITIA_AGE_' || UnitType FROM Units
WHERE 'CIVVI_MILITIA_KNOWS_' || UnitType IN (SELECT RequirementId FROM Requirements);
-- Each step adds the difference to the one before; the first one starts from the 10 above.
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'CIVVI_MILITIA_COMBAT_' || u.UnitType, 'Amount', u.Combat - COALESCE((SELECT MAX(p.Combat) FROM Units p WHERE p.Combat < u.Combat
  AND 'CIVVI_MILITIA_KNOWS_' || p.UnitType IN (SELECT RequirementId FROM Requirements)), 25)
FROM Units u WHERE 'CIVVI_MILITIA_KNOWS_' || u.UnitType IN (SELECT RequirementId FROM Requirements);

-- Everything below works only while the Militia stands in its owner's land, except the penalty for standing anywhere else.
INSERT INTO Requirements (RequirementId, RequirementType, Inverse) VALUES
('CIVVI_MILITIA_ON_HOME_SOIL', 'REQUIREMENT_UNIT_IN_OWNER_TERRITORY', 0),
('CIVVI_MILITIA_NOT_ON_HOME_SOIL', 'REQUIREMENT_UNIT_IN_OWNER_TERRITORY', 1);
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
('CIVVI_MILITIA_ENEMY_NEXT_TO', 'REQUIREMENT_PLOT_ADJACENT_TO_OWNER_AT_WAR'),
('CIVVI_MILITIA_FRIEND_NEXT_TO', 'REQUIREMENT_PLOT_ADJACENT_TO_OWNER'),
('CIVVI_MILITIA_IS_TRADER', 'REQUIREMENT_UNIT_TAG_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_MILITIA_ENEMY_NEXT_TO', 'MinDistance', '1'), ('CIVVI_MILITIA_ENEMY_NEXT_TO', 'MaxDistance', '1'),
('CIVVI_MILITIA_FRIEND_NEXT_TO', 'MinDistance', '0'), ('CIVVI_MILITIA_FRIEND_NEXT_TO', 'MaxDistance', '1'),
('CIVVI_MILITIA_IS_TRADER', 'Tag', 'CLASS_TRADER');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('CIVVI_MILITIA_AT_HOME', 'REQUIREMENTSET_TEST_ALL'), ('CIVVI_MILITIA_AWAY', 'REQUIREMENTSET_TEST_ALL'),
('CIVVI_MILITIA_BLOCKS', 'REQUIREMENTSET_TEST_ALL'), ('CIVVI_MILITIA_GUARDS', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('CIVVI_MILITIA_AT_HOME', 'CIVVI_MILITIA_ON_HOME_SOIL'), ('CIVVI_MILITIA_AWAY', 'CIVVI_MILITIA_NOT_ON_HOME_SOIL'),
('CIVVI_MILITIA_BLOCKS', 'CIVVI_MILITIA_ENEMY_NEXT_TO'),
('CIVVI_MILITIA_GUARDS', 'CIVVI_MILITIA_FRIEND_NEXT_TO'), ('CIVVI_MILITIA_GUARDS', 'CIVVI_MILITIA_IS_TRADER');

-- 1. The block. An enemy unit next to a Militia loses the orders to pillage a tile, to pillage a road and to raid a coast.
-- The Varu weakens the enemies next to it with the same test. The game has the switch for orders but ships it only for all
-- units at once, so this adds the version for a single unit.
INSERT INTO DynamicModifiers (ModifierType, CollectionType, EffectType) VALUES
('MODIFIER_CIVVI_UNIT_CHANGE_OPERATION', 'COLLECTION_OWNER', 'EFFECT_CHANGE_UNIT_OPERATION_AVAILABILITY');
INSERT INTO Modifiers (ModifierId, ModifierType, OwnerRequirementSetId, SubjectRequirementSetId) VALUES
('CIVVI_MILITIA_BLOCK', 'MODIFIER_ALL_UNITS_GRANT_ABILITY', 'CIVVI_MILITIA_AT_HOME', 'CIVVI_MILITIA_BLOCKS'),
('CIVVI_RAID_BLOCKED_PILLAGE', 'MODIFIER_CIVVI_UNIT_CHANGE_OPERATION', NULL, NULL),
('CIVVI_RAID_BLOCKED_ROAD', 'MODIFIER_CIVVI_UNIT_CHANGE_OPERATION', NULL, NULL),
('CIVVI_RAID_BLOCKED_COAST', 'MODIFIER_CIVVI_UNIT_CHANGE_OPERATION', NULL, NULL),
-- 2. The player's own Traders on its tile or next to it cannot be plundered.
('CIVVI_MILITIA_GUARD', 'MODIFIER_PLAYER_UNITS_GRANT_ABILITY', 'CIVVI_MILITIA_AT_HOME', 'CIVVI_MILITIA_GUARDS'),
('CIVVI_CARAVAN_GUARDED_LAND', 'MODIFIER_PLAYER_UNIT_ADJUST_TRADE_ROUTE_PLUNDER_IMMUNITY', NULL, NULL),
('CIVVI_CARAVAN_GUARDED_SEA', 'MODIFIER_PLAYER_UNIT_ADJUST_TRADE_ROUTE_PLUNDER_IMMUNITY', NULL, NULL),
-- 3. +5 in its owner's land and -10 everywhere else, an ally's land included, against every enemy. So it is 10 below the era's
-- infantry at home and 25 below it abroad. A fight depends on the difference in strength, so 5 is worth the same in every era.
-- Vietnam's own bonus uses the same two tests. Abroad this adds to the -10 for being cut off. Like that one, the penalty needs the
-- Militia and the tile under attack to be abroad, so an attack from home across the border gets neither the +5 nor the -10.
('CIVVI_MILITIA_HOME_STRENGTH', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', NULL, 'CIVVI_MILITIA_AT_HOME'),
('CIVVI_MILITIA_AWAY_STRENGTH', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', 'CIVVI_MILITIA_AWAY', 'CIVVI_MILITIA_AWAY'),
-- 4. Every enemy it kills pays Gold equal to twice the victim's strength. Online speed pays half: 36 for a Horseman.
('CIVVI_MILITIA_BOUNTY', 'MODIFIER_UNIT_ADJUST_POST_COMBAT_YIELD', NULL, 'CIVVI_MILITIA_AT_HOME');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_MILITIA_BLOCK', 'AbilityType', 'ABILITY_CIVVI_RAID_BLOCKED'),
('CIVVI_RAID_BLOCKED_PILLAGE', 'OperationType', 'UNITOPERATION_PILLAGE'), ('CIVVI_RAID_BLOCKED_PILLAGE', 'Available', '0'),
('CIVVI_RAID_BLOCKED_ROAD', 'OperationType', 'UNITOPERATION_PILLAGE_ROUTE'), ('CIVVI_RAID_BLOCKED_ROAD', 'Available', '0'),
('CIVVI_RAID_BLOCKED_COAST', 'OperationType', 'UNITOPERATION_COASTAL_RAID'), ('CIVVI_RAID_BLOCKED_COAST', 'Available', '0'),
('CIVVI_MILITIA_GUARD', 'AbilityType', 'ABILITY_CIVVI_CARAVAN_GUARDED'),
('CIVVI_CARAVAN_GUARDED_LAND', 'DomainType', 'DOMAIN_LAND'), ('CIVVI_CARAVAN_GUARDED_SEA', 'DomainType', 'DOMAIN_SEA'),
('CIVVI_MILITIA_HOME_STRENGTH', 'Amount', '5'), ('CIVVI_MILITIA_AWAY_STRENGTH', 'Amount', '-10'),
('CIVVI_MILITIA_BOUNTY', 'YieldType', 'YIELD_GOLD'), ('CIVVI_MILITIA_BOUNTY', 'PercentDefeatedStrength', '200');
INSERT INTO ModifierStrings (ModifierId, Context, Text) VALUES
('CIVVI_MILITIA_HOME_STRENGTH', 'Preview', 'LOC_CIVVI_MILITIA_HOME_PREVIEW'),
('CIVVI_MILITIA_AWAY_STRENGTH', 'Preview', 'LOC_CIVVI_MILITIA_AWAY_PREVIEW');
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId)
SELECT CASE WHEN ModifierId LIKE 'CIVVI_RAID_BLOCKED_%' THEN 'ABILITY_CIVVI_RAID_BLOCKED'
  WHEN ModifierId LIKE 'CIVVI_CARAVAN_GUARDED_%' THEN 'ABILITY_CIVVI_CARAVAN_GUARDED' ELSE 'ABILITY_CIVVI_MILITIA' END, ModifierId
FROM Modifiers WHERE ModifierId LIKE 'CIVVI_MILITIA_%' OR ModifierId LIKE 'CIVVI_RAID_BLOCKED_%' OR ModifierId LIKE 'CIVVI_CARAVAN_GUARDED_%';
