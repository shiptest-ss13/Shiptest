/datum/quirk/nearsighted //t. errorage
	name = "Nearsighted"
	desc = "You are nearsighted without prescription glasses, but spawn with a pair. Perception is reduced by 3 while not wearing them and increased by 1 when you are."
	gain_text = span_danger("Things far away from you start looking blurry.")
	lose_text = span_notice("You start seeing faraway things normally again.")
	medical_record_text = "Patient requires prescription glasses in order to counteract nearsightedness."
	quirk_flags = parent_type::quirk_flags | QUIRK_CHANGES_APPEARANCE | QUIRK_NEGATIVE
	var/obj/item/glasses
	var/where

/datum/quirk/nearsighted/add()
	RegisterSignal(quirk_holder, SIGNAL_ADDTRAIT(TRAIT_CORRECTED_VISION), PROC_REF(on_correct_vision))
	RegisterSignal(quirk_holder, SIGNAL_REMOVETRAIT(TRAIT_CORRECTED_VISION), PROC_REF(on_uncorrect_vision))
	quirk_holder.adjust_ability(ABILITY_PER, 1)
	if(!HAS_TRAIT(quirk_holder, TRAIT_CORRECTED_VISION))
		on_uncorrect_vision()

/datum/quirk/nearsighted/remove()
	if(!HAS_TRAIT(quirk_holder, TRAIT_CORRECTED_VISION))
		on_correct_vision()
	UnregisterSignal(quirk_holder, list(SIGNAL_ADDTRAIT(TRAIT_CORRECTED_VISION), SIGNAL_REMOVETRAIT(TRAIT_CORRECTED_VISION)))
	quirk_holder.adjust_ability(ABILITY_PER, -1)

/datum/quirk/nearsighted/proc/on_correct_vision()
	SIGNAL_HANDLER
	quirk_holder.cure_nearsighted(ROUNDSTART_TRAIT)

/datum/quirk/nearsighted/proc/on_uncorrect_vision()
	SIGNAL_HANDLER
	quirk_holder.become_nearsighted(ROUNDSTART_TRAIT)

/datum/quirk/nearsighted/on_spawn()
	var/mob/living/carbon/human/H = quirk_holder
	var/obj/item/glasses_type

	glasses_type = /obj/item/clothing/glasses/regular
	glasses = new glasses_type(get_turf(quirk_holder))
	glasses.item_flags |= PRESERVE_THROUGH_OUTFITS

	var/list/slots = list(
		"on your face, silly!" = ITEM_SLOT_EYES,
		"in your left pocket." = ITEM_SLOT_LPOCKET,
		"in your right pocket." = ITEM_SLOT_RPOCKET,
		"in your backpack." = ITEM_SLOT_BACKPACK,
		"in your hands." = ITEM_SLOT_HANDS
	)
	where = H.equip_in_one_of_slots(glasses, slots, FALSE) || "at your feet, don't drop them next time!"

/datum/quirk/nearsighted/post_add()
	if(where == "in your backpack.")
		var/mob/living/carbon/human/H = quirk_holder
		SEND_SIGNAL(H.back, COMSIG_TRY_STORAGE_SHOW, H)

	to_chat(quirk_holder, span_notice("There is a pair of prescription glasses [where] Keep them safe and clean! It's unlikely there are any spares."))
