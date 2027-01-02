/obj/item/melee/axe
	icon = 'icons/obj/weapon/axes/axe.dmi'
	lefthand_file = 'icons/mob/inhands/weapons/axes_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/axes_righthand.dmi'
	mob_overlay_icon = 'icons/mob/clothing/back.dmi'
	force = 10
	throwforce = 15
	demolition_mod = 1.25
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_BACK
	attack_cooldown = HEAVY_WEAPON_CD
	attack_verb = list("attacked", "chopped", "cleaved", "cut")
	hitsound = list('sound/weapons/melee/heavyaxe_hit1.ogg', 'sound/weapons/melee/heavyaxe_hit2.ogg')
	pickup_sound = 'sound/weapons/melee/heavy_pickup.ogg'
	sharpness = SHARP_EDGED
	max_integrity = 200
	armor = list("melee" = 0, "bullet" = 0, "laser" = 0, "energy" = 0, "bomb" = 0, "bio" = 0, "rad" = 0, "fire" = 100, "acid" = 30)
	resistance_flags = FIRE_PROOF
	wound_bonus = 0
	bare_wound_bonus = 20
	species_exception = list(/datum/species/kepori)
	var/force_wielded = 35

/obj/item/melee/axe/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/butchering, 100, 80, 0 , 'sound/weapons/bladeslice.ogg') //axes are not known for being precision butchering tools
	AddComponent(/datum/component/two_handed, force_unwielded = force, force_wielded = force_wielded, icon_wielded="[base_icon_state]_w")

/obj/item/melee/axe/update_icon_state()
	icon_state = "[base_icon_state]"
	return ..()

/obj/item/melee/axe/afterattack(atom/A, mob/user, proximity)
	. = ..()
	if(!proximity)
		return
	if(HAS_TRAIT(src, TRAIT_WIELDED)) //destroys windows and grilles in one hit
		if(istype(A, /obj/structure/window) || istype(A, /obj/structure/grille))
			var/obj/structure/W = A
			W.atom_destruction("axe")

/obj/item/melee/axe/fire
	name = "fire axe"
	desc = "Truly, the weapon of a madman. Who would think to fight fire with an axe?"
	icon_state = "fireaxe"
	base_icon_state = "fireaxe"
	slot_flags = ITEM_SLOT_BACK | ITEM_SLOT_SUITSTORE
	force_wielded = 35

/obj/item/melee/axe/bone  // Blatant imitation of the fireaxe, but made out of bone.
	name = "bone axe"
	desc = "A large, vicious axe crafted out of several sharpened bone plates and crudely tied together. Made of monsters, by killing monsters, for killing monsters."
	icon_state = "bone_axe"
	base_icon_state = "bone_axe"

/obj/item/melee/boarding_axe
	name = "boarding axe"
	desc = "A slab of sharpened plasteel with a treated wood handle, wrapped in green polymer. Hacks apart flesh and metal with equal ease."
	icon = 'icons/obj/weapon/axes/axe.dmi'
	lefthand_file = 'icons/mob/inhands/weapons/axes_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/axes_righthand.dmi'
	mob_overlay_icon = 'icons/mob/clothing/belt.dmi'
	world_file = 'icons/obj/weapon/axes/axe_world.dmi' //im an axe girl
	icon_state = "boarding_axe"
	item_state = "boarding_axe"
	base_icon_state = "boarding_axe"
	w_class = WEIGHT_CLASS_NORMAL
	slot_flags = ITEM_SLOT_BELT | ITEM_SLOT_SUITSTORE
	attack_cooldown = CLICK_CD_MELEE
	attack_verb = list("attacked", "chopped", "cleaved", "torn", "cut")
	hitsound = list('sound/weapons/melee/heavyaxe_hit1.ogg', 'sound/weapons/melee/heavyaxe_hit2.ogg')
	pickup_sound = 'sound/weapons/melee/heavy_pickup.ogg'
	sharpness = SHARP_EDGED
	force = 25
	armour_penetration = 10
	throwforce = 20
	demolition_mod = 2
	bare_wound_bonus = 10

/obj/item/melee/boarding_axe/titanium_hatchet
	name = "titanium hatchet"
	desc = "A design originating from Serenian hunters and popularized by Minutemen specialists. It's been widely adopted as a utility item since the 2nd Frontiersmen War, with modern updates improving usability."
	icon_state = "titanium_hatchet"
	item_state = "titanium_hatchet"
	base_icon_state = "titanium_hatchet"


/obj/item/melee/axe/frontiersmen_axe
	name = "hullpiercer axe"
	desc = "A terrifying combination of a bearded axe and an armor-piercing warpick made of reinforced sharpened plasteel. Most commonly wielded by the most deranged of Frontiersmen. Unless you're hopped up on just as many combat drugs as they are, you might struggle to wield this."
	icon_state = "frontiersmen_axe"
	base_icon_state = "frontiersmen_axe"
	slot_flags = ITEM_SLOT_BACK | ITEM_SLOT_SUITSTORE
	force = 15
	attack_cooldown = 15

	force_wielded = 40
	armour_penetration = 10
	wound_bonus = 25
	bare_wound_bonus = 15
	sharpness = SHARP_EDGED
	demolition_mod = 1.5
	attack_verb = list("chopped", "cleaved", "torn", "cut") // if you change this, change it in set_secondary_active() as well

	var/secondary_force = 25
	var/secondary_armour_penetration = 40 // get fucked lol
	var/secondary_wound_bonus = 25
	var/secondary_bare_wound_bonus = -10 // evil ass way of penetrating wound armor a bit
	var/secondary_sharpness = SHARP_POINTY
	var/secondary_demolition_mod = 4
	var/secondary_attack_verb = list("impaled", "gored", "pierced", "punctured")

	var/secondary_active = FALSE

/obj/item/melee/axe/frontiersmen_axe/Initialize()
	. = ..()
	desc += span_notice("\nYou could <b>right click</b> while wielding the axe to attack with the warpick.")

/obj/item/melee/axe/frontiersmen_axe/set_force_string()
	. = ..()
	if(HAS_TRAIT(src, TRAIT_WIELDED))
		force_string += " / very robust"

/obj/item/melee/axe/frontiersmen_axe/attack(mob/living/target_mob, mob/living/user, params)
	if(!HAS_TRAIT(src, TRAIT_WIELDED))
		return ..()

	var/list/click_parameters = params2list(params)

	if(LAZYACCESS(click_parameters, RIGHT_CLICK))
		set_secondary_active(user, TRUE)
	else if(secondary_active)
		set_secondary_active(user, FALSE)

	. = ..()

	set_secondary_active(user, FALSE)

	return

/obj/item/melee/axe/frontiersmen_axe/attack_obj(obj/O, mob/living/user, params)
	if(!HAS_TRAIT(src, TRAIT_WIELDED))
		return ..()

	var/list/click_parameters = params2list(params)

	if(LAZYACCESS(click_parameters, RIGHT_CLICK))
		set_secondary_active(user, TRUE)
	else if(secondary_active)
		set_secondary_active(user, FALSE)

	. = ..()

	set_secondary_active(user, FALSE)

	return

/obj/item/melee/axe/frontiersmen_axe/proc/set_secondary_active(mob/living/user, set_active = FALSE) // this might be evil
	if(set_active)
		force = secondary_force
		armour_penetration = secondary_armour_penetration
		wound_bonus = secondary_wound_bonus
		bare_wound_bonus = secondary_bare_wound_bonus
		sharpness = secondary_sharpness
		demolition_mod = secondary_demolition_mod
		attack_verb = secondary_attack_verb
	else
		force = initial(force_wielded)
		armour_penetration = initial(armour_penetration)
		wound_bonus = initial(wound_bonus)
		bare_wound_bonus = initial(bare_wound_bonus)
		sharpness = initial(sharpness)
		demolition_mod = initial(demolition_mod)
		attack_verb = list("chopped", "cleaved", "torn", "cut") // it doesn't work if I don't explicitly define it here. idk bro
