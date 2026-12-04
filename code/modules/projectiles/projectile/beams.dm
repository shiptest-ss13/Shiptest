/obj/projectile/beam
	name = "laser"
	icon_state = "laser"
	pass_flags = PASSTABLE | PASSGLASS | PASSGRILLE
	projectile_piercing = PASSWEAKSTRUCTURE
	damage = 25
	armour_penetration = -5
	damage_type = BURN
	wound_bonus = -20
	bare_wound_bonus = 10

	hitsound = 'sound/weapons/gun/hit/energy_impact1.ogg'
	hitsound_non_living = 'sound/weapons/effects/searwall.ogg'
	hitsound_glass = 'sound/weapons/effects/searwall.ogg'
	hitsound_stone = 'sound/weapons/sear.ogg'
	hitsound_metal = 'sound/weapons/effects/searwall.ogg'
	hitsound_wood = 'sound/weapons/sear.ogg'
	hitsound_snow = 'sound/weapons/sear.ogg'

	near_miss_sound = 'sound/weapons/gun/hit/energy_miss1.ogg'
	ricochet_sound = 'sound/weapons/gun/hit/energy_ricochet1.ogg'

	bullet_identifier = "laser"

	flag = "laser"
	eyeblur = 2
	impact_effect_type = /obj/effect/temp_visual/impact_effect/red_laser
	light_system = MOVABLE_LIGHT
	light_range = 1.5
	light_power = 1
	light_color = COLOR_SOFT_RED
	ricochets_max = 50
	ricochet_chance = 90
	ricochet_incidence_leeway = 75
	reflectable = REFLECT_NORMAL

/obj/projectile/beam/throw_atom_into_space()
	return


/obj/projectile/beam/laser
	tracer_type = /obj/effect/projectile/tracer/laser
	muzzle_type = /obj/effect/projectile/muzzle/laser
	impact_type = /obj/effect/projectile/impact/laser

/obj/projectile/beam/laser/light
	damage = 15

/obj/projectile/beam/laser/sharplite
	icon_state = "sharplite_laser"
	light_color = COLOR_BLUE_LIGHT
	damage = 25
	armour_penetration = -5

	pass_flags = PASSTABLE | PASSGRILLE //does not go through glass

	impact_effect_type = /obj/effect/temp_visual/impact_effect/blue_laser

	speed = 0.3

/obj/projectile/beam/weak/sharplite
	icon_state = "sharplite_laser_light"
	damage = 20
	speed = 0.3
	light_color = COLOR_BLUE_LIGHT
	impact_effect_type = /obj/effect/temp_visual/impact_effect/blue_laser
	pass_flags = PASSTABLE | PASSGRILLE //does not go through glass


/obj/projectile/beam/laser/sharplite/dmr
	icon_state = "sharplite_laser_stronger"
	damage = 35
	armour_penetration = 30

/obj/projectile/beam/laser/assault/sharplite
	icon_state = "sharplite_laser_heavy"
	damage = 25
	armour_penetration = 20
	speed = 0.3
	wound_bonus = 0
	bare_wound_bonus = 20
	pass_flags = PASSTABLE | PASSGRILLE //does not go through glass

	light_color = COLOR_BLUE_LIGHT
	impact_effect_type = /obj/effect/temp_visual/impact_effect/blue_laser

/obj/projectile/beam/laser/sharplite/sniper
	icon_state = "sharplite_laser_sniper"
	damage = 40
	armour_penetration = 40
	speed = 0.2
	wound_bonus = 0
	bare_wound_bonus = 20

/obj/projectile/beam/laser/light/sharplite
	icon_state = "sharplite_laser_light"
	speed = 0.4
	pass_flags = PASSTABLE | PASSGRILLE //does not go through glass

/obj/projectile/beam/laser/eoehoma
	icon_state = "eoehoma_laser"
	damage = 35
	armour_penetration = 0
	speed = 0.8
	pass_flags = PASSTABLE | PASSGRILLE

/obj/projectile/beam/laser/eoehoma/wasp
	damage = 30

// e20 default projectile
/obj/projectile/beam/laser/eoehoma/mining/on_hit(atom/target, blocked = FALSE)
	. = ..()
	if(!isclosedturf(target))
		return BULLET_ACT_HIT
	if(ismineralturf(target))
		damage *= 4
	else
		damage *= 2

	return BULLET_ACT_HIT

// e20 heavy beam
/obj/projectile/beam/emitter/hitscan/e20_heavy
	icon_state = "eoehoma_laser_heavy"
	damage = 55
	fire_color = "red"
	impact_effect_type = /obj/effect/temp_visual/impact_effect/red_laser
	light_color = COLOR_SOFT_RED
	tracer_type = /obj/effect/projectile/tracer/heavy_laser
	muzzle_type = /obj/effect/projectile/muzzle/heavy_laser
	impact_type = /obj/effect/projectile/impact/heavy_laser

// e20 pierce beam
/obj/projectile/beam/hitscan/e20_pierce
	name = "concentrated mining beam"
	tracer_type = /obj/effect/projectile/tracer/e20_pierce
	muzzle_type = /obj/effect/projectile/muzzle/e20_pierce
	impact_type = /obj/effect/projectile/impact/e20_pierce

	projectile_piercing = PASSMOB

	range = 8
	damage_constant = 0.7
	damage = 40
	armour_penetration = 60

/obj/projectile/beam/hitscan/e20_pierce/prehit_pierce(atom/target)
	. = ..()
	if(ismineralturf(target))
		return PROJECTILE_PIERCE_HIT

/obj/projectile/beam/hitscan/e20_pierce/on_hit(atom/target, blocked = FALSE)
	. = ..()
	damage = initial(damage) // prevents infinite damage stacking
	if(!isclosedturf(target))
		return BULLET_ACT_HIT
	if(ismineralturf(target))
		damage *= 3 // slightly lower to prevent slagging
	else
		damage *= 2

	return BULLET_ACT_HIT

// e10 overcharge projectile
/obj/projectile/beam/laser/eoehoma/heavy
	icon_state = "heavylaser"
	damage = 40
	speed = 1

	pass_flags = PASSTABLE | PASSGRILLE

/obj/projectile/beam/laser/eoehoma/heavy/on_hit(atom/target, blocked = FALSE)
	..()
	explosion(get_turf(loc),0,0,2,flame_range = 3, light_dam = 20, light_item_dam = 0)
	return BULLET_ACT_HIT

/obj/projectile/beam/laser/clover
	icon_state = "clover_pulse_light"
	damage = 20
	armour_penetration = -10

	light_color = COLOR_CYAN
	pass_flags = PASSTABLE | PASSGRILLE //does not go through glass

	impact_effect_type = /obj/effect/temp_visual/impact_effect/blue_laser

/obj/projectile/beam/laser/clover/smg
	damage = 25

/obj/projectile/beam/laser/clover/magnum
	icon_state = "clover_pulse"
	damage = 35
	armour_penetration = 10

/obj/projectile/beam/laser/clover/highpower
	icon_state = "clover_pulse"
	damage = 25
	armour_penetration = 10

/obj/projectile/beam/laser/clover/overcharge
	icon_state = "clover_pulse_heavy"
	damage = 40
	armour_penetration = 0
	speed = 0.6

/obj/projectile/beam/laser/clover/overcharge/on_hit(atom/target, blocked = FALSE)
	..()
	explosion(get_turf(loc),0,0,3,flame_range = 2, light_dam = 20, light_item_dam = 0)
	return BULLET_ACT_HIT


/obj/projectile/beam/laser/clover/shotgun
	damage = 15
	armour_penetration = -15

	wound_bonus = -30

	var/tile_dropoff = 1
	var/ap_dropoff = 5
	var/ap_dropoff_cutoff = -20

/obj/projectile/beam/laser/clover/shotgun/Range() //10% loss per tile = max range of 10, generally
	..()
	if(damage > 0)
		damage -= tile_dropoff
	if(armour_penetration > ap_dropoff_cutoff)
		armour_penetration -= ap_dropoff
	if(accuracy_mod < 3)
		accuracy_mod += 0.3
	if(damage < 0 && stamina < 0)
		qdel(src)

/obj/projectile/beam/laser/assault
	icon_state = "eoehoma_laser_heavy"
	damage = 25
	armour_penetration = 20

	pass_flags = PASSTABLE | PASSGRILLE

/obj/projectile/beam/laser/heavylaser
	name = "heavy laser"
	icon_state = "eoehoma_laser_heavy"
	damage = 40
	tracer_type = /obj/effect/projectile/tracer/heavy_laser
	muzzle_type = /obj/effect/projectile/muzzle/heavy_laser
	impact_type = /obj/effect/projectile/impact/heavy_laser

	pass_flags = PASSTABLE | PASSGRILLE

/obj/projectile/beam/laser/heavylaser/assault
	armour_penetration = 20

/obj/projectile/beam/laser/heavylaser/sharplite
	speed = 0.4

/obj/projectile/beam/laser/on_hit(atom/target, blocked = FALSE)
	. = ..()
	if(isliving(target))
		var/mob/living/M = target
		M.ignite_mob()
	else if(isturf(target))
		impact_effect_type = /obj/effect/temp_visual/impact_effect/red_laser/wall

/obj/projectile/beam/weak
	damage = 15

/obj/projectile/beam/weak/shotgun
	damage = 20
	armour_penetration = -10
	var/tile_dropoff = 1
	var/ap_dropoff = 5
	var/ap_dropoff_cutoff = -35

/obj/projectile/beam/weak/shotgun/Range() //10% loss per tile = max range of 10, generally
	..()
	if(damage > 0)
		damage -= tile_dropoff
	if(armour_penetration > ap_dropoff_cutoff)
		armour_penetration -= ap_dropoff
	if(accuracy_mod < 3)
		accuracy_mod += 0.3
	if(damage < 0 && stamina < 0)
		qdel(src)

/obj/projectile/beam/weak/shotgun/sharplite
	icon_state = "sharplite_laser_light"
	light_color = COLOR_BLUE_LIGHT

	impact_effect_type = /obj/effect/temp_visual/impact_effect/blue_laser

	speed = 0.3
	pass_flags = PASSGRILLE | PASSTABLE

/obj/projectile/beam/weaker
	damage = 10

/obj/projectile/beam/chaff
	icon_state = "sharplite_laser_light"
	damage = 5
	speed = 0.3
	light_color = COLOR_BLUE_LIGHT
	impact_effect_type = /obj/effect/temp_visual/impact_effect/blue_laser
	pass_flags = PASSTABLE | PASSGRILLE //does not go through glass

/obj/projectile/beam/weak/low_range
	damage = 10
	range = 9

/obj/projectile/beam/weak/penetrator
	armour_penetration = 50

/obj/projectile/beam/laser/weak/negative_ap
	damage = 15
	armour_penetration = -30
	range = 9

/obj/projectile/beam/laser/weak/negative_ap/low_range
	range = 6

/obj/projectile/beam/practice
	name = "practice laser"
	damage = 0
	nodamage = TRUE

/obj/projectile/beam/practice/sharplite
	name = "practice laser"
	damage = 0
	nodamage = TRUE
	speed = 0.25

/obj/projectile/beam/laser/slug
	name = "laser slug"
	icon_state = "eoehoma_laser_heavy"
	damage = 20
	armour_penetration = 40

	pass_flags = PASSTABLE | PASSGRILLE

/obj/projectile/beam/scatter
	name = "laser pellet"
	icon_state = "eoehoma_laser_light"
	damage = 10

	pass_flags = PASSTABLE | PASSGRILLE

/obj/projectile/beam/xray
	name = "\improper X-ray beam"
	icon_state = "xray"
	flag = "rad"
	damage = 15
	irradiate = 300
	range = 15
	pass_flags = PASSTABLE | PASSGLASS | PASSGRILLE | PASSCLOSEDTURF

	impact_effect_type = /obj/effect/temp_visual/impact_effect/green_laser
	light_color = LIGHT_COLOR_GREEN
	tracer_type = /obj/effect/projectile/tracer/xray
	muzzle_type = /obj/effect/projectile/muzzle/xray
	impact_type = /obj/effect/projectile/impact/xray

/obj/projectile/beam/disabler
	name = "disabler beam"
	icon_state = "omnilaser"
	damage = 30
	armour_penetration = -20
	damage_type = STAMINA
	flag = "energy"
	bullet_identifier = "disabler"
	hitsound = 'sound/weapons/tap.ogg'
	hitsound_glass = null
	hitsound_stone = null
	hitsound_metal = null
	hitsound_wood = null
	hitsound_snow = null
	eyeblur = 0
	impact_effect_type = /obj/effect/temp_visual/impact_effect/blue_laser
	light_color = LIGHT_COLOR_BLUE
	tracer_type = /obj/effect/projectile/tracer/disabler
	muzzle_type = /obj/effect/projectile/muzzle/disabler
	impact_type = /obj/effect/projectile/impact/disabler

/obj/projectile/beam/disabler/sharplite
	icon_state = "sharplite_disabler"
	light_color = COLOR_PALE_ORANGE
	speed = 0.3

/obj/projectile/beam/disabler/clover
	icon_state = "clover_disabler"
	light_color = COLOR_ORANGE

/obj/projectile/beam/disabler/clover/weak
	icon_state = "clover_disabler_light"
	damage = 15
	armour_penetration = -20

/obj/projectile/beam/disabler/weak
	damage = 15

/obj/projectile/beam/disabler/weak/sharplite
	speed = 0.4

/obj/projectile/beam/disabler/weak/negative_ap
	armour_penetration = -30
	range = 9

/obj/projectile/beam/disabler/weak/negative_ap/sharplite
	icon_state = "sharplite_disabler_light"
	light_color = COLOR_PALE_ORANGE
	armour_penetration = -30
	range = 9
	speed = 0.3

/obj/projectile/beam/disabler/weak/negative_ap/low_range
	range = 6

/obj/projectile/beam/pulse
	name = "pulse"
	icon_state = "u_laser"
	damage = 40
	bullet_identifier = "pulse"
	wall_damage_flags = PROJECTILE_BONUS_DAMAGE_MINERALS | PROJECTILE_BONUS_DAMAGE_WALLS | PROJECTILE_BONUS_DAMAGE_RWALLS
	wall_damage_override = 250
	demolition_mod = 5
	impact_effect_type = /obj/effect/temp_visual/impact_effect/blue_laser
	light_color = LIGHT_COLOR_BLUE
	tracer_type = /obj/effect/projectile/tracer/pulse
	muzzle_type = /obj/effect/projectile/muzzle/pulse
	impact_type = /obj/effect/projectile/impact/pulse
	var/starts_fires = TRUE

/obj/projectile/beam/pulse/on_hit(atom/target, blocked = FALSE)
	. = ..()
	if(!starts_fires)
		return
	var/turf/targets_turf = target.loc
	if(!isopenturf(targets_turf))
		return
	targets_turf.ignite_turf(rand(8,22), "blue")

/obj/projectile/beam/pulse/sharplite_turret
	wall_damage_flags = null
	wall_damage_override = 0
	demolition_mod = 0
	speed = 0.4

/obj/projectile/beam/pulse/shotgun
	damage = 40
	starts_fires = FALSE

/obj/projectile/beam/pulse/condor
	range = 128

/obj/projectile/beam/pulse/heavy
	name = "heavy pulse laser"
	icon_state = "pulse1_bl"
	var/life = 20

/obj/projectile/beam/pulse/heavy/on_hit(atom/target, blocked = FALSE)
	life -= 10
	if(life > 0)
		. = BULLET_ACT_FORCE_PIERCE
	..()

/obj/projectile/beam/emitter
	name = "emitter beam"
	icon_state = "emitter"
	damage = 60 //osha violation waiting to happen
	impact_effect_type = /obj/effect/temp_visual/impact_effect/green_laser
	light_color = LIGHT_COLOR_GREEN

/obj/projectile/beam/emitter/singularity_pull()
	return //don't want the emitters to miss

/obj/projectile/beam/lasertag
	name = "laser tag beam"
	icon_state = "omnilaser"
	hitsound = null
	damage = 0
	damage_type = STAMINA
	flag = "laser"
	var/suit_types = list(/obj/item/clothing/suit/redtag, /obj/item/clothing/suit/bluetag)
	impact_effect_type = /obj/effect/temp_visual/impact_effect/blue_laser
	light_color = LIGHT_COLOR_BLUE

/obj/projectile/beam/lasertag/on_hit(atom/target, blocked = FALSE)
	. = ..()
	if(ishuman(target))
		var/mob/living/carbon/human/M = target
		if(istype(M.wear_suit))
			if(M.wear_suit.type in suit_types)
				M.adjustStaminaLoss(34)

/obj/projectile/beam/lasertag/redtag
	icon_state = "laser"
	suit_types = list(/obj/item/clothing/suit/bluetag)
	impact_effect_type = /obj/effect/temp_visual/impact_effect/red_laser
	light_color = COLOR_SOFT_RED
	tracer_type = /obj/effect/projectile/tracer/laser
	muzzle_type = /obj/effect/projectile/muzzle/laser
	impact_type = /obj/effect/projectile/impact/laser

/obj/projectile/beam/lasertag/redtag/hitscan
	hitscan = TRUE

/obj/projectile/beam/lasertag/bluetag
	icon_state = "bluelaser"
	suit_types = list(/obj/item/clothing/suit/redtag)
	tracer_type = /obj/effect/projectile/tracer/laser/blue
	muzzle_type = /obj/effect/projectile/muzzle/laser/blue
	impact_type = /obj/effect/projectile/impact/laser/blue

/obj/projectile/beam/lasertag/bluetag/hitscan
	hitscan = TRUE

/obj/projectile/beam/instakill
	name = "instagib laser"
	icon_state = "purple_laser"
	damage = 200
	damage_type = BURN
	impact_effect_type = /obj/effect/temp_visual/impact_effect/purple_laser
	light_color = LIGHT_COLOR_PURPLE

/obj/projectile/beam/instakill/blue
	icon_state = "blue_laser"
	impact_effect_type = /obj/effect/temp_visual/impact_effect/blue_laser
	light_color = LIGHT_COLOR_BLUE

/obj/projectile/beam/instakill/red
	icon_state = "red_laser"
	impact_effect_type = /obj/effect/temp_visual/impact_effect/red_laser
	light_color = COLOR_SOFT_RED

/obj/projectile/beam/instakill/on_hit(atom/target)
	. = ..()
	if(iscarbon(target))
		var/mob/living/carbon/M = target
		M.visible_message(span_danger("[M] explodes into a shower of gibs!"))
		M.gib()

//a shrink ray that shrinks stuff, which grows back after a short while.
/obj/projectile/beam/shrink
	name = "shrink ray"
	icon_state = "blue_laser"
	hitsound = 'sound/weapons/shrink_hit.ogg'
	damage = 0
	damage_type = STAMINA
	flag = "energy"
	impact_effect_type = /obj/effect/temp_visual/impact_effect/shrink
	light_color = LIGHT_COLOR_BLUE
	var/shrink_time = 90

/obj/projectile/beam/shrink/on_hit(atom/target, blocked = FALSE)
	. = ..()
	if(isopenturf(target) || istype(target, /turf/closed/indestructible))//shrunk floors wouldnt do anything except look weird, i-walls shouldnt be bypassable
		return
	target.AddComponent(/datum/component/shrink, shrink_time)

/obj/projectile/beam/emitter/hitscan
	hitscan = TRUE
	tracer_type = /obj/effect/projectile/tracer/laser/emitter
	muzzle_type = /obj/effect/projectile/muzzle/laser/emitter
	impact_type = /obj/effect/projectile/impact/laser/emitter
	impact_effect_type = null
	var/fire_color = "green"

/obj/projectile/beam/emitter/hitscan/on_hit(atom/target, blocked = FALSE)
	. = ..()
	var/turf/targets_turf = target.loc
	if(!isopenturf(targets_turf))
		return
	targets_turf.ignite_turf(rand(8,22), fire_color)
