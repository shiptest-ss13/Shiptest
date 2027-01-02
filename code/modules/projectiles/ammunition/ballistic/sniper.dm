// .50 BMG (Sniper)

/obj/item/ammo_casing/p50
	name = ".50 BMG bullet casing"
	desc = "A .50 BMG bullet casing."
	icon_state = "big-steel"
	caliber = CALIBER_50
	projectile_type = /obj/projectile/bullet/p50
	stack_size = 5

/obj/item/ammo_casing/p50/soporific
	name = ".50 BMG soporific bullet casing"
	desc = "A .50 BMG soporific bullet casing."
	bullet_skin = "rubber"
	projectile_type = /obj/projectile/bullet/p50/soporific
	harmful = FALSE

/obj/item/ammo_casing/p50/penetrator
	name = ".50 BMG penetrator bullet casing"
	desc = "A .50 BMG penetrator bullet casing."
	bullet_skin = "ap"
	projectile_type = /obj/projectile/bullet/p50/penetrator

// .300 Magnum (Smile Rifle)

/obj/item/ammo_casing/a300
	name = ".300 Magnum bullet casing"
	desc = "A .300 Magnum bullet casing."
	icon_state = "rifle-steel"
	caliber = CALIBER_300
	projectile_type = /obj/projectile/bullet/a300
	stack_size = 5

/obj/item/ammo_casing/a300/trac
	name = ".300 Magnum Trac bullet casing"
	desc = "A .300 Magnum Tracker casing."
	projectile_type = /obj/projectile/bullet/a300/trac
	bullet_skin = "trac"

//6.5mm CLIP

/obj/item/ammo_casing/a65clip
	name = "6.5mm CLIP bullet casing"
	desc = "A 6.5mm CLIP bullet casing."
	icon_state = "big-brass"
	caliber = CALIBER_65
	projectile_type = /obj/projectile/bullet/a65clip
	stack_size = 5

/obj/item/ammo_casing/a65clip/trac
	name = "6.5mm CLIP tracker"
	desc = "A 6.5mm CLIP tracker."
	projectile_type = /obj/projectile/bullet/a65clip/trac
	bullet_skin = "trac"
