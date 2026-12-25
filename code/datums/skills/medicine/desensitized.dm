/datum/skill/desensitized
	name = "Desensitized"
	desc = "After what you've had to deal with, you just don't care much anymore. All mood effects are weaker."
	category = SKILL_CAT_MEDICINE
	// idk what to do for this, i guess INT?
	ability_costs = list(ABILITY_INT = 3)

/datum/skill/desensitized/on_apply(mob/living/carbon/human/skilled)
	. = ..()
	var/datum/component/mood/mood = skilled.GetComponent(/datum/component/mood)
	if(mood)
		mood.mood_modifier *= 0.5

/datum/skill/desensitized/on_remove(mob/living/carbon/human/skilled)
	. = ..()
	if(!QDELETED(skilled))
		var/datum/component/mood/mood = skilled.GetComponent(/datum/component/mood)
		if(mood)
			mood.mood_modifier *= 0.5
