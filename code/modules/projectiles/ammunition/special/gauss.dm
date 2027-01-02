// for power consumption - roughly 8 mags until we start getting penalties, 16 mags until we run dry

/obj/item/ammo_casing/caseless/gauss
	name = "ferromagnetic pellet"
	desc = "A small metal pellet."
	caliber = CALIBER_GAUSS_PELLET
	icon_state = "gauss-pellet"
	projectile_type = /obj/projectile/bullet/gauss
	auto_rotate = FALSE
	firing_effect_type = /obj/effect/temp_visual/dir_setting/firing_effect/gauss
	stack_size = 22
	can_cookoff = FALSE
	var/energy_cost = 20

/obj/item/ammo_casing/caseless/gauss/hc
	name = "high conductivity pellet"
	desc = "A small crystal-metal pellet."
	icon_state = "hc-pellet"
	projectile_type = /obj/projectile/bullet/gauss/hc
	auto_rotate = FALSE
	firing_effect_type = /obj/effect/temp_visual/dir_setting/firing_effect/gauss
	energy_cost = 30

/obj/item/ammo_casing/caseless/gauss/lance
	name = "ferromagnetic lance"
	desc = "A sharp metal rod."
	caliber = CALIBER_GAUSS_LANCE
	icon_state = "gauss-lance"
	projectile_type = /obj/projectile/bullet/gauss/lance
	auto_rotate = FALSE
	energy_cost = 155
	stack_size = 16

/obj/item/ammo_casing/caseless/gauss/lance/hc
	name = "high conductivity lance"
	desc = "A sharp crystal-metal lance."
	icon_state = "hc-lance"
	projectile_type = /obj/projectile/bullet/gauss/lance/hc
	auto_rotate = FALSE
	firing_effect_type = /obj/effect/temp_visual/dir_setting/firing_effect/gauss
	energy_cost = 45

/obj/item/ammo_casing/caseless/gauss/slug
	name = "ferromagnetic slug"
	desc = "A large metal slug."
	caliber = CALIBER_GAUSS_SLUG
	icon_state = "gauss-slug"
	projectile_type = /obj/projectile/bullet/gauss/slug
	auto_rotate = FALSE
	energy_cost = 90
	stack_size = 10

/obj/item/ammo_casing/caseless/gauss/slug/hc
	name = "high conductivity slug"
	desc = "A large crystal-metal slug."
	icon_state = "hc-slug"
	projectile_type = /obj/projectile/bullet/gauss/slug/hc
	auto_rotate = FALSE
	firing_effect_type = /obj/effect/temp_visual/dir_setting/firing_effect/gauss
	energy_cost = 135

/obj/item/ammo_casing/caseless/gauss/rod
	name = "ferromagnetic rod"
	desc = "A heavy and incredibly dense alloy rod."
	caliber = CALIBER_GAUSS_ROD
	icon_state = "gauss-rod"
	projectile_type = /obj/projectile/bullet/gauss/rod
	auto_rotate = FALSE
	energy_cost = 450
	stack_size = 5

/obj/item/ammo_casing/caseless/gauss/flechette
	name = "ferromagnetic flechette bundle"
	desc = "A tightly packed bundle of metal flechettes."
	caliber = CALIBER_GAUSS_FLECHETTE
	projectile_type = /obj/projectile/bullet/gauss/flechette
	icon_state = "gauss-slug"
	auto_rotate = FALSE
	energy_cost = 100
	pellets = 4
	variance = 8
	stack_size = 10

/obj/item/ammo_casing/caseless/gauss/flechette/hc
	name = "high conductivity flechette bundle"
	desc = "A tightly packed bundle of crystal-metal flechettes."
	projectile_type = /obj/projectile/bullet/gauss/flechette/hc
	icon_state = "hc-slug"
	auto_rotate = FALSE
	energy_cost = 150
	firing_effect_type = /obj/effect/temp_visual/dir_setting/firing_effect/gauss
	pellets = 4
	variance = 8
	stack_size = 10

/obj/item/ammo_casing/caseless/gauss/tavsha
	name = "2x15mm Tav'Sha gauss dart"
	desc = "A small magnetic dart."
	caliber = CALIBER_GAUSS_TAVSHA
	icon_state = "gauss-lance"
	projectile_type = /obj/projectile/bullet/gauss/tavsha
	auto_rotate = FALSE
	stack_size = 30
	energy_cost = 0
	can_cookoff = TRUE

/obj/item/ammo_casing/caseless/gauss/tavsha/shock
	name = "2x15mm Tav'Sha shock gauss dart"
	projectile_type = /obj/projectile/bullet/gauss/tavsha/shock

/obj/item/ammo_casing/caseless/gauss/deusha
	name = "3x20mm Deu'Sha gauss dart"
	desc = "A small magnetic dart."
	caliber = CALIBER_GAUSS_DESHUA
	icon_state = "gauss-lance"
	projectile_type = /obj/projectile/bullet/gauss/deusha
	auto_rotate = FALSE
	stack_size = 30
	energy_cost = 0
	can_cookoff = TRUE

/obj/item/ammo_casing/caseless/gauss/deusha/shock
	name = "3x20mm Deu'Sha shock gauss dart"
	desc = "A small magnetic dart."
	projectile_type = /obj/projectile/bullet/gauss/deusha/shock
