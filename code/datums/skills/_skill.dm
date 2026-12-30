/datum/skill
	var/name
	var/desc = "the art of doing things"
	/// Category this skill belongs to.
	var/category
	/// Traits granted by this skill.
	var/list/traits
	/// Other skill prerequisites.
	var/list/datum/skill/skill_req
	/// Skills incompatible with this one.
	var/list/datum/skill/incompatible
	/// Ability score costs of this skill.
	var/list/ability_costs

/datum/skill/proc/can_select(datum/preferences/user_pref, ignore_costs = FALSE)
	if(skill_req)
		for(var/skill_type in skill_req)
			if(!(skill_type in user_pref.skills))
				return FALSE
	if(incompatible)
		for(var/skill_type in incompatible)
			if(skill_type in user_pref.skills)
				return FALSE
	if(ability_costs && !ignore_costs)
		var/list/adj_costs = get_costs(user_pref)
		for(var/ability in adj_costs)
			if(user_pref.abilities[ability] - user_pref.cached_skill_costs[ability] < adj_costs[ability])
				return FALSE
	return TRUE

/datum/skill/proc/can_unselect(datum/preferences/user_pref)
	return TRUE

/datum/skill/proc/get_costs(datum/preferences/user_pref)
	return ability_costs

/datum/skill/proc/on_apply(mob/living/carbon/human/skilled)
	for(var/trait in traits)
		ADD_TRAIT(skilled, trait, type)

/datum/skill/proc/on_remove(mob/living/carbon/human/skilled)
	for(var/trait in traits)
		REMOVE_TRAIT(skilled, trait, type)
