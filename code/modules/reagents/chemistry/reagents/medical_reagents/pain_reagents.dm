/* Tramal - low power and lasts over a long period of time. Space Ibuprofen
** Morphine - Medium intensity and less duration. Makes you sleepy.
** Dimorlin - high intensity low duration. Analgesia
** Miner's Salve - High intensity with some
*/

/datum/reagent/medicine/tramal
	name = "Tramal"
	description = "A low intensity, high duration painkiller. Causes slight drowiness in extended use."
	reagent_state = LIQUID
	color = "#34eeee"
	metabolization_rate = 0.2 * REAGENTS_METABOLISM
	overdose_threshold = 35

/datum/reagent/medicine/tramal/on_mob_metabolize(mob/living/L)
	..()
	ADD_TRAIT(L, TRAIT_PAIN_RESIST, type)

/datum/reagent/medicine/tramal/on_mob_end_metabolize(mob/living/L)
	REMOVE_TRAIT(L, TRAIT_PAIN_RESIST, type)
	REMOVE_TRAIT(L, TRAIT_PINPOINT_EYES, type)
	..()

/datum/reagent/medicine/tramal/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	if(current_cycle >= 5)
		SEND_SIGNAL(M, COMSIG_ADD_MOOD_EVENT, "numb", /datum/mood_event/narcotic_light, name)
	switch(current_cycle)
		if(375) // more than 30 units makes you sleepy
			to_chat(M, span_warning("You feel drowsy..."))
		if(376 to INFINITY)
			M.drowsyness += 0.5 * seconds_per_tick
	..()

/datum/reagent/medicine/tramal/overdose_start(mob/living/M)
	. = ..()
	ADD_TRAIT(M, TRAIT_PINPOINT_EYES, type)

/datum/reagent/medicine/tramal/overdose_process(mob/living/M, seconds_per_tick, times_fired)
	if(SPT_PROB(17, seconds_per_tick))
		M.set_timed_status_effect(4 SECONDS * REM, /datum/status_effect/jitter, only_if_higher = TRUE)
		M.set_timed_status_effect(4 SECONDS * REM, /datum/status_effect/dizziness, only_if_higher = TRUE)
	..()

/datum/reagent/medicine/morphine
	name = "Morphine"
	description = "A painkiller that allows the patient to move at full speed even in bulky objects. Causes drowsiness and eventually unconsciousness in high doses. Overdose will cause a variety of effects, ranging from minor to lethal."
	reagent_state = LIQUID
	color = "#A9FBFB"
	metabolization_rate = 0.5 * REAGENTS_METABOLISM
	overdose_threshold = 30

/datum/reagent/medicine/morphine/on_mob_metabolize(mob/living/L)
	..()
	ADD_TRAIT(L, TRAIT_PAIN_RESIST, type)
	L.add_movespeed_mod_immunities(type, /datum/movespeed_modifier/damage_slowdown)
	if(ishuman(L))
		var/mob/living/carbon/human/drugged = L
		drugged.physiology.damage_resistance += 5
		drugged.impact_effect /= 2

/datum/reagent/medicine/morphine/on_mob_end_metabolize(mob/living/L)
	REMOVE_TRAIT(L, TRAIT_PAIN_RESIST, type)
	REMOVE_TRAIT(L, TRAIT_PINPOINT_EYES, type)
	L.remove_movespeed_mod_immunities(type, /datum/movespeed_modifier/damage_slowdown)
	if(ishuman(L))
		var/mob/living/carbon/human/drugged = L
		drugged.physiology.damage_resistance -= 5
		drugged.impact_effect *= 2
	..()

/datum/reagent/medicine/morphine/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	if(current_cycle >= 5)
		SEND_SIGNAL(M, COMSIG_ADD_MOOD_EVENT, "numb", /datum/mood_event/narcotic_medium, name)
	switch(current_cycle)
		if(50) // more than 10 units makes you sleepy
			to_chat(M, span_warning("You start to feel tired..."))
		if(51 to 74)
			M.drowsyness += 0.5 * seconds_per_tick
		if(75 to INFINITY)
			M.Sleeping(20 * seconds_per_tick) // honk mimimi
			. = 1
	..()

/datum/reagent/medicine/morphine/overdose_start(mob/living/M)
	. = ..()
	ADD_TRAIT(M, TRAIT_PINPOINT_EYES, type)

/datum/reagent/medicine/morphine/overdose_process(mob/living/M, seconds_per_tick, times_fired)
	if(SPT_PROB(17, seconds_per_tick))
		M.drop_all_held_items()
		M.set_timed_status_effect(4 SECONDS * REM, /datum/status_effect/jitter, only_if_higher = TRUE)
		M.set_timed_status_effect(4 SECONDS * REM, /datum/status_effect/dizziness, only_if_higher = TRUE)
	..()

/datum/reagent/medicine/dimorlin
	name = "Dimorlin"
	description = "A powerful opiate-derivative analgesiac. Extremely habit forming"
	reagent_state = LIQUID
	color = "#71adad"
	metabolization_rate = 0.4 * REAGENTS_METABOLISM
	overdose_threshold = 15

/datum/reagent/medicine/dimorlin/on_mob_metabolize(mob/living/L)
	..()
	ADD_TRAIT(L, TRAIT_ANALGESIA, type)
	if(iscarbon(L))
		var/mob/living/carbon/C = L
		C.set_screwyhud(SCREWYHUD_HEALTHY)
	L.add_movespeed_mod_immunities(type, /datum/movespeed_modifier/damage_slowdown)
	if(ishuman(L))
		var/mob/living/carbon/human/drugged = L
		drugged.physiology.damage_resistance += 15
		drugged.impact_effect /= 4

/datum/reagent/medicine/dimorlin/on_mob_end_metabolize(mob/living/L)
	REMOVE_TRAIT(L, TRAIT_ANALGESIA, type)
	REMOVE_TRAIT(L, TRAIT_PINPOINT_EYES, type)
	if(iscarbon(L))
		var/mob/living/carbon/C = L
		C.set_screwyhud(SCREWYHUD_NONE)
	L.remove_movespeed_mod_immunities(type, /datum/movespeed_modifier/damage_slowdown)
	if(ishuman(L))
		var/mob/living/carbon/human/drugged = L
		drugged.physiology.damage_resistance -= 15
		drugged.impact_effect *= 4
	..()

/datum/reagent/medicine/dimorlin/on_mob_life(mob/living/carbon/C, seconds_per_tick, times_fired)
	C.set_screwyhud(SCREWYHUD_HEALTHY)
	if(current_cycle >= 3)
		SEND_SIGNAL(C, COMSIG_ADD_MOOD_EVENT, "numb", /datum/mood_event/narcotic_heavy, name)
	..()

/datum/reagent/medicine/dimorlin/overdose_start(mob/living/M)
	. = ..()
	ADD_TRAIT(M, TRAIT_PINPOINT_EYES, type)

/datum/reagent/medicine/dimorlin/overdose_process(mob/living/M, seconds_per_tick, times_fired)
	if(SPT_PROB(17, seconds_per_tick))
		M.losebreath++
		M.adjustOxyLoss(4, 0)
	if(SPT_PROB(10, seconds_per_tick))
		M.AdjustUnconscious(20)
	if(SPT_PROB(2.5, seconds_per_tick))
		M.adjustOrganLoss(ORGAN_SLOT_EYES, 5)
	..()

/datum/reagent/medicine/mine_salve
	name = "Miner's Salve"
	description = "A powerful painkiller. Restores bruising and burns in addition to making the patient believe they are fully healed."
	reagent_state = LIQUID
	color = "#6D6374"
	metabolization_rate = 0.4 * REAGENTS_METABOLISM

/datum/reagent/medicine/mine_salve/on_mob_life(mob/living/carbon/C, seconds_per_tick, times_fired)
	C.set_screwyhud(SCREWYHUD_HEALTHY)
	C.adjustBruteLoss(-0.125 * REM * seconds_per_tick, 0)
	C.adjustFireLoss(-0.125 * REM * seconds_per_tick, 0)
	..()
	return TRUE

/datum/reagent/medicine/mine_salve/expose_mob(mob/living/M, method=TOUCH, reac_volume, show_message = 1)
	if(iscarbon(M) && M.stat != DEAD)
		if(method in list(INGEST, VAPOR, INJECT))
			M.adjust_nutrition(-5)
			if(show_message)
				to_chat(M, span_warning("Your stomach feels empty and cramps!"))
		else
			var/mob/living/carbon/C = M
			for(var/s in C.surgeries)
				var/datum/surgery/S = s
				S.speed_modifier = max(0.1, S.speed_modifier)

			if(show_message)
				to_chat(M, span_danger("You feel your wounds fade away to nothing!") )
	..()

/datum/reagent/medicine/mine_salve/on_mob_metabolize(mob/living/L)
	..()
	ADD_TRAIT(L, TRAIT_ANALGESIA, type)
	if(iscarbon(L))
		var/mob/living/carbon/C = L
		C.set_screwyhud(SCREWYHUD_HEALTHY)

/datum/reagent/medicine/mine_salve/on_mob_end_metabolize(mob/living/M)
	if(iscarbon(M))
		var/mob/living/carbon/N = M
		REMOVE_TRAIT(N, TRAIT_ANALGESIA, type)
		N.set_screwyhud(SCREWYHUD_NONE)
	..()


/datum/reagent/medicine/carfencadrizine
	name = "Carfencadrizine"
	description = "A highly potent synthetic painkiller held in a suspension of stimulating agents. Allows people to keep moving long beyond when they should stop."
	color = "#859480"
	overdose_threshold = 8
	metabolization_rate = 0.1

/datum/reagent/medicine/carfencadrizine/on_mob_metabolize(mob/living/L)
	. = ..()
	ADD_TRAIT(L, TRAIT_HARDLY_WOUNDED, /datum/reagent/medicine/carfencadrizine)
	ADD_TRAIT(L, TRAIT_PINPOINT_EYES, type)
	ADD_TRAIT(L, TRAIT_NOSOFTCRIT, type)
	ADD_TRAIT(L, TRAIT_NOHARDCRIT, type)

/datum/reagent/medicine/carfencadrizine/on_mob_end_metabolize(mob/living/L)
	. = ..()
	REMOVE_TRAIT(L, TRAIT_HARDLY_WOUNDED, /datum/reagent/medicine/carfencadrizine)
	REMOVE_TRAIT(L, TRAIT_PINPOINT_EYES, type)
	REMOVE_TRAIT(L, TRAIT_NOSOFTCRIT, type)
	REMOVE_TRAIT(L, TRAIT_NOHARDCRIT, type)

/datum/reagent/medicine/carfencadrizine/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	if(current_cycle >= 3)
		SEND_SIGNAL(M, COMSIG_ADD_MOOD_EVENT, "numb", /datum/mood_event/narcotic_heavy, name)

	if(M.health <= M.crit_threshold)
		if(SPT_PROB(10, seconds_per_tick))
			M.adjustOrganLoss(ORGAN_SLOT_HEART, 2 * seconds_per_tick)
		if(SPT_PROB(20, seconds_per_tick))
			M.playsound_local(get_turf(M), 'sound/health/slowbeat2.ogg', 40,0, channel = CHANNEL_HEARTBEAT, use_reverb = FALSE)
	..()

/datum/reagent/medicine/carfencadrizine/overdose_process(mob/living/M, seconds_per_tick, times_fired)
	if(SPT_PROB(33, seconds_per_tick))
		M.losebreath++
		M.adjustOxyLoss(4, 0)
	if(SPT_PROB(20, seconds_per_tick))
		M.AdjustUnconscious(20)
	if(SPT_PROB(10, seconds_per_tick))
		M.adjustOrganLoss(ORGAN_SLOT_EYES, 1.5 * seconds_per_tick)
		M.adjustOrganLoss(ORGAN_SLOT_LUNGS, 3.5 * seconds_per_tick)
	..()

// SURGICAL ANESTHETIC //
// Stuns and painkills you for a short time IF it is injected while some is already in your system. Use an IV drip.
/datum/reagent/medicine/surgical_anesthetic
	name = "Dexacaine"
	description = "An advanced anesthetic typically used for surgery. Completely deadens pain while retaining patient consciousness, though it does immobilize them for the duration. The anesthetic wears off almost as quickly as it sets in, requiring a constant drip-feed injection during an operation. Overdosing causes nausea and vomiting."
	metabolization_rate = 0.05
	overdose_threshold = 5 // won't build up if applied properly
	color = "#222222"
	var/painkill_ticks_remaining = 0

/datum/reagent/medicine/surgical_anesthetic/expose_mob(mob/living/carbon/patient, method = TOUCH, reac_volume)
	if(!istype(patient))
		return

	// if we already have some in us and we get injected - stun and apply painkiller
	if(method == INJECT && patient.reagents.get_reagent_amount(type) - reac_volume > 0)
		if(!patient.IsParalyzed())
			to_chat(patient, span_notice("Your body goes completely numb..."))
		patient.Paralyze(10 SECONDS)
		patient.reagents.get_reagent(type).painkill_ticks_remaining = 5 // absolutely horrid darling
	..()

/datum/reagent/medicine/surgical_anesthetic/on_mob_metabolize(mob/living/patient)
	..()
	patient.add_movespeed_modifier(/datum/movespeed_modifier/reagent/surgical_anesthetic)
	if(iscarbon(patient))
		var/mob/living/carbon/carbon_patient = patient
		carbon_patient.set_screwyhud(SCREWYHUD_HEALTHY)

/datum/reagent/medicine/surgical_anesthetic/on_mob_end_metabolize(mob/living/patient)
	patient.remove_movespeed_modifier(/datum/movespeed_modifier/reagent/surgical_anesthetic)
	REMOVE_TRAIT(patient, TRAIT_ANALGESIA, type)
	if(iscarbon(patient))
		var/mob/living/carbon/carbon_patient = patient
		carbon_patient.set_screwyhud(SCREWYHUD_NONE)
	..()

/datum/reagent/medicine/surgical_anesthetic/on_mob_life(mob/living/carbon/patient, seconds_per_tick, times_fired)
	// good for pain, bad for speaking
	if(patient.slurring < 3)
		patient.slurring += 3

	// if we've had an injection in the last five ticks, give painkiller
	if(painkill_ticks_remaining > 0)
		ADD_TRAIT(patient, TRAIT_ANALGESIA, type)
		painkill_ticks_remaining--
	else
		if(HAS_TRAIT_FROM(patient, TRAIT_ANALGESIA, type))
			to_chat(patient, span_notice("You feel sensation returning to your limbs..."))
		REMOVE_TRAIT(patient, TRAIT_ANALGESIA, type)

	// prevents you from overdosing if it's drip fed really slow
	if(volume > overdose_threshold - 1)
		holder.remove_reagent(type, 0.5)
	..()

/datum/reagent/medicine/surgical_anesthetic/overdose_start(mob/living/overdoser)
	. = ..()
	metabolization_rate = 0.5 // let's not be too evil, yeah?

/datum/reagent/medicine/surgical_anesthetic/overdose_process(mob/living/overdoser, seconds_per_tick, times_fired)
	overdoser.adjust_disgust(rand(30, 75)) // bleeehhhh
	..()
