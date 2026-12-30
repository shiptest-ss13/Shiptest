/datum/skill/language
	desc = "You should make a bug report NOW."
	category = SKILL_CAT_LANGUAGE
	ability_costs = list(ABILITY_INT = 2)
	var/static/discount_cost = list(ABILITY_INT = 1)
	var/datum/language/lang_type

/datum/skill/language/New()
	. = ..()
	name = lang_type::name
	desc = lang_type::desc

/datum/skill/language/get_costs(datum/preferences/user_pref)
	if(/datum/skill/polyglot in user_pref.skills)
		return discount_cost
	return ..()

/datum/skill/language/can_select(datum/preferences/user_pref)
	if(user_pref.native_language == lang_type)
		return FALSE
	return ..()

/datum/skill/language/on_apply(mob/living/carbon/human/skilled)
	. = ..()
	skilled.grant_language(lang_type, source = LANGUAGE_MIND)

/datum/skill/language/on_remove(mob/living/carbon/human/skilled)
	skilled.remove_language(lang_type, source = LANGUAGE_MIND)
	return ..()

// GALACTIC COMMON
/datum/skill/language/common
	lang_type = /datum/language/galactic_common

// GEZENAN
/datum/skill/language/gezenan
	lang_type = /datum/language/gezena_kalixcian

// ZOHILI
/datum/skill/language/zohili
	lang_type = /datum/language/zohil_kalixcian

// TECETIAN
/datum/skill/language/teceti
	lang_type = /datum/language/teceti_unified

// SOLARIAN
/datum/skill/language/solarian
	lang_type = /datum/language/solarian_international

// VOX PIDGIN
/datum/skill/language/vox
	lang_type = /datum/language/vox_pidgin

// RACHNID
/datum/skill/language/rachnid
	lang_type = /datum/language/rachnidian

// SIGN
/datum/skill/language/sign
	lang_type = /datum/language/sign_language

/datum/skill/language/sign/get_costs(datum/preferences/user_pref)
	if("Mute" in user_pref.all_quirks)
		return
	if("Deaf" in user_pref.all_quirks)
		return
	return ..()
