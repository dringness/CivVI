-- Sharper AI: Nuclear Weapons = Build only (default).
-- The AI may plan zero nuclear attacks at a time. The game allows two.
-- This rules out first strikes, and retaliation with them.
UPDATE AiFavoredItems SET Value = 0
WHERE ListType = 'BaseOperationsLimits' AND Item = 'OP_NUCLEAR';
