------------------------------------------------------------------------------
-- Rivals: a procedural Civilization VI map for two human opponents.
--
-- The world is an exact left-right mirror, so both players get the same land,
-- rivers, resources and neighbours. Computer players and city-states sit in
-- mirrored pairs, or on the centre line when their number is odd.
--
-- Rules that keep online games in sync (do not break these):
--   * All randomness comes from TerrainBuilder.GetRandomNumber.
--   * Every table.sort has a total order (ties are broken by plot index).
--   * No pairs() loop decides anything about the map.
--   * No sin/cos/exp/pow. Only + - * / and math.floor.
------------------------------------------------------------------------------
include "MapEnums"
include "MapUtilities"

local LAYOUT_RANDOM, LAYOUT_FRONTIER, LAYOUT_INLAND_SEA, LAYOUT_TWIN_SHORES = 0, 1, 2, 3
local LAYOUT_WATERWAYS = 4
local MAX_ATTEMPTS = 12

local W, H, N          -- grid size
local P                -- the plan being built (plain data, no engine calls)

------------------------------------------------------------------------------
-- Small helpers
------------------------------------------------------------------------------
local function Rand(n)
	if n <= 1 then return 0 end
	return TerrainBuilder.GetRandomNumber(n, "Rivals map")
end

local function Shuffle(list)
	for i = #list, 2, -1 do
		local j = Rand(i) + 1
		list[i], list[j] = list[j], list[i]
	end
	return list
end

local function Clamp(v, lo, hi)
	if v < lo then return lo elseif v > hi then return hi end
	return v
end

------------------------------------------------------------------------------
-- Hex grid. Odd rows are shifted half a tile right; y grows to the north.
-- Index = y * W + x, the same as Map.GetPlotByIndex.
------------------------------------------------------------------------------
local NE, E, SE, SW, WEST, NW = 1, 2, 3, 4, 5, 6

local function XY(i)
	local y = math.floor(i / W)
	return i - y * W, y
end

local function Neighbour(i, dir)
	local x, y = XY(i)
	local odd = y % 2
	if dir == E then x = x + 1
	elseif dir == WEST then x = x - 1
	elseif dir == NE then x = x + odd; y = y + 1
	elseif dir == NW then x = x + odd - 1; y = y + 1
	elseif dir == SE then x = x + odd; y = y - 1
	elseif dir == SW then x = x + odd - 1; y = y - 1 end
	if x < 0 or x >= W or y < 0 or y >= H then return nil end
	return y * W + x
end

-- Twice the horizontal distance from the centre line. Negative is left, 0 is on it.
local function Side(i)
	local x, y = XY(i)
	return 2 * x + (y % 2) - (W - 1)
end

-- The mirrored plot. The last column of odd rows has no partner and stays ocean.
local function Mirror(i)
	local x, y = XY(i)
	local mx = W - 1 - x - (y % 2)
	if mx < 0 then return nil end
	return y * W + mx
end

local function Distance(a, b)
	local ax, ay = XY(a)
	local bx, by = XY(b)
	local aq = ax - math.floor(ay / 2)
	local bq = bx - math.floor(by / 2)
	local dq, dr = aq - bq, ay - by
	return math.floor((math.abs(dq) + math.abs(dr) + math.abs(dq + dr)) / 2)
end

local function Ring(center, rMin, rMax)
	local out = {}
	local cx, cy = XY(center)
	for y = math.max(0, cy - rMax), math.min(H - 1, cy + rMax) do
		for x = math.max(0, cx - rMax), math.min(W - 1, cx + rMax) do
			local i = y * W + x
			local d = Distance(center, i)
			if d >= rMin and d <= rMax then out[#out + 1] = i end
		end
	end
	return out
end

-- Runs f on a plot and on its mirror.
local function Both(i, f)
	f(i)
	local m = Mirror(i)
	if m and m ~= i then f(m) end
end

------------------------------------------------------------------------------
-- Noise. Sampled on the distance from the centre line, so it mirrors exactly.
------------------------------------------------------------------------------
local function NewNoise(cell)
	local gw = math.floor(W / 2 / cell) + 3
	local gh = math.floor(H / cell) + 3
	local g = {}
	for k = 0, gw * gh - 1 do g[k] = Rand(1001) / 1000 end
	return function(i)
		local _, y = XY(i)
		local fx, fy = math.abs(Side(i)) / 2 / cell, y / cell
		local x0, y0 = math.floor(fx), math.floor(fy)
		local tx, ty = fx - x0, fy - y0
		tx = tx * tx * (3 - 2 * tx)
		ty = ty * ty * (3 - 2 * ty)
		local a = g[y0 * gw + x0] * (1 - tx) + g[y0 * gw + x0 + 1] * tx
		local b = g[(y0 + 1) * gw + x0] * (1 - tx) + g[(y0 + 1) * gw + x0 + 1] * tx
		return a * (1 - ty) + b * ty
	end
end

local function NewFractal(cell)
	local n1, n2, n3 = NewNoise(cell), NewNoise(cell / 2), NewNoise(cell / 4)
	return function(i) return n1(i) * 0.55 + n2(i) * 0.3 + n3(i) * 0.15 end
end

-- The plots with the highest score. Mirrored plots score the same and are kept together.
local function TopPlots(list, score, count)
	local rows = {}
	for _, i in ipairs(list) do
		if Side(i) <= 0 then rows[#rows + 1] = { i = i, s = score(i) } end
	end
	table.sort(rows, function(a, b)
		if a.s ~= b.s then return a.s > b.s end
		return a.i < b.i
	end)
	local out, n = {}, 0
	for _, r in ipairs(rows) do
		if n >= count then break end
		Both(r.i, function(j) out[#out + 1] = j; n = n + 1 end)
	end
	return out
end

------------------------------------------------------------------------------
-- Shortest path. Ties are broken by node number.
-- next(node) returns a list of {node, cost, tag}.
------------------------------------------------------------------------------
local function Less(a, b)
	if a.c ~= b.c then return a.c < b.c end
	return a.n < b.n
end

local function FindPath(start, nextNodes, isGoal)
	local heap, best, from, tags, closed = { { c = 0, n = start } }, { [start] = 0 }, {}, {}, {}
	while #heap > 0 do
		local top = heap[1]
		local last = table.remove(heap)
		if #heap > 0 then
			heap[1] = last
			local k = 1
			while true do
				local l, r, m = 2 * k, 2 * k + 1, k
				if l <= #heap and Less(heap[l], heap[m]) then m = l end
				if r <= #heap and Less(heap[r], heap[m]) then m = r end
				if m == k then break end
				heap[k], heap[m] = heap[m], heap[k]
				k = m
			end
		end
		local u = top.n
		if not closed[u] then
			closed[u] = true
			if isGoal(u) then
				local path, pathTags = {}, {}
				local v = u
				while v do
					table.insert(path, 1, v)
					if from[v] then table.insert(pathTags, 1, tags[v]) end
					v = from[v]
				end
				return path, pathTags, top.c
			end
			for _, step in ipairs(nextNodes(u)) do
				local v, c = step[1], top.c + step[2]
				if not closed[v] and (best[v] == nil or c < best[v]) then
					best[v], from[v], tags[v] = c, u, step[3]
					heap[#heap + 1] = { c = c, n = v }
					local k = #heap
					while k > 1 do
						local p = math.floor(k / 2)
						if not Less(heap[k], heap[p]) then break end
						heap[k], heap[p] = heap[p], heap[k]
						k = p
					end
				end
			end
		end
	end
	return nil
end

local function IsPassable(i) return P.land[i] and P.relief[i] ~= 2 end

local function Reachable(start)
	local seen, queue, head = { [start] = true }, { start }, 1
	while head <= #queue do
		local u = queue[head]; head = head + 1
		for d = 1, 6 do
			local v = Neighbour(u, d)
			if v and not seen[v] and IsPassable(v) then seen[v] = true; queue[#queue + 1] = v end
		end
	end
	return seen, #queue
end

------------------------------------------------------------------------------
-- Plan step 1: where everyone starts
------------------------------------------------------------------------------
-- u: 0 on the centre line, 1 at the edge. v: -1 south, 1 north. Returns a left-side plot.
local function PlotAt(u, v)
	local y = Clamp(math.floor((v + 1) / 2 * (H - 1) + 0.5), 5, H - 6)
	if u == 0 and (W - 1 - (y % 2)) % 2 ~= 0 then -- only every other row has a plot on the line
		if y < H / 2 then y = y + 1 else y = y - 1 end
	end
	local x = math.floor(((1 - u) * (W - 1) - (y % 2)) / 2 + 0.5)
	return y * W + Clamp(x, 4, W - 5)
end

local function Jitter(range) return (Rand(2001) - 1000) / 1000 * range end

local function PlanSites(numAI)
	local gap = Clamp(0.41 * (W - 1), 20, 34) / (W - 1) -- tiles between the humans, as a share of the width
	if P.layout == LAYOUT_INLAND_SEA then gap = gap * 1.1 end
	P.human = PlotAt(gap + Jitter(0.02), P.waterways and Jitter(0.05) or Jitter(0.10))
	P.north = (Rand(2) == 0) and 1 or -1 -- which end holds the centre-line computer player
	P.majors = { P.human, Mirror(P.human) }
	P.aiPairs, P.aiAxis = {}, nil
	local left = numAI
	if left % 2 == 1 then
		P.aiAxis = PlotAt(0, P.north * (0.64 + Jitter(0.05)))
		P.majors[#P.majors + 1] = P.aiAxis
		left = left - 1
	end
	local spots = { { 0.70, -0.56 }, { 0.74, 0.58 }, { 0.93, 0.0 } }
	if P.waterways then spots = { { 0.42, -0.70 }, { 0.62, 0.70 }, { 0.93, 0.0 } } end -- across the water from the humans
	for k = 1, math.min(left / 2, #spots) do
		local s = PlotAt(spots[k][1] + Jitter(0.03), P.north * (spots[k][2] + Jitter(0.05)))
		P.aiPairs[#P.aiPairs + 1] = s
		P.majors[#P.majors + 1] = s
		P.majors[#P.majors + 1] = Mirror(s)
	end
end

local function NearMajor(i, r)
	for _, s in ipairs(P.majors) do
		if Distance(i, s) <= r then return true end
	end
	return false
end

------------------------------------------------------------------------------
-- Waterways layout. Two waterways run from the west ocean to the east ocean and
-- cut the land into three bands. Both humans share the middle band, so there is
-- a land front from turn 1 and ships can pass it on either side.
-- P.quarter: negative in the middle band, positive in the outer bands.
------------------------------------------------------------------------------
local function PlanWaterways()
	P.channel, P.quarter, P.bridges, P.bank = {}, {}, {}, {}
	if not P.waterways then return end
	local halfW, halfH = (W - 1) / 2, (H - 1) / 2
	P.course = {}
	for _, half in ipairs({ -1, 1 }) do
		-- Each waterway rolls its own distance, slant, bends and width.
		local base, slant = halfH * (0.34 + Rand(121) / 1000), halfH * Jitter(0.15)
		local knots = {}
		for k = 0, math.floor(halfW / 7) + 3 do knots[k] = Jitter(halfH * 0.13) end
		P.course[half] = {
			width = Clamp(W / 74, 0.8, 1.15) * (1.45 + Rand(701) / 1000),
			at = function(a)
				local k = math.floor(a / 7)
				local t = a / 7 - k
				t = t * t * (3 - 2 * t)
				local bend = (k == 0 and 0.5 or 1) * knots[k] * (1 - t) + knots[k + 1] * t
				return Clamp(base + slant * (a / halfW * 2 - 1) + bend, halfH * 0.28, halfH * 0.52)
			end,
		}
	end
	for i = 0, N - 1 do
		local _, y = XY(i)
		local half = (y < halfH) and -1 or 1
		local a, c = math.abs(Side(i)) / 2, P.course[half]
		local f = (math.abs(y - halfH) - c.at(a)) * 0.87
		P.quarter[i] = f
		if math.abs(f) <= c.width + math.max(0, a - halfW * 0.86) * 0.35 then P.channel[i] = true end
	end
end

-- One-tile narrows, two mirrored pairs on each waterway (one pair on tiny maps). Ships still pass.
-- Both banks are flat and in line, so a bridge can stand there.
local function PlanNarrows()
	if not P.waterways then return end
	local halfW, halfH = (W - 1) / 2, (H - 1) / 2
	for _, half in ipairs({ -1, 1 }) do
		local spots = { 0.16 + Rand(181) / 1000 }
		if W >= 60 then spots[2] = 0.56 + Rand(161) / 1000 end
		for _, u in ipairs(spots) do
			local a = u * halfW
			local y = math.floor(halfH + half * P.course[half].at(a) + 0.5)
			local x = math.floor(halfW - a)
			local c = y * W + x
			for dy = -3, 3 do
				for dx = -2, 2 do
					local i = (y + dy) * W + x + dx
					local d = Distance(i, c)
					if dy == 0 then Both(i, function(j) P.channel[j] = true end)
					elseif d <= 2 then
						Both(i, function(j) P.channel[j] = nil; P.bank[j] = d end)
					end
				end
			end
			Both(c, function(j) P.bridges[#P.bridges + 1] = j end)
		end
	end
end

-- Rivers two or three tiles wide, with lakes along them. Those in the middle band end in a
-- lake, so they squeeze the land front into passes and never cut it. Those in the outer bands
-- join a waterway to the ocean.
local function PlanStreams()
	P.stream, P.lakes = {}, 0
	if not P.waterways then return end
	local halfW, halfH = (W - 1) / 2, (H - 1) / 2
	local rough, wide = NewNoise(4), NewNoise(3)
	local function Water(i)
		if i and not P.bank[i] and not NearMajor(i, 3) then
			Both(i, function(j) if not P.channel[j] then P.channel[j] = true; P.stream[j] = true end end)
		end
	end
	local function Lake(center, r)
		P.lakes = P.lakes + 1
		for _, i in ipairs(Ring(center, 0, r)) do
			if Distance(i, center) < r or Rand(3) > 0 then Water(i) end
		end
	end
	local function At(a, dy)
		local y = Clamp(math.floor(halfH + dy + 0.5), 1, H - 2)
		return y * W + Clamp(math.floor(halfW - a + 0.5 - (y % 2) / 2), 1, math.floor(halfW))
	end
	local function River(from, to, lakes)
		local path = FindPath(from, function(u)
			local out = {}
			for d = 1, 6 do
				local v = Neighbour(u, d)
				if v and Side(v) <= 0 then
					local c = 2 + rough(v) * 9
					if NearMajor(v, 4) then c = c + 80 end
					if P.bank[v] then c = c + 80 end
					out[#out + 1] = { v, c }
				end
			end
			return out
		end, function(u) return u == to end)
		if not path then return end
		for _, i in ipairs(path) do
			Water(i); Water(Neighbour(i, E))
			if wide(i) > 0.5 then Water(Neighbour(i, WEST)) end
		end
		for _, share in ipairs(lakes) do Lake(path[1 + math.floor((#path - 1) * share + 0.5)], 2) end
	end
	-- Middle band: one or two inlets from each waterway, staggered so that they never face each other.
	local first = (Rand(2) == 0) and -1 or 1
	local slots = { { first, 0.10, 0.17 }, { -first, 0.26, 0.31 }, { first, 0.60, 0.68 }, { -first, 0.80, 0.88 } }
	local count = 2 + Rand(3)
	for k = 1, count do
		local half, lo, hi = slots[k][1], slots[k][2], slots[k][3]
		local a = halfW * (lo + (hi - lo) * Rand(101) / 100)
		local edge = P.course[half].at(a)
		local depth = 0.30 + Rand(26) / 100 -- how far towards the middle row
		local a2 = Clamp(a + Jitter(halfW * 0.05), 3, halfW - 6)
		River(At(a, half * edge), At(a2, half * edge * depth), { 1 })
	end
	-- Outer bands: rivers cut off the corners, or split an empty band down the middle.
	for _, half in ipairs({ -1, 1 }) do
		local alone = P.aiAxis and half == P.north
		local shared = P.aiPairs[half == P.north and 2 or 1] -- a pair of players keeps its land in one piece
		if not alone and not shared and Rand(4) > 0 then
			River(At(0, half * P.course[half].at(0)), At(0, half * (halfH - 1)), { 0.55 })
		else
			local a = halfW * ((shared and 0.70 or 0.34) + Rand(121) / 1000)
			River(At(a, half * P.course[half].at(a)), At(a + Jitter(5), half * (halfH - 1)), { 0.55 })
		end
		if W >= 70 and not shared and Rand(2) == 0 then
			local a = halfW * (0.70 + Rand(81) / 1000)
			River(At(a, half * P.course[half].at(a)), At(a + Jitter(3), half * (halfH - 1)), { 0.5 })
		end
	end
end

-- True if ships can sail each waterway from one edge of the map to the other.
local function WaterwaysOpen()
	for _, half in ipairs({ -1, 1 }) do
		local start, goal
		for i = 0, N - 1 do
			local x, y = XY(i)
			if P.channel[i] and not P.stream[i] and (y - (H - 1) / 2) * half > 0 then
				if x == 1 then start = i elseif x == W - 3 then goal = i end
			end
		end
		if not start or not goal then return false end
		local path = FindPath(start, function(u)
			local out = {}
			for d = 1, 6 do
				local v = Neighbour(u, d)
				if v and P.channel[v] and not P.stream[v] and not P.land[v] then out[#out + 1] = { v, 1 } end
			end
			return out
		end, function(u) return u == goal end)
		if not path then return false end
	end
	return true
end

------------------------------------------------------------------------------
-- Plan step 2: land and sea
------------------------------------------------------------------------------
local function PlanLand()
	local noise = NewFractal(9)
	local share = 0.56
	if P.layout == LAYOUT_INLAND_SEA or P.layout == LAYOUT_TWIN_SHORES then share = 0.50 end
	local inner = {}
	for i = 0, N - 1 do
		local x, y = XY(i)
		P.land[i] = false
		if Mirror(i) and not P.channel[i] and x >= 2 and x <= W - 3 and y >= 2 and y <= H - 3 then inner[#inner + 1] = i end
	end
	local bridgeA, bridgeB = 0.50 + Jitter(0.08), -0.50 + Jitter(0.08)
	if P.layout == LAYOUT_TWIN_SHORES then -- the far end of the channel stays open to the ocean
		bridgeA, bridgeB = P.north * (0.56 + Jitter(0.05)), P.north * (-0.10 + Jitter(0.08))
	end
	local function Score(i)
		local _, y = XY(i)
		local u = math.abs(Side(i)) / (W - 1)
		local v = 2 * y / (H - 1) - 1
		local u4, v4 = u * u * u * u, v * v * v * v
		local s = 1.0 - 0.95 * u4 - 0.95 * v4 + (noise(i) - 0.5) * 1.5
		if P.layout == LAYOUT_INLAND_SEA then
			local d = (u / 0.30) * (u / 0.30) + (v / 0.46) * (v / 0.46)
			if d < 1.3 then s = s - 1.6 * (1.3 - d) end
		elseif P.layout == LAYOUT_TWIN_SHORES and u < 0.16 then
			local onBridge = math.abs(v - bridgeA) < 0.13 or math.abs(v - bridgeB) < 0.13
			if onBridge then s = s + 0.5 else s = s - 9 * (0.16 - u) end
		end
		for _, m in ipairs(P.majors) do -- room to settle around every start
			local d = Distance(i, m)
			if d <= 5 then s = s + (6 - d) * 0.35 end
		end
		return s
	end
	for _, i in ipairs(TopPlots(inner, Score, math.floor(N * share))) do P.land[i] = true end
	for _, m in ipairs(P.majors) do
		for _, i in ipairs(Ring(m, 0, 2)) do if not P.channel[i] then P.land[i] = true end end
	end
	for i = 0, N - 1 do if P.bank[i] then P.land[i] = true; P.lane[i] = true end end
	P.lanes = { bridgeA, bridgeB }
end

------------------------------------------------------------------------------
-- Plan step 3: lanes. Every map has at least two open land routes between the
-- players and one to every computer player. Routes are three tiles wide.
------------------------------------------------------------------------------
local function CarveLane(goal, weight)
	local path = FindPath(P.human, function(u)
		local out = {}
		for d = 1, 6 do
			local v = Neighbour(u, d)
			if v and Side(v) <= 0 and not P.channel[v] then
				local x, y = XY(v)
				if x >= 2 and y >= 2 and y <= H - 3 then
					local c = 3 + weight[v]
					if not P.land[v] then c = c + 14 end
					if P.lane[v] and Distance(v, P.human) > 4 then c = c + 9 end
					out[#out + 1] = { v, c }
				end
			end
		end
		return out
	end, function(u) return u == goal end)
	if not path then return end
	for _, i in ipairs(path) do
		Both(i, function(j) P.land[j] = true; P.lane[j] = true end)
	end
	for _, i in ipairs(path) do
		for d = 1, 6 do
			local v = Neighbour(i, d)
			if v and P.land[v] then Both(v, function(j) P.lane[j] = true end) end
		end
	end
end

local function PlanLanes()
	local weight = {}
	for i = 0, N - 1 do weight[i] = Rand(4) end
	if P.waterways then -- two passes through the middle band, on whichever plots the rivers left dry
		local dry = {}
		for i = 0, N - 1 do
			if Side(i) == 0 and P.quarter[i] < 0 and P.land[i] and not P.channel[i] then dry[#dry + 1] = i end
		end
		if #dry > 0 then CarveLane(dry[1 + math.floor(#dry * 0.2)], weight); CarveLane(dry[math.max(1, math.ceil(#dry * 0.8))], weight) end
		return
	end
	CarveLane(PlotAt(0, P.lanes[1]), weight)
	CarveLane(PlotAt(0, P.lanes[2]), weight)
	for _, s in ipairs(P.aiPairs) do CarveLane(s, weight) end
	if P.aiAxis then CarveLane(P.aiAxis, weight) end
end

------------------------------------------------------------------------------
-- Plan step 4: mountains and hills. relief: 0 flat, 1 hills, 2 mountain
------------------------------------------------------------------------------
local function PlanRelief()
	local a, b = NewNoise(7), NewNoise(3.5)
	local rough = NewFractal(5)
	local land, open = {}, {}
	for i = 0, N - 1 do
		P.relief[i] = 0
		if P.land[i] then
			land[#land + 1] = i
			if not P.lane[i] and not NearMajor(i, 2) then open[#open + 1] = i end
		end
	end
	local function Ridge(i)
		local s = 1 - math.abs(a(i) - 0.5) * 2 + (1 - math.abs(b(i) - 0.5) * 2) * 0.5
		if math.abs(Side(i)) < W * 0.10 and not (P.waterways and P.quarter[i] > 0) then s = s + 0.35 end -- a broken range along the border
		if NearMajor(i, 4) then s = s - 0.35 end
		return s
	end
	for _, i in ipairs(TopPlots(open, Ridge, math.floor(#land * 0.13))) do P.relief[i] = 2 end
	local solid = {}
	for _, i in ipairs(open) do
		if P.relief[i] == 2 then
			local n = 0
			for d = 1, 6 do
				local v = Neighbour(i, d)
				if v and P.relief[v] == 2 then n = n + 1 end
			end
			if n >= 5 then solid[#solid + 1] = i end
		end
	end
	for _, i in ipairs(solid) do P.relief[i] = 1 end
	local rest = {}
	for _, i in ipairs(land) do if P.relief[i] == 0 then rest[#rest + 1] = i end end
	for _, i in ipairs(TopPlots(rest, function(i) return rough(i) + b(i) * 0.3 end, math.floor(#land * 0.30))) do
		P.relief[i] = 1
	end
end

------------------------------------------------------------------------------
-- Plan step 5: rivers. They run along tile edges, so they are found on the
-- corners between tiles: corner 2*i is the top of plot i, 2*i+1 the bottom.
-- Edges are stored the way the game does it, on the plot whose E, SE or SW edge
-- it is. Only the left half is planned; the right half is mirrored.
------------------------------------------------------------------------------
local function CornerPlots(c)
	local i = math.floor(c / 2)
	if c % 2 == 0 then return i, Neighbour(i, NW), Neighbour(i, NE) end
	return i, Neighbour(i, SW), Neighbour(i, SE)
end

local function CornerOK(c)
	local p, q, r = CornerPlots(c)
	return p and q and r and Side(p) <= 0 and Side(q) <= 0 and Side(r) <= 0
end

local function CornerTouches(c, f)
	local p, q, r = CornerPlots(c)
	return f(p) or f(q) or f(r)
end

-- Every step from a corner: {corner, {plot, edge, flow}, plot on the other side}
local function CornerSteps(c)
	local i = math.floor(c / 2)
	local out = {}
	local function Add(to, plot, edge, flow, other)
		if to and plot and other then out[#out + 1] = { to, { plot, edge, flow }, other } end
	end
	if c % 2 == 0 then
		local nw, ne = Neighbour(i, NW), Neighbour(i, NE)
		if nw then Add(2 * nw + 1, nw, "SE", "SOUTHWEST", i) end
		if ne then Add(2 * ne + 1, ne, "SW", "SOUTHEAST", i) end
		if nw and ne then
			local up = Neighbour(nw, NE)
			if up then Add(2 * up + 1, nw, "E", "NORTH", ne) end
		end
	else
		local sw, se = Neighbour(i, SW), Neighbour(i, SE)
		if se then Add(2 * se, i, "SE", "NORTHEAST", se) end
		if sw then Add(2 * sw, i, "SW", "NORTHWEST", sw) end
		if sw and se then
			local down = Neighbour(sw, SE)
			if down then Add(2 * down, sw, "E", "SOUTH", se) end
		end
	end
	return out
end

local FLIP = {
	NORTH = "SOUTH", SOUTH = "NORTH", NORTHEAST = "SOUTHWEST", SOUTHWEST = "NORTHEAST",
	NORTHWEST = "SOUTHEAST", SOUTHEAST = "NORTHWEST",
}
local MIRROR_FLOW = {
	NORTH = "NORTH", SOUTH = "SOUTH", NORTHEAST = "NORTHWEST", NORTHWEST = "NORTHEAST",
	SOUTHEAST = "SOUTHWEST", SOUTHWEST = "SOUTHEAST",
}

local function MirrorEdge(plot, edge)
	if edge == "SE" then return Mirror(plot), "SW" end
	if edge == "SW" then return Mirror(plot), "SE" end
	local e = Neighbour(plot, E)
	return e and Mirror(e), "E"
end

local function EdgeOther(plot, edge)
	if edge == "E" then return Neighbour(plot, E) elseif edge == "SE" then return Neighbour(plot, SE) end
	return Neighbour(plot, SW)
end

local function PlanRivers()
	local weight = {}
	for c = 0, 2 * N - 1 do weight[c] = Rand(6) end
	P.rivers, P.riverPlot, P.riverCorner = {}, {}, {}
	local function IsWater(i) return not P.land[i] end
	local function Steps(blocked)
		return function(c)
			local out = {}
			for _, s in ipairs(CornerSteps(c)) do
				if CornerOK(s[1]) and P.land[s[2][1]] and P.land[s[3]] and not (blocked and blocked[s[1]]) then
					out[#out + 1] = { s[1], 3 + weight[s[1]], s[2] }
				end
			end
			return out
		end
	end
	local function Save(corners, edges)
		local seen, id = {}, #P.rivers + 1
		local river = {}
		for _, e in ipairs(edges) do
			local key = e[1] .. e[2]
			if not seen[key] then
				seen[key] = true
				river[#river + 1] = e
				Both(e[1], function(j) P.riverPlot[j] = true end)
				Both(EdgeOther(e[1], e[2]), function(j) P.riverPlot[j] = true end)
			end
		end
		for _, c in ipairs(corners) do P.riverCorner[c] = true end
		P.rivers[id] = river
	end
	local function ReachesSea(c) return CornerTouches(c, IsWater) end

	-- One river past every major start.
	local function RiverPast(site)
		local corners = {}
		for _, i in ipairs(Ring(site, 0, 1)) do
			for c = 2 * i, 2 * i + 1 do
				if CornerOK(c) and CornerTouches(c, function(p) return p == site end) then corners[#corners + 1] = c end
			end
		end
		Shuffle(corners)
		for _, c in ipairs(corners) do
			if P.riverPlot[site] then return end
			local down, downEdges = FindPath(c, Steps(P.riverCorner), ReachesSea)
			if down then
				local used = {}
				for _, k in ipairs(down) do used[k] = true end
				local depth = { [c] = 0 }
				local stepper = Steps(used)
				local up, upEdges = FindPath(c, function(k)
					local out = {}
					for _, s in ipairs(stepper(k)) do
						if not P.riverCorner[s[1]] and not ReachesSea(s[1]) then
							if depth[s[1]] == nil then depth[s[1]] = depth[k] + 1 end
							out[#out + 1] = s
						end
					end
					return out
				end, function(k)
					return depth[k] >= 9 or (depth[k] >= 5 and CornerTouches(k, function(p) return P.relief[p] > 0 end))
				end)
				if up then
					local edges = {}
					for n = #upEdges, 1, -1 do
						edges[#edges + 1] = { upEdges[n][1], upEdges[n][2], FLIP[upEdges[n][3]] }
					end
					for _, e in ipairs(downEdges) do edges[#edges + 1] = e end
					for _, k in ipairs(up) do down[#down + 1] = k end
					Save(down, edges)
				end
			end
		end
	end
	RiverPast(P.human)
	for _, s in ipairs(P.aiPairs) do RiverPast(s) end
	if P.aiAxis then RiverPast(P.aiAxis) end

	-- More rivers from high ground, away from the ones already placed.
	local sources, landCount = {}, 0
	for i = 0, N - 1 do
		if P.land[i] then
			landCount = landCount + 1
			if P.relief[i] > 0 and Side(i) <= 0 then sources[#sources + 1] = 2 * i; sources[#sources + 1] = 2 * i + 1 end
		end
	end
	Shuffle(sources)
	local wanted = #P.rivers + math.floor(landCount / 260)
	for _, c in ipairs(sources) do
		if #P.rivers >= wanted then break end
		if CornerOK(c) and not ReachesSea(c) then
			local clear = true
			for _, i in ipairs(Ring(math.floor(c / 2), 0, 3)) do
				if P.riverPlot[i] then clear = false; break end
			end
			if clear then
				local path, edges = FindPath(c, Steps(nil), function(k) return P.riverCorner[k] or ReachesSea(k) end)
				if path and #edges >= 5 then Save(path, edges) end
			end
		end
	end
end

------------------------------------------------------------------------------
-- Plan step 6: climate and vegetation
------------------------------------------------------------------------------
local function PlanTerrain()
	local dry, plains, wood = NewFractal(8), NewFractal(6), NewFractal(5)
	local edge = NewNoise(4)
	local temperate, land = {}, {}
	for i = 0, N - 1 do
		if P.land[i] then
			land[#land + 1] = i
			local _, y = XY(i)
			local lat = math.abs(2 * y / (H - 1) - 1)
			local cold = lat + (edge(i) - 0.5) * 0.12
			if cold > 0.90 then P.base[i] = "SNOW"
			elseif cold > 0.80 then P.base[i] = "TUNDRA"
			else P.base[i] = "GRASS"; temperate[#temperate + 1] = i end
			P.lat[i] = lat
		end
	end
	for _, i in ipairs(TopPlots(temperate, plains, math.floor(#temperate * 0.5))) do P.base[i] = "PLAINS" end
	local warm = {}
	for _, i in ipairs(temperate) do
		if P.lat[i] < 0.6 and Distance(i, P.human) > 4 and Distance(i, Mirror(P.human)) > 4 then warm[#warm + 1] = i end
	end
	for _, i in ipairs(TopPlots(warm, dry, math.floor(#land * 0.09))) do P.base[i] = "DESERT" end

	local jungle, forest, grass = {}, {}, {}
	for _, i in ipairs(land) do
		if P.relief[i] < 2 and P.base[i] ~= "DESERT" and P.base[i] ~= "SNOW" then
			if P.lat[i] < 0.34 then jungle[#jungle + 1] = i else forest[#forest + 1] = i end
			if P.base[i] == "GRASS" and P.relief[i] == 0 then grass[#grass + 1] = i end
		end
	end
	local bumpy = NewNoise(2)
	local function Woody(i) return wood(i) + bumpy(i) * 0.35 end
	for _, i in ipairs(TopPlots(forest, Woody, math.floor(#forest * 0.36))) do P.feature[i] = "FEATURE_FOREST" end
	for k, i in ipairs(TopPlots(jungle, Woody, math.floor(#jungle * 0.42))) do
		if P.base[i] == "PLAINS" or wood(i) > 0.55 then P.feature[i] = "FEATURE_JUNGLE" else P.feature[i] = "FEATURE_FOREST" end
	end
	local wet = NewNoise(3)
	local damp = {}
	for _, i in ipairs(grass) do if not P.feature[i] then damp[#damp + 1] = i end end
	for _, i in ipairs(TopPlots(damp, wet, math.floor(#land * 0.025))) do P.feature[i] = "FEATURE_MARSH" end

	-- Shallow water next to land, and a random part of the second ring.
	for i = 0, N - 1 do
		if not P.land[i] and Side(i) <= 0 then
			local near = 9
			for _, j in ipairs(Ring(i, 1, 2)) do
				if P.land[j] then near = math.min(near, Distance(i, j)) end
			end
			local shallow = P.channel[i] or near == 1 or (near == 2 and Rand(2) == 0)
			Both(i, function(j) P.shallow[j] = shallow end)
		elseif not P.land[i] and Mirror(i) == nil then
			P.shallow[i] = false
		end
	end
end

------------------------------------------------------------------------------
-- Plan step 7: a solid, equal opening for both humans; a livable one for others
------------------------------------------------------------------------------
local function PlanHomes()
	local function Temperate(i)
		if P.base[i] ~= "GRASS" and P.base[i] ~= "PLAINS" then
			P.base[i] = (Rand(2) == 0) and "GRASS" or "PLAINS"
			P.feature[i] = nil
		end
	end
	local function CopyToMirror(list)
		for _, i in ipairs(list) do
			local m = Mirror(i)
			P.base[m], P.relief[m], P.feature[m], P.land[m] = P.base[i], P.relief[i], P.feature[i], P.land[i]
		end
	end
	local function Home(site, isHuman)
		local near = {}
		for _, i in ipairs(Ring(site, 1, isHuman and 3 or 1)) do
			if P.land[i] and P.relief[i] < 2 and (Side(i) <= 0) then near[#near + 1] = i; Temperate(i) end
		end
		if isHuman then
			-- The capital sits on plains hills beside a river: 2 food, 2 production.
			P.base[site], P.relief[site], P.feature[site] = "PLAINS", 1, nil
			local r12 = Shuffle(Ring(site, 1, 2))
			local hills, woods, food = 0, 0, 0
			for _, i in ipairs(r12) do
				if P.relief[i] == 1 then hills = hills + 1 end
				if P.feature[i] == "FEATURE_FOREST" or P.feature[i] == "FEATURE_JUNGLE" then woods = woods + 1 end
				if P.relief[i] == 0 and P.base[i] == "GRASS" and not P.feature[i] then food = food + 1 end
			end
			for _, i in ipairs(r12) do
				if hills < 6 and P.relief[i] == 0 and P.feature[i] ~= "FEATURE_MARSH" then P.relief[i] = 1; hills = hills + 1 end
				if hills > 9 and P.relief[i] == 1 then P.relief[i] = 0; hills = hills - 1 end
			end
			for _, i in ipairs(r12) do
				if woods < 5 and not P.feature[i] then P.feature[i] = "FEATURE_FOREST"; woods = woods + 1
				elseif woods > 8 and (P.feature[i] == "FEATURE_FOREST" or P.feature[i] == "FEATURE_JUNGLE") then
					P.feature[i] = nil; woods = woods - 1
				end
			end
			for _, i in ipairs(r12) do
				if food < 4 and P.relief[i] == 0 and not P.feature[i] and P.base[i] ~= "GRASS" then P.base[i] = "GRASS"; food = food + 1 end
			end
			CopyToMirror(Ring(site, 0, 3))
		else
			P.feature[site] = nil
			if P.base[site] ~= "GRASS" then P.base[site] = "PLAINS" end
			near[#near + 1] = site
			CopyToMirror(near)
		end
	end
	Home(P.human, true)
	for i = 0, N - 1 do if P.bank[i] then P.relief[i] = 0 end end
	for _, s in ipairs(P.aiPairs) do Home(s, false) end
	if P.aiAxis then Home(P.aiAxis, false) end
end

------------------------------------------------------------------------------
-- Plan step 8: city-states, in mirrored pairs, all reachable by land
------------------------------------------------------------------------------
local function PlanCityStates(count)
	P.cities = {}
	local reach = Reachable(P.human)
	if P.waterways then -- any band will do, but not a small island
		for i = 0, N - 1 do
			if not reach[i] and IsPassable(i) and P.quarter[i] > 0 then
				local more, size = Reachable(i)
				if size >= 45 then for j = 0, N - 1 do if more[j] then reach[j] = true end end end
			end
		end
	end
	local pool, axis = {}, {}
	for i = 0, N - 1 do
		if Side(i) <= 0 and reach[i] and P.base[i] ~= "SNOW" then
			local water, room = P.riverPlot[i], 0
			for _, j in ipairs(Ring(i, 1, 1)) do
				if not P.land[j] then water = true elseif IsPassable(j) then room = room + 1 end
			end
			if room >= 3 then
				if Side(i) == 0 then axis[#axis + 1] = { i, water } else pool[#pool + 1] = { i, water } end
			end
		end
	end
	Shuffle(pool); Shuffle(axis)
	local function Fits(i, dMajor, dMinor)
		local m = Mirror(i)
		for _, s in ipairs(P.bridges) do if Distance(i, s) < 5 then return false end end
		if m ~= i and Distance(i, m) < dMinor then return false end
		for _, s in ipairs(P.majors) do if Distance(i, s) < dMajor then return false end end
		for _, s in ipairs(P.cities) do if Distance(i, s) < dMinor then return false end end
		return true
	end
	local levels = { { 8, 7, true }, { 8, 6, false }, { 7, 5, false }, { 6, 5, false }, { 5, 4, false }, { 4, 4, false } }
	local needAxis = count % 2 == 1
	-- The computer attacks badly across water, so a lone computer player gets a city-state on its own land.
	if P.waterways and P.aiAxis and count >= 2 then
		local own = Reachable(P.aiAxis)
		for _, d in ipairs({ 8, 7, 6 }) do
			for _, c in ipairs(pool) do
				if #P.cities == 0 and own[c[1]] and Fits(c[1], d, 6) then
					P.cities[1] = c[1]; P.cities[2] = Mirror(c[1])
				end
			end
		end
	end
	P.crowding = 0
	for k, lv in ipairs(levels) do
		if k > 3 and #P.cities < count then P.crowding = k end
		if needAxis then
			for _, c in ipairs(axis) do
				if (c[2] or not lv[3]) and Fits(c[1], lv[1], lv[2]) then
					P.axisCity = c[1]; P.cities[#P.cities + 1] = c[1]; needAxis = false
					break
				end
			end
		end
		for _, c in ipairs(pool) do
			if #P.cities + (needAxis and 1 or 0) + 2 > count then break end
			if (c[2] or not lv[3]) and Fits(c[1], lv[1], lv[2]) then
				P.cities[#P.cities + 1] = c[1]
				P.cities[#P.cities + 1] = Mirror(c[1])
			end
		end
	end
	for _, i in ipairs(P.cities) do P.feature[i] = nil end
	return #P.cities >= count
end

-- Counts separate land routes between the humans, up to a limit.
local function LandRoutes(limit)
	local used, a, b = {}, P.human, Mirror(P.human)
	for k = 1, limit do
		local path = FindPath(a, function(u)
			local out = {}
			for d = 1, 6 do
				local v = Neighbour(u, d)
				if v and IsPassable(v) and not used[v] then out[#out + 1] = { v, 1 } end
			end
			return out
		end, function(u) return u == b end)
		if not path then return k - 1 end
		for _, i in ipairs(path) do
			if Distance(i, a) > 4 and Distance(i, b) > 4 then used[i] = true end
		end
	end
	return limit
end

------------------------------------------------------------------------------
-- Build plans until one passes. Nothing here touches the game.
------------------------------------------------------------------------------
local function BuildPlan(layoutSetting, numAI, numCities)
	local best
	for attempt = 1, MAX_ATTEMPTS do
		P = { land = {}, relief = {}, base = {}, feature = {}, shallow = {}, lat = {}, lane = {}, attempt = attempt }
		P.layout = layoutSetting
		if P.layout == LAYOUT_RANDOM then P.layout = 1 + Rand(4) end
		if P.layout == LAYOUT_WATERWAYS and W < 56 then P.layout = LAYOUT_FRONTIER end -- a Duel map has no room for three bands
		P.waterways = P.layout == LAYOUT_WATERWAYS
		PlanWaterways()
		PlanSites(numAI)
		PlanNarrows()
		PlanStreams()
		PlanLand()
		PlanLanes()
		PlanRelief()
		PlanRivers()
		PlanTerrain()
		PlanHomes()
		local citiesOK = PlanCityStates(numCities)

		local penalty = 0
		local reach = Reachable(P.human)
		for k, m in ipairs(P.majors) do
			if k <= 2 or not P.waterways then
				if not reach[m] then penalty = penalty + 100 end
			else
				local _, size = Reachable(m)
				if size < N * 0.028 then penalty = penalty + 30 end
			end
			if P.channel[m] then penalty = penalty + 100 end
		end
		if P.waterways then
			if P.aiAxis and numCities >= 2 then
				local own, target = Reachable(P.aiAxis), false
				for _, c in ipairs(P.cities) do if own[c] then target = true end end
				if not target then penalty = penalty + 8 end
			end
			if LandRoutes(2) < 2 then penalty = penalty + 40 end
			if not WaterwaysOpen() then penalty = penalty + 100 end
			for _, i in ipairs(Ring(P.human, 1, 4)) do if P.channel[i] then penalty = penalty + 3 end end
		end
		if not P.riverPlot[P.human] then penalty = penalty + 50 end
		for _, s in ipairs(P.aiPairs) do if not P.riverPlot[s] then penalty = penalty + 5 end end
		if P.aiAxis and not P.riverPlot[P.aiAxis] then penalty = penalty + 5 end
		if not citiesOK then penalty = penalty + 40 end
		penalty = penalty + P.crowding * 3
		local room = 0
		for _, i in ipairs(Ring(P.human, 1, 5)) do if IsPassable(i) then room = room + 1 end end
		if room < 58 then penalty = penalty + (58 - room) end
		for a = 1, #P.majors do
			for b = a + 1, #P.majors do
				local d = Distance(P.majors[a], P.majors[b])
				if d < 12 then penalty = penalty + (12 - d) end
			end
		end
		P.penalty = penalty
		if best == nil or penalty < best.penalty then best = P end
		if penalty == 0 then break end
	end
	P = best
end

------------------------------------------------------------------------------
-- Stamping: everything below talks to the game
------------------------------------------------------------------------------
local function Plot(i) return Map.GetPlotByIndex(i) end

local function FeatureIndex(name)
	local row = GameInfo.Features[name]
	return row and row.Index
end

local function CanBothHave(i, feature)
	local ok = true
	Both(i, function(j) if not TerrainBuilder.CanHaveFeature(Plot(j), feature) then ok = false end end)
	return ok
end

local function SetFeature(i, feature)
	Both(i, function(j) TerrainBuilder.SetFeatureType(Plot(j), feature) end)
end

local function LeftPlots(filter)
	local out = {}
	for i = 0, N - 1 do
		if Side(i) <= 0 and filter(i) then out[#out + 1] = i end
	end
	return out
end

local function StampTerrain()
	for i = 0, N - 1 do
		local name
		if P.land[i] then
			name = "TERRAIN_" .. P.base[i]
			if P.relief[i] == 1 then name = name .. "_HILLS" elseif P.relief[i] == 2 then name = name .. "_MOUNTAIN" end
		else
			name = P.shallow[i] and "TERRAIN_COAST" or "TERRAIN_OCEAN"
		end
		TerrainBuilder.SetTerrainType(Plot(i), GameInfo.Terrains[name].Index)
	end
	AreaBuilder.Recalculate()
	TerrainBuilder.AnalyzeChokepoints()
end

-- The game draws random continents. Reuse its ids, one per side, plus one for each end if it made enough.
local function StampContinents()
	TerrainBuilder.StampContinents()
	local ids, seen = {}, {}
	for i = 0, N - 1 do
		local c = Plot(i):GetContinentType()
		if c ~= -1 and not seen[c] then seen[c] = true; ids[#ids + 1] = c end
	end
	table.sort(ids)
	if #ids < 2 then return end
	Shuffle(ids)
	for i = 0, N - 1 do
		if P.land[i] then
			local _, y = XY(i)
			local v = 2 * y / (H - 1) - 1
			local id = (Side(i) <= 0) and ids[1] or ids[2]
			if P.waterways then
				if #ids >= 3 and P.quarter[i] > 0 then id = (#ids >= 4 and v * P.north < 0) and ids[4] or ids[3] end
			elseif #ids >= 3 and P.north * v > 0.38 then id = ids[3]
			elseif #ids >= 4 and P.north * v < -0.60 then id = ids[4] end
			TerrainBuilder.SetContinentType(Plot(i), id)
		end
	end
end

local function StampRivers()
	local set = {
		E = function(p, f, id) TerrainBuilder.SetWOfRiver(p, true, f, id) end,
		SE = function(p, f, id) TerrainBuilder.SetNWOfRiver(p, true, f, id) end,
		SW = function(p, f, id) TerrainBuilder.SetNEOfRiver(p, true, f, id) end,
	}
	for k, river in ipairs(P.rivers) do
		for _, e in ipairs(river) do
			set[e[2]](Plot(e[1]), FlowDirectionTypes["FLOWDIRECTION_" .. e[3]], 2 * k - 2)
		end
		for _, e in ipairs(river) do
			local m, edge = MirrorEdge(e[1], e[2])
			-- An edge on the centre line is its own mirror and is already set.
			if m and not (m == e[1] and edge == e[2]) then
				set[edge](Plot(m), FlowDirectionTypes["FLOWDIRECTION_" .. MIRROR_FLOW[e[3]]], 2 * k - 1)
			end
		end
	end
end

-- The game picks floodplains at random. Keep only those both sides have.
local function StampFloodplains()
	TerrainBuilder.GenerateFloodplains(false, 4, 8)
	local none = -1
	for i = 0, N - 1 do
		local m = Mirror(i)
		if m and P.land[i] then
			local a, b = Plot(i):GetFeatureType(), Plot(m):GetFeatureType()
			if a ~= b or NearMajor(i, 1) then
				if a ~= none then TerrainBuilder.SetFeatureType(Plot(i), none) end
				if b ~= none then TerrainBuilder.SetFeatureType(Plot(m), none) end
			end
		end
	end
end

local function StampFeatures()
	local none = -1
	local function Empty(i) return Plot(i):GetFeatureType() == none end

	local volcano = FeatureIndex("FEATURE_VOLCANO")
	if volcano then
		local spots = Shuffle(LeftPlots(function(i)
			if not P.land[i] or P.relief[i] ~= 2 or P.base[i] == "SNOW" or NearMajor(i, 5) then return false end
			for d = 1, 6 do local v = Neighbour(i, d); if not v or not P.land[v] then return false end end
			return true
		end))
		for k = 1, math.min(1, #spots) do SetFeature(spots[k], volcano) end
	end

	for i = 0, N - 1 do
		if Side(i) <= 0 and P.feature[i] and Empty(i) then
			local f = FeatureIndex(P.feature[i])
			if f and CanBothHave(i, f) then SetFeature(i, f) end
		end
	end

	local function Scatter(name, count, spacing, filter)
		local f = FeatureIndex(name)
		if not f then return end
		local placed = {}
		for _, i in ipairs(Shuffle(LeftPlots(function(j) return filter(j) and Empty(j) end))) do
			if #placed >= count then break end
			local ok = true
			for _, q in ipairs(placed) do if Distance(i, q) < spacing then ok = false end end
			if ok and CanBothHave(i, f) then SetFeature(i, f); placed[#placed + 1] = i end
		end
	end
	local function OpenLand(i) return P.land[i] and P.relief[i] < 2 and not NearMajor(i, 2) end
	Scatter("FEATURE_OASIS", 3, 4, function(i) return OpenLand(i) and P.base[i] == "DESERT" end)
	Scatter("FEATURE_GEOTHERMAL_FISSURE", math.floor(N / 1100), 6, OpenLand)
	Scatter("FEATURE_REEF", math.floor(N / 160), 1, function(i)
		for _, b in ipairs(P.bridges) do if b == i then return false end end
		return P.shallow[i]
	end)

	local ice = FeatureIndex("FEATURE_ICE")
	for i = 0, N - 1 do
		local _, y = XY(i)
		if (y == 0 or y == H - 1) and not P.land[i] and TerrainBuilder.CanHaveFeature(Plot(i), ice) then
			TerrainBuilder.SetFeatureType(Plot(i), ice)
			TerrainBuilder.AddIce(i, -1)
		end
	end
end

-- Cliffs on some hilly coasts, never close to a start.
local function StampCliffs()
	local function Cliff(i)
		for d = 1, 6 do
			local v = Neighbour(i, d)
			if v and Plot(v):IsWater() and not Plot(v):IsLake() then
				if d == NE then TerrainBuilder.SetNEOfCliff(Plot(v), true)
				elseif d == E then TerrainBuilder.SetWOfCliff(Plot(i), true)
				elseif d == SE then TerrainBuilder.SetNWOfCliff(Plot(i), true)
				elseif d == SW then TerrainBuilder.SetNEOfCliff(Plot(i), true)
				elseif d == WEST then TerrainBuilder.SetWOfCliff(Plot(v), true)
				else TerrainBuilder.SetNWOfCliff(Plot(v), true) end
			end
		end
	end
	local function NearChannel(i) -- armies must be able to land from the waterways
		for d = 1, 6 do local v = Neighbour(i, d); if v and P.channel[v] then return true end end
		return false
	end
	for _, i in ipairs(LeftPlots(function(j) return P.land[j] and P.relief[j] == 1 and not P.riverPlot[j] and not NearMajor(j, 3) and not NearChannel(j) end)) do
		if Rand(2) == 0 then Both(i, Cliff) end
	end
end

-- Natural wonders exist once each, so they go on the centre line, equally far from both players.
local function StampWonders()
	local excluded = {}
	local config = GameConfiguration.GetValue("EXCLUDE_NATURAL_WONDERS")
	if config then for _, v in ipairs(config) do excluded[v] = true end end
	local wonders = {}
	for row in GameInfo.Features() do
		if row.NaturalWonder and row.Tiles == 1 and row.CustomPlacement == nil and not excluded[row.FeatureType] then
			wonders[#wonders + 1] = row.Index
		end
	end
	Shuffle(wonders)
	local near = {}
	for _, i in ipairs(P.cities) do for _, j in ipairs(Ring(i, 0, 2)) do near[j] = true end end
	local spots = Shuffle(LeftPlots(function(i)
		return Side(i) == 0 and P.land[i] and not P.lane[i] and not P.riverPlot[i] and not near[i] and not NearMajor(i, 4)
	end))
	P.wonders = {}
	for _, w in ipairs(wonders) do
		if #P.wonders >= 2 then break end
		for _, i in ipairs(spots) do
			local ok = Plot(i):GetFeatureType() == -1
			for _, q in ipairs(P.wonders) do if Distance(i, q) < 6 then ok = false end end
			if ok and TerrainBuilder.CanHaveFeature(Plot(i), w, false) then
				TerrainBuilder.SetFeatureType(Plot(i), w)
				-- The game expects wonders to stand on flat terrain.
				TerrainBuilder.SetTerrainType(Plot(i), GameInfo.Terrains["TERRAIN_" .. P.base[i]].Index)
				P.wonders[#P.wonders + 1] = i
				break
			end
		end
	end
end

------------------------------------------------------------------------------
-- Resources
------------------------------------------------------------------------------
local function StampResources()
	local amount = 1
	local setting = MapConfiguration.GetValue("resources")
	if setting == 1 then amount = 0.7 elseif setting == 3 then amount = 1.35 end

	local lux, seaLux, bonus, seaBonus, strategic = {}, {}, {}, {}, {}
	for row in GameInfo.Resources() do
		local r = { id = row.Hash, name = row.ResourceType, freq = row.Frequency, sea = row.SeaFrequency }
		if row.ResourceClassType == "RESOURCECLASS_LUXURY" then
			if r.freq > 0 then lux[#lux + 1] = r elseif r.sea > 0 then seaLux[#seaLux + 1] = r end
		elseif row.ResourceClassType == "RESOURCECLASS_BONUS" then
			if r.freq > 0 then bonus[#bonus + 1] = r end
			if r.sea > 0 then seaBonus[#seaBonus + 1] = r end
		elseif row.ResourceClassType == "RESOURCECLASS_STRATEGIC" then
			strategic[r.name] = r
		end
	end
	Shuffle(lux); Shuffle(seaLux)

	local taken, wonder = {}, {}
	for _, i in ipairs(P.majors) do taken[i] = true end
	for _, i in ipairs(P.cities) do taken[i] = true end
	for i = 0, N - 1 do if P.bank[i] then taken[i] = true end end
	for _, i in ipairs(P.bridges) do taken[i] = true end
	for _, i in ipairs(P.wonders) do for _, j in ipairs(Ring(i, 0, 0)) do wonder[j] = true end end
	P.placed = {}

	local function Free(i)
		return not taken[i] and not wonder[i] and Mirror(i) ~= nil and not taken[Mirror(i)]
	end
	local function Crowded(i)
		for d = 1, 6 do local v = Neighbour(i, d); if v and P.placed[v] then return true end end
		return false
	end
	local function Place(i, r)
		if not Free(i) then return false end
		local ok = true
		Both(i, function(j) if not ResourceBuilder.CanHaveResource(Plot(j), r.id) then ok = false end end)
		if not ok then return false end
		Both(i, function(j)
			ResourceBuilder.SetResourceType(Plot(j), r.id, 1)
			taken[j] = true; P.placed[j] = r.name
		end)
		return true
	end
	-- Try a ring around a site, nearest band first. Stays on the left half.
	local function PlaceNear(site, r, bands)
		for pass = 1, 2 do
			for _, band in ipairs(bands) do
				for _, i in ipairs(Shuffle(Ring(site, band[1], band[2]))) do
					if Side(i) <= 0 and (pass == 2 or not Crowded(i)) and Place(i, r) then return true end
				end
			end
		end
		return false
	end
	local function PlaceIn(list, r, spacing)
		for _, i in ipairs(list) do
			if Free(i) and not Crowded(i) then
				local ok = true
				if spacing then
					for _, j in ipairs(Ring(i, 1, spacing)) do if P.placed[j] == r.name then ok = false; break end end
				end
				if ok and Place(i, r) then return true end
			end
		end
		return false
	end

	local usedLux = {}
	local function NextLux(site, bands, copies, copyBands)
		for k, r in ipairs(lux) do
			if not usedLux[k] and PlaceNear(site, r, bands) then
				usedLux[k] = true
				for _ = 2, copies do PlaceNear(site, r, copyBands) end
				return true
			end
		end
		return false
	end

	-- Both humans: the same four luxuries and every strategic resource within reach.
	P.missing = {}
	local function Need(ok, what) if not ok then P.missing[#P.missing + 1] = what end end
	Need(NextLux(P.human, { { 2, 2 }, { 1, 3 } }, 2, { { 4, 7 } }), "first luxury")
	Need(NextLux(P.human, { { 2, 3 }, { 2, 4 } }, 2, { { 5, 8 } }), "second luxury")
	Need(NextLux(P.human, { { 5, 7 }, { 4, 9 } }, 1, {}), "third luxury")
	Need(NextLux(P.human, { { 5, 8 }, { 4, 10 } }, 1, {}), "fourth luxury")
	local WAR_PRIZES = { RESOURCE_OIL = true, RESOURCE_ALUMINUM = true, RESOURCE_URANIUM = true }
	local reachPlan = {
		{ "RESOURCE_HORSES", { { 2, 3 }, { 1, 5 } } },
		{ "RESOURCE_IRON", { { 2, 4 }, { 1, 5 } } },
		{ "RESOURCE_NITER", { { 4, 7 }, { 3, 10 } } },
		{ "RESOURCE_COAL", { { 4, 8 }, { 3, 11 } } },
		{ "RESOURCE_OIL", { { 4, 9 }, { 3, 12 }, { 3, 16 } } },
		{ "RESOURCE_ALUMINUM", { { 4, 9 }, { 3, 12 } } },
		{ "RESOURCE_URANIUM", { { 5, 11 }, { 3, 14 } } },
	}
	for _, s in ipairs(reachPlan) do
		if strategic[s[1]] and not (P.waterways and WAR_PRIZES[s[1]]) then Need(PlaceNear(P.human, strategic[s[1]], s[2]), s[1]) end
	end
	Shuffle(bonus)
	for _ = 1, 3 do
		for _, r in ipairs(bonus) do
			if PlaceNear(P.human, r, { { 1, 3 } }) then break end
		end
		Shuffle(bonus)
	end

	-- Computer players: one luxury plus horses and iron.
	local ai = {}
	for _, s in ipairs(P.aiPairs) do ai[#ai + 1] = s end
	if P.aiAxis then ai[#ai + 1] = P.aiAxis end
	for _, s in ipairs(ai) do
		NextLux(s, { { 2, 4 }, { 1, 5 } }, 2, { { 3, 7 } })
		PlaceNear(s, strategic.RESOURCE_HORSES, { { 2, 5 } })
		PlaceNear(s, strategic.RESOURCE_IRON, { { 2, 5 } })
	end

	-- The border: luxuries neither player has at home, and a second helping of late strategics.
	local belt = LeftPlots(function(i)
		return P.land[i] and P.relief[i] < 2 and math.abs(Side(i)) <= W * 0.2 and Distance(i, P.human) >= 7
	end)
	local outer = LeftPlots(function(i) return P.waterways and P.land[i] and P.relief[i] < 2 and P.quarter[i] > 0 end)
	local placedTypes = 0
	for k, r in ipairs(lux) do
		if placedTypes >= 3 then break end
		if not usedLux[k] then
			Shuffle(belt)
			if PlaceIn(belt, r) then
				PlaceIn(belt, r)
				usedLux[k] = true; placedTypes = placedTypes + 1
			end
		end
	end
	for _, name in ipairs({ "RESOURCE_NITER", "RESOURCE_OIL", "RESOURCE_ALUMINUM", "RESOURCE_URANIUM" }) do
		if strategic[name] then
			Shuffle(belt)
			if P.waterways then
				-- One each at the front, beside the capital's reach, and one across the water.
				local front, across = {}, {}
				for _, i in ipairs(belt) do if P.quarter[i] < 0 then front[#front + 1] = i end end
				for _, i in ipairs(outer) do across[#across + 1] = i end
				Shuffle(across)
				Need(PlaceIn(front, strategic[name], 1) or PlaceNear(P.human, strategic[name], { { 7, 13 }, { 4, 16 } }), name)
				PlaceIn(across, strategic[name], 4)
			else
				PlaceIn(belt, strategic[name], 4)
			end
		end
	end

	-- The rest of the land.
	local open = LeftPlots(function(i) return P.land[i] and P.relief[i] < 2 end)
	for _ = 1, math.floor(#open / 260 * amount + 0.5) do
		for _, name in ipairs({ "RESOURCE_HORSES", "RESOURCE_IRON", "RESOURCE_NITER", "RESOURCE_COAL", "RESOURCE_OIL", "RESOURCE_ALUMINUM", "RESOURCE_URANIUM" }) do
			if strategic[name] and not (P.waterways and WAR_PRIZES[name]) then Shuffle(open); PlaceIn(open, strategic[name], 6) end
		end
	end
	local bag = {}
	for _, r in ipairs(bonus) do for _ = 1, r.freq do bag[#bag + 1] = r end end
	for _ = 1, math.floor(#open / 15 * amount) do
		Shuffle(open)
		PlaceIn(open, bag[Rand(#bag) + 1], 2)
	end

	-- The sea.
	local sea = LeftPlots(function(i) return P.shallow[i] end)
	for k = 1, math.min(2, #seaLux) do
		for _ = 1, 2 do Shuffle(sea); PlaceIn(sea, seaLux[k]) end
	end
	local seaBag = {}
	for _, r in ipairs(seaBonus) do for _ = 1, r.sea do seaBag[#seaBag + 1] = r end end
	for _ = 1, math.floor(#sea / 15 * amount) do
		if #seaBag > 0 then Shuffle(sea); PlaceIn(sea, seaBag[Rand(#seaBag) + 1], 1) end
	end
end

------------------------------------------------------------------------------
-- Coastal lowlands and villages
------------------------------------------------------------------------------
local function StampLowlands()
	if TerrainBuilder.AddCoastalLowland == nil then return end
	local list = Shuffle(LeftPlots(function(i)
		return P.land[i] and P.relief[i] == 0 and Plot(i):IsCoastalLand() and Mirror(i) ~= nil and not Plot(i):IsNaturalWonder()
			and Distance(i, P.human) > 1
	end))
	local count = math.floor(#list * 0.35)
	for k = 1, count do
		local level = math.floor((k - 1) * 3 / count) -- 0 floods first, 2 last
		Both(list[k], function(j) TerrainBuilder.AddCoastalLowland(j, level) end)
	end
end

local function StampVillages()
	if GameConfiguration.GetValue("GAME_NO_GOODY_HUTS") == true then return end
	for row in GameInfo.Improvements() do
		if row.Goody and row.TilesPerGoody ~= nil then
			local placed = {}
			local spots = Shuffle(LeftPlots(function(i)
				if not P.land[i] or P.relief[i] == 2 or P.placed[i] or NearMajor(i, 4) then return false end
				for _, c in ipairs(P.cities) do if Distance(i, c) < 3 then return false end end
				return true
			end))
			local wanted = math.floor(#spots * 2 / row.TilesPerGoody + 1)
			for _, i in ipairs(spots) do
				if #placed * 2 >= wanted then break end
				local ok = true
				Both(i, function(j)
					if not ImprovementBuilder.CanHaveImprovement(Plot(j), row.Index, -1) then ok = false end
				end)
				for _, q in ipairs(placed) do if Distance(i, q) < 5 then ok = false end end
				local m = Mirror(i)
				if m ~= i and Distance(i, m) < 4 then ok = false end
				if ok then
					Both(i, function(j) ImprovementBuilder.SetImprovementType(Plot(j), row.Index, -1) end)
					placed[#placed + 1] = i
				end
			end
		end
	end
end

------------------------------------------------------------------------------
-- Players
------------------------------------------------------------------------------
local function ReadPlayers()
	local humans, others, spectators = {}, {}, {}
	local ids = PlayerManager.GetAliveMajorIDs()
	for _, id in ipairs(ids) do
		local config = PlayerConfigurations[id]
		if config:GetLeaderTypeName() == "LEADER_SPECTATOR" then spectators[#spectators + 1] = id
		elseif config:IsHuman() then humans[#humans + 1] = id
		else others[#others + 1] = id end
	end
	-- The rivals are the first two humans. In a solo test the first computer player fills in.
	while #humans < 2 and #others > 0 do humans[#humans + 1] = table.remove(others, 1) end
	while #humans > 2 do table.insert(others, 1, table.remove(humans)) end

	-- Sort city-states by kind, so that a mirrored pair is the same kind where possible.
	local minors = {}
	for _, id in ipairs(PlayerManager.GetAliveMinorIDs()) do
		local leader = GameInfo.Leaders[PlayerConfigurations[id]:GetLeaderTypeName()]
		minors[#minors + 1] = { id = id, kind = (leader and leader.InheritFrom) or "" }
	end
	table.sort(minors, function(a, b)
		if a.kind ~= b.kind then return a.kind < b.kind end
		return a.id < b.id
	end)
	local pairsFirst, singles, k = {}, {}, 1
	while k <= #minors do
		if minors[k + 1] and minors[k + 1].kind == minors[k].kind then
			pairsFirst[#pairsFirst + 1] = minors[k].id; pairsFirst[#pairsFirst + 1] = minors[k + 1].id
			k = k + 2
		else
			singles[#singles + 1] = minors[k].id
			k = k + 1
		end
	end
	for _, id in ipairs(singles) do pairsFirst[#pairsFirst + 1] = id end
	return humans, others, spectators, pairsFirst
end

local function StampPlayers(humans, others, spectators, minors)
	local function Start(id, i) Players[id]:SetStartingPlot(Plot(i)) end
	local sites = { P.human, Mirror(P.human) }
	Shuffle(sites) -- which human gets which side
	for k, id in ipairs(humans) do Start(id, sites[k]) end

	local free = {}
	for k = 3, #P.majors do free[#free + 1] = P.majors[k] end
	Shuffle(others)
	for k, id in ipairs(others) do
		if free[k] then Start(id, free[k]) end
	end
	-- More computer players than planned spots: furthest open plot from everyone.
	local used = {}
	for _, s in ipairs(P.majors) do used[#used + 1] = s end
	for _, s in ipairs(P.cities) do used[#used + 1] = s end
	local reach = Reachable(P.human)
	local function Furthest()
		local bestPlot, bestD = nil, -1
		for i = 0, N - 1 do
			if reach[i] and not P.placed[i] and not Plot(i):IsNaturalWonder() then
				local near = 999
				for _, s in ipairs(used) do near = math.min(near, Distance(i, s)) end
				if near > bestD then bestPlot, bestD = i, near end
			end
		end
		used[#used + 1] = bestPlot
		return bestPlot
	end
	for k = #free + 1, #others do Start(others[k], Furthest()) end

	-- P.cities holds mirrored pairs, plus one on the centre line for an odd count.
	local spots = {}
	for _, s in ipairs(P.cities) do if s ~= P.axisCity then spots[#spots + 1] = s end end
	if P.axisCity then spots[#spots + 1] = P.axisCity end
	for k, id in ipairs(minors) do Start(id, spots[k] or Furthest()) end
	for k, id in ipairs(spectators) do Start(id, k) end
end

------------------------------------------------------------------------------
-- Final check, written to the log
------------------------------------------------------------------------------
local function Audit()
	local bad = 0
	for i = 0, N - 1 do
		local m = Mirror(i)
		if m and m > i then
			local a, b = Plot(i), Plot(m)
			if a:GetTerrainType() ~= b:GetTerrainType() or a:GetFeatureType() ~= b:GetFeatureType()
				or a:GetResourceType() ~= b:GetResourceType() then
				bad = bad + 1
				if bad <= 10 then print("RIVALS mirror mismatch at plots", i, m) end
			end
		end
	end
	print("RIVALS audit: layout", P.layout, "attempt", P.attempt, "penalty", P.penalty,
		"mirror mismatches", bad, "missing resources", table.concat(P.missing, ", "))
end

------------------------------------------------------------------------------
-- Entry points called by the game
------------------------------------------------------------------------------
function GetMapInitData(MapSize)
	local width, height = 74, 46
	for row in GameInfo.Maps() do
		if MapSize == row.Hash then width, height = row.GridWidth, row.GridHeight end
	end
	return { Width = width, Height = height, WrapX = false }
end

function GenerateMap()
	print("RIVALS: generating map")
	W, H = Map.GetGridSize()
	N = W * H
	local humans, others, spectators, minors = ReadPlayers()
	BuildPlan(MapConfiguration.GetValue("RivalsLayout") or LAYOUT_WATERWAYS, #others, #minors)

	StampTerrain()
	StampContinents()
	StampRivers()
	StampFloodplains()
	StampFeatures()
	StampCliffs()
	StampWonders()
	AreaBuilder.Recalculate()
	StampResources()
	StampLowlands()
	StampVillages()
	StampPlayers(humans, others, spectators, minors)

	AreaBuilder.Recalculate()
	TerrainBuilder.AnalyzeChokepoints()
	Audit()
	RIVALS_PLAN = P -- lets the offline tests look inside
end
