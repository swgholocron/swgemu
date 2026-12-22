-- Resource crate variants: the stock resource deed (veteran_reward/resource) with the amount in the template name.
-- ResourceDeedSuiCallback reads the number out of "resource_<amount>.iff", so each one gives that many units of the
-- resource the player picks. They share the stock client template, so no client files are needed.
object_tangible_veteran_reward_resource_2500 = object_tangible_veteran_reward_shared_resource:new {
	gameObjectType = 8388614
}
ObjectTemplates:addTemplate(object_tangible_veteran_reward_resource_2500, "object/tangible/veteran_reward/resource_2500.iff")

object_tangible_veteran_reward_resource_10000 = object_tangible_veteran_reward_shared_resource:new {
	gameObjectType = 8388614
}
ObjectTemplates:addTemplate(object_tangible_veteran_reward_resource_10000, "object/tangible/veteran_reward/resource_10000.iff")

object_tangible_veteran_reward_resource_100000 = object_tangible_veteran_reward_shared_resource:new {
	gameObjectType = 8388614
}
ObjectTemplates:addTemplate(object_tangible_veteran_reward_resource_100000, "object/tangible/veteran_reward/resource_100000.iff")
