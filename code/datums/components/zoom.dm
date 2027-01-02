// basic zoom component for implementing zooming behavior, see /standalone subtype below for the kind you can attach to items and have it work immediately
/datum/component/zoom
	dupe_mode = COMPONENT_DUPE_UNIQUE_PASSARGS

	var/stay_zoomed_while_moving = FALSE /// Is the user allowed to stay zoomed in while moving?
	var/zoom_out_radius = 1 /// How many tiles should we increase the users view radius when zoomed?
	var/zoom_out_offset = 1 /// How many tiles should we offset the users view when zoomed, in the dir being zoomed?

	var/mob/current_mob_zoomed /// The current mob that is using the parent to zoom

/datum/component/zoom/Initialize(stay_zoomed_while_moving = FALSE, zoom_out_radius = 1, zoom_out_offset = 1)
	if(!isitem(parent))
		return COMPONENT_INCOMPATIBLE

	src.stay_zoomed_while_moving = stay_zoomed_while_moving
	src.zoom_out_radius = zoom_out_radius
	src.zoom_out_offset = zoom_out_offset

/datum/component/zoom/InheritComponent(datum/component/new_component, original_component, stay_zoomed_while_moving, zoom_out_radius, zoom_out_offset)
	if(!original_component)
		return

	if(!isnull(stay_zoomed_while_moving))
		src.stay_zoomed_while_moving = stay_zoomed_while_moving
	if(!isnull(zoom_out_radius))
		src.zoom_out_radius = zoom_out_radius
	if(!isnull(zoom_out_offset))
		src.zoom_out_offset = zoom_out_offset

/datum/component/zoom/proc/toggle_zoom(mob/living/user)
	if(!current_mob_zoomed)
		do_zoom(user)
	else
		do_unzoom(current_mob_zoomed)

/datum/component/zoom/proc/do_zoom(mob/living/user, zoom_radius = zoom_out_radius, zoom_offset = zoom_out_offset)
	var/perception_mod = user.get_ability_modifier(ABILITY_PER)
	current_mob_zoomed = user
	user.client.view_size.zoomOut(zoom_radius + perception_mod / 2, zoom_offset + perception_mod, user.dir)

/datum/component/zoom/proc/do_unzoom(mob/living/user)
	current_mob_zoomed = null
	user.client.view_size.zoomIn()



// subtype for standalone items that can zoom in on their own. like binoculars and detached scopes. you probably shouldn't call these procs manually.

/datum/component/zoom/standalone
	var/require_two_handed = FALSE /// Does this item need to be held in both hands to zoom? HEY IF THIS IS TRUE YOU BETTER ADD /datum/component/two_handed FIRST!!
	var/zoomed_item_state /// Optional item_state to be used while zoomed in

	var/datum/component/two_handed/two_handed_component /// The /datum/component/two_handed being used, if any
	var/obj/item/parent_item /// The parent, typecast to item for changing item_state

/datum/component/zoom/standalone/Initialize(stay_zoomed_while_moving, zoom_out_radius, zoom_out_offset, require_two_handed, zoomed_item_state)
	. = ..()

	src.two_handed_component = parent.GetComponent(/datum/component/two_handed)
	if(require_two_handed && !src.two_handed_component)
		return COMPONENT_INCOMPATIBLE

	src.require_two_handed = require_two_handed
	src.parent_item = parent

/datum/component/zoom/standalone/InheritComponent(datum/component/new_component, original_component, stay_zoomed_while_moving, zoom_out_radius, zoom_out_offset, require_two_handed, zoomed_item_state)
	. = ..()

	if(!isnull(require_two_handed))
		src.require_two_handed = require_two_handed
	if(!isnull(zoomed_item_state))
		src.zoomed_item_state = zoomed_item_state

/datum/component/zoom/standalone/RegisterWithParent()
	if(require_two_handed)
		RegisterSignal(parent, COMSIG_TWOHANDED_WIELD, PROC_REF(on_wield))
		RegisterSignal(parent, COMSIG_TWOHANDED_UNWIELD, PROC_REF(on_unwield))
	else
		RegisterSignal(parent, COMSIG_ITEM_ATTACK_SELF, PROC_REF(on_attack_self))
		RegisterSignal(parent, COMSIG_ITEM_DROPPED, PROC_REF(on_drop))

/datum/component/zoom/standalone/UnregisterFromParent()
	UnregisterSignal(parent, list(COMSIG_TWOHANDED_WIELD, COMSIG_TWOHANDED_UNWIELD, COMSIG_ITEM_ATTACK_SELF, COMSIG_ITEM_DROPPED, COMSIG_MOB_SWAP_HANDS, COMSIG_MOVABLE_MOVED, COMSIG_ATOM_DIR_CHANGE))

// procs related to two handed items. these won't call if the item ISN'T meant to be wielded with both hands.

/datum/component/zoom/standalone/proc/on_wield(datum/source, mob/user)
	SIGNAL_HANDLER

	if(!current_mob_zoomed)
		do_zoom(user)

/datum/component/zoom/standalone/proc/on_unwield(datum/source, mob/user)
	SIGNAL_HANDLER

	if(current_mob_zoomed)
		do_unzoom(current_mob_zoomed)

// procs related to one handed items. these won't call if the item IS meant to be wielded with both hands.

/datum/component/zoom/standalone/proc/on_attack_self(datum/source, mob/user)
	SIGNAL_HANDLER

	if(!current_mob_zoomed)
		do_zoom(user)
	else
		do_unzoom(current_mob_zoomed)

/datum/component/zoom/standalone/proc/on_drop(datum/source, mob/user)
	SIGNAL_HANDLER

	if(current_mob_zoomed)
		do_unzoom(current_mob_zoomed)

/datum/component/zoom/standalone/proc/on_swap_hands()
	SIGNAL_HANDLER

	if(current_mob_zoomed)
		do_unzoom(current_mob_zoomed)

// procs related to moving or turning while zoomed. these will call only when zoomed.

/datum/component/zoom/standalone/proc/on_move(atom/movable/mover, dir)
	SIGNAL_HANDLER

	if(current_mob_zoomed)
		do_unzoom(current_mob_zoomed)

/datum/component/zoom/standalone/proc/on_dir_change(atom/thing, old_dir, new_dir)
	SIGNAL_HANDLER

	if(isliving(thing))
		var/mob/living/lad = thing
		var/perception_mod = lad.get_ability_modifier(ABILITY_PER)
		lad.regenerate_icons()
		lad.client.view_size.zoomOut(zoom_out_radius + perception_mod / 2, zoom_out_offset + perception_mod, new_dir)

/datum/component/zoom/standalone/do_zoom(mob/user)
	if(!stay_zoomed_while_moving)
		RegisterSignal(user, COMSIG_MOVABLE_MOVED, PROC_REF(on_move))

	if(!require_two_handed)
		RegisterSignal(user, COMSIG_MOB_SWAP_HANDS, PROC_REF(on_swap_hands))

	RegisterSignal(user, COMSIG_ATOM_DIR_CHANGE, PROC_REF(on_dir_change))

	if(zoomed_item_state)
		parent_item.item_state = zoomed_item_state
		user.regenerate_icons()

	user.visible_message(span_notice("[user] holds [parent] up to [user.p_their()] [require_two_handed ? "eyes" : "eye"]."), span_notice("You hold [parent] up to your [require_two_handed ? "eyes" : "eye"]."))

	. = ..()

/datum/component/zoom/standalone/do_unzoom(mob/living/user)
	if(current_mob_zoomed)
		UnregisterSignal(user, list(COMSIG_MOVABLE_MOVED, COMSIG_ATOM_DIR_CHANGE, COMSIG_MOB_SWAP_HANDS))

	if(require_two_handed)
		if(HAS_TRAIT(parent, TRAIT_WIELDED))
			two_handed_component.unwield(user, FALSE)

	if(zoomed_item_state)
		parent_item.item_state = initial(parent_item.item_state)
		user.regenerate_icons()

	user.visible_message(span_notice("[user] lowers [parent]."), span_notice("You lower [parent]."))

	. = ..()
