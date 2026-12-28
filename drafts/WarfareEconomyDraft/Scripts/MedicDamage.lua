-- 9. Shared danger: a Medic loses as much health in combat as the unit it shares a tile with.
-- Runs in the shared game simulation, so every computer must reach the same result:
-- no randomness, no clocks, no local player. All memory is stored on the units, so saves and rejoins carry it.
local SEEN = "CIVVI_SEEN_DAMAGE";
local MAX_DAMAGE = 100;
local MEDIC = GameInfo.Units["UNIT_MEDIC"].Index;

local function Remember(pUnit)
	local damage = pUnit:GetDamage();
	if pUnit:GetProperty(SEEN) ~= damage then
		pUnit:SetProperty(SEEN, damage);
	end
end

-- The combat event names the units but not the damage, so note everyone's damage at the start of each turn.
local function OnGameTurnStarted()
	for _, playerID in ipairs(PlayerManager.GetAliveIDs()) do
		for _, pUnit in Players[playerID]:GetUnits():Members() do
			if pUnit:GetCombat() > 0 then Remember(pUnit); end
		end
	end
end

local function ShareDamage(playerID, unitID)
	if playerID == nil or playerID < 0 or unitID == nil or unitID < 0 then return; end
	local pPlayer = Players[playerID];
	local pUnit = pPlayer and pPlayer:GetUnits():FindID(unitID);
	-- If the unit died, the game already decides what happens to the Medic.
	if pUnit == nil or pUnit:IsDead() or pUnit:IsDelayedDeath() then return; end
	local lost = pUnit:GetDamage() - (pUnit:GetProperty(SEEN) or 0);
	Remember(pUnit);
	if lost <= 0 then return; end
	local pPlot = Map.GetPlot(pUnit:GetX(), pUnit:GetY());
	if pPlot == nil then return; end
	for _, pOther in ipairs(Units.GetUnitsInPlot(pPlot)) do
		if pOther:GetOwner() == playerID and pOther:GetType() == MEDIC then
			local damage = pOther:GetDamage() + lost;
			if damage >= MAX_DAMAGE then
				UnitManager.Kill(pOther);
			else
				pOther:SetDamage(damage);
			end
			return; -- one support unit fits on a tile
		end
	end
end

local function OnCombatOccurred(attackerPlayerID, attackerUnitID, defenderPlayerID, defenderUnitID)
	ShareDamage(attackerPlayerID, attackerUnitID);
	ShareDamage(defenderPlayerID, defenderUnitID);
end

-- Pillaging can heal mid-turn, so note the new damage before the next fight.
local function OnPillage(playerID, unitID)
	local pPlayer = playerID ~= nil and playerID >= 0 and Players[playerID] or nil;
	local pUnit = pPlayer and pPlayer:GetUnits():FindID(unitID);
	if pUnit ~= nil then Remember(pUnit); end
end

GameEvents.OnGameTurnStarted.Add(OnGameTurnStarted);
GameEvents.OnCombatOccurred.Add(OnCombatOccurred);
GameEvents.OnPillage.Add(OnPillage);
