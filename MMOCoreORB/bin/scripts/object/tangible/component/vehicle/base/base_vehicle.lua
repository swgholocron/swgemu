-- Parent template of the civilian_* and military_* vehicle components. Loaded on demand while those templates
-- are read, so it has to live next to them (it used to sit in custom_scripts/object/base_parents, which loads too late).
object_tangible_component_vehicle_base_shared_base_vehicle = SharedTangibleObjectTemplate:new {
	clientTemplateFileName = "object/tangible/component/vehicle/base/shared_base_vehicle.iff"
}

ObjectTemplates:addClientTemplate(object_tangible_component_vehicle_base_shared_base_vehicle, "object/tangible/component/vehicle/base/shared_base_vehicle.iff")

object_tangible_component_vehicle_base_base_vehicle = object_tangible_component_vehicle_base_shared_base_vehicle:new {

}

ObjectTemplates:addTemplate(object_tangible_component_vehicle_base_base_vehicle, "object/tangible/component/vehicle/base/base_vehicle.iff")
