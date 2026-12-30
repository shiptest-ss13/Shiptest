/obj/item/gun
	name = "gun"
	desc = "The very platonic ideal of a gun. Doesn't shoot, oddly enough. You get the feeling that you shouldn't be seeing this and should file a bug report."
	icon = 'icons/obj/guns/projectile.dmi'
	icon_state = "flatgun"
	item_state = "gun"
	lefthand_file = GUN_LEFTHAND_ICON
	righthand_file = GUN_RIGHTHAND_ICON
	flags_1 =  CONDUCT_1
	slot_flags = ITEM_SLOT_BELT | ITEM_SLOT_SUITSTORE
	custom_materials = list(/datum/material/iron=2000)
	w_class = WEIGHT_CLASS_NORMAL
	throwforce = 5
	throw_speed = 3
	throw_range = 5
	force = 10

	bad_type = /obj/item/gun

	item_flags = NEEDS_PERMIT
	attack_verb = list("struck", "hit", "bashed")
	pickup_sound = 'sound/items/handling/gun_pickup.ogg'
	drop_sound = 'sound/items/handling/gun_drop.ogg'
	trigger_guard = TRIGGER_GUARD_NORMAL // cruft?
	light_system = MOVABLE_LIGHT_DIRECTIONAL

	var/manufacturer = MANUFACTURER_NONE // manufacturer shown in examine text
	var/autowiki_hidden = FALSE

	// MUZZLE FLASH //
	var/obj/effect/muzzle_flash/muzzle_flash // effect to use
	light_range = 3
	light_color = COLOR_VERY_SOFT_YELLOW
	light_on = FALSE
	var/muzzleflash_iconstate // icon state to use
	var/flashy = TRUE // If we have a muzzle flash or not

	// FIRING //
	var/actually_shoots = TRUE // is this gun real and not a dud
	var/glunked = FALSE //controls whether the gun gets a glunked overlay. separate from actually_shoots.
	var/fire_sound = 'sound/weapons/gun/pistol/shot.ogg'
	var/vary_fire_sound = TRUE
	var/fire_sound_volume = 50
	///How far AI hears this gun, in tiles
	var/gunfire_hearing_range = AI_GUNFIRE_HEARING_RANGE
	///How far AI hears it when suppressed. Null to go by AI_SUPPRESSED_HEARING_REDUCTION
	var/suppressed_gunfire_hearing_range
	var/dry_fire_sound = 'sound/weapons/gun/general/dry_fire.ogg'
	var/dry_fire_text = "click"

	// RELOADING //
	var/obj/item/ammo_casing/chambered = null // round currently chambered
	var/tac_reloads = TRUE // can we tactical reload this?
	var/tactical_reload_delay = 1 SECONDS
	var/default_ammo_type // magazine to spawn in the gun
	var/allowed_ammo_types // types we're allowed to load
	var/blacklisted_ammo_types // types we're not allowed to load
	var/internal_magazine = FALSE // whether the mag/cell is removable or not

	// RELOADING - SOUNDS //
	var/load_sound = 'sound/weapons/gun/general/magazine_insert_full.ogg'
	var/load_sound_volume = 40
	var/load_sound_vary = TRUE
	var/eject_sound = 'sound/weapons/gun/general/magazine_remove_full.ogg'

	// OPERATION //
	var/suppressed = FALSE // should we not display messages and use different sfx
	var/suppressed_sound = 'sound/weapons/gun/general/heavy_shot_suppressed.ogg'
	var/suppressed_volume = 60

	var/wielded = FALSE // are we holding in two hands, shouldn't affect stats
	var/wielded_fully = FALSE // wield delay has passed, change our stats
	var/wield_slowdown = 0.1
	var/aimed_wield_slowdown = 0.1
	var/wield_delay	= 0.4 SECONDS // how long after wielding can we fire
	var/wield_time = 0 // timer for above

	// OPERATION - ENERGY //
	// this var is used to select the ammo type for energy guns
	// but is here because the e40 also uses it. fix this Later
	var/select = 1 // what index of the ammo_type list are we firing?

	// OPERATION - BEAM AIMING //
	// if we have a beam aiming mode, these are used for it
	var/aiming = FALSE
	var/aiming_time = 12
	var/aiming_time_fire_threshold = 5
	var/aiming_time_left = 12
	var/aiming_time_increase_user_movement = 3
	var/aiming_time_increase_angle_multiplier = 0.1

	// WEAPON STATS //
	var/weapon_weight = WEAPON_LIGHT // weight class of the weapon, for slowdown
	var/projectile_damage_multiplier = 1 // modifier for projectile damage
	var/pb_knockback = 0 // knockback to apply on point blank shots

	var/randomspread = TRUE // do we have random spread. false for shotguns
	var/spread	= 4 // wielded spread amount
	var/spread_unwielded = 12 // unwielded spread amount
	var/dual_wield_spread = 6 // dual wielding spread amount

	var/recoil = 0 // screen shake when fired
	var/recoil_unwielded = 0 // screen shake when fired unwielded
	var/recoil_backtime_multiplier = 2 // multiplier on the time for recoil to return to normal
	var/recoil_deviation = 22.5 // max variance the recoil direction can have

	var/min_recoil = 0 // recoil is always at least this
	var/min_recoil_aimed = 0 // do we have a min recoil while aiming

	var/datum/skill/skill_used
	var/skill_recoil_bonus = 0 // recoil adjustment for having the requisite skill
	var/skill_spread_bonus = 0 // spread adjustment for having the requisite skill

	var/burst_size = 3 // shots per burst for burst firing
	var/burst_delay = 0.15 SECONDS // delay between shots in a burst
	var/fire_delay = 0.2 SECONDS // delay between shots or between bursts
	var/currently_firing_burst = FALSE // are we currently firing a burst?
	var/datum/gun_burst/active_burst // fires the rest of the current burst
	var/datum/buffered_gun_click/buffered_click // an early click waiting for the gun to be ready
	var/fire_cooldown_end = 0 // world.time the gun can fire again

	// OVERLAYS //
	var/ammo_x_offset = 0 // ammo counter sprite x offset
	var/ammo_y_offset = 0 // ammo counter sprite y offset

	// OVERLAYS - ENERGY & POWERED //
	var/automatic_charge_overlays = TRUE // do we handle overlays with base update_appearance()?
	var/shaded_charge = FALSE // do we have multiple "charged" states
	var/charge_sections = 4 // number of charge states
	var/modifystate = FALSE // does the overlay change based on the ammo type?

	// ATTACHMENTS //
	var/list/valid_attachments = list() // list of valid attachment types
	var/list/unique_attachments = list() // attachments specific to this gun
	var/list/refused_attachments // list of disallowed attachments
	var/list/slot_available = ATTACHMENT_DEFAULT_SLOT_AVAILABLE // what attachment slots this gun has
	var/list/slot_offsets = list() // offsets for the slots on this gun. should be indexed by SLOT and then by X/Y
	var/underbarrel_prefix = "" // so the action has the right icon for underbarrel gun

	// ZOOMING //
	var/zoomable = TRUE // can this gun zoom in?
	var/zoomed = FALSE // are we currently zoomed in?
	var/zoom_amt = 3 // how far forward to zoom
	var/zoom_out_amt = 0 // how far to expand the view when zoomed
	var/datum/action/toggle_scope_zoom/azoom // zoom action button

	// SAFETY //
	var/has_safety = FALSE // do we even have a safety
	var/safety = FALSE // is the safety currently on
	var/safety_wording = "safety" // word to use to refer to the safety
	var/safety_multiplier = 1 // misfire chance multiplier. higher = more
	var/safety_icon_file = 'icons/obj/guns/safety.dmi' // the file we pull our safety icon out of.
	var/always_show_safety = FALSE //for making physical safeties render outside of the mob.

	// SPAWN INFO //
	// for giving mappers control over guns. only affects init
	var/list/default_attachments = list() // attachments to spawn with
	var/spawn_no_ammo = FALSE // should we spawn with no ammo

	// FIRE MODE SELECTION //
	var/default_firemode = FIREMODE_SEMIAUTO // fire mode to spawn with
	var/firemode_index // currently selected fire mode

	// firemodes we are allowed to use. defaults to just semiauto, see code/__DEFINES/guns.dm for full list
	// NOTE: if FIREMODE_FULLAUTO is here, we get the autofire component on init. if FIREMODE_AIMED is here we get the beam aim component.
	var/list/gun_firemodes = list(FIREMODE_SEMIAUTO)
	// assoc list that gives each fire mode a name to use
	var/list/gun_firenames = list(FIREMODE_SEMIAUTO = "single", FIREMODE_BURST = "burst fire", FIREMODE_FULLAUTO = "full auto", FIREMODE_OTHER = "misc. fire", FIREMODE_AIMED = "charged")
	var/fire_select_icon_state_prefix = "" // BASICALLY: the little button you select firing modes from? this is just the prefix of the icon state of that. For example, if we set it as "laser", the fire select will use "laser_single" and so on.
	var/adjust_fire_select_icon_state_on_safety = FALSE // if we should add "safety_" as an icon prefix if the gun is on safety

/obj/item/gun/Initialize(mapload, spawn_empty)
	. = ..()
	RegisterSignal(src, COMSIG_TWOHANDED_WIELD, PROC_REF(on_wield))
	RegisterSignal(src, COMSIG_TWOHANDED_UNWIELD, PROC_REF(on_unwield))
	muzzle_flash = new(src, muzzleflash_iconstate)
	build_zooming()
	build_firemodes()
	if(slot_flags & ITEM_SLOT_SUITSTORE)
		ADD_TRAIT(src, TRAIT_FORCE_SUIT_STORAGE, REF(src))

	if(glunked && !actually_shoots)
		desc += span_warning("\nIt appears to be irreparably broken.")
	else if (glunked && actually_shoots)
		desc += span_warning("\nIt appears to be extremely worn down.")

	if(glunked)
		glunkify()

/obj/item/gun/ComponentInitialize()
	. = ..()
	var/list/attachment_list = valid_attachments
	attachment_list += unique_attachments
	if(refused_attachments)
		for(var/to_remove in attachment_list)
			if(refused_attachments.Find(to_remove))
				attachment_list -= to_remove

	AddComponent(/datum/component/attachment_holder, slot_available, attachment_list, slot_offsets, default_attachments)
	AddComponent(/datum/component/two_handed)

/// triggered on wield of two handed item
/obj/item/gun/proc/on_wield(obj/item/source, mob/user, instant)
	wielded = TRUE
	INVOKE_ASYNC(src, PROC_REF(do_wield), user, instant)

/obj/item/gun/proc/do_wield(mob/user, instant)
	user.add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/gun, multiplicative_slowdown = wield_slowdown)
	wield_time = world.time + wield_delay
	if(azoom)
		azoom.Grant(user)
	if(wield_time > 0 && !instant)
		if(do_after(
			user,
			wield_delay,
			user,
			IGNORE_USER_LOC_CHANGE | IGNORE_TARGET_LOC_CHANGE,
			TRUE,
			CALLBACK(src, PROC_REF(is_wielded))))

			wielded_fully = TRUE
			return TRUE
	else
		wielded_fully = TRUE
		return TRUE

/// triggered on unwield of two handed item
/obj/item/gun/proc/on_unwield(obj/item/source, mob/user)
	wielded = FALSE
	wielded_fully = FALSE
	zoom(user, forced_zoom = FALSE)
	user.remove_movespeed_modifier(/datum/movespeed_modifier/gun)
	if(azoom)
		azoom.Remove(user)

/// check if we are wielded or not
/obj/item/gun/proc/is_wielded()
	return wielded

/obj/item/gun/Destroy()
	QDEL_NULL(active_burst)
	QDEL_NULL(buffered_click)
	if(chambered)
		QDEL_NULL(chambered)
	if(azoom)
		QDEL_NULL(azoom)
	if(muzzle_flash)
		QDEL_NULL(muzzle_flash)
	return ..()

// Adds a degradation overlay to the gun.
/obj/item/gun/proc/glunkify()
	var/index = "[REF(initial(icon))]-[initial(icon_state)]"
	var/static/list/scuff_cache = list()
	var/icon/scuff = scuff_cache[index]
	if(!scuff) // we only need to generate each scuff overlay once
		scuff = icon(initial(icon), initial(icon_state))
		var/icon/temp = icon('icons/effects/item_damage.dmi', "itemdamaged")
		temp.Scale(64, 32)
		temp.Shift(EAST, 32) // we put two side by side so it fits on guns
		temp.Blend(icon('icons/effects/item_damage.dmi', "itemdamaged"), ICON_OVERLAY)
		scuff.Blend("#fff", ICON_ADD)
		scuff.Blend(temp, ICON_MULTIPLY)
		scuff_cache[index] = scuff
	var/mutable_appearance/scuff_instance = new(scuff)
	add_overlay(scuff_instance)

/obj/item/gun/handle_atom_del(atom/A)
	if(A == chambered)
		chambered = null
		update_icon()
	return ..()

/obj/item/gun/examine(mob/user)
	. = ..()
	if(manufacturer)
		. += span_notice("It has <b>[manufacturer]</b> engraved on it.")
	if(HAS_TRAIT(src,TRAIT_FORCE_SUIT_STORAGE))
		. += span_notice("It has clips and hooks for easy carrying.")
	if(gun_firemodes[firemode_index] == FIREMODE_AIMED)
		. += span_notice("You can cancel a charged shot by pressing the <b>unique action</b> key. By default, this is <b>space</b>.")
	. += span_notice("This weapon requires [1 + weapon_weight * 2] strength to use without penalty.")

/obj/item/gun/examine_more(mob/user)
	. = ..()
	if(has_safety)
		. += "The safety is [safety ? span_green("ON") : span_red("OFF")]. Ctrl-Click to toggle the safety."

/obj/item/gun/equipped(mob/living/user, slot)
	. = ..()
	if(zoomed && user.get_active_held_item() != src)
		zoom(user, user.dir, FALSE) //we can only stay zoomed in if it's in our hands	//yeah and we only unzoom if we're actually zoomed using the gun!!
	update_dual_wield_slowdown(user)

// dual wielding uses the highest wield slowdown of the held guns
/obj/item/gun/proc/update_dual_wield_slowdown(mob/living/user)
	if(!istype(user))
		return
	var/held_gun_count = 0
	var/highest_slowdown = 0
	for(var/obj/item/gun/held_gun in user.held_items)
		held_gun_count++
		highest_slowdown = max(highest_slowdown, held_gun.wield_slowdown)
	if(held_gun_count >= 2)
		user.add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/gun_dual_wield, multiplicative_slowdown = highest_slowdown)
	else
		user.remove_movespeed_modifier(/datum/movespeed_modifier/gun_dual_wield)

/obj/item/gun/attack(mob/M as mob, mob/user)
	if(user.a_intent == INTENT_DISARM || !actually_shoots) //lets you beat up someone without shooting them
		return ..()
	return

//called after the gun has successfully fired its chambered ammo.
/obj/item/gun/proc/process_chamber(atom/shooter)
	SEND_SIGNAL(src, COMSIG_GUN_CHAMBER_PROCESSED)
	return FALSE

// Returns TRUE if the gun itself is capable of shooting, e.g. it has ammo/energy, isn't safetied, etc.
/obj/item/gun/proc/can_shoot()
	if(safety && has_safety)
		return FALSE
	return TRUE

/obj/item/gun/emp_act(severity)
	. = ..()
	if(!(. & EMP_PROTECT_CONTENTS))
		for(var/obj/O in contents)
			O.emp_act(severity)

// Used by energy guns to make new shots but also syringe guns because fuck it why not
/obj/item/gun/proc/recharge_newshot()
	return

// This is where the attack chain ties into the firing chain
/obj/item/gun/afterattack(atom/target, mob/living/user, adjacent, params)
	if(try_fire_gun(target, user, adjacent, params))
		return TRUE
	return ..()

// See if our click should result in us trying to fire the gun or doing something else
/obj/item/gun/proc/try_fire_gun(atom/target, mob/living/user, adjacent, params)
	if(!actually_shoots) // you got the dud
		balloon_alert(user, "broken!")
		return
	if(!target) // we have no target
		return
	if(currently_firing_burst) // we're mid burst
		return
	// Signals - the first is for the user, the second is for the gun. These can cancel the fire.
	if(SEND_SIGNAL(user, COMSIG_MOB_TRYING_TO_FIRE_GUN, src, target, adjacent, params) & COMPONENT_CANCEL_GUN_FIRE)
		return
	if(SEND_SIGNAL(src, COMSIG_GUN_TRY_FIRE, user, target, adjacent, params) & COMPONENT_CANCEL_GUN_FIRE)
		return

	// Are we clicking ourselves or something next to us? Let's see if we have a special case.
	if(adjacent)
		if(target in user.contents) // no shooting stuff inside us
			return
		if(!ismob(target) || user.a_intent == INTENT_DISARM) // do a melee attack
			return
		if(target == user && user.zone_selected != BODY_ZONE_PRECISE_MOUTH) //so we can't shoot ourselves (unless mouth selected)
			return
		if(ismob(target) && user.a_intent == INTENT_GRAB) // stick someone up instead of shooting
			if(user.GetComponent(/datum/component/gunpoint))
				to_chat(user, span_warning("You are already holding someone up!"))
				return
			user.AddComponent(/datum/component/gunpoint, target, src)
			return
		if(iscarbon(target)) // try to treat any wounds
			var/mob/living/carbon/C = target
			for(var/i in C.all_wounds)
				var/datum/wound/W = i
				if(W.try_treating(src, user))
					return // another coward cured!

	// We are shooting the gun instead of doing any of the stuff above. Onto pre-fire checks!
	return pre_fire(target, user, TRUE, adjacent, params, null)

// This is where we check if there's any reasons the shooter cannot fire the gun.
/obj/item/gun/proc/pre_fire(atom/target, mob/living/user,  message = TRUE, adjacent, params = null, zone_override = "", bonus_spread = 0, dual_wielded_gun = FALSE)
	add_fingerprint(user)

	// If we have a cooldown, don't do anything, obviously
	if(on_fire_cooldown())
		return

	// Can the user actually use the gun? If they aren't a mob/living we just assume they can (e.g. turrets)
	if(istype(user))
		var/mob/living/living_user = user
		if(!can_trigger_gun(living_user))
			return

	// If targetting the mouth, we do execution / suicide instead.
	if(adjacent)
		if(user.zone_selected == BODY_ZONE_PRECISE_MOUTH)
			stick_gun_in_mouth(user, target, params)
			return

	// Are we a heavy weapon? If so, we need to be wielded.
	if(weapon_weight == WEAPON_VERY_HEAVY && (!wielded_fully))
		to_chat(user, span_warning("You need a fully secure grip to fire [src]!"))
		return
	if(weapon_weight == WEAPON_HEAVY && (!wielded))
		to_chat(user, span_warning("You need a more secure grip to fire [src]!"))
		return

	// And now we check if pulling the trigger is actually able to fire...
	if(!can_shoot())
		shoot_with_empty_chamber(user)
		return

	// Don't shoot if we're a pacifist. However, since pacifism is stupid we also check again in process_fire because Lol Lmao.
	if(chambered)
		if(HAS_TRAIT(user, TRAIT_PACIFISM)) // If the user has the pacifist trait, then they won't be able to fire [src] if the round chambered inside of [src] is lethal.
			if(chambered.harmful) // Is the bullet chambered harmful?
				to_chat(user, span_warning("[src] is lethally chambered! You don't want to risk harming anyone..."))
				return

	// Dual wielding handling. Not the biggest fan of this, but it's here. Dual berettas not included
	var/loop_counter = 0
	if(ishuman(user) && user.a_intent == INTENT_HARM && !dual_wielded_gun)
		var/mob/living/carbon/human/our_cowboy = user
		for(var/obj/item/gun/found_gun in our_cowboy.held_items)
			if(found_gun == src || found_gun.weapon_weight >= WEAPON_MEDIUM)
				continue
			else if(found_gun.can_trigger_gun(user))
				bonus_spread += dual_wield_spread
				loop_counter++
				addtimer(CALLBACK(found_gun, TYPE_PROC_REF(/obj/item/gun, pre_fire), target, user, TRUE, FALSE, params, null, bonus_spread, TRUE), loop_counter)

	// If we are using FIREMODE_OTHER we use process_other instead of process_fire.
	var/current_firemode = gun_firemodes[firemode_index]
	if(current_firemode == FIREMODE_OTHER)
		return process_other(target, user, message, adjacent, params, zone_override, bonus_spread)

	// If all of that succeded, we finally get to shoot.
	return process_fire(target, user, TRUE, params, null, bonus_spread)

// PROCESS OTHER - Special proc for nonstandard firing. Currently only used for the E40.
/obj/item/gun/proc/process_other(atom/target, mob/living/user, message = TRUE, adjacent, params = null, zone_override = "", bonus_spread = 0)
	return

/**
 * Handles everything involving firing.
 *
 * Returns TRUE or FALSE depending on if it actually fired a shot.
 * Arguments:
 * * target - The atom we are trying to hit.
 * * user - The living mob firing the gun, if any.
 * * message - Do we show the usual messages? eg. "x fires the y!"
 * * params - Is the params string from byond [/atom/proc/Click] code, see that documentation.
 * * zone_override - The bodypart we attempt to hit, sometimes hits another.
 * * bonus_spread - Adds this value to spread, in this case used by dual wielding.
 * * burst_firing - Not to be confused with currently_firing_burst. This var is TRUE when we are doing a burst except for the first shot in a burst, as to override the spam burst checks.
 * * spread_override - Bullet spread is forcibly set to this. This is because of bursts attempting to share the same burst trajectory.
 * * iteration - Which shot in a burst are we in.
 */

/obj/item/gun/proc/process_fire(atom/target, mob/living/user, message = TRUE, params = null, zone_override = "", bonus_spread = 0, burst_firing = FALSE, spread_override = 0, iteration = 0)
	// OKAY, this prevents us from firing until our cooldown is done
	if(!burst_firing) //if we're firing a burst, dont interfere to avoid issues
		if(on_fire_cooldown()) // cooldown? no firing.
			return FALSE

	// Break out of burst-fire if we stop being able to fire mid-burst.
	if(!can_shoot())
		shoot_with_empty_chamber(user)
		currently_firing_burst = FALSE
		return FALSE

	// Some sanity checks for burst firing.
	if(burst_firing)
		if(!user || !currently_firing_burst)
			currently_firing_burst = FALSE
			return FALSE
		if(!issilicon(user))
			//If we aren't holding the gun, what are we doing, stop firing!
			if(iteration > 1 && !(user.is_holding(src)))
				currently_firing_burst = FALSE
				return FALSE

	// do we have a round? if not, stop the whole chain. check for pacifism again because Lol Lmao
	if(chambered)
		if(HAS_TRAIT(user, TRAIT_PACIFISM))
			if(chambered.harmful) // Is the bullet chambered harmful?
				to_chat(user, span_warning("[src] is lethally chambered! You don't want to risk harming anyone..."))
				currently_firing_burst = FALSE //no burst 4 u
				return FALSE
	else
		shoot_with_empty_chamber(user)
		currently_firing_burst = FALSE
		return FALSE

	// we hold the total spread in this var
	var/sprd
	// if we ARE burst firing and don't have "randomspread", we add the burst's penalty on top of it.
	if(burst_firing && !randomspread)
		bonus_spread += burst_size * iteration

	// if we have override (set in bursting) use that, otherwise get a new spread angle
	if(spread_override && !randomspread)
		sprd = spread_override
	else
		sprd = calculate_spread(user, bonus_spread)

	before_firing(target,user)
	// Try to create the projectile. If for whatever reason we cannot, stop the chain.
	if(!chambered.fire_casing(target, user, params, , suppressed, zone_override, sprd, src))
		shoot_with_empty_chamber(user)
		currently_firing_burst = FALSE
		return FALSE
	// Handle the rest of the firing effects
	shoot_live_shot(user, (get_dist(user, target) <= 1), target, message)

	//process the chamber...
	process_chamber(shooter = user)
	update_appearance()
	//get our current firemode...
	var/current_firemode = gun_firemodes[firemode_index]

	//If we are set to burst fire, then we burst fire!
	if(burst_size > 1 && (current_firemode == FIREMODE_BURST) && !burst_firing && !active_burst)
		currently_firing_burst = TRUE
		active_burst = new(src, target, user, message, params, zone_override, sprd)

	//if we have a fire delay, set up a cooldown
	if(fire_delay && (!burst_firing && !currently_firing_burst))
		start_fire_cooldown(fire_delay, user)
	if(burst_firing && iteration >= burst_size)
		start_fire_cooldown(fire_delay + burst_delay, user)
		currently_firing_burst = FALSE

	// update our inhands...
	if(user)
		user.update_inv_hands()

	SSblackbox.record_feedback("tally", "gun_fired", 1, type)
	return TRUE

/obj/item/gun/proc/start_fire_cooldown(duration, mob/living/user)
	fire_cooldown_end = world.time + duration

/obj/item/gun/proc/on_fire_cooldown()
	return world.time < fire_cooldown_end

// called when you try firing with no bullet in the chamber or with safeties on. click!
/obj/item/gun/proc/shoot_with_empty_chamber(mob/living/user as mob|obj)
	if(!safety && has_safety)
		to_chat(user, span_danger("*[dry_fire_text]*"))
		playsound(src, dry_fire_sound, 30, TRUE)
		if(isliving(user) && is_out_of_ammo())
			ai_note_enemy_reloading(user, AI_DRY_FIRE_HEARING_RANGE)
		return
	to_chat(user, span_danger("Safeties are active on the [src]! Turn them off to fire!"))

// whether a dry fire means we're actually empty, not just needing the action cycled
/obj/item/gun/proc/is_out_of_ammo()
	return TRUE

// handles all of the things that happen when you fire a live round EXCEPT for creating the projectile
/obj/item/gun/proc/shoot_live_shot(mob/living/user, pointblank = FALSE, atom/pbtarget = null, message = TRUE)
	var/actual_angle = get_angle_with_scatter((user || get_turf(src)), pbtarget, rand(-recoil_deviation, recoil_deviation) + 180)
	var/muzzle_angle = get_angle(get_turf(src), pbtarget)

	user.changeNext_move(clamp(fire_delay, 0, CLICK_CD_RANGE))

	// do muzzle flash
	if(muzzle_flash && !muzzle_flash.applied && flashy)
		handle_muzzle_flash(user, muzzle_angle)

	// do recoil
	if(wielded_fully)
		simulate_recoil(user, recoil, actual_angle)
	else if(!wielded_fully)
		var/recoil_temp = recoil_unwielded
		var/obj/item/shield/shield = user.get_inactive_held_item()
		if(istype(shield))
			recoil_temp += shield.recoil_bonus
		simulate_recoil(user, recoil_temp, actual_angle)

	// handle sound and messages
	if(suppressed)
		playsound(user, suppressed_sound, suppressed_volume, vary_fire_sound, ignore_walls = FALSE, extrarange = SILENCED_SOUND_EXTRARANGE, falloff_distance = 0)
	else
		playsound(user, fire_sound, fire_sound_volume, vary_fire_sound)
		if(message)
			if(pointblank)
				user.visible_message(
					span_danger("[user] fires [src] point blank at [pbtarget]!"),
					span_danger("You fire [src] point blank at [pbtarget]!"),
					span_hear("You hear a gunshot!"), COMBAT_MESSAGE_RANGE, pbtarget
				)
				to_chat(pbtarget, span_userdanger("[user] fires [src] point blank at you!"))
			else
				user.visible_message(
					span_danger("[user] fires [src]!"),
					blind_message = span_hear("You hear a gunshot!"),
					vision_distance = COMBAT_MESSAGE_RANGE,
					ignored_mobs = user
				)

	// handle point blank knockback
	if(pointblank && pb_knockback > 0 && ismob(pbtarget))
		var/mob/PBT = pbtarget
		var/atom/throw_target = get_edge_target_turf(PBT, user.dir)
		PBT.throw_at(throw_target, pb_knockback, 2)

	// handle lesbian interaction
	//cloudy sent a meme in the discord. i dont know if its true, but i made this piece of code in honor of it
	var/mob/living/carbon/human/living_human = user
	if(istype(living_human))
		if(!living_human.wear_neck)
			return //if nothing on the neck, don't do anything
		var/current_month = text2num(time2text(world.timeofday, "MM"))
		var/static/regex/bian = regex("(?:^\\W*lesbian)", "i")

		if(current_month == JUNE)
			return //if it isn't june, don't do this easter egg
		if(!findtext(bian, living_human.generic_adjective))
			return //dont bother if we already are affected by it

		if(istype(living_human.wear_neck, /obj/item/clothing/neck/tie/lesbian) || living_human.wear_neck.icon_state == "lesbian")
			var/use_space = "[living_human.generic_adjective ? " " : ""]"
			living_human.generic_adjective = "lesbian[use_space][living_human.generic_adjective]" //i actually don't remember the meme. it was something like lesbians will stop working if they see another with a gun. or something.

/obj/item/gun/CtrlClick(mob/user)
	. = ..()
	if(isliving(user) && in_range(src, user))
		toggle_safety(user)

// This is overridden when interacting with attached underbarrel guns.
/obj/item/gun/attack_hand_secondary(mob/user, list/modifiers)
	. = ..()
	if(. == SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN)
		return
	if(toggle_safety(user))
		return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN

/obj/item/gun/attackby_secondary(obj/item/weapon, mob/user, params)
	. = ..()
	if(. == SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN)
		return
	if(toggle_safety(user))
		return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN

/obj/item/gun/attack_self_secondary(mob/user, modifiers)
	. = ..()
	if(. == SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN)
		return
	if(toggle_safety(user))
		return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN

/obj/item/gun/proc/toggle_safety(mob/user, silent=FALSE, override_check = FALSE)
	if(!has_safety)
		return FALSE

	// only checks for first level storage e.g pockets, hands, suit storage, belts, nothing in containers
	if(!in_contents_of(user) && !override_check)
		return FALSE

	safety = !safety

	if(!silent)
		playsound(user, 'sound/weapons/gun/general/selector.ogg', 100, TRUE)
		user.visible_message(
			span_notice("[user] turns the [safety_wording] on [src] [safety ? span_green("ON") : span_red("OFF")]."),
			span_notice("You turn the [safety_wording] on [src] [safety ? span_green("ON") : span_red("OFF")]."),
		)
	SEND_SIGNAL(src, COMSIG_GUN_TOGGLE_SAFETY, user)
	update_appearance()
	return TRUE

/obj/item/gun/attack_hand(mob/user, list/modifiers)
	. = ..()
	update_appearance()

/obj/item/gun/pickup(mob/user)
	. = ..()
	update_appearance()

/obj/item/gun/dropped(mob/user)
	. = ..()
	update_appearance()
	if(zoomed)
		zoom(user, user.dir)
	update_dual_wield_slowdown(user)

/obj/item/gun/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	. = ..()
	if(prob(GUN_NO_SAFETY_MALFUNCTION_CHANCE_HIGH))
		discharge("hits the ground hard")

/obj/item/gun/update_overlays()
	. = ..()
	if(has_safety && (ismob(loc) || always_show_safety))
		var/mutable_appearance/safety_overlay
		safety_overlay = mutable_appearance(safety_icon_file)
		if(safety)
			safety_overlay.icon_state = "[safety_wording]-on"
		else
			safety_overlay.icon_state = "[safety_wording]-off"
		. += safety_overlay

#define BRAINS_BLOWN_THROW_RANGE 2
#define BRAINS_BLOWN_THROW_SPEED 1

// handles both gun suicide and executing people with a gun
/obj/item/gun/proc/stick_gun_in_mouth(mob/living/carbon/human/user, mob/living/carbon/human/target, params, bypass_timer)
	var/killspeople = TRUE
	if(!ishuman(user) || !ishuman(target))
		return

	if(on_fire_cooldown())
		return

	if(!can_shoot()) //Just because you can pull the trigger doesn't mean it can shoot.
		shoot_with_empty_chamber(user)
		return

	if(user == target)
		target.visible_message(span_warning("[user] sticks [src] in [user.p_their()] mouth, ready to pull the trigger..."), \
			span_userdanger("You stick [src] in your mouth, ready to pull the trigger..."))
	else
		target.visible_message(span_warning("[user] points [src] at [target]'s head, ready to pull the trigger..."), \
			span_userdanger("[user] points [src] at your head, ready to pull the trigger..."))

	// lock the gun while the do_after runs
	var/suicide_delay = 10 SECONDS
	if(!bypass_timer)
		start_fire_cooldown(suicide_delay * user.do_after_coefficent() + 1 SECONDS, user)

	if(!bypass_timer && (!do_after(user, suicide_delay, target) || user.zone_selected != BODY_ZONE_PRECISE_MOUTH))
		if(user)
			if(user == target)
				user.visible_message(span_notice("[user] decided not to shoot."))
			else if(target && target.Adjacent(user))
				target.visible_message(span_notice("[user] has decided to spare [target]."), span_notice("[user] has decided to spare your life!"))
		fire_cooldown_end = 0
		return

	fire_cooldown_end = 0

	if(chambered.BB.nodamage || !chambered.BB.damage || chambered.BB.damage_type == STAMINA)
		killspeople = FALSE

	target.visible_message(span_warning("[user] pulls the trigger!"), span_userdanger("[(user == target) ? "You pull" : "[user] pulls"] the trigger!"))

	if(chambered && chambered.BB && can_trigger_gun(user))
		chambered.BB.damage *= 3
		//Check is here for safeties and such, brain will be removed after
		if(!pre_fire(target, user, TRUE, FALSE, params, BODY_ZONE_HEAD)) // We're already in stick_gun_in_mouth, hence the 4th parameter needs to be FALSE to avoid circular logic. Also, BODY_ZONE_HEAD because we want to damage the head as a whole.
			return

		var/obj/item/organ/brain/brain_to_blast = target.getorganslot(ORGAN_SLOT_BRAIN)
		if(brain_to_blast)

			//Check if the projectile is actually damaging and not of type STAMINA
				//Remove brain of the mob shot
			if(killspeople)
				brain_to_blast.Remove(target)
			else
				return

			var/turf/splat_turf = get_turf(target)
			//Move the brain of the person shot to selected turf
			brain_to_blast.forceMove(splat_turf)

			var/turf/splat_target = get_ranged_target_turf(target, REVERSE_DIR(target.dir), BRAINS_BLOWN_THROW_RANGE)
			var/datum/callback/gibspawner = CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(spawn_atom_to_turf), /obj/effect/gibspawner/generic, brain_to_blast, 1, FALSE, target)
			//Throw the brain that has been removed away and place a gibspawner on landing
			brain_to_blast.throw_at(splat_target, BRAINS_BLOWN_THROW_RANGE, BRAINS_BLOWN_THROW_SPEED, callback = gibspawner)

#undef BRAINS_BLOWN_THROW_RANGE
#undef BRAINS_BLOWN_THROW_SPEED

//Happens before the actual projectile creation
/obj/item/gun/proc/before_firing(atom/target,mob/user)
	return

/obj/item/gun/proc/calculate_recoil(mob/living/user, recoil_bonus = 0)
	if(skill_used && user.skill_check(skill_used))
		recoil_bonus += skill_recoil_bonus
	/*
		Guns require a minimum strength or will suffer higher recoil
		Light - STR 3
		Medium - STR 5
		Heavy - STR 7
		Very Heavy - STR 9
		Maximum penalty is +4 from wielding a Very Heavy weapon with 1 STR
		Maximum bonus is -75% recoil when wielding a Light weapon with 9 STR
	*/
	var/strength_mod = 0.5 + weapon_weight - user.get_ability(ABILITY_STR) / 2
	if(zoom_amt >= DMR_ZOOM && wielded_fully && user.skill_check(/datum/skill/marksman))
		strength_mod -= 1
	if(strength_mod > 0)
		recoil_bonus += strength_mod
	else if(strength_mod < 0)
		recoil_bonus *= 1 + strength_mod / 4
	recoil_bonus *= user.recoil_effect
	return clamp(recoil_bonus, min_recoil, INFINITY)

/obj/item/gun/proc/calculate_spread(mob/living/user, bonus_spread)
	var/final_spread = 0
	var/randomized_gun_spread = 0
	var/randomized_bonus_spread = 0

	final_spread += bonus_spread

	if(skill_used && skill_spread_bonus != 0 && user.skill_check(skill_used))
		randomized_bonus_spread += min(skill_spread_bonus, rand(0, skill_spread_bonus))

	if(HAS_TRAIT(user, TRAIT_POOR_AIM))
		randomized_bonus_spread += rand(0, 25)
	if(!wielded_fully && (HAS_TRAIT(user, TRAIT_SCARRED_EYE)))
		randomized_bonus_spread += rand(0, 5) // can't aim as well with no depth perception

	//We will then calculate gun spread depending on if we are fully wielding (after do_after) the gun or not
	randomized_gun_spread =	rand(0, wielded_fully ? spread : spread_unwielded)

	var/perception_mod = user.get_ability_modifier(ABILITY_PER)
	if(perception_mod > 0)
		randomized_gun_spread -= rand(0, perception_mod)
	else if(perception_mod < 0)
		randomized_gun_spread += rand(0, -perception_mod)

	final_spread += randomized_gun_spread + randomized_bonus_spread

	//Clamp it down to avoid guns with negative spread to have worse recoil...
	final_spread = clamp(final_spread, 0, INFINITY)

	//So spread isn't JUST to the right
	if(prob(50))
		final_spread *= -1

	final_spread = round(final_spread)

	return final_spread

/obj/item/gun/proc/simulate_recoil(mob/living/user, recoil_bonus = 0, firing_angle)
	var/total_recoil = calculate_recoil(user, recoil_bonus)
	if(total_recoil > user.get_ability(ABILITY_STR) * 2) // this is for wazei-marz specifically
		user.visible_message(
			span_warning("[user] is knocked over by the recoil!"),
			span_userdanger("The force of the recoil sends you flying!"),
		)
		user.throw_at(get_step(user, turn(user.dir, 180)), 1, 4, user, FALSE)
		user.Knockdown(2 SECONDS)

	var/actual_angle = firing_angle + rand(-recoil_deviation, recoil_deviation) + 180
	if(actual_angle > 360)
		actual_angle -= 360
	if(total_recoil > 0)
		recoil_camera(user, total_recoil + 1, (total_recoil * recoil_backtime_multiplier)+1, total_recoil, actual_angle)
		return TRUE

/obj/item/gun/proc/handle_muzzle_flash(mob/living/user, firing_angle)
	var/atom/movable/flash_loc = user
	if(!light_on)
		set_light_on(TRUE)
		addtimer(CALLBACK(src, TYPE_PROC_REF(/atom, set_light_on), FALSE), 3)

	muzzle_flash.aim(firing_angle)
	flash_loc.vis_contents += muzzle_flash
	muzzle_flash.applied = TRUE

	addtimer(CALLBACK(src, PROC_REF(remove_muzzle_flash), flash_loc, muzzle_flash), 0.2 SECONDS)

/obj/item/gun/proc/remove_muzzle_flash(atom/movable/flash_loc, obj/effect/muzzle_flash/muzzle_flash)
	if(!QDELETED(flash_loc))
		flash_loc.vis_contents -= muzzle_flash
	muzzle_flash.applied = FALSE

// for guns firing on their own without a user
/obj/item/gun/proc/discharge(cause, seek_chance = 10)
	var/target
	if(!safety || !has_safety)
		// someone is very unlucky and about to be shot
		if(prob(seek_chance))
			for(var/mob/living/target_mob in range(6, get_turf(src)))
				if(!isInSight(src, target_mob))
					continue
				target = target_mob
				break
		if(!target)
			var/fire_dir = pick(GLOB.alldirs)
			target = get_ranged_target_turf(get_turf(src),fire_dir,6)
		if(!chambered || !chambered.BB)
			visible_message(span_danger("\The [src] [cause ? "[cause], suddenly going off" : "suddenly goes off"] without its safteies on! Luckily it wasn't live."))
			playsound(src, dry_fire_sound, 30, TRUE)
		else
			visible_message(span_danger("\The [src] [cause ? "[cause], suddenly going off" : "suddenly goes off"] without its safeties on!"))
			unsafe_shot(target)

// called when the gun goes off due to being thrown or something. does not perform any firing effects except for making the projectile.
/obj/item/gun/proc/unsafe_shot(target)
	if(chambered)
		chambered.fire_casing(target,null, null, null, suppressed, null, 0, src,TRUE)
		playsound(src, fire_sound, 100, TRUE)

// glockleg code. performs no firing effects except for making the projectile
/mob/living/proc/trip_with_gun(cause)
	var/mob/living/carbon/human/human_holder
	if(ishuman(src))
		human_holder = src
	for(var/obj/item/gun/at_risk in get_all_contents())
		var/chance_to_fire = round(GUN_NO_SAFETY_MALFUNCTION_CHANCE_MEDIUM * at_risk.safety_multiplier)
		var/bodyzone = pick_weight(list(BODY_ZONE_HEAD = 1, BODY_ZONE_CHEST = 9, BODY_ZONE_L_ARM = 4, BODY_ZONE_R_ARM = 4, BODY_ZONE_L_LEG = 41, BODY_ZONE_R_LEG = 41))
		if(human_holder)
			// gun is less likely to go off in a holster
			if(at_risk == human_holder.s_store)
				chance_to_fire = round(GUN_NO_SAFETY_MALFUNCTION_CHANCE_LOW * at_risk.safety_multiplier)
				bodyzone = pick_weight(list(BODY_ZONE_CHEST = 10, BODY_ZONE_L_LEG = 45, BODY_ZONE_R_LEG = 45))
		if(at_risk.safety == FALSE && at_risk.has_safety && prob(chance_to_fire))
			if(at_risk.process_fire(src,src,FALSE, null, bodyzone) == TRUE)
				log_combat(src,src,"misfired",at_risk,"caused by [cause]")
				visible_message(span_danger("\The [at_risk.name]'s trigger gets caught as [src] falls, suddenly going off into [src]'s [get_bodypart(bodyzone)]!"), span_danger("\The [at_risk.name]'s trigger gets caught on something as you fall, suddenly going off into your [get_bodypart(bodyzone)]!"))
				human_holder.force_scream()

//I need to refactor this into an attachment
/datum/action/toggle_scope_zoom
	name = "Aim Down Sights"
	check_flags = AB_CHECK_CONSCIOUS|AB_CHECK_HANDS_BLOCKED|AB_CHECK_IMMOBILE|AB_CHECK_LYING
	icon_icon = 'icons/mob/actions/actions_items.dmi'
	button_icon_state = "sniper_zoom"

/datum/action/toggle_scope_zoom/Trigger(trigger_flags)
	if(!istype(target, /obj/item/gun) || !..())
		return

	var/obj/item/gun/gun = target
	gun.zoom(owner, owner.dir)
	gun.min_recoil = gun.min_recoil_aimed

/datum/action/toggle_scope_zoom/Remove(mob/user)
	if(!istype(target, /obj/item/gun))
		return ..()

	var/obj/item/gun/gun = target
	gun.zoom(user, user.dir, FALSE)

	..()

/obj/item/gun/proc/rotate(atom/thing, old_dir, new_dir)
	SIGNAL_HANDLER

	if(isliving(thing))
		var/mob/living/lad = thing
		var/perception_mod = lad.get_ability_modifier(ABILITY_PER)
		lad.client.view_size.zoomOut(max(zoom_out_amt + perception_mod / 2, 0), zoom_amt + perception_mod, new_dir)

/obj/item/gun/proc/zoom(mob/living/user, direc, forced_zoom)
	if(!user || !user.client)
		return

	if(isnull(forced_zoom))
		if((!zoomed && wielded_fully) || zoomed)
			zoomed = !zoomed
		else
			to_chat(user, span_danger("You can't look down the sights without wielding [src]!"))
			zoomed = FALSE
	else
		zoomed = forced_zoom

	var/perception_mod = user.get_ability_modifier(ABILITY_PER)
	var/zoom_range = zoom_amt + perception_mod
	if(zoom_range <= 0)
		to_chat(user, span_danger("You can't see any further!"))
		zoomed = FALSE

	if(zoomed)
		RegisterSignal(user, COMSIG_ATOM_DIR_CHANGE, PROC_REF(rotate))
		ADD_TRAIT(user, TRAIT_AIMING, ref(src))
		user.client.view_size.zoomOut(max(zoom_out_amt + perception_mod / 2, 0), zoom_range, direc)
		min_recoil = min_recoil_aimed
		user.add_or_update_variable_movespeed_modifier(/datum/movespeed_modifier/aiming, multiplicative_slowdown = aimed_wield_slowdown)
	else
		UnregisterSignal(user, COMSIG_ATOM_DIR_CHANGE)
		REMOVE_TRAIT(user, TRAIT_AIMING, ref(src))
		user.client.view_size.zoomIn()
		min_recoil = initial(min_recoil)
		user.remove_movespeed_modifier(/datum/movespeed_modifier/aiming)
	return zoomed


//Proc, so that gun accessories/scopes/etc. can easily add zooming.
/obj/item/gun/proc/build_zooming()
	if(azoom)
		return

	if(zoomable)
		azoom = new(src)

/obj/item/gun/proc/build_firemodes()
	if(FIREMODE_FULLAUTO in gun_firemodes)
		if(!GetComponent(/datum/component/automatic_fire))
			AddComponent(/datum/component/automatic_fire, fire_delay)
		SEND_SIGNAL(src, COMSIG_GUN_DISABLE_AUTOFIRE)
	if(FIREMODE_AIMED in gun_firemodes)
		if(!GetComponent(/datum/component/aimed_fire))
			AddComponent(/datum/component/aimed_fire, aiming_time, aiming_time_fire_threshold, aiming_time_increase_user_movement, aiming_time_increase_angle_multiplier)
		SEND_SIGNAL(src, COMSIG_GUN_DISABLE_AIMEDFIRE)
	for(var/datum/action/item_action/toggle_firemode/old_firemode in actions)
		old_firemode.Destroy()
	var/datum/action/item_action/our_action

	if(gun_firemodes.len > 1)
		our_action = new /datum/action/item_action/toggle_firemode(src)

	for(var/i=1, i <= gun_firemodes.len+1, i++)
		if(default_firemode == gun_firemodes[i])
			firemode_index = i
			if(gun_firemodes[i] == FIREMODE_FULLAUTO)
				SEND_SIGNAL(src, COMSIG_GUN_ENABLE_AUTOFIRE)
			if(gun_firemodes[i] == FIREMODE_AIMED)
				SEND_SIGNAL(src, COMSIG_GUN_ENABLE_AIMEDFIRE)
			if(our_action)
				our_action.UpdateButtons()
			return

	firemode_index = 1
	CRASH("default_firemode isn't in the gun_firemodes list of [src.type]!! Defaulting to 1!!")

/obj/item/gun/ui_action_click(mob/user, actiontype)
	if(istype(actiontype, /datum/action/item_action/toggle_firemode))
		fire_select(user)
	else
		..()

//If a gun does not already have a secondary_action set, and has more than one firemode, the firemode can be toggled with the secondary action: default being shift+space
/obj/item/gun/secondary_action(user)
	if(gun_firemodes.len > 1)
		fire_select(user)
	else
		..()

/obj/item/gun/proc/fire_select(mob/living/carbon/human/user)

	//gun_firemodes = list(FIREMODE_SEMIAUTO, FIREMODE_BURST, FIREMODE_FULLAUTO, FIREMODE_OTHER)

	firemode_index++
	if(firemode_index > gun_firemodes.len)
		firemode_index = 1 //reset to the first index if it's over the limit. Byond arrays start at 1 instead of 0, hence why its set to 1.

	var/current_firemode = gun_firemodes[firemode_index]
	if(current_firemode == FIREMODE_FULLAUTO)
		SEND_SIGNAL(src, COMSIG_GUN_ENABLE_AUTOFIRE)
	else
		SEND_SIGNAL(src, COMSIG_GUN_DISABLE_AUTOFIRE)

	if(current_firemode == FIREMODE_AIMED)
		SEND_SIGNAL(src, COMSIG_GUN_ENABLE_AIMEDFIRE)
	else
		SEND_SIGNAL(src, COMSIG_GUN_DISABLE_AIMEDFIRE)
//wawa
	to_chat(user, span_notice("Switched to [gun_firenames[current_firemode]]."))
	playsound(user, 'sound/weapons/gun/general/selector.ogg', 100, TRUE)
	update_appearance()
	for(var/datum/action/current_action as anything in actions)
		current_action.UpdateButtons()

/datum/action/item_action/toggle_firemode/UpdateButtons(status_only = FALSE, force = FALSE)
	var/obj/item/gun/our_gun = target

	var/current_firemode = our_gun.gun_firemodes[our_gun.firemode_index]
	//tldr; if we have adjust_fire_select_icon_state_on_safety as true, we append "safety_" to the prefix, otherwise nothing.
	var/safety_prefix = "[our_gun.adjust_fire_select_icon_state_on_safety ? "[our_gun.safety ? "safety_" : ""]" : ""]"
	button_icon_state = "[safety_prefix][our_gun.fire_select_icon_state_prefix][current_firemode]"
	return ..()
