/* - will enable when i get it to work
/datum/skill/frenzy
	name = "Frenzy"
	desc = "A large portion of incoming damage is delayed for a few seconds."
	category = SKILL_CAT_SURVIVAL
	ability_costs = list(ABILITY_END = 6)

/datum/skill/frenzy/on_apply(mob/living/carbon/human/skilled)
	. = ..()
	skilled.physiology.brute_mod *= 0.6
	skilled.physiology.burn_mod *= 0.6
	skilled.AddComponent(/datum/component/deferred_damage)

/datum/skill/frenzy/on_remove(mob/living/carbon/human/skilled)
	var/datum/component/dmg = skilled.GetComponent(/datum/component/deferred_damage)
	if(dmg)
		qdel(dmg)
	skilled.physiology.brute_mod /= 0.6
	skilled.physiology.burn_mod /= 0.6
	return ..()
*/
