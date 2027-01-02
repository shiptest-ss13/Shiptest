#define TRAIT_TAIL_ATTACKING "tail_attacking"

/datum/element/tail_attack
	element_flags = ELEMENT_DETACH
	var/static/attack_turn_delay = 1
	var/static/list/attack_msg = list("smacks", "slaps", "whips")
	var/static/list/floor_msg = list(
		"knocks you over",
		"floors you",
		"sweeps you off your feet",
	)

/datum/element/tail_attack/Attach(datum/target)
	. = ..()
	if(!ishuman(target))
		return ELEMENT_INCOMPATIBLE
	RegisterSignal(target, COMSIG_HUMAN_EARLY_UNARMED_ATTACK, PROC_REF(on_user_click))

/datum/element/tail_attack/Detach(datum/source, ...)
	UnregisterSignal(source, list(COMSIG_HUMAN_EARLY_UNARMED_ATTACK, COMSIG_ATOM_DIR_CHANGE))
	return ..()

/datum/element/tail_attack/proc/on_user_click(mob/living/carbon/human/user, atom/target, list/modifiers)
	SIGNAL_HANDLER
	if(user.a_intent != INTENT_HARM && user.a_intent != INTENT_DISARM)
		return NONE
	if(!target || isnull(get_turf(target)))
		return NONE
	if(!modifiers[RIGHT_CLICK])
		return NONE
	if(modifiers[CTRL_CLICK] || modifiers[SHIFT_CLICK])
		return NONE
	var/obj/item/bodypart/tail/user_tail = user.get_bodypart(BODY_ZONE_TAIL)
	if(!user_tail?.weaponized)
		return NONE // weak ass tail
	if(user_tail.bodypart_disabled)
		return NONE
	if(user.next_move > world.time)
		return COMSIG_MOB_CANCEL_CLICKON
	if(HAS_TRAIT(user, TRAIT_TAIL_ATTACKING))
		return COMSIG_MOB_CANCEL_CLICKON
	INVOKE_ASYNC(src, PROC_REF(do_attack), user, target)
	return COMSIG_MOB_CANCEL_CLICKON

/// Only invoke this asynchronously or elsE I EAT YOUR FACE
/datum/element/tail_attack/proc/do_attack(mob/living/carbon/human/lizard, atom/target)
	ADD_TRAIT(lizard, TRAIT_TAIL_ATTACKING, type)
	lizard.changeNext_move(CLICK_CD_MELEE)
	lizard.face_atom(target)
	var/original_dir = lizard.dir
	RegisterSignal(lizard, COMSIG_ATOM_DIR_CHANGE, PROC_REF(on_set_dir))
	playsound(lizard, 'sound/weapons/punchmiss.ogg', 50, TRUE, -1)

	// round 1 (90 degrees)
	var/attack_dir = turn(original_dir, -90)
	lizard.setDir(attack_dir, forced = TRUE)
	sleep(attack_turn_delay)

	// round 2 (hit! 180 degrees)
	attack_dir = turn(attack_dir, -90)
	lizard.setDir(attack_dir, forced = TRUE)

	if(ismob(target))
		lizard.do_item_attack_animation(target, ATTACK_EFFECT_KICK)
		play_fov_effect(target, 5, "attack")
		on_hit(lizard, target, lizard.dna.species, original_dir)
	else
		var/turf/attack_turf = get_step(lizard, get_dir(lizard, target))
		lizard.do_item_attack_animation(attack_turf, ATTACK_EFFECT_KICK)
		var/datum/species/spec = lizard.dna.species
		play_fov_effect(attack_turf, 5, "attack")
		for(var/mob/living/victim in attack_turf)
			on_hit(lizard, victim, spec, original_dir)
			break
	sleep(attack_turn_delay)

	// round 3 (270 degrees)
	attack_dir = turn(attack_dir, -90)
	lizard.setDir(attack_dir, forced = TRUE)
	sleep(attack_turn_delay)

	// full rotation, reset
	lizard.setDir(original_dir, forced = TRUE)
	UnregisterSignal(lizard, COMSIG_ATOM_DIR_CHANGE)
	REMOVE_TRAIT(lizard, TRAIT_TAIL_ATTACKING, type)

/// Blocks other sources of dir change during the attack
/datum/element/tail_attack/proc/on_set_dir(atom/source_atom, dir, forced = FALSE)
	SIGNAL_HANDLER
	if(!forced)
		return COMPONENT_BLOCK_DIR_CHANGE
	return NONE

/datum/element/tail_attack/proc/on_hit(mob/living/carbon/human/lizard, mob/living/victim, datum/species/user_spec, attack_dir)
	var/damageroll = rand()
	var/damage = LERP(user_spec.punchdamagelow, user_spec.punchdamagehigh, damageroll) / 2 \
		+ max(lizard.get_ability_modifier(ABILITY_STR), lizard.get_ability_modifier(ABILITY_FIN))
	var/zone_hit = victim.run_zone(lizard.zone_selected, 50)
	var/msg = pick(attack_msg)
	if(damage < 1)
		victim.visible_message(span_danger("[lizard] swings [lizard.p_their()] tail at [victim] and misses!"))
		return
	/// stunchance increases on weak targets
	if(damageroll >= user_spec.punchstunthreshold * min(victim.health, 100 - victim.getStaminaLoss()) / victim.maxHealth)
		victim.Knockdown(1 SECONDS)
		victim.visible_message(
			span_danger("[lizard] [msg] [victim] with [lizard.p_their()] tail, knocking [victim.p_them()] over!"),
			span_userdanger("[lizard]'s tail [pick(floor_msg)]!"),
			span_hear("You hear a swish followed by a loud slap and a thud."),
		)
	else
		victim.visible_message(
			span_danger("[lizard] [msg] [victim] with [lizard.p_their()] tail!"),
			span_userdanger("[lizard] [msg] you with [lizard.p_their()] tail!"),
			span_hear("You hear a swish followed by a loud slap."),
		)
	victim.apply_damage(damage, BRUTE, zone_hit, victim.getarmor(zone_hit, MELEE))
	victim.apply_damage(damage, STAMINA, zone_hit)
	playsound(victim, 'sound/weapons/slap.ogg', 50, TRUE, -1)

#undef TRAIT_TAIL_ATTACKING
