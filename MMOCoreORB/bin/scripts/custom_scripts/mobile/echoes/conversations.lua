-- Conversations for the Echoes unlock. Handlers live in custom_scripts/screenplays/echoes/echoes_convos.lua

---------------------------------------------------------------------------
-- Tolan Vey, the Archivist (Dantooine Jedi Temple ruins)
---------------------------------------------------------------------------
echoesArchivistConvoTemplate = ConvoTemplate:new {
	initialScreen = "",
	templateType = "Lua",
	luaClassHandler = "echoesArchivistConvoHandler",
	screens = {}
}

echoes_arch_quiet = ConvoScreen:new {
	id = "quiet",
	customDialogText = "These ruins hold only memories now, traveler. Walk carefully; the stones are older than they look.",
	stopConversation = "true",
	options = {}
}
echoesArchivistConvoTemplate:addScreen(echoes_arch_quiet);

echoes_arch_not_ready = ConvoScreen:new {
	id = "not_ready",
	customDialogText = "Hm. The Force is quiet around you... for now. Go out into the galaxy. Master a craft, a weapon, a calling. When you have, come back and stand here again.",
	stopConversation = "true",
	options = {}
}
echoesArchivistConvoTemplate:addScreen(echoes_arch_not_ready);

echoes_arch_intro = ConvoScreen:new {
	id = "intro",
	customDialogText = "You came here without knowing why, didn't you? Most do. They say they were passing by. Nobody passes by Dantooine.",
	stopConversation = "false",
	options = {
		{"What is this place?", "lore"},
		{"Why are you staring at me?", "offer"},
		{"I was just passing by.", "goodbye"}
	}
}
echoesArchivistConvoTemplate:addScreen(echoes_arch_intro);

echoes_arch_lore = ConvoScreen:new {
	id = "lore",
	customDialogText = "A Jedi enclave, once. I kept its records before the Purge. Most of what I guarded was burned. Most. One of the Masters, Ilyra Venn, carried something out of here the night the clones turned. A holocron. She broke it apart rather than let them read it.",
	stopConversation = "false",
	options = {
		{"What was in it?", "offer"},
		{"Sad story. Goodbye.", "goodbye"}
	}
}
echoesArchivistConvoTemplate:addScreen(echoes_arch_lore);

echoes_arch_offer = ConvoScreen:new {
	id = "offer",
	customDialogText = "Because this has been silent in my hands for twenty years, and it started humming the moment you walked up the steps. It is the core of Ilyra's holocron. Six more pieces are out there. Take it. Follow where it pulls.",
	stopConversation = "false",
	options = {
		{"I'll take it.", "give_core"},
		{"Not today.", "goodbye"}
	}
}
echoesArchivistConvoTemplate:addScreen(echoes_arch_offer);

echoes_arch_give_core = ConvoScreen:new {
	id = "give_core",
	customDialogText = "Hold it and attune to it. It will tell you which way to walk, and it grows warmer the closer you get. When it burns, you are standing on top of what it wants. If you lose the way, hold it close and listen; she still talks, in her fashion. Some of the shards will not be alone. Be ready.",
	stopConversation = "true",
	options = {}
}
echoesArchivistConvoTemplate:addScreen(echoes_arch_give_core);

echoes_arch_account_offer = ConvoScreen:new {
	id = "account_offer",
	customDialogText = "Wait. The core already knows you. Someone close to you carried it home once, and it remembers the way. The shards will gather to you on their own. Only the last one is still held by a living hand.",
	stopConversation = "false",
	options = {
		{"Then I'll finish it.", "give_assembled"},
		{"Not today.", "goodbye"}
	}
}
echoesArchivistConvoTemplate:addScreen(echoes_arch_account_offer);

echoes_arch_give_assembled = ConvoScreen:new {
	id = "give_assembled",
	customDialogText = "Six echoes, already joined. Attune to it and it will lead you to Oren Kaal. Be patient with him.",
	stopConversation = "true",
	options = {}
}
echoesArchivistConvoTemplate:addScreen(echoes_arch_give_assembled);

echoes_arch_in_progress = ConvoScreen:new {
	id = "in_progress",
	customDialogText = "The core is still humming. Follow it.",
	stopConversation = "false",
	options = {
		{"I've lost the holocron core.", "replace_core"},
		{"Goodbye.", "goodbye"}
	}
}
echoesArchivistConvoTemplate:addScreen(echoes_arch_in_progress);

echoes_arch_replace_core = ConvoScreen:new {
	id = "replace_core",
	customDialogText = "Lost? No. It came back to me, the way it always does. Here. Try to hold on to it this time.",
	stopConversation = "true",
	options = {}
}
echoesArchivistConvoTemplate:addScreen(echoes_arch_replace_core);

echoes_arch_still_have = ConvoScreen:new {
	id = "still_have",
	customDialogText = "You are still carrying it. Look again; it is quieter than you think.",
	stopConversation = "true",
	options = {}
}
echoesArchivistConvoTemplate:addScreen(echoes_arch_still_have);

echoes_arch_inventory_full = ConvoScreen:new {
	id = "inventory_full",
	customDialogText = "Your hands are full. Make some room in your inventory and come back.",
	stopConversation = "true",
	options = {}
}
echoesArchivistConvoTemplate:addScreen(echoes_arch_inventory_full);

echoes_arch_complete = ConvoScreen:new {
	id = "complete",
	customDialogText = "The holocron is whole again. I never thought I would live to say that. Ilyra would be proud of you.",
	stopConversation = "true",
	options = {}
}
echoesArchivistConvoTemplate:addScreen(echoes_arch_complete);

echoes_arch_goodbye = ConvoScreen:new {
	id = "goodbye",
	customDialogText = "May the Force guide you, whether you believe in it or not.",
	stopConversation = "true",
	options = {}
}
echoesArchivistConvoTemplate:addScreen(echoes_arch_goodbye);

addConversationTemplate("echoesArchivistConvoTemplate", echoesArchivistConvoTemplate);

---------------------------------------------------------------------------
-- Oren Kaal, the Hermit (Dantooine)
---------------------------------------------------------------------------
echoesHermitConvoTemplate = ConvoTemplate:new {
	initialScreen = "",
	templateType = "Lua",
	luaClassHandler = "echoesHermitConvoHandler",
	screens = {}
}

echoes_herm_go_away = ConvoScreen:new {
	id = "go_away",
	customDialogText = "Leave an old man to his regrets.",
	stopConversation = "true",
	options = {}
}
echoesHermitConvoTemplate:addScreen(echoes_herm_go_away);

echoes_herm_first_meet = ConvoScreen:new {
	id = "first_meet",
	customDialogText = "Six shards. Humming in your pack like a hive. She sent you, didn't she? Of course she did. I've held the last piece for twenty years because I couldn't bear to finish what she started. If you want it, you'll prove you're more than a fragment-hunter.",
	stopConversation = "false",
	options = {
		{"What do I have to do?", "trials"}
	}
}
echoesHermitConvoTemplate:addScreen(echoes_herm_first_meet);

-- Options on this screen are rebuilt by the handler so only unfinished trials show.
echoes_herm_trials = ConvoScreen:new {
	id = "trials",
	customDialogText = "Three trials. Restraint. Compassion. Perception. They're the only three things she ever tried to teach me. Pass them, and the shard is yours.",
	stopConversation = "false",
	options = {
		{"The Trial of Restraint.", "start_restraint"},
		{"The Trial of Compassion.", "start_compassion"},
		{"The Trial of Perception.", "start_perception"},
		{"Not yet.", "later"}
	}
}
echoesHermitConvoTemplate:addScreen(echoes_herm_trials);

echoes_herm_start_restraint = ConvoScreen:new {
	id = "start_restraint",
	customDialogText = "Someone's coming to see you. Whatever happens, stay close until I call you back.",
	stopConversation = "true",
	options = {}
}
echoesHermitConvoTemplate:addScreen(echoes_herm_start_restraint);

echoes_herm_start_compassion = ConvoScreen:new {
	id = "start_compassion",
	customDialogText = "Someone's hurt, not far from here. Go to them.",
	stopConversation = "true",
	options = {}
}
echoesHermitConvoTemplate:addScreen(echoes_herm_start_compassion);

echoes_herm_start_perception = ConvoScreen:new {
	id = "start_perception",
	customDialogText = "Close your eyes. I'm clouding your sight. Somewhere nearby I've buried my old lightsaber hilt. Use the holocron. You have five minutes.",
	stopConversation = "true",
	options = {}
}
echoesHermitConvoTemplate:addScreen(echoes_herm_start_perception);

-- Text replaced by the handler with the time left.
echoes_herm_cooldown = ConvoScreen:new {
	id = "cooldown",
	customDialogText = "Not yet. Come back later.",
	stopConversation = "true",
	options = {}
}
echoesHermitConvoTemplate:addScreen(echoes_herm_cooldown);

echoes_herm_trial_active = ConvoScreen:new {
	id = "trial_active",
	customDialogText = "You're in the middle of a trial. Finish it.",
	stopConversation = "true",
	options = {}
}
echoesHermitConvoTemplate:addScreen(echoes_herm_trial_active);

echoes_herm_all_passed = ConvoScreen:new {
	id = "all_passed",
	customDialogText = "Enough. You've shown me what she would have seen in you. Here. I should have let go of this a long time ago.",
	stopConversation = "false",
	options = {
		{"Take the last shard.", "reveal"}
	}
}
echoesHermitConvoTemplate:addScreen(echoes_herm_all_passed);

echoes_herm_reveal = ConvoScreen:new {
	id = "reveal",
	customDialogText = "Seven pieces. Hold them together, and listen.",
	stopConversation = "true",
	options = {}
}
echoesHermitConvoTemplate:addScreen(echoes_herm_reveal);

echoes_herm_done = ConvoScreen:new {
	id = "done",
	customDialogText = "She'd have liked you. Go on. The rest will find you.",
	stopConversation = "true",
	options = {}
}
echoesHermitConvoTemplate:addScreen(echoes_herm_done);

echoes_herm_later = ConvoScreen:new {
	id = "later",
	customDialogText = "I'm not going anywhere. I never have.",
	stopConversation = "true",
	options = {}
}
echoesHermitConvoTemplate:addScreen(echoes_herm_later);

addConversationTemplate("echoesHermitConvoTemplate", echoesHermitConvoTemplate);

---------------------------------------------------------------------------
-- Trial of Compassion: the wounded stranger
---------------------------------------------------------------------------
echoesWoundedConvoTemplate = ConvoTemplate:new {
	initialScreen = "",
	templateType = "Lua",
	luaClassHandler = "echoesWoundedConvoHandler",
	screens = {}
}

-- Text replaced by the handler per variant.
echoes_wound_plea = ConvoScreen:new {
	id = "plea",
	customDialogText = "Please... help me.",
	stopConversation = "false",
	options = {
		{"Let me see that wound.", "helped"},
		{"I'll take that crate off your hands.", "took"},
		{"Not my problem.", "walked"}
	}
}
echoesWoundedConvoTemplate:addScreen(echoes_wound_plea);

echoes_wound_helped = ConvoScreen:new {
	id = "helped",
	customDialogText = "You... you stayed. Thank you. I'll be all right now. I don't have anything to give you, I'm sorry.",
	stopConversation = "true",
	options = {}
}
echoesWoundedConvoTemplate:addScreen(echoes_wound_helped);

echoes_wound_took = ConvoScreen:new {
	id = "took",
	customDialogText = "No... please...",
	stopConversation = "true",
	options = {}
}
echoesWoundedConvoTemplate:addScreen(echoes_wound_took);

echoes_wound_walked = ConvoScreen:new {
	id = "walked",
	customDialogText = "...",
	stopConversation = "true",
	options = {}
}
echoesWoundedConvoTemplate:addScreen(echoes_wound_walked);

echoes_wound_not_yours = ConvoScreen:new {
	id = "not_yours",
	customDialogText = "Please... I'm waiting for someone.",
	stopConversation = "true",
	options = {}
}
echoesWoundedConvoTemplate:addScreen(echoes_wound_not_yours);

addConversationTemplate("echoesWoundedConvoTemplate", echoesWoundedConvoTemplate);
