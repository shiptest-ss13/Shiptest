/datum/skill/robust_metabolism
	name = "Robust Metabolism"
	desc = "You can eat things that would otherwise be extremely unpleasant."
	category = SKILL_CAT_SURVIVAL
	ability_costs = list(ABILITY_END = 3)

/datum/skill/robust_metabolism/on_apply(mob/living/carbon/human/skilled)
	. = ..()
	skilled.dna.species.disliked_food = NONE

/datum/skill/robust_metabolism/on_remove(mob/living/carbon/human/skilled)
	. = ..()
	skilled.dna.species.disliked_food = skilled.dna.species::disliked_food
