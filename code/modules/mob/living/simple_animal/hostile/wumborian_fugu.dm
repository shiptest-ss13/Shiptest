//A fragile mob that becomes temporarily invincible and large to attack
/mob/living/simple_animal/hostile/asteroid/fugu
	name = "wumborian fugu"
	desc = "The wumborian fugu rapidly increases its body mass in order to ward off its prey. Great care should be taken to avoid it while it's in this state as it is nearly invincible, but it cannot maintain its form forever."
	icon = 'icons/mob/lavaland/64x64megafauna.dmi'
	icon_state = "Fugu0"
	icon_living = "Fugu0"
	icon_aggro = "Fugu0"
	icon_dead = "Fugu_dead"
	icon_gib = "syndicate_gib"
	health_doll_icon = "Fugu0"
	mob_biotypes = MOB_ORGANIC|MOB_BEAST
	mouse_opacity = MOUSE_OPACITY_ICON
	move_to_delay = 5
	friendly_verb_continuous = "floats near"
	friendly_verb_simple = "float near"
	speak_emote = list("puffs")
	vision_range = 5
	speed = 0
	maxHealth = 50
	health = 50
	pixel_x = -16
	base_pixel_x = -16
	harm_intent_damage = 5
	obj_damage = 0
	melee_damage_lower = 0
	melee_damage_upper = 0
	attack_verb_continuous = "chomps"
	attack_verb_simple = "chomp"
	attack_sound = 'sound/weapons/punch1.ogg'
	throw_message = "is avoided by the"
	aggro_vision_range = 9
	mob_size = MOB_SIZE_SMALL
	environment_smash = ENVIRONMENT_SMASH_NONE
	armor = list(melee = 20, bullet = 10, laser = 30, energy = 80, bomb = 80, bio = 80, rad = 80, fire = 80, acid = 80, magic = 80)
	var/wumbo = 0
	var/datum/armor/deflated_armor 	//armor to restore when we deflate
	var/inflate_cooldown = 0
	var/datum/action/innate/fugu/expand/expand_action
	loot = list(/obj/item/fugu_gland{layer = ABOVE_MOB_LAYER})

/mob/living/simple_animal/hostile/asteroid/fugu/asteroid
	maxHealth = 40
	health = 40

/mob/living/simple_animal/hostile/asteroid/fugu/Initialize()
	. = ..()
	expand_action = new
	expand_action.Grant(src)

/mob/living/simple_animal/hostile/asteroid/fugu/Destroy()
	QDEL_NULL(expand_action)
	return ..()

/mob/living/simple_animal/hostile/asteroid/fugu/Life(seconds_per_tick = SSMOBS_DT, times_fired)
	if(!wumbo)
		inflate_cooldown = max((inflate_cooldown - seconds_per_tick / SSMOBS_DT), 0)
	if(target && AIStatus == AI_ON)
		expand_action.Activate()
	..()

/mob/living/simple_animal/hostile/asteroid/fugu/Aggro()
	..()
	expand_action.Activate()

/datum/action/innate/fugu
	icon_icon = 'icons/mob/actions/actions_animal.dmi'
	background_icon_state = "bg_fugu"

/datum/action/innate/fugu/expand
	name = "Inflate"
	desc = "Temporarily increases your size, and makes you significantly more dangerous and tough! Do not bully the fugu!"
	button_icon_state = "expand"

/datum/action/innate/fugu/expand/Activate()
	var/mob/living/simple_animal/hostile/asteroid/fugu/fugu = owner
	if(fugu.wumbo)
		to_chat(fugu, span_warning("YOU'RE ALREADY WUMBO!"))
		return
	if(fugu.inflate_cooldown)
		to_chat(fugu, span_warning("You need time to gather your strength!"))
		return
	if(fugu.buffed)
		to_chat(fugu, span_warning("Something is interfering with your growth!"))
		return
	fugu.wumbo = 1
	fugu.icon_state = "Fugu1"
	fugu.obj_damage = 60
	fugu.melee_damage_lower = 15
	fugu.melee_damage_upper = 20
	fugu.harm_intent_damage = 0
	fugu.throw_message = "is absorbed by the girth of the"
	fugu.retreat_distance = null
	fugu.minimum_distance = 1
	fugu.move_to_delay = 6
	fugu.environment_smash = ENVIRONMENT_SMASH_WALLS
	fugu.mob_size = MOB_SIZE_LARGE
	fugu.speed = 1
	fugu.deflated_armor = fugu.armor
	fugu.armor = getArmor(melee = 80, bullet = 60, laser = 80, energy = 80, bomb = 80, bio = 80, rad = 80, fire = 80, acid = 80, magic = 80)
	addtimer(CALLBACK(fugu, TYPE_PROC_REF(/mob/living/simple_animal/hostile/asteroid/fugu, Deflate)), 100)

/mob/living/simple_animal/hostile/asteroid/fugu/proc/Deflate()
	if(wumbo)
		GLOB.move_manager.stop_looping(src)
		wumbo = 0
		icon_state = "Fugu0"
		obj_damage = 0
		melee_damage_lower = 0
		melee_damage_upper = 0
		harm_intent_damage = 5
		throw_message = "is avoided by the"
		retreat_distance = 9
		minimum_distance = 9
		move_to_delay = 2
		inflate_cooldown = 4
		environment_smash = ENVIRONMENT_SMASH_NONE
		mob_size = MOB_SIZE_SMALL
		speed = 0
		if(deflated_armor)
			armor = deflated_armor
			deflated_armor = null

/mob/living/simple_animal/hostile/asteroid/fugu/death(gibbed)
	Deflate()
	..(gibbed)

/obj/item/fugu_gland
	name = "wumborian fugu gland"
	desc = "The key to the wumborian fugu's ability to increase its mass arbitrarily, this disgusting remnant can apply the same effect to other creatures, giving them great strength."
	icon = 'icons/obj/surgery.dmi'
	icon_state = "fugu_gland"
	item_flags = NOBLUDGEON
	w_class = WEIGHT_CLASS_NORMAL
	layer = MOB_LAYER
	var/list/banned_mobs

/obj/item/fugu_gland/afterattack(atom/target, mob/user, proximity_flag)
	. = ..()
	if(proximity_flag && isanimal(target))
		var/mob/living/simple_animal/A = target
		if(A.buffed || (A.type in banned_mobs) || A.stat)
			to_chat(user, span_warning("Something's interfering with [src]'s effects. It's no use."))
			return
		A.buffed++
		A.maxHealth *= 1.5
		A.health = min(A.maxHealth,A.health*1.5)
		A.melee_damage_lower = max((A.melee_damage_lower * 2), 10)
		A.melee_damage_upper = max((A.melee_damage_upper * 2), 10)
		A.transform *= 2
		A.environment_smash |= ENVIRONMENT_SMASH_STRUCTURES | ENVIRONMENT_SMASH_RWALLS
		to_chat(user, span_info("You increase the size of [A], giving it a surge of strength!"))
		qdel(src)
