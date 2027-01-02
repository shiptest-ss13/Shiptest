/datum/skill/indomitable
	name = "Indomitable"
	desc = "You're tough as nails. Being hurt doesn't affect your aim as much, and you can't be knocked down by melee weapons or punches."
	category = SKILL_CAT_COMBAT
	ability_costs = list(
		ABILITY_STR = 6,
		ABILITY_END = 4,
	)

/datum/skill/indomitable/on_apply(mob/living/carbon/human/skilled)
	. = ..()
	skilled.impact_effect *= 0.33

/datum/skill/indomitable/on_remove(mob/living/carbon/human/skilled)
	skilled.impact_effect /= 0.33
	return ..()
