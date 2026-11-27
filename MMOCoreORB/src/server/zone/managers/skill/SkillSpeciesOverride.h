/*
 * Lets a caller grant a skill without the skill's species restriction (the Learn Languages option on the character
 * builder / Medical Services terminal teaches every language, whatever the species).
 */

#ifndef SKILLSPECIESOVERRIDE_H_
#define SKILLSPECIESOVERRIDE_H_

namespace SkillSpeciesOverride {
	// Per-thread flag (a function-local thread_local, since the project builds as C++14).
	inline bool& active() {
		static thread_local bool flag = false;

		return flag;
	}

	// Species restrictions are ignored on this thread while a Scope is alive.
	struct Scope {
		bool previous;

		Scope() : previous(active()) {
			active() = true;
		}

		~Scope() {
			active() = previous;
		}
	};
}

#endif /* SKILLSPECIESOVERRIDE_H_ */
