-- 12. Stronger flanking: 3 strength for each friendly unit next to the target, up from 2.
-- Better Balanced Game leaves this value alone. The support bonus stays at 2, so surrounding beats lining up.
-- Both bonuses still start with Military Tradition.
UPDATE GlobalParameters SET Value = '3' WHERE Name = 'COMBAT_FLANKING_BONUS_MODIFIER';
