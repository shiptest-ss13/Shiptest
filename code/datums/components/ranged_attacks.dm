/**
 * Configurable ranged attack for basic mobs.
 */
/datum/component/ranged_attacks
	/// What kind of casing do we use to fire?
	var/casing_type
	/// What kind of projectile to we fire? Use only one of this or casing_type
	var/projectile_type
	/// Sound to play when we fire our projectile
	var/projectile_sound
	/// how many shots we will fire
	var/burst_shots
	/// intervals between shots
	var/burst_intervals
	/// Time to wait between volleys, enforced by the AI firing them, see /datum/ai_behavior/basic_ranged_attack. Null leaves it to the AI's own cooldown
	var/cooldown_time
	/// How much spread does a shot have?
	var/spread = 2
	/// How far our attack actually reaches, for things like flamethrowers. Null for as far as our AI would shoot
	var/effective_range
	/// If FALSE, we don't fire a casing or projectile, like a flamethrower, so neither need setting
	var/needs_ammo = TRUE
	/// Tracks time between shots
	COOLDOWN_DECLARE(fire_cooldown)
	/// With a player at the controls, how many more shots of their current burst are still to come, which the cooldown lets through
	var/player_follow_ups_owed = 0
	/// When our current volley's last follow-up shot fires
	var/volley_ends_at = 0
	/// Extra spread on the AI's first volley at someone, before it's settled its aim
	var/first_contact_spread = 0
	/// Until when our shots get first_contact_spread, for the rest of that first volley. Nor do they go for settled_aim_zone_weights till then
	var/unsettled_until = 0
	/// Where the AI's shots land on whoever they hit, as weights by body zone. Null for AI_AIM_ZONES_DEFAULT, mostly the chest
	var/list/aim_zone_weights
	/// Where the AI's shots land once it's settled its aim on someone, like a marksman going for the head. Null to keep to aim_zone_weights
	var/list/settled_aim_zone_weights
	/// How quickly the AI's shots stray from the zone they're aimed at with range, multiplying the projectile's accuracy_mod, see /obj/projectile/proc/get_accuracy(). Lower stays on target further
	var/aim_accuracy_mod = 1
	/// The gun whose muzzle flash and light we show when we fire, as a type, or null for none, like for something spitting acid
	var/obj/item/gun/flash_gun
	var/obj/effect/muzzle_flash/muzzle_flash
	/// Carried about inside us and switched on for each shot, like a gun's own light, so we're not making a new one every time
	var/obj/effect/dummy/lighting_obj/moblight/muzzle_light

/datum/component/ranged_attacks/Initialize(
	casing_type,
	projectile_type,
	projectile_sound = 'sound/weapons/gun/pistol/shot.ogg',
	burst_shots,
	burst_intervals = 0.2 SECONDS,
	cooldown_time,
	spread = 2,
	first_contact_spread = 0,
	aim_zone_weights,
	settled_aim_zone_weights,
	flash_gun
)
	. = ..()
	if(!isbasicmob(parent))
		return COMPONENT_INCOMPATIBLE

	src.casing_type = casing_type
	src.projectile_sound = projectile_sound
	src.projectile_type = projectile_type
	src.cooldown_time = cooldown_time
	src.spread = spread
	src.first_contact_spread = first_contact_spread
	src.aim_zone_weights = aim_zone_weights || AI_AIM_ZONES_DEFAULT
	src.settled_aim_zone_weights = settled_aim_zone_weights
	src.flash_gun = flash_gun

	if(!needs_ammo)
		return
	if (casing_type && projectile_type)
		CRASH("Set both casing type and projectile type in [parent]'s ranged attacks component! uhoh! stinky!")
	if (!casing_type && !projectile_type)
		CRASH("Set neither casing type nor projectile type in [parent]'s ranged attacks component! What are they supposed to be attacking with, air?")
	if(burst_shots <= 1)
		return
	src.burst_shots = burst_shots
	src.burst_intervals = burst_intervals

/datum/component/ranged_attacks/Destroy(force)
	QDEL_NULL(muzzle_flash)
	QDEL_NULL(muzzle_light)
	return ..()

/datum/component/ranged_attacks/RegisterWithParent()
	. = ..()
	RegisterSignal(parent, COMSIG_MOB_ATTACK_RANGED, PROC_REF(fire_ranged_attack))

/datum/component/ranged_attacks/UnregisterFromParent()
	. = ..()
	UnregisterSignal(parent, COMSIG_MOB_ATTACK_RANGED)

/datum/component/ranged_attacks/proc/fire_ranged_attack(mob/living/basic/firer, atom/target, modifiers)
	SIGNAL_HANDLER
	if(firer.client && !try_player_volley(firer, target))
		return // the AI paces its own volleys, but a player could otherwise fire as fast as they click
	if(SEND_SIGNAL(firer, COMSIG_BASICMOB_PRE_RANGED_ATTACK, target) & COMPONENT_CANCEL_RANGED_ATTACK)
		return // like when we're reloading
	var/datum/ai_controller/controller = firer.ai_controller
	controller?.set_blackboard_key(BB_BASIC_MOB_SHOTS_FIRED, controller.blackboard[BB_BASIC_MOB_SHOTS_FIRED] + 1)
	controller?.set_blackboard_key(BB_BASIC_MOB_LAST_FIRED_AT, target)
	controller?.set_blackboard_key(BB_BASIC_MOB_LAST_FIRED_TIME, world.time)
	var/aim_zone
	if(controller && !firer.client) // a player aims with their own zone selection
		aim_zone = pick_aim_zone(aim_settled_on(controller, target) && world.time > unsettled_until)
	if(controller)
		note_aimed_at(controller, target)
	var/shot_spread = spread + (!firer.client && world.time <= unsettled_until ? first_contact_spread : 0)
	INVOKE_ASYNC(src, PROC_REF(async_fire_ranged_attack), firer, target, modifiers, shot_spread, aim_zone)


/datum/component/ranged_attacks/proc/async_fire_ranged_attack(mob/living/basic/firer, atom/target, modifiers, shot_spread = spread, aim_zone)
	var/turf/startloc = get_turf(firer)
	firer.face_atom(target) // turn to whatever we're shooting at, rather than wherever we happened to be facing

	if(casing_type)
		var/obj/item/ammo_casing/casing = new casing_type(startloc)
		if(aim_zone && casing.BB)
			casing.BB.accuracy_mod *= aim_accuracy_mod
		playsound(firer, projectile_sound, 100, TRUE)
		flash_muzzle(target)
		casing.fire_casing(target, firer, null, null, null, aim_zone, rand(-shot_spread, shot_spread), firer)
		casing.on_eject(firer)

	else if(projectile_type)
		var/obj/projectile/P = new projectile_type(startloc)
		playsound(firer, projectile_sound, 100, TRUE)
		flash_muzzle(target)
		P.starting = startloc
		P.firer = firer
		P.fired_from = firer
		P.yo = target.y - startloc.y
		P.xo = target.x - startloc.x
		P.original = target
		P.def_zone = aim_zone
		if(aim_zone)
			P.accuracy_mod *= aim_accuracy_mod
		P.preparePixelProjectile(target, firer, spread = rand(-shot_spread, shot_spread))
		P.fire()
		alert_ai_to_gunfire(firer, SUPPRESSED_NONE, FALSE, firer) // casings do this themselves

// muzzleflash for basicmobs too!
/datum/component/ranged_attacks/proc/flash_muzzle(atom/target)
	var/mob/living/basic/firer = parent
	if(!flash_gun || !initial(flash_gun.flashy) || QDELETED(target))
		return
	muzzle_flash ||= new(null, initial(flash_gun.muzzleflash_iconstate))
	if(muzzle_flash.applied)
		return // still showing from the last shot of a burst
	if(!muzzle_light)
		muzzle_light = new(firer)
		muzzle_light.set_light_on(FALSE)
		muzzle_light.set_light_range(initial(flash_gun.light_range))
		muzzle_light.set_light_color(initial(flash_gun.light_color))
	if(!muzzle_light.light_on)
		muzzle_light.set_light_on(TRUE)
		addtimer(CALLBACK(muzzle_light, TYPE_PROC_REF(/atom, set_light_on), FALSE), 3)
	muzzle_flash.aim(get_angle(get_turf(firer), target))
	firer.vis_contents += muzzle_flash
	muzzle_flash.applied = TRUE
	addtimer(CALLBACK(src, PROC_REF(remove_muzzle_flash)), 0.2 SECONDS)

/datum/component/ranged_attacks/proc/remove_muzzle_flash()
	var/mob/living/basic/firer = parent
	if(!QDELETED(firer) && muzzle_flash)
		firer.vis_contents -= muzzle_flash
	muzzle_flash?.applied = FALSE

// player controlled nonsense
/datum/component/ranged_attacks/proc/try_player_volley(mob/living/basic/firer, atom/target)
	if(player_follow_ups_owed > 0)
		player_follow_ups_owed--
		return TRUE
	if(!COOLDOWN_FINISHED(src, fire_cooldown))
		return FALSE
	COOLDOWN_START(src, fire_cooldown, cooldown_time || 1 SECONDS)
	var/extra_shots = (get_burst_shots() || 1) - 1
	if(extra_shots > 0)
		player_follow_ups_owed = extra_shots
		schedule_follow_ups(target, extra_shots, burst_intervals)
	return TRUE

/datum/component/ranged_attacks/proc/get_projectile_type()
	if(projectile_type)
		return projectile_type
	var/obj/item/ammo_casing/casing = casing_type
	return initial(casing.projectile_type)

// how many shots each volley fires, or null if the AI firing them should decide
/datum/component/ranged_attacks/proc/get_burst_shots()
	return burst_shots

/datum/component/ranged_attacks/proc/ready_to_fire()
	return !cooldown_time || COOLDOWN_FINISHED(src, fire_cooldown)

// start fire a volley or burst of shots
/datum/component/ranged_attacks/proc/fire_volley(atom/target, shots = 1, interval = 0.2 SECONDS, ally_risk_tolerance, ally_watch_range = 0)
	do_fire_volley(target, shots, interval, ally_risk_tolerance, ally_watch_range)

/datum/component/ranged_attacks/proc/do_fire_volley(atom/target, shots = 1, interval = 0.2 SECONDS, ally_risk_tolerance, ally_watch_range = 0)
	var/mob/living/basic/firer = parent
	var/volley_shots = get_burst_shots() || shots
	var/volley_interval = burst_shots ? burst_intervals : interval
	var/datum/ai_controller/controller = firer.ai_controller
	if(controller && !aim_settled_on(controller, target))
		unsettled_until = world.time + (volley_shots - 1) * volley_interval // for the duration of this volley minus the first
	firer.RangedAttack(target)
	schedule_follow_ups(target, volley_shots - 1, volley_interval, ally_risk_tolerance, ally_watch_range)

// how many degrees either side of target our next shot could go
/datum/component/ranged_attacks/proc/expected_spread(atom/target)
	var/mob/living/basic/firer = parent
	var/datum/ai_controller/controller = firer.ai_controller
	if(!firer.client && controller && (world.time <= unsettled_until || !aim_settled_on(controller, target)))
		return spread + first_contact_spread // aim not settled yet
	return spread

// chance our next shot at aim hits an ally
/datum/component/ranged_attacks/proc/friendly_fire_risk(atom/aim, reach = 0, turf/from)
	return ai_friendly_fire_risk(parent, aim, expected_spread(aim), reach, get_pass_flags(), from, get_splash_radius())

// if round has splash, how big
/datum/component/ranged_attacks/proc/get_splash_radius()
	return ai_projectile_splash_radius(get_projectile_type())

// whether a shot at aim would land close enough to splash us too
/datum/component/ranged_attacks/proc/splash_hits_us(atom/aim)
	var/splash = get_splash_radius()
	var/turf/aim_turf = get_turf(aim)
	return splash && aim_turf && get_dist(parent, aim_turf) <= splash

// the body zone a shot is aimed at
/datum/component/ranged_attacks/proc/pick_aim_zone(aim_settled)
	return pick_weight((aim_settled && settled_aim_zone_weights) || aim_zone_weights)

// whether, once our aim settles, the head's where we mostly put it, like a marksman
/datum/component/ranged_attacks/proc/settles_on_head()
	var/head_weight = LAZYACCESS(settled_aim_zone_weights, BODY_ZONE_HEAD)
	if(!head_weight)
		return FALSE
	for(var/zone in settled_aim_zone_weights)
		if(settled_aim_zone_weights[zone] > head_weight)
			return FALSE
	return TRUE

// anti multi target peekabo cheese
/datum/component/ranged_attacks/proc/aim_settled_on(datum/ai_controller/controller, atom/target)
	var/fired_at = LAZYACCESS(controller.blackboard[BB_BASIC_MOB_AIMED_AT], get_aim_subject(controller, target))
	return !isnull(fired_at) && world.time - fired_at <= AI_AIM_SETTLED_MEMORY

// so we can still maintain aim on people who were in containers
/datum/component/ranged_attacks/proc/get_aim_subject(datum/ai_controller/controller, atom/target)
	var/atom/current_target = controller.blackboard[BB_BASIC_MOB_CURRENT_TARGET]
	if(!QDELETED(current_target) && current_target.loc == target)
		return current_target
	return target

// remembers when we last fired at target, forgetting anyone we've not fired at lately
/datum/component/ranged_attacks/proc/note_aimed_at(datum/ai_controller/controller, atom/target)
	target = get_aim_subject(controller, target)
	var/list/aimed_at = controller.blackboard[BB_BASIC_MOB_AIMED_AT]
	for(var/atom/old_target as anything in aimed_at?.Copy())
		if(world.time - aimed_at[old_target] > AI_AIM_SETTLED_MEMORY)
			controller.remove_thing_from_blackboard_key(BB_BASIC_MOB_AIMED_AT, old_target)
	controller.set_blackboard_key_assoc_lazylist(BB_BASIC_MOB_AIMED_AT, target, world.time)

// the rest of a volley after its first shot, one every interval, at where target was now if they're gone by then
/datum/component/ranged_attacks/proc/schedule_follow_ups(atom/target, count, interval, ally_risk_tolerance, ally_watch_range = 0)
	var/turf/fallback_turf = get_turf(target)
	for(var/shot in 1 to count)
		addtimer(CALLBACK(src, PROC_REF(fire_follow_up_shot), WEAKREF(target), fallback_turf, ally_risk_tolerance, ally_watch_range), shot * interval)
	if(count > 0)
		volley_ends_at = max(volley_ends_at, world.time + count * interval)

// whether we still have follow-up shots to fire
/datum/component/ranged_attacks/proc/mid_volley()
	return world.time < volley_ends_at

// one of the follow-up shots of a volley after its started
/datum/component/ranged_attacks/proc/fire_follow_up_shot(datum/weakref/target_ref, turf/fallback_turf, ally_risk_tolerance, ally_watch_range = 0)
	var/mob/living/basic/firer = parent
	if(QDELETED(firer) || firer.stat == DEAD || firer.is_incapacitated())
		if(player_follow_ups_owed > 0)
			player_follow_ups_owed-- // still gone, so a player doesn't get it as a free shot later
		return
	if(!firer.client && (HAS_TRAIT(firer, TRAIT_FLOORED) || firer.body_position == LYING_DOWN))
		return // stop shooting, we've fallen down
	var/atom/target = target_ref?.resolve()
	if(!firer.client && target && !has_clear_shot(firer, target))
		return // no more clear shot so stop shooting
	var/atom/aim = target || fallback_turf
	if(!firer.client && splash_hits_us(aim))
		return // they've come too close to fire it at
	if(!firer.client && !isnull(ally_risk_tolerance))
		var/list/risk = friendly_fire_risk(aim, ally_watch_range)
		if(risk[1] > ally_risk_tolerance)
			return // an ally's walked into the way since the volley started
	firer.RangedAttack(aim)

// aimed or blind, every volley waits out the same cooldown, so firing blind on top of aimed fire doesn't double how fast we shoot
/datum/component/ranged_attacks/proc/try_start_volley()
	var/mob/living/firer = parent
	if(!firer.client && (HAS_TRAIT(firer, TRAIT_FLOORED) || firer.body_position == LYING_DOWN))
		return FALSE // knocked flat, don't shoot, kinda like a player dropping a gun
	if(!cooldown_time)
		return TRUE
	if(!COOLDOWN_FINISHED(src, fire_cooldown))
		return FALSE
	COOLDOWN_START(src, fire_cooldown, cooldown_time)
	return TRUE

// delay shooting until we get back up
/datum/component/ranged_attacks/proc/delay_next_volley(delay)
	if(COOLDOWN_TIMELEFT(src, fire_cooldown) < delay)
		COOLDOWN_START(src, fire_cooldown, delay)

// what our shots get through, like glass for lasers, for AI working out if it's got a clear shot
/datum/component/ranged_attacks/proc/get_pass_flags()
	var/obj/projectile/fired_type = get_projectile_type()
	return fired_type ? initial(fired_type.pass_flags) : PASSTABLE

/datum/component/ranged_attacks/flamethrower
	needs_ammo = FALSE
	effective_range = 4

/datum/component/ranged_attacks/flamethrower/async_fire_ranged_attack(mob/living/basic/firer, atom/target, modifiers)
	var/list/burn_turfs = get_burn_turfs(firer, target)
	firer.visible_message(span_danger("<b>[firer]</b> sprays fire at [target]!"))
	playsound(firer, projectile_sound, 100, TRUE)
	spray_fire_line(firer, burn_turfs, "flamethrower", TRUE, 10)

// get turfs we'd be setting on fire, for friendly fire avoidance
/datum/component/ranged_attacks/flamethrower/proc/get_burn_turfs(mob/living/basic/firer, atom/target)
	var/turf/flame_end = get_ranged_target_turf_direct(firer, target, effective_range)
	return get_line(firer, flame_end) - get_turf(firer)

/datum/component/ranged_attacks/flamethrower/proc/get_ally_in_spray(mob/living/basic/firer, atom/target)
	for(var/turf/burn_turf as anything in get_burn_turfs(firer, target))
		if(burn_turf.density)
			return null // the spray stops at the wall, see spray_fire_line()
		for(var/mob/living/ally in burn_turf)
			if(ally != firer && ally.stat != DEAD && firer.faction_check_mob(ally) && !ai_is_fireproof(ally))
				return ally
	return null

// telegraphs each volley, firing after windup_time
/datum/component/ranged_attacks/windup
	var/windup_time = 1 SECONDS
	var/windup_message = "rears back!"
	var/windup_sound
	var/pending_volley_timer

/datum/component/ranged_attacks/windup/Initialize(
	casing_type,
	projectile_type,
	projectile_sound = 'sound/weapons/gun/pistol/shot.ogg', //random fuckin default sound
	burst_shots,
	burst_intervals = 0.2 SECONDS,
	cooldown_time,
	spread = 2,
	first_contact_spread = 0,
	aim_zone_weights,
	settled_aim_zone_weights,
	flash_gun,
	windup_time,
	windup_message,
	windup_sound
)
	. = ..()
	if(. == COMPONENT_INCOMPATIBLE)
		return
	if(!isnull(windup_time))
		src.windup_time = windup_time
	if(windup_message)
		src.windup_message = windup_message
	src.windup_sound = windup_sound

/datum/component/ranged_attacks/windup/UnregisterFromParent()
	cancel_windup()
	return ..()

/datum/component/ranged_attacks/windup/fire_volley(atom/target, shots = 1, interval = 0.2 SECONDS, ally_risk_tolerance, ally_watch_range = 0)
	if(pending_volley_timer)
		return
	var/mob/living/basic/firer = parent
	firer.face_atom(target)
	firer.visible_message(span_danger("<b>[firer]</b> [windup_message]"))
	if(windup_sound)
		playsound(firer, windup_sound, 75, TRUE)
	firer.Shake(1, 1, windup_time)
	ADD_TRAIT(firer, TRAIT_IMMOBILIZED, REF(src))
	pending_volley_timer = addtimer(CALLBACK(src, PROC_REF(release_volley), WEAKREF(target), shots, interval, ally_risk_tolerance, ally_watch_range), windup_time, TIMER_STOPPABLE)

/datum/component/ranged_attacks/windup/proc/release_volley(datum/weakref/target_ref, shots, interval, ally_risk_tolerance, ally_watch_range)
	pending_volley_timer = null
	var/mob/living/basic/firer = parent
	REMOVE_TRAIT(firer, TRAIT_IMMOBILIZED, REF(src))
	if(firer.stat != CONSCIOUS || firer.is_incapacitated() || HAS_TRAIT(firer, TRAIT_FLOORED) || firer.body_position == LYING_DOWN)
		return // interrupted
	var/atom/target = target_ref.resolve()
	if(QDELETED(target) || target.z != firer.z)
		return
	do_fire_volley(target, shots, interval, ally_risk_tolerance, ally_watch_range)

/datum/component/ranged_attacks/windup/proc/cancel_windup()
	if(!pending_volley_timer)
		return
	deltimer(pending_volley_timer)
	pending_volley_timer = null
	REMOVE_TRAIT(parent, TRAIT_IMMOBILIZED, REF(src))
