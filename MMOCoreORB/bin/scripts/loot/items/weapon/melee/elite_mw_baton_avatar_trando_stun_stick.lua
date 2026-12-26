--Ported from Bloodfin.Net client assets (holocron2.tre), elite weapon/armor loot pass.

elite_mw_baton_avatar_trando_stun_stick = {
	minimumLevel = 0,
	maximumLevel = -1,
	customObjectName = "baton avatar trando stun stick",
	directObjectTemplate = "object/weapon/melee/baton_avatar_trando_stun_stick.iff",
	craftingValues = {
		{"mindamage",130,169,0},
		{"maxdamage",254,330,0},
		{"attackspeed",4,4,2},
		{"attackhealthcost",0,0,0},
		{"attackactioncost",0,0,0},
		{"attackmindcost",0,0,0},
	},
	customizationStringNames = {},
	customizationValues = {}
}

addLootItemTemplate("elite_mw_baton_avatar_trando_stun_stick", elite_mw_baton_avatar_trando_stun_stick)
