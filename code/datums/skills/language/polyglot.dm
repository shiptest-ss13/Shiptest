/datum/skill/polyglot
	name = "Polyglot"
	desc = "You know a lot of languages! Reduces the cost of selecting languages to 1 INT."
	category = SKILL_CAT_LANGUAGE
	ability_costs = list(ABILITY_INT = 2)

/*
// it's much faster to do this than have to check for eight different skills
/datum/skill/polyglot/can_select(datum/preferences/user_pref)
	var/datum/skill/language/skill
	for(var/skill_type in user_pref.skills)
		skill = SSskills.all_skills[skill_type]
		if(istype(skill, /datum/skill/language) && (skill.lang_type::flags & ROUNDSTART_LANGUAGE))
			return FALSE
	return ..()


/datum/skill/polyglot/on_apply(mob/living/carbon/human/skilled)
	. = ..()
	for(var/datum/language/lang_type as anything in GLOB.language_datum_instances)
		if(!(lang_type::flags & ROUNDSTART_LANGUAGE))
			continue
		skilled.grant_language(lang_type, source = LANGUAGE_MIND)

/datum/skill/polyglot/on_remove(mob/living/carbon/human/skilled)
	for(var/datum/language/lang_type as anything in GLOB.language_datum_instances)
		if(!(lang_type::flags & ROUNDSTART_LANGUAGE))
			continue
		skilled.remove_language(lang_type, source = LANGUAGE_MIND)
	return ..()
*/
