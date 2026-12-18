/obj/item/gun/ballistic/flare_gun
	name = "flare gun"
	desc = "A break action flare gun made to fire flare shells over longer distances than throwing would deliver. Very effective at lighting areas."

	icon = 'icons/obj/guns/manufacturer/none/48x32.dmi'
	lefthand_file = 'icons/obj/guns/manufacturer/none/lefthand.dmi'
	righthand_file = 'icons/obj/guns/manufacturer/none/righthand.dmi'

	base_icon_state = "flare_gun"

	icon_state = "flare_gun"
	item_state = "flare_gun"

	rack_sound = 'sound/weapons/gun/shotgun/dbshotgun_break.ogg'
	bolt_drop_sound = 'sound/weapons/gun/shotgun/dbshotgun_close.ogg'

	w_class = WEIGHT_CLASS_SMALL
	weapon_weight = WEAPON_LIGHT
	force = 7
	flags_1 = CONDUCT_1
	slot_flags = ITEM_SLOT_BACK | ITEM_SLOT_SUITSTORE
	default_ammo_type = /obj/item/ammo_box/magazine/internal/flare
	allowed_ammo_types = list(
		/obj/item/ammo_box/magazine/internal/flare,
	)
	internal_magazine = TRUE
	semi_auto = TRUE
	bolt_type = BOLT_TYPE_NO_BOLT
	manufacturer = MANUFACTURER_NONE
	casing_ejector = FALSE
	doesnt_keep_bullet = TRUE
	bolt_wording = "barrel"
	//its my code
	safety_icon_file = 'icons/obj/guns/manufacturer/none/48x32.dmi'

	fire_sound = 'sound/items/flare_on.ogg'

	always_show_safety = TRUE

	gun_firemodes = list(FIREMODE_SEMIAUTO)
	default_firemode = FIREMODE_SEMIAUTO

	unique_attachments = list(/obj/item/attachment/scope)
	slot_available = list(
		ATTACHMENT_SLOT_MUZZLE = 0,
		ATTACHMENT_SLOT_SCOPE = 1,
		ATTACHMENT_SLOT_RAIL = 0
	)
	slot_offsets = list(
		ATTACHMENT_SLOT_SCOPE = list(
			"x" = 16,
			"y" = 25,
		),
	)
	//fuck you
	var/break_action = TRUE

/obj/item/gun/ballistic/flare_gun/unique_action(mob/living/user)
	//this sucks ass
	if(bolt_locked == FALSE)
		to_chat(user, span_notice("You snap open the [bolt_wording] of \the [src]."))
		playsound(src, rack_sound, rack_sound_volume, rack_sound_vary)
		bolt_locked = TRUE
		update_appearance()
		return
	drop_bolt(user)

/obj/item/gun/ballistic/flare_gun/drop_bolt(mob/user = null)
	playsound(src, bolt_drop_sound, bolt_drop_sound_volume, FALSE)
	if(user)
		to_chat(user, span_notice("You snap the [bolt_wording] of \the [src] closed."))
	chamber_round()
	bolt_locked = FALSE
	update_appearance()

/obj/item/gun/ballistic/flare_gun/can_shoot()
	if(bolt_locked)
		return FALSE
	return ..()

/obj/item/gun/ballistic/flare_gun/attackby(obj/item/A, mob/user, params)
	if(!bolt_locked && break_action)
		if(SEND_SIGNAL(src, COMSIG_ATOM_ATTACKBY, A, user, params) & COMPONENT_NO_AFTERATTACK)
			return TRUE
		to_chat(user, span_notice("The [bolt_wording] is shut closed!"))
		return
	return ..()

/obj/item/gun/ballistic/flare_gun/update_icon_state()
	. = ..()
	icon_state = "[base_icon_state][bolt_locked ? "_open" : ""]"

/obj/item/gun/ballistic/flare_gun/process_fire(atom/target, mob/living/user, message = TRUE, params = null, zone_override = "", bonus_spread = 0)
	if(!can_shoot())
		return
	user.visible_message(span_danger("[user] fires a flare!"), \
						span_danger("You fire the flare gun!"))

	//atrocious hacking

	user.changeNext_move(clamp(fire_delay, 0, CLICK_CD_RANGE))

	playsound(user, fire_sound, fire_sound_volume, vary_fire_sound)

	//i beg you do not replicate this

	var/actual_angle = get_angle_with_scatter((user || get_turf(src)), target, rand(-recoil_deviation, recoil_deviation) + 180)
	var/muzzle_angle = get_angle(get_turf(src), target)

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

	var/obj/projectile/shot_flare = new chambered.BB.type(get_turf(src))
	var/turf/real_target = target
	if(!wielded_fully)
		real_target = get_step(target, pick(GLOB.alldirs))
	shot_flare.range = get_dist(real_target, user)
	shot_flare.original = real_target
	shot_flare.fired_from = src
	shot_flare.firer = user
	shot_flare.impacted = list(user = TRUE)
	shot_flare.preparePixelProjectile(real_target, user)
	shot_flare.fire()
	process_chamber()
