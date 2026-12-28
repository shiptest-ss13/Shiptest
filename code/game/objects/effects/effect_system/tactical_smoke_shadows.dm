#define TACTICAL_SMOKE_VISIBLE_DEPTH 2 // how many tiles someone outside can see into smoke
#define SMOKE_SHADOWS_MAX_AGE (0.5 SECONDS) // how long shadows are reused for

GLOBAL_LIST_EMPTY_TYPED(tactical_smokes, /obj/effect/particle_effect/smoke/tactical)
GLOBAL_DATUM_INIT(tactical_smoke_watcher, /datum/tactical_smoke_watcher, new)
GLOBAL_LIST_EMPTY(smoke_sight_versions)

/proc/smoke_sight_changed(turf/changed_turf)
	if(changed_turf)
		GLOB.smoke_sight_versions["[changed_turf.z]"]++

// stays the same for as long as someone looking from here would have the same smoke shadows
/proc/smoke_sight_key(turf/eye_turf, list/view_size)
	return "[eye_turf.x],[eye_turf.y],[eye_turf.z]-[view_size[1]]x[view_size[2]]-[GLOB.smoke_sight_versions["[eye_turf.z]"]]"

/proc/level_has_thick_tactical_smoke(turf/spot)
	if(!spot || !length(GLOB.tactical_smokes))
		return FALSE
	var/list/smoky_levels = ai_tick_cache("smoky_levels")
	if(!smoky_levels["checked"])
		smoky_levels["checked"] = TRUE
		for(var/obj/effect/particle_effect/smoke/tactical/smoke as anything in GLOB.tactical_smokes)
			var/turf/smoke_turf = smoke.loc
			if(!smoke.thinned && isturf(smoke_turf))
				smoky_levels["[smoke_turf.virtual_z]"] = TRUE
	return smoky_levels["[spot.virtual_z]"]

/proc/can_see_through_tactical_smoke(mob/viewer)
	if(isobserver(viewer) || (viewer.sight & (SEE_TURFS|SEE_MOBS)))
		return TRUE
	var/mob/living/living_viewer = viewer
	if(!istype(living_viewer))
		return FALSE
	return living_viewer.has_status_effect(/datum/status_effect/smoke_concealed) || (locate(/obj/effect/particle_effect/smoke/tactical) in get_turf(living_viewer))

// for keeping shadows up to date
/datum/tactical_smoke_watcher

/datum/tactical_smoke_watcher/process(seconds_per_tick)
	if(!length(GLOB.tactical_smokes))
		for(var/client/player as anything in GLOB.clients)
			qdel(player?.mob?.GetComponent(/datum/component/smoke_shadows))
		return PROCESS_KILL
	for(var/client/player as anything in GLOB.clients)
		var/mob/viewer = player?.mob
		if(!viewer)
			continue
		var/datum/component/smoke_shadows/shadows = viewer.GetComponent(/datum/component/smoke_shadows)
		if(shadows)
			shadows.update()
		else if(length(tactical_smokes_near(player)))
			viewer.AddComponent(/datum/component/smoke_shadows)

/proc/tactical_smoke_view_size(client/player)
	var/list/view_size = getviewsize(player.view)
	return list(
		view_size[1] + 2 * CEILING(abs(player.pixel_x) / ICON_SIZE_X, 1),
		view_size[2] + 2 * CEILING(abs(player.pixel_y) / ICON_SIZE_Y, 1),
	)

/proc/has_thick_tactical_smoke(turf/spot)
	for(var/obj/effect/particle_effect/smoke/tactical/smoke in spot)
		if(!smoke.thinned)
			return TRUE
	return FALSE

/proc/tactical_smokes_near(client/player)
	. = list()
	var/turf/eye_turf = get_turf(player.eye)
	if(!eye_turf)
		return
	var/list/view_size = tactical_smoke_view_size(player)
	for(var/obj/effect/particle_effect/smoke/tactical/smoke as anything in GLOB.tactical_smokes)
		if(!smoke.thinned && smoke.z == eye_turf.z && abs(smoke.x - eye_turf.x) <= view_size[1] / 2 && abs(smoke.y - eye_turf.y) <= view_size[2] / 2)
			. += smoke

/proc/turfs_hidden_by_smoke(turf/center, view_range, list/smokes)
	. = list()
	for(var/turf/seen_turf in dview(view_range, center))
		.[seen_turf] = TRUE
	for(var/obj/effect/particle_effect/smoke/tactical/smoke as anything in smokes)
		smoke.opacity = TRUE
	var/list/seen_through_smoke = dview(view_range, center)
	for(var/obj/effect/particle_effect/smoke/tactical/smoke as anything in smokes)
		smoke.opacity = FALSE
	for(var/turf/seen_turf in seen_through_smoke)
		. -= seen_turf
	// opaque smoke would only show its first tile, so let them see a little further in
	for(var/depth in 2 to TACTICAL_SMOKE_VISIBLE_DEPTH)
		var/list/next_layer = list()
		for(var/obj/effect/particle_effect/smoke/tactical/smoke as anything in smokes)
			if(!.[smoke.loc])
				continue
			for(var/direction in GLOB.cardinals)
				var/turf/neighbor = get_step(smoke, direction)
				if(neighbor && !.[neighbor] && has_thick_tactical_smoke(neighbor))
					next_layer += smoke.loc
					break
		. -= next_layer
	for(var/obj/effect/particle_effect/smoke/tactical/smoke as anything in smokes)
		if(!.[smoke.loc])
			continue
		for(var/mob/living/occupant in smoke.loc)
			if(is_ai_revealed_in_dark(occupant))
				. -= smoke.loc
				break

/datum/component/smoke_shadows
	var/client/viewer_client
	var/list/shadows = list()
	var/shadows_key
	var/shadows_time = 0

/datum/component/smoke_shadows/Initialize()
	var/mob/viewer = parent
	if(!istype(viewer) || !viewer.client)
		return COMPONENT_INCOMPATIBLE
	viewer_client = viewer.client

/datum/component/smoke_shadows/RegisterWithParent()
	RegisterSignal(parent, COMSIG_MOVABLE_MOVED, PROC_REF(on_moved))
	RegisterSignal(parent, COMSIG_MOB_LOGOUT, PROC_REF(on_logout))
	update()

/datum/component/smoke_shadows/UnregisterFromParent()
	UnregisterSignal(parent, list(COMSIG_MOVABLE_MOVED, COMSIG_MOB_LOGOUT))

/datum/component/smoke_shadows/Destroy()
	set_hidden_turfs(list())
	viewer_client = null
	return ..()

/datum/component/smoke_shadows/proc/on_moved()
	SIGNAL_HANDLER
	update()

/datum/component/smoke_shadows/proc/on_logout()
	SIGNAL_HANDLER
	qdel(src)

/datum/component/smoke_shadows/proc/update()
	var/mob/viewer = parent
	var/see_through = can_see_through_tactical_smoke(viewer)
	var/atom/movable/screen/plane_master/tactical_smoke/smoke_plane = viewer.hud_used?.plane_masters["[TACTICAL_SMOKE_PLANE]"]
	smoke_plane?.set_inside(see_through)
	var/turf/eye_turf = get_turf(viewer_client?.eye)
	if(see_through || !eye_turf)
		clear_shadows()
		return
	var/list/view_size = tactical_smoke_view_size(viewer_client)
	var/new_key = smoke_sight_key(eye_turf, view_size)
	if(new_key == shadows_key && world.time < shadows_time + SMOKE_SHADOWS_MAX_AGE)
		return
	shadows_key = new_key
	shadows_time = world.time
	var/list/smokes = tactical_smokes_near(viewer_client)
	set_hidden_turfs(length(smokes) ? turfs_hidden_by_smoke(eye_turf, "[view_size[1]]x[view_size[2]]", smokes) : list())

/datum/component/smoke_shadows/proc/clear_shadows()
	shadows_key = null
	set_hidden_turfs(list())

/datum/component/smoke_shadows/proc/set_hidden_turfs(list/hidden_turfs)
	var/list/removed_images = list()
	for(var/turf/old_turf as anything in shadows)
		if(!hidden_turfs[old_turf])
			removed_images += shadows[old_turf]
			shadows -= old_turf
	var/list/added_images = list()
	for(var/turf/hidden_turf as anything in hidden_turfs)
		if(shadows[hidden_turf])
			continue
		var/image/shadow = image('icons/effects/alphacolors.dmi', hidden_turf, "white")
		shadow.color = COLOR_BLACK
		shadow.plane = TACTICAL_SMOKE_SHADOW_PLANE
		shadow.appearance_flags = RESET_COLOR | RESET_ALPHA | RESET_TRANSFORM
		shadows[hidden_turf] = shadow
		added_images += shadow
	if(!viewer_client)
		return
	viewer_client.images -= removed_images
	viewer_client.images += added_images

#undef TACTICAL_SMOKE_VISIBLE_DEPTH
#undef SMOKE_SHADOWS_MAX_AGE
