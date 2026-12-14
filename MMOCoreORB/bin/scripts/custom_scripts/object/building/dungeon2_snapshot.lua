-- Server templates for the rest of the dungeon2 world snapshot (the client's copy from mtg_patch_023.tre, which the
-- server now loads so the Hydian Crossroads station matches the client). The client already has these buildings; without
-- a server template each one logged "Failed to create snapshot object" plus a stack trace at every startup. Nothing
-- uses them yet: they are the NGE heroic instances, the Meatlump bunker, the NPE stations and some Kashyyyk walls.
-- Buildings must say publicStructure = 1 (stock templates get it from base_building.lua): a building without it is
-- private, and the server ejects every player who isn't staff and shuts its rooms to them.

object_building_heroic_shared_axkva_min_lair = SharedBuildingObjectTemplate:new {
	clientTemplateFileName = "object/building/heroic/shared_axkva_min_lair.iff"
}

ObjectTemplates:addClientTemplate(object_building_heroic_shared_axkva_min_lair, "object/building/heroic/shared_axkva_min_lair.iff")

object_building_heroic_axkva_min_lair = object_building_heroic_shared_axkva_min_lair:new {
	publicStructure = 1,
}

ObjectTemplates:addTemplate(object_building_heroic_axkva_min_lair, "object/building/heroic/axkva_min_lair.iff")

object_building_heroic_shared_exar_kun_tomb = SharedBuildingObjectTemplate:new {
	clientTemplateFileName = "object/building/heroic/shared_exar_kun_tomb.iff"
}

ObjectTemplates:addClientTemplate(object_building_heroic_shared_exar_kun_tomb, "object/building/heroic/shared_exar_kun_tomb.iff")

object_building_heroic_exar_kun_tomb = object_building_heroic_shared_exar_kun_tomb:new {
	publicStructure = 1,
}

ObjectTemplates:addTemplate(object_building_heroic_exar_kun_tomb, "object/building/heroic/exar_kun_tomb.iff")

object_building_heroic_shared_ig88_factory_arena = SharedBuildingObjectTemplate:new {
	clientTemplateFileName = "object/building/heroic/shared_ig88_factory_arena.iff"
}

ObjectTemplates:addClientTemplate(object_building_heroic_shared_ig88_factory_arena, "object/building/heroic/shared_ig88_factory_arena.iff")

object_building_heroic_ig88_factory_arena = object_building_heroic_shared_ig88_factory_arena:new {
	publicStructure = 1,
}

ObjectTemplates:addTemplate(object_building_heroic_ig88_factory_arena, "object/building/heroic/ig88_factory_arena.iff")

object_building_content_meatlump_shared_mtp_instance_bunker = SharedBuildingObjectTemplate:new {
	clientTemplateFileName = "object/building/content/meatlump/shared_mtp_instance_bunker.iff"
}

ObjectTemplates:addClientTemplate(object_building_content_meatlump_shared_mtp_instance_bunker, "object/building/content/meatlump/shared_mtp_instance_bunker.iff")

object_building_content_meatlump_mtp_instance_bunker = object_building_content_meatlump_shared_mtp_instance_bunker:new {
	publicStructure = 1,
}

ObjectTemplates:addTemplate(object_building_content_meatlump_mtp_instance_bunker, "object/building/content/meatlump/mtp_instance_bunker.iff")

object_building_general_shared_npe_space_station = SharedBuildingObjectTemplate:new {
	clientTemplateFileName = "object/building/general/shared_npe_space_station.iff"
}

ObjectTemplates:addClientTemplate(object_building_general_shared_npe_space_station, "object/building/general/shared_npe_space_station.iff")

object_building_general_npe_space_station = object_building_general_shared_npe_space_station:new {
	publicStructure = 1,
}

ObjectTemplates:addTemplate(object_building_general_npe_space_station, "object/building/general/npe_space_station.iff")

object_building_general_shared_npe_space_dungeon = SharedBuildingObjectTemplate:new {
	clientTemplateFileName = "object/building/general/shared_npe_space_dungeon.iff"
}

ObjectTemplates:addClientTemplate(object_building_general_shared_npe_space_dungeon, "object/building/general/shared_npe_space_dungeon.iff")

object_building_general_npe_space_dungeon = object_building_general_shared_npe_space_dungeon:new {
	publicStructure = 1,
}

ObjectTemplates:addTemplate(object_building_general_npe_space_dungeon, "object/building/general/npe_space_dungeon.iff")

object_building_kashyyyk_shared_wall_modular_restraining_wall_gate = SharedStaticObjectTemplate:new {
	clientTemplateFileName = "object/building/kashyyyk/shared_wall_modular_restraining_wall_gate.iff"
}

ObjectTemplates:addClientTemplate(object_building_kashyyyk_shared_wall_modular_restraining_wall_gate, "object/building/kashyyyk/shared_wall_modular_restraining_wall_gate.iff")

object_building_kashyyyk_wall_modular_restraining_wall_gate = object_building_kashyyyk_shared_wall_modular_restraining_wall_gate:new {
}

ObjectTemplates:addTemplate(object_building_kashyyyk_wall_modular_restraining_wall_gate, "object/building/kashyyyk/wall_modular_restraining_wall_gate.iff")

object_building_kashyyyk_shared_wall_modular_restraining_wall_8m = SharedStaticObjectTemplate:new {
	clientTemplateFileName = "object/building/kashyyyk/shared_wall_modular_restraining_wall_8m.iff"
}

ObjectTemplates:addClientTemplate(object_building_kashyyyk_shared_wall_modular_restraining_wall_8m, "object/building/kashyyyk/shared_wall_modular_restraining_wall_8m.iff")

object_building_kashyyyk_wall_modular_restraining_wall_8m = object_building_kashyyyk_shared_wall_modular_restraining_wall_8m:new {
}

ObjectTemplates:addTemplate(object_building_kashyyyk_wall_modular_restraining_wall_8m, "object/building/kashyyyk/wall_modular_restraining_wall_8m.iff")

object_building_kashyyyk_shared_wall_modular_restraining_wall_door = SharedStaticObjectTemplate:new {
	clientTemplateFileName = "object/building/kashyyyk/shared_wall_modular_restraining_wall_door.iff"
}

ObjectTemplates:addClientTemplate(object_building_kashyyyk_shared_wall_modular_restraining_wall_door, "object/building/kashyyyk/shared_wall_modular_restraining_wall_door.iff")

object_building_kashyyyk_wall_modular_restraining_wall_door = object_building_kashyyyk_shared_wall_modular_restraining_wall_door:new {
}

ObjectTemplates:addTemplate(object_building_kashyyyk_wall_modular_restraining_wall_door, "object/building/kashyyyk/wall_modular_restraining_wall_door.iff")

object_building_kashyyyk_shared_grievous_encounter_power_hub = SharedStaticObjectTemplate:new {
	clientTemplateFileName = "object/building/kashyyyk/shared_grievous_encounter_power_hub.iff"
}

ObjectTemplates:addClientTemplate(object_building_kashyyyk_shared_grievous_encounter_power_hub, "object/building/kashyyyk/shared_grievous_encounter_power_hub.iff")

object_building_kashyyyk_grievous_encounter_power_hub = object_building_kashyyyk_shared_grievous_encounter_power_hub:new {
}

ObjectTemplates:addTemplate(object_building_kashyyyk_grievous_encounter_power_hub, "object/building/kashyyyk/grievous_encounter_power_hub.iff")
