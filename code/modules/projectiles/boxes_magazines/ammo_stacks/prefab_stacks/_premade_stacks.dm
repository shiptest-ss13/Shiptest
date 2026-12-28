// macro for automatically creating a prefab ammo stack and filling a box with it
// box_path - path of the box we want to populate with the generated stack
//			  the prefab stack subtype is also generated at this path
// casing_path - which ammo casing we're putting in the stack
#define PREFAB_STACK_HELPER(box_path, casing_path) \
	/obj/item/storage/box/ammo/##box_path/PopulateContents() { \
		var/static/items_inside = list(\
			/obj/item/ammo_box/magazine/ammo_stack/prefilled/##box_path = 4); \
		generate_items_inside(items_inside, src); \
	}\
	/obj/item/ammo_box/magazine/ammo_stack/prefilled/##box_path { \
		ammo_type = /obj/item/ammo_casing/##casing_path; \
	} \

/obj/item/ammo_box/magazine/ammo_stack/prefilled
	var/load_override //if we want the stack to spawn with a certain amount of ammo for whatever reason

/obj/item/ammo_box/magazine/ammo_stack/prefilled/Initialize(mapload, amt, to_copy)
	if(ammo_type)
		max_ammo = ammo_type.stack_size
	if(amt)
		load_override = amt
	if(to_copy)
		ammo_type = to_copy
	make_stack()
	update_appearance()
	. = ..()

/obj/item/ammo_box/magazine/ammo_stack/prefilled/proc/make_stack()
	var/obj/item/ammo_casing/to_copy = ammo_type
	src.top_off(amount = load_override)
	caliber = to_copy.caliber
	base_icon_state = "[initial(to_copy.icon_state)][to_copy.bullet_skin ? "-[to_copy.bullet_skin]" : ""]"
	name = "handful of [to_copy.name]s"

/obj/item/storage/box/ammo //base type, don't use this!
	name = "box of default ammo"
	desc = "A box of ammunition. Not for consumption."
	icon = 'icons/obj/ammunition/ammo_boxes.dmi'
	icon_state = "9mmbox"
	custom_materials = list(/datum/material/iron = 200)
	possible_illustrations = null
	illustration = null
	foldable = null
