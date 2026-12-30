/obj/item/attachment/gun/ballistic/flare
	name = "underbarrel flaregun"
	desc = "An underbarrel flaregun for lighting the path ahead."
	icon_state = "riotlauncher"
	weapon_type = /obj/item/gun/ballistic/flare_gun/underbarrel
	has_safety = FALSE

/obj/item/gun/ballistic/flare_gun/underbarrel
	autowiki_hidden = TRUE //attachment
	name = "underbarrel flare gun"
	spawn_no_ammo = TRUE
	default_ammo_type = /obj/item/ammo_box/magazine/internal/flare/underbarrel
	allowed_ammo_types = list(
		/obj/item/ammo_box/magazine/internal/flare/underbarrel,
	)
	//seriously fuck you
	break_action = FALSE
	has_safety = FALSE
	safety = FALSE

/obj/item/gun/ballistic/flare_gun/underbarrel/unique_action(mob/living/user)
	return FALSE

/obj/item/ammo_box/magazine/internal/flare/underbarrel
	name = "underbarrel flare gun magazine"
	max_ammo = 4
