-- Policy Card Values: hover over a policy card to see what it is worth to you right now.
-- Better Report Screen does the calculation. This file only adds its answer to the card's tooltip,
-- so it changes nothing that the two computers share.
include("GovernmentScreen_Expansion2");

local BASE_RealizePolicyCard = RealizePolicyCard;

-- The value as text, or nil when Better Report Screen is off or cannot tell.
local function GetImpact(policyType)
	local RMA = ExposedMembers.RMA;
	if RMA == nil or RMA.CalculateModifierEffect == nil then return nil; end
	-- A failure in the calculation must never break the government screen.
	local ok, impact = pcall(RMA.CalculateModifierEffect, "Policy", policyType, Game.GetLocalPlayer(), nil);
	if not ok then print("Policy Card Values: no value for", policyType, impact); return nil; end
	if impact == nil or impact == "" then return nil; end
	return impact;
end

if BASE_RealizePolicyCard == nil then
	print("Policy Card Values: RealizePolicyCard not found, so cards stay unchanged.");
else
	function RealizePolicyCard(...)
		local results = { BASE_RealizePolicyCard(...) };
		local card, policyType;
		for i = 1, select("#", ...) do
			local value = select(i, ...);
			if type(value) == "table" and card == nil then card = value; end
			if type(value) == "string" and policyType == nil then policyType = value; end
		end
		if card ~= nil and card.Draggable ~= nil and policyType ~= nil then
			local impact = GetImpact(policyType);
			local policy = GameInfo.Policies[policyType];
			if impact ~= nil and policy ~= nil then
				card.Draggable:SetToolTipString(Locale.Lookup(policy.Name) .. "[NEWLINE]" .. Locale.Lookup(policy.Description)
					.. "[NEWLINE][NEWLINE]" .. Locale.Lookup("LOC_CIVVI_POLICY_VALUE", impact));
			end
		end
		return unpack(results);
	end
end
