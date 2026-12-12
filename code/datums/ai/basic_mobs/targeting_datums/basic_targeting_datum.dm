///Datum for basic mobs to define what they can attack.
/datum/targetting_datum

///Returns true or false depending on if the target can be attacked by the mob
/datum/targetting_datum/proc/can_attack(mob/living/living_mob, atom/target)
	return

///Returns something the target might be hiding inside of
/datum/targetting_datum/proc/find_hidden_mobs(mob/living/living_mob, atom/target)
	var/atom/target_hiding_location
	if(istype(target.loc, /obj/structure/closet) || istype(target.loc, /obj/machinery/disposal) || istype(target.loc, /obj/machinery/sleeper))
		target_hiding_location = target.loc
	return target_hiding_location

/datum/targetting_datum/basic
	/// When we do our basic faction check, do we look for exact faction matches?
	var/check_factions_exactly = FALSE

/datum/targetting_datum/basic/can_attack(mob/living/living_mob, atom/the_target)
	if(isturf(the_target) || !the_target) // bail out on invalids
		return FALSE

	if(ismob(the_target)) //Target is in godmode, ignore it.
		var/mob/M = the_target
		if(M.status_flags & GODMODE)
			return FALSE

	if(living_mob.see_invisible < the_target.invisibility) //Target's invisible to us, forget it
		return FALSE

	if(isturf(the_target.loc) && living_mob.z != the_target.z) // z check will always fail if target is in a mech
		return FALSE

	if(isliving(the_target)) //Targetting vs living mobs
		var/mob/living/L = the_target
		if(faction_check(living_mob, L))
			return FALSE
		// how far down they can be and still be worth attacking, set by BB_TARGET_MINIMUM_STAT, like HARD_CRIT for mobs that finish people off
		var/stat_attack = living_mob.ai_controller?.blackboard[BB_TARGET_MINIMUM_STAT]
		if(L.stat > (isnull(stat_attack) ? CONSCIOUS : stat_attack) && !(L.stat != DEAD && ai_confirming_down(living_mob.ai_controller, L))) // we stay on whoever just dropped a moment, watching to be sure
			return FALSE
		return TRUE

	if(ismecha(the_target)) //Targetting vs mechas
		var/obj/mecha/M = the_target
		if(M.occupant)
			if(can_attack(living_mob, M.occupant)) //Can we attack the occupant?
				return TRUE

	if(istype(the_target, /obj/machinery/porta_turret)) //Cringe turret! kill it!
		var/obj/machinery/porta_turret/P = the_target
		if(P.in_faction(living_mob)) //Don't attack if the turret is in the same faction
			return FALSE
		//if(P.has_cover && !P.raised) //Don't attack invincible turrets
		//	return FALSE
		if(P.machine_stat & BROKEN) //Or turrets that are already broken
			return FALSE
		return TRUE

	return FALSE

/// Returns true if the mob and target share factions
/datum/targetting_datum/basic/proc/faction_check(mob/living/living_mob, mob/living/the_target)
	return living_mob.faction_check_mob(the_target, exact_match = check_factions_exactly)

/// Subtype more forgiving for items.
/// Careful, this can go wrong and keep a mob hyper-focused on an item it can't lose aggro on
/datum/targetting_datum/basic/allow_items
/datum/targetting_datum/basic/allow_items/can_attack(mob/living/living_mob, atom/the_target)
	. = ..()
	if(isitem(the_target))
		// trust fall exercise
		return TRUE

/// Subtype which doesn't care about faction
/// Mobs which retaliate but don't otherwise target seek should just attack anything which annoys them
/datum/targetting_datum/basic/ignore_faction

/datum/targetting_datum/basic/ignore_faction/faction_check(mob/living/living_mob, mob/living/the_target)
	return FALSE

/// Only fights those who've hurt us or stayed in our territory after a warning
/datum/targetting_datum/basic/territorial

/datum/targetting_datum/basic/territorial/can_attack(mob/living/living_mob, atom/the_target)
	var/datum/ai_controller/controller = living_mob.ai_controller
	if(controller && !is_enemy(controller, the_target))
		return FALSE
	return ..()

/datum/targetting_datum/basic/territorial/proc/is_enemy(datum/ai_controller/controller, atom/the_target)
	if(the_target == controller.blackboard[BB_BASIC_MOB_SHOT_BY])
		return TRUE
	if(the_target in controller.blackboard[BB_BASIC_MOB_RETALIATE_LIST])
		return TRUE
	if(the_target in controller.blackboard[BB_TERRITORY_TRESPASSERS])
		return TRUE
	var/obj/mecha/mech = the_target
	if(istype(mech) && mech.occupant)
		return is_enemy(controller, mech.occupant)
	return FALSE
