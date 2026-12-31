-- The Creature Survey Tool schematic is in the Artisan survey skill group, but skill schematics are only granted when the
-- skill is learned. Artisans who already had it get the schematic at login: anyone who knows the Flora Survey Tool schematic.
CreatureSurveyTool = { }

CreatureSurveyTool.flora = "object/draft_schematic/item/item_survey_tool_flora.iff"
CreatureSurveyTool.creature = "object/draft_schematic/item/item_survey_tool_creature.iff"

function CreatureSurveyTool:playerLoggedIn(pPlayer)
	if (pPlayer == nil) then
		return
	end

	local pGhost = CreatureObject(pPlayer):getPlayerObject()

	if (pGhost == nil) then
		return
	end

	local ghost = PlayerObject(pGhost)

	if (ghost:hasSchematic(self.flora) and not ghost:hasSchematic(self.creature)) then
		ghost:addRewardedSchematic(self.creature, 2, -1, true)
	end
end
