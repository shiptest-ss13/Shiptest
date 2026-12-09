//goat
/mob/living/simple_animal/hostile/retaliate/goat
	name = "goat"
	desc = "Not known for their pleasant disposition."
	icon_state = "goat"
	icon_living = "goat"
	icon_dead = "goat_dead"
	speak = list("EHEHEHEHEH","eh?")
	speak_emote = list("brays")
	emote_hear = list("brays.")
	emote_see = list("shakes its head.", "stamps a foot.", "glares around.")
	speak_chance = 1
	turns_per_move = 5
	see_in_dark = 6
	butcher_results = list(/obj/item/food/meat/slab = 4)
	response_help_continuous = "pets"
	response_help_simple = "pet"
	response_disarm_continuous = "gently pushes aside"
	response_disarm_simple = "gently push aside"
	response_harm_continuous = "kicks"
	response_harm_simple = "kick"
	faction = list("goat")
	mob_biotypes = MOB_ORGANIC|MOB_BEAST
	attack_verb_continuous = "kicks"
	attack_verb_simple = "kick"
	attack_sound = 'sound/weapons/punch1.ogg'
	health = 40
	maxHealth = 40
	minbodytemp = 180
	melee_damage_lower = 1
	melee_damage_upper = 2
	environment_smash = ENVIRONMENT_SMASH_NONE
	stop_automated_movement_when_pulled = 1
	blood_volume = BLOOD_VOLUME_NORMAL

	footstep_type = FOOTSTEP_MOB_SHOE

/mob/living/simple_animal/hostile/retaliate/goat/Initialize()
	AddComponent(/datum/component/udder)
	. = ..()

/mob/living/simple_animal/hostile/retaliate/goat/Life(seconds_per_tick = SSMOBS_DT, times_fired)
	. = ..()
	if(.)
		//chance to go crazy and start wacking stuff
		if(!enemies.len && SPT_PROB(0.5, seconds_per_tick))
			Retaliate()

		if(enemies.len && SPT_PROB(5, seconds_per_tick))
			enemies = list()
			LoseTarget()
			src.visible_message(span_notice("[src] calms down."))
	if(stat != CONSCIOUS)
		return

	eat_plants()
	if(pulledby)
		return

	for(var/direction in shuffle(list(1,2,4,8,5,6,9,10)))
		var/step = get_step(src, direction)
		if(step && ((locate(/obj/structure/spacevine) in step) || (locate(/obj/structure/glowshroom) in step)))
			Move(step, get_dir(src, step))

/mob/living/simple_animal/hostile/retaliate/goat/Retaliate()
	..()
	src.visible_message(span_danger("[src] gets an evil-looking gleam in [p_their()] eye."))

/mob/living/simple_animal/hostile/retaliate/goat/Move()
	. = ..()
	if(!stat)
		eat_plants()

/mob/living/simple_animal/hostile/retaliate/goat/proc/eat_plants()
	var/eaten = FALSE
	var/obj/structure/spacevine/SV = locate(/obj/structure/spacevine) in loc
	if(SV)
		SV.eat(src)
		eaten = TRUE

	var/obj/structure/glowshroom/GS = locate(/obj/structure/glowshroom) in loc
	if(GS)
		qdel(GS)
		eaten = TRUE

	if(eaten && prob(10))
		say("Nom")

/mob/living/simple_animal/chick
	name = "\improper chick"
	desc = "Adorable! They make such a racket though."
	icon_state = "chick"
	icon_living = "chick"
	icon_dead = "chick_dead"
	icon_gib = "chick_gib"
	gender = FEMALE
	mob_biotypes = MOB_ORGANIC|MOB_BEAST
	speak = list("Cherp.","Cherp?","Chirrup.","Cheep!")
	speak_emote = list("cheeps")
	emote_hear = list("cheeps.")
	emote_see = list("pecks at the ground.","flaps its tiny wings.")
	density = FALSE
	speak_chance = 2
	turns_per_move = 2
	butcher_results = list(/obj/item/food/meat/slab/chicken = 1)
	response_help_continuous = "pets"
	response_help_simple = "pet"
	response_disarm_continuous = "gently pushes aside"
	response_disarm_simple = "gently push aside"
	response_harm_continuous = "kicks"
	response_harm_simple = "kick"
	attack_verb_continuous = "kicks"
	attack_verb_simple = "kick"
	health = 3
	maxHealth = 3
	ventcrawler = VENTCRAWLER_ALWAYS
	var/amount_grown = 0
	pass_flags = PASSTABLE | PASSGRILLE | PASSMOB
	mob_size = MOB_SIZE_TINY
	footstep_type = FOOTSTEP_MOB_CLAW

/mob/living/simple_animal/chick/Initialize()
	. = ..()
	pixel_x = base_pixel_x + rand(-6, 6)
	pixel_y = base_pixel_y + rand(0, 10)

/mob/living/simple_animal/chick/Life(seconds_per_tick = SSMOBS_DT, times_fired)
	. =..()
	if(!.)
		return
	if(!stat && !ckey)
		amount_grown += rand(0.5 * seconds_per_tick, 1 * seconds_per_tick)
		if(amount_grown >= 100)
			new /mob/living/simple_animal/chicken(src.loc)
			qdel(src)

/mob/living/simple_animal/chick/holo/Life(seconds_per_tick = SSMOBS_DT, times_fired)
	..()
	amount_grown = 0

/mob/living/simple_animal/chicken
	name = "\improper chicken"
	desc = "Hopefully the eggs are good this season."
	gender = FEMALE
	mob_biotypes = MOB_ORGANIC|MOB_BEAST
	icon_state = "chicken_brown"
	icon_living = "chicken_brown"
	icon_dead = "chicken_brown_dead"
	speak = list("Cluck!","BWAAAAARK BWAK BWAK BWAK!","Bwaak bwak.")
	speak_emote = list("clucks","croons")
	emote_hear = list("clucks.")
	emote_see = list("pecks at the ground.","flaps its wings viciously.")
	density = FALSE
	speak_chance = 2
	turns_per_move = 3
	butcher_results = list(/obj/item/food/meat/slab/chicken = 2)
	var/egg_type = /obj/item/food/egg
	food_type = list(
		/obj/item/food/grown/wheat,
		/obj/item/food/grown/oat,
		/obj/item/food/grown/rice,
		/obj/item/food/grown/corn,
		) //domesticated version requires handfeeding grains
	response_help_continuous = "pets"
	response_help_simple = "pet"
	response_disarm_continuous = "gently pushes aside"
	response_disarm_simple = "gently push aside"
	response_harm_continuous = "kicks"
	response_harm_simple = "kick"
	attack_verb_continuous = "kicks"
	attack_verb_simple = "kick"
	health = 15
	maxHealth = 15
	ventcrawler = VENTCRAWLER_ALWAYS
	var/eggsleft = 0 //farm chickens can still hatch chicks but don't start with any
	var/eggsFertile = TRUE
	var/body_color
	var/icon_prefix = "chicken"
	pass_flags = PASSTABLE | PASSMOB
	mob_size = MOB_SIZE_SMALL
	var/list/feedMessages = list("It clucks happily.","It clucks happily.")
	var/list/layMessage = EGG_LAYING_MESSAGES
	var/list/validColors = list("brown","black","white")
	var/static/chicken_count = 0

	footstep_type = FOOTSTEP_MOB_CLAW

/mob/living/simple_animal/chicken/Initialize()
	. = ..()
	if(!body_color)
		body_color = pick(validColors)
	icon_state = "[icon_prefix]_[body_color]"
	icon_living = "[icon_prefix]_[body_color]"
	icon_dead = "[icon_prefix]_[body_color]_dead"
	pixel_x = rand(-6, 6)
	pixel_y = rand(0, 10)
	++chicken_count

/mob/living/simple_animal/chicken/Destroy()
	--chicken_count
	return ..()

/mob/living/simple_animal/chicken/attackby(obj/item/O, mob/user, params)
	if(is_type_in_list(O, food_type)) //feedin' dem chickens
		if(!stat && eggsleft < 8)
			var/feedmsg = "[user] feeds [O] to [name]! [pick(feedMessages)]"
			user.visible_message(feedmsg)
			qdel(O)
			eggsleft += rand(1, 4)
		else
			to_chat(user, span_warning("[name] doesn't seem hungry!"))
	else
		..()

/mob/living/simple_animal/chicken/Life(seconds_per_tick = SSMOBS_DT, times_fired)
	. =..()
	if(!.)
		return
	if((!stat && SPT_PROB(1.5, seconds_per_tick) && eggsleft > 0) && egg_type)
		visible_message(span_alertalien("[src] [pick(layMessage)]"))
		eggsleft--
		var/obj/item/E = new egg_type(get_turf(src))
		E.pixel_x = E.base_pixel_x + rand(-6, 6)
		E.pixel_y = E.base_pixel_y + rand(-6, 6)
		if(eggsFertile)
			if(chicken_count < MAX_CHICKENS && prob(25))
				START_PROCESSING(SSobj, E)

/obj/item/food/egg/var/amount_grown = 0
/obj/item/food/egg/process(seconds_per_tick)
	if(isturf(loc))
		amount_grown += rand(1,2) * seconds_per_tick
		if(amount_grown >= 200)
			visible_message(span_notice("[src] hatches with a quiet cracking sound."))
			new /mob/living/simple_animal/chick(get_turf(src))
			STOP_PROCESSING(SSobj, src)
			qdel(src)
	else
		STOP_PROCESSING(SSobj, src)

//junglefowl
/mob/living/simple_animal/hostile/retaliate/chicken
	name = "\improper junglefowl"
	desc = "A small, fierce, feathered beast."
	gender = FEMALE
	mob_biotypes = MOB_ORGANIC|MOB_BEAST
	icon_state = "chicken_brown"
	icon_living = "chicken_brown"
	icon_dead = "chicken_brown_dead"
	speak = list("Cluck!","BWAAAAARK BWAK BWAK BWAK!","Bwaak bwak.")
	speak_emote = list("clucks","croons")
	emote_hear = list("clucks.")
	emote_see = list("pecks at the ground.","flaps its wings viciously.")
	density = FALSE
	speak_chance = 2
	turns_per_move = 3
	butcher_results = list(/obj/item/food/meat/slab/chicken = 2)
	var/egg_type = /obj/item/food/egg
	food_type = list(
		/obj/item/food/grown/wheat,
		/obj/item/food/grown/oat,
		/obj/item/food/grown/rice,
		/obj/item/food/grown/berries,
		/obj/item/food/grown/cherries,
		/obj/item/food/grown/grapes,
		/obj/item/food/grown/wheat,
		/obj/item/food/grown/peas,
		/obj/item/food/grown/rice,
		/obj/item/food/grown/soybeans,
		/obj/item/food/grown/bluecherries,
		/obj/item/food/grown/grapes/green
		) //can handfeed them anything either variant eats in the wild
	response_help_continuous = "pets"
	response_help_simple = "pet"
	response_disarm_continuous = "gently pushes aside"
	response_disarm_simple = "gently push aside"
	response_harm_continuous = "kicks"
	response_harm_simple = "kick"
	attack_verb_continuous = "scratches"
	attack_verb_simple = "scratch"
	attack_sound = 'sound/weapons/slash.ogg'
	health = 25
	maxHealth = 25
	var/eggsleft = 2 //two eggs to start for wild ones sounds okay. they only lay more after foraging or being fed
	var/max_eggs = 8 //feeding or foraging won't raise eggsleft past this
	var/eggsFertile = FALSE //maybe infinitely proliferating  wild chickens is a bad idea
	var/body_color
	var/icon_prefix = "chicken"
	pass_flags = PASSTABLE
	mob_size = MOB_SIZE_SMALL
	var/list/feedMessages = list("It clucks happily.","It clucks happily.")
	var/list/layMessage = EGG_LAYING_MESSAGES
	var/list/validColors = list("brown","black","white")
	environment_smash = ENVIRONMENT_SMASH_NONE
	melee_damage_lower = 3
	melee_damage_upper = 10
	wanted_objects = list(
		/obj/structure/flora/ash/garden,
		/obj/item/food/grown/oat,
		/obj/item/food/grown/berries,
		/obj/item/food/grown/cherries,
		/obj/item/food/grown/grapes,
		/obj/item/food/grown/wheat,
		/obj/item/food/grown/peas,
		/obj/item/food/grown/rice,
		/obj/item/food/grown/soybeans
	)
	COOLDOWN_DECLARE(forage_cooldown)

	footstep_type = FOOTSTEP_MOB_CLAW

/mob/living/simple_animal/hostile/retaliate/chicken/Initialize()
	. = ..()
	if(!body_color)
		body_color = pick(validColors)
	icon_state = "[icon_prefix]_[body_color]"
	icon_living = "[icon_prefix]_[body_color]"
	icon_dead = "[icon_prefix]_[body_color]_dead"
	pixel_x = rand(-6, 6)
	pixel_y = rand(0, 10)

/mob/living/simple_animal/hostile/retaliate/chicken/ListTargets()
	. = ..()
	if(!length(.))
		return garden_search()

/mob/living/simple_animal/hostile/retaliate/chicken/proc/garden_search()
	. = list()
	if(eggsleft > 0)
		return
	var/atom/target_from = GET_TARGETS_FROM(src)
	var/gardens_allowed = COOLDOWN_FINISHED(src, forage_cooldown)
	for(var/atom/forage as anything in typecache_filter_list(range(vision_range, target_from), wanted_objects))
		if(!gardens_allowed && istype(forage, /obj/structure/flora/ash/garden))
			continue
		if(can_see(target_from, forage, vision_range))
			. += forage

/mob/living/simple_animal/hostile/retaliate/chicken/CanAttack(atom/the_target)
	var/static/list/ignored_forage = typecacheof(list(
		/obj/item/food/grown/berries/poison,
		/obj/item/food/grown/berries/death,
		/obj/structure/flora/ash/garden/seaweed,
	))
	if(is_type_in_typecache(the_target, ignored_forage))
		return FALSE
	if(istype(the_target, /obj/structure/flora/ash/garden))
		var/obj/structure/flora/ash/garden/garden = the_target
		if(garden.harvested)
			return FALSE
	return ..()

/mob/living/simple_animal/hostile/retaliate/chicken/AttackingTarget()
	if(istype(target, /obj/structure/flora/ash/garden))
		var/obj/structure/flora/ash/garden/garden = target
		visible_message(span_notice("[src] pecks through [garden], searching for food!"), blind_message = span_hear("You hear something rustling through the undergrowth."))
		LoseTarget()
		garden.harvest()
		COOLDOWN_START(src, forage_cooldown, 1 MINUTES)
		return TRUE
	if(isitem(target) && is_type_in_typecache(target, wanted_objects))
		var/obj/item/found_food = target
		visible_message(span_notice("[src] gobbles up [found_food]."), blind_message = span_hear("You hear something munching."))
		playsound(src, 'sound/items/eatfood.ogg', 25, TRUE)
		LoseTarget()
		qdel(found_food)
		eggsleft = min(eggsleft + 1, max_eggs)
		return TRUE
	return ..()

/mob/living/simple_animal/hostile/retaliate/chicken/adjustHealth(amount, updating_health = TRUE, forced = FALSE)
	. = ..()
	if(. > 0 && stat == CONSCIOUS && isobj(target))
		LoseTarget()
		FindTarget()

/mob/living/simple_animal/hostile/retaliate/chicken/attackby(obj/item/fed_item, mob/user, params)
	if(is_type_in_list(fed_item, food_type))
		if(!stat && eggsleft < max_eggs)
			var/feedmsg = "[user] feeds [fed_item] to [name]! [pick(feedMessages)]"
			user.visible_message(feedmsg)
			qdel(fed_item)
			eggsleft = min(eggsleft + rand(1, 4), max_eggs)
		else
			to_chat(user, span_warning("[name] doesn't seem hungry!"))
	else
		..()

/mob/living/simple_animal/hostile/retaliate/chicken/Life(seconds_per_tick = SSMOBS_DT, times_fired) //this code is nigh incomprehensible to me but it works.
	. =..()
	if(!.)
		return
	if(!stat && eggsleft > 0 && egg_type && SPT_PROB(1.5, seconds_per_tick))
		lay_egg()
	if(stat != CONSCIOUS || eggsleft > 0 || AIStatus != AI_IDLE || !COOLDOWN_FINISHED(src, forage_cooldown))
		return
	COOLDOWN_START(src, forage_cooldown, 1 MINUTES)
	if(FindTarget())
		toggle_ai(AI_ON)

/mob/living/simple_animal/hostile/retaliate/chicken/proc/lay_egg()
	var/nearby_eggs = 0
	for(var/obj/item/food/egg/nearby_egg in range(2, src))
		nearby_eggs++
	if(nearby_eggs >= 3)
		return
	visible_message(span_alertalien("[src] [pick(layMessage)]"), blind_message = span_hear("You hear a soft rustle."))
	eggsleft--
	var/obj/item/new_egg = new egg_type(get_turf(src))
	new_egg.pixel_x = new_egg.base_pixel_x + rand(-6, 6)
	new_egg.pixel_y = new_egg.base_pixel_y + rand(-6, 6)
	if(eggsFertile && prob(25))
		START_PROCESSING(SSobj, new_egg)

/mob/living/simple_animal/deer
	name = "doe"
	desc = "A gentle, peaceful forest animal. How did this get into space?"
	icon_state = "deer-doe"
	icon_living = "deer-doe"
	icon_dead = "deer-doe-dead"
	gender = FEMALE
	mob_biotypes = MOB_ORGANIC|MOB_BEAST
	speak = list("Weeeeeeee?","Weeee","WEOOOOOOOOOO")
	speak_emote = list("grunts","grunts lowly")
	emote_hear = list("brays.")
	emote_see = list("shakes its head.")
	speak_chance = 1
	turns_per_move = 5
	see_in_dark = 6
	butcher_results = list(/obj/item/food/meat/slab = 3)
	response_help_continuous = "pets"
	response_help_simple = "pet"
	response_disarm_continuous = "gently nudges"
	response_disarm_simple = "gently nudges aside"
	response_harm_continuous = "kicks"
	response_harm_simple = "kick"
	attack_verb_continuous = "bucks"
	attack_verb_simple = "buck"
	attack_sound = 'sound/weapons/punch1.ogg'
	health = 75
	maxHealth = 75
	blood_volume = BLOOD_VOLUME_NORMAL
	food_type = list(/obj/item/food/grown/apple)
	footstep_type = FOOTSTEP_MOB_SHOE

//Now that they cant lay eggs I will want to repath these at some point
/mob/living/simple_animal/chicken/rabbit
	name = "\improper rabbit"
	desc = "The hippiest hop around."
	icon = 'icons/mob/easter.dmi'
	icon_state = "b_rabbit"
	icon_living = "b_rabbit"
	icon_dead = "b_rabbit_dead"
	icon_prefix = "b_rabbit"
	speak = list()
	speak_emote = list("sniffles","twitches")
	emote_hear = list("hops.")
	emote_see = list("hops around.","bounces up and down.")
	butcher_results = list(/obj/item/food/meat/slab = 1)
	food_type = /obj/item/food/grown/carrot
	minbodytemp = 0
	eggsFertile = FALSE
	eggsleft = 0
	egg_type = null
	feedMessages = list("It nibbles happily.","It noms happily.")
	layMessage = list("hides an egg.","scampers around suspiciously.","begins making a huge racket.","begins shuffling.")
