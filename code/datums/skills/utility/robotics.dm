/datum/skill/robotics
	name = "Robotics"
	desc = "You know how to perform complex repairs on robots."
	category = SKILL_CAT_UTILITY
	skill_req = list(/datum/skill/electronics)
	ability_costs = list(
		ABILITY_INT = 2, // "cheap" bc prerequisite
		ABILITY_FIN = 1,
	)
