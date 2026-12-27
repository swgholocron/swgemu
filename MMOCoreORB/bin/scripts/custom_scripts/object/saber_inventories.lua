-- Crystal containers for Gen 5 sabers (6 slots: one color crystal and five power crystals or pearls) and Gen 6 sabers (7 slots).
-- The client takes a container's capacity from its own client template, so each size has a client template of its own
-- (made by tools/frostfang_horn_templates.py: copies of lightsaber_inventory_4 with the limit changed). Everything else is the stock container.
object_tangible_inventory_shared_lightsaber_inventory_5 = SharedTangibleObjectTemplate:new {
	clientTemplateFileName = "object/tangible/inventory/shared_lightsaber_inventory_5.iff"
}
ObjectTemplates:addClientTemplate(object_tangible_inventory_shared_lightsaber_inventory_5, "object/tangible/inventory/shared_lightsaber_inventory_5.iff")

object_tangible_inventory_lightsaber_inventory_5 = object_tangible_inventory_shared_lightsaber_inventory_5:new {
}
ObjectTemplates:addTemplate(object_tangible_inventory_lightsaber_inventory_5, "object/tangible/inventory/lightsaber_inventory_5.iff")

object_tangible_inventory_shared_lightsaber_inventory_6 = SharedTangibleObjectTemplate:new {
	clientTemplateFileName = "object/tangible/inventory/shared_lightsaber_inventory_6.iff"
}
ObjectTemplates:addClientTemplate(object_tangible_inventory_shared_lightsaber_inventory_6, "object/tangible/inventory/shared_lightsaber_inventory_6.iff")

object_tangible_inventory_lightsaber_inventory_6 = object_tangible_inventory_shared_lightsaber_inventory_6:new {
}
ObjectTemplates:addTemplate(object_tangible_inventory_lightsaber_inventory_6, "object/tangible/inventory/lightsaber_inventory_6.iff")
