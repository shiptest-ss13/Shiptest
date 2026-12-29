// Helpers for AI working out what it can see, in the light and the dark

/proc/ai_can_see(atom/viewer, atom/target, range = AI_DEFAULT_VISION_RANGE)
	var/turf/viewer_turf = get_turf(viewer)
	var/turf/target_turf = get_turf(target)
	if(!viewer_turf || !target_turf || viewer_turf.z != target_turf.z)
		return FALSE
	var/distance = get_dist(viewer_turf, target_turf)
	if(distance > range)
		return FALSE
	if(viewer_turf == target_turf)
		return TRUE
	if(ai_too_dark_to_see(viewer, target, target_turf, distance, range) || smoke_blocks_ai_sight(viewer, target, distance))
		return FALSE
	return (viewer in ai_cached_hearers(target, range)) && !ai_sight_blocked(viewer_turf, target_turf)

// virtual levels with an AI sight blocker on, so we skip the checks if the virtual level doesnt have one.
GLOBAL_LIST_EMPTY(ai_sight_blocker_virtual_levels)

/proc/get_ai_sense_line(atom/first, atom/second)
	if(first.x > second.x || (first.x == second.x && first.y > second.y))
		return get_line(second, first)
	return get_line(first, second)

// blocked by mapper vision blocker
/proc/ai_sight_blocked(turf/viewer_turf, turf/target_turf)
	if(!GLOB.ai_sight_blocker_virtual_levels["[viewer_turf.virtual_z]"])
		return FALSE
	for(var/turf/line_turf as anything in get_ai_sense_line(viewer_turf, target_turf))
		if(line_turf != viewer_turf && line_turf != target_turf && HAS_TRAIT(line_turf, TRAIT_AI_BLOCKS_SIGHT))
			return TRUE
	return FALSE

// through a scope, view pushed out towards looking_at and widened, so only that way, and only while we're facing it.
// For marksmen spotting whoever's sniping them from further than they'd otherwise see
/proc/ai_can_see_through_scope(mob/viewer, atom/target, turf/looking_at)
	var/datum/ai_controller/controller = viewer.ai_controller
	var/zoom = controller?.blackboard[BB_BASIC_MOB_SCOPE_ZOOM]
	if(!zoom || !looking_at)
		return FALSE
	var/turf/viewer_turf = get_turf(viewer)
	var/turf/target_turf = get_turf(target)
	if(!viewer_turf || !target_turf || viewer_turf.z != target_turf.z || viewer_turf == looking_at || !(get_dir(viewer_turf, looking_at) & viewer.dir))
		return FALSE
	var/turf/scope_center = get_ranged_target_turf_direct(viewer_turf, looking_at, zoom)
	if(get_dist(scope_center, target_turf) > controller.blackboard[BB_BASIC_MOB_SCOPE_VIEW])
		return FALSE
	return ai_can_see(viewer, target, get_dist(viewer_turf, target_turf)) // the line of sight and the dark, as ever

// whether it's too dark for viewer to make out target from distance tiles off, for when we already know there's a line of sight, like from hearers()
/proc/ai_too_dark_to_see(atom/viewer, atom/target, turf/target_turf, distance, range)
	if(distance <= max(2, round(range / 3)) || !ai_is_dark(target_turf) || is_ai_revealed_in_dark(target))
		return FALSE
	// humans only, others can see in dark mostly i guess
	var/mob/living/basic/human/human_viewer = viewer
	return istype(human_viewer) && human_viewer.see_in_dark < AI_NIGHT_VISION

// whether tactical smoke stops viewer making out target
/proc/smoke_blocks_ai_sight(atom/viewer, atom/target, distance)
	if(distance <= AI_SMOKE_SPOTTING_RANGE)
		return FALSE
	var/turf/viewer_turf = get_turf(viewer)
	if(!level_has_thick_tactical_smoke(viewer_turf))
		return FALSE
	var/turf/target_turf = get_turf(target)
	if(has_thick_tactical_smoke(viewer_turf))
		return distance > AI_INSIDE_SMOKE_VISION_RANGE && !is_ai_revealed_in_dark(target)
	if(has_thick_tactical_smoke(target_turf))
		return !is_ai_revealed_in_dark(target)
	for(var/turf/line_turf as anything in get_ai_sense_line(viewer_turf, target_turf))
		if(has_thick_tactical_smoke(line_turf))
			return TRUE
	return FALSE

// hearers(range, target), worked out once a tick for each target and range, as several AI looking at the same someone in the same tick would otherwise each work out the same thing
/proc/ai_cached_hearers(atom/target, range)
	var/list/hearers_cache = ai_tick_cache("hearers")
	var/key = "[REF(target)]-[range]"
	var/list/cached = hearers_cache[key]
	if(cached && cached[1] == target.loc)
		return cached[2]
	var/list/heard_by = hearers(range, target)
	hearers_cache[key] = list(target.loc, heard_by)
	return heard_by

/proc/get_ai_visible_mobs(mob/living/viewer, range)
	var/list/visible_cache = ai_tick_cache("visible_mobs")
	var/key = "[REF(viewer)]-[range]"
	var/list/cached = visible_cache[key]
	if(cached && cached[1] == viewer.loc)
		return cached[2]
	var/list/visible = list()
	var/turf/our_turf = get_turf(viewer)
	if(our_turf)
		for(var/mob/living/someone in ai_cached_hearers(viewer, range))
			if(someone == viewer)
				continue
			var/turf/their_turf = get_turf(someone)
			var/distance = get_dist(our_turf, their_turf)
			if(ai_too_dark_to_see(viewer, someone, their_turf, distance, range) || smoke_blocks_ai_sight(viewer, someone, distance) || ai_sight_blocked(our_turf, their_turf))
				continue
			visible += someone
	visible_cache[key] = list(viewer.loc, visible)
	return visible

GLOBAL_LIST_EMPTY(ai_revealed_in_dark)

/proc/ai_mark_revealed_in_dark(atom/thing, duration)
	if(length(GLOB.ai_revealed_in_dark) > 200) // forget those long since hidden again, so this doesn't grow forever
		for(var/old_ref in GLOB.ai_revealed_in_dark)
			if(GLOB.ai_revealed_in_dark[old_ref] < world.time)
				GLOB.ai_revealed_in_dark -= old_ref
	GLOB.ai_revealed_in_dark[REF(thing)] = world.time + duration

/proc/is_ai_revealed_in_dark(atom/thing)
	return GLOB.ai_revealed_in_dark[REF(thing)] > world.time

// whether spot is dark enough that AI only makes out what's there up close
/proc/ai_is_dark(turf/spot)
	return isturf(spot) && spot.get_lumcount() < AI_DARKNESS_THRESHOLD
