/datum/skill/tail_attack
	name = "Tail Whip"
	desc = "You're adept at using your tail as a weapon. In combat, Right Click will perform a tail whip attack, dealing damage with a high chance to knock down weakened targets. Requires a Sarathi or Vox tail."
	category = SKILL_CAT_COMBAT
	ability_costs = list(
		ABILITY_STR = 1,
		ABILITY_FIN = 4,
	)

/datum/skill/tail_attack/can_select(datum/preferences/user_pref)
	var/obj/item/bodypart/tail/user_tail = user_pref.custom_limbs[BODY_ZONE_TAIL]
	if(user_tail == PROSTHETIC_NONE)
		return FALSE // no tail !
	if(!ispath(user_pref.custom_limbs[BODY_ZONE_TAIL]))
		user_tail = user_pref.pref_species.species_limbs[BODY_ZONE_TAIL]
	if(!user_tail)
		return FALSE
	if(!user_tail::weaponized)
		return FALSE
	return ..()

/datum/skill/tail_attack/on_apply(mob/living/carbon/human/skilled)
	. = ..()
	skilled.AddElement(/datum/element/tail_attack)

/datum/skill/tail_attack/on_remove(mob/living/carbon/human/skilled)
	skilled.RemoveElement(/datum/element/tail_attack)
	return ..()
