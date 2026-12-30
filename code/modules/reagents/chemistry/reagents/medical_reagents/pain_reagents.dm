// Painkillers! They help with pain.
/datum/reagent/medicine/painkiller
	name = "prescription painkiller"

/datum/reagent/medicine/painkiller/on_mob_life(mob/living/carbon/metabolizer, seconds_per_tick, times_fired)
	. = ..()

	// Painkillers make you numb.
	if(current_cycle >= 5)
		switch(pain_modifier)
			if(0 to 0.45)
				SEND_SIGNAL(metabolizer, COMSIG_ADD_MOOD_EVENT, "numb", /datum/mood_event/narcotic_heavy, name)
			if(0.45 to 0.55)
				SEND_SIGNAL(metabolizer, COMSIG_ADD_MOOD_EVENT, "numb", /datum/mood_event/narcotic_medium, name)
			else
				SEND_SIGNAL(metabolizer, COMSIG_ADD_MOOD_EVENT, "numb", /datum/mood_event/narcotic_light, name)

	// However, drinking with painkillers is toxic.
	var/highest_boozepwr = 0
	for(var/datum/reagent/consumable/ethanol/alcohol in metabolizer.reagents.reagent_list)
		if(alcohol.boozepwr > highest_boozepwr)
			highest_boozepwr = alcohol.boozepwr

	if(highest_boozepwr > 0)
		metabolizer.apply_damage(round(highest_boozepwr / 33, 0.5) * REM * seconds_per_tick, TOX)
		. = TRUE

// A subtype of painkillers that will heal pain better
// depending on what type of pain the part's feeling
/datum/reagent/medicine/painkiller/specialized
	name = "specialized painkiller"

	/// How much pain we restore on life ticks, modified by modifiers (yeah?)
	var/pain_heal_amount = 0.8
	/// What type of pain are we looking for? If we aren't experiencing this type, it will be 10x less effective
	var/pain_type_to_look_for
	/// What type of wound are we looking for? If our bodypart has this wound, it will be 1.5x more effective
	var/wound_type_to_look_for

/datum/reagent/medicine/painkiller/specialized/on_mob_life(mob/living/carbon/metabolizer, seconds_per_tick, times_fired)
	. = ..()
	if(!metabolizer.pain_controller)
		return

	for(var/zone in metabolizer.bodyparts)
		var/obj/item/bodypart/part = metabolizer.bodyparts[zone]
		if(!part || (part.bodytype & BODYPART_ROBOTIC))
			continue

		var/final_pain_heal_amount = -1 * pain_heal_amount * REM * seconds_per_tick
		if(pain_type_to_look_for && (part.last_received_pain_type != pain_type_to_look_for))
			final_pain_heal_amount *= 0.1
		if(wound_type_to_look_for && (locate(wound_type_to_look_for) in part.wounds))
			final_pain_heal_amount *= 1.5

		metabolizer.cause_pain(part.body_zone, final_pain_heal_amount)

// Sydrin. The more intense over the counter painkiller. Mostly targets the chest and limbs.
// Use healing chest and limb pain primarily.
/datum/reagent/medicine/painkiller/sydrin
	name = "Sydrin"
	description = "A medication that combats pain and fever. Can cause mild nausea. Overdosing is toxic."
	reagent_state = LIQUID
	color = "#321652"
	metabolization_rate = 0.25 * REAGENTS_METABOLISM
	overdose_threshold = 25
	pain_modifier = 0.8

/datum/reagent/medicine/painkiller/sydrin/on_mob_life(mob/living/carbon/metabolizer, seconds_per_tick, times_fired)
	// Not good at headaches, but very good at treating everything else.
	metabolizer.adjustBruteLoss(-0.2 * REM * seconds_per_tick, FALSE)
	metabolizer.adjustFireLoss(-0.1 * REM * seconds_per_tick, FALSE)
	// Numbers seem low, but our metabolism is very slow
	metabolizer.cause_pain(BODY_ZONE_HEAD, -0.12 * REM * seconds_per_tick)
	metabolizer.cause_pain(BODY_ZONES_LIMBS, -0.06 * REM * seconds_per_tick)
	metabolizer.cause_pain(BODY_ZONE_CHEST, -0.04 * REM * seconds_per_tick)
	// Okay at fevers.
	metabolizer.adjust_bodytemperature(-15 * TEMPERATURE_DAMAGE_COEFFICIENT * REM * seconds_per_tick, metabolizer.get_body_temp_normal())
	if(metabolizer.disgust < DISGUST_LEVEL_GROSS && SPT_PROB(17, seconds_per_tick))
		metabolizer.adjust_disgust(0.75 * REM * seconds_per_tick)

	..()
	return TRUE

/datum/reagent/medicine/painkiller/sydrin/overdose_process(mob/living/carbon/overdoser, seconds_per_tick, times_fired)
	if(!istype(overdoser))
		return

	// On overdose, heat up the body...
	overdoser.adjust_bodytemperature(30 * TEMPERATURE_DAMAGE_COEFFICIENT * REM * seconds_per_tick)
	// Causes sickness...
	overdoser.apply_damage(1 * REM * seconds_per_tick, TOX)
	if(overdoser.disgust < 100 && SPT_PROB(75, seconds_per_tick))
		overdoser.adjust_disgust(3 * REM * seconds_per_tick)
	// ...Hallucinations after a while...
	if(current_cycle >= 15 && SPT_PROB(50, seconds_per_tick))
		overdoser.hallucination = clamp(overdoser.hallucination + 3 * REM * seconds_per_tick, 0, 20)
	// ...Dizziness after a longer while...
	if(current_cycle >= 20 && SPT_PROB(25, seconds_per_tick))
		overdoser.set_timed_status_effect(10 SECONDS * REM, /datum/status_effect/dizziness, only_if_higher = TRUE)

	// ...And finally, confusion
	//if(current_cycle >= 25 && SPT_PROB(15, seconds_per_tick))
	//	M.set_confusion(clamp(M.get_confusion() + 2, 1, 6))

	..()
	return TRUE

// Paracetamol. Okay at headaches, okay at everything else, bad at fevers, less disgust.
// Use for general healing every type of pain.
/datum/reagent/medicine/painkiller/paracetamol
	name = "Paracetamol"
	description = "A cheap, widely produced analgesic. Treats mild to moderate pain of all kinds and slightly lowers fever. Can cause mild nausea. Overdose damages the liver."
	reagent_state = LIQUID
	color = "#fcaeff"
	metabolization_rate = 0.25 * REAGENTS_METABOLISM
	overdose_threshold = 25
	pain_modifier = 0.6

/datum/reagent/medicine/painkiller/paracetamol/on_mob_life(mob/living/carbon/metabolizer, seconds_per_tick, times_fired)
	// Good general painkiller.
	// Numbers seem lowish, but our metabolism is very slow
	metabolizer.adjustBruteLoss(-0.05 * REM * seconds_per_tick, FALSE)
	metabolizer.adjustFireLoss(-0.05 * REM * seconds_per_tick, FALSE)
	metabolizer.adjustToxLoss(-0.05 * REM * seconds_per_tick, FALSE)
	metabolizer.cause_pain(BODY_ZONES_ALL, -0.15 * REM * seconds_per_tick)
	// Not very good at treating fevers.
	metabolizer.adjust_bodytemperature(-10 * TEMPERATURE_DAMAGE_COEFFICIENT * REM * seconds_per_tick, metabolizer.get_body_temp_normal())
	// Causes liver damage - higher dosages causes more liver damage.
	metabolizer.adjustOrganLoss(ORGAN_SLOT_LIVER, volume / 30 * REM * seconds_per_tick)
	if(metabolizer.disgust < DISGUST_LEVEL_VERYGROSS && SPT_PROB(5, seconds_per_tick))
		metabolizer.adjust_disgust(0.6 * REM * seconds_per_tick)

	..()
	return TRUE

/datum/reagent/medicine/painkiller/paracetamol/overdose_process(mob/living/carbon/overdoser, seconds_per_tick, times_fired)
	if(!istype(overdoser))
		return

	// On overdose, cause sickness and liver damage.
	overdoser.adjustOrganLoss(ORGAN_SLOT_LIVER, 2 * REM * seconds_per_tick)
	if(overdoser.disgust < 100 && SPT_PROB(75, seconds_per_tick))
		overdoser.adjust_disgust(3 * REM * seconds_per_tick)

	return ..()

// Sydrin, paracetamol and caffeine. Heals pain generally in low doses, mildly toxic in high doses.
// Upgrade to sydrin and paracetamol if you go through the effort to get coffee.
/datum/reagent/medicine/painkiller/sydrin_compound
	name = "Sydrin Compound"
	description = "A blend of sydrin, paracetamol and caffeine. Acts quickly against moderate pain in small doses, but is toxic in larger ones."
	reagent_state = LIQUID
	color = "#e695ff"
	metabolization_rate = REAGENTS_METABOLISM
	pain_modifier = 0.75
	harmful = TRUE

/datum/reagent/medicine/painkiller/sydrin_compound/on_mob_life(mob/living/carbon/metabolizer, seconds_per_tick, times_fired)
	// Heals all pain a bit if in low dosage.
	if(volume <= 10)
		// Number looks high, compared to other painkillers,
		// but we have a comparatively much higher metabolism than them.
		metabolizer.cause_pain(BODY_ZONES_ALL, -1 * REM * seconds_per_tick)
	// Mildly toxic in higher dosages.
	else if(SPT_PROB(volume * 3, seconds_per_tick))
		metabolizer.apply_damage(3 * REM * seconds_per_tick, TOX)
		. = TRUE

	..()

/* The opioids:
** Tramal - low power and lasts over a long period of time.
** Morphine - Medium intensity and less duration. Makes you sleepy.
** Dimorlin - high intensity low duration. Analgesia
** Miner's Salve - High damn intensity
*/

/datum/reagent/medicine/painkiller/tramal
	name = "Tramal"
	description = "A low intensity, high duration painkiller. Causes slight drowiness in extended use."
	reagent_state = LIQUID
	color = "#34eeee"
	metabolization_rate = 0.2 * REAGENTS_METABOLISM
	overdose_threshold = 35
	pain_modifier = 0.7

/datum/reagent/medicine/painkiller/tramal/on_mob_metabolize(mob/living/metabolizer)
	..()

/datum/reagent/medicine/painkiller/tramal/on_mob_end_metabolize(mob/living/metabolizer)
	REMOVE_TRAIT(metabolizer, TRAIT_PINPOINT_EYES, type)
	..()

/datum/reagent/medicine/painkiller/tramal/on_mob_life(mob/living/carbon/metabolizer, seconds_per_tick, times_fired)
	metabolizer.cause_pain(BODY_ZONES_ALL, -0.2 * REM * seconds_per_tick)
	switch(current_cycle)
		if(375)
			to_chat(metabolizer, span_warning("You feel drowsy..."))
		if(376 to INFINITY)
			metabolizer.drowsyness += 0.5 * seconds_per_tick
	..()

/datum/reagent/medicine/painkiller/tramal/overdose_start(mob/living/overdoser)
	. = ..()
	ADD_TRAIT(overdoser, TRAIT_PINPOINT_EYES, type)

/datum/reagent/medicine/painkiller/tramal/overdose_process(mob/living/overdoser, seconds_per_tick, times_fired)
	if(SPT_PROB(17, seconds_per_tick))
		overdoser.set_timed_status_effect(4 SECONDS * REM, STATUS_EFFECT_JITTER, only_if_higher = TRUE)
		overdoser.set_timed_status_effect(4 SECONDS * REM, STATUS_EFFECT_DIZZY, only_if_higher = TRUE)
	..()

/datum/reagent/medicine/painkiller/morphine
	name = "Morphine"
	description = "A painkiller that allows the patient to move at full speed even when injured. \
		Causes drowsiness and eventually unconsciousness in high doses. \
		Overdose causes minor dizziness and jitteriness."
	reagent_state = LIQUID
	color = "#A9FBFB"
	metabolization_rate = 0.5 * REAGENTS_METABOLISM // 0.1 units per second
	overdose_threshold = 30
	harmful = TRUE
	//morphine is the middle of the road painkiller for us
	pain_modifier = 0.4

/datum/reagent/medicine/painkiller/morphine/on_mob_metabolize(mob/living/metabolizer)
	..()
	metabolizer.add_movespeed_mod_immunities(type, /datum/movespeed_modifier/damage_slowdown)
	if(ishuman(metabolizer))
		var/mob/living/carbon/human/drugged = metabolizer
		drugged.physiology.damage_resistance += 5
		drugged.impact_effect /= 2

/datum/reagent/medicine/painkiller/morphine/on_mob_end_metabolize(mob/living/metabolizer)
	REMOVE_TRAIT(metabolizer, TRAIT_PINPOINT_EYES, type)
	metabolizer.remove_movespeed_mod_immunities(type, /datum/movespeed_modifier/damage_slowdown)
	if(ishuman(metabolizer))
		var/mob/living/carbon/human/drugged = metabolizer
		drugged.physiology.damage_resistance -= 5
		drugged.impact_effect *= 2
	..()

/datum/reagent/medicine/painkiller/morphine/on_mob_life(mob/living/carbon/metabolizer, seconds_per_tick, times_fired)
	// Morphine heals a very tiny bit
	metabolizer.adjustBruteLoss(-0.2 * REM * seconds_per_tick, FALSE)
	metabolizer.adjustFireLoss(-0.1 * REM * seconds_per_tick, FALSE)
	// Morphine heals pain, dur
	metabolizer.cause_pain(BODY_ZONES_ALL, -0.4 * REM * seconds_per_tick)
	//morphine causes a bit of disgust
	if(metabolizer.disgust < DISGUST_LEVEL_GROSS && SPT_PROB(10, seconds_per_tick))
		metabolizer.adjust_disgust(1 * REM * seconds_per_tick)

	switch(current_cycle)
		if(36) //7.5~ u
			to_chat(metabolizer, span_warning("You start to feel tired..."))
			metabolizer.set_eye_blur_if_lower(2 SECONDS) //clue them in
			if(prob(50))
				metabolizer.emote("yawn")

		if(60 to 75) // 12.5u to 15u
			if(metabolizer.drowsyness <= 3 && SPT_PROB(33, seconds_per_tick))
				metabolizer.adjust_drowsiness(1 * REM * seconds_per_tick)

		if(76 to 120) // 15u to 25u
			if(metabolizer.drowsyness <= 6 && SPT_PROB(66, seconds_per_tick))
				metabolizer.adjust_drowsiness(1 * REM * seconds_per_tick)

		if(120 to INFINITY) //25u onward
			if(metabolizer.drowsyness <= 9)
				metabolizer.adjust_drowsiness(1 * REM * seconds_per_tick)
			metabolizer.Sleeping(4 SECONDS * REM * seconds_per_tick)
	..()

/datum/reagent/medicine/painkiller/morphine/overdose_start(mob/living/overdoser)
	. = ..()
	ADD_TRAIT(overdoser, TRAIT_PINPOINT_EYES, type)

/datum/reagent/medicine/painkiller/morphine/overdose_process(mob/living/overdoser, seconds_per_tick, times_fired)
	if(SPT_PROB(17, seconds_per_tick))
		overdoser.drop_all_held_items()
		overdoser.set_timed_status_effect(4 SECONDS * REM, STATUS_EFFECT_JITTER, only_if_higher = TRUE)
		overdoser.set_timed_status_effect(4 SECONDS * REM, STATUS_EFFECT_DIZZY, only_if_higher = TRUE)
	..()

/datum/reagent/medicine/painkiller/dimorlin
	name = "Dimorlin"
	description = "A powerful opiate-derivative analgesiac. Extremely habit forming"
	reagent_state = LIQUID
	color = "#71adad"
	metabolization_rate = 0.4 * REAGENTS_METABOLISM
	overdose_threshold = 15
	pain_modifier = 0.2

/datum/reagent/medicine/painkiller/dimorlin/on_mob_metabolize(mob/living/metabolizer)
	..()
	if(iscarbon(metabolizer))
		var/mob/living/carbon/carbon_mob = metabolizer
		carbon_mob.set_screwyhud(SCREWYHUD_HEALTHY)
	metabolizer.add_movespeed_mod_immunities(type, /datum/movespeed_modifier/damage_slowdown)
	if(ishuman(metabolizer))
		var/mob/living/carbon/human/drugged = metabolizer
		drugged.physiology.damage_resistance += 15
		drugged.impact_effect /= 4

/datum/reagent/medicine/painkiller/dimorlin/on_mob_end_metabolize(mob/living/metabolizer)
	REMOVE_TRAIT(metabolizer, TRAIT_PINPOINT_EYES, type)
	if(iscarbon(metabolizer))
		var/mob/living/carbon/carbon_mob = metabolizer
		carbon_mob.set_screwyhud(SCREWYHUD_NONE)
	metabolizer.remove_movespeed_mod_immunities(type, /datum/movespeed_modifier/damage_slowdown)
	if(ishuman(metabolizer))
		var/mob/living/carbon/human/drugged = metabolizer
		drugged.physiology.damage_resistance -= 15
		drugged.impact_effect *= 4
	..()

/datum/reagent/medicine/painkiller/dimorlin/on_mob_life(mob/living/carbon/metabolizer, seconds_per_tick, times_fired)
	metabolizer.adjustBruteLoss(-0.3 * REM * seconds_per_tick, FALSE)
	metabolizer.adjustFireLoss(-0.2 * REM * seconds_per_tick, FALSE)
	metabolizer.cause_pain(BODY_ZONES_ALL, -0.6 * REM * seconds_per_tick)

	if(metabolizer.disgust < DISGUST_LEVEL_VERYGROSS && SPT_PROB(20, seconds_per_tick))
		metabolizer.adjust_disgust(1 * REM * seconds_per_tick)
	if(SPT_PROB(33, seconds_per_tick))
		metabolizer.adjust_dizzy_up_to(1 * REM * seconds_per_tick, 5 SECONDS)

	..()

/datum/reagent/medicine/painkiller/dimorlin/overdose_start(mob/living/overdoser)
	. = ..()
	ADD_TRAIT(overdoser, TRAIT_PINPOINT_EYES, type)

/datum/reagent/medicine/painkiller/dimorlin/overdose_process(mob/living/overdoser, seconds_per_tick, times_fired)
	. = ..()
	if(!ishuman(overdoser))
		return

	var/mob/living/carbon/human/human_mob = overdoser
	if(SPT_PROB(12, seconds_per_tick))
		var/can_heart_fail = (!human_mob.undergoing_cardiac_arrest() && human_mob.can_heartattack())
		var/picked_option = rand(1, (can_heart_fail ? 6 : 3))
		switch(picked_option)
			if(1)
				to_chat(human_mob, span_danger("Your legs don't want to move."))
				human_mob.Paralyze(6 SECONDS * REM * seconds_per_tick)
			if(2)
				to_chat(human_mob, span_danger("Your breathing starts to shallow."))
				human_mob.losebreath = clamp(human_mob.losebreath + 3 * REM * seconds_per_tick, 0, 12)
				human_mob.apply_damage((10), OXY)
			if(3)
				human_mob.drop_all_held_items()
			if(4)
				to_chat(human_mob, span_danger("You feel your heart skip a beat."))
				human_mob.set_jitter_if_lower(6 SECONDS)
			if(5)
				to_chat(human_mob, span_danger("You feel the world spin."))
				human_mob.set_dizzy_if_lower(6 SECONDS)
			if(6)
				to_chat(human_mob, span_userdanger("You feel your heart seize and stop completely!"))
				if(human_mob.stat == CONSCIOUS)
					human_mob.visible_message(span_userdanger("[human_mob] clutches at [human_mob.p_their()] chest as if [human_mob.p_their()] heart stopped!"), ignored_mobs = human_mob)
				human_mob.emote("scream")
				human_mob.set_heartattack(TRUE)
				metabolization_rate *= 4
		return TRUE
	..()

/datum/reagent/medicine/mine_salve
	name = "Miner's Salve"
	description = "A powerful painkiller. Restores bruising and burns in addition to making the patient believe they are fully healed."
	reagent_state = LIQUID
	color = "#6D6374"
	metabolization_rate = 0.4 * REAGENTS_METABOLISM
	pain_modifier = 0.66

/datum/reagent/medicine/mine_salve/on_mob_life(mob/living/carbon/metabolizer, seconds_per_tick, times_fired)
	metabolizer.set_screwyhud(SCREWYHUD_HEALTHY)
	metabolizer.adjustBruteLoss(-0.125 * REM * seconds_per_tick, 0)
	metabolizer.adjustFireLoss(-0.125 * REM * seconds_per_tick, 0)
	..()
	return TRUE

/datum/reagent/medicine/mine_salve/expose_mob(mob/living/exposed_mob, method=TOUCH, reac_volume, show_message = 1)
	if(iscarbon(exposed_mob) && exposed_mob.stat != DEAD)
		if(method in list(INGEST, VAPOR, INJECT))
			exposed_mob.adjust_nutrition(-5)
			if(show_message)
				to_chat(exposed_mob, span_warning("Your stomach feels empty and cramps!"))
		else
			var/mob/living/carbon/carbon_mob = exposed_mob
			for(var/datum/surgery/surgery as anything in carbon_mob.surgeries)
				surgery.speed_modifier = max(0.1, surgery.speed_modifier)

			if(show_message)
				to_chat(exposed_mob, span_danger("You feel your wounds fade away to nothing!") )
	..()

/datum/reagent/medicine/mine_salve/on_mob_metabolize(mob/living/metabolizer)
	..()
	ADD_TRAIT(metabolizer, TRAIT_ANALGESIA, type)
	if(iscarbon(metabolizer))
		var/mob/living/carbon/carbon_mob = metabolizer
		carbon_mob.set_screwyhud(SCREWYHUD_HEALTHY)

/datum/reagent/medicine/mine_salve/on_mob_end_metabolize(mob/living/metabolizer)
	if(iscarbon(metabolizer))
		var/mob/living/carbon/carbon_mob = metabolizer
		REMOVE_TRAIT(carbon_mob, TRAIT_ANALGESIA, type)
		carbon_mob.set_screwyhud(SCREWYHUD_NONE)
	..()

// Heals lots of pain for bruise pain, otherwise lower. Boosted against blunt wounds.
/datum/reagent/medicine/painkiller/specialized/indoverin
	name = "Indoverin"
	description = "A targeted analgesic refined from the same Kalixcian cave fungus as indomide. Strongly relieves pain from bruises and broken bones, and slowly heals bruising, but is far weaker against other pain. Mildly taxing on the liver."
	reagent_state = LIQUID
	color = "#feffae"
	metabolization_rate = 0.5 * REAGENTS_METABOLISM
	pain_modifier = 0.75
	pain_type_to_look_for = BRUTE
	wound_type_to_look_for = /datum/wound/blunt

/datum/reagent/medicine/painkiller/specialized/indoverin/on_mob_life(mob/living/carbon/metabolizer, seconds_per_tick, times_fired)
	metabolizer.adjustOrganLoss(ORGAN_SLOT_LIVER, 0.5 * REM * seconds_per_tick)
	metabolizer.adjustBruteLoss(-0.33 * REM * seconds_per_tick)
	..()
	return TRUE

// Heals lots of pain for burn pain, otherwise lower. Boosted against burn wounds.
/datum/reagent/medicine/painkiller/specialized/quardacaine
	name = "Quardacaine"
	description = "A Shoal-developed burn analgesic, synthesised alongside quardexane in its research labs. Strongly relieves pain from burns and slowly heals them, but is far weaker against other pain. Prolonged use irritates the eyes."
	reagent_state = LIQUID
	color = "#c4aeff"
	metabolization_rate = 0.5 * REAGENTS_METABOLISM
	pain_modifier = 0.75
	pain_type_to_look_for = BURN
	wound_type_to_look_for = /datum/wound/burn

/datum/reagent/medicine/painkiller/specialized/quardacaine/on_mob_life(mob/living/carbon/metabolizer, seconds_per_tick, times_fired)
	metabolizer.adjustOrganLoss(ORGAN_SLOT_EYES, 0.4 * REM * seconds_per_tick)
	metabolizer.adjustFireLoss(-0.25 * REM * seconds_per_tick)
	..()
	return TRUE

/datum/reagent/medicine/carfencadrizine
	name = "Carfencadrizine"
	description = "A highly potent synthetic painkiller held in a suspension of stimulating agents. Allows people to keep moving long beyond when they should stop."
	color = "#859480"
	overdose_threshold = 8
	metabolization_rate = 0.1
	pain_modifier = 0.1

/datum/reagent/medicine/carfencadrizine/on_mob_metabolize(mob/living/metabolizer)
	. = ..()
	ADD_TRAIT(metabolizer, TRAIT_HARDLY_WOUNDED, /datum/reagent/medicine/carfencadrizine)
	ADD_TRAIT(metabolizer, TRAIT_PINPOINT_EYES, type)
	ADD_TRAIT(metabolizer, TRAIT_NOSOFTCRIT, type)
	ADD_TRAIT(metabolizer, TRAIT_NOHARDCRIT, type)

/datum/reagent/medicine/carfencadrizine/on_mob_end_metabolize(mob/living/metabolizer)
	. = ..()
	REMOVE_TRAIT(metabolizer, TRAIT_HARDLY_WOUNDED, /datum/reagent/medicine/carfencadrizine)
	REMOVE_TRAIT(metabolizer, TRAIT_PINPOINT_EYES, type)
	REMOVE_TRAIT(metabolizer, TRAIT_NOSOFTCRIT, type)
	REMOVE_TRAIT(metabolizer, TRAIT_NOHARDCRIT, type)

/datum/reagent/medicine/carfencadrizine/on_mob_life(mob/living/carbon/metabolizer, seconds_per_tick, times_fired)
	if(current_cycle >= 3)
		SEND_SIGNAL(metabolizer, COMSIG_ADD_MOOD_EVENT, "numb", /datum/mood_event/narcotic_heavy, name)

	if(metabolizer.health <= metabolizer.crit_threshold)
		if(SPT_PROB(10, seconds_per_tick))
			metabolizer.adjustOrganLoss(ORGAN_SLOT_HEART, 2 * seconds_per_tick)
		if(SPT_PROB(20, seconds_per_tick))
			metabolizer.playsound_local(get_turf(metabolizer), 'sound/health/slowbeat2.ogg', 40,0, channel = CHANNEL_HEARTBEAT, use_reverb = FALSE)
	..()

/datum/reagent/medicine/carfencadrizine/overdose_process(mob/living/carbon/overdoser, seconds_per_tick, times_fired)
	if(!iscarbon(overdoser))
		return ..()

	if(SPT_PROB(33, seconds_per_tick))
		overdoser.losebreath++
		overdoser.adjustOxyLoss(4, 0)

	var/in_crit = overdoser.health <= overdoser.crit_threshold
	var/heart_strain = in_crit ? 3 : 1
	overdoser.adjustOrganLoss(ORGAN_SLOT_HEART, 0.5 * heart_strain * REM * seconds_per_tick)
	if(SPT_PROB(5 * heart_strain, seconds_per_tick))
		to_chat(overdoser, span_danger(pick("Your heart is pounding out of your chest!", "Your chest feels painfully tight.", "Your heartbeat stutters.")))
		overdoser.playsound_local(get_turf(overdoser), 'sound/health/fastbeat2.ogg', 40, FALSE, channel = CHANNEL_HEARTBEAT, use_reverb = FALSE)

	// A badly damaged heart can give out entirely once the user is in crit.
	var/obj/item/organ/heart/heart = overdoser.getorganslot(ORGAN_SLOT_HEART)
	if(in_crit && heart && heart.damage >= heart.high_threshold && SPT_PROB(10, seconds_per_tick) && overdoser.can_heartattack())
		to_chat(overdoser, span_userdanger("Your heart stops!"))
		overdoser.visible_message(span_danger("[overdoser] grabs at [overdoser.p_their()] chest and collapses!"), ignored_mobs = overdoser)
		overdoser.set_heartattack(TRUE)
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
