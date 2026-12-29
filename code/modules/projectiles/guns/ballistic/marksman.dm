/obj/item/gun/ballistic/automatic/marksman
	bad_type = /obj/item/gun/ballistic/automatic/marksman
	show_magazine_on_sprite = TRUE
	slot_flags = ITEM_SLOT_BACK | ITEM_SLOT_SUITSTORE

	burst_size = 1
	zoomable = TRUE //this var as true without setting anything else produces a 2x zoom
	wield_slowdown = DMR_SLOWDOWN
	aimed_wield_slowdown = LONG_RIFLE_AIM_SLOWDOWN
	zoom_amt = DMR_ZOOM
	wield_delay = 1 SECONDS

	min_recoil = 0.1

	light_range = 2

/obj/item/gun/ballistic/automatic/marksman/nail
	name = "FL-S Nail"
	desc = "An unconventional marksman rifle manufactured by Lixsur'sha Worskhop. Utilizes flechette rounds to increase hit probability at long range, to mixed results. Relatively unpopular in the marksman sphere due to flechettes spreading far out at long distances."

	icon = 'icons/obj/guns/manufacturer/lixsurworkshop/48x32.dmi'
	lefthand_file = 'icons/obj/guns/manufacturer/lixsurworkshop/lefthand.dmi'
	righthand_file = 'icons/obj/guns/manufacturer/lixsurworkshop/righthand.dmi'
	mob_overlay_icon = 'icons/obj/guns/manufacturer/lixsurworkshop/onmob.dmi'
	icon_state = "nail"
	item_state = "nail"
	show_magazine_on_sprite = TRUE
	weapon_weight = WEAPON_MEDIUM
	w_class = WEIGHT_CLASS_BULKY
	default_ammo_type = /obj/item/ammo_box/magazine/nail
	allowed_ammo_types = list(
		/obj/item/ammo_box/magazine/nail,
	)
	fire_sound = 'sound/weapons/gun/rifle/f4.ogg'
	suppressed_sound = 'sound/weapons/gun/general/heavy_shot_suppressed.ogg'
	burst_size = 0
	actions_types = list()
	manufacturer = MANUFACTURER_WORKSHOP

	slot_available = list(ATTACHMENT_SLOT_MUZZLE = 1)
	default_attachments = list(/obj/item/attachment/silencer/cobra) //they'll all be integrally suppressed. They're not getting much attachment freedom
	unique_attachments = list(/obj/item/attachment/silencer/cobra)

	zoom_amt = 6
	zoom_out_amt = 2
	wield_slowdown = DMR_SLOWDOWN
	spread = -4
	adjust_fire_select_icon_state_on_safety = TRUE
NO_MAG_GUN_HELPER(automatic/marksman/nail)

/obj/item/ammo_box/magazine/nail
	name = "Nail magazine (7x55mm)"
	desc = "A 15 round box magazine for the FL-S Nail."
	icon_state = "nailmag-1"
	base_icon_state = "nailmag"
	ammo_type = /obj/item/ammo_casing/nail
	caliber = CALIBER_NAIL
	max_ammo = 15
	multiple_sprites = AMMO_BOX_FULL_EMPTY

/obj/item/ammo_box/magazine/nail/empty
	start_empty = TRUE
