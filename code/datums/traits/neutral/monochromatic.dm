/datum/quirk/monochromatic
	name = "Monochromacy"
	desc = "You suffer from full colorblindness, and perceive nearly the entire world in blacks and whites."
	medical_record_text = "Patient is afflicted with almost complete color blindness."
	quirk_flags = QUIRK_HUMAN_ONLY | QUIRK_NEGATIVE

/datum/quirk/monochromatic/add()
	quirk_holder.add_client_colour(/datum/client_colour/monochrome/blind/permanent)

/datum/quirk/monochromatic/remove()
	if(quirk_holder)
		quirk_holder.remove_client_colour(/datum/client_colour/monochrome/blind/permanent)
