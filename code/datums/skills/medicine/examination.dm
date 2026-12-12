/datum/skill/examination
	name = "Examination"
	desc = "You don't need the help of a HUD to evaluate the state of your patients. When examining a person, you see much more detail about their health."
	category = SKILL_CAT_MEDICINE
	ability_costs = list(
		ABILITY_PER = 4,
	)

/datum/skill/examination/on_apply(mob/living/carbon/human/skilled)
	. = ..()
	RegisterSignal(skilled, COMSIG_MOB_EXAMINE_HUMAN, PROC_REF(on_examine))

/datum/skill/examination/on_remove(mob/living/carbon/human/skilled)
	UnregisterSignal(skilled, COMSIG_MOB_EXAMINE_HUMAN)
	return ..()

/datum/skill/examination/proc/on_examine(mob/living/user, mob/living/carbon/human/patient, list/examine_msg)
	SIGNAL_HANDLER
	if(patient.mob_biotypes & MOB_ROBOTIC)
		return // that's for the mechanic to know
	var/they = patient.p_they()
	var/use_s = patient.p_s()

	// Damage
	if(patient.getOxyLoss() >= 10)
		examine_msg += "[they] seem[use_s] winded.\n" // needs work
	if(patient.getToxLoss() >= 10)
		examine_msg += "[they] seem[use_s] sickly.\n" // needs work

	// Disabilities
	if(patient.is_blind())
		examine_msg += "[they] appear[use_s] to be staring off into space.\n"
	if(HAS_TRAIT(patient, TRAIT_DEAF))
		examine_msg += "[they] appear[use_s] to not be responding to noises.\n"

	// Organ Problems
	var/obj/item/organ/liver/dier = patient.getorganslot(ORGAN_SLOT_LIVER)
	if(isnull(dier) || (dier.organ_flags & ORGAN_FAILING))
		examine_msg += "<b>[patient.p_their()] skin is turning yellow!</b>"
	var/obj/item/organ/lungs/lungs = patient.getorganslot(ORGAN_SLOT_LUNGS)
	if(isnull(lungs) || lungs.received_pressure_mult <= 0 || (lungs.organ_flags & ORGAN_FAILING))
		examine_msg += "<b>[they] [patient.p_are()]n't breathing!</b>"
	else
		switch(lungs.received_pressure_mult)
			if(0 to 0.3)
				examine_msg += "[they] [patient.p_are()] is hardly breathing at all!"
			if(0.3 to 0.7)
				examine_msg += "[they] [patient.p_are()] is struggling for every breath."
			if(0.7 to 0.95)
				examine_msg += "[patient.p_their()] breathing is labored."
	to_chat(user, "asjhfkjsdgh")
