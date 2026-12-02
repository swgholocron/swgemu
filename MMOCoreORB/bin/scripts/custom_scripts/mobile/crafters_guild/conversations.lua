-- Conversations for the Crafting Guild. Handlers live in custom_scripts/screenplays/crafters_guild/crafters_guild_convos.lua

-- Trainers: the stock trainer conversation with the Crafting Guild handler on top.
createTrainerConversationTemplate("craftingGuildTradesmasterConvoTemplate", "trainer_craftingguild_tradesmaster", "craftingGuildTrainerConvoHandler")
createTrainerConversationTemplate("craftingGuildQuartermasterConvoTemplate", "trainer_craftingguild_quartermaster", "craftingGuildTrainerConvoHandler")
createTrainerConversationTemplate("craftingGuildElderConvoTemplate", "trainer_craftingguild_elder", "craftingGuildTrainerConvoHandler")

---------------------------------------------------------------------------
-- Ossa Tarlen, retired Jedi Service Corps quartermaster (the recruiter)
---------------------------------------------------------------------------
craftingGuildRecruiterConvoTemplate = ConvoTemplate:new {
	initialScreen = "",
	templateType = "Lua",
	luaClassHandler = "craftingGuildRecruiterConvoHandler",
	screens = {}
}

guild_rec_not_ready = ConvoScreen:new {
	id = "not_ready",
	customDialogText = "Mind the crates, friend. I keep a little shop of odds and ends now. Nothing for sale that you'd need... not yet. Finish what brought you to this village, and we'll talk.",
	stopConversation = "true",
	options = {}
}
craftingGuildRecruiterConvoTemplate:addScreen(guild_rec_not_ready);

guild_rec_recruited = ConvoScreen:new {
	id = "recruited",
	customDialogText = "You already carry the Guild's word. The Tradesmaster is just across the plaza. Go on; I'm too old to repeat myself.",
	stopConversation = "true",
	options = {}
}
craftingGuildRecruiterConvoTemplate:addScreen(guild_rec_recruited);

guild_rec_intro = ConvoScreen:new {
	id = "intro",
	customDialogText = "So the village has finished with you. I can see it in how you stand. Sit a moment. Do you know what happened to the Force-sensitive children the Jedi didn't choose?",
	stopConversation = "false",
	options = {
		{"Tell me.", "corps"},
		{"Who are you?", "who"},
		{"Not now.", "goodbye"}
	}
}
craftingGuildRecruiterConvoTemplate:addScreen(guild_rec_intro);

guild_rec_who = ConvoScreen:new {
	id = "who",
	customDialogText = "Ossa Tarlen. Once a quartermaster of the Jedi Service Corps, now an old woman who sells rope. The Order never thought me strong enough for a lightsaber. They were right. But they trusted me with everything else.",
	stopConversation = "false",
	options = {
		{"The Service Corps?", "corps"},
		{"Goodbye.", "goodbye"}
	}
}
craftingGuildRecruiterConvoTemplate:addScreen(guild_rec_who);

guild_rec_corps = ConvoScreen:new {
	id = "corps",
	customDialogText = "They went to the Service Corps. Farmers on Bandomeer, healers, surveyors. And quartermasters, like me, who fed and armed and housed them all. When the Purge came, the Corps scattered. Some of us kept working. We call ourselves the Crafting Guild now.",
	stopConversation = "false",
	options = {
		{"What does the Guild do?", "guild"},
		{"Goodbye.", "goodbye"}
	}
}
craftingGuildRecruiterConvoTemplate:addScreen(guild_rec_corps);

guild_rec_guild = ConvoScreen:new {
	id = "guild",
	customDialogText = "We make things. All things. A Guild crafter learns every trade: armor and blades, droids and starships, bread and cloth, homes and storefronts. It is a hard road, and it begins with a merchant's ledger. Will you walk it?",
	stopConversation = "false",
	options = {
		{"I'll walk it.", "accept"},
		{"Not today.", "goodbye"}
	}
}
craftingGuildRecruiterConvoTemplate:addScreen(guild_rec_guild);

guild_rec_accept = ConvoScreen:new {
	id = "accept",
	customDialogText = "Good. I'll send word. Go to the Crafting Guild Tradesmaster across the plaza, and bring proof that you've mastered the merchant's trade. The Tradesmaster will tell you the rest. Fair warning: the Guild asks for everything.",
	stopConversation = "true",
	options = {}
}
craftingGuildRecruiterConvoTemplate:addScreen(guild_rec_accept);

guild_rec_goodbye = ConvoScreen:new {
	id = "goodbye",
	customDialogText = "Then go well. My stall isn't going anywhere, and neither am I.",
	stopConversation = "true",
	options = {}
}
craftingGuildRecruiterConvoTemplate:addScreen(guild_rec_goodbye);

addConversationTemplate("craftingGuildRecruiterConvoTemplate", craftingGuildRecruiterConvoTemplate);
