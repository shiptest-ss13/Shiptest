/datum/skill/hand_to_hand
	name = "Unarmed Proficiency"
	desc = "Proficiency in hand-to-hand combat. Your punches no longer miss, inflict more consistent damage, and use Finesse instead of Strength if it's higher."
	category = SKILL_CAT_COMBAT
	traits = list(TRAIT_PERFECT_ATTACKER)
	ability_costs = list(
		ABILITY_STR = 2,
		ABILITY_FIN = 3,
	)
