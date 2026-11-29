
#ifndef RECYCLETOOLCONTAINERCOMPONENT_H_
#define RECYCLETOOLCONTAINERCOMPONENT_H_

#include "RecycleResourceTask.h"
#include "server/zone/objects/scene/components/ContainerComponent.h"

class RecycleToolContainerComponent : public ContainerComponent {
public:
	int notifyObjectInserted(SceneObject* sceneObject, SceneObject* object) const {
		// Recyclers are disabled (decoration only) - canAddObject already refuses
		// insertion below, this is just defense in depth against anything that
		// bypasses that check and inserts an item directly.
		return ContainerComponent::notifyObjectInserted(sceneObject, object);
	}

	bool removeObject(SceneObject* sceneObject, SceneObject* object, SceneObject* destination, bool notifyClient, bool nullifyParent) const {

		return ContainerComponent::removeObject(sceneObject, object, destination, notifyClient, nullifyParent);
	}

	int canAddObject(SceneObject* sceneObject, SceneObject* object, int containmentType, String& errorDescription) const {
		// Recyclers are disabled server-wide (decoration only): a null-pointer dereference in
		// RecycleResourceTask::run() (dereferences the parent player before checking it for
		// nullptr) could crash the server whenever a recycler's parent chain doesn't resolve to
		// a live player. Refuse insertion entirely rather than risk hitting that path.
		errorDescription = "This recycler has been disabled and is decoration only.";

		return TransferErrorCode::CANTADD;
	}
};

#endif /* RECYCLETOOLCONTAINERCOMPONENT_H_ */
