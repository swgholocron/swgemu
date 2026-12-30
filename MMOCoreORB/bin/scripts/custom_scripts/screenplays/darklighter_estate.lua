-- Darklighter estate (Tatooine): Forsaken Force Drifters spread around the grounds, far enough apart that a player
-- fights one at a time unless they wander into the next one's area.
darklighter_estate = ScreenPlay:new {
	numberOfActs = 1,
	planet = "tatooine",
	centerX = -715,
	centerY = -6685,
	ringRadius = 90,
	drifters = 5,
	respawn = 600
}

registerScreenPlay("darklighter_estate", true)

function darklighter_estate:start()
	if (not isZoneEnabled(self.planet)) then
		return
	end

	for i = 0, self.drifters - 1 do
		local angle = math.rad(i * (360 / self.drifters))
		local x = self.centerX + math.cos(angle) * self.ringRadius
		local y = self.centerY + math.sin(angle) * self.ringRadius
		local point = getSpawnPoint(self.planet, x, y, 0, 15)

		if (point ~= nil) then
			spawnMobile(self.planet, "estate_force_drifter", self.respawn, point[1], point[2], point[3], getRandomNumber(0, 359), 0)
		end
	end
end
