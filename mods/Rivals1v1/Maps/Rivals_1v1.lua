------------------------------------------------------------------------------
-- Rivals: a procedural Civilization VI map for two human opponents.
--
-- Every game rolls a new skeleton: the direction the front runs, the course of
-- two waterways, the starts, rivers, lakes and passes. The two sides are not
-- copies of each other. Fairness is built in and then measured:
--   * land, hills, mountains, climate and resources are dealt out in equal
--     amounts to each human's side, at matching distances, in different places;
--   * MeasureFairness checks the result against fixed limits, and a map that
--     misses one is thrown away and rolled again.
--
-- Rules that keep online games in sync (do not break these):
--   * All randomness comes from TerrainBuilder.GetRandomNumber.
--   * Every table.sort has a total order (ties are broken by plot index).
--   * No pairs() loop decides anything about the map.
--   * No sin/cos/exp/pow. Only + - * / and math.floor.
------------------------------------------------------------------------------
include "MapEnums"
include "MapUtilities"

local LAYOUT_RANDOM, LAYOUT_EAST_WEST, LAYOUT_DIAGONAL, LAYOUT_NORTH_SOUTH = 0, 1, 2, 3
local MAX_ATTEMPTS = 250 -- all but the last 15 stop at the first problem, which is quick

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

local function Jitter(range) return (Rand(2001) - 1000) / 1000 * range end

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

------------------------------------------------------------------------------
-- Noise and selection
------------------------------------------------------------------------------
local function NewNoise(cell)
	local gw = math.floor(W / cell) + 3
	local gh = math.floor(H / cell) + 3
	local g = {}
	for k = 0, gw * gh - 1 do g[k] = Rand(1001) / 1000 end
	return function(i)
		local x, y = XY(i)
		local fx, fy = (x + (y % 2) / 2) / cell, y / cell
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

-- The plots with the highest score.
local function TopPlots(list, score, count)
	local rows = {}
	for _, i in ipairs(list) do rows[#rows + 1] = { i = i, s = score(i) } end
	table.sort(rows, function(a, b)
		if a.s ~= b.s then return a.s > b.s end
		return a.i < b.i
	end)
	local out = {}
	for k = 1, math.min(#rows, count) do out[k] = rows[k].i end
	return out
end

-- The same share of plots from every group, and the same number for both humans: each human's side of the front, and
-- each human's side of the land across the water. Keeps the sides equal in amount.
local function TopShare(list, score, share)
	local groups, out = { {}, {}, {}, {} }, {}
	for _, i in ipairs(list) do local g = groups[P.group[i]]; g[#g + 1] = i end
	for k = 1, 4 do
		local twin = (k % 2 == 1) and k + 1 or k - 1
		local count = math.floor((#groups[k] + #groups[twin]) / 2 * share + 0.5)
		for _, i in ipairs(TopPlots(groups[k], score, count)) do out[#out + 1] = i end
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

-- Walking distance from a plot to every plot it can reach.
local function WalkFrom(start)
	local dist, queue, head = { [start] = 0 }, { start }, 1
	while head <= #queue do
		local u = queue[head]; head = head + 1
		for d = 1, 6 do
			local v = Neighbour(u, d)
			if v and dist[v] == nil and IsPassable(v) then dist[v] = dist[u] + 1; queue[#queue + 1] = v end
		end
	end
	return dist
end

local function NearMajor(i, r)
	for _, s in ipairs(P.majors) do
		if Distance(i, s) <= r then return true end
	end
	return false
end

------------------------------------------------------------------------------
-- Plan step 1: the skeleton
--
-- P.ax, P.ay is the direction from one human to the other. Everything is laid
-- out in two coordinates: t runs along that direction, s across it, both in
-- tiles from the middle of the front. The two waterways follow t, one on each
-- side, so both humans share the band between them and can fight by land from
-- turn 1. One waterway swings outwards to leave room for a computer player on
-- the humans' landmass, equally far from both.
------------------------------------------------------------------------------
local DIRECTIONS = {
	[LAYOUT_EAST_WEST] = { { 1, 0 }, { 0.96, 0.28 }, { 0.96, -0.28 } },
	[LAYOUT_DIAGONAL] = { { 0.8, 0.6 }, { 0.8, -0.6 }, { 0.64, 0.768 }, { 0.64, -0.768 } },
	[LAYOUT_NORTH_SOUTH] = { { 0, 1 }, { 0.28, 0.96 }, { 0.28, -0.96 } },
}

local function ToTS(i)
	local x, y = XY(i)
	local px = x + (y % 2) / 2 - W / 2 + 0.25 - P.cx
	local py = (y - (H - 1) / 2) * 0.866 - P.cy
	return px * P.ax + py * P.ay, -px * P.ay + py * P.ax
end

-- The plot nearest to a (t, s) position, kept away from the map edge.
local function AtTS(t, s, margin)
	local px = t * P.ax - s * P.ay + P.cx
	local py = t * P.ay + s * P.ax + P.cy
	local y = Clamp(math.floor(py / 0.866 + (H - 1) / 2 + 0.5), margin, H - 1 - margin)
	local x = Clamp(math.floor(px + W / 2 - 0.25 - (y % 2) / 2 + 0.5), margin, W - 1 - margin)
	return y * W + x
end

local function PlanSkeleton(layout, numAI)
	P.waterways = W >= 56 -- a Duel map has no room for them
	P.layout = layout
	if layout == LAYOUT_RANDOM or DIRECTIONS[layout] == nil then P.layout = 1 + Rand(3) end
	local dir = DIRECTIONS[P.layout][1 + Rand(#DIRECTIONS[P.layout])]
	P.ax, P.ay = dir[1], dir[2]
	local scale = math.min(W / 74, H / 46)
	P.lobe = (Rand(2) == 0) and -1 or 1 -- the side the computer player on the shared landmass is on
	local tall = P.layout == LAYOUT_NORTH_SOUTH
	local flat = P.layout == LAYOUT_EAST_WEST

	-- The middle of the front moves around the map.
	local roomS = (flat and 0.6 or (tall and 6 or 3)) * scale
	local shiftS = Jitter(roomS) - P.lobe * (flat and 2.4 or 1.5) * scale
	local shiftT = Jitter((tall and 0.7 or 2.0) * scale)
	P.cx = shiftT * P.ax - shiftS * P.ay
	P.cy = shiftT * P.ay + shiftS * P.ax

	-- The waterways: base distance, bends, and the swing around the computer player.
	P.course = {}
	for _, k in ipairs({ -1, 1 }) do
		local base = (7.4 + Rand(1001) / 1000 * (flat and 0.9 or 2.4) + (tall and 1.9 or 1.5)) * scale
		local knots = {}
		for n = 0, 20 do knots[n] = Jitter(1.5 * scale) end
		local swing = (k == P.lobe) and ((flat and 5.0 or 6.0) + Rand(1501) / 1000) * scale or 0
		local reach = (10 + Rand(3001) / 1000) * scale
		P.course[k] = {
			width = Clamp(scale, 0.8, 1.15) * (1.45 + Rand(601) / 1000),
			at = function(t)
				local n = t / 7 + 10
				n = Clamp(n, 0, 19.99)
				local a = math.floor(n)
				local f = n - a
				f = f * f * (3 - 2 * f)
				local q = Clamp(1 - (t / reach) * (t / reach), 0, 1)
				return k * (base + knots[a] * (1 - f) + knots[a + 1] * f + swing * q * q * (3 - 2 * q))
			end,
		}
	end

	-- The humans, then the computer player between them.
	local gap = Clamp(0.405 * (W - 1), 20, 34) * (0.95 + Rand(101) / 1000)
	if tall then gap = math.min(gap, 0.70 * H * 0.866) end
	P.gap = gap
	local side = 2.2 * scale
	local function ToWater(t, s) return math.min(math.abs(P.course[1].at(t) - s), math.abs(P.course[-1].at(t) - s)) end
	local function WaterNear(i)
		local n = 0
		for _, j in ipairs(Ring(i, 4, 6)) do if ToWater(ToTS(j)) <= P.course[1].width then n = n + 1 end end
		return n
	end
	local sa, sb, bestGap = Jitter(side), 0, 999
	for _ = 1, 24 do -- of these places for the second start, the one as far from the water as the first
		local s = Jitter(side)
		local off = math.abs(ToWater(-gap / 2, sa) - ToWater(gap / 2, s)) * 3
			+ math.abs(WaterNear(AtTS(-gap / 2, sa, 5)) - WaterNear(AtTS(gap / 2, s, 5)))
		if off < bestGap then sb, bestGap = s, off end
	end
	local a = AtTS(-gap / 2, sa, 5)
	local b = AtTS(gap / 2, sb, 5)
	P.humans = { a, b }
	P.majors = { a, b }
	P.landAI = nil
	if numAI > 0 then
		local spot = AtTS(0, P.lobe * (9.0 + Jitter(0.6)) * scale, 5)
		local best, bestScore
		for _, i in ipairs(Ring(spot, 0, 4)) do
			local x, y = XY(i)
			local score = math.abs(Distance(i, a) - Distance(i, b)) * 10 + Distance(i, spot)
			if y >= 5 and y <= H - 6 and x >= 5 and x <= W - 6 and (best == nil or score < bestScore) then best, bestScore = i, score end
		end
		P.landAI = best
		P.majors[3] = best
	end

	-- P.zone: 0 between the waterways, -1 or 1 beyond one of them.
	-- P.group: 1 and 2 are the humans' halves of the middle, 3 and 4 their halves of the rest.
	P.channel, P.zone, P.group, P.near = {}, {}, {}, {}
	for i = 0, N - 1 do
		local t, s = ToTS(i)
		P.zone[i] = 0
		if P.waterways then
			for _, k in ipairs({ -1, 1 }) do
				local c = P.course[k]
				local m = math.abs(c.at(t + 1) - c.at(t - 1)) / 2
				local stretch = math.max(1, m) * 0.96 + math.min(1, m) * 0.4 -- close to sqrt(1 + m * m)
				local off = (s - c.at(t)) * k
				if off > 0 then P.zone[i] = k end
				if math.abs(off) <= c.width * math.max(1, stretch) then P.channel[i] = k end
			end
		end
		local da, db = Distance(i, a), Distance(i, b)
		local mine = (da < db or (da == db and t < 0)) and 1 or 2
		P.near[i] = math.min(da, db)
		P.group[i] = mine + (P.zone[i] ~= 0 and 2 or 0)
	end
end

-- One-tile narrows, on each waterway near each human. Ships still pass. Both
-- banks are flat and in line, so a bridge can stand there.
local AXES = { { E, WEST, 1, 0 }, { NE, SW, 0.5, 0.866 }, { NW, SE, -0.5, 0.866 } }
local function PlanNarrows()
	P.bridges, P.bank = {}, {}
	if not P.waterways then return end
	for _, k in ipairs({ -1, 1 }) do
		for _, sign in ipairs({ -1, 1 }) do
			local made = {}
			for try = 1, 6 do -- two spots, with three chances each
				local n = (try - 1) % 2 + 1
				local t = sign * P.gap / 2 * (n == 1 and 0.72 + Rand(301) / 1000 or 1.45 + Rand(301) / 1000)
				local c = AtTS(t, P.course[k].at(t), 0)
				local x, y = XY(c)
				local clear = x >= 6 and x <= W - 7 and y >= 5 and y <= H - 6 and not NearMajor(c, 6)
				for _, q in ipairs(P.bridges) do if Distance(c, q) < 7 then clear = false end end
				if clear and not made[n] then
					made[n] = true
					-- The hex direction closest to the way the channel runs here.
					local m = (P.course[k].at(t + 1) - P.course[k].at(t - 1)) / 2
					local dx, dy = P.ax - m * P.ay, P.ay + m * P.ax
					local axis, bestDot = AXES[1], -1
					for _, a in ipairs(AXES) do
						local dot = math.abs(dx * a[3] + dy * a[4])
						if dot > bestDot then axis, bestDot = a, dot end
					end
					for _, i in ipairs(Ring(c, 0, 2)) do P.channel[i] = nil; P.bank[i] = true end
					for d = 1, 2 do
						local u = c
						for _ = 0, 3 do
							P.channel[u] = k; P.bank[u] = nil
							u = Neighbour(u, axis[d])
						end
					end
					P.bridges[#P.bridges + 1] = c
				end
			end
		end
	end
end

-- Smaller rivers that ships can sail. The shared landmass has four thin ones that end in a tiny
-- lake. They run lengthwise, along the line between the humans, so armies march beside them:
-- each human has one that leaves the waterway and runs towards the front, and one that comes in
-- from the end of the landmass behind the capital. Where that end is too close, the second one
-- leaves the other waterway instead, and runs towards the computer player.
-- Beyond the waterways, wider ones run to the ocean.
local function PlanStreams()
	P.stream, P.lakes, P.inlets, P.inlet = {}, 0, {}, {}
	if not P.waterways then return end
	local rough, wide, bend = NewNoise(4), NewNoise(3), NewNoise(2.5)
	local winding = P.layout == LAYOUT_NORTH_SOUTH and 8 or 14
	local function Water(i)
		if i and not P.bank[i] and not NearMajor(i, 3) and not P.channel[i] then P.channel[i] = 9; P.stream[i] = true end
	end
	local function Lake(center, r)
		P.lakes = P.lakes + 1
		for _, i in ipairs(Ring(center, 0, r)) do
			if Distance(i, center) < r or Rand(3) > 0 then Water(i) end
		end
	end
	local cost = {}
	local function Cost(v)
		if cost[v] == nil then
			cost[v] = 2 + rough(v) * 9 + (NearMajor(v, 4) and 80 or 0) + (P.bank[v] and 80 or 0)
		end
		return cost[v]
	end
	local function River(from, to, share)
		local reach = Distance(from, to) + 3
		local path = FindPath(from, function(u)
			local out = {}
			for d = 1, 6 do
				local v = Neighbour(u, d)
				if v and Distance(v, to) <= reach and Distance(v, from) <= reach then out[#out + 1] = { v, Cost(v) } end
			end
			return out
		end, function(u) return u == to end)
		if not path then return end
		for _, i in ipairs(path) do
			Water(i); Water(Neighbour(i, E))
			if P.layout ~= LAYOUT_EAST_WEST then Water(Neighbour(i, NE)) end
			if wide(i) > 0.5 then Water(Neighbour(i, WEST)) end
		end
		Lake(path[1 + math.floor((#path - 1) * share + 0.5)], 2)
	end
	-- One tile wide, with a short stretch of two where ships can pass each other.
	local function Inland(from, to, owner, pair, coast, bank)
		-- A river from a waterway stays on the shared landmass and never cuts into the far shore.
		local function Beyond(v)
			if not bank then return 0 end
			local t, s = ToTS(v)
			return (s - P.course[bank].at(t)) * bank > 1 and 80 or 0
		end
		local reach = Distance(from, to) + 3
		local path = FindPath(from, function(u)
			local out = {}
			for d = 1, 6 do
				local v = Neighbour(u, d)
				if v and Distance(v, to) <= reach and Distance(v, from) <= reach then out[#out + 1] = { v, Cost(v) + bend(v) * winding + Beyond(v) } end
			end
			return out
		end, function(u) return u == to end)
		if not path or W < 70 then return end -- maps below Small have no room for these
		local river = { owner = owner, pair = pair, tiles = {}, path = {}, lake = to, length = 0 }
		local function Dig(i)
			if i and not P.channel[i] then
				Water(i)
				if coast and math.abs(ToTS(i)) > coast then Water(i); return false end -- the open sea, or close to it
				if P.channel[i] then river.tiles[#river.tiles + 1] = i; P.inlet[i] = #P.inlets + 1; return true end
			end
			return false
		end
		for _, i in ipairs(path) do if Dig(i) then river.path[#river.path + 1] = i end end
		local broad = #river.path - 3 - Rand(2)
		local side = 1 + Rand(6)
		for n = broad, broad + 1 do if river.path[n] then Dig(Neighbour(river.path[n], side)) end end
		P.lakes = P.lakes + 1
		local turn = Rand(6)
		for d = 1, 2 do Dig(Neighbour(to, (turn + d) % 6 + 1)) end
		P.inlets[#P.inlets + 1] = river
	end
	local size, runs = 9 + Rand(3), 10 + Rand(2) - (P.layout == LAYOUT_NORTH_SOUTH and 2 or 0)
	local lean = (Rand(2) == 0) and -1 or 1
	local ends, back = {}, 99 -- back: how far behind the capital the rivers can start
	for k, sign in ipairs({ -1, 1 }) do
		local ht, hs = ToTS(P.humans[k])
		local s, edge = hs + lean * (1 + Rand(3)), 0
		for n = 1, 60 do
			local x, y = XY(AtTS(sign * n, s, 0))
			if x <= 2 or y <= 2 or x >= W - 4 or y >= H - 3 then edge = n; break end
		end
		ends[k] = { s = s, edge = edge, home = math.abs(ht) }
		back = math.min(back, edge - 2.5 - math.abs(ht))
	end
	size = math.min(size, back - 4.5)
	-- From a waterway, slanting towards the front.
	local function FromWaterway(bank, k, sign, start, depth, pair, runs)
		local t = sign * P.gap / 2 * start
		local ahead = t - sign * runs
		local inner = P.course[bank].at(ahead) - bank * (P.course[bank].width + depth)
		-- Where the waterway swings out around the computer player, the river simply runs straight on.
		if bank == P.lobe then inner = P.course[bank].at(t) - bank * (P.course[bank].width + 1.6) end
		Inland(AtTS(t, P.course[bank].at(t), 1), AtTS(ahead, inner, 4), k, pair, nil, bank)
	end
	local one, two = (P.layout == LAYOUT_NORTH_SOUTH and 1.05 or 1.17) + Rand(101) / 1000, 0.90 + Rand(81) / 1000
	for k, sign in ipairs({ -1, 1 }) do
		if size >= 5 then
			local e = ends[k]
			Inland(AtTS(sign * e.edge, e.s, 0), AtTS(sign * (e.home + back - size), e.s + Jitter(1), 3), k, 1, e.home + back)
		else FromWaterway(P.lobe, k, sign, two, 3.4, 1, runs - 3) end
	end
	for k, sign in ipairs({ -1, 1 }) do FromWaterway(-P.lobe, k, sign, one, 3.6, 2, runs) end
	-- Beyond them.
	for _, k in ipairs({ -1, 1 }) do
		local spots = {}
		if Rand(3) == 0 then spots[1] = Jitter(4)
		else
			for _, sign in ipairs({ -1, 1 }) do spots[#spots + 1] = sign * P.gap / 2 * (1.00 + Rand(601) / 1000) end
		end
		for _, t in ipairs(spots) do
			local from = AtTS(t, P.course[k].at(t), 1)
			local to, s = from, P.course[k].at(t)
			for _ = 1, 60 do
				s = s + k
				to = AtTS(t, s, 1)
				local x, y = XY(to)
				if x <= 1 or y <= 1 or x >= W - 2 or y >= H - 2 then break end
			end
			if Distance(from, to) >= 5 then River(from, to, 0.35 + Rand(301) / 1000) end
		end
	end
end

-- True if ships can sail from a waterway into the lake at the end of every inland river.
local function RiversOpen()
	if not P.waterways then return true end
	if #P.inlets ~= (W < 70 and 0 or 4) then return false end
	for _, river in ipairs(P.inlets) do
		-- The part with land on both sides is what counts as its length.
		river.length = 0
		for _, i in ipairs(river.path) do
			local dry = 0
			for d = 1, 6 do local v = Neighbour(i, d); if v and P.land[v] then dry = dry + 1 end end
			if dry >= 3 then river.length = river.length + 1 end
		end
		if river.length < 3 then return false end
		local seen, queue, head, open = { [river.lake] = true }, { river.lake }, 1, false
		if P.land[river.lake] or not P.channel[river.lake] then return false end
		while head <= #queue and not open do
			local u = queue[head]; head = head + 1
			for d = 1, 6 do
				local v = Neighbour(u, d)
				if v and not P.land[v] and not seen[v] then
					local x, y = XY(v)
					if (P.channel[v] and P.channel[v] ~= 9) or x <= 1 or y <= 1 or x >= W - 3 or y >= H - 2 then open = true end
					seen[v] = true; queue[#queue + 1] = v
				end
			end
		end
		if not open then return false end
	end
	return true
end

-- True if ships can sail each waterway from one edge of the map to the other.
local function WaterwaysOpen()
	if not P.waterways then return true end
	for _, k in ipairs({ -1, 1 }) do
		local seen, queue, head, open = {}, {}, 1, false
		local function Edge(i)
			local x, y = XY(i)
			return x <= 1 or y <= 1 or x >= W - 3 or y >= H - 2
		end
		for i = 0, N - 1 do
			if P.channel[i] == k and not P.land[i] and Edge(i) and ToTS(i) < 0 then seen[i] = true; queue[#queue + 1] = i end
		end
		while head <= #queue do
			local u = queue[head]; head = head + 1
			if Edge(u) and ToTS(u) > P.gap / 2 then open = true; break end
			for d = 1, 6 do
				local v = Neighbour(u, d)
				if v and P.channel[v] == k and not P.land[v] and not seen[v] then seen[v] = true; queue[#queue + 1] = v end
			end
		end
		if not open then return false end
	end
	return true
end

------------------------------------------------------------------------------
-- Plan step 2: land and sea. Both humans get the same number of land plots,
-- on the shared landmass and across the water.
------------------------------------------------------------------------------
local function PlanLand()
	local noise = NewFractal(9)
	local pool = { {}, {}, {}, {} }
	for i = 0, N - 1 do
		local x, y = XY(i)
		P.land[i] = false
		if not P.channel[i] and x >= 2 and x <= W - 4 and y >= 2 and y <= H - 3 then
			local g = pool[P.group[i]]; g[#g + 1] = i
		end
	end
	local function Score(i)
		local x, y = XY(i)
		local u = (2 * x + (y % 2)) / (W - 1) - 1
		local v = 2 * y / (H - 1) - 1
		local u4, v4 = u * u * u * u, v * v * v * v
		local s = 1.0 - 0.95 * u4 - 0.95 * v4 + (noise(i) - 0.5) * 1.5
		for _, m in ipairs(P.majors) do -- room to settle around every start
			local d = Distance(i, m)
			if d <= 5 then s = s + (6 - d) * 0.35 end
		end
		if P.waterways and P.near[i] <= 6 then s = s + 0.6 end
		if P.waterways and P.zone[i] == 0 then -- dry banks, so that the inland rivers stay narrow
			for d = 1, 6 do local v = Neighbour(i, d); if v and P.inlet[v] then s = s + 1.5; break end end
		end
		return s
	end
	local shared = math.floor(math.min(#pool[1], #pool[2]) * (P.waterways and 0.93 or 0.80))
	local rest = math.floor(math.min(math.min(#pool[3], #pool[4]) * 0.88, N * 0.28 - shared))
	for k = 1, 4 do
		local fixed, count = {}, (k <= 2) and shared or rest
		for _, i in ipairs(pool[k]) do
			local near = false
			for _, m in ipairs(P.majors) do if Distance(i, m) <= 2 then near = true end end
			if near or P.bank[i] then fixed[i] = true end
		end
		local function Placed(i) return fixed[i] and 99 or Score(i) end
		for _, i in ipairs(TopPlots(pool[k], Placed, count)) do P.land[i] = true end
	end
end

------------------------------------------------------------------------------
-- Plan step 3: the combat centre. A mountain range crosses the front from the
-- shore to the computer player's land, with three different ways through:
--   open    six or seven tiles of flat, dry ground (five where the land is narrow)
--   narrow  one tile, with hills and woods on both sides to defend
--   shore   three or four tiles beside the waterway, in reach of ships
-- The open one lies well away from the computer player and has nothing worth
-- settling for, so that its borders are unlikely to close it.
------------------------------------------------------------------------------
local PASSES = { "open", "narrow", "shore" }

-- 1 on the front line, 0 near the capitals, on the computer player's land and across the water.
local function Centre(i)
	if P.zone[i] ~= 0 or P.channel[i] then return 0 end
	if P.landAI and Distance(i, P.landAI) <= 4 then return 0 end
	return Clamp(1.4 - math.abs(ToTS(i)) / (P.gap * 0.24), 0, 1)
end

local function PlanFront()
	P.wall, P.quiet, P.passOf = {}, {}, {}
	if not P.waterways then return true end
	local line = Jitter(1)
	local from = AtTS(line, P.course[-P.lobe].at(line), 2)
	if not P.channel[from] then return false end
	local weight = {}
	local path = FindPath(from, function(u)
		local out = {}
		for d = 1, 6 do
			local v = Neighbour(u, d)
			if v and P.zone[v] ~= -P.lobe then
				if weight[v] == nil then weight[v] = 3 + Rand(4) + math.abs(Distance(v, P.humans[1]) - Distance(v, P.humans[2])) * 2 end
				out[#out + 1] = { v, weight[v] }
			end
		end
		return out
	end, function(u)
		if P.landAI then return Distance(u, P.landAI) <= 3 end
		return P.channel[u] == P.lobe
	end)
	if not path then return false end
	local chain = {}
	for _, i in ipairs(path) do
		if not P.channel[i] then chain[#chain + 1] = i elseif #chain > 0 and P.channel[i] ~= P.lobe then return false end
	end
	local open = Clamp(#chain - 9, 5, 7)
	local shore = (#chain >= 17) and 4 or 3
	local rock = #chain - open - shore - 1
	if rock < 5 then return false end
	-- Three stretches of mountain between and beside the ways through.
	local stretch = { 2, 2, 1 }
	for _ = 1, rock - 5 do local k = 1 + Rand(3); stretch[k] = stretch[k] + 1 end
	local order = { { "shore", shore }, { nil, stretch[1] }, { "open", open }, { nil, stretch[2] }, { "narrow", 1 }, { nil, stretch[3] } }
	-- Either order, as long as the open pass stays clear of the computer player's borders.
	local last = chain[#chain - stretch[3]]
	if Rand(2) == 0 or (P.landAI and Distance(last, P.landAI) < 6) then
		-- open lies nearer the shore
	else order[3], order[5] = order[5], order[3] end
	P.passes = { open = {}, narrow = {}, shore = {} }
	P.outcrop = {}
	local n = 0
	for _, part in ipairs(order) do
		for _ = 1, part[2] do
			n = n + 1
			local i = chain[n]
			P.land[i] = true
			if part[1] then
				table.insert(P.passes[part[1]], i)
				P.passOf[i] = part[1]
			else P.wall[i] = true end
		end
	end
	for _, name in ipairs(PASSES) do
		for _, i in ipairs(P.passes[name]) do
			for _, j in ipairs(Ring(i, 0, 1)) do if not P.channel[j] then P.land[j] = true end end
			if name == "open" then
				for _, j in ipairs(Ring(i, 0, 2)) do if not P.wall[j] and not P.channel[j] and not P.passOf[j] then P.quiet[j] = true end end
				P.quiet[i] = true
			end
		end
	end
	-- Spurs run out from the range between the passes, so that each is a corridor of its own
	-- and troops cannot switch from one to the next at the last moment.
	local function Lead(i) return Distance(i, P.humans[1]) - Distance(i, P.humans[2]) end
	local first = shore + 1
	local second = shore + stretch[1] + (order[3][1] == "open" and open or 1) + 1
	for n, start in ipairs({ first, second }) do
		for _, sign in ipairs({ -1, 1 }) do
			local at = chain[start + Rand(stretch[n])]
			for _ = 1, 2 + Rand(2) do
				local best, bestScore
				for d = 1, 6 do
					local v = Neighbour(at, d)
					if v and P.land[v] and not P.passOf[v] and not P.wall[v] and not NearMajor(v, 4) then
						local besides = 0
						for e = 1, 6 do local q = Neighbour(v, e); if q and P.passOf[q] then besides = besides + 1 end end
						local score = Lead(v) * sign * 4 - besides * 3 + Rand(4)
						if Lead(v) * sign > Lead(at) * sign and (best == nil or score > bestScore) then best, bestScore = v, score end
					end
				end
				if not best then break end
				P.wall[best] = true; P.quiet[best] = nil
				at = best
			end
		end
	end
	-- Here and there the range is two tiles thick, away from the ways through.
	for k = 1, #chain do
		local i = chain[k]
		if P.wall[i] then
			local j = Neighbour(i, 1 + Rand(6))
			local clear = j and P.land[j] and not P.quiet[j] and not P.passOf[j] and not NearMajor(j, 3)
			if clear then for d = 1, 6 do local v = Neighbour(j, d); if v and P.passOf[v] then clear = false end end end
			if clear and Rand(4) > 0 then P.wall[j] = true end
		end
	end
	-- An outcrop on each side, in front of the passes: cover for an attack, and a second line to hold.
	for _, side in ipairs({ 1, 2 }) do
		local spots = {}
		for i = 0, N - 1 do
			local lead = math.abs(Distance(i, P.humans[1]) - Distance(i, P.humans[2]))
			if P.group[i] == side and P.land[i] and lead >= 7 and lead <= 12 and not P.quiet[i] and not P.bank[i] and not NearMajor(i, 5) then
				local dry = true
				for d = 1, 6 do local v = Neighbour(i, d); if not v or not P.land[v] or P.quiet[v] then dry = false end end
				if dry then spots[#spots + 1] = i end
			end
		end
		local at = spots[1] and spots[1 + Rand(#spots)]
		if at then
			P.wall[at] = true; P.outcrop[at] = true
			local turn = Rand(3)
			for _, d in ipairs({ 1 + turn, 4 + turn }) do
				local v = Neighbour(at, d)
				if v and P.land[v] and not P.quiet[v] and not P.passOf[v] and not NearMajor(v, 4) then P.wall[v] = true; P.outcrop[v] = true end
			end
		end
	end
	if P.landAI then
		for _, i in ipairs(P.passes.open) do if Distance(i, P.landAI) < 6 then return false end end
	end
	return true
end

------------------------------------------------------------------------------
-- Plan step 4: lanes. An open land route between the humans through every pass,
-- and one from each of them to the computer player on their landmass.
------------------------------------------------------------------------------
-- Reach: how far the lane stretches to each side of its path. Mountains and lakes stay out of it.
local function CarveLane(from, goal, weight, reach)
	local path = FindPath(from, function(u)
		local out = {}
		for d = 1, 6 do
			local v = Neighbour(u, d)
			if v and not P.channel[v] and not P.wall[v] then
				local x, y = XY(v)
				if x >= 2 and x <= W - 4 and y >= 2 and y <= H - 3 then
					local c = 3 + weight[v]
					if not P.land[v] then c = c + 14 end
					if P.lane[v] and Distance(v, from) > 4 and Distance(v, goal) > 4 then c = c + 9 end
					out[#out + 1] = { v, c }
				end
			end
		end
		return out
	end, function(u) return u == goal end)
	if not path then return end
	for _, i in ipairs(path) do P.land[i] = true; P.lane[i] = true end
	for _, i in ipairs(path) do
		for d = 1, 6 do
			local v = Neighbour(i, d)
			if v and reach == 2 and P.outcrop and P.outcrop[v] then P.wall[v] = nil end
			if v and not P.channel[v] and not P.wall[v] then
				local x, y = XY(v)
				if P.waterways and P.zone[v] == 0 and x >= 3 and x <= W - 5 and y >= 3 and y <= H - 4 then P.land[v] = true end
				if P.land[v] then P.lane[v] = true end
			end
		end
		if reach == 2 then
			for _, v in ipairs(Ring(i, 2, 2)) do if P.land[v] and not P.wall[v] then P.lane[v] = true end end
		end
	end
end

local function PlanLanes()
	local weight = {}
	for i = 0, N - 1 do weight[i] = Rand(4); if P.bank[i] and P.land[i] then P.lane[i] = true end end
	if P.passes then
		for _, name in ipairs(PASSES) do
			local list = P.passes[name]
			local middle = list[math.floor((#list + 1) / 2)]
			-- Other passes cost extra, so each lane really uses its own.
			for i = 0, N - 1 do if P.passOf[i] and P.passOf[i] ~= name then weight[i] = weight[i] + 200 end end
			local reach = name ~= "narrow" and 2 or 1 -- two broad approaches and a tight one
			CarveLane(P.humans[1], middle, weight, reach)
			CarveLane(P.humans[2], middle, weight, reach)
			for i = 0, N - 1 do if P.passOf[i] and P.passOf[i] ~= name then weight[i] = weight[i] - 200 end end
		end
	else
		CarveLane(P.humans[1], P.humans[2], weight)
		CarveLane(P.humans[2], P.humans[1], weight)
	end
	if P.landAI then
		CarveLane(P.humans[1], P.landAI, weight)
		CarveLane(P.humans[2], P.landAI, weight)
	end
end

------------------------------------------------------------------------------
-- Plan step 5: mountains and hills. relief: 0 flat, 1 hills, 2 mountain
------------------------------------------------------------------------------
local function PlanRelief()
	local a, b = NewNoise(7), NewNoise(3.5)
	local rough = NewFractal(5)
	local land, open = {}, {}
	for i = 0, N - 1 do
		P.relief[i] = 0
		if P.land[i] then
			land[#land + 1] = i
			if not P.lane[i] and not P.wall[i] and not P.quiet[i] and not NearMajor(i, 2) then open[#open + 1] = i end
		end
	end
	local function Ridge(i)
		local s = 1 - math.abs(a(i) - 0.5) * 2 + (1 - math.abs(b(i) - 0.5) * 2) * 0.5
		if not P.waterways and math.abs(ToTS(i)) < W * 0.05 then s = s + 0.35 end -- broken ranges along the front
		s = s - 0.25 * Centre(i) -- the range is already there; keep the rest of the middle clear
		if NearMajor(i, 4) then s = s - 0.35 end
		return s
	end
	-- The same number of mountains for each side, whatever the lanes left free.
	local landIn, openIn = { 0, 0, 0, 0 }, { {}, {}, {}, {} }
	for _, i in ipairs(land) do landIn[P.group[i]] = landIn[P.group[i]] + 1 end
	for _, i in ipairs(open) do local g = openIn[P.group[i]]; g[#g + 1] = i end
	-- Within six plots of the capitals the walkable land is evened out as well: the side with
	-- less water nearby gets a few more mountains there.
	local homeLand, homeOpen = { 0, 0 }, { {}, {} }
	for k = 1, 2 do
		for _, i in ipairs(Ring(P.humans[k], 1, 6)) do
			if P.land[i] and not P.wall[i] then homeLand[k] = homeLand[k] + 1 end
			if P.land[i] and P.group[i] == k and not P.lane[i] and not P.wall[i] and not P.quiet[i] and Distance(i, P.humans[k]) >= 4 then
				table.insert(homeOpen[k], i)
			end
		end
	end
	local least = math.min(homeLand[1], homeLand[2]) - 4
	for k = 1, 4 do
		local count = math.floor(landIn[k] * 0.125)
		local far = openIn[k]
		if k <= 2 and P.waterways then
			far = {}
			for _, i in ipairs(openIn[k]) do if P.near[i] > 6 then far[#far + 1] = i end end
			local near = Clamp(homeLand[k] - least, 0, math.min(count, 16))
			for _, i in ipairs(TopPlots(homeOpen[k], Ridge, near)) do P.relief[i] = 2 end
			count = count - near
		end
		for _, i in ipairs(TopPlots(far, Ridge, count)) do P.relief[i] = 2 end
	end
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
	for _, i in ipairs(land) do
		if P.wall[i] then P.relief[i] = 2
		elseif P.relief[i] == 0 and not P.bank[i] and not P.quiet[i] then rest[#rest + 1] = i end
	end
	-- Slightly fewer hills in the middle.
	for _, i in ipairs(TopShare(rest, function(i) return rough(i) + b(i) * 0.3 - 0.05 * Centre(i) end, 0.34)) do P.relief[i] = 1 end
end

-- Land with no way out by foot becomes hills, so that no plot is wasted behind mountains.
local function OpenPockets()
	for i = 0, N - 1 do
		if IsPassable(i) then
			local free, wall = 0, nil
			for d = 1, 6 do
				local v = Neighbour(i, d)
				if v and IsPassable(v) then free = free + 1 elseif v and P.land[v] and not P.wall[v] then wall = wall or v end
			end
			if free == 0 and wall then P.relief[wall] = 1 end
		end
	end
end

------------------------------------------------------------------------------
-- Plan step 6: the other computer players, across the water. Each pair is
-- balanced: as far from one human as its partner is from the other. A single
-- one is equally far from both.
------------------------------------------------------------------------------
local function PlanSitesAcross(count)
	P.across, P.short = {}, 0
	if count <= 0 then return end
	local home = Reachable(P.humans[1])
	local size, candidates = {}, {}
	for i = 0, N - 1 do
		if IsPassable(i) and not home[i] and size[i] == nil then
			local seen, n = Reachable(i)
			for j = 0, N - 1 do if seen[j] then size[j] = n end end
		end
	end
	for i = 0, N - 1 do
		local _, y = XY(i)
		if size[i] and size[i] >= N * 0.026 and P.near[i] >= 12 and math.abs(2 * y / (H - 1) - 1) < 0.80 and not P.bank[i] then
			local room = 0
			for _, j in ipairs(Ring(i, 1, 2)) do if IsPassable(j) then room = room + 1 end end
			if room >= 13 then candidates[#candidates + 1] = i end
		end
	end
	Shuffle(candidates)
	local a, b = P.humans[1], P.humans[2]
	local function Fits(i, apart)
		if NearMajor(i, apart - 1) then return false end
		for _, q in ipairs(P.bridges) do if Distance(i, q) < 5 then return false end end
		return true
	end
	local function Take(i) P.across[#P.across + 1] = i; P.majors[#P.majors + 1] = i end
	local function TakePair()
		for _, rule in ipairs({ { 14, 1 }, { 12, 2 } }) do
			for x = 1, math.min(#candidates, 60) do
				local i = candidates[x]
				if Fits(i, rule[1]) then
					local ia, ib = Distance(i, a), Distance(i, b)
					for _, j in ipairs(candidates) do
						if Distance(i, j) >= rule[1] + 2 and math.abs(ia - Distance(j, b)) <= rule[2]
							and math.abs(ib - Distance(j, a)) <= rule[2] and Fits(j, rule[1]) then
							Take(i); Take(j)
							return true
						end
					end
				end
			end
		end
		return false
	end
	local function TakeSingle()
		for _, i in ipairs(candidates) do
			if math.abs(Distance(i, a) - Distance(i, b)) <= 1 and Fits(i, 12) then Take(i); return true end
		end
		return false
	end
	local left = count
	while left >= 2 do
		if not TakePair() then break end
		left = left - 2
	end
	if left == 1 and TakeSingle() then left = 0 end
	P.short = left
	for _, m in ipairs(P.across) do
		for _, i in ipairs(Ring(m, 0, 1)) do if P.relief[i] == 2 then P.relief[i] = 1 end end
	end
end

------------------------------------------------------------------------------
-- Plan step 7: rivers. They run along tile edges, so they are found on the
-- corners between tiles: corner 2*i is the top of plot i, 2*i+1 the bottom.
-- Edges are stored the way the game does it, on the plot whose E, SE or SW edge
-- it is.
------------------------------------------------------------------------------
local function CornerPlots(c)
	local i = math.floor(c / 2)
	if c % 2 == 0 then return i, Neighbour(i, NW), Neighbour(i, NE) end
	return i, Neighbour(i, SW), Neighbour(i, SE)
end

local function CornerOK(c)
	local p, q, r = CornerPlots(c)
	return p and q and r and not (P.quiet[p] or P.quiet[q] or P.quiet[r])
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
				P.riverPlot[e[1]] = true
				P.riverPlot[EdgeOther(e[1], e[2])] = true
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
	for _, s in ipairs(P.majors) do RiverPast(s) end

	-- More rivers from high ground, the same number for each group of land.
	for k = 1, 4 do
		local sources, landCount = {}, 0
		for i = 0, N - 1 do
			if P.land[i] and P.group[i] == k then
				landCount = landCount + 1
				if P.relief[i] > 0 then sources[#sources + 1] = 2 * i; sources[#sources + 1] = 2 * i + 1 end
			end
		end
		Shuffle(sources)
		local wanted = #P.rivers + math.floor(landCount / 170 + 0.5)
		for n = 1, math.min(#sources, 120) do
			if #P.rivers >= wanted then break end
			local c = sources[n]
			if CornerOK(c) and not ReachesSea(c) then
				local clear = true
				for _, i in ipairs(Ring(math.floor(c / 2), 0, 3)) do
					if P.riverPlot[i] then clear = false; break end
				end
				if clear then
					local path, edges = FindPath(c, Steps(nil), function(q) return P.riverCorner[q] or ReachesSea(q) end)
					if path and #edges >= 5 then Save(path, edges) end
				end
			end
		end
	end
end

------------------------------------------------------------------------------
-- Plan step 8: climate and vegetation
------------------------------------------------------------------------------
local function PlanTerrain()
	local dry, plains, wood = NewFractal(8), NewFractal(6), NewFractal(5)
	local edge = NewNoise(4)
	local temperate, land = {}, {}
	-- The coldest land gets snow and tundra, the same amount for both humans.
	local cold, count = {}, { 0, 0, 0, 0 }
	local snow = { 0, 0, 0, 0 }
	for i = 0, N - 1 do
		if P.land[i] then
			land[#land + 1] = i
			local _, y = XY(i)
			P.lat[i] = math.abs(2 * y / (H - 1) - 1)
			cold[i] = P.lat[i] + (edge(i) - 0.5) * 0.12
			local g = P.group[i]
			if cold[i] > 0.90 then snow[g] = snow[g] + 1 end
			if cold[i] > 0.80 then count[g] = count[g] + 1 end
			P.base[i] = "GRASS"
		end
	end
	local groups = { {}, {}, {}, {} }
	for _, i in ipairs(land) do local g = groups[P.group[i]]; g[#g + 1] = i end
	for k = 1, 4 do
		local twin = (k % 2 == 1) and k + 1 or k - 1
		local white, total = math.floor((snow[k] + snow[twin]) / 2), math.floor((count[k] + count[twin]) / 2)
		for n, i in ipairs(TopPlots(groups[k], function(q) return cold[q] end, total)) do
			P.base[i] = (n <= white) and "SNOW" or "TUNDRA"
		end
	end
	for _, i in ipairs(land) do if P.base[i] == "GRASS" then temperate[#temperate + 1] = i end end
	for _, i in ipairs(TopShare(temperate, function(i) return plains(i) + 0.09 * Centre(i) end, 0.5)) do P.base[i] = "PLAINS" end
	local warm = {}
	for _, i in ipairs(temperate) do
		if P.lat[i] < 0.6 and P.near[i] > 4 then warm[#warm + 1] = i end
	end
	for _, i in ipairs(TopShare(warm, function(i) return dry(i) + 0.10 * Centre(i) - (P.landAI and Distance(i, P.landAI) <= 5 and 0.3 or 0) end, 0.13)) do P.base[i] = "DESERT" end

	local jungle, forest, grass = {}, {}, {}
	for _, i in ipairs(land) do
		if P.relief[i] < 2 and P.base[i] ~= "DESERT" and P.base[i] ~= "SNOW" then
			if P.lat[i] < 0.34 then jungle[#jungle + 1] = i else forest[#forest + 1] = i end
			if P.base[i] == "GRASS" and P.relief[i] == 0 then grass[#grass + 1] = i end
		end
	end
	local bumpy = NewNoise(2)
	local function Woody(i) return wood(i) + bumpy(i) * 0.35 - 0.08 * Centre(i) end
	for _, i in ipairs(TopShare(forest, Woody, 0.36)) do P.feature[i] = "FEATURE_FOREST" end
	for k, i in ipairs(TopShare(jungle, Woody, 0.42)) do
		if P.base[i] == "PLAINS" or wood(i) > 0.55 then P.feature[i] = "FEATURE_JUNGLE" else P.feature[i] = "FEATURE_FOREST" end
	end
	local wet = NewNoise(3)
	local damp = {}
	for _, i in ipairs(grass) do if not P.feature[i] then damp[#damp + 1] = i end end
	for _, i in ipairs(TopShare(damp, wet, 0.09)) do P.feature[i] = "FEATURE_MARSH" end

	-- Shallow water next to land, and a random part of the second ring.
	for i = 0, N - 1 do
		if not P.land[i] then
			local near = 9
			for _, j in ipairs(Ring(i, 1, 2)) do
				if P.land[j] then near = math.min(near, Distance(i, j)) end
			end
			P.shallow[i] = P.channel[i] ~= nil or near == 1 or (near == 2 and Rand(2) == 0)
		end
	end
end

------------------------------------------------------------------------------
-- Plan step 9: openings. The two rings around each human capital hold the same
-- mix of hills, woods and grassland, arranged differently.
------------------------------------------------------------------------------
local function PlanHomes()
	local mix = { hills = 6 + Rand(3), woods = 5 + Rand(3), grass = 9 + Rand(3) }
	for _, site in ipairs(P.humans) do
		-- The capital sits on plains hills beside a river: 2 food, 2 production.
		P.base[site], P.relief[site], P.feature[site] = "PLAINS", 1, nil
		local ring = Shuffle(Ring(site, 1, 2))
		for k, i in ipairs(ring) do
			P.relief[i] = (k <= mix.hills) and 1 or 0
			P.feature[i] = nil
		end
		Shuffle(ring)
		for k, i in ipairs(ring) do P.base[i] = (k <= mix.grass) and "GRASS" or "PLAINS" end
		Shuffle(ring)
		for k = 1, mix.woods do P.feature[ring[k]] = "FEATURE_FOREST" end
	end
	for k = 3, #P.majors do
		local site = P.majors[k]
		for _, i in ipairs(Ring(site, 0, 1)) do
			if P.land[i] and P.relief[i] < 2 and P.base[i] ~= "GRASS" and P.base[i] ~= "PLAINS" then
				P.base[i] = (Rand(2) == 0) and "GRASS" or "PLAINS"
				P.feature[i] = nil
			end
		end
		P.feature[site] = nil
	end
	for i = 0, N - 1 do if P.bank[i] then P.relief[i] = 0 end end
	if not P.passes then return end
	-- The computer player in the middle gets decent land of its own.
	if P.landAI then
		for _, i in ipairs(Ring(P.landAI, 1, 3)) do if P.base[i] == "DESERT" then P.base[i] = "PLAINS" end end
	end
	-- Flat, dry and empty at the open pass.
	local sand = NewNoise(3)
	for i = 0, N - 1 do
		if P.quiet[i] and P.land[i] then
			P.relief[i], P.feature[i] = 0, nil
			P.base[i] = (sand(i) > 0.42) and "DESERT" or "PLAINS"
		end
	end
	-- Ground worth holding at the narrow pass and on the shore, the same on both sides of the range.
	local beside = {}
	for _, i in ipairs(P.passes.open) do for _, j in ipairs(Ring(i, 0, 1)) do beside[j] = true end end
	for _, name in ipairs({ "narrow", "shore" }) do
		local sides = { {}, {} }
		local seen = {}
		for reach = 2, 3 do -- look further out only if a side has no room
			for _, i in ipairs(P.passes[name]) do
				P.relief[i], P.feature[i] = 0, nil
				for _, j in ipairs(Ring(i, 1, reach)) do
					if P.land[j] and P.relief[j] < 2 and not seen[j] and not P.passOf[j] and not beside[j] and not NearMajor(j, 2) then
						seen[j] = true
						table.insert(sides[P.group[j]], j)
					end
				end
			end
			if #sides[1] >= 2 and #sides[2] >= 2 then break end
		end
		local both = math.max(2, math.min(#sides[1], #sides[2]))
		for k = 1, 2 do
			Shuffle(sides[k])
			for n = 1, math.min(both, 4, #sides[k]) do
				local j = sides[k][n]
				P.quiet[j] = nil
				P.relief[j] = (n == 1 or n == 2) and 1 or 0
				if n == 2 or n == 3 then
					if P.base[j] ~= "GRASS" then P.base[j] = "PLAINS" end
					P.feature[j] = "FEATURE_FOREST"
				else P.feature[j] = nil end
			end
		end
	end
end

------------------------------------------------------------------------------
-- Plan step 10: city-states, in balanced pairs like the computer players
------------------------------------------------------------------------------
local function PlanCityStates(count)
	P.cities, P.crowding = {}, 0
	local a, b = P.humans[1], P.humans[2]
	local seen, land = {}, {} -- land[i]: which landmass, 1 is the humans'
	local marks = 0
	local function Mark(i)
		if not IsPassable(i) or seen[i] then return end
		local more, size = Reachable(i)
		marks = marks + 1
		for j = 0, N - 1 do if more[j] then seen[j] = true; if size >= 45 or marks == 1 then land[j] = marks end end end
	end
	Mark(a)
	for i = 0, N - 1 do Mark(i) end
	local pool = {}
	for i = 0, N - 1 do
		if land[i] and P.base[i] ~= "SNOW" and not P.bank[i] then
			local water, room = P.riverPlot[i], 0
			for _, j in ipairs(Ring(i, 1, 1)) do
				if not P.land[j] then water = true elseif IsPassable(j) then room = room + 1 end
			end
			if room >= 3 then pool[#pool + 1] = { i, water, Distance(i, a), Distance(i, b) } end
		end
	end
	Shuffle(pool)
	local function Fits(i, dMajor, dMinor)
		if P.passes then
			for _, name in ipairs(PASSES) do for _, q in ipairs(P.passes[name]) do if Distance(i, q) < 5 then return false end end end
		end
		for _, s in ipairs(P.bridges) do if Distance(i, s) < 4 then return false end end
		for _, s in ipairs(P.majors) do if Distance(i, s) < dMajor then return false end end
		for _, s in ipairs(P.cities) do if Distance(i, s) < dMinor then return false end end
		return true
	end
	local function AddPair(level, wantLand)
		for _, c in ipairs(pool) do
			if (c[2] or not level[3]) and (wantLand == nil or land[c[1]] == wantLand) and Fits(c[1], level[1], level[2]) then
				for _, q in ipairs(pool) do
					if (q[2] or not level[3]) and math.abs(c[3] - q[4]) <= level[4] and math.abs(c[4] - q[3]) <= level[4]
						and (land[c[1]] == 1) == (land[q[1]] == 1)
						and Distance(c[1], q[1]) >= level[2] and Fits(q[1], level[1], level[2]) then
						P.cities[#P.cities + 1] = c[1]; P.cities[#P.cities + 1] = q[1]
						return true
					end
				end
			end
		end
		return false
	end
	local function AddSingle(level)
		for _, c in ipairs(pool) do
			if math.abs(c[3] - c[4]) <= 1 and (c[2] or not level[3]) and Fits(c[1], level[1], level[2]) then
				P.cities[#P.cities + 1] = c[1]
				P.singleCity = c[1]
				return true
			end
		end
		return false
	end
	-- {from majors, from each other, needs fresh water or coast, allowed difference in distance}
	local levels = { { 8, 7, true, 1 }, { 8, 6, false, 1 }, { 7, 5, false, 1 }, { 6, 5, false, 2 }, { 5, 4, false, 2 }, { 4, 4, false, 3 } }
	local singleLeft = count % 2 == 1
	-- The computer attacks badly across water, so give those players a neighbour on their own land.
	for _, m in ipairs(P.across) do
		local alone = #P.cities + 2 <= count
		for _, q in ipairs(P.across) do if q ~= m and land[q] == land[m] then alone = false end end
		for _, q in ipairs(P.cities) do if land[q] == land[m] then alone = false end end
		if alone and land[m] then local _ = AddPair(levels[1], land[m]) or AddPair(levels[3], land[m]) end
	end
	for k, level in ipairs(levels) do
		if #P.cities >= count then break end
		if k > 3 then P.crowding = k end
		if singleLeft and AddSingle(level) then singleLeft = false end
		while #P.cities + (singleLeft and 1 or 0) + 2 <= count do
			if not AddPair(level) then break end
		end
	end
	for _, i in ipairs(P.cities) do P.feature[i] = nil end
	return #P.cities >= count
end

------------------------------------------------------------------------------
-- Plan step 11: measure how even the map is. Every limit is the largest
-- difference allowed between the two humans; each miss adds to the penalty.
------------------------------------------------------------------------------
local function LandRoutes(limit)
	local used, a, b = {}, P.humans[1], P.humans[2]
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

-- True if each pass, on its own, joins the humans without crossing the computer player's first borders.
local function PassesWork()
	if not P.passes then return true end
	for _, name in ipairs(PASSES) do
		local path = FindPath(P.humans[1], function(u)
			local out = {}
			for d = 1, 6 do
				local v = Neighbour(u, d)
				if v and IsPassable(v) and (P.passOf[v] == nil or P.passOf[v] == name) and not (P.landAI and Distance(v, P.landAI) <= 3) then
					out[#out + 1] = { v, 1 }
				end
			end
			return out
		end, function(u) return u == P.humans[2] end)
		if not path then return false end
	end
	return true
end

-- True if at least "limit" units can march abreast from each capital to a pass.
local function RoomTo(name, limit)
	for _, a in ipairs(P.humans) do
		local used = {}
		for _ = 1, limit do
			local path = FindPath(a, function(u)
				local out = {}
				for d = 1, 6 do
					local v = Neighbour(u, d)
					if v and IsPassable(v) and not used[v] and (P.passOf[v] == nil or P.passOf[v] == name)
						and not (P.landAI and Distance(v, P.landAI) <= 3) then
						out[#out + 1] = { v, 1 }
					end
				end
				return out
			end, function(u) return P.passOf[u] == name end)
			if not path then return false end
			for _, i in ipairs(path) do if Distance(i, a) > 3 then used[i] = true end end
		end
	end
	return true
end

local DETOUR = 6 -- the most a pass may add to the march between the humans
local LIMITS = {
	{ "land within 6 tiles", 6 },          -- of 126
	{ "land closer by foot", 5, true },    -- percent
	{ "good land closer by foot", 6, true },
	{ "city sites", 2 },
	{ "walk to shared computer player", 1 },
	{ "walk to front", 1 },
	{ "hills closer by foot", 15, true },
	{ "walk to open pass", 2 },
	{ "walk to narrow pass", 2 },
	{ "walk to shore pass", 2 },
	{ "waterway", 1 },
	{ "nearest water for ships", 2 },
	{ "bridge spot", 3 },
	{ "river plots at home", 8 },
	{ "walk to the first inland river", 3 },
	{ "walk to the second inland river", 3 },
	{ "length of the first inland river", 3 },
	{ "length of the second inland river", 4 },
}

-- early: before rivers and climate are planned, so only the land counts.
local function MeasureFairness(early)
	local walk = { WalkFrom(P.humans[1]), WalkFrom(P.humans[2]) }
	local m = {}
	for k = 1, 2 do
		local me, my, his = P.humans[k], walk[k], walk[3 - k]
		local near, mine, good, river, front, hills = 0, 0, 0, 0, 999, 0
		for _, i in ipairs(Ring(me, 1, 6)) do if IsPassable(i) then near = near + 1 end end
		local sites = {}
		for i = 0, N - 1 do
			if my[i] and his[i] then
				if my[i] < his[i] then
					mine = mine + 1
					if P.relief[i] == 1 then hills = hills + 1 end
					local b = P.base[i]
					if early then good = 1
					elseif b == "GRASS" or b == "PLAINS" then good = good + 2 elseif b ~= "SNOW" then good = good + 1 end
					if not early and P.riverPlot[i] then river = river + 1 end
					-- A quick count of cities that fit three tiles apart, filled in plot order.
					local free = b ~= "SNOW" and Distance(i, me) >= 4
					if free then for _, q in ipairs(sites) do if Distance(i, q) < 4 then free = false; break end end end
					if free then sites[#sites + 1] = i end
				elseif my[i] == his[i] then front = math.min(front, my[i]) end
			end
		end
		local big, ships, bridge = 99, 99, 99
		for i = 0, N - 1 do
			if P.channel[i] then
				local d = Distance(i, me)
				ships = math.min(ships, d)
				if not P.stream[i] then big = math.min(big, d) end
			end
		end
		for _, q in ipairs(P.bridges) do bridge = math.min(bridge, Distance(q, me)) end
		local way = { 0, 0, 0 }
		if P.passes then
			for n, name in ipairs(PASSES) do
				way[n] = 999
				for _, q in ipairs(P.passes[name]) do way[n] = math.min(way[n], my[q] or 999) end
			end
		end
		local inlet, length = { 0, 0 }, { 0, 0 }
		if P.inlets then
			for _, q in ipairs(P.inlets) do
				if q.owner == k then
					local close = 999
					for _, i in ipairs(q.tiles) do
						for d = 1, 6 do local v = Neighbour(i, d); if v and my[v] then close = math.min(close, my[v]) end end
					end
					inlet[q.pair], length[q.pair] = close, q.length
				end
			end
		end
		m[k] = { near, mine, good, #sites, P.landAI and my[P.landAI] or 0, front, hills, way[1], way[2], way[3], big, ships, bridge, river, inlet[1], inlet[2], length[1], length[2] }
	end
	local penalty = 0
	-- Marching through any pass stays close to the direct route.
	if P.passes then
		local direct = walk[1][P.humans[2]] or 999
		for _, name in ipairs(PASSES) do
			local via = 999
			for _, q in ipairs(P.passes[name]) do via = math.min(via, (walk[1][q] or 999) + (walk[2][q] or 999)) end
			if via > direct + DETOUR then penalty = penalty + 4 + math.min(via - direct - DETOUR, 50) end
		end
	end
	P.fairness = {}
	for n, limit in ipairs(LIMITS) do
		local x, y = m[1][n] or 999, m[2][n] or 999
		local gap = math.abs(x - y)
		if limit[3] then gap = gap * 200 / math.max(1, x + y) end
		P.fairness[n] = { limit[1], x, y, gap, limit[2] }
		if gap > limit[2] then penalty = penalty + 4 + (gap - limit[2]) end
	end
	return penalty
end

------------------------------------------------------------------------------
-- Build plans until one passes. Nothing here touches the game.
------------------------------------------------------------------------------
local function BuildPlan(layout, numAI, numCities)
	local best
	-- Maps below Small rarely fit every limit, so they get fewer tries.
	local tries = W < 70 and 150 or MAX_ATTEMPTS
	for attempt = 1, tries do
		P = { land = {}, relief = {}, base = {}, feature = {}, shallow = {}, lat = {}, lane = {}, attempt = attempt }
		PlanSkeleton(layout, numAI)
		PlanNarrows()
		-- The cheapest checks first: a map that lacks bridge spots or proper inland rivers stops here.
		local strict, sound = attempt <= tries - 15, not P.waterways or #P.bridges >= 4
		if sound or not strict then
			PlanStreams()
			PlanLand()
			sound = sound and RiversOpen()
		end
		local frontOK = (sound or not strict) and PlanFront()
		if frontOK or attempt > tries - 15 then
			PlanLanes()
			PlanRelief()
			OpenPockets()
			local penalty = 0
			-- Cheap checks first, so that a hopeless map costs little time.
			local reach = Reachable(P.humans[1])
			if not reach[P.humans[2]] then penalty = penalty + 1000 end
			if P.landAI then
				if not reach[P.landAI] then penalty = penalty + 300 end
				if math.abs(Distance(P.landAI, P.humans[1]) - Distance(P.landAI, P.humans[2])) > 1 then penalty = penalty + 20 end
			end
			if not WaterwaysOpen() then penalty = penalty + 300 end
			if not RiversOpen() then penalty = penalty + 100 end
			if not frontOK then penalty = penalty + 80 end
			if P.waterways and LandRoutes(6) < 6 then penalty = penalty + 8 end -- room to march abreast
			if LandRoutes(2) < 2 or not PassesWork() then penalty = penalty + 60 end
			for _, m in ipairs(P.humans) do
				for _, i in ipairs(Ring(m, 0, 3)) do if P.channel[i] then penalty = penalty + 5 end end
			end
			if P.waterways and #P.bridges < 4 then penalty = penalty + 20 end
			if P.passes and penalty == 0 and not (RoomTo("open", 4) and RoomTo("shore", 2)) then penalty = penalty + 8 end
			if penalty == 0 or attempt > tries - 15 then penalty = penalty + MeasureFairness(true) end
			if (penalty == 0 or attempt > tries - 15) and (best == nil or penalty < best.penalty) then
				PlanSitesAcross(numAI - 1)
				penalty = penalty + P.short * 15
				PlanRivers()
				PlanTerrain()
				PlanHomes()
				if not PlanCityStates(numCities) then penalty = penalty + 40 end
				penalty = penalty + P.crowding * 3
				for k, m in ipairs(P.majors) do
					if not P.riverPlot[m] then penalty = penalty + (k <= 2 and 60 or 5) end
				end
				penalty = penalty + MeasureFairness(false)
				P.penalty = penalty
				if best == nil or penalty < best.penalty then best = P end
				if penalty == 0 then break end
			end
		end
	end
	P = best
	P.attempts = P.attempt
end

------------------------------------------------------------------------------
-- Stamping: everything below talks to the game
------------------------------------------------------------------------------
local function Plot(i) return Map.GetPlotByIndex(i) end

local function FeatureIndex(name)
	local row = GameInfo.Features[name]
	return row and row.Index
end

local function PlotsWhere(filter)
	local out = {}
	for i = 0, N - 1 do if filter(i) then out[#out + 1] = i end end
	return out
end

-- Splits plots by side, so that things can be dealt out in twos: one for each
-- human, at the same distance from its owner (give or take a tile) and the same
-- side of the water, but otherwise anywhere.
local function Sides(list)
	local first, second = {}, {}
	for _, i in ipairs(list) do
		local g = P.group[i]
		if g % 2 == 1 then first[#first + 1] = i
		else
			local key = P.near[i] * 2 + (g > 2 and 1 or 0)
			second[key] = second[key] or {}
			table.insert(second[key], i)
		end
	end
	return first, second
end

local function Twin(i, second, ok)
	local far = P.group[i] > 2 and 1 or 0
	for _, step in ipairs({ 0, -1, 1 }) do
		local list = second[(P.near[i] + step) * 2 + far]
		if list then
			local start = Rand(#list)
			for n = 1, #list do
				local j = list[(start + n) % #list + 1]
				if ok(j) then return j end
			end
		end
	end
	return nil
end

-- Deals out up to count twos. Can(i) says whether a plot will do, Put(i) uses it.
local function DealPairs(list, count, Can, Put)
	local first, second = Sides(list)
	local done = 0
	for _, i in ipairs(Shuffle(first)) do
		if done >= count then break end
		if Can(i) then
			local j = Twin(i, second, function(q) return Can(q) and Distance(i, q) >= 4 end)
			if j then Put(i); Put(j); done = done + 1 end
		end
	end
	return done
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

-- The game draws random continents. Reuse its ids: one for each human's half, the rest across the water.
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
			local id = ids[(P.group[i] - 1) % 2 + 1]
			if P.zone[i] ~= 0 and #ids >= 3 then id = (#ids >= 4 and P.zone[i] == P.lobe) and ids[4] or ids[3] end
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
		for _, e in ipairs(river) do set[e[2]](Plot(e[1]), FlowDirectionTypes["FLOWDIRECTION_" .. e[3]], k - 1) end
	end
end

-- The game picks floodplains at random. Trim them so that both humans keep the same number.
local function StampFloodplains()
	TerrainBuilder.GenerateFloodplains(false, 4, 8)
	local groups = { {}, {}, {}, {} }
	for i = 0, N - 1 do
		if P.land[i] and Plot(i):GetFeatureType() ~= -1 then
			if NearMajor(i, 2) or P.bank[i] or P.quiet[i] or P.passOf[i] then TerrainBuilder.SetFeatureType(Plot(i), -1)
			else local g = groups[P.group[i]]; g[#g + 1] = i end
		end
	end
	for k = 1, 3, 2 do
		local keep = math.min(#groups[k], #groups[k + 1])
		for g = k, k + 1 do
			Shuffle(groups[g])
			for n = keep + 1, #groups[g] do TerrainBuilder.SetFeatureType(Plot(groups[g][n]), -1) end
		end
	end
end

local function StampFeatures()
	local function Empty(i) return Plot(i):GetFeatureType() == -1 end
	local function Can(i, f) return Empty(i) and TerrainBuilder.CanHaveFeature(Plot(i), f) end
	local function Even(i) return math.abs(Distance(i, P.humans[1]) - Distance(i, P.humans[2])) <= 3 end

	local volcano = FeatureIndex("FEATURE_VOLCANO")
	if volcano then
		local spots = Shuffle(PlotsWhere(function(i)
			if not P.land[i] or P.relief[i] ~= 2 or P.base[i] == "SNOW" or NearMajor(i, 5) or not Even(i) then return false end
			for d = 1, 6 do local v = Neighbour(i, d); if not v or not P.land[v] then return false end end
			return true
		end))
		if spots[1] then TerrainBuilder.SetFeatureType(Plot(spots[1]), volcano) end
	end

	for i = 0, N - 1 do
		if P.feature[i] then
			local f = FeatureIndex(P.feature[i])
			if f and Can(i, f) then TerrainBuilder.SetFeatureType(Plot(i), f) end
		end
	end

	local function Scatter(name, count, spacing, filter)
		local f = FeatureIndex(name)
		if not f then return end
		local placed = {}
		DealPairs(PlotsWhere(filter), count, function(i)
			for _, q in ipairs(placed) do if Distance(i, q) < spacing then return false end end
			return Can(i, f)
		end, function(i) TerrainBuilder.SetFeatureType(Plot(i), f); placed[#placed + 1] = i end)
	end
	local function OpenLand(i) return P.land[i] and P.relief[i] < 2 and not NearMajor(i, 2) and not P.bank[i] and not P.quiet[i] and not P.passOf[i] end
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
	local spots = PlotsWhere(function(j)
		return P.land[j] and P.relief[j] == 1 and not P.riverPlot[j] and not NearMajor(j, 3) and not NearChannel(j) and Plot(j):IsCoastalLand()
	end)
	DealPairs(spots, math.floor(#spots / 4), function() return true end, Cliff)
end

-- Natural wonders exist once each, so they go where both players are equally far away.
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
	for i = 0, N - 1 do if P.passOf[i] then for _, j in ipairs(Ring(i, 0, 2)) do near[j] = true end end end
	local spots = Shuffle(PlotsWhere(function(i)
		return math.abs(Distance(i, P.humans[1]) - Distance(i, P.humans[2])) <= 1 and P.land[i] and not P.lane[i] and not P.riverPlot[i] and not near[i] and not NearMajor(i, 4) and not P.bank[i]
	end))
	P.wonders = {}
	for _, w in ipairs(wonders) do
		if #P.wonders >= 2 then break end
		for _, i in ipairs(spots) do
			local ok = Plot(i):GetFeatureType() == -1
			for _, q in ipairs(P.wonders) do if Distance(i, q) < 6 then ok = false end end
			if ok and TerrainBuilder.CanHaveFeature(Plot(i), w, false) then
				-- Most wonders cannot be crossed. Keep the passes between the players open.
				local before = P.relief[i]
				P.relief[i] = 2
				ok = P.zone[i] ~= 0 or (LandRoutes(2) == 2 and (P.landAI == nil or Reachable(P.humans[1])[P.landAI] == true))
				if not ok then P.relief[i] = before end
			else ok = false end
			if ok then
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
-- Resources. Everything the humans can reach is dealt out in twos of the same
-- type, so totals match exactly while positions do not.
------------------------------------------------------------------------------
-- Strategic deposits per 100 land plots, by distance from the nearest human.
-- Closer in, each human has one horses and one iron, in reach of the capital.
local EARLY = { "RESOURCE_HORSES", "RESOURCE_IRON", "RESOURCE_NITER", "RESOURCE_COAL" }
local LATE = { "RESOURCE_HORSES", "RESOURCE_IRON", "RESOURCE_NITER", "RESOURCE_COAL", "RESOURCE_OIL", "RESOURCE_ALUMINUM", "RESOURCE_URANIUM" }
local FISH_SHARE = 0.45 -- of the plots in an inland river
local RICHES = {
	{ from = 6, to = 8, density = 2.5, kinds = EARLY },
	{ from = 9, to = 12, density = 4, kinds = EARLY },
	{ from = 13, to = 16, density = 4, kinds = LATE },
	{ from = 17, to = 999, density = 5, kinds = LATE },
}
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

	local taken = {}
	for _, i in ipairs(P.majors) do taken[i] = true end
	for _, i in ipairs(P.cities) do taken[i] = true end
	for _, i in ipairs(P.wonders) do taken[i] = true end
	for i = 0, N - 1 do if P.bank[i] or P.quiet[i] or P.passOf[i] then taken[i] = true end end
	for _, i in ipairs(P.bridges) do taken[i] = true end
	P.placed, P.missing = {}, {}

	local function Crowded(i)
		for d = 1, 6 do local v = Neighbour(i, d); if v and P.placed[v] then return true end end
		return false
	end
	local function Put(i, r)
		ResourceBuilder.SetResourceType(Plot(i), r.id, 1)
		taken[i] = true; P.placed[i] = r.name
	end
	local function Can(i, r, spacing)
		if taken[i] or not ResourceBuilder.CanHaveResource(Plot(i), r.id) then return false end
		if spacing then
			if Crowded(i) then return false end
			if spacing > 1 then
				for _, j in ipairs(Ring(i, 1, spacing)) do if P.placed[j] == r.name then return false end end
			end
		end
		return true
	end
	local function Deal(list, r, count, spacing)
		return DealPairs(list, count, function(i) return Can(i, r, spacing) end, function(i) Put(i, r) end)
	end

	-- The same resource for both humans, the same number of tiles from each capital.
	local function DealNear(r, bands)
		for pass = 1, 2 do
			for _, band in ipairs(bands) do
				local steps = {}
				for d = band[1], band[2] do steps[#steps + 1] = d end
				for _, d in ipairs(Shuffle(steps)) do
					local spot = {}
					for k = 1, 2 do
						for _, i in ipairs(Shuffle(Ring(P.humans[k], d, d))) do
							if P.zone[i] == 0 and P.near[i] == d and Can(i, r, pass == 1 and 1 or nil) then spot[k] = i; break end
						end
					end
					if spot[1] and spot[2] and spot[1] ~= spot[2] then Put(spot[1], r); Put(spot[2], r); return true end
				end
			end
		end
		return false
	end
	-- One resource near a computer player.
	local function PutNear(site, r, bands)
		if not r then return false end
		for _, band in ipairs(bands) do
			for _, i in ipairs(Shuffle(Ring(site, band[1], band[2]))) do
				if Can(i, r, 1) then Put(i, r); return true end
			end
		end
		return false
	end
	local function Need(ok, what) if not ok then P.missing[#P.missing + 1] = what end end

	local usedLux = {}
	local function NextLux(bands, copies)
		for k, r in ipairs(lux) do
			if not usedLux[k] and DealNear(r, bands) then
				usedLux[k] = true
				if copies then DealNear(r, copies) end
				return true
			end
		end
		return false
	end
	-- A solid capital: horses, iron, two luxuries and four bonus resources it can work itself.
	for _, name in ipairs({ "RESOURCE_HORSES", "RESOURCE_IRON" }) do
		local r = strategic[name]
		if r then Need(DealNear(r, { { 2, 3 }, { 1, 3 } }) or DealNear(r, { { 4, 5 } }), name) end
	end
	Need(NextLux({ { 2, 2 }, { 1, 3 } }, { { 4, 7 } }), "first luxury")
	Need(NextLux({ { 2, 3 }, { 1, 3 } }, { { 5, 8 } }) or NextLux({ { 4, 5 } }, { { 5, 8 } }), "second luxury")
	Need(NextLux({ { 5, 7 }, { 4, 9 } }), "third luxury")
	Need(NextLux({ { 5, 8 }, { 4, 10 } }), "fourth luxury")
	for _, s in ipairs({
		{ "RESOURCE_NITER", { { 6, 9 }, { 5, 11 }, { 4, 13 } } },
		{ "RESOURCE_COAL", { { 6, 10 }, { 5, 12 }, { 4, 13 } } },
	}) do
		if strategic[s[1]] then Need(DealNear(strategic[s[1]], s[2]), s[1]) end
	end
	for _ = 1, 4 do
		Shuffle(bonus)
		for _, r in ipairs(bonus) do if DealNear(r, { { 1, 3 } }) then break end end
	end

	-- Computer players: the same luxury for each pair, two copies, plus horses and iron.
	for k = 3, #P.majors do
		for n, r in ipairs(lux) do
			if not usedLux[n] and PutNear(P.majors[k], r, { { 2, 4 }, { 1, 5 } }) then
				usedLux[n] = true
				PutNear(P.majors[k], r, { { 3, 7 } })
				break
			end
		end
		PutNear(P.majors[k], strategic.RESOURCE_HORSES, { { 2, 5 } })
		PutNear(P.majors[k], strategic.RESOURCE_IRON, { { 2, 5 } })
	end

	-- The front: luxuries neither player has at home.
	local function Land(i) return P.land[i] and P.relief[i] < 2 end
	local belt = PlotsWhere(function(i)
		return Land(i) and P.zone[i] == 0 and P.near[i] >= 7 and math.abs(Distance(i, P.humans[1]) - Distance(i, P.humans[2])) <= 14
	end)
	local across = PlotsWhere(function(i) return Land(i) and P.zone[i] ~= 0 end)
	local types = 0
	for k, r in ipairs(lux) do
		if types >= 3 then break end
		if not usedLux[k] and Deal(belt, r, 1, 1) > 0 then
			Deal(across, r, 1, 1)
			usedLux[k] = true; types = types + 1
		end
	end
	-- The center: a cluster of deposits around the passes, mostly on flat ground by the
	-- open one. The passes themselves stay empty, and nothing lies within reach of
	-- the shared computer player's capital.
	local function Clear(i) return Land(i) and not NearMajor(i, 4) end
	local inCenter, openSide, center = {}, {}, {}
	if P.passes then
		for _, name in ipairs(PASSES) do
			for _, q in ipairs(P.passes[name]) do
				for _, i in ipairs(Ring(q, 2, 5)) do
					if P.zone[i] == 0 and Clear(i) then
						inCenter[i] = true
						if name == "open" and P.relief[i] == 0 then openSide[i] = true end
					end
				end
			end
		end
		openSide = PlotsWhere(function(i) return openSide[i] end)
		center = PlotsWhere(function(i) return inCenter[i] end)
	end
	-- One or two earlier resources, different from game to game, so the center matters before oil
	-- does. A larger center gets the second one, for about 7 deposits per 100 plots.
	local earlier = Shuffle({ "RESOURCE_IRON", "RESOURCE_NITER", "RESOURCE_COAL" })
	for _, name in ipairs({ earlier[1], #center >= 125 and earlier[2] or "none", "RESOURCE_OIL", "RESOURCE_ALUMINUM", "RESOURCE_URANIUM" }) do
		local r = strategic[name]
		if r then
			local n = Deal(openSide, r, 1, 1)
			if n == 0 then n = Deal(center, r, 1, 1) end
			if name == "RESOURCE_OIL" or name == "RESOURCE_ALUMINUM" or name == "RESOURCE_URANIUM" then
				if n == 0 then n = Deal(belt, r, 1, 1) end
				if n == 0 then n = DealNear(r, { { 8, 13 }, { 6, 16 }, { 4, 16 } }) and 1 or 0 end
				Need(n > 0, name)
				Deal(across, r, 1, 3)
			end
		end
	end

	-- Everywhere else, strategic resources get denser with distance from the nearest
	-- human. Each direction is filled on its own, so expanding any way pays off.
	local open = PlotsWhere(Land)
	local function Direction(i) -- 1 to the front, 2 away from it, 3 and 4 to the sides
		local t, s = ToTS(i)
		local ht, hs = ToTS(P.humans[P.group[i] % 2 == 1 and 1 or 2])
		local ahead, aside = math.abs(ht) - math.abs(t), s - hs
		if math.abs(aside) > math.abs(ahead) then return aside > 0 and 3 or 4 end
		return ahead > 0 and 1 or 2
	end
	local carry = { 0, 0, 0, 0 }
	for b, band in ipairs(RICHES) do
		local parts, held = { {}, {}, {}, {} }, { 0, 0, 0, 0 }
		for _, i in ipairs(open) do
			if P.near[i] >= band.from and P.near[i] <= band.to and not NearMajor(i, 3) and not inCenter[i] then
				local d = Direction(i)
				table.insert(parts[d], i)
				if P.placed[i] and strategic[P.placed[i]] then held[d] = held[d] + 1 end
			end
		end
		for d = 1, 4 do
			local want = (#parts[d] * band.density * amount / 100 - held[d]) / 2 + carry[d]
			local pairs_ = math.max(0, math.floor(want + 0.5))
			local bag = {}
			local done, tries = 0, 0
			while done < pairs_ and tries < pairs_ * 4 + 8 do
				tries = tries + 1
				if #bag == 0 then for _, name in ipairs(band.kinds) do bag[#bag + 1] = name end; Shuffle(bag) end
				local r = strategic[table.remove(bag)]
				if r then done = done + Deal(parts[d], r, 1, 2) end
			end
			carry[d] = Clamp(want - done, -1, 1)
		end
	end

	-- No direction with real room is left empty for either human. The other human gets
	-- the same resource at the same distance, wherever there is room.
	for k = 1, 2 do
		for d = 1, 4 do
			local room, count = {}, 0
			for _, i in ipairs(open) do
				if P.near[i] >= 6 and P.group[i] % 2 == k % 2 and Direction(i) == d then
					room[#room + 1] = i
					if P.placed[i] and strategic[P.placed[i]] then count = count + 1 end
				end
			end
			local fixed = #room < 30 or count > 0
			for _, i in ipairs(Shuffle(room)) do
				if fixed then break end
				for _, name in ipairs(EARLY) do
					local r = strategic[name]
					if not fixed and r and not NearMajor(i, 3) and Can(i, r, 1) then
						for _, j in ipairs(Shuffle(PlotsWhere(function(q)
							return Land(q) and P.group[q] % 2 ~= k % 2 and P.near[q] == P.near[i] and not NearMajor(q, 3)
						end))) do
							if Distance(i, j) >= 4 and Can(j, r, 1) then Put(i, r); Put(j, r); fixed = true; break end
						end
					end
				end
			end
		end
	end

	-- The rest of the land.
	local bag, quota = {}, {}
	for k, r in ipairs(bonus) do quota[k] = 0; for _ = 1, r.freq do bag[#bag + 1] = k end end
	for _ = 1, math.floor(#open / 28 * amount) do local k = bag[Rand(#bag) + 1]; quota[k] = quota[k] + 1 end
	for k, r in ipairs(bonus) do if quota[k] > 0 then Deal(open, r, quota[k], 2) end end

	-- Fish in the inland rivers: the same number in both rivers of a pair.
	if P.inlets and #P.inlets > 0 then
		local kinds = {}
		for _, r in ipairs(seaBonus) do if r.name == "RESOURCE_FISH" then kinds[1] = r end end -- fish give food, crabs only gold
		for pair = 1, #kinds > 0 and 2 or 0 do
			local own, least = {}, 999
			for _, q in ipairs(P.inlets) do
				if q.pair == pair then own[q.owner] = Shuffle(q.tiles); least = math.min(least, #q.tiles) end
			end
			if own[1] and own[2] then
				for _ = 1, math.floor(least * FISH_SHARE * amount + 0.5) do
					local spot = {}
					for k = 1, 2 do
						for _, i in ipairs(own[k]) do if Can(i, kinds[1]) then spot[k] = i; break end end
					end
					if spot[1] and spot[2] then Put(spot[1], kinds[1]); Put(spot[2], kinds[1]) end
				end
			end
		end
	end

	-- For the log: deposits on each human's side, by distance. They should match closely.
	P.riches = {}
	for n, reach in ipairs({ 5, 8, 12, 16, 999 }) do
		local sum = { 0, 0 }
		for i = 0, N - 1 do
			if P.placed[i] and strategic[P.placed[i]] and P.near[i] <= reach then
				local k = P.group[i] % 2 == 1 and 1 or 2
				sum[k] = sum[k] + 1
			end
		end
		P.riches[n] = { reach, sum[1], sum[2] }
	end

	-- The sea.
	local sea = PlotsWhere(function(i) return P.shallow[i] and not P.inlet[i] end)
	for k = 1, math.min(2, #seaLux) do Deal(sea, seaLux[k], 2, 1) end
	local fish = 0
	for _, r in ipairs(seaBonus) do fish = fish + r.sea end
	for _, r in ipairs(seaBonus) do Deal(sea, r, math.floor(#sea / 30 * amount * r.sea / fish + 0.5), 1) end
end

------------------------------------------------------------------------------
-- Coastal lowlands and villages
------------------------------------------------------------------------------
local function StampLowlands()
	if TerrainBuilder.AddCoastalLowland == nil then return end
	local list = PlotsWhere(function(i)
		return P.land[i] and P.relief[i] == 0 and Plot(i):IsCoastalLand() and not Plot(i):IsNaturalWonder() and P.near[i] > 1
	end)
	local wanted, used, chosen = math.floor(#list * 0.175), {}, {}
	DealPairs(list, wanted, function(i) return not used[i] end, function(i) used[i] = true; chosen[#chosen + 1] = i end)
	for k, i in ipairs(chosen) do
		TerrainBuilder.AddCoastalLowland(i, math.floor((math.floor((k - 1) / 2) * 2) * 3 / math.max(1, #chosen))) -- 0 floods first, 2 last
	end
end

local function StampVillages()
	if GameConfiguration.GetValue("GAME_NO_GOODY_HUTS") == true then return end
	for row in GameInfo.Improvements() do
		if row.Goody and row.TilesPerGoody ~= nil then
			local spots = PlotsWhere(function(i)
				if not P.land[i] or P.relief[i] == 2 or P.placed[i] or P.bank[i] or NearMajor(i, 4) then return false end
				for _, c in ipairs(P.cities) do if Distance(i, c) < 3 then return false end end
				return true
			end)
			local placed = {}
			DealPairs(spots, math.floor(#spots / row.TilesPerGoody / 2 + 0.5), function(i)
				for _, q in ipairs(placed) do if Distance(i, q) < 5 then return false end end
				return ImprovementBuilder.CanHaveImprovement(Plot(i), row.Index, -1)
			end, function(i)
				ImprovementBuilder.SetImprovementType(Plot(i), row.Index, -1); placed[#placed + 1] = i
			end)
		end
	end
end

------------------------------------------------------------------------------
-- Players
------------------------------------------------------------------------------
-- No other map script we found asks a player's setup entry whether it is human, so a game that lacks the question
-- there must not stop the map. The player itself is asked too. The answer is the same on every computer.
local function IsHuman(id)
	for _, who in ipairs({ PlayerConfigurations[id], Players[id] }) do
		local ok, human = pcall(function() return who:IsHuman() end)
		if ok and human then return true end
	end
	return false
end

local function ReadPlayers()
	local humans, others, spectators = {}, {}, {}
	local ids = PlayerManager.GetAliveMajorIDs()
	for _, id in ipairs(ids) do
		local config = PlayerConfigurations[id]
		if config:GetLeaderTypeName() == "LEADER_SPECTATOR" then spectators[#spectators + 1] = id
		elseif IsHuman(id) then humans[#humans + 1] = id
		else others[#others + 1] = id end
	end
	-- The rivals are the first two humans. In a solo test the first computer player fills in.
	while #humans < 2 and #others > 0 do humans[#humans + 1] = table.remove(others, 1) end
	while #humans > 2 do table.insert(others, 1, table.remove(humans)) end

	-- Sort city-states by kind, so that a balanced pair is the same kind where possible.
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
	local sites = { P.humans[1], P.humans[2] }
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
	local reach = Reachable(P.humans[1])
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

	-- P.cities holds balanced pairs next to each other, and at most one single for an odd count.
	local spots, single = {}, nil
	if #P.cities % 2 == 1 then single = P.singleCity end
	for _, q in ipairs(P.cities) do if q ~= single then spots[#spots + 1] = q end end
	if single then spots[#spots + 1] = single end
	for k, id in ipairs(minors) do Start(id, spots[k] or Furthest()) end
	for k, id in ipairs(spectators) do Start(id, k) end
end

------------------------------------------------------------------------------
-- Final report, written to the log. Both computers should print the same lines.
------------------------------------------------------------------------------
local function Audit()
	print("RIVALS audit: direction", P.layout, "attempt", P.attempt, "penalty", P.penalty, "missing resources", table.concat(P.missing, ", "))
	for _, f in ipairs(P.fairness) do
		print("RIVALS fairness:", f[1], f[2], "against", f[3], (f[4] <= f[5]) and "ok" or "OVER THE LIMIT")
	end
	for _, f in ipairs(P.riches) do
		print("RIVALS strategic deposits within", f[1], "tiles:", f[2], "against", f[3], (math.abs(f[2] - f[3]) <= 3) and "ok" or "OVER THE LIMIT")
	end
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
	BuildPlan(MapConfiguration.GetValue("RivalsLayout") or LAYOUT_RANDOM, #others, #minors)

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
