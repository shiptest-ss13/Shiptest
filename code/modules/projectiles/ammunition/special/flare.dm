/obj/item/ammo_casing/flare
	name = "flare"
	desc = "A brightly burning flare wrapped within a solid casing. Perfect for lighting the dark."
	icon_state = "flare"
	caliber = "flare"
	heavy_metal = FALSE
	caseless = TRUE
	projectile_type = /obj/projectile/flare
	auto_rotate = FALSE
	stack_size = 1
	auto_scatter = FALSE

/obj/item/ammo_casing/flare/try_stacking(obj/item/ammo_casing/other_casing, mob/living/user)
	//no fuck off
	return FALSE

/obj/item/ammo_casing/flare/signal
	name = "signal flare"
	desc = "A flare casing containing a high-flying signalling flare "
	icon_state = "signal_flare"
	heavy_metal = FALSE
	caseless = TRUE
	projectile_type = /obj/projectile/flare/signal
	auto_rotate = FALSE
