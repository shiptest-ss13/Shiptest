// warns those who get near them, and attacks them if ignored
/datum/ai_sensor/guard_territory
	/// How often we look about our territory
	var/check_interval = 1 SECONDS
	/// How long someone can stay after being warned before we go for them
	var/warning_time = 4 SECONDS
	/// Attack immediately if trespasser is in this range
	var/snap_range = 1
	/// How far past warn range they need to leave to no longer be trespassing, so players cant cheese the edge as easily
	var/edge_leeway = 2
	/// How long a trespasser has to stay out of our territory in sight before we let it go
	var/leave_time = 3 SECONDS
	/// How long a trespasser has to stay out of sight before we let it go
	var/forgive_time = 10 SECONDS

/datum/ai_sensor/guard_territory/sense(datum/ai_controller/controller, seconds_per_tick)
	if(world.time < controller.blackboard[BB_TERRITORY_NEXT_CHECK])
		return
	controller.set_blackboard_key(BB_TERRITORY_NEXT_CHECK, world.time + check_interval)
	var/territory_range = controller.blackboard[BB_TERRITORY_RANGE]
	var/mob/living/guard = controller.pawn
	if(!territory_range || !isturf(guard.loc))
		return
	var/turf/home = controller.blackboard[BB_BASIC_MOB_HOME_TURF]
	if(!home || home.z != guard.z)
		home = get_turf(guard) // no home yet, so it's wherever we are
	var/list/visible_mobs = get_ai_visible_mobs(guard, AI_VISION_RANGE(controller))
	update_trespassers(controller, home, visible_mobs, territory_range)
	var/list/intruders = find_intruders(controller, guard, home, visible_mobs, territory_range)
	var/list/warned = controller.blackboard[BB_TERRITORY_WARNED]
	for(var/mob/living/someone as anything in warned?.Copy())
		if(!(someone in intruders))
			controller.remove_thing_from_blackboard_key(BB_TERRITORY_WARNED, someone)

	var/fighting = !QDELETED(controller.blackboard[BB_BASIC_MOB_CURRENT_TARGET])
	var/warned_someone = FALSE
	for(var/mob/living/intruder as anything in intruders)
		var/warned_at = controller.blackboard[BB_TERRITORY_WARNED]?[intruder]
		if(get_dist(guard, intruder) > snap_range) // anyone this close gets it, warned or not
			if(isnull(warned_at))
				if(fighting) // too busy to warn anyone new
					continue
				controller.set_blackboard_key_assoc_lazylist(BB_TERRITORY_WARNED, intruder, world.time)
				AI_LOG_DECISION(controller, "guard_territory: warning off [intruder]")
				warned_someone = TRUE
				continue
			if(world.time - warned_at < warning_time)
				continue
		AI_LOG_DECISION(controller, "guard_territory: [intruder] didn't take the hint")
		if(!isnull(warned_at))
			controller.remove_thing_from_blackboard_key(BB_TERRITORY_WARNED, intruder)
		controller.set_blackboard_key_assoc_lazylist(BB_TERRITORY_TRESPASSERS, intruder, world.time)
		controller.clear_blackboard_key(BB_BASIC_MOB_NEXT_TARGET_SEARCH) // go for them now

	if(!warned_someone)
		return
	var/list/warnings = controller.blackboard[BB_TERRITORY_WARNINGS]
	if(length(warnings)) // one warning for everyone who turned up at once
		INVOKE_ASYNC(guard, TYPE_PROC_REF(/atom, manual_emote), pick(warnings))

/datum/ai_sensor/guard_territory/proc/find_intruders(datum/ai_controller/controller, mob/living/guard, turf/home, list/visible_mobs, territory_range)
	var/list/trespassers = controller.blackboard[BB_TERRITORY_TRESPASSERS]
	var/list/warned = controller.blackboard[BB_TERRITORY_WARNED]
	var/list/intruders = list()
	for(var/mob/living/someone as anything in visible_mobs)
		var/reach = (someone in warned) ? territory_range + edge_leeway : territory_range
		if(someone.stat != CONSCIOUS || (someone.status_flags & GODMODE) || get_dist(home, someone) > reach)
			continue
		if((someone in trespassers) || guard.faction_check_mob(someone))
			continue
		intruders += someone
	return intruders

// trespassers stay trespassers while we see them in our territory, and we let them go once they've left it or we've lost them
/datum/ai_sensor/guard_territory/proc/update_trespassers(datum/ai_controller/controller, turf/home, list/visible_mobs, territory_range)
	var/list/trespassers = controller.blackboard[BB_TERRITORY_TRESPASSERS]
	for(var/mob/living/trespasser as anything in trespassers?.Copy())
		var/in_sight = (trespasser in visible_mobs)
		if(in_sight && get_dist(home, trespasser) <= territory_range + edge_leeway)
			controller.set_blackboard_key_assoc_lazylist(BB_TERRITORY_TRESPASSERS, trespasser, world.time)
			continue
		if(world.time - trespassers[trespasser] > (in_sight ? leave_time : forgive_time))
			AI_LOG_DECISION(controller, "guard_territory: [trespasser] [in_sight ? "left our territory" : "is gone"], letting it go")
			controller.remove_thing_from_blackboard_key(BB_TERRITORY_TRESPASSERS, trespasser)
