
/obj/item/melee/sword/sabre
	name = "officer's sabre"
	desc = "An elegant weapon, its monomolecular edge is capable of cutting through flesh and bone with ease."
	icon_state = "sabre"
	item_state = "sabre"
	force = 25
	throwforce = 10
	block_chance = 30
	armour_penetration = 75
	wound_bonus = 10
	bare_wound_bonus = 25
	item_flags = parent_type::item_flags | FINESSE_WEAPON
	attack_verb = list("slashed", "cut")
	hitsound = 'sound/weapons/rapierhit.ogg'
	custom_materials = list(/datum/material/iron = 1000)

/obj/item/melee/sword/sabre/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/riposte, on_riposte = CALLBACK(src, PROC_REF(do_riposte)), extra_examine = "A successful counter will <b>disarm</b> your opponent.")

/obj/item/melee/sword/sabre/calculate_damage(mob/living/user)
	if(force == 0)
		return 0
	return force + user.get_ability_modifier(ABILITY_FIN)

/obj/item/melee/sword/sabre/proc/do_riposte(mob/living/user, mob/living/target, attack_type)
	var/obj/item/disarmed = target.get_active_held_item()
	if(disarmed)
		disarmed.dropped(target, TRUE)
		disarmed.forceMove(disarmed.drop_location())
		target.visible_message(
			span_warning("[target]'s [disarmed] falls to the ground!"),
			span_userdanger("[user]'s counterattack knocks [disarmed] out of your hand!"),
		)
	else if(iscarbon(target))
		var/mob/living/carbon/victim = target
		var/severity = pick(list(
			WOUND_SEVERITY_MODERATE,
			WOUND_SEVERITY_MODERATE,
			WOUND_SEVERITY_SEVERE,
			WOUND_SEVERITY_SEVERE,
			WOUND_SEVERITY_CRITICAL,
		))
		victim.cause_wound_of_type_and_severity(WOUND_SLASH, victim.get_active_hand(), severity)

/obj/item/melee/sword/sabre/on_enter_storage(datum/component/storage/concrete/S)
	var/obj/item/storage/belt/sabre/B = S.real_location()
	if(istype(B))
		playsound(B, 'sound/items/sheath.ogg', 25, TRUE)

/obj/item/melee/sword/sabre/solgov
	name = "solarian sabre"
	desc = "A refined ceremonial blade often given to soldiers and high ranking officials of SolGov."
	icon_state = "sabresolgov"
	item_state = "sabresolgov"

/obj/item/melee/sword/sabre/pgf
	name = "\improper boarding cutlass"
	desc = "When beam and bullet puncture the hull, a trustworthy blade will carry you through the fight"
	icon_state = "pgf-sabre"
	block_chance = 15
	force = 28
	demolition_mod = 1.25
	attack_cooldown = 6
