/datum/component/riposte
	/// Length of time after missing a parry before it can be used again.
	var/miss_cooldown
	/// Length of time while the parry is active.
	var/parry_window
	/// Requires the weapon to be wielded.
	var/needs_wield
	/// Extra examine info.
	var/extra_examine
	/// Special actions called on successful parry. (obj/item/weapon, mob/living/user, mob/living/target)
	var/datum/callback/on_riposte

	var/riposte_time = 0
	COOLDOWN_DECLARE(riposte_cd)

/datum/component/riposte/Initialize(miss_cooldown = 2 SECONDS, parry_window = 0.8 SECONDS, needs_wield = FALSE, datum/callback/on_riposte, extra_examine, ...)
	if(!isitem(parent))
		return COMPONENT_INCOMPATIBLE
	src.miss_cooldown = miss_cooldown
	src.parry_window = parry_window
	src.needs_wield = needs_wield
	src.extra_examine = extra_examine
	if(on_riposte)
		src.on_riposte = on_riposte

/datum/component/riposte/RegisterWithParent()
	RegisterSignal(parent, COMSIG_ITEM_PRE_ATTACK_SECONDARY, PROC_REF(on_pre_attack))
	RegisterSignal(parent, COMSIG_ITEM_AFTERATTACK_SECONDARY, PROC_REF(on_afterattack))
	RegisterSignal(parent, COMSIG_ITEM_HIT_REACT, PROC_REF(on_hit_react))
	RegisterSignal(parent, COMSIG_ATOM_EXAMINE, PROC_REF(on_examine))

/datum/component/riposte/UnregisterFromParent()
	UnregisterSignal(parent, list(COMSIG_ITEM_PRE_ATTACK_SECONDARY, COMSIG_ITEM_AFTERATTACK_SECONDARY, COMSIG_ITEM_HIT_REACT, COMSIG_ATOM_EXAMINE))

/datum/component/riposte/proc/on_examine(datum/source, mob/user, list/examine_text)
	SIGNAL_HANDLER
	if(!user.mind?.has_skill(/datum/skill/swordfighting))
		return
	examine_text += span_nicegreen("<b>Right-Clicking</b> with this weapon before an incoming melee attack will interrupt it with a riposte![extra_examine ? " [extra_examine]" : ""]")

/datum/component/riposte/proc/on_pre_attack(obj/item/weapon, atom/target_atom, mob/user, params)
	SIGNAL_HANDLER
	start_parry(weapon, user)
	return COMPONENT_SECONDARY_CANCEL_ATTACK_CHAIN

/datum/component/riposte/proc/on_afterattack(obj/item/weapon, atom/target, mob/user, proximity_flag, click_parameters)
	SIGNAL_HANDLER
	if(proximity_flag)
		return NONE
	start_parry(weapon, user)
	return COMPONENT_SECONDARY_CANCEL_ATTACK_CHAIN

/datum/component/riposte/proc/start_parry(obj/item/weapon, mob/user)
	if(!COOLDOWN_FINISHED(src, riposte_cd))
		return
	if(!user.mind?.has_skill(/datum/skill/swordfighting))
		return
	if(needs_wield && !HAS_TRAIT(weapon, TRAIT_WIELDED))
		weapon.balloon_alert(user, "wield it first!")
		return
	riposte_time = world.time + parry_window
	playsound(weapon, 'sound/weapons/punchmiss.ogg', 40, TRUE)
	COOLDOWN_START(src, riposte_cd, miss_cooldown)

/datum/component/riposte/proc/on_hit_react(obj/item/weapon, mob/living/carbon/human/owner, atom/movable/hitby, attack_text, final_block_chance, damage, attack_type)
	if(!(attack_type & NON_PROJECTILE_ATTACKS))
		return NONE
	if(world.time > riposte_time)
		return NONE
	COOLDOWN_RESET(src, riposte_cd)
	playsound(weapon, 'sound/weapons/effects/deflect.ogg', 100)
	weapon.balloon_alert(owner, "riposte!")
	var/mob/living/fool
	if(ismob(hitby))
		fool = hitby
	else if(ismob(hitby.loc))
		fool = hitby.loc
	else
		CRASH("Could not find the mob responsible for [hitby] ([hitby.type]) triggering a riposte!")
	fool.visible_message(
		span_notice("[owner] expertly deflects [attack_text]!"),
		span_userdanger("As you're about to hit [owner], [owner.p_they()] suddenly strikes first!")
	)
	weapon.melee_attack_chain(owner, fool)
	owner.changeNext_move(0)
	on_riposte?.Invoke(owner, fool, attack_type)
	return COMPONENT_HIT_REACTION_BLOCK
