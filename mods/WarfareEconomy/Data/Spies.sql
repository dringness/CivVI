-- 1. Earlier and cheaper. The first spy comes with Civil Service in the Medieval Era. The later ones keep their dates, so
-- everyone can have one more. Half the production.
INSERT INTO CivicModifiers (CivicType, ModifierId) VALUES ('CIVIC_CIVIL_SERVICE', 'CIVIC_GRANT_SPY');
UPDATE Civics SET Description = 'LOC_CIVVI_CIVIL_SERVICE_DESCRIPTION' WHERE CivicType = 'CIVIC_CIVIL_SERVICE' AND Description IS NULL;
UPDATE Units SET Cost = Cost / 2 WHERE UnitType = 'UNIT_SPY';
-- 2. Levels count double. A mission succeeds when three dice reach a target, and each level lowers the target by 2 instead
-- of 1. A new spy keeps the odds it has today. Success by level 1, 2, 3, 4:
--   Siphon Funds, Foment Unrest, Fabricate Scandal     50 74 91 91 percent (was 50 63 74 84)
--   Steal Tech Boost, Sabotage, Neutralize Governor    38 63 84 91         (was 38 50 63 74)
--   Great Work Heist, Disrupt Rocketry                 26 50 74 91         (was 26 38 50 63)
--   Recruit Partisans                                  16 38 63 84         (was 16 26 38 50)
UPDATE UnitOperations SET LevelProbChange = 2 * LevelProbChange WHERE CategoryInUI = 'OFFENSIVESPY';
-- Gain Sources gives 1 level instead of 2, which is worth the same as before.
UPDATE GlobalParameters SET Value = '1' WHERE Name = 'ESPIONAGE_BONUS_GAIN_SOURCES';
-- 3. In a capital, enemy spies work as if they were 2 levels lower. City-states are left out, or every scandal would suffer.
INSERT INTO Modifiers (ModifierId, ModifierType, SubjectRequirementSetId) VALUES
('CIVVI_CAPITAL_SPY_DEFENSE', 'MODIFIER_PLAYER_CITIES_ADJUST_SPY_BONUS', 'BUILDING_IS_PALACE');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES ('CIVVI_CAPITAL_SPY_DEFENSE', 'Amount', '2');
INSERT INTO TraitModifiers (TraitType, ModifierId) VALUES ('TRAIT_LEADER_MAJOR_CIV', 'CIVVI_CAPITAL_SPY_DEFENSE');
