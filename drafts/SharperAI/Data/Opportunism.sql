-- Sharper AI: attack weak targets. Lobby switch: Opportunistic Attacks.

-- 1. Want cities more, and care more about the troops around them.
-- The AI scores a city as a target, then subtracts the strength of units within 3 tiles.
-- Together these raise the score of a lightly defended city and lower that of a well
-- defended one. The two sides cancel out at about 130 total unit strength nearby.
INSERT INTO AiListTypes (ListType) VALUES ('CIV2P_WeakTargets');
INSERT INTO AiLists (ListType, LeaderType, System)
VALUES ('CIV2P_WeakTargets', 'TRAIT_LEADER_MAJOR_CIV', 'PseudoYields');
INSERT INTO AiFavoredItems (ListType, Item, Favored, Value) VALUES
('CIV2P_WeakTargets', 'PSEUDOYIELD_CITY_BASE', 1, 40),
('CIV2P_WeakTargets', 'PSEUDOYIELD_CITY_DEFENDING_UNITS', 1, 40);

-- 2. Move on a walled city with 7 units instead of 10. The required odds stay at the
-- game's own 60%, so the AI goes sooner without going blindly.
UPDATE AiOperationDefs SET MustHaveUnits = 7
WHERE OperationName = 'Attack Walled City' AND MustHaveUnits > 7;
