/datum/quirk/mute
	name = "Mute"
	desc = "For some reason you are completely unable to speak. You can select USL for free."
	mob_traits = list(TRAIT_MUTE)
	quirk_flags = QUIRK_HUMAN_ONLY | QUIRK_NEGATIVE
	gain_text = span_danger("You find yourself unable to speak!")
	lose_text = span_notice("You feel a growing strength in your vocal chords.")
	medical_record_text = "The patient is unable to use their voice in any capacity."
