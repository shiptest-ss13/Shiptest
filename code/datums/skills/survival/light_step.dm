/datum/skill/light_step
	name = "Light Step"
	desc = "You walk with a gentle step; footsteps and stepping on sharp objects is quieter and less painful. Also, your hands and clothes will not get messed in case of stepping in blood."
	category = SKILL_CAT_SURVIVAL
	traits = list(TRAIT_LIGHT_STEP)
	ability_costs = list(ABILITY_FIN = 2)

/datum/skill/light_step/on_apply(mob/living/carbon/human/skilled)
	. = ..()
	var/datum/component/footstep/fstep = skilled.GetComponent(/datum/component/footstep)
	if(fstep)
		fstep.volume *= 0.6
		fstep.e_range -= 2

/datum/skill/light_step/on_remove(mob/living/carbon/human/skilled)
	var/datum/component/footstep/fstep = skilled.GetComponent(/datum/component/footstep)
	if(fstep)
		fstep.volume /= 0.6
		fstep.e_range += 2
	return ..()
