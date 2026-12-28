------------------------------------------------------------------------------
-- Border War: a fixed map for play testing the warfare and economy rules.
--
-- The west half is drawn below, one letter per tile. The east half is the same
-- picture turned by 180 degrees, so both players get identical land.
-- The script makes no random choices of its own. It runs once, when the map is
-- created, and does nothing during play.
--
-- Better Balanced Game or another mod may change which tiles a resource can use.
-- The map places them anyway, as the game's own fixed maps do.
------------------------------------------------------------------------------
include "MapEnums"
include "MapUtilities"

local W, H = 44, 26

local WEST_HALF = { -- the first row is the north edge
	"~~~~~~~~~~~~~~~~~~~~~~", -- 25
	"~,,,,,,,,,,,,,,,,,,,,,", -- 24
	"~,.hh..FH.M..h::,,,,,,", -- 23
	"~,.H:.:M::..f:F..3D4.F", -- 22
	"~,.M.h:h:Fhh.:.:.31oM.", -- 21
	"~,.h.ff::.HHh.f:.:L:.:", -- 20
	"~,h:.:M:.M.....:::::.:", -- 19
	"~,.f:.H.h..Fh..:.:.:HM", -- 18
	"~,:.h.::F::.:.H.:.:..H", -- 17
	"~,f.hFh..F.::.:....:FF", -- 16
	"~,f..f.fh:.HF.:.....H.", -- 15
	"~,M.::h:H.H.:.:w112:::", -- 14
	"~,:f.:H...F.F.t1LLLLL:", -- 13
	"~,:F.:.::::.:.o:A.4.:.", -- 12
	"~,.hMM.f.M::::o:.5h.::", -- 11
	"~,fhMF::.fF:hha3c.h:f:", -- 10
	"~,:HHhhH:h.:.h....:T:f", -- 9
	"~,f.:MfM::h.K:F::...HH", -- 8
	"~,M::.:f::...f.hF:H.:M", -- 7
	"~,Hf.F.::F.F:.....hM..", -- 6
	"~,Hf.H::...F.HFF:::H.H", -- 5
	"~,f.:....:.h..H:.:h.M.", -- 4
	"~,H.H.:..f..Mf.M:h.FhM", -- 3
	"~,:HHFhF.:FhF.:.::...F", -- 2
	"~,,,,,,,,,,,,,,,,,,,,,", -- 1
	"~~~~~~~~~~~~~~~~~~~~~~", -- 0
}

-- Letter = { terrain, feature, resource, improvement }.
local KEY = {
	["~"] = { "OCEAN" },
	[","] = { "COAST" },
	["L"] = { "COAST" }, -- a lake, because the land around it is closed. The long one lets a capital launch a boat
	["."] = { "GRASS" },
	[":"] = { "PLAINS" },
	["h"] = { "GRASS_HILLS" },
	["H"] = { "PLAINS_HILLS" },
	["M"] = { "GRASS_MOUNTAIN" },
	["f"] = { "GRASS", "FOREST" },
	["F"] = { "PLAINS_HILLS", "FOREST" },
	["A"] = { "PLAINS_HILLS" }, -- the capital
	["D"] = { "PLAINS_HILLS" }, -- the far city site, 10 tiles from the capital
	["K"] = { "PLAINS" }, -- open ground behind the capital. No barbarian camp here: placing one without an owner crashed the game
	["T"] = { "PLAINS", nil, nil, "FORT" }, -- outside the starting borders, out of reach of the lake
	["1"] = { "GRASS", nil, nil, "FARM" },
	["2"] = { "PLAINS", nil, "WHEAT", "FARM" },
	["3"] = { "GRASS_HILLS", nil, "IRON", "MINE" },
	["4"] = { "PLAINS", nil, "HORSES", "PASTURE" },
	["5"] = { "GRASS", nil, "STONE", "QUARRY" },
	["c"] = { "GRASS", nil, "CATTLE" },
	["w"] = { "PLAINS", nil, "WINE" },
	["t"] = { "GRASS_HILLS", nil, "TEA" },
	["o"] = { "DESERT", nil, "OIL" }, -- oil and aluminum are for the late start
	["a"] = { "DESERT_HILLS", nil, "ALUMINUM" },
}

-- Column x and row y count from the south-west corner, as in the game.
local function Letter(x, y)
	if x >= W / 2 then x, y = W - 1 - x, H - 1 - y end -- the turned half
	return WEST_HALF[H - y]:sub(x + 1, x + 1)
end

local function Each(work)
	for y = 0, H - 1 do
		for x = 0, W - 1 do work(Map.GetPlotByIndex(y * W + x), KEY[Letter(x, y)], Letter(x, y)) end
	end
end

local function StampLand()
	Each(function(plot, tile)
		TerrainBuilder.SetTerrainType(plot, GameInfo.Terrains["TERRAIN_" .. tile[1]].Index)
	end)
	AreaBuilder.Recalculate()
	TerrainBuilder.StampContinents()
	Each(function(plot, tile)
		if tile[2] then TerrainBuilder.SetFeatureType(plot, GameInfo.Features["FEATURE_" .. tile[2]].Index) end
	end)
end

local function StampResources()
	Each(function(plot, tile)
		if tile[3] then ResourceBuilder.SetResourceType(plot, GameInfo.Resources["RESOURCE_" .. tile[3]].Hash, 1) end
	end)
end

-- No other map script we found asks a player's setup entry whether it is human, so a game that lacks the question
-- there must not stop the map. The player itself is asked too. The answer is the same on every computer.
local function IsHuman(id)
	for _, who in ipairs({ PlayerConfigurations[id], Players[id] }) do
		local ok, human = pcall(function() return who:IsHuman() end)
		if ok and human then return true end
	end
	return false
end

local function StampPlayers()
	local humans, computers, others = {}, {}, {}
	for _, id in ipairs(PlayerManager.GetAliveMajorIDs()) do
		local config = PlayerConfigurations[id]
		if config:GetLeaderTypeName() == "LEADER_SPECTATOR" then others[#others + 1] = id
		elseif IsHuman(id) then humans[#humans + 1] = id
		else computers[#computers + 1] = id end
	end
	for _, id in ipairs(computers) do humans[#humans + 1] = id end -- alone, you face the computer
	for _, id in ipairs(PlayerManager.GetAliveMinorIDs()) do others[#others + 1] = id end

	local capitals = {}
	Each(function(plot, _, letter) if letter == "A" then capitals[#capitals + 1] = plot end end)
	-- Rows run from the south, and the west capital lies one row lower, so it comes first.
	for k = 1, math.min(2, #humans) do Players[humans[k]]:SetStartingPlot(capitals[k]) end

	-- The lobby allows two players and no city-states. If more arrive anyway, spread them over the back land.
	for k = 3, #humans do others[#others + 1] = humans[k] end
	local spare = {}
	for y = 2, H - 3, 4 do
		for _, x in ipairs({ 6, W - 7 }) do
			for step = 0, 5 do
				local plot = Map.GetPlotByIndex(y * W + x + step)
				if not plot:IsWater() and not plot:IsMountain() then spare[#spare + 1] = plot; break end
			end
		end
	end
	for k, id in ipairs(others) do Players[id]:SetStartingPlot(spare[(k - 1) % #spare + 1]) end
	return humans[1], humans[2] -- west, east
end

-- Forts, farms, mines and pastures before anyone owns the land, so the rules about them can be tested as soon as a
-- border covers them. An option, off by default. Placed without an owner they crashed the game, so each now belongs to
-- the player on its side of the map, like a fort raised outside borders. That version has not been loaded yet.
local function StampImprovements(west, east)
	if MapConfiguration.GetValue("CivviReadyTiles") ~= 1 or not (west and east) then return end
	Each(function(plot, tile)
		local name = tile[4]
		if name then
			local owner = plot:GetX() < W / 2 and west or east
			ImprovementBuilder.SetImprovementType(plot, GameInfo.Improvements["IMPROVEMENT_" .. name].Index, owner)
		end
	end)
end

------------------------------------------------------------------------------
-- Entry points called by the game
------------------------------------------------------------------------------
function GetMapInitData(MapSize)
	return { Width = W, Height = H, WrapX = false }
end

function GenerateMap()
	print("BORDER WAR: generating map")
	StampLand()
	StampResources()
	StampImprovements(StampPlayers())
	AreaBuilder.Recalculate()
	TerrainBuilder.AnalyzeChokepoints()
	print("BORDER WAR: done")
end
