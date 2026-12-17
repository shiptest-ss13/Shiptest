/obj/projectile/flare
	name = "flare"
	icon_state = "flare"
	hitsound = "sparks"
	damage = 5
	demolition_mod = 0
	range = 12
	eyeblur = 10
	damage_type = BURN

/obj/projectile/flare/on_hit(atom/target)
	. = ..()
	//set that bitch on fiyah
	if(isliving(target))
		var/mob/living/M = target
		M.adjust_fire_stacks(2)
		M.ignite_mob()
	new /obj/item/flashlight/flare/projectile_flare(get_turf(src))

/obj/projectile/flare/on_range()
	. = ..()
	on_hit(loc)

/obj/projectile/flare/signal
	name = "signal flare"
	icon_state = "flare"
	hitsound = "sparks"
	damage = 0
	range = 7
	speed = 30
	damage_type = BURN
	projectile_phasing = (ALL & (~PASSCLOSEDTURF))
	can_hit_turfs = TRUE

/obj/projectile/flare/signal/pixel_move()
	. = ..()
	animate(src, time = 1, pixel_z = pixel_z+4, alpha = alpha-20, easing = SINE_EASING, flags = ANIMATION_PARALLEL,)

/obj/projectile/flare/signal/Range()
	var/area/our_area = get_area(src)
	if(!our_area?.outdoors)
		on_hit(loc)
		qdel(src)

/obj/projectile/flare/signal/on_hit(atom/target)
	new /obj/effect/temp_visual/signal_flare(loc)
	qdel(src)

/obj/effect/temp_visual/signal_flare
	icon = 'icons/effects/64x64.dmi'
	icon_state = "flare"
	layer = FLY_LAYER
	light_system = STATIC_LIGHT
	light_power = 15
	light_color = LIGHT_COLOR_FLARE
	light_range = 12
	color = "#EF473F"

	pixel_x = -18
	pixel_z = 32
	duration = 180 SECONDS

/obj/effect/temp_visual/signal_flare/Initialize(mapload)
	. = ..()
	var/turf/our_turf = get_turf(src)
	var/area/our_area = get_area(our_turf)
	if(!our_area.outdoors)
		//hit the ceiling
		visible_message(span_warning("The flare hits the ceiling of the area and tumbles to the ground in a fizzle!"))
		playsound(src.loc, 'sound/effects/clang.ogg', 50, FALSE, FALSE)
		new /obj/item/flashlight/flare/burnt/projectile_flare(loc)
		return INITIALIZE_HINT_QDEL
	particles = new /particles/smoke/turf_fire
	playsound(our_turf,'sound/weapons/gun/general/rocket_launch.ogg',100, 1, 6)
	animate(src, time = duration/2, pixel_z = 150)
	animate(src, time = duration/2, pixel_z = 0)

/obj/effect/temp_visual/signal_flare/Destroy()
	. = ..()
	if(!force)
		//trash
		new /obj/item/flashlight/flare/burnt/projectile_flare(loc)
