/datum/skill/surgery
	name = "Surgery"
	desc = "You are a surgeon!"
	category = SKILL_CAT_MEDICINE
	traits = list(TRAIT_SURGEON)
	skill_req = list(/datum/skill/first_aid)
	ability_costs = list(
		ABILITY_INT = 4,
	) // expensive!
