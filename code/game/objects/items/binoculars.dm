/obj/item/binoculars
	name = "binoculars"
	desc = "Used for long-distance surveillance."
	item_state = "binoculars"
	icon_state = "binoculars"
	mob_overlay_icon = 'icons/mob/binoculars.dmi'
	slot_flags = ITEM_SLOT_BELT | ITEM_SLOT_NECK
	w_class = WEIGHT_CLASS_SMALL

/obj/item/binoculars/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/two_handed, force_unwielded = 8, force_wielded = 12)
	AddComponent(/datum/component/zoom/standalone, require_two_handed = TRUE, zoom_out_radius = 5.5, zoom_out_offset = 10, zoomed_item_state = "binoculars_wielded")
