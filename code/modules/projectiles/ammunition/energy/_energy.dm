/obj/item/ammo_casing/energy
	name = "energy weapon lens"
	desc = "The part of the gun that makes the laser go pew."
	caliber = CALIBER_NULL
	projectile_type = /obj/projectile/energy
	///The amount of energy a cell needs to expend to create this shot.
	var/e_cost = 1000
	///playerfacing name of the fire mode
	var/select_name = "energy"
	resistance_flags = INDESTRUCTIBLE
	fire_sound = 'sound/weapons/gun/laser/sharplite-fire.ogg'
	heavy_metal = FALSE
	delay = 5
