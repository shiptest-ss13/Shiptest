// stands its ground facing whoever it's warning off, rather than wandering
/datum/ai_planning_subtree/stare_down_intruder

/datum/ai_planning_subtree/stare_down_intruder/SelectBehaviors(datum/ai_controller/controller, seconds_per_tick)
	. = ..()
	if(!length(controller.blackboard[BB_TERRITORY_WARNED]))
		return
	controller.queue_behavior(/datum/ai_behavior/stare_down, BB_TERRITORY_WARNED)
	return SUBTREE_RETURN_FINISH_PLANNING

// keeps going while they're there, so we don't idle about between plans
/datum/ai_behavior/stare_down
	action_cooldown = 0.5 SECONDS
	behavior_flags = AI_BEHAVIOR_CAN_PLAN_DURING_EXECUTION

/datum/ai_behavior/stare_down/setup(datum/ai_controller/controller, targets_key)
	. = ..()
	controller.ai_movement.stop_moving_towards(controller) // stop wherever we were off to

/datum/ai_behavior/stare_down/perform(seconds_per_tick, datum/ai_controller/controller, targets_key)
	var/list/targets = controller.blackboard[targets_key]
	if(!length(targets))
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED
	var/mob/living/living_pawn = controller.pawn
	living_pawn.face_atom(get_nearest_of(living_pawn, targets))
	return AI_BEHAVIOR_DELAY
