/datum/quirk/blindness
	name = "Blind"
	desc = "You are completely blind, nothing can counteract this. Refunds 4 INT from your total skill costs."
	gain_text = span_danger("You can't see anything.")
	lose_text = span_notice("You miraculously gain back your vision.")
	medical_record_text = "Patient has permanent blindness."
	quirk_flags = parent_type::quirk_flags | QUIRK_CHANGES_APPEARANCE | QUIRK_NEGATIVE
	int_cost_reduction = 4

/datum/quirk/blindness/add()
	quirk_holder.become_blind(ROUNDSTART_TRAIT)

/datum/quirk/blindness/on_spawn()
	var/mob/living/carbon/human/H = quirk_holder
	var/obj/item/clothing/glasses/blindfold/white/B = new(get_turf(H))
	B.item_flags |= PRESERVE_THROUGH_OUTFITS
	if(!H.equip_to_slot_if_possible(B, ITEM_SLOT_EYES, bypass_equip_delay_self = TRUE)) //if you can't put it on the user's eyes, put it in their hands, otherwise put it on their eyes
		H.put_in_hands(B)
	H.regenerate_icons()
