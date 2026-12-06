/* For chems that primarily interface with damage
** I.E. healing chems
** organized
** >brute
** >burn
** >tox
** >oxygen
** >multi
** >misc
*/



/// BRUTE CHEMS ///

/datum/reagent/medicine/indomide
	name = "Indomide"
	description = "An anti-inflammatory initially isolated from a Kalixcian cave fungus. Thins the blood, and causes bruises and cuts to slowly heal. Overdose can cause sores to open along the body."
	reagent_state = LIQUID
	color = "#FFFF6B"
	overdose_threshold = 30
	var/passive_bleed_modifier = 1.2

/datum/reagent/medicine/indomide/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	M.adjustBruteLoss(-0.75 * REM * seconds_per_tick, 0)
	..()
	. = 1

/datum/reagent/medicine/indomide/on_mob_metabolize(mob/living/L)
	. = ..()
	if(!ishuman(L))
		return
	var/mob/living/carbon/human/normal_guy = L
	normal_guy.physiology?.bleed_mod *= passive_bleed_modifier

/datum/reagent/medicine/indomide/on_mob_end_metabolize(mob/living/L)
	. = ..()
	if(!ishuman(L))
		return
	var/mob/living/carbon/human/normal_guy = L
	normal_guy.physiology?.bleed_mod /= passive_bleed_modifier


/datum/reagent/medicine/indomide/overdose_start(mob/living/M)
	. = ..()
	ADD_TRAIT(M, TRAIT_BLOODY_MESS, /datum/reagent/medicine/indomide)

/datum/reagent/medicine/indomide/overdose_process(mob/living/M, seconds_per_tick, times_fired)
	. = ..()
	M.adjustBruteLoss(0.1 * REM * seconds_per_tick, 0)

	if(!iscarbon(M))
		return

	var/mob/living/carbon/victim = M

	if(SPT_PROB(2.5, seconds_per_tick))
		var/obj/item/bodypart/open_sore = victim.get_random_bodypart()
		if(IS_ORGANIC_LIMB(open_sore))
			open_sore.force_wound_upwards(/datum/wound/slash/flesh/moderate)
		M.emote("gasps")

/datum/reagent/medicine/indomide/on_mob_end_metabolize(mob/living/L)
	. = ..()
	REMOVE_TRAIT(L, TRAIT_BLOODY_MESS, /datum/reagent/medicine/indomide)

/datum/reagent/medicine/indomide/on_transfer(atom/A, method=INGEST, trans_volume)
	if(method != INGEST || !istype(A, /obj/item/organ/stomach))
		return

	A.reagents.remove_reagent(/datum/reagent/medicine/indomide, trans_volume * 0.05)
	A.reagents.add_reagent(/datum/reagent/medicine/metafactor, trans_volume * 0.25)

	..()

/datum/reagent/medicine/metafactor
	name = "Mitogen Metabolism Factor"
	description = "This enzyme catalyzes the conversion of nutricious food into healing peptides."
	//slow metabolism rate so the patient can self heal with food even after the troph has metabolized away for amazing reagent efficency.
	metabolization_rate = 0.0625  * REAGENTS_METABOLISM
	reagent_state = SOLID
	color = "#FFBE00"
	overdose_threshold = 10

/datum/reagent/medicine/metafactor/overdose_start(mob/living/carbon/M)
	metabolization_rate = 2  * REAGENTS_METABOLISM

/datum/reagent/medicine/metafactor/overdose_process(mob/living/carbon/M)
	if(prob(25))
		M.vomit()
	..()


/datum/reagent/medicine/hadrakine
	name = "Hadrakine Powder"
	description = "An aluminum based styptic that rapidly seals flesh wounds upon administration, and lingers in the blood stream, causing slightly reduced blood flow, and stimulating healing of further, minor injuries. Overdose causes blood clotting, shortness of breath, and potential brain damage."
	reagent_state = LIQUID
	color = "#FF9696"
	overdose_threshold = 45
	var/passive_bleed_modifier = 0.9
	var/overdose_bleed_modifier = 0.3
	var/brute_damage_modifier = 1.5

/datum/reagent/medicine/hadrakine/expose_mob(mob/living/carbon/exposed_mob, method=TOUCH, reac_volume, show_message = 1)
	if(iscarbon(exposed_mob) && exposed_mob.stat != DEAD)
		if(method in list(INGEST, VAPOR, INJECT))
			exposed_mob.adjustToxLoss(0.5*reac_volume)
			if(show_message)
				to_chat(exposed_mob, span_warning("You don't feel so good..."))
		else if(exposed_mob.getBruteLoss())
			exposed_mob.adjustBruteLoss(-reac_volume)
#warn trying this instead of reduction / removal of stamina damage. Pain causes stamina over time anyways
			//needs to grab the targetted zone from mf drug user but we probably shouldn't pass that reference through like 18 procs. For now we say "where the exposed mob was aiming" for consistency in self-tending
			exposed_mob.sharp_pain(exposed_mob.zone_selected, reac_volume, BRUTE, reac_volume*2 SECONDS)
			if(show_message && !HAS_TRAIT(exposed_mob, TRAIT_ANALGESIA))
				to_chat(exposed_mob, span_danger("You feel your bruises healing! It stings like hell!"))
				SEND_SIGNAL(exposed_mob, COMSIG_ADD_MOOD_EVENT, "painful_medicine", /datum/mood_event/painful_medicine)
			else
				to_chat(exposed_mob, span_notice("You feel your bruises throbbing."))
	..()


/datum/reagent/medicine/hadrakine/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	M.adjustBruteLoss(-1 * REM * seconds_per_tick, 0)
	..()
	. = 1

/datum/reagent/medicine/hadrakine/on_mob_metabolize(mob/living/L)
	. = ..()
	if(!ishuman(L))
		return
	var/mob/living/carbon/human/normal_guy = L
	normal_guy.physiology?.bleed_mod *= passive_bleed_modifier

/datum/reagent/medicine/hadrakine/on_mob_end_metabolize(mob/living/L)
	. = ..()
	if(!ishuman(L))
		return
	var/mob/living/carbon/human/normal_guy = L
	normal_guy.physiology?.bleed_mod /= passive_bleed_modifier
	if(overdosed)
		normal_guy.physiology?.bleed_mod /= overdose_bleed_modifier
		normal_guy.physiology?.brute_mod /= brute_damage_modifier

/datum/reagent/medicine/hadrakine/overdose_start(mob/living/M)
	. = ..()

	if(!ishuman(M))
		return

	var/mob/living/carbon/human/overdose_victim = M
	overdose_victim.physiology?.bleed_mod *= overdose_bleed_modifier
	overdose_victim.physiology?.brute_mod *= brute_damage_modifier

/datum/reagent/medicine/hadrakine/overdose_process(mob/living/M, seconds_per_tick, times_fired)
	M.adjustBruteLoss(0.25 * REM * seconds_per_tick, 0)
	M.adjustToxLoss(0.25 * REM * seconds_per_tick, 0)
	if(prob(25))
		M.losebreath++
	if(prob(10))
		M.adjustOrganLoss(ORGAN_SLOT_BRAIN, 2 * REM * seconds_per_tick)
	..()
	. = 1

/datum/reagent/medicine/silfrine
	name = "Silfrine"
	description = "An extremely aggressive silver-based compound suited best for catalyzing rapid platlet movement, and sealing of wounds. This is an extremely painful process. Overdose causes shortness of breath, and brute damage, as the body tries to seal non-existent wounds."
	reagent_state = LIQUID
	color = "#725cfd"
	overdose_threshold = 20

/datum/reagent/medicine/silfrine/expose_mob(mob/living/carbon/exposed_mob, method=TOUCH, reac_volume, show_message = 1)
	if(iscarbon(exposed_mob) && exposed_mob.stat != DEAD)
		var/mob/living/carbon/paper_cut_victim = exposed_mob
		if(method in list(INGEST, INJECT, PATCH))
			if(!HAS_TRAIT(exposed_mob, TRAIT_ANALGESIA))
				to_chat(exposed_mob, span_boldwarning("Your body ignites in pain as nerves are rapidly reformed, and flesh is freshly knit!"))
#warn removing silfrine stamina to make up for pain
				exposed_mob.sharp_pain(BODY_ZONES_ALL, reac_volume, BRUTE, reac_volume*2 SECONDS)
			for(var/owie in paper_cut_victim.all_wounds)
				var/datum/wound/paper_cut = owie
				paper_cut.on_silfrine(reac_volume)
	..()

/datum/reagent/medicine/silfrine/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	var/effectiveness_multiplier = clamp(M.getBruteLoss()/75, 0.3, 1.5)
	var/brute_heal = effectiveness_multiplier * REM * -4 * seconds_per_tick
	M.adjustBruteLoss(brute_heal, 0)
	..()
	. = 1

/datum/reagent/medicine/silfrine/on_mob_metabolize(mob/living/L)
	. = ..()
	L.add_movespeed_modifier(/datum/movespeed_modifier/reagent/silfrine)
	if(!HAS_TRAIT(L, TRAIT_ANALGESIA))
		SEND_SIGNAL(L, COMSIG_ADD_MOOD_EVENT, "painful_medicine", /datum/mood_event/painful_medicine)

/datum/reagent/medicine/silfrine/on_mob_end_metabolize(mob/living/L)
	. = ..()
	L.remove_movespeed_modifier(/datum/movespeed_modifier/reagent/silfrine)

/datum/reagent/medicine/silfrine/overdose_start(mob/living/M)
	. = ..()
	M.add_movespeed_modifier(/datum/movespeed_modifier/reagent/silfrine_od)
	if(iscarbon(M))
		var/mob/living/carbon/idiot = M
		idiot.sharp_pain(BODY_ZONES_ALL, 100, BRUTE, 60 SECONDS)

/datum/reagent/medicine/silfrine/overdose_process(mob/living/carbon/overdoser, seconds_per_tick, times_fired)
	if(SPT_PROB(5, seconds_per_tick))
		if(!HAS_TRAIT(overdoser, TRAIT_ANALGESIA))
			to_chat(overdoser, span_danger("You feel your flesh twisting as it tries to grow around non-existent wounds!"))
		else
			to_chat(overdoser, span_danger("You feel points of pressure all across your body starting to throb uncomfortably."))
		overdoser.adjustStaminaLoss(20 * REM, 0)
		overdoser.adjustBruteLoss(2.5 * REM, 0)
	if(SPT_PROB(12.5, seconds_per_tick))
		overdoser.losebreath++
	..()
	. = 1


/// BURN REAGENTS ///

/datum/reagent/medicine/leporazine
	name = "Leporazine"
	description = "Leporazine will effectively regulate a patient's body temperature, ensuring it never leaves safe levels."
	color = "#DB90C6"

/datum/reagent/medicine/leporazine/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	var/target_temp = M.get_body_temp_normal(apply_change=FALSE)
	if(M.bodytemperature > target_temp)
		M.adjust_bodytemperature(-40 * TEMPERATURE_DAMAGE_COEFFICIENT * REM * seconds_per_tick, target_temp)
	else if(M.bodytemperature < (target_temp + 1))
		M.adjust_bodytemperature(40 * TEMPERATURE_DAMAGE_COEFFICIENT * REM * seconds_per_tick, 0, target_temp)
	if(ishuman(M))
		var/mob/living/carbon/human/humi = M
		if(humi.coretemperature > target_temp)
			humi.adjust_coretemperature(-40 * TEMPERATURE_DAMAGE_COEFFICIENT * REM * seconds_per_tick, target_temp)
		else if(humi.coretemperature < (target_temp + 1))
			humi.adjust_coretemperature(40 * TEMPERATURE_DAMAGE_COEFFICIENT * REM * seconds_per_tick, 0, target_temp)

/datum/reagent/medicine/alvitane
	name = "Alvitane"
	description = "A moderate intensity burn medication derived from chemicals specializing in dermal regeneration. Ideal application is exposing it to the flesh, as it allows burns to rapidly reknit themselves. Overdose weakens the user's ability to resist burns, and causes minor toxic effects."
	reagent_state = LIQUID
	color = "#F7FFA5"
	overdose_threshold = 30
	var/burn_damage_modifier = 1.3

/datum/reagent/medicine/alvitane/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	M.adjustFireLoss(-1 * REM * seconds_per_tick, 0)
	M.adjust_bodytemperature(-0.6 * TEMPERATURE_DAMAGE_COEFFICIENT, M.dna.species.bodytemp_normal)
	..()
	. = 1

/datum/reagent/medicine/alvitane/expose_mob(mob/living/carbon/exposed_mob, method=TOUCH, reac_volume, show_message = 1)
	exposed_mob.adjustFireLoss(-reac_volume/2)
	exposed_mob.cause_typed_pain(BODY_ZONE_CHEST, reac_volume/2, BURN)
	if(iscarbon(exposed_mob) && exposed_mob.stat != DEAD)
		var/mob/living/carbon/burn_ward_attendee = exposed_mob
		for(var/owie in burn_ward_attendee.all_wounds)
			var/datum/wound/burn = owie
			burn.on_tane(reac_volume/4)
	if(show_message && !HAS_TRAIT(exposed_mob, TRAIT_ANALGESIA))
		SEND_SIGNAL(exposed_mob, COMSIG_ADD_MOOD_EVENT, "painful_medicine", /datum/mood_event/painful_medicine)
	else
		to_chat(exposed_mob, span_notice("You feel your burns twisting."))
	..()

/datum/reagent/medicine/alvitane/on_mob_end_metabolize(mob/living/L)
	. = ..()
	if(!ishuman(L))
		return

	if(overdosed)
		var/mob/living/carbon/human/normal_guy = L
		normal_guy.physiology?.burn_mod /= burn_damage_modifier

/datum/reagent/medicine/alvitane/overdose_start(mob/living/M)
	. = ..()

	if(!ishuman(M))
		return

	var/mob/living/carbon/human/overdose_victim = M
	overdose_victim.physiology?.burn_mod *= burn_damage_modifier

/datum/reagent/medicine/alvitane/overdose_process(mob/living/carbon/M, seconds_per_tick, times_fired)
	M.adjustToxLoss(0.25 * REM * seconds_per_tick, 0)
	M.set_timed_status_effect(5 SECONDS, STATUS_EFFECT_JITTER, only_if_higher = TRUE)
	..()


/datum/reagent/medicine/quardexane
	name = "Quardexane"
	description = "A third-generation burn medication originating from the Shoal. Injection allows it to rapidly re-knit burns, while vaporous application acts as an cooling agent and sanitizing substance. Overdose causes new burns to form on the user's body."
	reagent_state = LIQUID
	color = "#4ab1ba"
	overdose_threshold = 25
	reagent_weight = 0.6

/datum/reagent/medicine/quardexane/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	M.adjustFireLoss(-1 * REM * seconds_per_tick, 0)
	M.adjust_bodytemperature(-0.3 * REM * seconds_per_tick * TEMPERATURE_DAMAGE_COEFFICIENT, M.dna.species.bodytemp_normal)
	..()
	. = 1

/datum/reagent/medicine/quardexane/expose_mob(mob/living/carbon/M, method=VAPOR, reac_volume)
	if(method == VAPOR || TOUCH)
		M.adjust_bodytemperature(-reac_volume * TEMPERATURE_DAMAGE_COEFFICIENT * 0.5, 200)
		M.adjust_fire_stacks(-reac_volume / 2)
		if(reac_volume >= metabolization_rate)
			M.extinguish_mob()

	if(method == INJECT)
		M.adjustFireLoss(-2*reac_volume, 0)
		if(!HAS_TRAIT(M, TRAIT_ANALGESIA))
			to_chat(M, span_danger("You feel your burns regenerating! Your nerves are burning!"))
			SEND_SIGNAL(M, COMSIG_ADD_MOOD_EVENT, "painful_medicine", /datum/mood_event/painful_medicine)
		else
			to_chat(M, span_danger("Your burns start to throb, before subsiding!"))

	if(iscarbon(M) && M.stat != DEAD && (method in list(VAPOR, INJECT, TOUCH)))
		var/mob/living/carbon/burn_ward_attendee = M
		for(var/owie in burn_ward_attendee.all_wounds)
			var/datum/wound/burn = owie
			burn.on_tane(reac_volume/2)

	..()

/datum/reagent/medicine/quardexane/overdose_process(mob/living/carbon/M, seconds_per_tick, times_fired)
	M.adjustFireLoss(1.5 * REM * seconds_per_tick, 0.)
	M.adjust_bodytemperature(-5 * TEMPERATURE_DAMAGE_COEFFICIENT, 50)
	..()

/datum/reagent/medicine/ysiltane
	name = "Ysiltane"
	description = "A burn treatment derived from plasma. Application by injection or ingestion causes burns to rapidly repair themselves. The intensity of application causes the user's system to temporarily crash. Overdose causes a toxic crisis within the user's system, and can damage organs."
	reagent_state = LIQUID
	color = "#862929"
	overdose_threshold = 21
	reagent_weight = 2

/datum/reagent/medicine/ysiltane/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	if(current_cycle > 2 && current_cycle <= 6)
		M.adjustFireLoss(-5 * REM * seconds_per_tick, 0)
	M.adjustFireLoss(-1 * REM * seconds_per_tick, 0)
	..()
	. = 1

/datum/reagent/medicine/ysiltane/expose_mob(mob/living/carbon/M, method=VAPOR, reac_volume)
	if(method in list(INJECT, INGEST))
		M.adjustFireLoss(-reac_volume*2)
#warn needs proper integration idk how I missed it. \\ this might be good enough for now.
		M.cause_typed_pain(BODY_ZONES_ALL, reac_volume, BURN)
		if(!HAS_TRAIT(M, TRAIT_ANALGESIA))
			to_chat(M, span_boldwarning("Your nerves ignite in pain as burns start to rapidly regenerate!"))
			SEND_SIGNAL(M, COMSIG_ADD_MOOD_EVENT, "painful_medicine", /datum/mood_event/painful_medicine)
		else
			to_chat(M, span_warning("You feel your burns twisting."))

		if(iscarbon(M) && M.stat != DEAD)
			var/mob/living/carbon/burn_ward_attendee = M
			for(var/owie in burn_ward_attendee.all_wounds)
				var/datum/wound/burn = owie
				burn.on_tane(reac_volume)

	..()

/datum/reagent/medicine/ysiltane/overdose_process(mob/living/carbon/M, seconds_per_tick, times_fired)
	if(SPT_PROB(5, seconds_per_tick))
		M.adjustFireLoss(10 * REM * seconds_per_tick, 0)
		to_chat(M, span_danger("Your body boils with heat as burns emerge from under your flesh!"))
	M.adjust_bodytemperature(5 * TEMPERATURE_DAMAGE_COEFFICIENT, 330)
	..()


/// TOXIN REAGENTS ///


/datum/reagent/medicine/calomel
	name = "Calomel"
	description = "Quickly purges the body of all chemicals. Toxin damage is dealt if the patient is in good condition."
	reagent_state = LIQUID
	color = "#8CDF24" // heavy saturation to make the color blend better
	metabolization_rate = 0.5 * REAGENTS_METABOLISM
	taste_description = "acid"

/datum/reagent/medicine/calomel/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	for(var/datum/reagent/R in M.reagents.reagent_list)
		if(R != src)
			M.reagents.remove_reagent(R.type, 1.5 * seconds_per_tick)
	if(M.health > 20)
		M.adjustToxLoss(0.5 * REM * seconds_per_tick, 0)
		. = 1
	..()

/datum/reagent/medicine/charcoal
	name = "Charcoal"
	description = "Heals toxin damage as well as slowly removing any other chemicals the patient has in their bloodstream. Administer orally"
	reagent_state = SOLID
	color = "#101a13"
	metabolization_rate = 0.75 * REAGENTS_METABOLISM
	overdose_threshold = 20

/datum/reagent/medicine/charcoal/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	M.adjustToxLoss(-0.5 * REM * seconds_per_tick, 0)
	. = 1
	for(var/datum/reagent/R in M.reagents.reagent_list)
		if(R != src)
			M.reagents.remove_reagent(R.type, 0.5 * seconds_per_tick)
	..()

/datum/reagent/medicine/charcoal/on_transfer(atom/A, method=TOUCH, volume)
	if(method == INGEST || !istype(A, /obj/item/organ/stomach))
		return
	A.reagents.remove_reagent(/datum/reagent/medicine/charcoal, volume) //We really should not be injecting an insoluble granular material.
	A.reagents.add_reagent(/datum/reagent/carbon, volume) // Its pores would get clogged with gunk anyway.
	..()

/datum/reagent/medicine/pancrazine
	name = "Pancrazine"
	description = "A second generation Tecetian research chemical developed as the byproduct of the terraforming process. This medication heals blood toxicity, working faster the more active the patient's metabolism is. A common side effect reported is a feeling of drunkenness."
	color = "#c3915d"

/datum/reagent/medicine/pancrazine/on_mob_life(mob/living/carbon/human/M, seconds_per_tick, times_fired)
	var/bonus = 0 //in practice will always be at least one since it has itself
	for(var/r in M.reagents.reagent_list)
		bonus += 1
	M.adjustToxLoss(-0.5 * (bonus + 1))
	M.adjust_drunk_effect(sqrt(volume) * (pick(5,30) + 15 * bonus) * ALCOHOL_RATE * REM)
	..()
	return TRUE

/datum/reagent/medicine/pancrazine/overdose_process(mob/living/M, seconds_per_tick, times_fired)
	. = ..()
	if(SPT_PROB(30, seconds_per_tick))
		M.set_timed_status_effect(5 SECONDS * REM, STATUS_EFFECT_DIZZY, only_if_higher = TRUE)
		M.set_timed_status_effect(10 SECONDS * REM, STATUS_EFFECT_JITTER, only_if_higher = TRUE)
	if(SPT_PROB(10, seconds_per_tick))
		M.adjust_disgust(33)

/datum/reagent/medicine/gjalrazine
	name = "Gjalrazine"
	description = "A plasma-derieved syrum that stimulates the body's natural defenses against toxins. Injection forces the body to start purging toxins, at cost of a rising sense of disgust. Overdose causes the substance to start binding to blood cells, causing blood toxicity."
	reagent_state = LIQUID
	color = "#8CDF24"
	metabolization_rate = 0.75 * REAGENTS_METABOLISM
	overdose_threshold = 12

/datum/reagent/medicine/gjalrazine/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	M.adjustToxLoss(-1.5 * REM * seconds_per_tick, 0)
	if(SPT_PROB(12.5, seconds_per_tick))
		M.adjust_disgust(1)
	. = 1
	..()

/datum/reagent/medicine/gjalrazine/expose_mob(mob/living/M, method, reac_volume, show_message, touch_protection)
	. = ..()
	if((method in list(TOUCH, PATCH, INGEST, INJECT)) && M.stat != DEAD)
		if(method == INGEST)
			M.adjustOrganLoss(ORGAN_SLOT_STOMACH, reac_volume)
			to_chat(M, "Your stomach cramps!")
			SEND_SIGNAL(M, COMSIG_ADD_MOOD_EVENT, "painful_medicine", /datum/mood_event/painful_medicine)
		M.adjustToxLoss(-reac_volume*4)
		M.set_disgust(30)
		M.set_timed_status_effect(5 SECONDS * REM, STATUS_EFFECT_DIZZY, only_if_higher = TRUE)

/datum/reagent/medicine/gjalrazine/overdose_process(mob/living/M, seconds_per_tick, times_fired)
	. = ..()
	M.set_timed_status_effect(30 SECONDS * REM, STATUS_EFFECT_DIZZY, only_if_higher = TRUE)
	M.adjust_disgust(15 * seconds_per_tick * REM)
	M.adjustToxLoss(2 * REM * seconds_per_tick, 0)

/// OXYGEN REAGENTS ///

// oxygen has good reason to be less complicated because it's major causes are suffocating and blood loss
// blood loss has treatment methods aside from these meds
// and suffocation shouldn't be a major affair

/datum/reagent/medicine/dexalin
	name = "Dexalin"
	description = "A medication that rapidly restores blood oxygenation. Overdose reverses this effect."
	reagent_state = LIQUID
	color = "#0080FF"
	overdose_threshold = 30

/datum/reagent/medicine/dexalin/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	M.adjustOxyLoss(-1 * REM * seconds_per_tick, 0)
	..()
	. = 1

/datum/reagent/medicine/dexalin/overdose_process(mob/living/M, seconds_per_tick, times_fired)
	M.adjustOxyLoss(2 * REM * seconds_per_tick, 0)
	..()
	. = 1

/datum/reagent/medicine/salbutamol
	name = "Salbutamol"
	description = "A potent bronchodilator capable of increasing the amount of gas inhaled by the lungs. Is highly effective at shutting down asthma attacks, \
		but only when inhaled. Overdose causes over-dilation, resulting in reduced lung function. "
	taste_description = "bitter and salty air"
	overdose_threshold = 30
	color = "#8df5f0"
	metabolization_rate = 0.5 * REAGENTS_METABOLISM
	//chemical_flags = REAGENT_CAN_BE_SYNTHESIZED

	/// The decrement we will apply to the received_pressure_mult of our targets lungs.
	var/pressure_mult_increment = 0.4
	/// After this many cycles of overdose, we activate secondary effects.
	var/secondary_overdose_effect_cycle_threshold = 40
	/// We stop increasing stamina damage once we reach this number.
	var/maximum_od_stamina_damage = 80

/datum/reagent/medicine/salbutamol/expose_mob(mob/living/M, method = TOUCH, reac_volume, show_message = TRUE, touch_protection = 0)
	var/datum/status_effect/lung_inflammation/asthma = M.has_status_effect(/datum/status_effect/lung_inflammation)
	if(asthma)
		asthma.adjust_salbutamol_levels(reac_volume)
	return ..()

/datum/reagent/medicine/salbutamol/on_mob_metabolize(mob/living/affected_mob)
	. = ..()

	if (!iscarbon(affected_mob))
		return

	// has additional effects on asthma, but that's handled in the quirk

	RegisterSignal(affected_mob, COMSIG_CARBON_LOSE_ORGAN, PROC_REF(holder_lost_organ))
	RegisterSignal(affected_mob, COMSIG_CARBON_GAIN_ORGAN, PROC_REF(holder_gained_organ))
	var/mob/living/carbon/carbon_mob = affected_mob
	var/obj/item/organ/lungs/holder_lungs = carbon_mob.getorganslot(ORGAN_SLOT_LUNGS)
	holder_lungs?.adjust_received_pressure_mult(pressure_mult_increment)

/datum/reagent/medicine/salbutamol/on_mob_end_metabolize(mob/living/affected_mob)
	. = ..()

	if (!iscarbon(affected_mob))
		return

	UnregisterSignal(affected_mob, list(COMSIG_CARBON_LOSE_ORGAN, COMSIG_CARBON_GAIN_ORGAN))
	var/mob/living/carbon/carbon_mob = affected_mob
	var/obj/item/organ/lungs/holder_lungs = carbon_mob.getorganslot(ORGAN_SLOT_LUNGS)
	holder_lungs?.adjust_received_pressure_mult(-pressure_mult_increment)

/datum/reagent/medicine/salbutamol/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	. = ..()
	if(!M.failed_last_breath) // accelerate recovery from suffocation, but only if they can actually breathe
		M.adjustOxyLoss(-1.5 * REM * seconds_per_tick, FALSE)
	if(M.losebreath >= 4)
		M.losebreath -= 2

/datum/reagent/medicine/salbutamol/overdose_process(mob/living/affected_mob, seconds_per_tick, times_fired)
	. = ..()

	if (!iscarbon(affected_mob))
		return

	var/mob/living/carbon/carbon_mob = affected_mob
	if (SPT_PROB(25, seconds_per_tick))
		carbon_mob.adjust_timed_status_effect(2 SECONDS, STATUS_EFFECT_JITTER, 20 SECONDS)
	if (SPT_PROB(35, seconds_per_tick))
		if (prob(60))
			carbon_mob.losebreath += 1
			to_chat(affected_mob, span_danger("Your diaphram spasms and you find yourself unable to breathe!"))
		else
			carbon_mob.breathe(seconds_per_tick, times_fired)
			to_chat(affected_mob, span_danger("Your diaphram spasms and you unintentionally take a breath!"))

	if (current_cycle > secondary_overdose_effect_cycle_threshold)
		if (SPT_PROB(30, seconds_per_tick))
			carbon_mob.adjust_eye_blur_up_to(3, 15)
		if (carbon_mob.getStaminaLoss() < maximum_od_stamina_damage)
			carbon_mob.adjustStaminaLoss(seconds_per_tick)

/datum/reagent/medicine/salbutamol/proc/holder_lost_organ(datum/source, obj/item/organ/lost)
	SIGNAL_HANDLER

	if (istype(lost, /obj/item/organ/lungs))
		var/obj/item/organ/lungs/holder_lungs = lost
		holder_lungs.adjust_received_pressure_mult(-pressure_mult_increment)

/datum/reagent/medicine/salbutamol/proc/holder_gained_organ(datum/source, obj/item/organ/gained)
	SIGNAL_HANDLER

	if (istype(gained, /obj/item/organ/lungs))
		var/obj/item/organ/lungs/holder_lungs = gained
		holder_lungs.adjust_received_pressure_mult(pressure_mult_increment)

/datum/reagent/medicine/inaprovaline
	name = "Inaprovaline"
	description = "Stabilizes the breathing of patients. Good for those in critical condition."
	reagent_state = LIQUID
	color = "#A4D8D8"

/datum/reagent/medicine/inaprovaline/on_mob_life(mob/living/carbon/M)
	if(M.losebreath >= 5)
		M.losebreath -= 5
	..()

/// RADIATION REAGENTS ///

/datum/reagent/medicine/anti_rad
	name = "Emergency Radiation Purgant" //taking real names
	description = "Rapidly purges radiation from the body."
	reagent_state = LIQUID
	color = "#E6FFF0"
	metabolization_rate = 0.5 * REAGENTS_METABOLISM

/datum/reagent/medicine/anti_rad/on_mob_metabolize(mob/living/L)
	to_chat(L, span_warning("Your stomach starts to churn and cramp!"))
	. = ..()

/datum/reagent/medicine/anti_rad/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	M.radiation = max(M.radiation - rand(25 * seconds_per_tick, 75 * seconds_per_tick), 0)
	M.adjust_disgust(2 * REM * seconds_per_tick)
	..()
	. = 1

/datum/reagent/medicine/potass_iodide
	name = "Potassium Iodide"
	description = "Efficiently restores low radiation damage."
	reagent_state = LIQUID
	color = "#BAA15D"
	metabolization_rate = 2 * REAGENTS_METABOLISM

/datum/reagent/medicine/potass_iodide/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	if(M.radiation > 0)
		M.radiation -= min(M.radiation, 8)
	..()

/datum/reagent/medicine/pen_acid
	name = "Pentetic Acid"
	description = "Reduces massive amounts of radiation and toxin damage while purging other chemicals from the body."
	reagent_state = LIQUID
	color = "#E6FFF0"
	metabolization_rate = 0.5 * REAGENTS_METABOLISM

/datum/reagent/medicine/pen_acid/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	M.radiation -= max(M.radiation-RAD_MOB_SAFE, 0)/50
	M.adjustToxLoss(-1 * REM * seconds_per_tick, 0)
	for(var/datum/reagent/R in M.reagents.reagent_list)
		if(R != src)
			M.reagents.remove_reagent(R.type, 1 * seconds_per_tick)
	..()
	. = 1

/// MULTI-DAMAGE REAGENTS ///


/datum/reagent/medicine/synthflesh
	name = "Synthflesh"
	description = "A multipurpose synthetic flesh agent, applied topically it causes flesh to rapidly regrow. Injected it causes the subject to rapidly heal, though this does weaken connective tissue for a time."
	reagent_state = LIQUID
	color = "#FFEBEB"
	metabolization_rate = 0.5 * REAGENTS_METABOLISM

/datum/reagent/medicine/synthflesh/expose_mob(mob/living/M, method=TOUCH, reac_volume,show_message = 1) //Touch application converts brute and burn to oxy at a 1u for 1 damage rate for splashed beakers, 1u for 2 damage for patches and hypos/medsprays
	if(iscarbon(M))
		var/mob/living/carbon/carbies = M
		if (carbies.stat == DEAD)
			show_message = 0
		if(method in list(PATCH, TOUCH, VAPOR))
			if(method in list(PATCH))
				var/harmies = min(carbies.getBruteLoss(),carbies.adjustBruteLoss(-2 * reac_volume)*-1)
				var/burnies = min(carbies.getFireLoss(),carbies.adjustFireLoss(-2 * reac_volume)*-1)
				carbies.adjustOxyLoss((harmies+burnies)*1)
			else
				var/harmies = min(carbies.getBruteLoss(),carbies.adjustBruteLoss(-1 * reac_volume)*-1)
				var/burnies = min(carbies.getFireLoss(),carbies.adjustFireLoss(-1 * reac_volume)*-1)
				carbies.adjustOxyLoss((harmies+burnies)*1)
			for(var/i in carbies.all_wounds)
				var/datum/wound/iter_wound = i
				iter_wound.on_synthflesh(reac_volume)
			carbies.reagents.remove_reagent(/datum/reagent/medicine/synthflesh, reac_volume)
			if(show_message)
				to_chat(carbies, span_danger("You feel your burns and bruises healing! It stings like hell!"))
			SEND_SIGNAL(carbies, COMSIG_ADD_MOOD_EVENT, "painful_medicine", /datum/mood_event/painful_medicine)
			if(HAS_TRAIT_FROM(M, TRAIT_HUSK, "burn") && carbies.getFireLoss() < THRESHOLD_UNHUSK && (carbies.reagents.get_reagent_amount(/datum/reagent/medicine/synthflesh) + reac_volume >= 100))
				carbies.cure_husk("burn")
				carbies.visible_message("<span class='nicegreen'>A rubbery liquid coats [carbies]'s burns. [carbies] looks a lot healthier!") //we're avoiding using the phrases "burnt flesh" and "burnt skin" here because carbies could be a skeleton or something
	..()
	return TRUE

//Synthflesh injection. Its a healing over time like indomide that ramps up, the down side is it gves a massive incoming damage multiplier which also ramps up.
/datum/reagent/medicine/synthflesh/on_mob_metabolize(mob/living/carbon/M)
	if ishuman(M)
		M.apply_status_effect(/datum/status_effect/synthflesh)

/datum/reagent/medicine/synthflesh/on_mob_life(mob/living/carbon/human/M)
	var/mob/living/carbon/human/subject = M
	switch(src.current_cycle)
		if(-INFINITY to 50)
			if(prob(1))
				to_chat(M, span_danger("You feel your flesh move on its own."))
		if(50 to 100)
			if(prob(5))
				M.vomit(0,TRUE,FALSE,1,FALSE, FALSE, FALSE,)
				SEND_SIGNAL(subject, COMSIG_ADD_MOOD_EVENT, "Synthflesh Blood", /datum/mood_event/synthfleshminor) //Excess synthflesh is exhaled as blood, no mechanical effect but its fun(?)
				subject.visible_message("<span class='warning'>[subject] coughs up some blood!")
		if(100 to INFINITY) //This is the part where we "Overdose" not really dangerous but it rapidly clears synthflesh, because we're already at a 4x incoming damage mult and 10 damage healed a tick.
			if(prob(5))
				subject.visible_message("<span class='boldwarning'>[subject] suddenly coughs up chunks of flesh!")
				to_chat(M, span_userdanger("You throw up a mass of what looks like minced meat and blood!"))
				SEND_SIGNAL(subject, COMSIG_ADD_MOOD_EVENT, "Synthflesh OD", /datum/mood_event/synthfleshOD)
				M.spawn_gibs()
				M.vomit(0,TRUE,FALSE,1,FALSE, FALSE, FALSE,)
				M.AdjustParalyzed(15)
				M.reagents.remove_reagent(/datum/reagent/medicine/synthflesh, 20)
	return ..()

/datum/reagent/medicine/cryoxadone
	name = "Cryoxadone"
	description = "A chemical mixture with almost magical healing powers. Its main limitation is that the patient's body temperature must be under 270K for it to metabolise correctly."
	color = "#0000C8"
	taste_description = "sludge"

// Cryoxadone slowly heals pain, like wounds.
// It also helps against shock, sort of.
/datum/reagent/medicine/cryoxadone/on_mob_metabolize(mob/living/carbon/user)
	ADD_TRAIT(user, TRAIT_ABATES_SHOCK, type) // To negate the fact that being cold is bad for shock

/datum/reagent/medicine/cryoxadone/on_mob_end_metabolize(mob/living/carbon/user)
	. = ..()
	user.unset_pain_mod(type)
	REMOVE_TRAIT(user, TRAIT_ABATES_SHOCK, type)

/datum/reagent/medicine/cryoxadone/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	var/power = -0.000015 * (M.bodytemperature ** 2) + 3 * seconds_per_tick

	M.set_pain_mod(type, 0.5) // Heal pain faster
	M.cause_pain(BODY_ZONES_ALL, -0.25 * power * REM * seconds_per_tick)
	if(M.bodytemperature < T0C)
		M.adjustOxyLoss(-3 * power, 0)
		M.adjustBruteLoss(-power, 0)
		M.adjustFireLoss(-power, 0)
		M.adjustToxLoss(-power, 0, TRUE) //heals TOXINLOVERs
		M.adjustCloneLoss(-power, 0)
		for(var/i in M.all_wounds)
			var/datum/wound/iter_wound = i
			iter_wound.on_xadone(power)
		REMOVE_TRAIT(M, TRAIT_DISFIGURED, TRAIT_GENERIC) //fixes common causes for disfiguration
		. = 1
	metabolization_rate = REAGENTS_METABOLISM * (0.00001 * (M.bodytemperature ** 2) + 0.5)
	..()

/datum/reagent/medicine/hunter_extract
	name = "Hunter's Extract"
	description = "An extract of floral compounds and exotic frontier bacteria. Heals the user in small doses, but is extremely toxic otherwise."
	color = "#6B372E" //dark and red like lavaland
	metabolization_rate = REAGENTS_METABOLISM * 0.5
	overdose_threshold = 10

/datum/reagent/medicine/hunter_extract/expose_mob(mob/living/M, method=TOUCH, reac_volume, show_message = 1)
	ADD_TRAIT(M, TRAIT_NOLIMBDISABLE, TRAIT_GENERIC)
	..()

/datum/reagent/medicine/hunter_extract/on_mob_end_metabolize(mob/living/M)
	REMOVE_TRAIT(M, TRAIT_NOLIMBDISABLE, TRAIT_GENERIC)
	..()

/datum/reagent/medicine/hunter_extract/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	M.adjustFireLoss(-0.5 * REM * seconds_per_tick, 0)
	M.adjustBruteLoss(-0.5 * REM * seconds_per_tick, 0)
	M.adjustToxLoss(-0.5 * REM * seconds_per_tick, 0)
	if(M.health <= M.crit_threshold)
		M.adjustOxyLoss(-0.5 * REM * seconds_per_tick, 0)
	..()
	return TRUE

/datum/reagent/medicine/hunter_extract/overdose_process(mob/living/M)		// Thanks to actioninja
	if(prob(2) && iscarbon(M))
		var/selected_part = pick(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
		var/obj/item/bodypart/bp = M.get_bodypart(selected_part)
		if(bp)
			M.visible_message(span_warning("[M] feels a spike of pain!!"), span_danger("You feel a spike of pain!!"))
			bp.receive_damage(0, 0, 200)
		else	//SUCH A LUST FOR REVENGE!!!
			to_chat(M, span_warning("A phantom limb hurts!"))
	return ..()


/datum/reagent/medicine/panacea
	name = "Panacea"
	description = "One of the developments of the frontier, Panacea is a term for a variety of mildly-anomalous substances usually found within Frontier space. Despite disparate origins, they all share a similar effect of slowly healing the body. Overdosing on them causes this effect to reverse."
	reagent_state = LIQUID
	color = "#98048e"
	metabolization_rate = 0.25 * REAGENTS_METABOLISM
	overdose_threshold = 30
	var/healing = 0.5

/datum/reagent/medicine/panacea/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	M.adjustToxLoss(-healing * REM * seconds_per_tick, 0)
	M.adjustOxyLoss(-healing * REM * seconds_per_tick, 0)
	M.adjustBruteLoss(-healing * REM * seconds_per_tick, 0)
	M.adjustFireLoss(-healing * REM * seconds_per_tick, 0)
	..()
	. = 1

/datum/reagent/medicine/panacea/overdose_process(mob/living/M, seconds_per_tick, times_fired)
	M.adjustToxLoss(healing * 1.5 * seconds_per_tick, 0)
	M.adjustOxyLoss(healing * 1.5 * seconds_per_tick, 0)
	M.adjustBruteLoss(healing * 1.5 * seconds_per_tick, FALSE, FALSE, BODYTYPE_ORGANIC)
	M.adjustFireLoss(healing * 1.5 * seconds_per_tick, FALSE, FALSE, BODYTYPE_ORGANIC)
	..()
	. = 1

/datum/reagent/medicine/panacea/effluvial
	name = "Effluvial Panacea"
	description = "A waste product of industrial processes to synthesize Panacea, or more often, an impure form, Effluvial Panacea has the same effects as true panacea, simply reduced in effectiveness."
	color = "#c936bf"
	healing = 0.2

/datum/reagent/medicine/panacea/effluvial/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	if(SPT_PROB(12.5, seconds_per_tick))
		M.adjustOrganLoss(ORGAN_SLOT_HEART, 0.25 * seconds_per_tick)
	..()
	. = 1

/datum/reagent/medicine/stimulants
	name = "Indoril Stimulant"
	description = "Increases stun resistance and movement speed in addition to restoring minor damage and weakness. Overdose causes weakness and toxin damage."
	color = "#78008C"
	metabolization_rate = 0.5 * REAGENTS_METABOLISM
	overdose_threshold = 60
	pain_modifier = 0.5

/datum/reagent/medicine/stimulants/on_mob_metabolize(mob/living/L)
	..()
	L.add_movespeed_modifier(/datum/movespeed_modifier/reagent/stimulants)
	ADD_TRAIT(L, TRAIT_STUNRESISTANCE, type)

/datum/reagent/medicine/stimulants/on_mob_end_metabolize(mob/living/L)
	L.remove_movespeed_modifier(/datum/movespeed_modifier/reagent/stimulants)
	REMOVE_TRAIT(L, TRAIT_STUNRESISTANCE, type)
	..()

/datum/reagent/medicine/stimulants/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	if(M.health < 50 && M.health > 0)
		M.adjustOxyLoss(-0.5 * REM * seconds_per_tick, 0)
		M.adjustToxLoss(-0.5 * REM * seconds_per_tick, 0)
		M.adjustBruteLoss(-0.5 * REM * seconds_per_tick, 0)
		M.adjustFireLoss(-0.5 * REM * seconds_per_tick, 0)
	M.AdjustAllImmobility(-60)
	M.adjustStaminaLoss(-2.5 * REM * seconds_per_tick, 0)
	..()
	. = 1

/datum/reagent/medicine/stimulants/overdose_process(mob/living/M, seconds_per_tick, times_fired)
	if(SPT_PROB(20, seconds_per_tick))
		M.adjustStaminaLoss(2.5*REM, 0)
		M.adjustToxLoss(1*REM, 0)
		M.losebreath++
		. = 1
	..()

/datum/reagent/medicine/cureall
	name = "Cureall Solution"
	description = "A diluted solution created from plasmatic binding of Alvitane, Indomide, and charcoal. Slowly restores all types of damage."
	reagent_state = LIQUID
	color = "#C8A5DC"
	taste_description = "still water"
	overdose_threshold = 30

/datum/reagent/medicine/cureall/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	M.adjustBruteLoss(-0.15 * REM * seconds_per_tick, 0)
	M.adjustFireLoss(-0.15 * REM * seconds_per_tick, 0)
	M.adjustToxLoss(-0.15 * REM * seconds_per_tick, 0)
	. = 1
	..()

/datum/reagent/medicine/cureall/overdose_process(mob/living/M, seconds_per_tick, times_fired)
	if(prob(50))
		M.adjustBruteLoss(0.25 * REM * seconds_per_tick, 0)
		M.adjustFireLoss(0.25 * REM * seconds_per_tick, 0)
		M.adjustToxLoss(0.25 * REM * seconds_per_tick, 0)
		. = 1
	..()

/// CRIT REAGENTS ///

/datum/reagent/medicine/epinephrine
	name = "Epinephrine"
	description = "Very minor boost to stun resistance. Slowly heals damage if a patient is in critical condition, as well as regulating oxygen loss. Overdose causes weakness and toxin damage."
	reagent_state = LIQUID
	color = "#D2FFFA"
	metabolization_rate = 0.25 * REAGENTS_METABOLISM
	overdose_threshold = 30
	pain_modifier = 0.9

/datum/reagent/medicine/epinephrine/on_mob_metabolize(mob/living/carbon/M)
	..()
	ADD_TRAIT(M, TRAIT_NOCRITDAMAGE, type)
	ADD_TRAIT(M, TRAIT_ABATES_SHOCK, type)

/datum/reagent/medicine/epinephrine/on_mob_end_metabolize(mob/living/carbon/M)
	REMOVE_TRAIT(M, TRAIT_NOCRITDAMAGE, type)
	REMOVE_TRAIT(M, TRAIT_ABATES_SHOCK, type)
	..()

/datum/reagent/medicine/epinephrine/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	if(M.health <= M.crit_threshold)
		M.adjustToxLoss(-0.25 * REM * seconds_per_tick, 0)
		M.adjustBruteLoss(-0.25 * REM * seconds_per_tick, 0)
		M.adjustFireLoss(-0.25 * REM * seconds_per_tick, 0)
		M.adjustOxyLoss(-0.25 * REM * seconds_per_tick, 0)
	if(M.losebreath >= 4)
		M.losebreath -= 2
	if(M.losebreath < 0)
		M.losebreath = 0
	M.adjustStaminaLoss(-0.25 * REM * seconds_per_tick, 0)
	. = 1
	if(prob(20))
		M.AdjustAllImmobility(-20)
	..()

/datum/reagent/medicine/epinephrine/overdose_process(mob/living/M, seconds_per_tick, times_fired)
	if(SPT_PROB(17, seconds_per_tick))
		M.adjustStaminaLoss(1.25 * REM * seconds_per_tick, 0)
		M.adjustToxLoss(0.5 * REM * seconds_per_tick, 0)
		M.losebreath++
		. = 1
	..()

/datum/reagent/medicine/atropine
	name = "Atropine"
	description = "If a patient is in critical condition, rapidly heals all damage types as well as regulating oxygen in the body. Excellent for stabilizing wounded patients."
	reagent_state = LIQUID
	color = "#1D3535" //slightly more blue, like epinephrine
	metabolization_rate = 0.25 * REAGENTS_METABOLISM
	overdose_threshold = 35
	pain_modifier = 0.8

// Atropine fills a simliar niche to epinephrine
/datum/reagent/medicine/atropine
	pain_modifier = 0.8

/datum/reagent/medicine/atropine/on_mob_metabolize(mob/living/carbon/M)
	..()
	ADD_TRAIT(M, TRAIT_ABATES_SHOCK, type)

/datum/reagent/medicine/atropine/on_mob_end_metabolize(mob/living/carbon/M)
	REMOVE_TRAIT(M, TRAIT_ABATES_SHOCK, type)
	..()

/datum/reagent/medicine/atropine/on_mob_life(mob/living/carbon/M, seconds_per_tick, times_fired)
	if(M.health <= M.crit_threshold)
		M.adjustToxLoss(-1 * REM * seconds_per_tick, 0)
		M.adjustBruteLoss(-1 * REM * seconds_per_tick, 0)
		M.adjustFireLoss(-1 * REM * seconds_per_tick, 0)
		M.adjustOxyLoss(-2.5 * REM * seconds_per_tick, 0)
		. = 1
	M.losebreath = 0
	if(SPT_PROB(10, seconds_per_tick))
		M.set_timed_status_effect(10 SECONDS * REM, STATUS_EFFECT_JITTER, only_if_higher = TRUE)
		M.set_timed_status_effect(10 SECONDS * REM, STATUS_EFFECT_DIZZY, only_if_higher = TRUE)
	..()

/datum/reagent/medicine/atropine/overdose_process(mob/living/M, seconds_per_tick, times_fired)
	M.adjustToxLoss(0.25 * REM * seconds_per_tick, 0)
	. = 1
	M.set_timed_status_effect(2 SECONDS * REM, STATUS_EFFECT_JITTER, only_if_higher = TRUE)
	M.adjust_timed_status_effect(2 SECONDS * REM, STATUS_EFFECT_DIZZY, max_duration = 20 SECONDS)
	..()
