-- Parent template named by the camp modules' client files (their DERV chunk points at camp_module_base.iff). It adds
-- nothing; it only exists so the server stops warning that the parent's Lua file is missing.
object_tangible_component_camp_camp_module_base = SharedTangibleObjectTemplate:new {
}

ObjectTemplates:addTemplate(object_tangible_component_camp_camp_module_base, "object/tangible/component/camp/camp_module_base.iff")
