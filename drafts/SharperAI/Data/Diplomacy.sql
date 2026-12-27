-- Sharper AI: reasonable diplomacy. Lobby switch: Reasonable Diplomacy.
-- Treats every other civ alike, so neither human is favored.

-- 1. Friendlier first impressions as difficulty rises.
-- The game lowers a computer civ's first impression by 1 point per difficulty level.
-- This raises it by 1 instead. First impressions still fade over time.
UPDATE ModifierArguments SET Extra = '1'
WHERE ModifierId = 'STANDARD_DIPLOMACY_RANDOM' AND Name = 'DifficultyOffset';

-- 2. A lasting +4 opinion of every civ met, for computer civs on Emperor or higher.
-- For scale: a delegation is +3, an embassy +5, a denouncement -9.
INSERT INTO Requirements (RequirementId, RequirementType)
VALUES ('CIV2P_REQUIRES_EMPEROR', 'REQUIREMENT_PLAYER_HANDICAP_AT_OR_ABOVE');
INSERT INTO RequirementArguments (RequirementId, Name, Value)
VALUES ('CIV2P_REQUIRES_EMPEROR', 'Handicap', 'DIFFICULTY_EMPEROR');
INSERT INTO RequirementSets (RequirementSetId, RequirementSetType)
VALUES ('CIV2P_IS_EMPEROR_AI', 'REQUIREMENTSET_TEST_ALL');
INSERT INTO RequirementSetRequirements (RequirementSetId, RequirementId) VALUES
('CIV2P_IS_EMPEROR_AI', 'CIV2P_REQUIRES_EMPEROR'),
('CIV2P_IS_EMPEROR_AI', 'REQUIRES_PLAYER_IS_AI');
INSERT INTO Modifiers (ModifierId, ModifierType, OwnerRequirementSetId, SubjectRequirementSetId)
VALUES ('CIV2P_OPEN_TO_REASON', 'MODIFIER_PLAYER_DIPLOMACY_SIMPLE_MODIFIER',
        'CIV2P_IS_EMPEROR_AI', 'PLAYER_IS_KNOWN_MAJOR_CIV');
INSERT INTO ModifierArguments (ModifierId, Name, Value) VALUES
('CIV2P_OPEN_TO_REASON', 'InitialValue', '4'),
('CIV2P_OPEN_TO_REASON', 'SimpleModifierDescription', 'LOC_CIV2P_OPEN_TO_REASON');
INSERT INTO TraitModifiers (TraitType, ModifierId)
VALUES ('TRAIT_LEADER_MAJOR_CIV', 'CIV2P_OPEN_TO_REASON');

-- 3. On Emperor or higher, favor trade, friendship and peaceful alliances, and avoid
-- surprise wars. Formal wars stay available, so armies, bombers and nukes keep their use.
-- Military alliances are left alone, so an AI is not nudged into the humans' war.
INSERT INTO AiListTypes (ListType) VALUES ('CIV2P_Diplomacy');
INSERT INTO AiLists (ListType, LeaderType, System, MinDifficulty)
VALUES ('CIV2P_Diplomacy', 'TRAIT_LEADER_MAJOR_CIV', 'DiplomaticActions', 'DIFFICULTY_EMPEROR');
INSERT INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES
('CIV2P_Diplomacy', 'DIPLOACTION_DECLARE_SURPRISE_WAR', 0, 0),
('CIV2P_Diplomacy', 'DIPLOACTION_PROPOSE_TRADE', 1, 0),
('CIV2P_Diplomacy', 'DIPLOACTION_DIPLOMATIC_DELEGATION', 1, 0),
('CIV2P_Diplomacy', 'DIPLOACTION_RESIDENT_EMBASSY', 1, 0),
('CIV2P_Diplomacy', 'DIPLOACTION_OPEN_BORDERS', 1, 0),
('CIV2P_Diplomacy', 'DIPLOACTION_DECLARE_FRIENDSHIP', 1, 0),
('CIV2P_Diplomacy', 'DIPLOACTION_ALLIANCE_RESEARCH', 1, 0),
('CIV2P_Diplomacy', 'DIPLOACTION_ALLIANCE_ECONOMIC', 1, 0),
('CIV2P_Diplomacy', 'DIPLOACTION_ALLIANCE_CULTURAL', 1, 0);

-- 4. Start an attack on a city only with better odds. Attacks during a war are unchanged.
-- This table has no difficulty column, so it applies at every level.
UPDATE AiOperationDefs SET MinOddsOfSuccess = 0.6
WHERE OperationName = 'Attack Enemy City' AND MinOddsOfSuccess < 0.6;
UPDATE AiOperationDefs SET MinOddsOfSuccess = 0.7
WHERE OperationName = 'Attack Walled City' AND MinOddsOfSuccess < 0.7;

-- 5. Offer trades a little more often: every 7 turns instead of 10. All levels.
-- The game still prices each deal itself.
UPDATE GlobalParameters SET Value = '7' WHERE Name = 'AI_TURNS_BETWEEN_TRADES';
