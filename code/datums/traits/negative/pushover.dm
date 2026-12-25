/datum/quirk/pushover
	name = "Pushover"
	desc = "Your first instinct is always to let people push you around. Resisting out of grabs will take conscious effort."
	mob_traits = list(TRAIT_GRABWEAKNESS)
	quirk_flags = QUIRK_HUMAN_ONLY | QUIRK_NEGATIVE
	gain_text = span_danger("You feel like a pushover.")
	lose_text = span_notice("You feel like standing up for yourself.")
	medical_record_text = "Patient presents a notably unassertive personality and is easy to manipulate."
