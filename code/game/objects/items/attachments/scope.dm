/obj/item/attachment/scope
	name = "scope"
	desc = "An attachment for the scope of a weapon. Allows one to aim down the sight."
	icon_state = "small_scope"

	slot = ATTACHMENT_SLOT_SCOPE
	pixel_shift_x = 1
	pixel_shift_y = 2
	size_mod = 0
	unique_reskin = list(
		"Scope" = "small_scope",
		"Classic" = "small_scope_old",
		)
	unique_reskin_flags = UNIQUE_RESKIN_CHANGES_INHAND
	zoom_mod = 4
	min_recoil_mod = 0.1
	aim_slowdown_mod = 0.2

/obj/item/attachment/scope/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/zoom/standalone, require_two_handed = FALSE, stay_zoomed_while_moving = FALSE, zoom_out_radius = zoom_out_mod, zoom_out_offset = zoom_mod)

/obj/item/attachment/scope/old
	icon_state = "small_scope_old"
	examine_list_hidden = TRUE // identical to scope, no need to list both separately

/obj/item/attachment/long_scope
	name = "long range scope"
	desc = "An attachment for the scope of a weapon. Allows one to aim down the sight."
	icon_state = "scope"

	slot = ATTACHMENT_SLOT_SCOPE
	pixel_shift_x = 1
	pixel_shift_y = 2
	size_mod = 1
	zoom_mod = 10
	zoom_out_mod = 3
	min_recoil_mod = 0.1
	aim_slowdown_mod = 0.4

/obj/item/attachment/long_scope/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/zoom/standalone, require_two_handed = FALSE, stay_zoomed_while_moving = FALSE, zoom_out_radius = zoom_out_mod, zoom_out_offset = zoom_mod)
