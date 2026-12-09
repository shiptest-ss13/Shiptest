/mob/living/basic/ikmiezkeer
	name = "common ikmiezkeer"
	desc = "behold! a lumpbeast."
	icon = 'icons/mob/beasts/lumpbeasts.dmi'
	icon_state = "lumpbeast"
	icon_living = "lumpbeast"
	a_intent = INTENT_HARM
	mob_biotypes = MOB_ORGANIC|MOB_BEAST|MOB_REPTILE
	health = 200
	maxHealth = 200
	speed = 1
	melee_damage_lower = 30
	melee_damage_upper = 30
	wound_bonus = 5
	bare_wound_bonus = 20
	sharpness = SHARP_POINTY
	attack_verb_continuous = "chomps"
	attack_verb_simple = "chomp"
	attack_sound = 'sound/weapons/bladeslice.ogg'
	faction = list(FACTION_RAMZI)
	habitable_atmos = IMMUNE_ATMOS_REQS
	minimum_survivable_temperature = 0
	maximum_survivable_temperature = 1000
	mob_size = MOB_SIZE_LARGE
	speak_emote = list("states")
	ai_controller = /datum/ai_controller/basic_controller/ikmeiezkeer

/mob/living/basic/viscerator/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_MOVE_FLYING, ROUNDSTART_TRAIT)
	AddComponent(/datum/component/swarming)
	AddElement(/datum/element/ai_reacts_to_harm)
	AddElement(/datum/element/ai_hears_gunfire)
	setup_ai()

/mob/living/basic/viscerator/death(gibbed)
	if(stat != DEAD)
		visible_message(span_danger("[src] is smashed into pieces!"))
	return ..()

/datum/ai_controller/basic_controller/viscerator
	blackboard = list(
		BB_TARGETTING_DATUM = new /datum/targetting_datum/basic,
	)
	interrupt_keys = list(
		BB_BASIC_MOB_CURRENT_TARGET,
		BB_BASIC_MOB_TARGET_IN_SIGHT,
		BB_BASIC_MOB_LAST_SHOT_TIME,
	)
	ai_movement = /datum/ai_movement/jps
	idle_behavior = /datum/idle_behavior/idle_random_walk
	sensors = list(
		/datum/ai_sensor/update_combat_targets,
		/datum/ai_sensor/track_target,
	)
	planning_subtrees = list(
		/datum/ai_planning_subtree/return_home,
		/datum/ai_planning_subtree/search_lost_target,
		/datum/ai_planning_subtree/basic_melee_attack_subtree,
	)
