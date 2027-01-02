/obj/item/melee/duelenergy
	icon = 'icons/obj/weapon/energy.dmi'
	force = 3
	throwforce = 5
	throw_speed = 3
	throw_range = 5
	hitsound = "swing_hit"
	armour_penetration = 35
	light_system = MOVABLE_LIGHT
	light_color = LIGHT_COLOR_ELECTRIC_GREEN
	light_on = FALSE
	attack_cooldown = HEAVY_WEAPON_CD
	attack_verb = list("attacked", "slashed", "stabbed", "sliced", "tore", "lacerated", "ripped", "diced", "cut")
	max_integrity = 200
	armor = list("melee" = 0, "bullet" = 0, "laser" = 0, "energy" = 0, "bomb" = 0, "bio" = 0, "rad" = 0, "fire" = 100, "acid" = 70)
	resistance_flags = FIRE_PROOF
	wound_bonus = -10
	bare_wound_bonus = 20
	var/active_w_class = WEIGHT_CLASS_BULKY
	var/two_hand_force = 34
	var/sword_color = "green"
	var/hacked = FALSE
	var/list/possible_colors = list("red", "blue", "green", "purple", "yellow")
	var/impale_flavor_text = "twirl"
	var/hack_flavor_text = ""
	var/hit_reflect_chance = 10

/obj/item/melee/duelenergy/Initialize()
	. = ..()
	RegisterSignal(src, COMSIG_TWOHANDED_WIELD, PROC_REF(on_wield))
	RegisterSignal(src, COMSIG_TWOHANDED_UNWIELD, PROC_REF(on_unwield))
	if(LAZYLEN(possible_colors))
		sword_color = pick(possible_colors)
		switch(sword_color)
			if("red")
				set_light_color(COLOR_SOFT_RED)
			if("green")
				set_light_color(LIGHT_COLOR_GREEN)
			if("blue")
				set_light_color(LIGHT_COLOR_LIGHT_CYAN)
			if("purple")
				set_light_color(LIGHT_COLOR_LAVENDER)
			if("yellow")
				set_light_color(COLOR_YELLOW)

/obj/item/melee/duelenergy/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/two_handed, force_unwielded = force, force_wielded = two_hand_force, wieldsound = 'sound/weapons/saberon.ogg', unwieldsound = 'sound/weapons/saberoff.ogg')

/obj/item/melee/duelenergy/Destroy()
	STOP_PROCESSING(SSobj, src)
	. = ..()

/// Triggered on wield of two handed item
/// Specific hulk checks due to reflection chance for balance issues and switches hitsounds.
/obj/item/melee/duelenergy/proc/on_wield(obj/item/source, mob/living/carbon/user)
	SIGNAL_HANDLER

	sharpness = SHARP_EDGED
	w_class = active_w_class
	hitsound = 'sound/weapons/blade1.ogg'
	START_PROCESSING(SSobj, src)
	set_light_on(TRUE)


/// Triggered on unwield of two handed item
/// switch hitsounds
/obj/item/melee/duelenergy/proc/on_unwield(obj/item/source, mob/living/carbon/user)
	SIGNAL_HANDLER

	sharpness = initial(sharpness)
	w_class = initial(w_class)
	hitsound = "swing_hit"
	STOP_PROCESSING(SSobj, src)
	set_light_on(FALSE)

/obj/item/melee/duelenergy/attackby(obj/item/W, mob/user, params)
	if(W.tool_behaviour == TOOL_MULTITOOL)
		if(!hacked)
			hacked = TRUE
			to_chat(user, span_warning("[hack_flavor_text]"))
			sword_color = "rainbow"
			update_appearance()
		else
			to_chat(user, span_warning("It's starting to look like a triple rainbow - no, nevermind."))
	else
		return ..()

/obj/item/melee/duelenergy/attack(mob/target, mob/living/carbon/human/user)
	..()
	if(HAS_TRAIT(src, TRAIT_WIELDED) && HAS_TRAIT(user, TRAIT_CLUMSY) && prob(40))
		impale(user)
		return

/obj/item/melee/duelenergy/hit_reaction(mob/living/carbon/human/owner, atom/movable/hitby, attack_text = "the attack", final_block_chance = 35, damage = 0, attack_type = MELEE_ATTACK)
	if(attack_type == PROJECTILE_ATTACK)
		final_block_chance = projectile_block_chance //Don't bring a sword to a gunfight
	if(HAS_TRAIT(src, TRAIT_WIELDED))
		return ..()
	return FALSE

/obj/item/melee/duelenergy/IsReflect()
	if((HAS_TRAIT(src, TRAIT_WIELDED))&&(prob(hit_reflect_chance)))
		return TRUE

/obj/item/melee/duelenergy/process(seconds_per_tick)
	if(HAS_TRAIT(src, TRAIT_WIELDED))
		if(hacked)
			set_light_color(pick(COLOR_SOFT_RED, LIGHT_COLOR_GREEN, LIGHT_COLOR_LIGHT_CYAN, LIGHT_COLOR_LAVENDER))
		open_flame()
	else
		STOP_PROCESSING(SSobj, src)

/obj/item/melee/duelenergy/update_icon_state()
	icon_state = HAS_TRAIT(src, TRAIT_WIELDED) ? "[base_icon_state][sword_color]" : base_icon_state
	return ..()

/obj/item/melee/duelenergy/ignition_effect(atom/A, mob/user)
	// same as /obj/item/melee/transforming/energy, mostly
	if(!HAS_TRAIT(src, TRAIT_WIELDED))
		return ""
	var/in_mouth = ""
	if(iscarbon(user))
		var/mob/living/carbon/C = user
		if(C.wear_mask)
			in_mouth = ", barely missing [user.p_their()] nose"
	. = span_warning("[user] swings [user.p_their()] [name][in_mouth]. [user.p_they(TRUE)] light[user.p_s()] [user.p_their()] [A.name] in the process.")
	playsound(loc, hitsound, get_clamped_volume(), TRUE, -1)
	add_fingerprint(user)

/obj/item/melee/duelenergy/proc/impale(mob/living/user)
	to_chat(user, span_warning("You [impale_flavor_text] around a bit before losing your balance and impaling yourself on [src]."))
	if(HAS_TRAIT(src, TRAIT_WIELDED))
		user.take_bodypart_damage(20,25,check_armor = TRUE)
	else
		user.adjustStaminaLoss(25)
/*
 * Double-Bladed Energy Swords - Cheridan
 */
/obj/item/melee/duelenergy/saber
	name = "double-bladed energy sword"
	desc = "For when simply killing someone isn't enough."
	icon_state = "dualsaber"
	base_icon_state = "dualsaber"
	lefthand_file = 'icons/mob/inhands/weapons/swords_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/swords_righthand.dmi'
	w_class = WEIGHT_CLASS_SMALL
	light_range = 6 //TWICE AS BRIGHT AS A REGULAR ESWORD

/obj/item/melee/duelenergy/saber/green
	possible_colors = list("green")

/obj/item/melee/duelenergy/saber/red
	possible_colors = list("red")

/obj/item/melee/duelenergy/saber/blue
	possible_colors = list("blue")

/obj/item/melee/duelenergy/saber/purple
	possible_colors = list("purple")

/obj/item/melee/duelenergy/saber/yellow
	possible_colors = list("yellow")

/*
 * Energy Halberds - TetraZeta, Imaginos and Zevo.
 */
/obj/item/melee/duelenergy/halberd
	name = "energy halberd"
	desc = "A Solarian hardlight weapon harkening back to the polearms of Terran antiquity. Most popularly seen as a ceremonial weapon, this space-age modernization of the halberd is still more than capable of ending a disagreement quickly."
	icon_state = "halberd"
	base_icon_state = "halberd"
	lefthand_file = 'icons/mob/inhands/weapons/polearms_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/polearms_righthand.dmi'
	slot_flags = ITEM_SLOT_BACK
	w_class = WEIGHT_CLASS_BULKY
	light_range = 4
	impale_flavor_text = "swing"
	hack_flavor_text = "HLBRDRNBW_ENGAGE"
	block_chance = 35
	force = 15
	throwforce = 15
	demolition_mod = 1.5

/obj/item/melee/duelenergy/halberd/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/riposte, needs_wield = TRUE, on_riposte = CALLBACK(src, PROC_REF(do_riposte)), extra_examine = "A successful counter will <b>impale</b> your opponent.")

/obj/item/melee/duelenergy/halberd/proc/do_riposte(mob/living/user, mob/living/target, attack_type = MELEE_ATTACK)
	var/damage_calc = calculate_damage(user)
	target.visible_message(
		span_boldwarning("Ouch! [target] gets impaled on the end of a halberd, that's gotta hurt!"),
		span_userdanger("Your own momentum plunges the end of a halberd into your chest!"),
	) // Sam used Impale!
	target.force_pain_noise(damage_calc * 2)
	if(iscarbon(target))
		var/mob/living/carbon/victim = target
		target.apply_damage(damage_calc, BRUTE, BODY_ZONE_CHEST, 0, wound_bonus = CANT_WOUND, sharpness = SHARP_POINTY)
		victim.cause_wound_of_type_and_severity(WOUND_PIERCE, victim.get_bodypart(BODY_ZONE_CHEST), WOUND_SEVERITY_CRITICAL) // ouch
	else // basicmobs can't get wounds so a silly amount of damage will have to do
		playsound(target, 'sound/effects/wounds/pierce3.ogg', 70, TRUE)
		target.apply_damage(damage_calc * 2, BRUTE, BODY_ZONE_CHEST, sharpness = SHARP_POINTY)
		target.Knockdown(3 SECONDS)

/obj/item/melee/duelenergy/halberd/green
	possible_colors = list("green")

/obj/item/melee/duelenergy/halberd/red
	possible_colors = list("red")

/obj/item/melee/duelenergy/halberd/blue
	possible_colors = list("blue")

/obj/item/melee/duelenergy/halberd/purple
	possible_colors = list("purple")

/obj/item/melee/duelenergy/halberd/yellow
	possible_colors = list("yellow")
