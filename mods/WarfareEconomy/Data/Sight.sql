-- 13. Bring eyes. On foot you see only what is next to you: early infantry, spearmen, Slingers and the units that march with
-- them see 1 tile. Archers, catapults, cavalry, the Commander and ships keep their 2. Scouts see 3. An army without archers,
-- riders or a Scout walks into things.
-- It counts for units from before the Renaissance. Musketmen, Pike and Shot and the Field Hospital see 2 again. The Militia, the
-- Supply Column, the Medic and the Military Engineer are the same unit in every era, so they stay at 1.
-- This file comes after all others (LoadOrder), because it also covers the units this mod adds or moves to another era.

-- One tile less, not a flat 1, so the few unique units with better eyes keep their lead over the ordinary ones.
-- Left alone: anyone who shoots 2 tiles, because they would need another unit to aim for them, and the game's Heroes.
-- A unique unit is judged by the unit it replaces. Warrior Monks and Nihang are foot soldiers of no era, so they stay at 1.
UPDATE Units SET BaseSightRange = BaseSightRange - 1
WHERE BaseSightRange > 1 AND Range < 2 AND UnitType NOT LIKE 'UNIT_HERO_%'
  AND COALESCE((SELECT r.ReplacesUnitType FROM UnitReplaces r WHERE r.CivUniqueUnitType = Units.UnitType), UnitType) IN
  (SELECT u.UnitType FROM Units u
    WHERE (u.PromotionClass IN ('PROMOTION_CLASS_MELEE', 'PROMOTION_CLASS_ANTI_CAVALRY', 'PROMOTION_CLASS_MONK', 'PROMOTION_CLASS_NIHANG')
      OR u.FormationClass = 'FORMATION_CLASS_SUPPORT'
      OR u.UnitType IN ('UNIT_SLINGER', 'UNIT_CIVVI_SUPPLY_WAGON'))
    AND (u.PrereqTech IS NULL OR u.PrereqTech IN
      (SELECT TechnologyType FROM Technologies WHERE EraType IN ('ERA_ANCIENT', 'ERA_CLASSICAL', 'ERA_MEDIEVAL')))
    AND (u.PrereqCivic IS NULL OR u.PrereqCivic IN
      (SELECT CivicType FROM Civics WHERE EraType IN ('ERA_ANCIENT', 'ERA_CLASSICAL', 'ERA_MEDIEVAL'))));

-- Better Balanced Game already gives every later recon unit more sight and leaves only the Scout at 2.
UPDATE Units SET BaseSightRange = 3 WHERE PromotionClass = 'PROMOTION_CLASS_RECON' AND BaseSightRange < 3;

-- Scouts stop at 3. Better Balanced Game's Discipline card adds 1 sight to recon units, which was made for Scouts that see 2.
-- With ours it would be 4, on a card that everyone takes early anyway. The card keeps its +10 against barbarians.
DELETE FROM PolicyModifiers WHERE PolicyType = 'POLICY_DISCIPLINE' AND ModifierId = 'BBG_DISCIPLINE_RECON_VISION_GIVER';
