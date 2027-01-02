/datum/quirk/deafness
	name = "Deaf"
	desc = "You are incurably deaf. You can select USL for free."
	mob_traits = list(TRAIT_DEAF)
	quirk_flags = QUIRK_HUMAN_ONLY | QUIRK_NEGATIVE
	gain_text = span_danger("You can't hear anything.")
	lose_text = span_notice("You're able to hear again!")
	medical_record_text = "Patient's cochlear nerve is incurably damaged."
