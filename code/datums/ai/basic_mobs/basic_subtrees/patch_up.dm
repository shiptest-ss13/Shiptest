/datum/ai_planning_subtree/patch_up
	blocking_conditions = AI_CONDITION_UNSAFE_SPOT | AI_CONDITION_SEEKING_SAFETY
	var/calm_health_fraction = 0.85
	var/fighting_health_fraction = 0.5
	// how much value a mob needs to get out a healing item before it uses it
	var/calm_minimum_used = 0.5
	var/fighting_minimum_used = 0
	var/topping_up_minimum_used = 1
	// wait until we've calmed down before we start healing
	var/minimum_delay = 2 SECONDS
	var/random_delay = 3 SECONDS
	// mid-fight, we're quicker about it
	var/fighting_delay = 1 SECONDS
	var/fighting_random_delay = 2 SECONDS
	// how long without seeing an enemy, or out of range before we think we're in a break
	var/lull_time = 6 SECONDS
	var/lull_distance = 10
	var/retreat_range = 7
	var/retreat_time = 6 SECONDS
	// how long after finding nowhere to fall back to, or not getting there, before we try again
	var/retreat_cooldown = 5 SECONDS
	// alone, we only duck into cover a step or two away, and only if they're far enough off to not catch us at it
	var/solo_retreat_range = 3
	var/solo_retreat_time = 2 SECONDS
	var/solo_minimum_target_distance = 5

/datum/ai_planning_subtree/patch_up/on_skipped(datum/ai_controller/controller)
	forget(controller)

/datum/ai_planning_subtree/patch_up/SelectBehaviors(datum/ai_controller/controller, seconds_per_tick)
	. = ..()
	var/mob/living/basic/human/patient = controller.pawn
	if(!istype(patient))
		return
	if(!length(patient.medical_supplies))
		forget(controller)
		return
	if(patient.is_patching_up())
		return SUBTREE_RETURN_FINISH_PLANNING // hold still while we finish
	var/conditions = controller.get_conditions()
	var/fighting = !!(conditions & AI_CONDITION_HAS_TARGET)
	var/health_fraction = patient.health / patient.maxHealth
	var/topping_up = health_fraction >= (fighting ? fighting_health_fraction : calm_health_fraction)
	if((topping_up && isnull(controller.blackboard[BB_BASIC_MOB_PATCH_UP_AT])) || patient.is_incapacitated() || HAS_TRAIT(patient, TRAIT_FLOORED))
		forget(controller)
		return
	var/minimum_used = topping_up ? topping_up_minimum_used : (fighting ? fighting_minimum_used : calm_minimum_used)
	var/obj/item/stack/medical/supply_type = patient.pick_medical_supply(minimum_used)
	if(!supply_type)
		forget(controller)
		return
	if(fighting)
		var/atom/target = controller.blackboard[BB_BASIC_MOB_CURRENT_TARGET]
		var/fell_back = !!controller.blackboard[BB_BASIC_MOB_PATCH_UP_TURF]
		var/mob/living/covering_us = ai_find_covering_ally(patient, target)
		if(conditions & AI_CONDITION_TARGET_SEEN)
			controller.clear_blackboard_key(BB_BASIC_MOB_PATCH_UP_AT)
			if(topping_up || !isnull(ai_post_radius(controller)))
				forget(controller)
				return
			if(!covering_us && get_dist(patient, target) < solo_minimum_target_distance)
				if(fell_back)
					give_up_retreat(controller) // they're on us, so fight
				else
					forget(controller)
				return
			return fall_back(controller, patient, target, covering_us)
		controller.clear_blackboard_key(BB_BASIC_MOB_PATCH_UP_RETREAT_UNTIL) // out of sight
		if(!fell_back && !covering_us && !in_lull(controller, patient))
			controller.clear_blackboard_key(BB_BASIC_MOB_PATCH_UP_AT)
			return
	var/patch_up_at = controller.blackboard[BB_BASIC_MOB_PATCH_UP_AT]
	if(isnull(patch_up_at))
		controller.set_blackboard_key(BB_BASIC_MOB_PATCH_UP_AT, world.time + (fighting ? fighting_delay + rand(0, fighting_random_delay) : minimum_delay + rand(0, random_delay)))
		return
	if(world.time < patch_up_at)
		return
	AI_LOG_DECISION(controller, "patch_up: at [round(health_fraction * 100)]% health[fighting ? " and out of sight" : ""], applying [initial(supply_type.name)]")
	controller.queue_behavior(/datum/ai_behavior/patch_up, supply_type)
	return SUBTREE_RETURN_FINISH_PLANNING

// quiet time while still on alert
/datum/ai_planning_subtree/patch_up/proc/in_lull(datum/ai_controller/controller, mob/living/patient)
	var/last_known = controller.blackboard[BB_BASIC_MOB_LAST_KNOWN_TIME]
	if(isnull(last_known))
		return FALSE
	if(world.time - last_known > lull_time)
		return TRUE
	var/turf/last_turf = controller.blackboard[BB_BASIC_MOB_LAST_KNOWN_TURF]
	return last_turf && get_dist(patient, last_turf) > lull_distance

// fall back to heal
/datum/ai_planning_subtree/patch_up/proc/fall_back(datum/ai_controller/controller, mob/living/patient, atom/target, mob/living/covering_us)
	if(world.time < controller.blackboard[BB_BASIC_MOB_NEXT_PATCH_UP_RETREAT])
		return
	var/turf/spot = controller.blackboard[BB_BASIC_MOB_PATCH_UP_TURF]
	var/retreat_until = controller.blackboard[BB_BASIC_MOB_PATCH_UP_RETREAT_UNTIL]
	if(spot && retreat_until && world.time > retreat_until)
		AI_LOG_DECISION(controller, "patch_up: couldn't get out of [target]'s sight in time, fighting on")
		give_up_retreat(controller)
		return
	if(!spot || get_turf(patient) == spot)
		if(covering_us)
			spot = find_hiding_spot(patient, get_turf(target), retreat_range, out_of_sight = TRUE, prefer = AI_HIDE_FAR_FROM_THREAT)
		else
			spot = find_hiding_spot(patient, get_turf(target), solo_retreat_range, out_of_sight = TRUE)
		if(!spot)
			give_up_retreat(controller)
			return
		controller.set_blackboard_key(BB_BASIC_MOB_PATCH_UP_TURF, spot)
		if(covering_us)
			AI_LOG_DECISION(controller, "patch_up: [covering_us] is keeping [target] busy, falling back to [spot] to patch up")
		else
			AI_LOG_DECISION(controller, "patch_up: alone and [target] is far enough off, ducking into [spot] to patch up")
	if(isnull(retreat_until))
		controller.set_blackboard_key(BB_BASIC_MOB_PATCH_UP_RETREAT_UNTIL, world.time + (covering_us ? retreat_time : solo_retreat_time))
	controller.queue_behavior(/datum/ai_behavior/travel_towards, BB_BASIC_MOB_PATCH_UP_TURF)
	return SUBTREE_RETURN_FINISH_PLANNING

/datum/ai_planning_subtree/patch_up/proc/give_up_retreat(datum/ai_controller/controller)
	forget_retreat(controller)
	controller.set_blackboard_key(BB_BASIC_MOB_NEXT_PATCH_UP_RETREAT, world.time + retreat_cooldown)

/datum/ai_planning_subtree/patch_up/proc/forget_retreat(datum/ai_controller/controller)
	controller.clear_blackboard_key(BB_BASIC_MOB_PATCH_UP_TURF)
	controller.clear_blackboard_key(BB_BASIC_MOB_PATCH_UP_RETREAT_UNTIL)

/datum/ai_planning_subtree/patch_up/proc/forget(datum/ai_controller/controller)
	controller.clear_blackboard_key(BB_BASIC_MOB_PATCH_UP_AT)
	forget_retreat(controller)

/datum/ai_behavior/patch_up

/datum/ai_behavior/patch_up/perform(seconds_per_tick, datum/ai_controller/controller, obj/item/stack/medical/supply_type)
	var/mob/living/basic/human/patient = controller.pawn
	if(!istype(patient) || patient.is_patching_up() || !LAZYACCESS(patient.medical_supplies, supply_type))
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
	controller.ai_movement.stop_moving_towards(controller)
	INVOKE_ASYNC(patient, TYPE_PROC_REF(/mob/living/basic/human, patch_up), supply_type)
	return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED
