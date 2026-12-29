-- 3. Safe stacking: two units merge into a corps, three into an army, both from Military Tradition. Fleets and armadas too.
UPDATE UnitCommands SET PrereqCivic = 'CIVIC_MILITARY_TRADITION' WHERE CommandType IN ('UNITCOMMAND_FORM_CORPS', 'UNITCOMMAND_FORM_ARMY');
-- Leaders who merge early (Shaka on land, Spain at sea) get the same date, so nobody comes later than the rest.
UPDATE ModifierArguments SET Value = 'CIVIC_MILITARY_TRADITION' WHERE Name = 'CivicType' AND ModifierId IN
('TRAIT_LAND_CORPS_EARLY', 'TRAIT_LAND_ARMIES_EARLY', 'TRAIT_NAVAL_CORPS_EARLY', 'TRAIT_NAVAL_ARMIES_EARLY');
-- A merged unit is worth the units inside it. It has one health bar and weakens as it takes damage, so it needs +11 to
-- break even with two single units and +17 with three. The base game gives 10 and 17.
UPDATE GlobalParameters SET Value = '11' WHERE Name = 'COMBAT_CORPS_STRENGTH_MODIFIER';
UPDATE GlobalParameters SET Value = '17' WHERE Name = 'COMBAT_ARMY_STRENGTH_MODIFIER';
