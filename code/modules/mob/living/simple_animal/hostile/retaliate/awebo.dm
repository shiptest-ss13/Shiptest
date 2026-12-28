///Willow Ptarmigan, aka Willow Grouse or "Awebo Bird." Code copied from junglefowl in farm_animals.dm

/mob/living/simple_animal/hostile/retaliate/chicken/awebo
	name = "\improper willow grouse"
	desc = "Also known as the Willow Ptarmigan, this small, white bird native to many cold planets is notorious for being extremely territorial and picking fights with creatures more than twice its size."
	gender = MALE //males are the territorial ones
	icon_state = "awebo_white"
	icon_living = "awebo_white"
	icon_dead = "awebo_white_dead"
	speak = list("Awebo. Awebo.","Bupbupbupbupbup.","Bgow. Bgow. Bgow.", "EWEEE-EEH.")
	speak_emote = list("chirps", "growls")
	emote_hear = list("awebos.")
	emote_see = list("looks around...","hops and flaps its wings!")
	speak_chance = 4 //yapper
	butcher_results = list(/obj/item/food/meat/slab/chicken = 2)
	egg_type = /obj/item/food/egg/small
	food_type = list( //things you can handfeed them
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
		)
	wanted_objects = list( //things they'll search for and eat on their own
		/obj/structure/flora/ash/garden,
		/obj/item/food/grown/oat,
		/obj/item/food/grown/berries,
		/obj/item/food/grown/bluecherries,
		/obj/item/food/grown/grapes/green
	) //forage list based off their irl diet
	response_help_continuous = "pets"
	response_help_simple = "pet"
	response_disarm_continuous = "gently pushes aside"
	response_disarm_simple = "gently push aside"
	response_harm_continuous = "kicks"
	response_harm_simple = "kick"
	attack_verb_continuous = "pecks"
	attack_verb_simple = "peck"
	health = 40
	maxHealth = 40
	icon_prefix = "awebo"
	feedMessages = list("It grunts happily.","It awebos happily.")
	layMessage = list("brushes away some snow. There's an egg here!") //they're males.
	validColors = list("white", "brown")
	environment_smash = ENVIRONMENT_SMASH_NONE
	melee_damage_lower = 5
	melee_damage_upper = 10
	footstep_type = FOOTSTEP_MOB_CLAW
