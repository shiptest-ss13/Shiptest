// Electrical wounds are special and can be applied from any physical damage type, they get to be their own thing

/datum/wound/electric
	name = "Electrical Wound"
	sound_effect = 'sound/effects/light_flicker.ogg'
	wound_flags = NUMBS_BODYPART
	bio_state_required = BIO_METAL

	/// The organ currently being affected by this wound.
	var/obj/item/organ/affected_organ
	// handles the cooldown of the damage
	var/shocktime = 60 SECONDS
	COOLDOWN_DECLARE(getshocked)

/datum/wound_pregen_data/electric
	abstract = TRUE
	required_limb_biostate = BIO_WIRED

	required_wounding_types = list(WOUND_PIERCE, WOUND_BURN)
	mangled_wounding_types = list(WOUND_SLASH = ANATOMY_INTERIOR)

	wound_series = WOUND_SERIES_WIRED_ELECTRICAL

/datum/wound/electric/severe
	name = "Damaged Electronics"
	desc = "Patient's electronics are severely damaged, loose wires are damaging internal components."
	treat_text = "Recommend replacement of internal wiring."
	examine_desc = "occasionally sparks"
	occur_text = "emits a shower of sparks"
	threshold_penalty = 20
	severity = WOUND_SEVERITY_SEVERE
	disabling = FALSE
	processes = TRUE
	shocktime = 60 SECONDS

/datum/wound_pregen_data/electric/damaged
	abstract = FALSE

	wound_path_to_generate = /datum/wound/electric/severe
	threshold_minimum = 70

/datum/wound/electric/critical
	name = "Short Circuit"
	desc = "Patient's internal circuitry is shorted, causing significant power drain and loss of function."
	treat_text = "Recommend replacement of internal electronics and wiring."
	examine_desc = "is twitching and emitting electrical arcs"
	occur_text = "arcs as its electronics short out"
	threshold_penalty = 30
	sound_effect = 'sound/machines/defib_zap.ogg'
	disabling = TRUE
	processes = TRUE
	wound_flags = MANGLES_EXTERIOR | NUMBS_BODYPART
	severity = WOUND_SEVERITY_CRITICAL
	shocktime = 45 SECONDS

/datum/wound_pregen_data/electric/shorted
	abstract = FALSE

	wound_path_to_generate = /datum/wound/electric/critical
	threshold_minimum = 110

/datum/wound/electric/replace_wound(datum/wound/electric/new_wound, smited, attack_direction)
	if(istype(new_wound, /datum/wound/electric))
		new_wound.affected_organ = affected_organ
	return ..()

/datum/wound/electric/handle_process(seconds_per_tick, times_fired)
	if(!victim)
		return
	if(victim.mob_biotypes & MOB_ROBOTIC)
		victim.adjust_nutrition(severity * -WOUND_ELECTRIC_POWER_DRAIN)
	if(!COOLDOWN_FINISHED(src, getshocked))
		return
	victim.apply_damage(5, BURN, limb, wound_bonus = CANT_WOUND)
	do_sparks(1,FALSE,victim)
	COOLDOWN_START(src, getshocked, shocktime)


