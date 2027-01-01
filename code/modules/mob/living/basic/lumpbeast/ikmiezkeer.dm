/mob/living/basic/lumpbeast
	name = "common ikmiezkeer"
	desc = "A large amphibious lizard native to the coasts of Kalixis. The Ikmiezkeer has one of the strongest bites of any quadruped in the frontier, and they're known for being quite territorial. Their large bodies store hefty supplies of fat and nutrients."
	icon = 'icons/mob/beasts/lumpbeasts.dmi'
	icon_state = "lumpbeast"
	icon_living = "lumpbeast"
	icon_dead = "lumpbeast_dead"
	a_intent = INTENT_HARM
	mob_biotypes = MOB_ORGANIC|MOB_BEAST|MOB_REPTILE
	health = 200
	maxHealth = 200
	speed = 3
	melee_damage_lower = 30
	melee_damage_upper = 30
	wound_bonus = -5
	bare_wound_bonus = 20
	sharpness = SHARP_POINTY
	friendly_verb_continuous = "sniffs"
	friendly_verb_simple = "sniff"
	speak_emote = list("galumphs")
	death_message = "collapses into a heap of purple."
	armor = list("melee" = 20, "bullet" = 0, "laser" = 0, "energy" = 0, "bomb" = 20, "bio" = 10, "rad" = 10, "fire" = 50, "acid" = 10)
	faction = list(FACTION_MINING)
	move_resist = MOVE_FORCE_STRONG
	butcher_results = list(/obj/item/food/meat/slab/lumpbeast = 3, /obj/item/stack/sheet/sinew = 2, /obj/item/stack/sheet/bone = 2)
	attack_verb_continuous = "chomps"
	attack_verb_simple = "chomp"
	attack_sound = 'sound/weapons/bladeslice.ogg'
	habitable_atmos = IMMUNE_ATMOS_REQS
	minimum_survivable_temperature = TCMB
	maximum_survivable_temperature = T0C + 1500
	mob_size = MOB_SIZE_LARGE
	ai_controller = /datum/ai_controller/basic_controller/ikmeiezkeer
	leash_distance = 8 // chases you off rather than hunting you down
	/// How close someone can come to its home before it warns them off
	var/territory_range = 4
	/// Emotes it warns people off with
	var/list/territory_warnings = list("thumps its tail.", "lets out a loud, hissing roar.", "puffs itself up and stamps the ground.")

/mob/living/basic/lumpbeast/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/ai_retaliate)
	AddElement(/datum/element/ai_reacts_to_harm)
	setup_ai()

/mob/living/basic/lumpbeast/apply_ai_vars()
	. = ..()
	set_ai_var_key(BB_TERRITORY_RANGE, territory_range || null)
	set_ai_var_key(BB_TERRITORY_WARNINGS, length(territory_warnings) ? string_list(territory_warnings) : null)

/mob/living/basic/lumpbeast/get_live_ai_vars()
	var/static/list/live_ai_vars
	if(!live_ai_vars)
		live_ai_vars = ..() + list(NAMEOF(src, territory_range), NAMEOF(src, territory_warnings))
	return live_ai_vars

/mob/living/basic/lumpbeast/death(gibbed)
	move_force = MOVE_FORCE_DEFAULT
	move_resist = MOVE_RESIST_DEFAULT
	pull_force = PULL_FORCE_DEFAULT
	return ..()

// immediately hostile variant
/mob/living/basic/lumpbeast/hostile
	ai_controller = /datum/ai_controller/basic_controller/ikmeiezkeer/hostile
	leash_distance = null

/mob/living/basic/lumpbeast/frilled
	name = "frilled ikmiezkeer"
	desc = "A large lizard native to the deserts of Kalixis. The frilled ikmiezkeer retains its fire-fuel organ, and can spit fireballs at clueless prey or rivals that wander into its territory. Their large bodies store hefty supplies of fat and nutrients."
	icon_state = "frilled_lumpbeast"
	icon_living = "frilled_lumpbeast"
	icon_dead = "frilled_lumpbeast_dead"
	health = 160
	maxHealth = 160
	speed = 3
	armor = list("melee" = 20, "bullet" = 0, "laser" = 0, "energy" = 0, "bomb" = 20, "bio" = 10, "rad" = 10, "fire" = 80, "acid" = 10)
	butcher_results = list(/obj/item/food/meat/slab/lumpbeast = 3, /obj/item/stack/sheet/sinew = 2, /obj/item/stack/sheet/bone = 2, /obj/item/mob_trophy/pristine_frill = 1)
	guaranteed_butcher_results = null
	ai_controller = /datum/ai_controller/basic_controller/ikmeiezkeer/frilled
	leash_distance = 12 // hunts you down
	/// How close someone can come to its home before it warns them off
	territory_range = 6
	/// Emotes it warns people off with
	territory_warnings = list("thumps its tail.", "strikes its teeth together, making sparks.", "flares its frills.")
	death_message = "collapses into a heap."

/mob/living/basic/lumpbeast/frilled/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/ranged_attacks/windup, \
		projectile_type = /obj/projectile/lumpbeast_fireball, \
		projectile_sound = 'sound/magic/fireball.ogg', \
		cooldown_time = 7 SECONDS, \
		spread = 4, \
		windup_time = 1.2 SECONDS, \
		windup_message = "strikes its teeth together, its frills flaring!", \
		windup_sound = 'sound/magic/demon_dies.ogg')
	setup_ai()

/obj/projectile/lumpbeast_fireball
	name = "fireball"
	icon_state = "lumpfire"
	damage = 15
	damage_type = BURN
	flag = "fire"
	speed = 2
	range = 9
	light_system = MOVABLE_LIGHT
	light_range = 2
	light_color = LIGHT_COLOR_FIRE
	var/fire_stacks = 3

/obj/projectile/lumpbeast_fireball/on_hit(atom/target, blocked = FALSE)
	. = ..()
	if(!isliving(target))
		return
	var/mob/living/living_target = target
	living_target.adjust_fire_stacks(fire_stacks)
	living_target.ignite_mob()

/mob/living/basic/lumpbeast/frilled/hostile
	ai_controller = /datum/ai_controller/basic_controller/lumpbeast/frilled/hostile
	leash_distance = null
