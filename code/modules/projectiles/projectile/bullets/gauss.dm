// Ferromagnetic Pellet (Claris)

/obj/projectile/bullet/gauss
	name = "ferromagnetic pellet"
	icon_state = "gauss-pellet"
	damage = 25
	range = 35
	light_system = 2
	light_color = MOVABLE_LIGHT
	light_range = 3

/obj/projectile/bullet/gauss/hc
	name = "ferromagnetic pellet"
	damage = 15
	armour_penetration = 60
	range = 50
	hitscan = TRUE
	light_system = 0
	light_range = 0
	muzzle_type = /obj/effect/projectile/muzzle/gauss
	tracer_type = /obj/effect/projectile/tracer/gauss
	impact_type = /obj/effect/projectile/impact/gauss

// Ferromagnetic Lance (Lucerne)

/obj/projectile/bullet/gauss/lance
	name = "ferromagnetic lance"
	icon_state = "redtrac"
	damage = 30
	armour_penetration = 20

/obj/projectile/bullet/gauss/lance/hc
	name = "ferromagnetic lance"
	damage = 20
	armour_penetration = 80
	range = 50
	hitscan = TRUE
	light_system = 0
	light_range = 0
	muzzle_type = /obj/effect/projectile/muzzle/gauss
	tracer_type = /obj/effect/projectile/tracer/gauss
	impact_type = /obj/effect/projectile/impact/gauss

// Ferromagnetic Slug (Hasenmatt)

/obj/projectile/bullet/gauss/slug
	name = "ferromagnetic slug"
	icon_state = "gauss-slug"
	damage = 50
	armour_penetration = -30
	speed = 0.8

/obj/projectile/bullet/gauss/slug/hc
	name = "ferromagnetic slug"
	damage = 35
	armour_penetration = 0
	range = 50
	hitscan = TRUE
	light_system = 0
	light_range = 0
	muzzle_type = /obj/effect/projectile/muzzle/gauss
	tracer_type = /obj/effect/projectile/tracer/gauss
	impact_type = /obj/effect/projectile/impact/gauss

// Ferromagnetic rod (Atelier)

/obj/projectile/bullet/gauss/rod
	name = "ferrogmagnetic rod"
	icon_state = "sabot"
	stamina = 10
	damage = 60
	armour_penetration = 50
	knockdown = 30
	demolition_mod = 2
	wall_damage_override = 125
	projectile_piercing = PASSMOB | PASSCLOSEDTURF | PASSGLASS | PASSSTRUCTURE | PASSWEAKSTRUCTURE | PASSTABLE | PASSGLASS | PASSGRILLE | PASSMACHINE // we stop for nobody

/obj/projectile/bullet/gauss/rod/on_hit(atom/target, blocked)
	. = ..()
	// throw targets we hit, but only on the last hit so we don't give iframes
	if(!projectile_piercing && ismovable(target) && isliving(target))
		var/atom/movable/M = target
		var/atom/throw_target = get_edge_target_turf(M, dir)
		M.throw_at(throw_target, 4, 2)
	if(pierces > 4) // no immovable rod rp
		projectile_piercing = null

// Ferromagnetic flechettes (Bielersee)

/obj/projectile/bullet/gauss/flechette
	name = "ferromagnetic flechette"
	icon_state = "redtrac"
	damage = 15

/obj/projectile/bullet/gauss/flechette/hc
	name = "ferromagnetic flechette"
	damage = 10
	armour_penetration = 20
	range = 50
	hitscan = TRUE
	light_system = 0
	light_range = 0
	muzzle_type = /obj/effect/projectile/muzzle/gauss
	tracer_type = /obj/effect/projectile/tracer/gauss
	impact_type = /obj/effect/projectile/impact/gauss

/* Cybersun Gauss Darts */

/obj/projectile/bullet/gauss/tavsha
	name = "tav'sha dart"
	icon_state = "gauss-pellet"
	bullet_identifier = "dart"

	damage = 7
	armour_penetration = 30

	homing_turn_speed = 7
	homing_inaccuracy_min = 0
	homing_inaccuracy_max = 16

	ricochets_max = 0
	range = 30
	light_system = 0
	speed = BULLET_SPEED_HANDGUN

	transform = matrix(0.7, 0, 0, 0, 0.7, 0)

/obj/projectile/bullet/gauss/tavsha/shock
	name = "tav'sha shock dart"
	icon_state = "shock-pellet"
	bullet_identifier = "dart"

	damage = 7
	armour_penetration = 30
	damage_type = STAMINA

/obj/projectile/bullet/gauss/tavsha/shock/on_hit(atom/target, blocked, pierce_hit, hit_zone)
	. = ..()
	//add some vfx so it looks evil as fuck
	if(prob(25))
		do_sparks(1, TRUE, target)
	if(isliving(target) && blocked < 100 && prob(7))
		var/mob/living/shocked = target
		//marved
		shocked.electrocute_act(2, src, 0)

/obj/projectile/bullet/gauss/deusha
	name = "deu'sha dart"
	icon_state = "gauss-pellet"
	bullet_identifier = "dart"

	damage = 10
	armour_penetration = 35

	homing_turn_speed = 4
	homing_inaccuracy_min = 0
	homing_inaccuracy_max = 16

	ricochets_max = 0
	range = 30
	light_system = 0
	//old shotgun speed & intended value.
	speed = 0.5

/obj/projectile/bullet/gauss/deusha/shock
	name = "deu'sha shock dart"
	icon_state = "shock-pellet"
	damage = 10
	armour_penetration = 35
	damage_type = STAMINA

/obj/projectile/bullet/gauss/deusha/shock/on_hit(atom/target, blocked, pierce_hit, hit_zone)
	. = ..()
	//add some vfx so it looks evil as fuck
	if(prob(25))
		do_sparks(1, TRUE, target)
	if(isliving(target) && blocked < 100 && prob(15))
		var/mob/living/shocked = target
		//marved
		shocked.electrocute_act(2, src, 0)

// swiss cheese dma rod
/obj/projectile/bullet/dma_rod
	name = "sharpened metal rod"
	desc = "Now, about that beer I owed you."
	icon_state = "magspear"
	damage = 50
	armour_penetration = 15
	range = 15
