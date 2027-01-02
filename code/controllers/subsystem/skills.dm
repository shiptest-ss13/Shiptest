/*!
This subsystem mostly exists to populate and manage the skill singletons.
*/

SUBSYSTEM_DEF(skills)
	name = "Skills"
	flags = SS_NO_FIRE
	init_order = INIT_ORDER_SKILLS
	///Dictionary of skill.type || skill ref
	var/list/all_skills
	///List of skills by category
	var/list/categories
	///Prefs that should be updated on init
	var/list/datum/preferences/deferred_pref_updates
	///Static list for referencing the abbreviations of each ability
	var/static/list/ability_shorthand = list(
		ABILITY_STR = "STR",
		ABILITY_FIN = "FIN",
		ABILITY_END = "END",
		ABILITY_INT = "INT",
		ABILITY_PER = "PER",
	)

/datum/controller/subsystem/skills/Initialize(timeofday)
	InitializeSkills(timeofday)
	HandleDeferredPrefs(timeofday)
	return ..()

///Ran on initialize, populates the skills dictionary
/datum/controller/subsystem/skills/proc/InitializeSkills(timeofday)
	all_skills = list()
	categories = list()
	for(var/cat in ALL_SKILL_CATEGORIES)
		categories[cat] = list()
	for(var/skill_type in subtypesof(/datum/skill))
		var/datum/skill/skill = new skill_type()
		if(!skill.category || !skill.name)
			qdel(skill)
			continue
		all_skills[skill.type] = skill
		categories[skill.category] += skill

/datum/controller/subsystem/skills/proc/HandleDeferredPrefs(timeofday)
	for(var/datum/preferences/pref as anything in deferred_pref_updates)
		pref.late_sanitize_skills()

/datum/controller/subsystem/skills/proc/defer_pref_update(datum/preferences)
	LAZYADD(deferred_pref_updates, preferences)

/datum/controller/subsystem/skills/ui_interact(mob/user, datum/tgui/ui)
	if(!SSskills.initialized)
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if (!ui)
		ui = new(user, src, "SkillMenu")
		ui.open()

/datum/controller/subsystem/skills/ui_state(mob/user)
	return GLOB.always_state

/datum/controller/subsystem/skills/ui_data(mob/user)
	var/list/data = list()
	var/list/ability_data = list()
	var/datum/preferences/user_prefs = user.client?.prefs
	for(var/ability in user_prefs.abilities)
		ability_data += list(list(
			"name" = ability,
			"level" = user_prefs.abilities[ability],
			"used" = user_prefs.cached_skill_costs[ability],
		))
	var/list/cat_data = list()
	for(var/cat in categories)
		var/list/skills_data = list()
		for(var/datum/skill/skill as anything in categories[cat])
			var/ab_string = ""
			var/list/ab_costs = skill.get_costs(user_prefs)
			if(ab_costs?.len)
				for(var/ability in ab_costs)
					if(ab_string)
						ab_string += ", "
					ab_string += "[ability] [ab_costs[ability]]"
			else
				ab_string = "None"
			var/list/req_skillnames = list()
			for(var/datum/skill/req as anything in skill.skill_req)
				req_skillnames += req::name
			var/is_selected = (skill.type in user_prefs.skills)
			skills_data += list(list(
				"name" = skill.name,
				"desc" = skill.desc,
				"ref" = REF(skill),
				"reqs" = req_skillnames.len ? "(Requires [english_list(req_skillnames)])" : null,
				"cost" = ab_string,
				"selected" = is_selected,
				"canToggle" = is_selected ? skill.can_unselect(user_prefs) : skill.can_select(user_prefs)
			))
		cat_data += list(list(
			"name" = cat,
			"skills" = skills_data,
		))
	data["categories"] = cat_data
	data["abilities"] = ability_data
	data["pointsLeft"] = user_prefs.ability_points_available()
	return data

/datum/controller/subsystem/skills/ui_static_data(mob/user)
	var/list/data = list()
	var/datum/preferences/user_prefs = user.client?.prefs
	data["prefs"] = REF(user_prefs)
	data["maxAbilityLevel"] = ABILITY_MAX
	data["maxAbilityPoints"] = ABILITY_POINTS_TOTAL
	return data

/datum/controller/subsystem/skills/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	var/mob/user = usr
	var/datum/preferences/user_prefs = user.client?.prefs
	if(!user_prefs)
		return // AAAARGHGHFGH
	switch(action)
		if("skillToggle")
			var/datum/skill/skill = locate(params["skillRef"])
			if(!skill)
				return
			if(skill.type in user_prefs.skills)
				if(!skill.can_unselect(user_prefs))
					return TRUE
				user_prefs.skills -= skill.type
				var/datum/skill/req
				for(var/req_type in user_prefs.skills)
					req = all_skills[req_type]
					if(req.can_select(user_prefs, TRUE))
						continue
					user_prefs.skills -= req_type
				user_prefs.update_skill_costs()
			else if(skill.can_select(user_prefs))
				user_prefs.skills += skill.type
				user_prefs.update_skill_costs()
			return TRUE
		if("setAbility")
			var/delta = params["delta"]
			var/ability = params["ability"]
			if(!ability)
				CRASH("setAbility called without ability parameter!")
			if(delta != 1 && delta != -1)
				CRASH("[user.key] ([user]) tried to modify an ability by [delta]!")
			if(user_prefs.ability_points_available() <= 0 && delta > 0)
				CRASH("[user.key] ([user]) tried to use more ability points than are available!")
			if(user_prefs.abilities[ability] + delta < user_prefs.cached_skill_costs[ability] && delta < 0)
				CRASH("[user.key] ([user]) tried to remove ability points currently being used by skills!")
			user_prefs.abilities[ability] += delta
			return TRUE
