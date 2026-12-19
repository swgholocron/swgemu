-- What Vorsk Talar tells a bidder who asks about a lot (auction.lua, the examine window). Each loot group has a fallback
-- description (used when the game has none for the item) and a few stories of how the goods reached the black market;
-- an item always gets the same story (picked by its template name). "%s" is replaced by the item's name.
HydianAuctionStories = {
	["Legendary weapon"] = {
		desc = "A weapon of the kind only the deadliest creatures and bosses ever carry. Nobody sells these openly.",
		stories = {
			"A salvage crew I won't name pried the %s out of the grip of something that did not want to let go of it. They sold it to me before the shaking stopped. I ask no more questions than that.",
			"A bounty hunter owed me a favor and a larger debt. He paid the debt with the %s. Where he found it, he never said, and he has stopped answering my messages.",
			"The %s turned up in a crate of scrap bound for the smelters. A dockhand noticed it, I noticed the dockhand, and now it is mine to sell.",
			"Three crews went after the beast that guarded the %s. One crew came back. They brought it straight to me, because I pay on the spot and I don't write anything down.",
		},
	},
	["Elite lightsaber schematic"] = {
		desc = "Lightsaber knowledge that was never meant to leave the places it was found.",
		stories = {
			"These pages came out of a ruined enclave, taken by people who knew exactly what they were looking for. I found the %s wrapped in oilcloth, untouched by the rot all around it.",
			"An old crafter traded me the %s for passage off-world. He says his hands shake too much to use it now. I say his debts shake more.",
			"I won the %s in a card game aboard a freighter that no longer exists. The other players had better hands. I had a better exit.",
			"It was sewn into the lining of a dead courier's coat. That %s outlasted the courier, the coat, and the people who wanted both.",
		},
	},
	["Walker deed"] = {
		desc = "Ownership papers for a war walker, the kind of machine armies lose sleep over.",
		stories = {
			"The %s deed came out of a wrecked depot on a world where nobody is supposed to be digging. The walker itself was already gone. The papers were not.",
			"A quartermaster with expensive habits sold me the %s deed and swore the walker was 'surplus.' Nothing in that depot was surplus.",
			"The %s deed was the prize in a salvage auction that ended with three bidders in the infirmary. I was the fourth bidder. I was not in the room.",
			"I took the %s deed as payment from a smuggler who had nowhere left to park a walker. I have no idea where it is. That is the buyer's problem now.",
		},
	},
	["Jedi robe"] = {
		desc = "A robe with a past. The cloth remembers who wore it.",
		stories = {
			"I found the %s folded in the bottom of a locker at a temple that nobody maintains anymore. The dust on it was older than the Empire.",
			"A pilgrim sold me the %s to pay for a ship out. She would not look at it while I counted her credits.",
			"I won't say whose shoulders the %s hung from last. I will say that whoever it was left in a hurry, and left the robe.",
			"It came off a crashed transport in a crate marked 'linens.' Nothing else in that crate was linens. The best of it was the %s.",
		},
	},
	["Named crystal"] = {
		desc = "A Force crystal with a name, and a history that follows it from owner to owner.",
		stories = {
			"The crystal called %s changed hands six times before it reached me, and three of those people are no longer around to ask. The crystal was warm every time I touched it.",
			"A prospector dug %s out of a cave that collapsed behind him on the way out. He was very happy to be rid of it, and I was happy to pay him almost nothing.",
			"They say %s hums when its owner is in danger. I have held it for weeks and it has only ever hummed at me.",
			"It was taken from a dead man's belt pouch. Of everything in it, %s was the only thing he had not already sold.",
		},
	},
}

HydianAuctionStoryNote = "Stats listed are the item's base values. Goods from the black market can turn up with extra bonuses."
