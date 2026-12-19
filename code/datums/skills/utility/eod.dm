/datum/skill/eod
	name = "Explosives Expert"
	desc = "You're familiar with many kinds of explosives and how to make or defuse them. You can make sense of the obfuscated wiring inside explosive devices."
	category = SKILL_CAT_UTILITY
	// Note - If electronics is ever removed as a prerequisite, change /datum/wires/ui_data to no longer require randomize to be true before checking for this skill
	skill_req = (/datum/skill/electronics)
	ability_costs = list(
		ABILITY_INT = 2,
		ABILITY_PER = 2,
	)
