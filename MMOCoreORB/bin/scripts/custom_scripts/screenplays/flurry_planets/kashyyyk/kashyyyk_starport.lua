-- Kachirho Starport. The starport building carries its own ticket terminal inside (cell 1) and a ticket collector outside,
-- but its shuttle child never spawned, so there is no landing shuttle. This adds a ticket terminal next to the ticket
-- collector outside and the shuttle on the roof, laid out like the stock outpost starports (shuttle 7 m above the
-- building's origin). Nothing here is saved: it is placed again each time the server starts.
KashyyykStarportScreenPlay = ScreenPlay:new {
	numberOfActs = 1,

	screenplayName = "KashyyykStarportScreenPlay"
}

registerScreenPlay("KashyyykStarportScreenPlay", true)

function KashyyykStarportScreenPlay:start()
	if (isZoneEnabled("kashyyyk")) then
		self:spawnSceneObjects()
	end
end

function KashyyykStarportScreenPlay:spawnSceneObjects()
	-- the ticket collector (a saved object) moves to x -654 z 19 y -137; the terminal goes 2 m east of it and the
	-- Hydian Crossroads shuttle pilot 2 m east of the terminal (see hydian_crossroads/starports.lua)
	local pCollector = getSceneObject(18910793)

	if (pCollector ~= nil) then
		SceneObject(pCollector):teleport(-654, 19, -137, 0)
	else
		printf("KashyyykStarport: ticket collector 18910793 not found\n")
	end

	local pTerminal = spawnSceneObject("kashyyyk", "object/tangible/terminal/terminal_travel.iff", -652, 19, -137, 0, 1, 0, 0, 0)

	if (pTerminal == nil) then
		printf("KashyyykStarport: could not place the ticket terminal\n")
	end

	-- the starport building's origin is at x -669.73, y -148.48; stock outposts hold the shuttle 7 m above it
	local pShuttle = spawnSceneObject("kashyyyk", "object/creature/npc/theme_park/player_transport.iff", -669.73, 25.85, -148.48, 0, 0.707107, 0, 0.707107, 0)

	if (pShuttle == nil) then
		printf("KashyyykStarport: could not place the shuttle\n")
	else
		printf("KashyyykStarport: shuttle %d placed\n", SceneObject(pShuttle):getObjectID())
	end
end
