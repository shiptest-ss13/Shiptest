/datum/ai_behavior/basic_melee_attack
	action_cooldown = 2 SECONDS
	behavior_flags = AI_BEHAVIOR_REQUIRE_MOVEMENT | AI_BEHAVIOR_CAN_PLAN_DURING_EXECUTION
	///do we finish this action after hitting once?
	var/terminate_after_action = FALSE
	//if TRUE, actively move into range of target to keep attacking
	var/moves_into_range = TRUE

/datum/ai_behavior/basic_melee_attack/New()
	. = ..()
	if(!moves_into_range)
		behavior_flags &= ~AI_BEHAVIOR_REQUIRE_MOVEMENT

/datum/ai_behavior/basic_melee_attack/setup(datum/ai_controller/controller, target_key, targetting_datum_key, hiding_location_key)
	. = ..()
	var/datum/targetting_datum/targetting_datum = controller.blackboard[targetting_datum_key]
	if(isnull(targetting_datum))
		CRASH("No target datum was supplied in the blackboard for [controller.pawn]")

	//Hiding location is priority
	var/atom/target = ai_attack_hiding_location(controller, target_key, targetting_datum, hiding_location_key) || controller.blackboard[target_key]
	if(QDELETED(target))
		return FALSE

	if(moves_into_range)
		set_movement_target(controller, target)

// what they're hiding in
/proc/ai_attack_hiding_location(datum/ai_controller/controller, target_key, datum/targetting_datum/targetting_datum, hiding_location_key)
	var/atom/target = controller.blackboard[target_key]
	var/atom/hiding_in = (QDELETED(target) || !targetting_datum) ? null : targetting_datum.find_hidden_mobs(controller.pawn, target)
	controller.set_blackboard_key(hiding_location_key, hiding_in)
	return hiding_in

/datum/ai_behavior/basic_melee_attack/perform(seconds_per_tick, datum/ai_controller/controller, target_key, targetting_datum_key, hiding_location_key)
	if(world.time < controller.blackboard[BB_BASIC_MOB_HOLD_FIRE_UNTIL])
		return AI_BEHAVIOR_INSTANT // only just spotted them
	var/mob/living/basic/basic_mob = controller.pawn
	//targetting datum will kill the action if not real anymore
	var/atom/target = controller.blackboard[target_key]
	var/datum/targetting_datum/targetting_datum = controller.blackboard[targetting_datum_key]

	if(!targetting_datum.can_attack(basic_mob, target))
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED

	var/hiding_target = targetting_datum.find_hidden_mobs(basic_mob, target) //If this is valid, theyre hidden in something!

	controller.set_blackboard_key(hiding_location_key, hiding_target)

	var/atom/hit_target = hiding_target || target //Slap it!
	if(moves_into_range && controller.current_movement_target != hit_target)
		// who we're after changed since we set off, like after downing someone, but we're queued the same, so we'd still be walking to them
		set_movement_target(controller, hit_target)
		return AI_BEHAVIOR_INSTANT
	if(!isturf(basic_mob.loc) || !hit_target.Adjacent(basic_mob))
		return AI_BEHAVIOR_DELAY
	var/obj/structure/closet/hiding_closet = hit_target
	if(istype(hiding_closet) && !hiding_closet.opened && hiding_closet.can_open(basic_mob))
		hiding_closet.open(basic_mob) // just open it if you can
		return AI_BEHAVIOR_DELAY
	basic_mob.melee_attack(hit_target)
	// more hits spread over the time until our next attack, for mobs that hit fast, each only if they're still in reach
	var/hits = controller.blackboard[BB_BASIC_MOB_MELEE_HITS] || 1
	for(var/hit in 2 to hits)
		addtimer(CALLBACK(src, PROC_REF(follow_up_hit), controller, hit_target, targetting_datum), (hit - 1) * action_cooldown / hits)
	// and duck about between them, for mobs that dodge
	if(moves_into_range)
		var/datum/component/ai_dodging/dodging = basic_mob.GetComponent(/datum/component/ai_dodging)
		dodging?.queue_sidesteps(target, action_cooldown)

	if(terminate_after_action)
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_SUCCEEDED
	return AI_BEHAVIOR_DELAY

/datum/ai_behavior/basic_melee_attack/proc/follow_up_hit(datum/ai_controller/controller, atom/hit_target, datum/targetting_datum/targetting_datum)
	var/mob/living/basic/basic_mob = controller?.pawn
	if(QDELETED(basic_mob) || QDELETED(hit_target) || basic_mob.is_incapacitated() || !isturf(basic_mob.loc) || !hit_target.Adjacent(basic_mob))
		return
	if(isliving(hit_target) && !targetting_datum.can_attack(basic_mob, hit_target))
		return
	basic_mob.melee_attack(hit_target)

/datum/ai_behavior/basic_melee_attack/finish_action(datum/ai_controller/controller, succeeded, target_key, targetting_datum_key, hiding_location_key)
	. = ..()
	if(!succeeded)
		forget_invalid_target(controller, target_key, targetting_datum_key)

/datum/ai_behavior/basic_melee_attack/average_speed
	action_cooldown = 1 SECONDS

// for meleeing someone opportunistically while running elsehwere
/datum/ai_behavior/basic_melee_attack/in_passing
	moves_into_range = FALSE

/datum/ai_behavior/basic_melee_attack/in_passing/perform(seconds_per_tick, datum/ai_controller/controller, target_key, targetting_datum_key, hiding_location_key)
	if(controller.behavior_cooldowns[GET_AI_BEHAVIOR(/datum/ai_behavior/basic_melee_attack)] > world.time)
		return AI_BEHAVIOR_INSTANT // only just hit them, before we had to run
	return ..()

/datum/ai_behavior/basic_ranged_attack
	action_cooldown = 0.6 SECONDS
	behavior_flags = AI_BEHAVIOR_REQUIRE_MOVEMENT | AI_BEHAVIOR_MOVE_AND_PERFORM
	required_distance = 3
	/// How many shots to fire
	var/shots = 1
	/// The interval between individual shots in a burst
	var/burst_interval = 0.2 SECONDS
	///do we care about avoiding friendly fire?
	var/avoid_friendly_fire =  FALSE
	//if TRUE, we walk into range of our target before shooting. If FALSE, we stand still and shoot whatever's within required_distance
	var/moves_into_range = TRUE
	//if TRUE, we don't fire when every shot would hit something we wouldn't get through, like a wall corner they're safe behind
	var/holds_fire_when_blocked = FALSE

/datum/ai_behavior/basic_ranged_attack/New()
	. = ..()
	if(!moves_into_range)
		behavior_flags &= ~(AI_BEHAVIOR_REQUIRE_MOVEMENT | AI_BEHAVIOR_MOVE_AND_PERFORM)
		behavior_flags |= AI_BEHAVIOR_CAN_PLAN_DURING_EXECUTION // so whatever's moving us keeps getting planned while we shoot

/datum/ai_behavior/basic_ranged_attack/setup(datum/ai_controller/controller, target_key, targetting_datum_key, hiding_location_key)
	. = ..()
	var/atom/target = ai_attack_hiding_location(controller, target_key, controller.blackboard[targetting_datum_key], hiding_location_key) || controller.blackboard[target_key]
	if(QDELETED(target))
		return FALSE
	if(moves_into_range)
		set_movement_target(controller, target)

/datum/ai_behavior/basic_ranged_attack/perform(seconds_per_tick, datum/ai_controller/controller, target_key, targetting_datum_key, hiding_location_key)
	if(world.time < controller.blackboard[BB_BASIC_MOB_HOLD_FIRE_UNTIL])
		return AI_BEHAVIOR_INSTANT // only just spotted them
	var/mob/living/basic/basic_mob = controller.pawn
	//targetting datum will kill the action if not real anymore
	var/atom/target = controller.blackboard[target_key]
	var/datum/targetting_datum/targetting_datum = controller.blackboard[targetting_datum_key]

	if(!targetting_datum.can_attack(basic_mob, target))
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_FAILED

	var/atom/hiding_target = targetting_datum.find_hidden_mobs(basic_mob, target) //If this is valid, theyre hidden in something!
	var/atom/final_target = hiding_target ? hiding_target : target

	// as far as we can see, for those with a longer sight than our attack's usual reach, like marksmen, or they'd spot someone they'd never shoot at
	if(!ai_can_see(basic_mob, final_target, max(required_distance, controller.blackboard[BB_BASIC_MOB_VISION_RANGE])))
		// or further, down our scope, see ai_can_see_through_scope()
		if(!controller.blackboard[BB_BASIC_MOB_TARGET_SCOPED] || !ai_can_see_through_scope(basic_mob, final_target, get_turf(final_target)))
			return AI_BEHAVIOR_DELAY
	if(holds_fire_when_blocked && !has_clear_shot(basic_mob, final_target))
		return AI_BEHAVIOR_DELAY // we can see them, but they're tucked away where we'd only hit the wall
	if(HAS_TRAIT(final_target, TRAIT_AI_EXECUTION_CLAIMED) && !HAS_TRAIT_FROM(final_target, TRAIT_AI_EXECUTION_CLAIMED, REF(basic_mob)))
		return AI_BEHAVIOR_DELAY // don't shoot at someone else's execution target, we'll just hit em too
	if(ai_confirming_down(controller, final_target))
		basic_mob.face_atom(final_target)
		return AI_BEHAVIOR_DELAY // they've only just dropped, so we hold our fire and watch them a moment to be sure

	// the mob's own burst and fire rate, if it has them, like from the gun it's meant to be holding
	var/datum/component/ranged_attacks/ranged_attack = basic_mob.GetComponent(/datum/component/ranged_attacks)
	var/friendly_fire_tolerance = ai_friendly_fire_tolerance(controller)
	var/mob/living/in_the_way = get_friendly_in_the_way(basic_mob, target, targetting_datum, ranged_attack, friendly_fire_tolerance)
	var/ally_beside_target = in_the_way && ai_ally_beside_target(in_the_way, target)
	if(ally_beside_target)
		controller.clear_blackboard_key(BB_BASIC_MOB_ALLY_IN_LANE_SINCE)
	else if(in_the_way)
		// track how long, so cover and flank can react if it goes on
		if(isnull(controller.blackboard[BB_BASIC_MOB_ALLY_IN_LANE_SINCE]))
			controller.set_blackboard_key(BB_BASIC_MOB_ALLY_IN_LANE_SINCE, world.time)
		controller.set_blackboard_key(BB_BASIC_MOB_ALLY_IN_LANE_LAST, world.time)
	if(in_the_way && !taking_the_shot(controller, basic_mob, in_the_way))
		if(COOLDOWN_FINISHED(controller, movement_cooldown))
			COOLDOWN_START(controller, movement_cooldown, controller.movement_delay)
			adjust_position(basic_mob, target, targetting_datum, ranged_attack, friendly_fire_tolerance)
		if(ai_used_as_shield(in_the_way))
			push_past_shield(controller, target) // only rush real shields, not allies just standing nearby
		return AI_BEHAVIOR_DELAY
	if(!in_the_way)
		controller.clear_blackboard_key(BB_BASIC_MOB_SHIELDED_SINCE)
		controller.clear_blackboard_key(BB_BASIC_MOB_SHIELDED_FIRST_SINCE)
		controller.clear_blackboard_key(BB_BASIC_MOB_TAKING_THE_SHOT)
		controller.clear_blackboard_key(BB_BASIC_MOB_ALLY_IN_LANE_SINCE)

	controller.set_blackboard_key(hiding_location_key, hiding_target)

	if(ranged_attack?.effective_range && get_dist(basic_mob, final_target) > ranged_attack.effective_range)
		return AI_BEHAVIOR_DELAY // too far for it to reach
	if(!ranged_attack)
		basic_mob.RangedAttack(final_target)
		return AI_BEHAVIOR_DELAY
	var/datum/component/ranged_attacks/flamethrower/flamer = ranged_attack
	if(istype(flamer) && flamer.get_ally_in_spray(basic_mob, final_target))
		return AI_BEHAVIOR_DELAY // dont burn allies
	if(ranged_attack.splash_hits_us(final_target))
		return AI_BEHAVIOR_DELAY // too close, it'd catch us too
	if(!ranged_attack.try_start_volley())
		return AI_BEHAVIOR_DELAY
	ranged_attack.fire_volley(final_target, shots, burst_interval, ally_risk_tolerance = in_the_way ? null : friendly_fire_tolerance)
	return AI_BEHAVIOR_DELAY //only start the cooldown when the shot is shot

/datum/ai_behavior/basic_ranged_attack/finish_action(datum/ai_controller/controller, succeeded, target_key, targetting_datum_key, hiding_location_key)
	. = ..()
	if(!succeeded)
		forget_invalid_target(controller, target_key, targetting_datum_key)

/datum/ai_behavior/basic_ranged_attack/proc/get_friendly_in_the_way(mob/living/basic/basic_mob, atom/target, datum/targetting_datum/targetting_datum, datum/component/ranged_attacks/ranged_attack, friendly_fire_tolerance, turf/from)
	if(!isnull(friendly_fire_tolerance))
		var/list/risk = ranged_attack ? ranged_attack.friendly_fire_risk(target, from = from) : ai_friendly_fire_risk(basic_mob, target, 0, 0, get_ai_shot_pass_flags(basic_mob), from)
		return risk[1] > friendly_fire_tolerance ? risk[2] : null
	if(avoid_friendly_fire && targetting_datum)
		return check_friendly_in_path(basic_mob, target, targetting_datum, from)
	return null

// from is where we'd be shooting from, if not where we are
/datum/ai_behavior/basic_ranged_attack/proc/check_friendly_in_path(mob/living/source, atom/target, datum/targetting_datum/targetting_datum, turf/from)
	var/list/turfs_list = calculate_trajectory(from || source, target)
	for(var/turf/possible_turf as anything in turfs_list)

		for(var/mob/living/potential_friend in possible_turf)
			if(potential_friend == source || ai_shot_passes_over(potential_friend))
				continue // the dead and the downed don't catch shots, so they're no reason to hold fire, or bodies would stop us shooting for good
			if(!targetting_datum.can_attack(source, potential_friend))
				return potential_friend // who's in the way

	return null

// whether we shoot anyway, past one of ours who's in the way: only if they're helpless, like stunned and dragged about as a shield, and it's gone on long enough that they're being kept that way.
// Someone of ours who's just stood there can move, so we always wait for them
/datum/ai_behavior/basic_ranged_attack/proc/taking_the_shot(datum/ai_controller/controller, mob/living/basic/basic_mob, mob/living/in_the_way)
	var/shielded_since = controller.blackboard[BB_BASIC_MOB_SHIELDED_FIRST_SINCE]
	if(isnull(shielded_since))
		controller.set_blackboard_key(BB_BASIC_MOB_SHIELDED_FIRST_SINCE, world.time)
		return FALSE
	if(!in_the_way.is_incapacitated() || world.time - shielded_since < AI_SHIELDED_FIRE_TIME)
		return FALSE
	if(!controller.blackboard[BB_BASIC_MOB_TAKING_THE_SHOT])
		controller.set_blackboard_key(BB_BASIC_MOB_TAKING_THE_SHOT, TRUE)
		AI_LOG_DECISION(controller, "basic_ranged_attack: [in_the_way] has been kept in our way for [AI_SHIELDED_FIRE_TIME / 10] seconds, shooting anyway")
		ai_callout(basic_mob, AI_CALLOUT_SHOOTING_THROUGH_ALLY, interrupt = TRUE)
	return TRUE

// one of ours has been in our way for a while, like someone dragging them about as a shield, so we close in, where a shield's no use against a swing or a shove
/datum/ai_behavior/basic_ranged_attack/proc/push_past_shield(datum/ai_controller/controller, atom/target)
	var/shielded_since = controller.blackboard[BB_BASIC_MOB_SHIELDED_SINCE]
	if(isnull(shielded_since))
		controller.set_blackboard_key(BB_BASIC_MOB_SHIELDED_SINCE, world.time)
		return
	if(world.time - shielded_since < AI_SHIELDED_PUSH_TIME || world.time < controller.blackboard[BB_BASIC_MOB_PRESSING_UNTIL])
		return
	AI_LOG_DECISION(controller, "basic_ranged_attack: one of ours has been in the way of [target] for [AI_SHIELDED_PUSH_TIME / 10] seconds, closing in")
	controller.set_blackboard_key(BB_BASIC_MOB_PRESSING_UNTIL, world.time + AI_PRESS_TIME)
	controller.set_blackboard_key(BB_BASIC_MOB_SHIELDED_SINCE, world.time) // and again after another while, if it's still going on

// a step to somewhere we'd have a shot past whoever of ours is in the way. If there's nowhere, we stay put rather than shuffling back and forth, like at someone using one of ours as a shield
/datum/ai_behavior/basic_ranged_attack/proc/adjust_position(mob/living/living_pawn, atom/target, datum/targetting_datum/targetting_datum, datum/component/ranged_attacks/ranged_attack, friendly_fire_tolerance)
	if(LAZYLEN(living_pawn.do_afters))
		return // mid-climb, or anything else that moving would cancel
	var/turf/our_turf = get_turf(living_pawn)
	var/datum/ai_controller/controller = living_pawn.ai_controller
	if(controller?.blackboard[BB_BASIC_MOB_FIGHTING_COVER_TURF] == our_turf)
		return
	var/list/possible_turfs = list()

	for(var/direction in GLOB.alldirs)
		var/turf/target_turf = get_step(our_turf, direction)
		if(isnull(target_turf))
			continue
		if(target_turf.is_blocked_turf() || !ai_can_step_to(living_pawn, our_turf, target_turf) || get_dist(target_turf, target) > get_dist(living_pawn, target))
			continue
		if(get_friendly_in_the_way(living_pawn, target, targetting_datum, ranged_attack, friendly_fire_tolerance, target_turf))
			continue // no better from there
		possible_turfs += target_turf

	if(!length(possible_turfs))
		return
	var/turf/picked_turf = get_closest_atom(/turf, possible_turfs, target)
	ai_step_to(living_pawn, picked_turf, controller?.get_access())

/datum/ai_behavior/basic_ranged_attack/proc/calculate_trajectory(atom/source, atom/target)
	var/list/turf_list = get_line(source, target)
	var/list_length = length(turf_list) - 1
	for(var/i in 1 to list_length)
		var/turf/current_turf = turf_list[i]
		var/turf/next_turf = turf_list[i+1]
		var/direction_to_turf = get_dir(current_turf, next_turf)
		if(!ISDIAGONALDIR(direction_to_turf))
			continue

		for(var/cardinal_direction in GLOB.cardinals)
			if(cardinal_direction & direction_to_turf)
				turf_list += get_step(current_turf, cardinal_direction)

	turf_list -= get_turf(source)
	turf_list -= get_turf(target)

	return turf_list

/datum/ai_behavior/basic_ranged_attack/avoid_friendly_fire
	avoid_friendly_fire = TRUE


/datum/ai_behavior/fire_at_position
	action_cooldown = 1.5 SECONDS
	behavior_flags = AI_BEHAVIOR_CAN_PLAN_DURING_EXECUTION
	// past how far we can see, so we can fire back at someone shooting us from out of sight
	var/max_range = 15
	var/shots = 1
	var/burst_interval = 0.2 SECONDS
	//if TRUE, shots scatter around the spot rather than landing on it exactly
	var/scatter = TRUE

/datum/ai_behavior/fire_at_position/setup(datum/ai_controller/controller, position_key)
	. = ..()
	var/atom/position = controller.blackboard[position_key]
	return !QDELETED(position)

/datum/ai_behavior/fire_at_position/perform(seconds_per_tick, datum/ai_controller/controller, position_key)
	var/mob/living/basic/basic_mob = controller.pawn
	var/atom/position = controller.blackboard[position_key]
	if(QDELETED(position))
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
	var/turf/spot = get_turf(position)
	basic_mob.face_atom(spot)
	var/datum/component/ranged_attacks/ranged_attack = basic_mob.GetComponent(/datum/component/ranged_attacks)
	if(!ranged_attack || get_dist(basic_mob, spot) > max_range)
		return AI_BEHAVIOR_DELAY
	var/pass_flags = ranged_attack.get_pass_flags()
	if(!can_fire_blind_at(basic_mob, spot, ranged_attack, pass_flags))
		return AI_BEHAVIOR_DELAY
	var/turf/aim = spot
	if(scatter)
		aim = guess_sound_origin(spot, clamp(round(get_dist(basic_mob, spot) / 4), 1, 3))
		if(aim != spot && !can_fire_blind_at(basic_mob, aim, ranged_attack, pass_flags))
			aim = spot
	if(!ranged_attack.try_start_volley())
		return AI_BEHAVIOR_DELAY
	// follow-ups check for allies past the aim too, since blind shots carry on
	ranged_attack.fire_volley(aim, shots, burst_interval, ally_risk_tolerance = ai_friendly_fire_tolerance(controller, blind = TRUE), ally_watch_range = max_range)
	return AI_BEHAVIOR_DELAY

// whether firing at spot would get anywhere near it, for whether firing back is any use at all
/datum/ai_behavior/fire_at_position/proc/can_reach(mob/living/basic/basic_mob, turf/spot, datum/component/ranged_attacks/ranged_attack)
	var/distance = get_dist(basic_mob, spot)
	return distance <= max_range && (!ranged_attack.effective_range || distance <= ranged_attack.effective_range)

/datum/ai_behavior/fire_at_position/proc/can_fire_blind_at(mob/living/basic/basic_mob, turf/spot, datum/component/ranged_attacks/ranged_attack, pass_flags)
	if(ranged_attack.effective_range && get_dist(basic_mob, spot) > ranged_attack.effective_range)
		return FALSE // it wouldn't reach
	var/atom/blocker = get_shot_blocker(get_turf(basic_mob), spot, pass_flags = pass_flags) || get_tile_shot_blocker(spot, pass_flags)
	if(blocker && shot_wasted_on(basic_mob, blocker, ranged_attack))
		return FALSE // something's in the way we'd only be shooting
	var/datum/component/ranged_attacks/flamethrower/flamer = ranged_attack
	if(istype(flamer) && flamer.get_ally_in_spray(basic_mob, spot))
		return FALSE
	if(ranged_attack.splash_hits_us(spot))
		return FALSE
	// not just up to where we're aiming, as the shot carries on past it
	var/friendly_fire_tolerance = ai_friendly_fire_tolerance(basic_mob.ai_controller, blind = TRUE)
	if(!isnull(friendly_fire_tolerance))
		var/list/risk = ranged_attack.friendly_fire_risk(spot, max_range)
		return risk[1] <= friendly_fire_tolerance
	var/turf/shot_end = get_ranged_target_turf_direct(basic_mob, spot, max_range) || spot
	return !ally_in_line_of_fire(basic_mob, get_turf(basic_mob), shot_end)

/datum/ai_behavior/fire_at_position/proc/shot_wasted_on(mob/living/basic/basic_mob, atom/blocker, datum/component/ranged_attacks/ranged_attack)
	return !worth_shooting_through(basic_mob, blocker, ranged_attack.get_projectile_type())

/datum/ai_behavior/shove_away
	behavior_flags = AI_BEHAVIOR_REQUIRE_MOVEMENT | AI_BEHAVIOR_CAN_PLAN_DURING_EXECUTION
	required_distance = 1

/datum/ai_behavior/shove_away/setup(datum/ai_controller/controller, target_key)
	. = ..()
	var/mob/living/target = controller.blackboard[target_key]
	if(!isliving(target) || QDELETED(target))
		return FALSE
	set_movement_target(controller, target)

/datum/ai_behavior/shove_away/perform(seconds_per_tick, datum/ai_controller/controller, target_key)
	var/mob/living/living_pawn = controller.pawn
	var/mob/living/target = controller.blackboard[target_key]
	if(!isliving(target) || QDELETED(target) || !target.Adjacent(living_pawn))
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
	living_pawn.do_attack_animation(target, ATTACK_EFFECT_DISARM)
	playsound(target, 'sound/weapons/thudswoosh.ogg', 50, TRUE, -1)
	var/mob/living/carbon/human/human_target = target
	if(istype(human_target) && human_target.check_shields(living_pawn, 0, "[living_pawn]'s shove", attack_type = UNARMED_ATTACK))
		log_combat(living_pawn, target, "shoved", "blocked by their shield")
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_SUCCEEDED
	var/shove_dir = get_dir(living_pawn, target)
	if(!target.anchored && !target.buckled && target.Move(get_step(target, shove_dir), shove_dir))
		living_pawn.visible_message(span_danger("[living_pawn] shoves [target], pushing [target.p_them()]!"), \
			span_danger("You shove [target], pushing [target.p_them()]!"), span_hear("You hear aggressive shuffling!"), COMBAT_MESSAGE_RANGE, list(target))
		to_chat(target, span_userdanger("You're pushed by [living_pawn]!"))
		log_combat(living_pawn, target, "shoved", "pushing them")
	else
		living_pawn.visible_message(span_danger("[living_pawn] shoves [target]!"), \
			span_danger("You shove [target]!"), span_hear("You hear aggressive shuffling!"), COMBAT_MESSAGE_RANGE, list(target))
		to_chat(target, span_userdanger("You're shoved by [living_pawn]!"))
		log_combat(living_pawn, target, "shoved", "failing to move them")
	ai_callout(living_pawn, AI_CALLOUT_MELEE, subject = target)
	return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_SUCCEEDED
