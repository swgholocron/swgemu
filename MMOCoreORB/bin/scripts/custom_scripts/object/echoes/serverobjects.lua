-- Both items reuse the vanilla no-drop light holocron appearance, so no client files are needed.

object_tangible_jedi_echo_core = object_tangible_jedi_shared_no_drop_jedi_holocron_light:new {
	objectMenuComponent = "EchoCoreMenuComponent",
	noTrade = 1
}

ObjectTemplates:addTemplate(object_tangible_jedi_echo_core, "object/tangible/jedi/echo_core.iff")

object_tangible_jedi_echo_restored = object_tangible_jedi_shared_no_drop_jedi_holocron_light:new {
	objectMenuComponent = "EchoRestoredMenuComponent",
	noTrade = 1
}

ObjectTemplates:addTemplate(object_tangible_jedi_echo_restored, "object/tangible/jedi/echo_restored.iff")

-- Planetary map POI marker: a fallen Jedi pillar that shows on the map under its custom name.
object_static_structure_dantooine_echo_ruins_marker = object_static_structure_dantooine_shared_dant_jedi_temple_pillar_fallen:new {
	planetMapCategory = "poi"
}

ObjectTemplates:addTemplate(object_static_structure_dantooine_echo_ruins_marker, "object/static/structure/dantooine/echo_ruins_marker.iff")
