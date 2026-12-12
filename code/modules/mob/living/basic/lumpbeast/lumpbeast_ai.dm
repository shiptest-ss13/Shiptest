/datum/ai_controller/basic_controller/ikmeiezkeer
	blackboard = list(
		BB_TARGETTING_DATUM = new /datum/targetting_datum/basic/territorial,
		BB_BASIC_MOB_PREFERS_MELEE = TRUE,
	)
	interrupt_keys = list(
		BB_BASIC_MOB_CURRENT_TARGET,
		BB_BASIC_MOB_TARGET_IN_SIGHT,
		BB_BASIC_MOB_LAST_SHOT_TIME,
	)
	ai_movement = /datum/ai_movement/basic_avoidance
	idle_behavior = /datum/idle_behavior/idle_random_walk
	sensors = list(
		/datum/ai_sensor/guard_territory/lumpbeast,
		/datum/ai_sensor/update_combat_targets,
		/datum/ai_sensor/track_target,
	)
	planning_subtrees = list(
		/datum/ai_planning_subtree/stare_down_intruder,
		/datum/ai_planning_subtree/return_home,
		/datum/ai_planning_subtree/melee_when_adjacent,
		/datum/ai_planning_subtree/basic_melee_attack_subtree,
	)

/datum/ai_controller/basic_controller/ikmeiezkeer/hostile
	blackboard = list(
		BB_TARGETTING_DATUM = new /datum/targetting_datum/basic,
		BB_BASIC_MOB_PREFERS_MELEE = TRUE,
	)
	sensors = list(
		/datum/ai_sensor/update_combat_targets,
		/datum/ai_sensor/track_target,
	)
	planning_subtrees = list(
		/datum/ai_planning_subtree/return_home,
		/datum/ai_planning_subtree/melee_when_adjacent,
		/datum/ai_planning_subtree/basic_melee_attack_subtree,
	)

/datum/ai_controller/basic_controller/ikmeiezkeer/frilled
	blackboard = list(
		BB_TARGETTING_DATUM = new /datum/targetting_datum/basic/territorial,
		BB_BASIC_MOB_PREFERS_MELEE = TRUE,
	)
	interrupt_keys = list(
		BB_BASIC_MOB_CURRENT_TARGET,
		BB_BASIC_MOB_TARGET_IN_SIGHT,
		BB_BASIC_MOB_LAST_SHOT_TIME,
	)
	ai_movement = /datum/ai_movement/basic_avoidance
	idle_behavior = /datum/idle_behavior/idle_random_walk
	sensors = list(
		/datum/ai_sensor/guard_territory/lumpbeast,
		/datum/ai_sensor/update_combat_targets,
		/datum/ai_sensor/track_target,
	)
	planning_subtrees = list(
		/datum/ai_planning_subtree/stare_down_intruder,
		/datum/ai_planning_subtree/return_home,
		/datum/ai_planning_subtree/melee_when_adjacent,
		/datum/ai_planning_subtree/basic_ranged_attack_subtree/lumpbeast,
		/datum/ai_planning_subtree/basic_melee_attack_subtree,
	)

/datum/ai_controller/basic_controller/lumpbeast/frilled/hostile
	blackboard = list(
		BB_TARGETTING_DATUM = new /datum/targetting_datum/basic,
		BB_BASIC_MOB_PREFERS_MELEE = TRUE,
	)
	sensors = list(
		/datum/ai_sensor/update_combat_targets,
		/datum/ai_sensor/track_target,
	)
	planning_subtrees = list(
		/datum/ai_planning_subtree/return_home,
		/datum/ai_planning_subtree/melee_when_adjacent,
		/datum/ai_planning_subtree/basic_ranged_attack_subtree/lumpbeast,
		/datum/ai_planning_subtree/basic_melee_attack_subtree,
	)

// edit this one for lumpbeast guard behaviour
/datum/ai_sensor/guard_territory/lumpbeast
	warning_time = 5 SECONDS
	snap_range = 1
	edge_leeway = 2
	leave_time = 3 SECONDS
	forgive_time = 10 SECONDS

// fireball when it's ready, bite while it's not
/datum/ai_planning_subtree/basic_ranged_attack_subtree/lumpbeast
	ranged_attack_behavior = /datum/ai_behavior/basic_ranged_attack/lumpbeast

/datum/ai_planning_subtree/basic_ranged_attack_subtree/lumpbeast/SelectBehaviors(datum/ai_controller/controller, seconds_per_tick)
	var/datum/component/ranged_attacks/ranged_attack = controller.pawn.GetComponent(/datum/component/ranged_attacks)
	if(!ranged_attack?.ready_to_fire())
		return
	return ..()

/datum/ai_behavior/basic_ranged_attack/lumpbeast
	required_distance = 5
	behavior_flags = AI_BEHAVIOR_REQUIRE_MOVEMENT | AI_BEHAVIOR_MOVE_AND_PERFORM | AI_BEHAVIOR_CAN_PLAN_DURING_EXECUTION

/datum/ai_behavior/basic_ranged_attack/lumpbeast/perform(seconds_per_tick, datum/ai_controller/controller, target_key, targetting_datum_key, hiding_location_key)
	. = ..()
	if(. & AI_BEHAVIOR_FAILED)
		return
	var/datum/component/ranged_attacks/ranged_attack = controller.pawn.GetComponent(/datum/component/ranged_attacks)
	if(!ranged_attack?.ready_to_fire())
		return . | AI_BEHAVIOR_SUCCEEDED
