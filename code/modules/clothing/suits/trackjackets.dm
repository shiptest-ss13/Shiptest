// Track Jackets

/obj/item/clothing/suit/toggle/track
	name = "track jacket"
	desc = "A striped, baggy jacket built for running, loitering, and keeping you comfortable."
	icon = 'icons/obj/clothing/suits/toggle.dmi'
	mob_overlay_icon = 'icons/mob/clothing/suits/toggle.dmi'
	icon_state = "tcoat"
	base_icon_state = "tcoat"
	item_state = "tcoat"
	body_parts_covered = CHEST|GROIN|ARMS
	cold_protection = CHEST|GROIN|ARMS
	min_cold_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT
	togglename = "zipper"
	allowed = list(
		/obj/item/flashlight,
		/obj/item/tank/internals/emergency_oxygen,
		/obj/item/tank/internals/plasmaman,
		/obj/item/toy,
		/obj/item/storage/fancy/cigarettes,
		/obj/item/lighter,
		/obj/item/radio,
		/obj/item/storage/pill_bottle
	)
	unique_reskin = list(
		"white track jacket" = "tcoatwhite",
		"black track jacket" = "tcoat",
		"red track jacket" = "tcoatred",
		"teal track jacket" = "tcoatteal",
		"blue track jacket" = "tcoatblue",
		"purple track jacket" = "tcoatpurple",
		"pink track jacket" = "tcoatpink"
	)
	supports_variations = KEPORI_VARIATION

/obj/item/clothing/suit/toggle/track/white
	icon_state = "tcoatwhite"
	current_skin = "white track jacket"

/obj/item/clothing/suit/toggle/track/black
	icon_state = "tcoat"
	current_skin = "black track jacket"

/obj/item/clothing/suit/toggle/track/red
	icon_state = "tcoatred"
	current_skin = "red track jacket"

/obj/item/clothing/suit/toggle/track/teal
	icon_state = "tcoatteal"
	current_skin = "teal track jacket"

/obj/item/clothing/suit/toggle/track/blue
	icon_state = "tcoatblue"
	current_skin = "blue track jacket"

/obj/item/clothing/suit/toggle/track/purple
	icon_state = "tcoatpurple"
	current_skin = "purple track jacket"

/obj/item/clothing/suit/toggle/track/pink
	icon_state = "tcoatpink"
	current_skin = "pink track jacket"

/obj/item/clothing/suit/toggle/track/starcity
	name = "Star City freight jacket"
	desc = "An unofficial track jacket often found worn by Star City port workers. Tough enough to not get damaged easy, while still comfortable."
	icon_state = "tcoatstar"
	base_icon_state = "tcoatstar"
	item_state = "tcoatstar"
	unique_reskin = null

/obj/item/clothing/suit/toggle/funnel
	name = "funnel jacket"
	desc = "A funnel neck jacket, good for keeping you warm and comfy."
	icon = 'icons/obj/clothing/suits/toggle.dmi'
	mob_overlay_icon = 'icons/mob/clothing/suits/toggle.dmi'
	icon_state = "funnel"
	base_icon_state = "funnel"
	item_state = "funnel"
	body_parts_covered = CHEST|GROIN|ARMS
	cold_protection = CHEST|GROIN|ARMS
	min_cold_protection_temperature = FIRE_SUIT_MIN_TEMP_PROTECT
	togglename = "zipper"
	allowed = list(
		/obj/item/flashlight,
		/obj/item/tank/internals/emergency_oxygen,
		/obj/item/tank/internals/plasmaman,
		/obj/item/toy,
		/obj/item/storage/fancy/cigarettes,
		/obj/item/lighter,
		/obj/item/radio,
		/obj/item/storage/pill_bottle
	)
	unique_reskin = list(
		"white funnel jacket" = "funnelwhite",
		"black funnel jacket" = "funnel",
		"red funnel jacket" = "funnelred",
		"teal funnel jacket" = "funnelteal",
		"blue funnel jacket" = "funnelblue",
		"purple funnel jacket" = "funnelpurple",
		"pink funnel jacket" = "funnelpink"
	)
	supports_variations = KEPORI_VARIATION

/obj/item/clothing/suit/toggle/funnel/white
	icon_state = "funnelwhite"
	current_skin = "white funnel jacket"

/obj/item/clothing/suit/toggle/funnel/black
	icon_state = "funnel"
	current_skin = "black funnel jacket"

/obj/item/clothing/suit/toggle/funnel/red
	icon_state = "funnelred"
	current_skin = "red funnel jacket"

/obj/item/clothing/suit/toggle/funnel/teal
	icon_state = "funnelteal"
	current_skin = "teal funnel jacket"

/obj/item/clothing/suit/toggle/funnel/blue
	icon_state = "funnelblue"
	current_skin = "blue funnel jacket"

/obj/item/clothing/suit/toggle/funnel/purple
	icon_state = "funnelpurple"
	current_skin = "purple funnel jacket"

/obj/item/clothing/suit/toggle/funnel/pink
	icon_state = "funnelpink"
	current_skin = "pink funnel jacket"

/obj/item/clothing/suit/toggle/funnel/clover
	name = "Clover Corporation funnel jacket"
	desc = "A funnel neck jacket, with Clover Corporation iconography neatly designed on it. Will probably get a beer bottle thrown at you for wearing it at Lanchester."
	icon_state = "funnelclover"
	base_icon_state = "funnelclover"
	item_state = "funnelclover"
	unique_reskin = null
