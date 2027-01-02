/obj/item/ammo_box/magazine/cm15_12g
	name = "CM-15 magazine (12g buckshot)"
	desc = "An almost straight, 8-round magazine designed for the CM-15 shotgun."
	icon_state = "cm15_mag-1"
	base_icon_state = "cm15_mag"
	ammo_type = /obj/item/ammo_casing/shotgun/buckshot
	caliber = CALIBER_12GA
	max_ammo = 8
	multiple_sprites = AMMO_BOX_FULL_EMPTY

/obj/item/ammo_box/magazine/cm15_12g/empty
	start_empty = TRUE

/obj/item/ammo_box/magazine/cm15_12g/incendiary
	name = "CM-15 magazine (12g incendiary)"
	desc = "An almost straight, 8-round magazine designed for the CM-15 shotgun. This one was loaded with incendiary slugs. Be careful!"
	ammo_type = /obj/item/ammo_casing/shotgun/incendiary
	caliber = CALIBER_12GA
