-- 18. The Commander: one trained leader who fights like the cavalry of the era, gives nearby land units +3
-- (a Great General gives +5), halves the penalty of units that are cut off from supply, and recruits at barbarian camps.
-- Needs an Armory.
INSERT INTO Types (Type, Kind) VALUES
('UNIT_CIVVI_COMMANDER', 'KIND_UNIT'),
('ABILITY_CIVVI_COMMANDER', 'KIND_ABILITY'), ('ABILITY_CIVVI_COMMANDER_STRENGTH', 'KIND_ABILITY');
INSERT INTO Tags (Tag, Vocabulary) VALUES ('CLASS_CIVVI_COMMANDER', 'ABILITY_CLASS');

-- Starts as a Horseman without the horses, and arrives with the Armory's technology.
-- The price rises with the game and stays above the cavalry of the era: about 145 in the Classical Era, 265 in the Medieval,
-- 425 in the Industrial and 520 in the Modern. It needs no horses, no oil and no upgrades, so at a lower price
-- an army of nothing but Commanders would be the best buy.
INSERT INTO Units (UnitType, Name, Description, BaseSightRange, BaseMoves, Combat, Domain, FormationClass, PromotionClass,
  ZoneOfControl, Cost, CostProgressionModel, CostProgressionParam1, PurchaseYield, Maintenance, PrereqTech, AdvisorType)
SELECT 'UNIT_CIVVI_COMMANDER', 'LOC_UNIT_CIVVI_COMMANDER_NAME', 'LOC_UNIT_CIVVI_COMMANDER_DESCRIPTION',
  h.BaseSightRange, h.BaseMoves, h.Combat, h.Domain, h.FormationClass, h.PromotionClass,
  1, 40, 'COST_PROGRESSION_GAME_PROGRESS', 2000, 'YIELD_GOLD', 4,
  (SELECT PrereqTech FROM Buildings WHERE BuildingType = 'BUILDING_ARMORY'), 'ADVISOR_CONQUEST'
FROM Units h WHERE h.UnitType = 'UNIT_HORSEMAN';
INSERT INTO Unit_BuildingPrereqs (Unit, PrereqBuilding) VALUES ('UNIT_CIVVI_COMMANDER', 'BUILDING_ARMORY');
INSERT INTO UnitAiInfos (UnitType, AiType) VALUES
('UNIT_CIVVI_COMMANDER', 'UNITAI_COMBAT'), ('UNIT_CIVVI_COMMANDER', 'UNITTYPE_LAND_COMBAT'),
('UNIT_CIVVI_COMMANDER', 'UNITTYPE_MELEE'), ('UNIT_CIVVI_COMMANDER', 'UNITTYPE_CAVALRY');
-- Light cavalry in every way: promotions, training bonuses and anti-cavalry weaknesses. If the Combat option is on, its rule for mounted units too.
INSERT INTO TypeTags (Type, Tag) VALUES
('UNIT_CIVVI_COMMANDER', 'CLASS_LIGHT_CAVALRY'), ('UNIT_CIVVI_COMMANDER', 'CLASS_CIVVI_COMMANDER'),
('ABILITY_CIVVI_COMMANDER', 'CLASS_CIVVI_COMMANDER');
INSERT OR IGNORE INTO TypeTags (Type, Tag)
SELECT 'UNIT_CIVVI_COMMANDER', Tag FROM Tags WHERE Tag = 'CLASS_CIVVI_MOUNTED';
-- With the Supply option on it needs supply in enemy land, like all light cavalry, and it can hold a fort.
INSERT OR IGNORE INTO TypeTags (Type, Tag)
SELECT 'UNIT_CIVVI_COMMANDER', Tag FROM Tags
WHERE Tag IN ('CLASS_CIVVI_NEEDS_SUPPLY', 'CLASS_CIVVI_HORSES', 'CLASS_CIVVI_FORT_HOLDER');
INSERT INTO UnitAbilities (UnitAbilityType, Name, Description, Inactive, Permanent) VALUES
('ABILITY_CIVVI_COMMANDER', 'LOC_ABILITY_CIVVI_COMMANDER_NAME', 'LOC_ABILITY_CIVVI_COMMANDER_DESCRIPTION', 0, 1),
('ABILITY_CIVVI_COMMANDER_STRENGTH', 'LOC_UNIT_CIVVI_COMMANDER_NAME', 'LOC_ABILITY_CIVVI_COMMANDER_STRENGTH_DESCRIPTION', 1, 0);

-- Technologies used below, as "has it" and "does not have it yet". Read from the units, so other mods' changes carry over.
INSERT INTO Requirements (RequirementId, RequirementType, Inverse)
SELECT DISTINCT 'CIVVI_COMMANDER_HAS_' || PrereqTech, 'REQUIREMENT_PLAYER_HAS_TECHNOLOGY', 0 FROM Units WHERE PrereqTech IS NOT NULL AND UnitType IN
('UNIT_COURSER', 'UNIT_CAVALRY', 'UNIT_TANK', 'UNIT_MODERN_ARMOR', 'UNIT_SWORDSMAN', 'UNIT_MAN_AT_ARMS', 'UNIT_MUSKETMAN', 'UNIT_LINE_INFANTRY', 'UNIT_INFANTRY', 'UNIT_MECHANIZED_INFANTRY')
UNION SELECT DISTINCT 'CIVVI_COMMANDER_LACKS_' || PrereqTech, 'REQUIREMENT_PLAYER_HAS_TECHNOLOGY', 1 FROM Units WHERE PrereqTech IS NOT NULL AND UnitType IN
('UNIT_SWORDSMAN', 'UNIT_MAN_AT_ARMS', 'UNIT_MUSKETMAN', 'UNIT_LINE_INFANTRY', 'UNIT_INFANTRY', 'UNIT_MECHANIZED_INFANTRY');
INSERT INTO RequirementArguments (RequirementId, Name, Value)
SELECT RequirementId, 'TechnologyType', REPLACE(REPLACE(RequirementId, 'CIVVI_COMMANDER_HAS_', ''), 'CIVVI_COMMANDER_LACKS_', '')
FROM Requirements WHERE RequirementId LIKE 'CIVVI_COMMANDER_HAS_%' OR RequirementId LIKE 'CIVVI_COMMANDER_LACKS_%';

-- Strength and moves follow Horseman, Courser, Cavalry, Tank and Modern Armor. Each step adds the difference to the
-- one before, as soon as the player knows the technology. No upgrade to pay for.
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
SELECT 'CIVVI_COMMANDER_AGE_' || UnitType, 'REQUIREMENTSET_TEST_ALL' FROM Units
WHERE UnitType IN ('UNIT_COURSER', 'UNIT_CAVALRY', 'UNIT_TANK', 'UNIT_MODERN_ARMOR');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
SELECT 'CIVVI_COMMANDER_AGE_' || UnitType, 'CIVVI_COMMANDER_HAS_' || PrereqTech FROM Units
WHERE UnitType IN ('UNIT_COURSER', 'UNIT_CAVALRY', 'UNIT_TANK', 'UNIT_MODERN_ARMOR');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
SELECT 'CIVVI_COMMANDER_COMBAT_' || UnitType, 'MODIFIER_UNIT_ADJUST_BASE_COMBAT_STRENGTH', 'CIVVI_COMMANDER_AGE_' || UnitType FROM Units
WHERE UnitType IN ('UNIT_COURSER', 'UNIT_CAVALRY', 'UNIT_TANK', 'UNIT_MODERN_ARMOR');
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'CIVVI_COMMANDER_COMBAT_' || u.UnitType, 'Amount', u.Combat - (SELECT MAX(p.Combat) FROM Units p WHERE p.Combat < u.Combat
  AND p.UnitType IN ('UNIT_HORSEMAN', 'UNIT_COURSER', 'UNIT_CAVALRY', 'UNIT_TANK', 'UNIT_MODERN_ARMOR'))
FROM Units u WHERE u.UnitType IN ('UNIT_COURSER', 'UNIT_CAVALRY', 'UNIT_TANK', 'UNIT_MODERN_ARMOR');
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId)
SELECT 'CIVVI_COMMANDER_MOVES_' || u.UnitType, 'MODIFIER_PLAYER_UNIT_ADJUST_MOVEMENT', 'CIVVI_COMMANDER_AGE_' || u.UnitType
FROM Units u WHERE u.UnitType IN ('UNIT_COURSER', 'UNIT_CAVALRY', 'UNIT_TANK', 'UNIT_MODERN_ARMOR')
AND u.BaseMoves > (SELECT MAX(p.BaseMoves) FROM Units p WHERE p.Combat < u.Combat
  AND p.UnitType IN ('UNIT_HORSEMAN', 'UNIT_COURSER', 'UNIT_CAVALRY', 'UNIT_TANK', 'UNIT_MODERN_ARMOR'));
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT 'CIVVI_COMMANDER_MOVES_' || u.UnitType, 'Amount', u.BaseMoves - (SELECT MAX(p.BaseMoves) FROM Units p WHERE p.Combat < u.Combat
  AND p.UnitType IN ('UNIT_HORSEMAN', 'UNIT_COURSER', 'UNIT_CAVALRY', 'UNIT_TANK', 'UNIT_MODERN_ARMOR'))
FROM Units u WHERE 'CIVVI_COMMANDER_MOVES_' || u.UnitType IN (SELECT ModifierId FROM Modifiers);

-- The aura: +3 to land units within 2 tiles, in every era, without a movement bonus. Two Commanders do not add up,
-- a Commander does not boost another one or itself, and a unit that already has a Great General's +5 gets nothing extra.
INSERT INTO TypeTags (Type, Tag)
SELECT 'ABILITY_CIVVI_COMMANDER_STRENGTH', Tag FROM TypeTags WHERE Type = 'ABILITY_GREAT_GENERAL_STRENGTH';
INSERT INTO Requirements (RequirementId, RequirementType, Inverse) VALUES
('CIVVI_COMMANDER_NEAR', 'REQUIREMENT_PLOT_ADJACENT_TO_OWNER', 0),
('CIVVI_COMMANDER_LAND', 'REQUIREMENT_UNIT_DOMAIN_MATCHES', 0),
('CIVVI_COMMANDER_NOT_ITSELF', 'REQUIREMENT_UNIT_TAG_MATCHES', 1),
('CIVVI_COMMANDER_NO_GENERAL', 'REQUIREMENT_UNIT_HAS_ABILITY', 1),
('CIVVI_COMMANDER_CUT_OFF', 'REQUIREMENT_UNIT_HAS_ABILITY', 0),
('CIVVI_COMMANDER_NO_SUPPLY', 'REQUIREMENT_UNIT_HAS_ABILITY', 1),
('CIVVI_COMMANDER_NO_TANK', 'REQUIREMENT_UNIT_HAS_ABILITY', 1);
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_COMMANDER_NEAR', 'MinDistance', '0'), ('CIVVI_COMMANDER_NEAR', 'MaxDistance', '2'),
('CIVVI_COMMANDER_LAND', 'UnitDomain', 'DOMAIN_LAND'),
('CIVVI_COMMANDER_NOT_ITSELF', 'Tag', 'CLASS_CIVVI_COMMANDER'),
('CIVVI_COMMANDER_NO_GENERAL', 'UnitAbilityType', 'ABILITY_GREAT_GENERAL_STRENGTH'),
('CIVVI_COMMANDER_CUT_OFF', 'UnitAbilityType', 'ABILITY_CIVVI_CUT_OFF'),
('CIVVI_COMMANDER_NO_SUPPLY', 'UnitAbilityType', 'ABILITY_CIVVI_SUPPLIED'),
('CIVVI_COMMANDER_NO_TANK', 'UnitAbilityType', 'ABILITY_CIVVI_HALF_SUPPLIED');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('CIVVI_COMMANDER_AURA', 'REQUIREMENTSET_TEST_ALL'), ('CIVVI_COMMANDER_AURA_ALONE', 'REQUIREMENTSET_TEST_ALL'),
('CIVVI_COMMANDER_HOLDS_THEM', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('CIVVI_COMMANDER_AURA', 'CIVVI_COMMANDER_NEAR'), ('CIVVI_COMMANDER_AURA', 'CIVVI_COMMANDER_LAND'),
('CIVVI_COMMANDER_AURA', 'CIVVI_COMMANDER_NOT_ITSELF'),
('CIVVI_COMMANDER_AURA_ALONE', 'CIVVI_COMMANDER_NO_GENERAL'),
('CIVVI_COMMANDER_HOLDS_THEM', 'CIVVI_COMMANDER_NO_GENERAL'), ('CIVVI_COMMANDER_HOLDS_THEM', 'CIVVI_COMMANDER_CUT_OFF'),
('CIVVI_COMMANDER_HOLDS_THEM', 'CIVVI_COMMANDER_NO_SUPPLY'), ('CIVVI_COMMANDER_HOLDS_THEM', 'CIVVI_COMMANDER_NO_TANK');
-- Only where the -10 counts (Supply.sql says why it asks for the place again).
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
SELECT 'CIVVI_COMMANDER_HOLDS_THEM', RequirementId FROM RequirementSetRequirements WHERE RequirementSetId = 'CIVVI_SUPPLY_UNIT_AWAY';
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId, SubjectStackLimit) VALUES
('CIVVI_COMMANDER_AURA', 'MODIFIER_PLAYER_UNITS_GRANT_ABILITY', 'CIVVI_COMMANDER_AURA', 1),
('CIVVI_COMMANDER_STRENGTH', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', 'CIVVI_COMMANDER_AURA_ALONE', NULL),
-- Another +2 for a unit without supply (Supply.sql): with the +3 that is half of the -10 it suffers.
('CIVVI_COMMANDER_STRENGTH_CUT_OFF', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', 'CIVVI_COMMANDER_HOLDS_THEM', NULL);
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_COMMANDER_AURA', 'AbilityType', 'ABILITY_CIVVI_COMMANDER_STRENGTH'), ('CIVVI_COMMANDER_STRENGTH', 'Amount', '3'),
('CIVVI_COMMANDER_STRENGTH_CUT_OFF', 'Amount', '2');
INSERT INTO ModifierStrings (ModifierId, Context, Text) VALUES
('CIVVI_COMMANDER_STRENGTH', 'Preview', 'LOC_CIVVI_COMMANDER_STRENGTH_PREVIEW'),
('CIVVI_COMMANDER_STRENGTH_CUT_OFF', 'Preview', 'LOC_CIVVI_COMMANDER_CUT_OFF_PREVIEW');

-- Recruiting: the first time in each era that a Commander stands next to a barbarian camp, the era's basic infantry
-- joins at the player's nearest city. This is the effect tribal villages use to hand out a builder. RunOnce keeps it to
-- one unit for each step from Warrior to Mechanized Infantry.
INSERT INTO Requirements (RequirementId, RequirementType) VALUES
('CIVVI_COMMANDER_AT_CAMP', 'REQUIREMENT_PLOT_ADJACENT_IMPROVEMENT_TYPE_MATCHES');
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_COMMANDER_AT_CAMP', 'ImprovementType', 'IMPROVEMENT_BARBARIAN_CAMP');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
SELECT 'CIVVI_COMMANDER_RECRUIT_' || UnitType, 'REQUIREMENTSET_TEST_ALL' FROM Units WHERE UnitType IN
('UNIT_WARRIOR', 'UNIT_SWORDSMAN', 'UNIT_MAN_AT_ARMS', 'UNIT_MUSKETMAN', 'UNIT_LINE_INFANTRY', 'UNIT_INFANTRY', 'UNIT_MECHANIZED_INFANTRY');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId)
SELECT RequirementSetId, 'CIVVI_COMMANDER_AT_CAMP' FROM RequirementSets WHERE RequirementSetId LIKE 'CIVVI_COMMANDER_RECRUIT_%'
UNION SELECT 'CIVVI_COMMANDER_RECRUIT_' || UnitType, 'CIVVI_COMMANDER_HAS_' || PrereqTech FROM Units WHERE PrereqTech IS NOT NULL
AND 'CIVVI_COMMANDER_RECRUIT_' || UnitType IN (SELECT RequirementSetId FROM RequirementSets)
UNION SELECT 'CIVVI_COMMANDER_RECRUIT_' || u.UnitType, 'CIVVI_COMMANDER_LACKS_' || better.PrereqTech FROM Units u JOIN Units better ON better.Combat > u.Combat
WHERE 'CIVVI_COMMANDER_RECRUIT_' || u.UnitType IN (SELECT RequirementSetId FROM RequirementSets)
AND 'CIVVI_COMMANDER_RECRUIT_' || better.UnitType IN (SELECT RequirementSetId FROM RequirementSets);
INSERT INTO Modifiers (ModifierId, ModifierType, RunOnce, Permanent, OwnerRequirementSetId)
SELECT RequirementSetId, 'MODIFIER_SINGLE_CITY_GRANT_UNIT_IN_NEAREST_CITY', 1, 1, RequirementSetId
FROM RequirementSets WHERE RequirementSetId LIKE 'CIVVI_COMMANDER_RECRUIT_%';
INSERT INTO ModifierArguments (ModifierId, Name, Value)
SELECT ModifierId, 'UnitType', REPLACE(ModifierId, 'CIVVI_COMMANDER_RECRUIT_', '') FROM Modifiers WHERE ModifierId LIKE 'CIVVI_COMMANDER_RECRUIT_%'
UNION SELECT ModifierId, 'Amount', '1' FROM Modifiers WHERE ModifierId LIKE 'CIVVI_COMMANDER_RECRUIT_%';

-- Everything the Commander does hangs on its one visible ability.
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId)
SELECT CASE WHEN ModifierId LIKE 'CIVVI_COMMANDER_STRENGTH%' THEN 'ABILITY_CIVVI_COMMANDER_STRENGTH' ELSE 'ABILITY_CIVVI_COMMANDER' END, ModifierId
FROM Modifiers WHERE ModifierId LIKE 'CIVVI_COMMANDER_%';

-- Like any land unit, a Commander can hold a Fort for its neighbors, and faces resistance as the garrison of a captured city.
INSERT OR IGNORE INTO TypeTags (Type, Tag) SELECT 'UNIT_CIVVI_COMMANDER', Tag FROM Tags WHERE Tag = 'CLASS_CIVVI_FORT_HOLDER';
