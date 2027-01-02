/obj/item/attachment/bayonet
	name = "bayonet"
	desc = "Stabby-Stabby"
	icon_state = "bayonet"
	item_state = "bayonet"
	lefthand_file = 'icons/mob/inhands/weapons/knifes_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/knifes_righthand.dmi'
	force = 18
	throwforce = 18
	pickup_sound =  'sound/items/handling/knife1_pickup.ogg'
	drop_sound = 'sound/items/handling/knife3_drop.ogg'
	hitsound = 'sound/weapons/bladeslice.ogg'
	attack_verb = list("slashed", "stabbed", "sliced", "torn", "ripped", "diced", "cut")
	sharpness = SHARP_POINTY
	item_flags = parent_type::item_flags | FINESSE_WEAPON
	attack_cooldown = LIGHT_WEAPON_CD
	embedding = list("pain_mult" = 4, "embed_chance" = 35, "fall_chance" = 10)
	slot = ATTACHMENT_SLOT_MUZZLE

	pixel_shift_x = 1
	pixel_shift_y = 4
	spread_mod = 1
	wield_delay = 0.1 SECONDS

/obj/item/attachment/bayonet/on_preattack(obj/item/gun/gun, atom/target, mob/living/user, list/params)
	if(user.a_intent == INTENT_HARM && user.CanReach(target, src, TRUE))
		melee_attack_chain(user, target, params)
		return COMPONENT_NO_ATTACK

