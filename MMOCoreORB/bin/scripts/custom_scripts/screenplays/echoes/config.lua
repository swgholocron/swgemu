-- Tuning for the Echoes unlock. Times are in seconds.

EchoesConfig = {
	-- Mastered professions (master badges) needed before the Archivist will talk.
	minMasterProfessions = 1,

	-- Players who already glow (badges, GM, older unlock) may still do the hunt for the reward item.
	cosmeticForGlowing = true,

	attuneCooldown = 20,
	encounterTimeout = 15 * 60,

	-- Cooldown after failing Restraint or Compassion. Perception can be retried right away.
	trialCooldown = 60 * 60,
	restraintDuration = 60,
	perceptionTime = 5 * 60,
	compassionCredits = 2500,

	archivist = { planet = "dantooine", x = 4195, y = 5286, heading = 0 },

	-- Campfire with roasting spits this many meters in front of the Archivist (0 to turn it off).
	archivistCampfireDistance = 1.5,
	hermit = { planet = "dantooine", x = -5380, y = 1395, heading = 90 },

	-- radius: how close Attune has to be to wake the site.
	-- type: find (just arrive), dig (fine hot/cold search), darkecho, witch, ambush (fights).
	shards = {
		{ key = "memory", bit = 2,  planet = "yavin4",   x = -6464, y = 7355, radius = 40, type = "find" },
		{ key = "shadow", bit = 4,  planet = "yavin4",   x = 5056,  y = 5537, radius = 70, type = "darkecho" },
		{ key = "sands",  bit = 8,  planet = "tatooine", x = -6173, y = 5887, radius = 50, type = "dig" },
		{ key = "witch",  bit = 16, planet = "dathomir", x = 5684,  y = 1918, radius = 60, type = "witch" },
		{ key = "pod",    bit = 32, planet = "lok",      x = 6057,  y = 5149, radius = 50, type = "ambush" },
	},

	-- What "Listen" on the holocron says about the next target. Vague on purpose.
	clues = {
		memory = "Where I first learned to listen, the trees are older than the Republic. Their roots have swallowed the stones of a Jedi house, far to the north and west of that green moon.",
		shadow = "Light hides best in the shadow of the fallen. On the jungle moon, the temple of the one who fell to the dark still stands in the north and east. Something there remembers me.",
		sands = "Two suns watched my pod burn. The dunes of the far northwest, near the edge of the world, swallowed what fell from the sky.",
		witch = "On the red world, a ship that will never fly again lies broken in the east, where the witches hunt.",
		pod = "Fire and frozen stone. My last ship sleeps in the far northeast of that broken world, where nothing grows.",
		hermit = "Oren never left the grasslands. Where the sky once fell burning, far to the west, he still waits.",
	},

	-- Waypoint added the first time the player speaks with Oren Kaal.
	orenWaypoint = true,

	-- What Attune says when the next target is on another planet.
	planetHints = {
		corellia = "toward the green hills of Corellia",
		dantooine = "toward the quiet grasslands of Dantooine",
		dathomir = "toward a red world ruled by witches",
		endor = "toward a forest moon",
		lok = "toward a world of fire and broken stone",
		naboo = "toward the lakes of Naboo",
		rori = "toward the swamps of Rori",
		talus = "toward Talus",
		tatooine = "toward a desert world under two suns",
		yavin4 = "toward a jungle moon and its old temples",
	},
}
