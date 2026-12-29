-- 18. The Commander: one trained leader who fights like the cavalry of the era, gives nearby land units +3
-- (a Great General gives +5), halves the penalty of units that are cut off from supply, and turns barbarians to your side.
-- Needs an Armory.
INSERT INTO Types (Type, Kind) VALUES
('UNIT_CIVVI_COMMANDER', 'KIND_UNIT'),
('ABILITY_CIVVI_COMMANDER', 'KIND_ABILITY'), ('ABILITY_CIVVI_COMMANDER_STRENGTH', 'KIND_ABILITY'),
('ABILITY_CIVVI_COMMANDER_HOLDS', 'KIND_ABILITY'), ('ABILITY_CIVVI_COMMANDER_HOLDS_RIDERS', 'KIND_ABILITY'),
('ABILITY_CIVVI_WIN_BARBARIANS', 'KIND_ABILITY'), ('MODIFIER_CIVVI_UNIT_CHARGES', 'KIND_MODIFIER');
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
('ABILITY_CIVVI_COMMANDER', 'CLASS_CIVVI_COMMANDER'), ('ABILITY_CIVVI_WIN_BARBARIANS', 'CLASS_CIVVI_COMMANDER');
INSERT OR IGNORE INTO TypeTags (Type, Tag)
SELECT 'UNIT_CIVVI_COMMANDER', Tag FROM Tags WHERE Tag = 'CLASS_CIVVI_MOUNTED';
-- With the Supply option on it needs supply in enemy land, like all light cavalry, and it can hold a fort. It must not carry
-- CLASS_CIVVI_NEEDS_SUPPLY as well, or it would pay twice.
INSERT OR IGNORE INTO TypeTags (Type, Tag)
SELECT 'UNIT_CIVVI_COMMANDER', Tag FROM Tags
WHERE Tag IN ('CLASS_CIVVI_HORSES', 'CLASS_CIVVI_FORT_HOLDER');
-- Permanent 0 on the last two: they worked that way in a real game on 2026-12-29, and nothing they do has a condition.
-- Every other ability that is handed out has 1, see Supply.sql.
INSERT INTO UnitAbilities (UnitAbilityType, Name, Description, Inactive, Permanent) VALUES
('ABILITY_CIVVI_COMMANDER', 'LOC_ABILITY_CIVVI_COMMANDER_NAME', 'LOC_ABILITY_CIVVI_COMMANDER_DESCRIPTION', 0, 1),
('ABILITY_CIVVI_COMMANDER_STRENGTH', 'LOC_UNIT_CIVVI_COMMANDER_NAME', 'LOC_ABILITY_CIVVI_COMMANDER_STRENGTH_DESCRIPTION', 1, 0),
('ABILITY_CIVVI_WIN_BARBARIANS', 'LOC_ABILITY_CIVVI_WIN_BARBARIANS_NAME', 'LOC_ABILITY_CIVVI_WIN_BARBARIANS_DESCRIPTION', 1, 0);

-- Technologies used below. Read from the units, so other mods' changes carry over.
INSERT INTO Requirements (RequirementId, RequirementType)
SELECT DISTINCT 'CIVVI_COMMANDER_HAS_' || PrereqTech, 'REQUIREMENT_PLAYER_HAS_TECHNOLOGY' FROM Units WHERE PrereqTech IS NOT NULL
AND UnitType IN ('UNIT_COURSER', 'UNIT_CAVALRY', 'UNIT_TANK', 'UNIT_MODERN_ARMOR');
INSERT INTO RequirementArguments (RequirementId, Name, Value)
SELECT RequirementId, 'TechnologyType', REPLACE(RequirementId, 'CIVVI_COMMANDER_HAS_', '')
FROM Requirements WHERE RequirementId LIKE 'CIVVI_COMMANDER_HAS_%';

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
('CIVVI_COMMANDER_NO_SUPPLY', 'REQUIREMENT_UNIT_HAS_ABILITY', 1),
('CIVVI_COMMANDER_NO_TANK', 'REQUIREMENT_UNIT_HAS_ABILITY', 1),
('CIVVI_COMMANDER_NO_SUPPLY_RIDERS', 'REQUIREMENT_UNIT_HAS_ABILITY', 1),
('CIVVI_COMMANDER_NO_TANK_RIDERS', 'REQUIREMENT_UNIT_HAS_ABILITY', 1),
('CIVVI_COMMANDER_NOT_OWN_LAND', 'REQUIREMENT_UNIT_IN_OWNER_TERRITORY', 1),
('CIVVI_COMMANDER_ENEMY_LAND', 'REQUIREMENT_UNIT_IN_ENEMY_TERRITORY', 0);
INSERT INTO RequirementArguments (RequirementId, Name, Value) VALUES
('CIVVI_COMMANDER_NEAR', 'MinDistance', '0'), ('CIVVI_COMMANDER_NEAR', 'MaxDistance', '2'),
('CIVVI_COMMANDER_LAND', 'UnitDomain', 'DOMAIN_LAND'),
('CIVVI_COMMANDER_NOT_ITSELF', 'Tag', 'CLASS_CIVVI_COMMANDER'),
('CIVVI_COMMANDER_NO_GENERAL', 'UnitAbilityType', 'ABILITY_GREAT_GENERAL_STRENGTH'),
('CIVVI_COMMANDER_NO_SUPPLY', 'UnitAbilityType', 'ABILITY_CIVVI_SUPPLIED'),
('CIVVI_COMMANDER_NO_TANK', 'UnitAbilityType', 'ABILITY_CIVVI_HALF_SUPPLIED'),
('CIVVI_COMMANDER_NO_SUPPLY_RIDERS', 'UnitAbilityType', 'ABILITY_CIVVI_SUPPLIED_RIDERS'),
('CIVVI_COMMANDER_NO_TANK_RIDERS', 'UnitAbilityType', 'ABILITY_CIVVI_HALF_SUPPLIED_RIDERS');
-- Who gets it is settled when it is handed out. In the fight a bonus only asks where the unit and its target are.
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType) VALUES
('CIVVI_COMMANDER_AURA', 'REQUIREMENTSET_TEST_ALL'), ('CIVVI_COMMANDER_HOLDS_THEM', 'REQUIREMENTSET_TEST_ALL'),
('CIVVI_COMMANDER_AWAY', 'REQUIREMENTSET_TEST_ALL'), ('CIVVI_COMMANDER_RIDERS_AWAY', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('CIVVI_COMMANDER_AURA', 'CIVVI_COMMANDER_NEAR'), ('CIVVI_COMMANDER_AURA', 'CIVVI_COMMANDER_LAND'),
('CIVVI_COMMANDER_AURA', 'CIVVI_COMMANDER_NOT_ITSELF'), ('CIVVI_COMMANDER_AURA', 'CIVVI_COMMANDER_NO_GENERAL'),
('CIVVI_COMMANDER_HOLDS_THEM', 'CIVVI_COMMANDER_NEAR'), ('CIVVI_COMMANDER_HOLDS_THEM', 'CIVVI_COMMANDER_LAND'),
('CIVVI_COMMANDER_HOLDS_THEM', 'CIVVI_COMMANDER_NOT_ITSELF'), ('CIVVI_COMMANDER_HOLDS_THEM', 'CIVVI_COMMANDER_NO_GENERAL'),
('CIVVI_COMMANDER_HOLDS_THEM', 'CIVVI_COMMANDER_NO_SUPPLY'), ('CIVVI_COMMANDER_HOLDS_THEM', 'CIVVI_COMMANDER_NO_TANK'),
('CIVVI_COMMANDER_HOLDS_THEM', 'CIVVI_COMMANDER_NO_SUPPLY_RIDERS'), ('CIVVI_COMMANDER_HOLDS_THEM', 'CIVVI_COMMANDER_NO_TANK_RIDERS'),
('CIVVI_COMMANDER_AWAY', 'CIVVI_COMMANDER_NOT_OWN_LAND'), ('CIVVI_COMMANDER_RIDERS_AWAY', 'CIVVI_COMMANDER_ENEMY_LAND');
INSERT INTO Modifiers (ModifierId, ModifierType, OwnerRequirementSetId, SubjectRequirementSetId) VALUES
('CIVVI_COMMANDER_AURA', 'MODIFIER_PLAYER_UNITS_GRANT_ABILITY', NULL, 'CIVVI_COMMANDER_AURA'),
('CIVVI_COMMANDER_STRENGTH', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', NULL, NULL),
-- Another +2 for a unit without supply (Supply.sql): with the +3 that is half of the -10 it suffers. Same two classes and the
-- same two questions about the place as the -10 itself. With the Supply option off, no unit has these classes and nobody gets it.
('CIVVI_COMMANDER_HOLDS', 'MODIFIER_PLAYER_UNITS_GRANT_ABILITY', NULL, 'CIVVI_COMMANDER_HOLDS_THEM'),
('CIVVI_COMMANDER_HOLDS_RIDERS', 'MODIFIER_PLAYER_UNITS_GRANT_ABILITY', NULL, 'CIVVI_COMMANDER_HOLDS_THEM'),
('CIVVI_COMMANDER_STRENGTH_CUT_OFF', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', 'CIVVI_COMMANDER_AWAY', 'CIVVI_COMMANDER_AWAY'),
('CIVVI_COMMANDER_STRENGTH_CUT_OFF_RIDERS', 'MODIFIER_UNIT_ADJUST_COMBAT_STRENGTH', 'CIVVI_COMMANDER_RIDERS_AWAY', 'CIVVI_COMMANDER_RIDERS_AWAY');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_COMMANDER_AURA', 'AbilityType', 'ABILITY_CIVVI_COMMANDER_STRENGTH'), ('CIVVI_COMMANDER_STRENGTH', 'Amount', '3'),
('CIVVI_COMMANDER_HOLDS', 'AbilityType', 'ABILITY_CIVVI_COMMANDER_HOLDS'),
('CIVVI_COMMANDER_HOLDS_RIDERS', 'AbilityType', 'ABILITY_CIVVI_COMMANDER_HOLDS_RIDERS'),
('CIVVI_COMMANDER_STRENGTH_CUT_OFF', 'Amount', '2'), ('CIVVI_COMMANDER_STRENGTH_CUT_OFF_RIDERS', 'Amount', '2');
INSERT INTO ModifierStrings (ModifierId, Context, Text) VALUES
('CIVVI_COMMANDER_STRENGTH', 'Preview', 'LOC_CIVVI_COMMANDER_STRENGTH_PREVIEW'),
('CIVVI_COMMANDER_STRENGTH_CUT_OFF', 'Preview', 'LOC_CIVVI_COMMANDER_CUT_OFF_PREVIEW'),
('CIVVI_COMMANDER_STRENGTH_CUT_OFF_RIDERS', 'Preview', 'LOC_CIVVI_COMMANDER_CUT_OFF_PREVIEW');
-- No names: the Commander's bonus above already says it.
INSERT INTO UnitAbilities (UnitAbilityType, Inactive, Permanent) VALUES
('ABILITY_CIVVI_COMMANDER_HOLDS', 1, 1), ('ABILITY_CIVVI_COMMANDER_HOLDS_RIDERS', 1, 1);
INSERT INTO TypeTags (Type, Tag)
SELECT 'ABILITY_CIVVI_COMMANDER_HOLDS', Tag FROM Tags WHERE Tag = 'CLASS_CIVVI_NEEDS_SUPPLY'
UNION SELECT 'ABILITY_CIVVI_COMMANDER_HOLDS_RIDERS', Tag FROM Tags WHERE Tag = 'CLASS_CIVVI_HORSES';

-- Winning over barbarians: next to barbarians the Commander gets the game's own button "Convert Barbarians". Every barbarian
-- unit next to it joins the player. It has 2 charges. A unit that spends its last charge is gone, so the first use costs
-- nothing but the turn, and the second one costs the Commander. The player decides whether the haul is worth it.
-- This is what Qin's (Unifier) melee units do in the game, with 1 charge, and what an Apostle's promotion does. No religion is
-- needed. The version for a single unit comes with Qin's DLC, so this adds its own copy.
-- Two other ways do not work. The chance to capture a unit you beat (Mongolia, Eagle Warriors, Prize Ships) works on other
-- civilizations' units only: players report that barbarians never count. And the first version, a unit the first time a Commander
-- stood next to a camp, asked for something no rule of the game does: hand out a unit because of where another one stands.
INSERT INTO DynamicModifiers (ModifierType, CollectionType, EffectType) VALUES
('MODIFIER_CIVVI_UNIT_CHARGES', 'COLLECTION_OWNER', 'EFFECT_ADJUST_BUILDING_SPREAD_CHARGES');
INSERT INTO Modifiers (ModifierId, ModifierType) VALUES
('CIVVI_WIN_BARBARIANS_GRANT', 'MODIFIER_PLAYER_UNITS_GRANT_ABILITY'),
('CIVVI_WIN_BARBARIANS_CHARGES', 'MODIFIER_CIVVI_UNIT_CHARGES'),
('CIVVI_WIN_BARBARIANS_BUTTON', 'MODIFIER_PLAYER_UNIT_ADJUST_CONVERTS_BARBARIANS');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIVVI_WIN_BARBARIANS_GRANT', 'AbilityType', 'ABILITY_CIVVI_WIN_BARBARIANS'),
('CIVVI_WIN_BARBARIANS_CHARGES', 'Amount', '2'), ('CIVVI_WIN_BARBARIANS_BUTTON', 'Converts', '1');
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId) VALUES
('ABILITY_CIVVI_WIN_BARBARIANS', 'CIVVI_WIN_BARBARIANS_CHARGES'), ('ABILITY_CIVVI_WIN_BARBARIANS', 'CIVVI_WIN_BARBARIANS_BUTTON');
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES ('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_WIN_BARBARIANS_GRANT');

-- Its strength, moves and help for nearby units hang on one visible ability.
INSERT INTO UnitAbilityModifiers (UnitAbilityType, ModifierId)
SELECT CASE ModifierId WHEN 'CIVVI_COMMANDER_STRENGTH' THEN 'ABILITY_CIVVI_COMMANDER_STRENGTH'
  WHEN 'CIVVI_COMMANDER_STRENGTH_CUT_OFF' THEN 'ABILITY_CIVVI_COMMANDER_HOLDS'
  WHEN 'CIVVI_COMMANDER_STRENGTH_CUT_OFF_RIDERS' THEN 'ABILITY_CIVVI_COMMANDER_HOLDS_RIDERS'
  ELSE 'ABILITY_CIVVI_COMMANDER' END, ModifierId
FROM Modifiers WHERE ModifierId LIKE 'CIVVI_COMMANDER_%';

-- Like any land unit, a Commander can hold a Fort for its neighbors, and faces resistance as the garrison of a captured city.
INSERT OR IGNORE INTO TypeTags (Type, Tag) SELECT 'UNIT_CIVVI_COMMANDER', Tag FROM Tags WHERE Tag = 'CLASS_CIVVI_FORT_HOLDER';
