PlayerTriggers = { }

function PlayerTriggers:playerLoggedIn(pPlayer)
	if (pPlayer == nil) then
		return
	end
	ServerEventAutomation:playerLoggedIn(pPlayer)
	BestineElection:playerLoggedIn(pPlayer)
	CampModules:playerLoggedIn(pPlayer)
	CreatureSurveyTool:playerLoggedIn(pPlayer)
	if (GalacticSeason ~= nil) then
		GalacticSeason:playerLoggedIn(pPlayer)
	end
	if (ChallengeTrials ~= nil) then
		ChallengeTrials:playerLoggedIn(pPlayer)
	end
end

function PlayerTriggers:playerLoggedOut(pPlayer)
	if (pPlayer == nil) then
		return
	end
	ServerEventAutomation:playerLoggedOut(pPlayer)
end
