-- Sharper AI: Nuclear Weapons = Retaliation (experimental).
-- The nuclear attack plan is available only during the game's Nuclear Emergency,
-- which starts after somebody uses a nuke. The game has this column but no plan in the
-- data we checked uses it, so its effect is unproven. It needs the World Congress.
UPDATE AiOperationDefs SET ActiveEmergency = 'EMERGENCY_NUCLEAR'
WHERE OperationName = 'Nuclear Assault';
