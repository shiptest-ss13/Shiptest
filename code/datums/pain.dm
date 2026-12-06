/**
 * The pain controller datum.
 *
 * Attatched to a /carbon/human, this datum tracks all the pain values on all their bodyparts and handles updating them.
 * This datum processes on alive humans every 2 seconds.
 */
/datum/pain
	/// The parent mob we're tracking.
	var/mob/living/carbon/parent
	/// Modifier applied to all [adjust_pain] amounts
#warn I think we need a proc for medicine that bypasses certain modifiers i.e. analgesia
	var/pain_modifier = 1
#warn IPCs also need some methodology for reducing pain. Maybe a channel inherent to the species? Hold in position for a few sesconds /10?/ and it clears the pain off the most painful bodypart. I would say "use tool" but i think making IPCs more reliant on that sucks
	/// Lazy Assoc list [id] to [modifier], all our pain modifiers affecting our final mod
	var/list/pain_mods
	/// Lazy Assoc list [zones] to [references to bodyparts], all the body parts we're tracking
	var/list/body_zones
#warn need to be increased / meds should become more effective
	/// Natural amount of decay given to each limb per 5 ticks of process, increases over time
	var/natural_pain_decay = -0.4
	/// The base amount of pain decay received.
	var/base_pain_decay = -0.4
	/// Counter to track pain decay. Pain decay is only done once every 5 ticks.
	var/natural_decay_counter = 0
	/// Cooldown to track the last time we lost pain.
	COOLDOWN_DECLARE(time_since_last_pain_loss)
	/// Cooldown to track last time we sent a pain message.
	COOLDOWN_DECLARE(time_since_last_pain_message)

	#ifdef TESTING
	/// For testing. Does this pain datum print testing messages when it happens?
	var/print_debug_messages = TRUE
	/// For testing. Does this pain datum include ALL test messages, including very small and constant ones (like pain decay)?
	var/print_debug_decay = FALSE
	#endif

/datum/pain/New(mob/living/carbon/human/new_parent)
	if(!iscarbon(new_parent) || istype(new_parent, /mob/living/carbon/human/dummy))
		qdel(src) // If we're not a carbon, or a dummy, delete us
		return

	parent = new_parent

	body_zones = list()
	for(var/zone in parent.bodyparts)
		var/obj/item/bodypart/limb = parent.bodyparts[zone]
		if(!limb)
			continue
		add_bodypart(parent, limb, TRUE)

	if(!length(body_zones))
		stack_trace("Pain datum failed to find any body_zones to track!")
		qdel(src) // If we have no bodyparts, delete us
		return

	register_pain_signals()
	base_pain_decay = natural_pain_decay
	if(HAS_TRAIT(parent, TRAIT_ANALGESIA))
		on_analgesia_gained(parent)
	update_species_pain_mod(parent.dna?.species)

	if(new_parent.stat != DEAD)
		START_PROCESSING(SSpain, src)

	#ifdef TESTING
	//if(!is_centcom_level(parent.z))
	//	print_debug_messages = FALSE
	#endif

/datum/pain/Destroy()
	body_zones = null
	if(parent)
		STOP_PROCESSING(SSpain, src)
		unregister_pain_signals()
		parent = null
	return ..()

/**
 * Register all of our signals with our parent.
 */
/datum/pain/proc/register_pain_signals()
	RegisterSignal(parent, COMSIG_CARBON_ATTACH_LIMB, PROC_REF(add_bodypart))
	RegisterSignal(parent, COMSIG_CARBON_GAIN_WOUND, PROC_REF(add_wound_pain))
	RegisterSignal(parent, COMSIG_CARBON_LOSE_WOUND, PROC_REF(remove_wound_pain))
	RegisterSignal(parent, COMSIG_CARBON_REMOVE_LIMB, PROC_REF(remove_bodypart))
	RegisterSignal(parent, COMSIG_MOB_HEALTHSCANNED, PROC_REF(on_analyzed))
	RegisterSignal(parent, COMSIG_LIVING_POST_FULLY_HEAL, PROC_REF(remove_all_pain))
	RegisterSignal(parent, COMSIG_MOB_APPLY_DAMAGE, PROC_REF(add_damage_pain))
	RegisterSignal(parent, COMSIG_MOB_STATCHANGE, PROC_REF(on_parent_statchance))
	RegisterSignal(parent, SIGNAL_ADDTRAIT(TRAIT_ANALGESIA), PROC_REF(on_analgesia_gained))
	RegisterSignal(parent, SIGNAL_REMOVETRAIT(TRAIT_ANALGESIA), PROC_REF(on_analgesia_lost))
	RegisterSignal(parent, COMSIG_SPECIES_GAIN, PROC_REF(on_species_change))
	RegisterSignal(parent, COMSIG_LIVING_SET_BODY_POSITION, PROC_REF(on_body_position_changed))
	RegisterSignal(parent, COMSIG_LIVING_SET_BUCKLED, PROC_REF(on_buckled_changed))

	if(ishuman(parent))
		RegisterSignal(parent, COMSIG_HUMAN_BURNING, PROC_REF(on_burn_tick))

/**
 * Unregister all of our signals from our parent when we're done, if we have signals to unregister.
 */
/datum/pain/proc/unregister_pain_signals()
	UnregisterSignal(parent, list(
		COMSIG_CARBON_ATTACH_LIMB,
		COMSIG_CARBON_GAIN_WOUND,
		COMSIG_CARBON_LOSE_WOUND,
		COMSIG_CARBON_REMOVE_LIMB,
		COMSIG_HUMAN_BURNING,
		COMSIG_MOB_HEALTHSCANNED,
		COMSIG_LIVING_POST_FULLY_HEAL,
		COMSIG_LIVING_SET_BODY_POSITION,
		COMSIG_LIVING_SET_BUCKLED,
		COMSIG_MOB_APPLY_DAMAGE,
		COMSIG_MOB_STATCHANGE,
		SIGNAL_ADDTRAIT(TRAIT_ANALGESIA),
		SIGNAL_REMOVETRAIT(TRAIT_ANALGESIA),
		COMSIG_SPECIES_GAIN,
	))

/**
 * Add a limb to be tracked.
 *
 * source - source of the signal / the mob who is gaining the limb / parent
 * new_limb - the bodypart being attatched
 * special - whether this limb being attatched should have side effects (if TRUE, likely being attatched on initialization)
 */
/datum/pain/proc/add_bodypart(mob/living/carbon/source, obj/item/bodypart/new_limb, special)
	SIGNAL_HANDLER

	if(!istype(new_limb)) // pseudo-bodyparts are not tracked for simplicity (chainsaw arms)
		return

	var/obj/item/bodypart/existing = body_zones[new_limb.body_zone]
	if(!QDELETED(existing)) // if we already have a val assigned to this key, remove it
		remove_bodypart(source, existing, FALSE, special)

	body_zones[new_limb.body_zone] = new_limb

	if(special)
		new_limb.pain = 0
	else
		adjust_bodypart_pain(new_limb.body_zone, new_limb.pain)
		adjust_bodypart_pain(BODY_ZONE_CHEST, new_limb.pain / 3)

/**
 * Remove a limb from being tracked.
 *
 * source - source of the signal / the mob who is losing the limb / parent
 * lost_limb - the bodypart being removed
 * special - whether this limb being removed should have side effects (if TRUE, likely being removed on initialization)
 * dismembered - whether this limb was dismembered
 */
/datum/pain/proc/remove_bodypart(mob/living/carbon/source, obj/item/bodypart/lost_limb, special, dismembered)
	SIGNAL_HANDLER

	if(!special)
		var/limb_removed_pain = (dismembered ? PAIN_LIMB_DISMEMBERED : PAIN_LIMB_REMOVED)
		adjust_bodypart_pain(BODY_ZONE_CHEST, limb_removed_pain)
		adjust_bodypart_pain(BODY_ZONES_MINUS_CHEST, limb_removed_pain / 3)

	lost_limb.pain = initial(lost_limb.pain)
	lost_limb.max_stamina_damage = initial(lost_limb.max_stamina_damage)
	body_zones -= lost_limb.body_zone

/**
 * Add a pain modifier and update our overall modifier.
 *
 * key - key of the added modifier
 * amount - multiplier of the modifier
 *
 * returns TRUE if our pain mod actually changed
 */
/datum/pain/proc/set_pain_modifier(key, amount)
	var/existing_key = LAZYACCESS(pain_mods, key)
	if(!isnull(existing_key))
		if(amount > 1 && existing_key >= amount)
			return FALSE
		if(amount < 1 && existing_key <= amount)
			return FALSE
		if(amount == 1)
			return FALSE

	LAZYSET(pain_mods, key, amount)
	. = update_pain_modifier()
	apply_pain_attributes()

/**
 * Remove a pain modifier and update our overall modifier.
 *
 * key - key of the removed modifier
 *
 * returns TRUE if our pain mod actually changed
 */
/datum/pain/proc/unset_pain_modifier(key)
	if(isnull(LAZYACCESS(pain_mods, key)))
		return FALSE

	LAZYREMOVE(pain_mods, key)
	. = update_pain_modifier()
	apply_pain_attributes()

/**
 * Update our overall pain modifier.
 * The pain modifier is multiplicative based on all the pain modifiers we have.
 *
 * returns TRUE if our pain modifier was changed after update, FALSE if it remained the same
 */
/datum/pain/proc/update_pain_modifier()
	var/old_pain_mod = pain_modifier
	pain_modifier = 1
	for(var/mod in pain_mods)
		pain_modifier *= pain_mods[mod]
	return old_pain_mod != pain_modifier

/**
 * Adjust the amount of pain in all [def_zones] provided by [amount] (multiplied by the [pain_modifier] if positive).
 *
 * def_zones - list of all zones being adjusted. Can be passed a non-list.
 * amount - amount of pain being applied to all items in [def_zones]. If posiitve, multiplied by [pain_modifier].
 */
/datum/pain/proc/adjust_bodypart_pain(list/def_zones, amount = 0, dam_type = BRUTE)
	SHOULD_NOT_SLEEP(TRUE) // This needs to be asyncronously called in a lot of places, it should already check that this doesn't sleep but just in case.

	if(!islist(def_zones))
		def_zones = list(def_zones)

	if(!amount)
		return

	for(var/zone in shuffle(def_zones))
		var/adjusted_amount = round(amount, 0.01)
		var/obj/item/bodypart/adjusted_bodypart = body_zones[check_zone(zone)]
		if(QDELETED(adjusted_bodypart))
			continue
		if(amount < 0 && adjusted_bodypart.pain <= adjusted_bodypart.min_pain)
			continue
		if(amount > 0 && adjusted_bodypart.pain >= adjusted_bodypart.max_pain)
			continue
		if(adjusted_amount > 0)
			#ifdef TESTING
			var/pre_adjusted = adjusted_amount
			#endif

			adjusted_bodypart.last_received_pain_type = dam_type
			adjusted_amount = round(adjusted_amount * pain_modifier * adjusted_bodypart.bodypart_pain_modifier, 0.01)

			#ifdef TESTING
			if(print_debug_messages)
				testing("[pre_adjusted] was adjusted down to [adjusted_amount]. (Modifiers: [pain_modifier], [adjusted_bodypart.bodypart_pain_modifier])")
			#endif

		adjusted_bodypart.pain = clamp(adjusted_bodypart.pain + adjusted_amount, adjusted_bodypart.min_pain, adjusted_bodypart.max_pain)

		if(adjusted_amount > 0)
			INVOKE_ASYNC(src, PROC_REF(on_pain_gain), adjusted_bodypart, amount, dam_type)
		else if(adjusted_amount <= -1.5 || COOLDOWN_FINISHED(src, time_since_last_pain_loss))
			INVOKE_ASYNC(src, PROC_REF(on_pain_loss), adjusted_bodypart, amount, dam_type)

		#ifdef TESTING
		if(print_debug_messages && (print_debug_decay || abs(adjusted_amount) > 1))
			testing("PAIN DEBUG: [parent] recived [adjusted_amount] pain to [adjusted_bodypart]. Part pain: [adjusted_bodypart.pain]")
		#endif

	return TRUE

/**
 * Set the minimum amount of pain in all [def_zones] by [amount].
 *
 * def_zones - list of all zones being adjusted. Can be passed a non-list.
 * amount - amount of pain being all items in [def_zones] are set to.
 */
/datum/pain/proc/adjust_bodypart_min_pain(list/def_zones, amount = 0)
	if(!amount)
		return

	if(!islist(def_zones))
		def_zones = list(def_zones)

	for(var/zone in def_zones)
		var/obj/item/bodypart/adjusted_bodypart = body_zones[zone]
		if(QDELETED(adjusted_bodypart))
			continue
		adjusted_bodypart.min_pain = round(clamp(adjusted_bodypart.min_pain + amount, 0, adjusted_bodypart.max_pain), 0.01)
		adjusted_bodypart.pain = clamp(adjusted_bodypart.pain, adjusted_bodypart.min_pain, adjusted_bodypart.max_pain)

	return TRUE

/**
 * Called when pain is gained to apply side effects.
 * Calls [affected_part]'s [on_gain_pain_effects] proc with arguments [amount].
 * Sends signal [COMSIG_CARBON_PAIN_GAINED] with arguments [mob/living/carbon/parent, obj/item/bodypart/affected_part, amount].
 *
 * affected_part - the bodypart that gained the pain
 * amount - amount of pain that was gained, post-[pain_modifier] applied
 */
/datum/pain/proc/on_pain_gain(obj/item/bodypart/affected_part, amount, type)
	affected_part.on_gain_pain_effects(amount)
	apply_pain_attributes()
	SEND_SIGNAL(parent, COMSIG_CARBON_PAIN_GAINED, affected_part, amount, type)
	COOLDOWN_START(src, time_since_last_pain_loss, 60 SECONDS)

	if(amount > 12 && prob(25))
		do_pain_emote("scream", 5 SECONDS)
	else if(amount > 6 && prob(10))
		do_pain_emote()

/**
 * Called when pain is lost, if the mob did not lose pain in the last 60 seconds.
 * Calls [affected_part]'s [on_lose_pain_effects] proc with arguments [amount].
 * Sends signal [COMSIG_CARBON_PAIN_LOST] with arguments [mob/living/carbon/parent, obj/item/bodypart/affected_part, amount].
 *
 * affected_part - the bodypart that lost pain
 * amount - amount of pain that was lost
 */
/datum/pain/proc/on_pain_loss(obj/item/bodypart/affected_part, amount, type)
	affected_part.on_lose_pain_effects(amount)
	apply_pain_attributes()
	SEND_SIGNAL(parent, COMSIG_CARBON_PAIN_LOST, affected_part, amount, type)

/**
 * Hook into [/mob/living/proc/apply_damage] proc via signal and apply pain based on how much damage was gained.
 *
 * source - source of the signal / the mob being damaged / parent
 * damage - the amount of damage sustained
 * damagetype - the type of damage sustained
 * def_zone - the limb being targeted with damage (either a bodypart zone or an obj/item/bodypart)
 */
/datum/pain/proc/add_damage_pain(
	mob/living/carbon/source,
	damage,
	damagetype,
	def_zone,
	wound_bonus = 0,
	bare_wound_bonus = 0,
	sharpness = NONE,
	attack_direction,
)

	SIGNAL_HANDLER

	if(damage <= 0)
		return
	if(isbodypart(def_zone))
		var/obj/item/bodypart/targeted_part = def_zone
		def_zone = targeted_part.body_zone
	else
		def_zone = check_zone(def_zone)

	// By default pain is calculated based on damage and wounding
	// Attacks with a wound bonus add additional pain (usually, like 2-5)
	// (Note that if they also succeed in applying a wound, more pain comes from that)
	// Also, sharp attacks apply a smidge extra pain
	var/pain = (damage + 0.1 * (max(wound_bonus + bare_wound_bonus, 0))) * (sharpness ? 1.2 : 1)
	switch(damagetype)
		// Brute pain is dealt to the target zone
		// pain is just divided by a random number, for variance
		if(BRUTE)
			pain /= rand(1.5, 3)

		// Burn pain is dealt to the target zone
		// pain is lower for weaker burns, but scales up for more damaging burns
		if(BURN)
			switch(damage)
				if(1 to 10)
					pain /= 4
				if(10 to 15)
					pain /= 3
				if(15 to 20)
					pain /= 2
				if(20 to INFINITY)
					pain /= 1.2

		// Toxins pain is dealt to the chest (stomach and liver)
		// Pain is determined by the liver's tox tolerance, liver damage, and stomach damage
		// having a high amount of toxloss also adds additional pain
		//
		// Note: 99% of sources of toxdamage is done through adjusttoxloss, and as such doesn't go through this
		if(TOX)
			def_zone = BODY_ZONE_CHEST
			var/obj/item/organ/liver/our_liver = source.getorganslot(ORGAN_SLOT_LIVER)
			var/obj/item/organ/stomach/our_stomach = source.getorganslot(ORGAN_SLOT_STOMACH)
			if(our_liver)
				pain = damage / our_liver.toxTolerance
				switch(our_liver.damage)
					if(20 to 50)
						pain += 1
					if(50 to 80)
						pain += 2
					if(80 to INFINITY)
						pain += 3
			else
				pain = damage * 2

			if(our_stomach)
				switch(our_stomach.damage)
					if(20 to 50)
						pain += 1
					if(50 to 80)
						pain += 2
					if(80 to INFINITY)
						pain += 3
			else
				pain += 3

			switch(source.getToxLoss())
				if(33 to 66)
					pain += 1
				if(66 to INFINITY)
					pain += 3

		// Oxy pain is dealt to the head and chest
		// pain is increasd based on lung damage and overall oxyloss
		//
		// Note: 99% of sources of oxydamage is done through adjustoxyloss, and as such doesn't go through this
		if(OXY)
			def_zone = list(BODY_ZONE_HEAD, BODY_ZONE_CHEST)
			var/obj/item/organ/lungs/our_lungs = source.getorganslot(ORGAN_SLOT_LUNGS)
			if(our_lungs)
				switch(our_lungs.damage)
					if(20 to 50)
						pain += 1
					if(50 to 80)
						pain += 2
					if(80 to INFINITY)
						pain += 3
			else
				pain += 5

			switch(parent.getOxyLoss())
				if(0 to 20)
					pain = 0
				if(20 to 50)
					pain += 1
				if(50 to INFINITY)
					pain += 3

		// Cellular pain is dealt to all bodyparts
		if(CLONE)
			def_zone = BODY_ZONES_ALL

		// No pain from stamina loss
		// In the future stamina can probably cause very sharp pain and replace stamcrit,
		// but the system will require much finer tuning before then
		if(STAMINA)
			return

		// Head pain causes brain damage, so brain damage causes no pain (to prevent death spirals)
		if(BRAIN)
			return

	if(!def_zone || !pain)
		return

	#ifdef TESTING
	if(print_debug_messages)
		testing("PAIN DEBUG: [parent] is recieving [pain] of type [damagetype] to the [parse_zone(def_zone)].")
	#endif

	adjust_bodypart_pain(def_zone, pain, damagetype)

/**
 * Add pain in from a received wound based on severity.
 *
 * source - source of the signal / the mob being wounded / parent
 * applied_wound - the wound being applied
 * wounded_limb - the limb being wounded
 */
/datum/pain/proc/add_wound_pain(mob/living/carbon/source, datum/wound/applied_wound, obj/item/bodypart/wounded_limb)
	SIGNAL_HANDLER

	if(!wounded_limb)
		return

	#ifdef TESTING
	if(print_debug_messages)
		testing("PAIN DEBUG: [parent] is recieving a wound of level [applied_wound.severity] to the [parse_zone(wounded_limb.body_zone)].")
	#endif

	adjust_bodypart_min_pain(wounded_limb.body_zone, applied_wound.severity * 5)
	adjust_bodypart_pain(wounded_limb.body_zone, applied_wound.severity * 7.5)

/**
 * Remove pain from a healed wound.
 *
 * source - source of the signal / the mob being wounded / parent
 * removed_wound - the wound being healed
 * wounded_limb - the limb that was wounded
 */
/datum/pain/proc/remove_wound_pain(mob/living/carbon/source, datum/wound/removed_wound, obj/item/bodypart/wounded_limb)
	SIGNAL_HANDLER

	if(!wounded_limb)
		return

	adjust_bodypart_min_pain(wounded_limb.body_zone, -removed_wound.severity * 5)
	adjust_bodypart_pain(wounded_limb.body_zone, -removed_wound.severity * 5)

/**
 * The process proc for pain.
 *
 * Applies and removes pain modifiers as they come and go.
 * Causes various side effects based on pain.
 *
 * Triggers once every 2 seconds.
 * Handles natural pain decay, which happens once every 5 processes (every 10 seconds)
 */
/datum/pain/process(seconds_per_tick)

	check_pain_modifiers(seconds_per_tick)

	for(var/part in shuffle(body_zones))
		var/obj/item/bodypart/checked_bodypart = body_zones[part]
		if(QDELETED(checked_bodypart))
			stack_trace("Pain: QDELETED or NULL bodypart found in [parent]'s body zones!")
			body_zones -= part
			continue
		if(checked_bodypart.owner != parent)
			stack_trace("Pain: Limb not owned by [parent] found in their body zones! (owner = [checked_bodypart.owner || "None"])")
			body_zones -= part
			continue
		if(!checked_bodypart.pain)
			continue
		checked_bodypart.processed_pain_effects(seconds_per_tick)

		if(!COOLDOWN_FINISHED(src, time_since_last_pain_message))
			continue

		if(SPT_PROB(checked_bodypart.get_modified_pain() / 8, seconds_per_tick))
			if(HAS_TRAIT(parent, TRAIT_ANALGESIA))
				// analgesiacs only get vague symptoms
				to_chat(parent, span_warning(pick("Something feels wrong.", "Your body feels strangely heavy.", "You feel off, but you can't tell where.")))
				COOLDOWN_START(src, time_since_last_pain_message, 20 SECONDS)
			else if(checked_bodypart.pain_feedback(seconds_per_tick, COOLDOWN_FINISHED(src, time_since_last_pain_loss)))
				COOLDOWN_START(src, time_since_last_pain_message, 4 SECONDS)

	if(!parent.has_status_effect(/datum/status_effect/determined))
		switch(get_average_pain())
			if(10 to 40)
				low_pain_effects(seconds_per_tick)
			if(40 to 70)
				med_pain_effects(seconds_per_tick)
			if(70 to INFINITY)
				high_pain_effects(seconds_per_tick)

	if(!IS_IN_STASIS(parent) || !parent.on_fire)
		decay_pain(seconds_per_tick)

/**
 * Check which additional pain modifiers should be applied.
 */
/datum/pain/proc/check_pain_modifiers(seconds_per_tick)
	// This sucks and should be replaced when drunk is a status effect
	if(parent.get_drunk_amount() > 10)
		set_pain_modifier(PAIN_MOD_DRUNK, 0.9)
	else
		unset_pain_modifier(PAIN_MOD_DRUNK)

	// This sucks and should be replaced when drowsy is a status effect
	if(parent.drowsyness)
		if(parent.drowsyness > 8)
			set_pain_modifier(PAIN_MOD_DROWSY, 0.95)
		else
			unset_pain_modifier(PAIN_MOD_DROWSY)

/**
 * Whenever we buckle to something or lie down, get a pain bodifier.
 */
/datum/pain/proc/on_body_position_changed(datum/source, new_value, old_value)
	SIGNAL_HANDLER

	check_lying_pain_modifier(parent.buckled)

/datum/pain/proc/on_buckled_changed(datum/source, new_buckled)
	SIGNAL_HANDLER

	check_lying_pain_modifier(new_buckled)

/datum/pain/proc/check_lying_pain_modifier(new_buckled)
	var/buckled_lying_modifier = 1
	if(parent.body_position == LYING_DOWN)
		buckled_lying_modifier -= 0.1

	if(new_buckled)
		buckled_lying_modifier -= 0.1

	if(buckled_lying_modifier < 1)
		set_pain_modifier(PAIN_MOD_LYING, buckled_lying_modifier)
	else
		unset_pain_modifier(PAIN_MOD_LYING)

/**
 * While actively burning, cause pain
 */
/datum/pain/proc/on_burn_tick(datum/source)
	SIGNAL_HANDLER

	var/mob/living/carbon/human/human_parent = parent
	if(human_parent.get_thermal_protection() >= FIRE_SUIT_MAX_TEMP_PROTECT)
		return

	// The more firestacks, the more pain we apply per burn tick, up to 2 per tick per bodypart.
	// We can be liberal with this because when they're extinguished most of it will go away.
	parent.apply_status_effect(/datum/status_effect/pain_from_fire, clamp(parent.fire_stacks * 0.2, 0, 2))

/**
 * Natural pain healing of all of our bodyparts per five process ticks / 10 seconds.
 *
 * Slowly increases overtime if the [parent] has not experienced pain in a minute.
 * Multiplied by the pain modifier, up to 3x decay.
 */
/datum/pain/proc/decay_pain(seconds_per_tick)
	natural_decay_counter++
	if(natural_decay_counter % 5 == 0) // every 10 seconds
		natural_decay_counter = 0
		if(COOLDOWN_FINISHED(src, time_since_last_pain_loss))
			natural_pain_decay = max(natural_pain_decay - 0.016, -1) // 0.16 per 10 seconds, ~0.1 per minute, 10 minutes for ~1 decay
		else
			natural_pain_decay = base_pain_decay

		// modify our pain decay by our pain modifier (ex. 0.5 pain modifier = 2x natural pain decay, capped at ~3x)
		var/pain_modified_decay = round(natural_pain_decay * (1 / max(pain_modifier, 0.33)), 0.01)
		adjust_bodypart_pain(BODY_ZONES_ALL, pain_modified_decay)

/**
 * Effects caused by low pain. (~100-250 pain)
 */
/datum/pain/proc/low_pain_effects(seconds_per_tick)
#warn remove / decrease stutter @ low pain levels / across the board
#warn I think we should ask cable to whip up a better stutter / slur effect like they and potato did for the muffled talking PR
	//if(parent.stuttering <= 12 && SPT_PROB(4, seconds_per_tick))
		//parent.stuttering += 4

	if(SPT_PROB(3, seconds_per_tick))
		pain_message(span_danger(pick("Everything aches.", "Everything feels sore.")), span_warning("You feel a little off."))
		if(parent.staminaloss < 5)
			parent.apply_damage(10, STAMINA, no_animation = TRUE)

	else if(parent.get_timed_status_effect_duration(STATUS_EFFECT_JITTER) <= 20 && SPT_PROB(2, seconds_per_tick))
		parent.adjust_timed_status_effect(2 SECONDS, STATUS_EFFECT_JITTER)

	else if(parent.get_timed_status_effect_duration(STATUS_EFFECT_DIZZY) <= 12 && SPT_PROB(2, seconds_per_tick))
		parent.adjust_timed_status_effect(2 SECONDS, STATUS_EFFECT_DIZZY)

/**
 * Effects caused by medium pain. (~250-400 pain)
 */
/datum/pain/proc/med_pain_effects(seconds_per_tick)
#warn altered down by 6 / 2
	if(parent.stuttering <= 12 && SPT_PROB(4, seconds_per_tick))
		parent.stuttering += 4

	else if(SPT_PROB(3, seconds_per_tick))
		pain_message(span_bolddanger(pick("Everything hurts.", "Everything feels very sore.", "It hurts.")), span_warning(pick("Something is wrong with your body.", "You feel unwell.")))
		do_pain_emote("scream", 5 SECONDS)
		if(parent.staminaloss < 30)
			parent.apply_damage(10, STAMINA, no_animation = TRUE)

	else if(parent.staminaloss <= 60 && SPT_PROB(6, seconds_per_tick))
		parent.apply_damage(20 * pain_modifier, STAMINA, no_animation = TRUE)
		if(do_pain_emote("gasp"))
			parent.visible_message(span_warning("[parent] doubles over in pain!"))

	else if(!is_undergoing_shock() && SPT_PROB(0.05, seconds_per_tick))
		parent.ForceContractDisease(new /datum/disease/shock(), FALSE, TRUE)
		to_chat(parent, span_userdanger("You feel your body start to shut down!"))
		parent.visible_message(span_danger("[parent] grabs at their chest and stares into the distance as they go into shock!"), ignored_mobs = parent)

	else if(!parent.IsKnockdown() && SPT_PROB(0.5, seconds_per_tick))
		parent.Knockdown(15 * pain_modifier)
		parent.visible_message(span_warning("[parent] collapses from pain!"))

	else if(parent.get_timed_status_effect_duration(STATUS_EFFECT_JITTER) <= 30 && SPT_PROB(1, seconds_per_tick))
		parent.adjust_timed_status_effect(5 SECONDS, STATUS_EFFECT_JITTER)

	else if(parent.get_timed_status_effect_duration(STATUS_EFFECT_DIZZY) <= 20 && SPT_PROB(1, seconds_per_tick))
		parent.adjust_timed_status_effect(4 SECONDS, STATUS_EFFECT_DIZZY)

	else if(SPT_PROB(3, seconds_per_tick))
		do_pain_emote("cry", 6 SECONDS)

	else if(SPT_PROB(3, seconds_per_tick))
		var/obj/item/held_item = parent.get_active_held_item()
		if(held_item && parent.dropItemToGround(held_item))
			pain_message(span_danger("You fumble through the pain and drop [held_item]!"), span_danger("Your grip fails and you drop [held_item]!"))
			parent.visible_message(span_warning("[parent] fumbles around and drops [held_item]!"), ignored_mobs = parent)
			do_pain_emote("gasp")

/**
 * Effects caused by extremely high pain. (~400-500 pain)
 */
/datum/pain/proc/high_pain_effects(seconds_per_tick)
	if(parent.stuttering <= 24 && SPT_PROB(4, seconds_per_tick))
		parent.stuttering += 8

	else if(SPT_PROB(3, seconds_per_tick))
		pain_message(span_userdanger(pick("Stop the pain!", "Everything hurts!")), span_danger(pick("Something is very wrong with your body!", "Your body isn't responding properly!")))
		do_pain_emote("scream", 5 SECONDS)
		if(parent.staminaloss < 50)
			parent.apply_damage(10, STAMINA, no_animation = TRUE)

	else if(parent.staminaloss <= 75 && SPT_PROB(5, seconds_per_tick))
		parent.apply_damage(30 * pain_modifier, STAMINA, no_animation = TRUE)
		if(do_pain_emote("gasp"))
			parent.visible_message(span_warning("[parent] doubles over in pain!"))

	else if(!is_undergoing_shock() && SPT_PROB(0.5, seconds_per_tick))
		parent.ForceContractDisease(new /datum/disease/shock(), FALSE, TRUE)
		to_chat(parent, span_userdanger("You feel your body start to shut down!"))
		parent.visible_message(span_danger("[parent] grabs at their chest and stares into the distance as they go into shock!"), ignored_mobs = parent)

	else if(!parent.IsKnockdown() && SPT_PROB(2, seconds_per_tick))
		parent.Knockdown(15 * pain_modifier)
		parent.visible_message(span_warning("[parent] collapses from pain!"))

	else if(SPT_PROB(1, seconds_per_tick))
		parent.vomit(50)

	else if(parent.get_timed_status_effect_duration(STATUS_EFFECT_JITTER) <= 30 && SPT_PROB(1, seconds_per_tick))
		do_pain_emote("wince")
		parent.adjust_timed_status_effect(7 SECONDS, STATUS_EFFECT_JITTER)

	else if(SPT_PROB(1, seconds_per_tick))
		//to-do after merge: port confusion as a status
		//parent.set_confusion(min(parent.get_confusion() + 4, 12))
		parent.confused = min(parent.confused+4, 12)

	else if(SPT_PROB(4, seconds_per_tick))
		do_pain_emote("cry", 6 SECONDS)

	else if(SPT_PROB(8, seconds_per_tick))
		var/obj/item/held_item = parent.get_active_held_item()
		if(held_item && parent.dropItemToGround(held_item))
			pain_message(span_danger("You fumble through the pain and drop [held_item]!"), span_danger("Your grip fails and you drop [held_item]!"))
			parent.visible_message(span_warning("[parent] fumbles around and drops [held_item]!"), ignored_mobs = parent)
			parent.emote("gasp")

/**
 * Apply or remove pain various modifiers from pain (mood, action speed, movement speed) based on the [average_pain].
 */
/datum/pain/proc/apply_pain_attributes()
	if(pain_modifier <= 0.5)
		clear_pain_attributes()
		return

	switch(get_average_pain())
		if(0 to 20)
			clear_pain_attributes()
		if(20 to 40)
			parent.mob_surgery_speed_mod = 0.9
			parent.add_movespeed_modifier(/datum/movespeed_modifier/pain/light)
			parent.add_actionspeed_modifier(/datum/actionspeed_modifier/pain/light)
			SEND_SIGNAL(parent, COMSIG_ADD_MOOD_EVENT, "pain", /datum/mood_event/light_pain)
		if(40 to 60)
			parent.mob_surgery_speed_mod = 0.75
			parent.add_movespeed_modifier(/datum/movespeed_modifier/pain/medium)
			parent.add_actionspeed_modifier(/datum/actionspeed_modifier/pain/medium)
			SEND_SIGNAL(parent, COMSIG_ADD_MOOD_EVENT, "pain", /datum/mood_event/med_pain)
		if(60 to 80)
			parent.mob_surgery_speed_mod = 0.6
			parent.add_movespeed_modifier(/datum/movespeed_modifier/pain/heavy)
			parent.add_actionspeed_modifier(/datum/actionspeed_modifier/pain/heavy)
			SEND_SIGNAL(parent, COMSIG_ADD_MOOD_EVENT, "pain", /datum/mood_event/heavy_pain)
		if(80 to INFINITY)
			parent.mob_surgery_speed_mod = 0.5
			parent.add_movespeed_modifier(/datum/movespeed_modifier/pain/crippling)
			parent.add_actionspeed_modifier(/datum/actionspeed_modifier/pain/crippling)
			SEND_SIGNAL(parent, COMSIG_ADD_MOOD_EVENT, "pain", /datum/mood_event/crippling_pain)

	// no pain mood for analgesiacs
	if(HAS_TRAIT(parent, TRAIT_ANALGESIA))
		SEND_SIGNAL(parent, COMSIG_CLEAR_MOOD_EVENT, "pain")

/**
 * Clears all pain related attributes
 */
/datum/pain/proc/clear_pain_attributes()
	parent.mob_surgery_speed_mod = initial(parent.mob_surgery_speed_mod)
	parent.remove_movespeed_modifier(MOVESPEED_ID_PAIN)
	parent.remove_actionspeed_modifier(ACTIONSPEED_ID_PAIN)
	SEND_SIGNAL(parent, COMSIG_CLEAR_MOOD_EVENT, "pain")

/**
 * Run a pain related emote, if a few checks are successful.
 *
 * emote - string, what emote we're running
 * cooldown - what cooldown to set our emote cooldown to
 *
 * returns TRUE if successful.
 */
#warn increased the base cooldown so people feel like it's less spammy
/datum/pain/proc/do_pain_emote(emote, cooldown = 10 SECONDS)
	if(!emote)
		emote = pick(PAIN_EMOTES)

	if(!COOLDOWN_FINISHED(src, time_since_last_pain_message))
		return FALSE

	if(parent.stat >= UNCONSCIOUS)
		return FALSE

	if(HAS_TRAIT(parent, TRAIT_ANALGESIA))
		return FALSE

	INVOKE_ASYNC(parent, TYPE_PROC_REF(/mob, emote), emote)
	COOLDOWN_START(src, time_since_last_pain_message, cooldown)
	return TRUE

/**
 * Get the average pain of all bodyparts as a percent of the total pain.
 */
/datum/pain/proc/get_average_pain()
	. = 0 // Runtime protection (wink)

	var/max_total_pain = 0
	var/total_pain = 0
	for(var/zone in body_zones)
		var/obj/item/bodypart/adjusted_bodypart = body_zones[zone]
		if(QDELETED(adjusted_bodypart))
			continue
		total_pain += adjusted_bodypart.pain
		max_total_pain += adjusted_bodypart.max_pain

	return 100 * total_pain / max_total_pain

// reduced pain but very nonspecific, and physical effects are still real
/datum/pain/proc/on_analgesia_gained(datum/source)
	SIGNAL_HANDLER

	set_pain_modifier(PAIN_MOD_ANALGESIA, 0.8)
	apply_pain_attributes()

/datum/pain/proc/on_analgesia_lost(datum/source)
	SIGNAL_HANDLER

	unset_pain_modifier(PAIN_MOD_ANALGESIA)
	apply_pain_attributes()

/datum/pain/proc/on_species_change(datum/source, datum/species/new_species, datum/species/old_species)
	SIGNAL_HANDLER

	update_species_pain_mod(new_species)

/datum/pain/proc/update_species_pain_mod(datum/species/species)
	if(species?.species_pain_mod)
		set_pain_modifier(PAIN_MOD_SPECIES, species.species_pain_mod)
	else
		unset_pain_modifier(PAIN_MOD_SPECIES)

// analgesiacs get a numb variant instead
/datum/pain/proc/pain_message(message, numb_message)
	to_chat(parent, HAS_TRAIT(parent, TRAIT_ANALGESIA) ? numb_message : message)

/**
 * Returns a disease datum (Truthy value) if we are undergoing shock.
 */
/datum/pain/proc/is_undergoing_shock()
	return locate(/datum/disease/shock) in parent.diseases

/**
 * Remove all pain, pain paralysis, side effects, etc. from our mob after we're fully healed by something (like an adminheal)
 */
/datum/pain/proc/remove_all_pain(datum/source, adminheal)
	SIGNAL_HANDLER

	// These should be handled by signal later but they're ok now
	parent.remove_status_effect(/datum/status_effect/limp/pain)
	parent.remove_status_effect(/datum/status_effect/sharp_pain)
	parent.remove_status_effect(/datum/status_effect/pain_from_fire)
	parent.remove_status_effect(/datum/status_effect/minimum_bodypart_pain)

	var/datum/disease/shock/shock_disease = is_undergoing_shock()
	shock_disease?.cure()

	for(var/zone in body_zones)
		var/obj/item/bodypart/healed_bodypart = body_zones[zone]
		if(QDELETED(healed_bodypart))
			continue
		adjust_bodypart_min_pain(zone, -healed_bodypart.max_pain)
		adjust_bodypart_pain(zone, -healed_bodypart.max_pain)
		REMOVE_TRAIT(healed_bodypart, TRAIT_PARALYSIS, PAIN_LIMB_PARALYSIS)

	clear_pain_attributes()

/**
 * Determines if we should be processing or not.
 */
/datum/pain/proc/on_parent_statchance(mob/source)
	SIGNAL_HANDLER

	if(source.stat == DEAD && (datum_flags & DF_ISPROCESSING))
		STOP_PROCESSING(SSpain, src)

	else
		START_PROCESSING(SSpain, src)

/**
 * Signal proc for [COMSIG_LIVING_HEALTHSCAN]
 * Reports how much pain [parent] is sustaining to [user].
 *
 * Note, this report is relatively vague intentionally -
 * rather than sending a detailed report of which bodyparts are in pain and how much,
 * the patient is encouraged to elaborate on which bodyparts hurt the most, and how much they hurt.
 * (To encourage a bit more interaction between the doctors.)
 */
/datum/pain/proc/on_analyzed(datum/source, list/render_list, advanced, mob/user, mode)
	SIGNAL_HANDLER

	var/amount = ""
	var/tip = ""
	var/in_shock = !!is_undergoing_shock()
	if(in_shock)
		tip += span_bold("Neurogenic shock has begun and should be treated urgently. ")

	switch(get_average_pain())
		if(5 to 15)
			amount = "minor"
			tip += "Pain should subside in time."
		if(15 to 30)
			amount = "moderate"
			tip += "Pain should subside in time and can be quickened with rest or painkilling medication."
		if(30 to 50)
			amount = "major"
			tip += "Treat wounds and abate pain with rest, cryogenics, and painkilling medication."
		if(50 to 80)
			amount = "severe"
			if(!in_shock)
				tip += span_bold("Alert: Potential of neurogenic shock. ")
			tip += "Treat wounds and abate pain with long rest, cryogenics, and moderate painkilling medication."
		if(80 to 100)
			amount = "extreme"
			if(!in_shock)
				tip += span_bold("Alert: High potential of neurogenic shock. ")
			tip += "Treat wounds and abate pain with long rest, cryogenics, and heavy painkilling medication."

	if(amount && tip)
		render_list += "<span class='alert ml-1'>"
		render_list += span_bold("Subject is experiencing [amount] pain. \n")
		render_list += tip
		render_list += "</span>\n"

// ------ Pain debugging stuff. ------
/datum/pain/vv_get_dropdown()
	. = ..()
	VV_DROPDOWN_OPTION("debug_pain", "Debug Pain")
	VV_DROPDOWN_OPTION("set_limb_pain", "Adjust Limb Pain")
	VV_DROPDOWN_OPTION("refresh_mod", "Refresh Pain Mod")

/datum/pain/vv_do_topic(list/href_list)
	. = ..()
	if(href_list["debug_pain"])
		debug_print_pain()
	if(href_list["set_limb_pain"])
		admin_adjust_bodypart_pain()
	if(href_list["refresh_mod"])
		update_pain_modifier()

/datum/pain/proc/debug_print_pain()

	var/list/final_print = list()
	final_print += "<div class='examine_block'><span class='info'>"
	final_print += "DEBUG PRINTOUT PAIN: [REF(src)]"
	final_print += "[parent] has an average pain of [get_average_pain()]."
	final_print += "[parent] has a pain modifier of [pain_modifier]."
	final_print += " - - - - "
	final_print += "[parent] bodypart printout: (min / current / max)"
	for(var/part in body_zones)
		var/obj/item/bodypart/checked_bodypart = body_zones[part]
		if(QDELETED(checked_bodypart))
			final_print += "[parent] has a qdeleted / null bodyart in their zones list - [part]."
		else
			final_print += "[checked_bodypart.name]: [checked_bodypart.min_pain] / [checked_bodypart.pain] / [checked_bodypart.max_pain]"

	final_print += " - - - - "
	final_print += "[parent] pain modifier printout:"
	for(var/mod in pain_mods)
		final_print += "[mod]: [pain_mods[mod]]"

	final_print += "</span></div>"
	to_chat(usr, final_print.Join("\n"))

/datum/pain/proc/admin_adjust_bodypart_pain()
	var/zone = input(usr, "Which bodypart") as null|anything in BODY_ZONES_ALL + "All"
	var/amount = input(usr, "How much?") as null|num

	if(isnull(amount) || isnull(zone))
		return
	if(zone == "All")
		zone = BODY_ZONES_ALL

	amount = clamp(amount, -200, 200)
	adjust_bodypart_pain(zone, amount)
