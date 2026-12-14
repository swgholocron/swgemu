-- Parent template named by the gold crate's client file (its DERV chunk points at retrieve_quest_base.iff). It adds
-- nothing; it only exists so the server stops warning that the parent's Lua file is missing.
object_tangible_base_retrieve_quest_base = SharedTangibleObjectTemplate:new {
}

ObjectTemplates:addTemplate(object_tangible_base_retrieve_quest_base, "object/tangible/base/retrieve_quest_base.iff")
