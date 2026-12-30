// contains the basetype for revolvers

#define REVOLVER_ROTATE_LEFT "rotate chamber left"
#define REVOLVER_ROTATE_RIGHT "rotate chamber right"
#define REVOLVER_AUTO_ROTATE_RIGHT_LOADING "auto rotate right when loading ammo"
#define REVOLVER_AUTO_ROTATE_LEFT_LOADING "auto rotate left when loading ammo"
#define REVOLVER_EJECT_CURRENT "eject current bullet"
#define REVOLVER_EJECT_ALL "auto eject all bullets"
#define REVOLVER_FLIP "flip the revolver by the trigger"

/obj/item/gun/ballistic/revolver
	name = "I DEMAND!!!"
	desc = "The mere sight of this revolver fills you with the compulsion to file a bug report. Yes, you. After this round. Make one."
	icon_state = "revolver"
	bad_type = /obj/item/gun/ballistic/revolver
	default_ammo_type = /obj/item/ammo_box/magazine/internal/cylinder
	allowed_ammo_types = list(
		/obj/item/ammo_box/magazine/internal/cylinder,
	)
	fire_sound = 'sound/weapons/gun/revolver/shot.ogg'
	rack_sound = 'sound/weapons/gun/revolver/revolver_prime.ogg'
	load_sound = 'sound/weapons/gun/revolver/load_bullet.ogg'
	eject_sound = 'sound/weapons/gun/revolver/empty.ogg'
	vary_fire_sound = FALSE
	fire_sound_volume = 90
	dry_fire_sound = 'sound/weapons/gun/revolver/dry_fire.ogg'
	casing_ejector = FALSE
	internal_magazine = TRUE
	bolt_type = BOLT_TYPE_NO_BOLT
	tac_reloads = FALSE
	manufacturer = MANUFACTURER_SCARBOROUGH

	valid_attachments = list()
	slot_available = list()
	fire_delay = 0.4 SECONDS
	spread_unwielded = 4
	recoil = 0.5
	recoil_unwielded = 2
	semi_auto = FALSE
	bolt_wording = "hammer"
	dry_fire_text = "snap"

	wield_slowdown = REVOLVER_SLOWDOWN
	aimed_wield_slowdown = PISTOL_AIM_SLOWDOWN

	gun_firemodes = list(FIREMODE_SEMIAUTO)
	default_firemode = FIREMODE_SEMIAUTO

	safety_wording = "hammer"

	// gunslingers love these!
	skill_used = /datum/skill/gunslinger
	skill_recoil_bonus = -1
	skill_spread_bonus = -8

	// SPINNING //
	var/spin_delay = 10
	var/recent_spin = 0

	// GATE LOADED //
	var/gate_loaded = FALSE // are we a cowboy gun that unloads one at a time
	var/gate_offset = 5 // index of the accessible round when gate loaded
	var/gate_load_direction = REVOLVER_AUTO_ROTATE_RIGHT_LOADING // which way do we spin when loading?

	COOLDOWN_DECLARE(flip_cooldown)

/obj/item/gun/ballistic/revolver/examine(mob/user)
	. = ..()
	. += "<span class='info'>You can use the revolver with your <b>other empty hand</b> to empty the cylinder.</span>"

/obj/item/gun/ballistic/revolver/update_overlays()
	. = ..()
	if(semi_auto)
		return
	if(current_skin)
		. += "[unique_reskin[current_skin]][safety ? "_hammer_up" : "_hammer_down"]"
	else
		. += "[base_icon_state || initial(icon_state)][safety ? "_hammer_up" : "_hammer_down"]"


/obj/item/gun/ballistic/revolver/process_chamber(empty_chamber = TRUE, from_firing = TRUE, chamber_next_round = TRUE, atom/shooter)
	SEND_SIGNAL(src, COMSIG_UPDATE_AMMO_HUD)
	return ..()

/obj/item/gun/ballistic/revolver/attack_hand(mob/user)
	if(loc == user && user.is_holding(src))
		var/num_unloaded = unload_all_ammo(user)
		if (num_unloaded)
			to_chat(user, "<span class='notice'>You unload [num_unloaded] [cartridge_wording]\s from [src].</span>")
			if(!gate_loaded)
				playsound(user, eject_sound, eject_sound_volume, eject_sound_vary)
			SEND_SIGNAL(src, COMSIG_UPDATE_AMMO_HUD)
			update_appearance()
			return
	else
		return ..()

// code for dumping all the ammo out of the revolver
// either all at once or one at a time depending on if it's gate loaded
/obj/item/gun/ballistic/revolver/proc/unload_all_ammo(mob/living/user)
	var/num_unloaded = 0

	if(!gate_loaded) //"normal" revolvers
		for(var/obj/item/ammo_casing/casing_to_eject in get_ammo_list(FALSE, TRUE))
			if(!casing_to_eject)
				continue
			casing_to_eject.on_eject(user, FALSE)
			num_unloaded++
		chamber_round(FALSE)
		return num_unloaded
	else // gate loaded
		var/num_to_unload = magazine.max_ammo
		if(!get_ammo_list(FALSE))
			return num_unloaded

		for(var/i in 1 to num_to_unload)
			var/doafter_time = 0.4 SECONDS
			if(!do_after(user, doafter_time, user, timed_action_flags = IGNORE_USER_LOC_CHANGE))
				break
			if(!eject_chamber(user))
				doafter_time = 0 SECONDS
			else
				num_unloaded++
			if(!do_after(user, doafter_time, user, timed_action_flags = IGNORE_USER_LOC_CHANGE))
				break
			chamber_round(TRUE, TRUE)

	if (num_unloaded)
		SEND_SIGNAL(src, COMSIG_UPDATE_AMMO_HUD)
		update_appearance()
		return num_unloaded

/obj/item/gun/ballistic/revolver/proc/eject_chamber(mob/living/user, obj/item/ammo_casing/casing_to_eject, casing_index)
	var/list/rounds = magazine.ammo_list()
	if(!casing_to_eject)
		casing_to_eject = rounds[gate_offset + 1] //byond arrays start at 1, so we add 1 to get the correct index
	if(!casing_to_eject) //if theres STILL nothing, we cancel this
		if(user)
			to_chat(user, "<span class='warning'>There's nothing in the gate to eject from [src]!</span>")
		return FALSE
	playsound(src, eject_sound, eject_sound_volume, eject_sound_vary)
	casing_to_eject.on_eject(user, FALSE)
	if(!gate_loaded)
		magazine.stored_ammo[casing_index] = null
		chamber_round(FALSE)
	else
		magazine.stored_ammo[gate_offset + 1] = null
	SEND_SIGNAL(src, COMSIG_UPDATE_AMMO_HUD)
	update_appearance()

	if(user)
		to_chat(user, "<span class='notice'>You eject the [cartridge_wording] from [src].</span>")
	return TRUE

// checks for making sure a round we're trying to insert is okay
/obj/item/gun/ballistic/revolver/proc/insert_casing(mob/living/user, obj/item/ammo_casing/casing_to_insert, allow_ejection, display_messages)
	if(!casing_to_insert)
		return FALSE

// Check if the bullet's caliber matches the magazine's caliber.If not, send a warning message to the user and return FALSE.
	if(casing_to_insert.caliber != magazine.caliber)
		to_chat(user, "<span class='warning'>\The [casing_to_insert] is not suitable for [src].</span>")
		return FALSE

	var/list/rounds = magazine.ammo_list()
	var/obj/item/ammo_casing/slot = rounds[gate_offset + 1] //byond arrays start at 1, so we add 1 to get the correct index
	var/doafter_time = 0.4 SECONDS
	if(!gate_loaded) //"normal" revolvers
		for(var/i in 1 to magazine.stored_ammo.len)
			var/obj/item/ammo_casing/casing_to_eject = magazine.stored_ammo[i]
			if(casing_to_eject && !casing_to_eject.BB && allow_ejection)
				eject_chamber(user, casing_to_eject, i)

			casing_to_eject = magazine.stored_ammo[i] //check again
			if(casing_to_eject)
				continue
			else
				magazine.stored_ammo[i] = casing_to_insert
				casing_to_insert.forceMove(magazine)
				chamber_round(FALSE)
				break
	else
		if(slot && !slot.BB && allow_ejection)
			if(!do_after(user, doafter_time, user, timed_action_flags = IGNORE_USER_LOC_CHANGE))
				eject_chamber(user)

		rounds = magazine.ammo_list()
		slot = rounds[gate_offset + 1] //check again
		if(slot)
			if(display_messages)
				to_chat(user, "<span class='warning'>There's already a casing in the gate of [src]!</span>")
			return FALSE

		magazine.stored_ammo[gate_offset + 1] = casing_to_insert
		casing_to_insert.forceMove(magazine)

	playsound(src, load_sound, load_sound_volume, load_sound_vary)
	SEND_SIGNAL(src, COMSIG_UPDATE_AMMO_HUD)
	update_appearance()
	if(user && display_messages)
		to_chat(user, "<span class='notice'>You load the [cartridge_wording] into [src].</span>")
	return TRUE

// attackby - reloading code is here
/obj/item/gun/ballistic/revolver/attackby(obj/item/attacking_obj, mob/user, params)
	if(!(istype(attacking_obj, /obj/item/ammo_casing) || istype(attacking_obj, /obj/item/ammo_box)))
		return ..()

	if(istype(attacking_obj, /obj/item/ammo_casing))
		insert_casing(user, attacking_obj, TRUE, TRUE)
		return

	var/obj/item/ammo_box/attacking_box = attacking_obj
	var/num_loaded = 0
	var/is_stack = istype(attacking_obj, /obj/item/ammo_box/magazine/ammo_stack)
	var/num_to_load = 0

	// for normal revolvers we are replacing spent casings, not just empty slots
	if(is_stack && !gate_loaded)
		num_to_load = magazine.max_ammo - get_ammo(FALSE, FALSE)
	else
		var/list/ammo_list_no_empty = get_ammo_list(FALSE)
		listclearnulls(ammo_list_no_empty)
		num_to_load = magazine.max_ammo - LAZYLEN(ammo_list_no_empty) //get the number of empty bits

	if(!num_to_load)
		to_chat(user, span_warning("There's no empty space in [src]!"))
		return TRUE

	var/tries = 0
	for(var/obj/item/ammo_casing/casing_to_insert in attacking_box.stored_ammo)
		if(!casing_to_insert || (magazine.caliber && casing_to_insert.caliber != magazine.caliber) || (!magazine.caliber && casing_to_insert.type != magazine.ammo_type))
			break
		var/doafter_time = gate_loaded ? 0.4 SECONDS : 0.5 SECONDS
		if(!gate_loaded && magazine.instant_load && attacking_box.instant_load)
			doafter_time = 0 SECONDS
		if(!do_after(user, doafter_time, user, timed_action_flags = IGNORE_USER_LOC_CHANGE))
			break
		if(casing_to_insert.loc != attacking_box) // make sure bullet has not left stack
			break
		if(!insert_casing(user, casing_to_insert, !gate_loaded && is_stack, FALSE))
			if(gate_loaded)
				doafter_time = 0 SECONDS
			else
				break
		else
			num_loaded++
			attacking_box.update_ammo_count()
			attacking_box.stored_ammo -= casing_to_insert
		if(gate_loaded)
			if(!do_after(user, doafter_time, user, timed_action_flags = IGNORE_USER_LOC_CHANGE))
				break
			switch(gate_load_direction)
				if(REVOLVER_AUTO_ROTATE_RIGHT_LOADING)
					chamber_round(TRUE)
				if(REVOLVER_AUTO_ROTATE_LEFT_LOADING)
					chamber_round(TRUE, TRUE)
		tries++
		if(tries >= magazine.max_ammo || num_loaded >= num_to_load)
			break
	if(num_loaded)
		to_chat(user, span_notice("You load [num_loaded] [cartridge_wording]\s into [src]."))
		attacking_box.update_ammo_count()
		update_appearance()
		return TRUE

/obj/item/gun/ballistic/revolver/unique_action(mob/living/user)
	rack(user) // operate hammer
	return

///updates a bunch of racking related stuff and also handles the sound effects and the like
/obj/item/gun/ballistic/revolver/rack(mob/user = null, toggle_hammer = TRUE)
	if(user && !semi_auto)
		if(safety && toggle_hammer)
			toggle_safety(user, FALSE, FALSE)
		else if(toggle_hammer)
			to_chat(user, "<span class='warning'>The [safety_wording] is already [safety ? "<span class='green'>UP</span>" : "<span class='red'>DOWN</span>"]! Use Ctrl-Click to disengage the [safety_wording]!</span>")
			return
	else if(!semi_auto)
		if(safety && toggle_hammer)
			toggle_safety(null, FALSE, FALSE)
		else if (toggle_hammer)
			return
	if(user && semi_auto)
		to_chat(user, "<span class='notice'>You rack the [bolt_wording] of \the [src].</span>")
		playsound(src, rack_sound, rack_sound_volume, rack_sound_vary)

	if(!safety && !semi_auto)
		chamber_round(TRUE)
	SEND_SIGNAL(src, COMSIG_UPDATE_AMMO_HUD)
	update_appearance()

// move a new round into "chambered" for firing
/obj/item/gun/ballistic/revolver/chamber_round(spin_cylinder = TRUE, counter_clockwise = FALSE)
	if(spin_cylinder)
		chambered = magazine.get_round(TRUE, counter_clockwise)
		playsound(src, 'sound/weapons/gun/revolver/spin_single.ogg', 100, FALSE)
	else
		chambered = magazine.stored_ammo[1]
	SEND_SIGNAL(src, COMSIG_UPDATE_AMMO_HUD)

// pop up our radial menu when we altclick
/obj/item/gun/ballistic/revolver/AltClick(mob/user)
	if (unique_reskin && !current_skin && user.canUseTopic(src, BE_CLOSE, NO_DEXTERITY))
		return ..()

	var/chamber_options = list(
		REVOLVER_ROTATE_LEFT = image(icon = 'icons/mob/radial.dmi', icon_state = "radial_revolver_left"),
		REVOLVER_ROTATE_RIGHT = image(icon = 'icons/mob/radial.dmi', icon_state = "radial_revolver_right"),
		REVOLVER_AUTO_ROTATE_LEFT_LOADING = image(icon = 'icons/mob/radial.dmi', icon_state = "radial_revolver_auto_left"),
		REVOLVER_EJECT_ALL = image(icon = 'icons/mob/radial.dmi', icon_state = "radial_revolver_eject_all"),
		REVOLVER_EJECT_CURRENT = image(icon = 'icons/mob/radial.dmi', icon_state = "radial_revolver_eject_one"),
		REVOLVER_AUTO_ROTATE_RIGHT_LOADING = image(icon = 'icons/mob/radial.dmi', icon_state = "radial_revolver_auto_right"),
		REVOLVER_FLIP = image(icon = 'icons/mob/radial.dmi', icon_state = "radial_revolver_flip"),
		)

	var/image/editing_image = chamber_options[gate_load_direction]
	editing_image.icon_state = "radial_revolver_auto_[gate_load_direction == REVOLVER_AUTO_ROTATE_RIGHT_LOADING ? "right":"left"]_on"

	if(!user.skill_check(/datum/skill/gunslinger)) //only gunslingers are allowed to flip
		chamber_options -= REVOLVER_FLIP

	if(!gate_loaded) //these are completely redundant if you can reload everything with a speedloader
		chamber_options -= REVOLVER_AUTO_ROTATE_LEFT_LOADING
		chamber_options -= REVOLVER_AUTO_ROTATE_RIGHT_LOADING
		chamber_options -= REVOLVER_EJECT_CURRENT


	var/pick = show_radial_menu(user, src, chamber_options, custom_check = CALLBACK(src, PROC_REF(can_use_radial), user), require_near = TRUE)
	switch(pick)
		if(REVOLVER_ROTATE_LEFT)
			chamber_round(TRUE, TRUE)
		if(REVOLVER_ROTATE_RIGHT)
			chamber_round(TRUE)
		if(REVOLVER_AUTO_ROTATE_RIGHT_LOADING)
			gate_load_direction = REVOLVER_AUTO_ROTATE_RIGHT_LOADING
		if(REVOLVER_AUTO_ROTATE_LEFT_LOADING)
			gate_load_direction = REVOLVER_AUTO_ROTATE_LEFT_LOADING
		if(REVOLVER_EJECT_ALL)
			unload_all_ammo(user)
			return
		if(REVOLVER_EJECT_CURRENT)
			eject_chamber(user)
		if(REVOLVER_FLIP)
			tryflip(user)
		if(null)
			return
	AltClick(user)

/obj/item/gun/ballistic/revolver/proc/can_use_radial(mob/user)
	if(QDELETED(src))
		return FALSE
	if(!istype(user))
		return FALSE
	if(user.is_incapacitated())
		return FALSE
	return TRUE

/obj/item/gun/ballistic/revolver/verb/spin()
	set name = "Spin Chamber"
	set category = "Object"
	set desc = "Click to spin your revolver's chamber."

	var/mob/M = usr

	if(M.stat || !in_range(M,src))
		return

	if (recent_spin > world.time)
		return
	recent_spin = world.time + spin_delay

	if(do_spin())
		playsound(usr, "revolver_spin", 30, FALSE)
		usr.visible_message("<span class='notice'>[usr] spins [src]'s chamber.</span>", "<span class='notice'>You spin [src]'s chamber.</span>")
	else
		verbs -= /obj/item/gun/ballistic/revolver/verb/spin

/obj/item/gun/ballistic/revolver/proc/do_spin()
	var/obj/item/ammo_box/magazine/internal/cylinder/C = magazine
	. = istype(C)
	if(.)
		C.spin()
		chamber_round(FALSE)

/obj/item/gun/ballistic/revolver/get_ammo(countchambered = FALSE, countempties = TRUE)
	var/boolets = 0 //mature var names for mature people
	if (chambered && countchambered)
		boolets++
	if (magazine)
		boolets += magazine.ammo_count(countempties)
	return boolets

// handles hammer operation. or safety on regular revolvers
/obj/item/gun/ballistic/revolver/toggle_safety(mob/user, silent=FALSE, rack_gun=TRUE)
	if(semi_auto)//apogee said double actions should have normal safeties, so...
		return ..()
	safety = !safety

	if(!silent)
		playsound(src, rack_sound, rack_sound_volume, rack_sound_vary)
		if(user)
			user.visible_message(
				span_notice("[user] pulls the [safety_wording] on [src] [safety ? "<span class='green'>UP</span>" : "<span class='red'>DOWN</span>"]."),
				span_notice("You pull the [safety_wording] on [src] [safety ? "<span class='green'>UP</span>" : "<span class='red'>DOWN</span>"]."),
			)

	update_appearance()

	if(rack_gun)
		rack(toggle_hammer= FALSE)

/obj/item/gun/ballistic/revolver/examine(mob/user)
	. = ..()
	var/live_ammo = get_ammo(FALSE, FALSE)
	. += "[live_ammo ? live_ammo : "None"] of those are live rounds."
	if (current_skin)
		. += "It can be spun with <b>alt+click</b>"

// hammer fanning behavior for gunslingers
/obj/item/gun/ballistic/revolver/process_fire(atom/target, mob/living/user, message = TRUE, params = null, zone_override = "", bonus_spread = 0)
	var/fan = FALSE
	if(user.skill_check(/datum/skill/gunslinger) && !semi_auto && !wielded && loc == user && !safety && !user.get_inactive_held_item())
		fan = TRUE
		fire_delay = 0 SECONDS
	. = ..()
	fire_delay = src::fire_delay
	if(fan)
		rack()
		to_chat(user, span_notice("You fan the [bolt_wording] of \the [src]!"))
		balloon_alert_to_viewers("fans revolver!")
		fire_delay = 0 SECONDS

/obj/item/gun/ballistic/revolver/shoot_live_shot(mob/living/user, pointblank, atom/pbtarget, message)
	. = ..()
	if(!semi_auto)
		toggle_safety(silent = TRUE, rack_gun = FALSE)

/obj/item/gun/ballistic/revolver/shoot_with_empty_chamber(mob/living/user as mob|obj)
	if(!safety)
		to_chat(user, "<span class='danger'>*[dry_fire_text]*</span>")
		playsound(src, dry_fire_sound, 30, TRUE)
		if(isliving(user) && is_out_of_ammo())
			ai_note_enemy_reloading(user, AI_DRY_FIRE_HEARING_RANGE)
		if(!semi_auto)
			toggle_safety(silent = TRUE, rack_gun = FALSE)
		return
	to_chat(user, "<span class='danger'>The hammer is up on [src]! Pull it down to fire!</span>")

/obj/item/gun/ballistic/revolver/pickup(mob/user)
	. = ..()
	tryflip(user)

/obj/item/gun/ballistic/revolver/proc/tryflip(mob/living/user)
	if(user.skill_check(/datum/skill/gunslinger))
		if(COOLDOWN_FINISHED(src, flip_cooldown))
			COOLDOWN_START(src, flip_cooldown, 0.3 SECONDS)
			SpinAnimation(5,1)
			user.visible_message("<span class='notice'>[user] spins the [src] around their finger by the trigger. That’s pretty badass.</span>")
			playsound(src, 'sound/items/handling/ammobox_pickup.ogg', 20, FALSE)
			return

// golden revolver. it is here. woe
/obj/item/gun/ballistic/revolver/golden
	autowiki_hidden = TRUE //not obtainable afaik
	name = "\improper Golden revolver"
	desc = "This ain't no game, ain't never been no show, And I'll gladly gun down the oldest lady you know. Uses .357 ammo."
	icon_state = "goldrevolver"
	fire_sound = 'sound/weapons/resonator_blast.ogg'
	recoil = 8
	manufacturer = MANUFACTURER_NONE
