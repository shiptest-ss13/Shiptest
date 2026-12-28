// explosives about to go off, like a primed grenade or ticking c4, as list(explosive = list(danger radius, when it goes off))
GLOBAL_LIST_EMPTY(ai_live_explosives)

// tell AI an explosive's about to go off, and how far it'd hurt them
/proc/ai_note_live_explosive(atom/explosive, danger_radius, fuse_time)
	if(danger_radius <= 0)
		return
	GLOB.ai_live_explosives[explosive] = list(danger_radius, world.time + fuse_time)
	var/turf/explosive_turf = ai_explosive_turf(explosive)
	if(!explosive_turf)
		return
	for(var/mob/living/listener as anything in GLOB.ai_gunfire_listeners) // notify nearby mobs too
		var/datum/ai_controller/controller = listener.ai_controller
		if(!controller || listener.z != explosive_turf.z || get_dist(listener, explosive_turf) > danger_radius + AI_DEFAULT_VISION_RANGE)
			continue
		controller.wake_up()
		COOLDOWN_RESET(controller, failed_planning_cooldown)
		controller.next_low_priority_plan = 0

// how far a grenade's blast or shrapnel would hurt, or 0 if it's not that kind of grenade, like smoke
/proc/ai_grenade_danger_radius(obj/item/grenade/grenade, stinging_shrapnel = TRUE)
	var/shrapnel_radius = grenade.shrapnel_radius
	if(!stinging_shrapnel && ai_shrapnel_only_stings(grenade.shrapnel_type))
		shrapnel_radius = 0
	. = max(grenade.ex_dev, grenade.ex_heavy, grenade.ex_light, grenade.ex_flame, shrapnel_radius)
	var/obj/item/grenade/flashbang/flashbang = grenade
	if(istype(flashbang))
		. = max(., flashbang.flashbang_range)
	var/obj/item/grenade/stingbang/stingbang = grenade
	if(istype(stingbang))
		. = max(., stingbang.flashbang_range)

// whether explosive is a grenade we, or one of ours, threw, and nobody's picked up since
/proc/ai_thrown_by_our_side(mob/living/pawn, atom/explosive)
	var/obj/item/grenade/grenade = explosive
	if(!istype(grenade))
		return FALSE
	if(grenade.ai_thrower?.resolve() == pawn)
		return TRUE
	return length(grenade.ai_thrower_factions) && faction_check(pawn.faction, grenade.ai_thrower_factions) // by its factions, as whoever threw it may be dead and gone by now

// ai_grenade_danger_radius() for a type of grenade, before there's one to ask, worked out once for each type
/proc/ai_grenade_type_danger_radius(grenade_type, stinging_shrapnel = TRUE)
	var/static/list/radius_by_type = list()
	var/static/list/harm_radius_by_type = list()
	var/list/cache = stinging_shrapnel ? radius_by_type : harm_radius_by_type
	if(isnull(cache[grenade_type]))
		var/obj/item/grenade/grenade = new grenade_type
		cache[grenade_type] = ai_grenade_danger_radius(grenade, stinging_shrapnel)
		qdel(grenade)
	return cache[grenade_type]

// whether shrapnel of this type does more to wind than to wound, like a stingbang's gel clumps
/proc/ai_shrapnel_only_stings(projectile_type)
	var/obj/projectile/projectile = projectile_type
	return ispath(projectile_type, /obj/projectile) && initial(projectile.stamina) > initial(projectile.damage)

// get clear of explosives we can see that are about to go off, before anything else
/datum/ai_planning_subtree/flee_explosives
	//how much further than its blast we run, to be sure
	var/safety_margin = AI_EXPLOSIVE_SAFETY_MARGIN
	var/datum/ai_behavior/cover_fire_behavior = /datum/ai_behavior/basic_ranged_attack/human
	var/datum/ai_behavior/basic_melee_attack/melee_behavior = /datum/ai_behavior/basic_melee_attack/in_passing

/datum/ai_planning_subtree/flee_explosives/SelectBehaviors(datum/ai_controller/controller, seconds_per_tick)
	. = ..()
	var/list/danger = find_danger(controller)
	if(!danger)
		// remembered until it goes off, so stepping back near it doesn't make us call it out again
		var/atom/fled_explosive = controller.blackboard[BB_BASIC_MOB_FLEEING_EXPLOSIVE]
		if(fled_explosive && (QDELETED(fled_explosive) || !GLOB.ai_live_explosives[fled_explosive]))
			controller.clear_blackboard_key(BB_BASIC_MOB_FLEEING_EXPLOSIVE)
		return
	var/atom/explosive = danger[1]
	var/ours = ai_thrown_by_our_side(controller.pawn, explosive)
	if(controller.blackboard[BB_BASIC_MOB_FLEEING_EXPLOSIVE] == explosive && controller.blackboard[BB_BASIC_MOB_FLEEING_OUR_OWN] && !ours)
		controller.clear_blackboard_key(BB_BASIC_MOB_FLEEING_EXPLOSIVE) // one of ours threw it, but someone's picked it up since, likely to throw it back at us, so it's news
	if(controller.blackboard[BB_BASIC_MOB_FLEEING_EXPLOSIVE] != explosive)
		controller.set_blackboard_key(BB_BASIC_MOB_FLEEING_EXPLOSIVE, explosive)
		controller.set_blackboard_key(BB_BASIC_MOB_FLEEING_OUR_OWN, ours)
		// decided once for each explosive, as a long shot rather than something we keep trying
		var/throw_back_chance = controller.blackboard[BB_BASIC_MOB_THROW_BACK_CHANCE]
		if(throw_back_chance && !has_straight_escape(controller, ai_explosive_turf(explosive), danger[2] + safety_margin))
			throw_back_chance = min(throw_back_chance * AI_CORNERED_THROW_BACK_FACTOR, 100) // boxed in with it, like in an alcove it's landed in the mouth of, so we're likelier to chance it, though still rare
		var/throwing_back = !ours && istype(explosive, /obj/item/grenade) && !istype(explosive, /obj/item/grenade/c4) && prob(throw_back_chance)
		controller.set_blackboard_key(BB_BASIC_MOB_THROWING_BACK, throwing_back)
		controller.clear_blackboard_key(BB_BASIC_MOB_THROW_BACK_AT)
		AI_LOG_DECISION(controller, "flee_explosives: [explosive] is about to go off, [throwing_back ? "throwing it back if it lands by us" : "getting clear"]")
		if(!throwing_back && !ours)
			ai_callout(controller.pawn, AI_CALLOUT_GRENADE, interrupt = TRUE) // or we call it once we know if we're grabbing it or running. Ours, our thrower already called
	if(controller.blackboard[BB_BASIC_MOB_THROWING_BACK])
		var/atom/movable/thrown_explosive = ai_explosive_holder(explosive) // or the sack it's in
		if(thrown_explosive.throwing)
			return SUBTREE_RETURN_FINISH_PLANNING // still coming at us, so we see where it lands
		var/throw_back_at = controller.blackboard[BB_BASIC_MOB_THROW_BACK_AT]
		// before we start reacting, there has to be time left for the throw once we're done, or we'd stand there only to run with a second less
		if(can_throw_back(controller, explosive, isnull(throw_back_at) ? AI_THROW_BACK_REACTION_TIME : 0))
			if(isnull(throw_back_at))
				controller.set_blackboard_key(BB_BASIC_MOB_THROW_BACK_AT, world.time + AI_THROW_BACK_REACTION_TIME)
				ai_callout(controller.pawn, AI_CALLOUT_THROW_BACK, interrupt = TRUE)
				return SUBTREE_RETURN_FINISH_PLANNING
			if(world.time < throw_back_at)
				return SUBTREE_RETURN_FINISH_PLANNING // a moment to react, rather than snatching it up the instant it lands
			controller.queue_behavior(/datum/ai_behavior/throw_back_explosive, BB_BASIC_MOB_FLEEING_EXPLOSIVE)
			return SUBTREE_RETURN_FINISH_PLANNING
	if(controller.blackboard[BB_BASIC_MOB_THROWING_BACK])
		controller.set_blackboard_key(BB_BASIC_MOB_THROWING_BACK, FALSE) // too late for that now, or it's out of reach, so we run
		if(isnull(controller.blackboard[BB_BASIC_MOB_THROW_BACK_AT]))
			ai_callout(controller.pawn, AI_CALLOUT_GRENADE, interrupt = TRUE) // we never went for it, so we've not called it yet
	if(get_dist(controller.pawn, ai_explosive_turf(explosive)) >= danger[2] + safety_margin)
		return // far enough off already, so we get on with the fight while it goes off, and run again if we're drawn back in
	controller.queue_behavior(/datum/ai_behavior/run_away_from_target/explosive, BB_BASIC_MOB_FLEEING_EXPLOSIVE, danger[2] + safety_margin)
	var/conditions = controller.get_conditions()
	if(conditions & AI_CONDITION_HAS_RANGED_ATTACK)
		if(controller.blackboard[BB_BASIC_MOB_TARGET_IN_SIGHT] == TRUE)
			controller.queue_behavior(cover_fire_behavior, BB_BASIC_MOB_CURRENT_TARGET, BB_TARGETTING_DATUM, BB_BASIC_MOB_CURRENT_TARGET_HIDING_LOCATION)
	else if((conditions & AI_CONDITION_TARGET_ADJACENT) && !ai_is_downed(controller.blackboard[BB_BASIC_MOB_CURRENT_TARGET]))
		controller.queue_behavior(melee_behavior, BB_BASIC_MOB_CURRENT_TARGET, BB_TARGETTING_DATUM, BB_BASIC_MOB_CURRENT_TARGET_HIDING_LOCATION)
	return SUBTREE_RETURN_FINISH_PLANNING

// running from an explosive, and away from whoever we're fighting too if there's any way to, rather than straight at them
/datum/ai_behavior/run_away_from_target/explosive

/datum/ai_behavior/run_away_from_target/explosive/get_danger_turf(atom/target)
	return ai_explosive_turf(target)

/datum/ai_behavior/run_away_from_target/explosive/perform(seconds_per_tick, datum/ai_controller/controller, target_key, flee_distance)
	var/atom/explosive = controller.blackboard[target_key]
	var/turf/danger_turf = QDELETED(explosive) ? null : get_danger_turf(explosive)
	if(danger_turf && danger_turf != controller.blackboard[BB_BASIC_MOB_FLEEING_FROM_TURF])
		plot_path_away(controller, explosive, flee_distance) // explosive has moved, replan
	else if(danger_turf && get_turf(controller.pawn) == controller.current_movement_target)
		if(world.time < controller.blackboard[BB_BASIC_MOB_NEXT_ESCAPE_LOOK])
			return AI_BEHAVIOR_INSTANT
		controller.set_blackboard_key(BB_BASIC_MOB_NEXT_ESCAPE_LOOK, world.time + AI_TRAPPED_LOOK_INTERVAL)
		var/list/info = GLOB.ai_live_explosives[explosive]
		if(info && !ai_clear_of_blast(controller.pawn.loc, danger_turf, info[1]))
			plot_path_away(controller, explosive, flee_distance) // in case a way opened up somehow
		return AI_BEHAVIOR_INSTANT
	return ..()

/datum/ai_behavior/run_away_from_target/explosive/plot_path_away(datum/ai_controller/controller, atom/target, flee_distance)
	var/turf/our_turf = get_turf(controller.pawn)
	var/turf/explosive_turf = get_danger_turf(target)
	controller.set_blackboard_key(BB_BASIC_MOB_FLEEING_FROM_TURF, explosive_turf)
	COOLDOWN_RESET(controller, repath_cooldown)
	var/atom/enemy = controller.blackboard[BB_BASIC_MOB_CURRENT_TARGET]
	var/turf/enemy_turf = QDELETED(enemy) ? null : get_turf(enemy)
	if(!our_turf || !explosive_turf)
		return ..()
	var/turf/best
	var/best_distance_from_enemy = -1
	for(var/turf/destination as anything in ai_straight_escape_spots(controller.pawn, our_turf, explosive_turf, flee_distance))
		if(AI_NO_PATH_TO_RECENTLY(controller, destination, AI_NO_PATH_MEMORY))
			continue
		if(!enemy_turf)
			best = destination
			break // nobody to keep away from, so the straightest way out
		var/distance_from_enemy = get_dist(destination, enemy_turf)
		if(distance_from_enemy > best_distance_from_enemy)
			best = destination
			best_distance_from_enemy = distance_from_enemy
	if(!best)
		best = find_blast_shelter(controller, target, our_turf, explosive_turf, flee_distance, enemy_turf) // nowhere clear of it straight away from it, like in a corridor, so anywhere that is, even past it or towards them, as stood by it is worst of all
	set_movement_target(controller, best)
	return TRUE

// the nearest spot we can get to that's clear of the blast, or as far away as possible
/datum/ai_behavior/run_away_from_target/explosive/proc/find_blast_shelter(datum/ai_controller/controller, atom/explosive, turf/our_turf, turf/explosive_turf, flee_distance, turf/enemy_turf)
	var/mob/living/living_pawn = controller.pawn
	var/turf/best
	var/best_steps
	var/best_distance_from_enemy = -1
	var/turf/furthest = our_turf
	var/furthest_distance = ai_blast_distance(our_turf, explosive_turf)
	var/our_distance = get_dist(our_turf, explosive_turf)
	var/list/info = GLOB.ai_live_explosives[explosive]
	var/blast_radius = info ? info[1] : flee_distance
	var/turf/back_off_to = our_distance > blast_radius ? our_turf : null
	// search as close as possible first greedily to try to keep things cheap
	for(var/search_range in list(flee_distance + 2, flee_distance + our_distance))
		var/list/reachable = ai_reachable_turfs(living_pawn, search_range)
		for(var/turf/candidate as anything in reachable)
			if(best && reachable[candidate] > best_steps)
				break
			if(candidate != our_turf && (candidate.is_blocked_turf(TRUE, living_pawn) || !ai_can_stand_on(living_pawn, candidate) || AI_NO_PATH_TO_RECENTLY(controller, candidate, AI_NO_PATH_MEMORY)))
				continue
			var/candidate_distance = get_dist(candidate, explosive_turf)
			if(candidate_distance < flee_distance)
				var/blast_distance = ai_blast_distance(candidate, explosive_turf)
				var/ducking_closer = candidate_distance < our_distance || (candidate_distance == our_distance && !our_turf.Adjacent(candidate) && candidate != our_turf)
				if(ducking_closer || blast_distance < blast_radius || !isclosedturf(get_shot_blocker(explosive_turf, candidate, pass_flags = NONE)))
					if(blast_distance > furthest_distance)
						furthest = candidate
						furthest_distance = blast_distance
						if(candidate_distance > blast_radius && reachable[candidate] < candidate_distance)
							back_off_to = candidate
					continue
			if(!best && back_off_to)
				return back_off_to
			var/distance_from_enemy = enemy_turf ? get_dist(candidate, enemy_turf) : 0
			if(distance_from_enemy > best_distance_from_enemy)
				best = candidate
				best_steps = reachable[candidate]
				best_distance_from_enemy = distance_from_enemy
		if(best || back_off_to)
			return best || back_off_to
		if(our_distance <= 2)
			break
	return furthest

// whether there's a straight way out from the explosive at explosive_turf, rather than being boxed in with it
/datum/ai_planning_subtree/flee_explosives/proc/has_straight_escape(datum/ai_controller/controller, turf/explosive_turf, flee_distance)
	var/turf/our_turf = get_turf(controller.pawn)
	if(!our_turf || !explosive_turf)
		return TRUE
	return length(ai_straight_escape_spots(controller.pawn, our_turf, explosive_turf, flee_distance)) > 0

// get straight line escape route first
/proc/ai_straight_escape_spots(mob/living/mover, turf/our_turf, turf/explosive_turf, flee_distance)
	var/static/list/angle_offsets = list(0, 45, -45, 90, -90, 135, -135)
	. = list()
	for(var/turf/destination as anything in ai_spots_away_from(mover, our_turf, explosive_turf, flee_distance, angle_offsets, min_danger_distance = flee_distance))
		if(can_walk_straight_to(mover, destination)) // not the far side of a wall
			. += destination

// whether explosive's a grenade lying right by us with time left on it to pick up and throw, rather than something planted like c4. Or something loose it's in, like a sack, which goes back sack and all
/datum/ai_planning_subtree/flee_explosives/proc/can_throw_back(datum/ai_controller/controller, atom/explosive, time_before_throw = 0)
	var/obj/item/grenade/grenade = explosive
	if(!istype(grenade) || istype(grenade, /obj/item/grenade/c4))
		return FALSE
	var/obj/item/thrown = ai_explosive_holder(grenade)
	if(!istype(thrown) || thrown.anchored || !isturf(thrown.loc))
		return FALSE // in someone's hand or bag, or in something nobody could throw, like a locker
	var/distance = get_dist(controller.pawn, thrown)
	if(distance > AI_THROW_BACK_REACH)
		return FALSE
	if(distance > 1)
		if(!can_walk_straight_to(controller.pawn, get_turf(thrown)))
			return FALSE // nothing in the way of the step to it
		time_before_throw += AI_THROW_BACK_STEP_TIME
	if(ai_thrown_by_our_side(controller.pawn, grenade))
		return FALSE // one of ours threw it, so it's meant for them, and we just get clear
	var/list/info = GLOB.ai_live_explosives[grenade]
	return info && info[2] - world.time - time_before_throw >= AI_THROW_BACK_MINIMUM_FUSE

// the nearest live explosive we can see that we're within reach of, as list(explosive, danger radius), or null
/datum/ai_planning_subtree/flee_explosives/proc/find_danger(datum/ai_controller/controller)
	if(!length(GLOB.ai_live_explosives))
		return null
	var/turf/our_turf = get_turf(controller.pawn)
	var/atom/fled_explosive = controller.blackboard[BB_BASIC_MOB_FLEEING_EXPLOSIVE]
	var/list/nearest
	var/nearest_distance = INFINITY
	for(var/atom/explosive as anything in GLOB.ai_live_explosives)
		var/list/info = GLOB.ai_live_explosives[explosive]
		if(QDELETED(explosive) || world.time > info[2] + 1 SECONDS)
			GLOB.ai_live_explosives -= explosive // gone off, or defused and thrown away
			continue
		// ied in sack cheese prevention
		var/atom/movable/outermost = ai_explosive_holder(explosive)
		if(ismob(outermost))
			continue
		var/turf/explosive_turf = ai_explosive_turf(explosive)
		if(!our_turf || !explosive_turf || explosive_turf.z != our_turf.z)
			continue
		var/distance = get_dist(our_turf, explosive_turf)
		// stop ducking back in!!!!
		var/reach = info[1] + (explosive == fled_explosive ? safety_margin : 1)
		if(distance > reach || distance >= nearest_distance)
			continue
		if(distance > AI_EXPLOSIVE_NOTICE_RANGE && explosive != fled_explosive && !ai_can_see(controller.pawn, outermost, AI_VISION_RANGE(controller))) // one we're already running from we remember, rather than forgetting it in the dark
			continue
		nearest = list(explosive, info[1])
		nearest_distance = distance
	return nearest

// pick up the grenade by us and throw it back at whoever we're fighting, or just away from us, as long as none of ours is in the way
/datum/ai_behavior/throw_back_explosive
	behavior_flags = AI_BEHAVIOR_REQUIRE_MOVEMENT | AI_BEHAVIOR_CAN_PLAN_DURING_EXECUTION
	required_distance = 1
	action_cooldown = 0
	//how far we throw it
	var/throw_range = 6

/datum/ai_behavior/throw_back_explosive/setup(datum/ai_controller/controller, explosive_key)
	. = ..()
	return move_to_key(controller, explosive_key)

/datum/ai_behavior/throw_back_explosive/perform(seconds_per_tick, datum/ai_controller/controller, explosive_key)
	var/mob/living/basic/basic_mob = controller.pawn
	var/obj/item/grenade/grenade = controller.blackboard[explosive_key]
	var/obj/item/thrown = istype(grenade) ? ai_explosive_holder(grenade) : null // the grenade, or the sack it's in
	if(!istype(thrown) || thrown.anchored || !isturf(thrown.loc))
		return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED
	var/turf/our_turf = get_turf(basic_mob)
	var/clear_distance = min(ai_grenade_danger_radius(grenade) + 1, throw_range)
	var/turf/throw_at_turf
	var/atom/target = controller.blackboard[BB_BASIC_MOB_CURRENT_TARGET]
	if(!QDELETED(target) && get_turf(target) != our_turf)
		throw_at_turf = get_ranged_target_turf_direct(basic_mob, target, throw_range)
		if(!good_throw_back(basic_mob, our_turf, throw_at_turf, clear_distance))
			throw_at_turf = null
	if(!throw_at_turf)
		// nobody to throw it at, or something's in the way, so just away from where it landed
		var/away_dir = get_turf(thrown) == our_turf ? pick(GLOB.alldirs) : get_dir(thrown, basic_mob)
		for(var/turn_angle in list(0, 45, -45, 90, -90, 135, -135, 180))
			var/turf/candidate = get_ranged_target_turf(basic_mob, turn(away_dir, turn_angle), throw_range)
			if(good_throw_back(basic_mob, our_turf, candidate, clear_distance))
				throw_at_turf = candidate
				break
		if(!throw_at_turf)
			return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_FAILED // nowhere clear to throw it, so we run instead
	grenade.set_ai_thrower(basic_mob) // ours now, so those we threw it at call it, and we don't
	basic_mob.visible_message(span_danger("[basic_mob] grabs [thrown] and throws it back!"))
	thrown.forceMove(our_turf)
	thrown.throw_at(throw_at_turf, throw_range, 2, basic_mob)
	controller.set_blackboard_key(BB_BASIC_MOB_THROWING_BACK, FALSE)
	return AI_BEHAVIOR_INSTANT | AI_BEHAVIOR_SUCCEEDED

// check whether a throw would manage to get past clear_distance
/datum/ai_behavior/throw_back_explosive/proc/good_throw_back(mob/living/thrower, turf/start, turf/finish, clear_distance)
	if(!finish || finish == start || ally_in_line_of_fire(thrower, start, finish))
		return FALSE
	var/turf/previous_turf
	for(var/turf/line_turf as anything in get_line(start, finish))
		if(line_turf == start)
			previous_turf = line_turf
			continue
		if(get_dist(start, line_turf) > clear_distance)
			return TRUE
		if(line_turf.density)
			return FALSE
		var/step_dir = get_dir(previous_turf, line_turf)
		for(var/atom/movable/thing as anything in previous_turf)
			if(thing.density && (thing.flags_1 & ON_BORDER_1) && (thing.dir & step_dir) && !(thing.pass_flags_self & LETPASSTHROW))
				return FALSE // i love edge blockers
		for(var/atom/movable/thing as anything in line_turf)
			if(thing == thrower || !thing.density || (thing.pass_flags_self & LETPASSTHROW))
				continue
			if(!(thing.flags_1 & ON_BORDER_1) || (thing.dir & turn(step_dir, 180)))
				return FALSE
		previous_turf = line_turf
	return TRUE

/datum/ai_behavior/throw_back_explosive/finish_action(datum/ai_controller/controller, succeeded, explosive_key)
	. = ..()
	stop_our_movement(controller)
	if(!succeeded)
		controller.set_blackboard_key(BB_BASIC_MOB_THROWING_BACK, FALSE) // run instead

// whether there's an explosive about to go off on the same z-level as thing, usually none at all, so this is quick
/proc/live_explosive_on_level(atom/thing)
	if(!length(GLOB.ai_live_explosives) || !thing)
		return FALSE
	var/our_z = thing.z
	for(var/atom/explosive as anything in GLOB.ai_live_explosives)
		var/list/info = GLOB.ai_live_explosives[explosive]
		if(QDELETED(explosive) || world.time > info[2] + 1 SECONDS)
			GLOB.ai_live_explosives -= explosive // gone off, or defused and thrown away, so it's not held onto until someone flees
			continue
		var/turf/explosive_turf = ai_explosive_turf(explosive)
		if(explosive_turf?.z == our_z)
			return TRUE
	return FALSE

// where an explosive will go off
/proc/ai_explosive_turf(atom/explosive)
	var/obj/item/grenade/grenade = explosive
	return istype(grenade) ? grenade.get_blast_turf() : get_turf(explosive)

// whether spot is out of a blast's reach, or behind a wall that's enough to stop it
/proc/ai_clear_of_blast(turf/spot, turf/explosive_turf, blast_radius)
	if(get_dist(spot, explosive_turf) > blast_radius)
		return TRUE
	return ai_blast_distance(spot, explosive_turf) >= blast_radius && isclosedturf(get_shot_blocker(explosive_turf, spot, pass_flags = NONE))

// how far spot is from a blast
/proc/ai_blast_distance(turf/spot, turf/explosive_turf)
	. = cheap_hypotenuse(spot.x, spot.y, explosive_turf.x, explosive_turf.y)
	var/turf/on_the_way = spot
	while(on_the_way != explosive_turf)
		on_the_way = get_step_towards(on_the_way, explosive_turf)
		if(!on_the_way)
			return
		if(on_the_way.density && on_the_way != explosive_turf)
			. += on_the_way.explosion_block

// see if explosives is in another container
/proc/ai_explosive_holder(atom/movable/explosive)
	var/atom/movable/outermost = explosive
	var/obj/item/grenade/c4/charge = explosive
	if(istype(charge) && charge.target)
		outermost = charge.target // what it's planted on, which can be a wall
	while(ismovable(outermost.loc) && !ismob(outermost))
		outermost = outermost.loc
	return outermost

// DONT pathfind back into the blastrange dummy
/proc/ai_steps_into_blast(datum/ai_controller/controller, turf/start, turf/finish)
	var/atom/explosive = controller.blackboard[BB_BASIC_MOB_FLEEING_EXPLOSIVE]
	if(!explosive || !start || !finish)
		return FALSE
	var/list/info = GLOB.ai_live_explosives[explosive]
	var/turf/explosive_turf = ai_explosive_turf(explosive)
	if(!info || !explosive_turf || explosive_turf.z != finish.z)
		return FALSE
	var/safe_distance = info[1] + AI_EXPLOSIVE_SAFETY_MARGIN
	return get_dist(start, explosive_turf) >= safe_distance && get_dist(finish, explosive_turf) < safe_distance
