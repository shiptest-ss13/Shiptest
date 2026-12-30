/datum/skill/polyglot
	name = "Polyglot"
	desc = "You know a lot of languages! Reduces the cost of selecting languages to 1 INT."
	category = SKILL_CAT_LANGUAGE
	ability_costs = list(ABILITY_INT = 2)

// i hate this so much but i have to do it anyway
/datum/skill/polyglot/can_select(datum/preferences/user_pref, ignore_costs = FALSE)
	if(skill_req)
		for(var/skill_type in skill_req)
			if(!(skill_type in user_pref.skills))
				return FALSE
	if(incompatible)
		for(var/skill_type in incompatible)
			if(skill_type in user_pref.skills)
				return FALSE
	if(ability_costs && !ignore_costs)
		var/language_count = 0
		var/datum/skill/language/skill
		for(var/skill_type in user_pref.skills)
			skill = SSskills.all_skills[skill_type]
			if(istype(skill, /datum/skill/language))
				language_count++
		var/list/adj_costs = get_costs(user_pref)
		for(var/ability in adj_costs)
			if(user_pref.abilities[ability] - user_pref.cached_skill_costs[ability] < adj_costs[ability] - language_count)
				return FALSE
	return TRUE

/datum/skill/polyglot/can_unselect(datum/preferences/user_pref)
	var/language_count = 0
	var/datum/skill/language/skill
	for(var/skill_type in user_pref.skills)
		skill = SSskills.all_skills[skill_type]
		if(istype(skill, /datum/skill/language))
			language_count++
	if(user_pref.cached_skill_costs[ABILITY_INT] + language_count - 2 > user_pref.abilities[ABILITY_INT])
		return FALSE
	return TRUE
