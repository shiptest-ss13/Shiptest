//reagents relating to status effects
//i.e. jitter, drunk, dizzy

//I consider disease a status
/datum/reagent/medicine/antibiotic
	name = "Broad-spectrum antibiotics"
	description = "Broad-spectrum antibiotics will prevent a patient from conventionally spreading any diseases they are currently infected with."
	color = "#E1F2E6"
	metabolization_rate = 0.1 * REAGENTS_METABOLISM

/datum/reagent/medicine/mutadone
	name = "Mutadone"
	description = "Removes jitteriness and restores genetic defects."
	color = "#5096C8"
	taste_description = "acid"

/datum/reagent/medicine/mutadone/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	M.adjust_timed_status_effect(-100 SECONDS * REM, STATUS_EFFECT_JITTER)
	if(M.has_dna())
		M.dna.remove_all_mutations(list(MUT_NORMAL, MUT_EXTRA), TRUE)
	if(!QDELETED(M)) //We were a monkey, now a human
		..()

/datum/reagent/medicine/antihol
	name = "Antihol"
	description = "Purges alcoholic substance from the patient's body and eliminates its side effects."
	color = "#00B4C8"
	taste_description = "raw egg"

/datum/reagent/medicine/antihol/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	M.remove_status_effect(STATUS_EFFECT_DIZZY)
	M.drowsyness = 0
	M.slurring = 0
	M.confused = 0
	M.reagents.remove_all_type(/datum/reagent/consumable/ethanol, 3*REM, 0, 1)
	M.adjustToxLoss(-0.1 * REM * seconds_per_tick, 0)
	if(ishuman(M))
		var/mob/living/carbon/human/H = M
		H.adjust_drunk_effect(-5 * seconds_per_tick)
	..()
	. = 1

/datum/reagent/medicine/diphenhydramine
	name = "Diphenhydramine"
	description = "Rapidly purges the body of Histamine and reduces jitteriness. Slight chance of causing drowsiness."
	reagent_state = LIQUID
	color = "#64FFE6"
	metabolization_rate = 0.5 * REAGENTS_METABOLISM

/datum/reagent/medicine/diphenhydramine/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	if(SPT_PROB(5, seconds_per_tick))
		M.drowsyness += 0.5 * seconds_per_tick
	M.adjust_timed_status_effect(-12 SECONDS, STATUS_EFFECT_JITTER)
	holder.remove_reagent(/datum/reagent/toxin/histamine,3)
	M.adjust_disgust(-3 * REM * seconds_per_tick)
	..()

// Diphenhydramine can be upgraded into Dimenhydrinate, less good against allergens but better against nausea
/datum/reagent/medicine/dimenhydrinate
	name = "Dimenhydrinate"
	description = "Helps combat nausea and motion sickness."
	reagent_state = LIQUID
	color = "#98ffee"
	metabolization_rate = 0.5 * REAGENTS_METABOLISM

/datum/reagent/medicine/dimenhydrinate/on_mob_life(mob/living/carbon/metabolizer, seconds_per_tick, times_fired)
	. = ..()
	metabolizer.adjust_disgust(-8 * REM * seconds_per_tick)
	if(metabolizer.nutrition > NUTRITION_LEVEL_FULL - 25) // Boosts hunger to a bit, assuming you've been vomiting
		metabolizer.adjust_nutrition(2 * HUNGER_FACTOR * REM * seconds_per_tick)

// Good against nausea, easier to make than Dimenhydrinate
/datum/reagent/medicine/ondansetron
	name = "Ondansetron"
	description = "Prevents nausea and vomiting."
	reagent_state = LIQUID
	color = "#74d3ff"
	metabolization_rate = 0.5 * REAGENTS_METABOLISM

/datum/reagent/medicine/ondansetron/on_mob_life(mob/living/carbon/metabolizer, seconds_per_tick, times_fired)
	. = ..()
	if(SPT_PROB(8, seconds_per_tick))
		metabolizer.drowsyness++
	if(SPT_PROB(15, seconds_per_tick) && metabolizer.get_bodypart_pain(BODY_ZONE_HEAD) <= PAIN_HEAD_MAX / 4)
		metabolizer.cause_pain(BODY_ZONE_HEAD, 4)
	metabolizer.adjust_disgust(-10 * REM * seconds_per_tick)

/datum/reagent/medicine/haloperidol
	name = "Haloperidol"
	description = "Increases depletion rates for most stimulating/hallucinogenic drugs. Reduces druggy effects and jitteriness. Severe stamina regeneration penalty, causes drowsiness. Small chance of brain damage."
	reagent_state = LIQUID
	color = "#27870a"
	metabolization_rate = 0.4 * REAGENTS_METABOLISM

/datum/reagent/medicine/haloperidol/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	for(var/datum/reagent/drug/R in M.reagents.reagent_list)
		M.reagents.remove_reagent(R.type, 2.5 * seconds_per_tick)
	M.drowsyness += 1 * seconds_per_tick
	if(M.get_timed_status_effect_duration(STATUS_EFFECT_JITTER) >= 6 SECONDS)
		M.adjust_timed_status_effect(-6 SECONDS * REM, STATUS_EFFECT_JITTER)
	if (M.hallucination >= 5)
		M.hallucination -= 2.5 * seconds_per_tick
	if(SPT_PROB(10, seconds_per_tick))
		M.adjustOrganLoss(ORGAN_SLOT_BRAIN, 0.5 * REM * seconds_per_tick, 50)
	M.adjustStaminaLoss(1.25 * REM * seconds_per_tick, 0)
	..()
	return TRUE

/datum/reagent/medicine/modafinil
	name = "Modafinil"
	description = "Long-lasting sleep suppressant that very slightly reduces stun and knockdown times. Overdosing has horrendous side effects and deals lethal oxygen damage, will knock you unconscious if not dealt with."
	reagent_state = LIQUID
	color = "#BEF7D8" // palish blue white
	metabolization_rate = 0.1 * REAGENTS_METABOLISM
	overdose_threshold = 20 // with the random effects this might be awesome or might kill you at less than 10u (extensively tested)
	taste_description = "salt" // it actually does taste salty
	var/overdose_progress = 0 // to track overdose progress

/datum/reagent/medicine/modafinil/on_mob_metabolize(mob/living/M)
	ADD_TRAIT(M, TRAIT_SLEEPIMMUNE, type)
	..()

/datum/reagent/medicine/modafinil/on_mob_end_metabolize(mob/living/M)
	REMOVE_TRAIT(M, TRAIT_SLEEPIMMUNE, type)
	..()

/datum/reagent/medicine/modafinil/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	if(!overdosed) // We do not want any effects on OD
		overdose_threshold = overdose_threshold + rand(-10,10)/10 // for extra fun
		M.AdjustAllImmobility(-5)
		M.adjustStaminaLoss(-0.25 * REM * seconds_per_tick, 0)
		M.adjust_timed_status_effect(2 SECONDS * REM, STATUS_EFFECT_JITTER, max_duration = 20 SECONDS)
		metabolization_rate = 0.01 * REM * rand(5,20) // randomizes metabolism between 0.02 and 0.08 per tick
		. = TRUE
	..()

/datum/reagent/medicine/modafinil/overdose_start(mob/living/M)
	to_chat(M, span_userdanger("You feel awfully out of breath and jittery!"))
	metabolization_rate = 0.025 * REM // sets metabolism to 0.01 per tick on overdose

/datum/reagent/medicine/modafinil/on_mob_life(mob/living/carbon/metabolizer, delta_time, times_fired)
	if(!overdosed) // We do not want any effects on OD
		overdose_threshold = overdose_threshold + ((rand(-10, 10) / 10) * REM * delta_time) // for extra fun
		metabolizer.AdjustAllImmobility(-5 * REM * delta_time)
		metabolizer.adjustStaminaLoss(-0.5 * REM * delta_time, 0)
		metabolizer.adjust_timed_status_effect(1 SECONDS, STATUS_EFFECT_JITTER)
		metabolization_rate = 0.005 * REAGENTS_METABOLISM * rand(5, 20) // randomizes metabolism between 0.02 and 0.08 per second
		. = TRUE
	..()

/datum/reagent/medicine/modafinil/overdose_start(mob/living/M)
	to_chat(M, "<span class='userdanger'>You feel awfully out of breath and jittery!</span>")
	metabolization_rate = 0.025 * REAGENTS_METABOLISM // sets metabolism to 0.005 per second on overdose

/datum/reagent/medicine/modafinil/overdose_process(mob/living/M, seconds_per_tick, times_fired)
	overdose_progress++
	switch(overdose_progress)
		if(1 to 40)
			M.adjust_timed_status_effect(4 SECONDS, STATUS_EFFECT_JITTER)
			M.stuttering = min(M.stuttering + (1 * REM * seconds_per_tick), 10)
			M.adjust_timed_status_effect(4 SECONDS, STATUS_EFFECT_DIZZY)
			if(SPT_PROB(30, seconds_per_tick))
				M.losebreath++
		if(41 to 80)
			M.adjustOxyLoss(0.1 * REM * seconds_per_tick, 0)
			M.adjustStaminaLoss(0.1 * REM * seconds_per_tick, 0)
			M.adjust_timed_status_effect(10 SECONDS, STATUS_EFFECT_JITTER)
			M.stuttering = min(M.stuttering + (1 * REM * seconds_per_tick), 20)
			M.adjust_timed_status_effect(10 SECONDS, STATUS_EFFECT_DIZZY)
			if(SPT_PROB(30, seconds_per_tick))
				M.losebreath++
			if(SPT_PROB(10, seconds_per_tick))
				to_chat(M, "<span class='userdanger'>You have a sudden fit!</span>")
				M.emote("moan")
				M.Paralyze(20) // you should be in a bad spot at this point unless epipen has been used
		if(81)
			to_chat(M, "<span class='userdanger'>You feel too exhausted to continue!</span>") // at this point you will eventually die unless you get charcoal
			M.adjustOxyLoss(0.1 * REM * seconds_per_tick, 0)
			M.adjustStaminaLoss(0.1 * REM * seconds_per_tick, 0)
		if(82 to INFINITY)
			M.Sleeping(100 * REM * seconds_per_tick)
			M.adjustOxyLoss(1.5 * REM * seconds_per_tick, 0)
			M.adjustStaminaLoss(1.5 * REM * seconds_per_tick, 0)
	..()
	return TRUE

/datum/reagent/medicine/synaptizine
	name = "Synaptizine"
	description = "Increases resistance to stuns as well as reducing drowsiness and hallucinations."
	color = "#FF00FF"

/datum/reagent/medicine/synaptizine/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	M.drowsyness = max(M.drowsyness - (5 * REM * seconds_per_tick), 0)
	M.AdjustStun(-20 * REM * seconds_per_tick)
	M.AdjustKnockdown(-20 * REM * seconds_per_tick)
	M.AdjustUnconscious(-20 * REM * seconds_per_tick)
	M.AdjustImmobilized(-20 * REM * seconds_per_tick)
	M.AdjustParalyzed(-20 * REM * seconds_per_tick)
	if(holder.has_reagent(/datum/reagent/toxin/mindbreaker))
		holder.remove_reagent(/datum/reagent/toxin/mindbreaker, 5 * REM * seconds_per_tick)
	M.hallucination = max(M.hallucination - (10 * REM * seconds_per_tick), 0)
	if(SPT_PROB(16, seconds_per_tick))
		M.adjustToxLoss(1, 0)
		. = TRUE
	..()

/datum/reagent/medicine/synaphydramine
	name = "Diphen-Synaptizine"
	description = "Reduces drowsiness, hallucinations, and Histamine from body."
	color = "#EC536D" // rgb: 236, 83, 109

/datum/reagent/medicine/synaphydramine/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	M.drowsyness = max(M.drowsyness - (5 * REM * seconds_per_tick), 0)
	if(holder.has_reagent(/datum/reagent/toxin/mindbreaker))
		holder.remove_reagent(/datum/reagent/toxin/mindbreaker, 5 * REM * seconds_per_tick)
	if(holder.has_reagent(/datum/reagent/toxin/histamine))
		holder.remove_reagent(/datum/reagent/toxin/histamine, 5 * REM * seconds_per_tick)
	M.hallucination = max(M.hallucination - (10 * REM * seconds_per_tick), 0)
	if(SPT_PROB(16, seconds_per_tick))
		M.adjustToxLoss(1, 0)
		. = TRUE
	..()


//"Mood is status" declared Erika

/datum/reagent/medicine/lithium_carbonate
	name = "Lithium Carbonate"
	description = "A mood stabilizer discovered by most spacefaring civilizations. Fairly widespread as a result."
	color = "#b3acaa" //grey. boring.
	reagent_state = SOLID
	metabolization_rate = REAGENTS_METABOLISM * 0.5
	overdose_threshold = 20

/datum/reagent/medicine/lithium_carbonate/on_mob_life(mob/living/carbon/M)
	var/datum/component/mood/mood = M.GetComponent(/datum/component/mood)
	if(!mood)
		return ..()
	if(mood.sanity <= SANITY_GREAT)
		mood.setSanity(min(mood.sanity+5, SANITY_GREAT))
	..()
	. = 1

/datum/reagent/medicine/lithium_carbonate/overdose_process(mob/living/M)
	if(prob(5))
		M.set_timed_status_effect(10 SECONDS * REM, STATUS_EFFECT_JITTER, only_if_higher = TRUE)
		M.adjustOrganLoss(ORGAN_SLOT_BRAIN, 2*REM)
	..()
	. = 1

/datum/reagent/medicine/psicodine
	name = "Psicodine"
	description = "Suppresses anxiety and other various forms of mental distress. Overdose causes hallucinations and minor toxin damage."
	reagent_state = LIQUID
	color = "#07E79E"
	metabolization_rate = 0.25 * REAGENTS_METABOLISM
	overdose_threshold = 30

/datum/reagent/medicine/psicodine/on_mob_metabolize(mob/living/L)
	..()
	ADD_TRAIT(L, TRAIT_FEARLESS, type)
	L.recoil_effect *= 0.8

/datum/reagent/medicine/psicodine/on_mob_end_metabolize(mob/living/L)
	REMOVE_TRAIT(L, TRAIT_FEARLESS, type)
	L.recoil_effect /= 0.8
	..()

/datum/reagent/medicine/psicodine/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	M.adjust_timed_status_effect(-6 SECONDS * REM, STATUS_EFFECT_JITTER)
	M.adjust_timed_status_effect(-12 SECONDS * REM, STATUS_EFFECT_DIZZY)
	M.confused = max(0, M.confused-6)
	M.disgust = max(0, M.disgust-6)
	var/datum/component/mood/mood = M.GetComponent(/datum/component/mood)
	if(!mood)
		return ..()
	if(mood.sanity <= SANITY_NEUTRAL) // only take effect if in negative sanity and then...
		mood.setSanity(min(mood.sanity+5, SANITY_NEUTRAL)) // set minimum to prevent unwanted spiking over neutral
	..()
	. = 1

/datum/reagent/medicine/psicodine/overdose_process(mob/living/M, seconds_per_tick, times_fired)
	M.hallucination = min(max(0, M.hallucination + 5), 60)
	M.adjustToxLoss(1, 0)
	..()
	. = 1

/datum/reagent/medicine/ephedrine
	name = "Ephedrine"
	description = "Increases stun resistance and movement speed, giving you hand cramps. Overdose deals toxin damage and inhibits breathing."
	reagent_state = LIQUID
	color = "#D2FFFA"
	metabolization_rate = 0.5 * REAGENTS_METABOLISM
	overdose_threshold = 30

/datum/reagent/medicine/ephedrine/on_mob_metabolize(mob/living/L)
	..()
	L.add_movespeed_modifier(/datum/movespeed_modifier/reagent/ephedrine)
	ADD_TRAIT(L, TRAIT_STUNRESISTANCE, type)

/datum/reagent/medicine/ephedrine/on_mob_end_metabolize(mob/living/L)
	L.remove_movespeed_modifier(/datum/movespeed_modifier/reagent/ephedrine)
	REMOVE_TRAIT(L, TRAIT_STUNRESISTANCE, type)
	..()

/datum/reagent/medicine/ephedrine/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	if(SPT_PROB(10, seconds_per_tick) && iscarbon(M))
		var/obj/item/I = M.get_active_held_item()
		if(I && M.dropItemToGround(I))
			to_chat(M, span_notice("Your hands spaz out and you drop what you were holding!"))
			M.set_timed_status_effect(20 SECONDS * REM, STATUS_EFFECT_JITTER, only_if_higher = TRUE)

	M.AdjustAllImmobility(-20)
	M.adjustStaminaLoss(-0.5 * REM * seconds_per_tick, FALSE)
	..()
	return TRUE

/datum/reagent/medicine/ephedrine/overdose_process(mob/living/M, seconds_per_tick, times_fired)
	if(prob(2) && iscarbon(M))
		var/datum/disease/D = new /datum/disease/heart_failure
		M.ForceContractDisease(D)
		to_chat(M, span_userdanger("You're pretty sure you just felt your heart stop for a second there.."))
		M.playsound_local(M, 'sound/effects/singlebeat.ogg', 100, 0)

	if(prob(7))
		to_chat(M, span_notice("[pick("Your head pounds.", "You feel a tight pain in your chest.", "You find it hard to stay still.", "You feel your heart practically beating out of your chest.")]"))

	if(prob(33))
		M.adjustToxLoss(1*REM, 0)
		M.losebreath++
		. = 1
	return TRUE
