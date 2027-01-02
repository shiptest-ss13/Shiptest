/datum/element/knockback
	element_flags = ELEMENT_DETACH | ELEMENT_BESPOKE
	argument_hash_start_idx = 2

	/// Minimum knockback distance
	var/throw_min
	/// Maximum knockback distance
	var/throw_max
	/// Whether to check for being wielded
	var/needs_wielded
	/// Disables wallstuns
	var/gentle

/datum/element/knockback/Attach(datum/target, throw_min = 1, throw_max = 2, needs_wielded = FALSE, gentle = FALSE)
	if(!isitem(target) && !ismob(target))
		return ELEMENT_INCOMPATIBLE
	src.throw_min = throw_min
	src.throw_max = throw_max
	src.needs_wielded = needs_wielded
	src.gentle = gentle
	if(isitem(target))
		RegisterSignal(target, COMSIG_ITEM_POST_ATTACK, PROC_REF(on_item_attack))
	else
		RegisterSignal(target, COMSIG_HOSTILE_POST_ATTACKINGTARGET, PROC_REF(on_mob_attack))
	return ..()

/datum/element/knockback/Detach(datum/source, ...)
	UnregisterSignal(source, list(COMSIG_ITEM_POST_ATTACK, COMSIG_HOSTILE_POST_ATTACKINGTARGET))
	return ..()

/datum/element/knockback/proc/do_knockback(mob/living/user, mob/living/victim)
	if(victim.skill_check(/datum/skill/indomitable))
		return
	var/atom/throw_target = get_edge_target_turf(victim, get_dir(user, victim))
	if(!victim.anchored)
		victim.throw_at(throw_target, rand(throw_min, throw_max), 2, user, FALSE, gentle = gentle)

/datum/element/knockback/proc/on_item_attack(obj/item/weapon, mob/living/victim, mob/living/user)
	SIGNAL_HANDLER
	if(needs_wielded && !HAS_TRAIT(weapon, TRAIT_WIELDED))
		return
	do_knockback(user, victim)

/datum/element/knockback/proc/on_mob_attack(mob/living/user, mob/living/victim, result)
	SIGNAL_HANDLER
	if(!result)
		return
	do_knockback(user, victim)
