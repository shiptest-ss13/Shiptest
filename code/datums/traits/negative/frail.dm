/datum/quirk/frail
	name = "Frail"
	desc = "You have skin of paper and bones of glass! You suffer wounds much more easily than most."
	mob_traits = TRAIT_EASILY_WOUNDED
	quirk_flags = QUIRK_HUMAN_ONLY | QUIRK_NEGATIVE
	gain_text = span_danger("You feel frail.")
	lose_text = span_notice("You feel sturdy again.")
	medical_record_text = "Patient is absurdly easy to injure. Please take all due dilligence to avoid possible malpractice suits."
	int_cost_reduction = 1
