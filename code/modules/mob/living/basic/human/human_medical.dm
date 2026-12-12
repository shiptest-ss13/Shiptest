/mob/living/basic/human/proc/get_burn_to_heal()
	var/burn = untracked_burn
	for(var/zone in zone_burn)
		burn += zone_burn[zone]
	return min(burn, bruteloss)

/mob/living/basic/human/proc/get_brute_to_heal()
	return max(0, bruteloss - get_burn_to_heal())

/mob/living/basic/human/proc/get_healing_from(heal_brute, heal_burn)
	return min(heal_brute || 0, get_brute_to_heal()) + min(heal_burn || 0, get_burn_to_heal())

/mob/living/basic/human/proc/heal_medically(heal_brute, heal_burn)
	var/brute = min(heal_brute || 0, get_brute_to_heal())
	var/burn = min(heal_burn || 0, get_burn_to_heal())
	if(brute + burn <= 0)
		return
	// straight to our health, as adjustBruteLoss() and adjustFireLoss() scale by the server's damage multiplier, which shouldn't shrink what a pack heals
	adjust_health(-(brute + burn), updating_health = FALSE, forced = TRUE)
	if(brute > 0)
		forget_noted_damage(BRUTE, brute)
	if(burn > 0)
		forget_noted_damage(BURN, burn)
	updatehealth()

// remove healed damaged from noted damage, for replaying on the body later
/mob/living/basic/human/proc/forget_noted_damage(damage_type, amount)
	amount = forget_noted_of_kind(damage_type, amount)
	if(amount > 0 && damage_type == BRUTE)
		var/from_oxy = min(amount, oxy_damage_taken)
		oxy_damage_taken -= from_oxy
		amount -= from_oxy
		var/from_tox = min(amount, tox_damage_taken)
		tox_damage_taken -= from_tox
		amount -= from_tox
	if(amount > 0)
		forget_noted_of_kind(damage_type == BRUTE ? BURN : BRUTE, amount)

/mob/living/basic/human/proc/forget_noted_of_kind(damage_type, amount)
	if(damage_type == BRUTE)
		var/from_untracked = min(amount, untracked_brute)
		untracked_brute -= from_untracked
		amount -= from_untracked
	else
		var/from_untracked = min(amount, untracked_burn)
		untracked_burn -= from_untracked
		amount -= from_untracked
	var/list/zones = damage_type == BRUTE ? zone_brute : zone_burn
	for(var/zone in zones?.Copy())
		if(amount <= 0)
			break
		var/from_zone = min(amount, zones[zone])
		amount -= from_zone
		if(zones[zone] - from_zone <= 0)
			if(damage_type == BRUTE)
				LAZYREMOVE(zone_brute, zone)
			else
				LAZYREMOVE(zone_burn, zone)
		else
			zones[zone] -= from_zone
	return max(0, amount)

/mob/living/basic/human/proc/rate_medical_supply(obj/item/stack/medical/supply_type, desperate = FALSE)
	if(!ispath(supply_type, /obj/item/stack/medical))
		return 0
	var/heal_brute = initial(supply_type.heal_brute) || 0
	var/heal_burn = initial(supply_type.heal_burn) || 0
	var/healing = get_healing_from(heal_brute, heal_burn)
	if(healing <= 0 || (!desperate && healing < (heal_brute + heal_burn) / 2))
		return 0
	return healing

/mob/living/basic/human/proc/vary_medical_supplies()
	if(!length(medical_supplies) || medical_supplies_variance <= 0)
		return
	medical_supplies = medical_supplies.Copy()
	for(var/supply_type in medical_supplies)
		medical_supplies[supply_type] = max(1, medical_supplies[supply_type] + rand(-medical_supplies_variance, medical_supplies_variance))

// pick the best one for the job
/mob/living/basic/human/proc/pick_medical_supply(desperate = FALSE)
	var/best_type
	var/best_healing = 0
	for(var/obj/item/stack/medical/supply_type as anything in medical_supplies)
		if(medical_supplies[supply_type] <= 0)
			continue
		var/healing = rate_medical_supply(supply_type, desperate)
		if(healing > best_healing)
			best_type = supply_type
			best_healing = healing
	return best_type

/mob/living/basic/human/proc/is_patching_up()
	return !!LAZYACCESS(do_afters, DOAFTER_SOURCE_AI_PATCHING_UP)

// healies
/mob/living/basic/human/proc/patch_up(obj/item/stack/medical/supply_type)
	if(stat != CONSCIOUS || is_patching_up() || LAZYACCESS(medical_supplies, supply_type) <= 0)
		return FALSE
	var/static/list/apply_sounds = list('sound/effects/rip1.ogg', 'sound/effects/rip2.ogg')
	var/supply_name = initial(supply_type.singular_name) || initial(supply_type.name)
	visible_message(span_notice("[src] starts to apply \a [supply_name] on [p_them()]self..."))
	playsound(src, pick(apply_sounds), 25, TRUE)
	if(!client)
		ai_callout(src, AI_CALLOUT_PATCHING_UP)
	if(!do_after(src, initial(supply_type.self_delay), src, extra_checks = CALLBACK(src, PROC_REF(can_keep_patching_up)), interaction_key = DOAFTER_SOURCE_AI_PATCHING_UP))
		return FALSE
	if(stat != CONSCIOUS || LAZYACCESS(medical_supplies, supply_type) <= 0)
		return FALSE
	medical_supplies[supply_type]--
	if(medical_supplies[supply_type] <= 0)
		LAZYREMOVE(medical_supplies, supply_type)
	heal_medically(initial(supply_type.heal_brute), initial(supply_type.heal_burn))
	visible_message(span_green("[src] applies \a [supply_name] on [p_them()]self."))
	playsound(src, pick(apply_sounds), 25, TRUE)
	return TRUE

/mob/living/basic/human/proc/can_keep_patching_up()
	if(client || !ai_controller || ai_controller.blackboard[BB_BASIC_MOB_TARGET_IN_SIGHT] != TRUE)
		return TRUE
	return !!ai_find_covering_ally(src, ai_controller.blackboard[BB_BASIC_MOB_CURRENT_TARGET])

// no shooting while healing
/mob/living/basic/human/proc/on_pre_ranged_attack(datum/source, atom/target)
	SIGNAL_HANDLER
	if(!client && is_patching_up())
		return COMPONENT_CANCEL_RANGED_ATTACK
