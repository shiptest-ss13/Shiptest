/mob/living/basic/lumpbeast
	name = "frilled lumpbeast"
	desc = "A squat reptile with a crest of frills about its neck, and doesn't care for visitors."
	// placeholder sprites, point this where appropriate
	icon = 'icons/mob/icemoon/icemoon_monsters.dmi'
	icon_state = "ice_whelp"
	icon_living = "ice_whelp"
	icon_dead = "ice_whelp_dead"
	mob_biotypes = MOB_ORGANIC|MOB_BEAST
	mouse_opacity = MOUSE_OPACITY_ICON
	maxHealth = 80
	health = 80
	speed = 3
	obj_damage = 15
	melee_damage_lower = 12
	melee_damage_upper = 16
	sharpness = SHARP_POINTY
	attack_verb_continuous = "chomps"
	attack_verb_simple = "chomp"
	attack_sound = 'sound/weapons/bite.ogg'
	attack_vis_effect = ATTACK_EFFECT_BITE
	friendly_verb_continuous = "sniffs"
	friendly_verb_simple = "sniff"
	speak_emote = list("hisses")
	armor = list("melee" = 20, "bullet" = 10, "laser" = 10, "energy" = 10, "bomb" = 20, "bio" = 10, "rad" = 10, "fire" = 50, "acid" = 10)
	faction = list(FACTION_MINING)
	move_resist = MOVE_FORCE_STRONG
	butcher_results = list(/obj/item/food/meat/slab = 3, /obj/item/stack/sheet/sinew = 2, /obj/item/stack/sheet/bone = 2)
	habitable_atmos = IMMUNE_ATMOS_REQS
	minimum_survivable_temperature = TCMB
	maximum_survivable_temperature = T0C + 1500
	ai_controller = /datum/ai_controller/basic_controller/lumpbeast
	leash_distance = 8 // chases you off rather than hunting you down
	/// How close someone can come to its home before it warns them off
	var/territory_range = 4
	/// Emotes it warns people off with
	var/list/territory_warnings = list("flares its frills.", "lets out a low, rumbling hiss.", "puffs itself up and stamps the ground.")

/mob/living/basic/lumpbeast/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/ai_retaliate)
	AddElement(/datum/element/ai_reacts_to_harm)
	AddComponent(/datum/component/ranged_attacks/windup, \
		projectile_type = /obj/projectile/lumpbeast_fireball, \
		projectile_sound = 'sound/magic/fireball.ogg', \
		cooldown_time = 7 SECONDS, \
		spread = 4, \
		windup_time = 1.2 SECONDS, \
		windup_message = "rears back, its frills flaring!", \
		windup_sound = 'sound/magic/demon_dies.ogg')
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

// immediately hostile variant
/mob/living/basic/lumpbeast/hostile
	ai_controller = /datum/ai_controller/basic_controller/lumpbeast/hostile
	leash_distance = null

/obj/projectile/lumpbeast_fireball
	name = "fireball"
	icon_state = "fireball"
	damage = 15
	damage_type = BURN
	flag = "fire"
	speed = 1.2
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
