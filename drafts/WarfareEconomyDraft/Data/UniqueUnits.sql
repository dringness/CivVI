-- Unique units follow the unit they replace. Whatever class our rules give a Tank, they give the Panzer; whatever they leave off
-- a Tank, they leave off the Panzer. It reads the game's own list of replacements, so units added by other mods are covered too.
-- Most rules already pick units by type (all light cavalry, all infantry). This closes the gaps: rules that name single units,
-- and unique units of another type or era than the unit they replace, such as Egypt's chariot, an archer in place of a Heavy Chariot.
-- A unique unit that replaces nothing (Keshig, Saka Horse Archer, Varu, War-Cart, Mountie and others) follows its own type.
-- It loads after every other file, because it copies what they handed out. Sight.sql does the same for sight.
INSERT OR IGNORE INTO TypeTags (Type, Tag)
SELECT r.CivUniqueUnitType, t.Tag FROM UnitReplaces r JOIN TypeTags t ON t.Type = r.ReplacesUnitType
WHERE t.Tag LIKE 'CLASS_CIVVI_%';
DELETE FROM TypeTags WHERE Tag LIKE 'CLASS_CIVVI_%'
AND EXISTS (SELECT 1 FROM UnitReplaces r WHERE r.CivUniqueUnitType = TypeTags.Type
  AND NOT EXISTS (SELECT 1 FROM TypeTags b WHERE b.Type = r.ReplacesUnitType AND b.Tag = TypeTags.Tag));
-- As in Cavalry.sql: our -5 against cities replaces Better Balanced Game's early one, so they never add up.
DELETE FROM TypeTags WHERE Tag = 'CLASS_MALUS_CITY_CENTER'
AND Type IN (SELECT Type FROM TypeTags WHERE Tag = 'CLASS_CIVVI_MOUNTED');
