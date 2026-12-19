#define ABSORB_BRUTE_INDEX 1
#define ABSORB_BURN_INDEX 2

/// Regenerates a portion of damage received over time.
/datum/component/deferred_damage
	/// Portion of damage dealt/healed.
	var/damage_amt
	/// Time needed to finish.
	var/damage_time
	/// Amount of damage absorbed since last process.
	var/list/absorbed_damage = list(0, 0)
	/// Which type to store in the damage queue.
	var/datum/damage_source/damage_source_type = /datum/damage_source
	/// List of damage sources to process every tick.
	var/list/damage_queue = list()

/// Amount should be set negative for healing.
/datum/component/deferred_damage/Initialize(amount = 0.667, time = 6 SECONDS, ...)
	if(!isliving(parent))
		return COMPONENT_INCOMPATIBLE
	damage_amt = amount
	damage_time = time
	if(amount < 0)
		damage_source_type = /datum/damage_source/heal
		damage_amt *= -1
	return ..()

/datum/component/deferred_damage/RegisterWithParent()
	RegisterSignal(parent, COMSIG_MOB_APPLY_DAMAGE, PROC_REF(on_damage))
	RegisterSignal(parent, COMSIG_MOB_LIFE, PROC_REF(on_life))

/datum/component/deferred_damage/UnregisterFromParent()
	UnregisterSignal(parent, list(COMSIG_MOB_APPLY_DAMAGE, COMSIG_MOB_LIFE))

/datum/component/deferred_damage/proc/on_damage(mob/living/abrams, damage, damagetype, def_zone, blocked)
	SIGNAL_HANDLER
	var/adjusted_damage = damage * damage_amt * (1 SECONDS / damage_time) * (100 - blocked) / 100
	if(adjusted_damage <= DAMAGE_PRECISION)
		return
	if(damagetype == BRUTE)
		absorbed_damage[ABSORB_BRUTE_INDEX] += damage
	if(damagetype == BURN)
		absorbed_damage[ABSORB_BURN_INDEX] += damage

/datum/component/deferred_damage/proc/on_life(mob/living/abrams, delta_time)
	SIGNAL_HANDLER
	var/total_absorbed = absorbed_damage[ABSORB_BRUTE_INDEX] + absorbed_damage[ABSORB_BURN_INDEX]
	if(total_absorbed >= DAMAGE_PRECISION)
		damage_queue.Add(new damage_source_type(world.time + damage_time, absorbed_damage[ABSORB_BRUTE_INDEX], absorbed_damage[ABSORB_BURN_INDEX]))
		absorbed_damage[ABSORB_BRUTE_INDEX] = 0
		absorbed_damage[ABSORB_BURN_INDEX] = 0
	for(var/datum/damage_source/dmg as anything in damage_queue)
		if(dmg.apply(abrams, delta_time)) // returns true if it's finished
			damage_queue -= dmg
			qdel(dmg)

/datum/damage_source
	var/end_time = 0
	var/brute_dmg = 0
	var/burn_dmg = 0

/datum/damage_source/New(time, brute, burn)
	. = ..()
	end_time = time
	brute_dmg = brute
	burn_dmg = burn

/datum/damage_source/proc/apply(mob/living/target, delta_time = SSMOBS_DT)
	target.take_overall_damage(brute_dmg * delta_time, burn_dmg * delta_time)
	if(world.time >= end_time)
		return TRUE

/datum/damage_source/heal/apply(mob/living/target, delta_time = SSMOBS_DT)
	target.heal_overall_damage(brute_dmg * delta_time, burn_dmg * delta_time)
	if(world.time >= end_time)
		return TRUE

#undef ABSORB_BRUTE_INDEX
#undef ABSORB_BURN_INDEX
