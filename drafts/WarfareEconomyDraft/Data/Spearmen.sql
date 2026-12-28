-- 14. Cheap Spearmen: 50 production, down from 65. The Hoplite keeps the same price as the Spearman.
UPDATE Units SET Cost = 50 WHERE Cost > 50 AND (UnitType = 'UNIT_SPEARMAN'
OR UnitType IN (SELECT CivUniqueUnitType FROM UnitReplaces WHERE ReplacesUnitType = 'UNIT_SPEARMAN'));

-- Better Balanced Game gives the other early units -5 against cities until their player reaches the Classical
-- Era, but not Spearmen. At 50 production they would be the best early rush, so they get the same -5.
-- Without Better Balanced Game the tag does not exist and nothing is added.
INSERT OR IGNORE INTO TypeTags (Type, Tag)
SELECT u.UnitType, t.Tag FROM Units u JOIN Tags t ON t.Tag = 'CLASS_MALUS_CITY_CENTER'
WHERE u.UnitType = 'UNIT_SPEARMAN'
OR u.UnitType IN (SELECT CivUniqueUnitType FROM UnitReplaces WHERE ReplacesUnitType = 'UNIT_SPEARMAN');
