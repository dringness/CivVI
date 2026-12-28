-- No World Congress. This is the switch the game's own scenarios use (Black Death, Pirates, Red Death): without the
-- capability there is no Congress button, no Congress screen and no vote.
DELETE FROM GameCapabilities WHERE GameCapability = 'CAPABILITY_WORLD_CONGRESS';
DELETE FROM Types WHERE Type = 'CAPABILITY_WORLD_CONGRESS';
-- Second lock: the first session waits for an era that never comes (Medieval is 2, Future is 8). It also hides the
-- Congress tab on the diplomacy screen.
UPDATE GlobalParameters SET Value = '12' WHERE Name = 'WORLD_CONGRESS_INITIAL_ERA';
-- Emergencies and aid requests are votes in a special session, so nothing may call one. The game already switches off
-- one emergency of its own with this trigger. The scored competitions need a Congress anyway, and the last one left
-- belongs to Apocalypse mode.
UPDATE EmergencyAlliances SET Trigger = 'EMERGENCY_TRIGGER_NONE'
WHERE Trigger NOT IN ('EMERGENCY_TRIGGER_WORLD_CONGRESS', 'EMERGENCY_TRIGGER_GAME_TURN');
