
/**********************Ore box**************************/

/obj/structure/ore_box
	icon = 'icons/obj/mining.dmi'
	icon_state = "orebox"
	name = "ore box"
	desc = "A heavy metal box, which can be filled with a lot of ores."
	density = TRUE
	pressure_resistance = 5*ONE_ATMOSPHERE

/obj/structure/ore_box/attackby(obj/item/W, mob/user, params)
	if (istype(W, /obj/item/stack/ore))
		user.transferItemToLoc(W, src)
	else if(SEND_SIGNAL(W, COMSIG_CONTAINS_STORAGE))
		SEND_SIGNAL(W, COMSIG_TRY_STORAGE_TAKE_TYPE, /obj/item/stack/ore, src)
		to_chat(user, span_notice("You empty the ore in [W] into \the [src]."))
	else
		return ..()

/obj/structure/ore_box/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/rad_insulation, 0.01) //please datum mats no more cancer

/obj/structure/ore_box/crowbar_act(mob/living/user, obj/item/I)
	if(I.use_tool(src, user, 50, volume=50))
		user.visible_message(span_notice("[user] pries \the [src] apart."),
			span_notice("You pry apart \the [src]."),
			span_hear("You hear metal creaking."))
		deconstruct(TRUE, user)
	return TRUE

/obj/structure/ore_box/examine(mob/living/user)
	. = ..()
	. += span_notice("If you have a mining satchel equipped, any ores you walk over will be automatically deposited if you are dragging this.")
	. += span_notice("You could <b>right click</b> this or <b>drag and drop</b> it onto the floor to dump its contents.")
	var/box_buf = ""
	if(in_range(user, src) || isobserver(user))
		box_buf += span_notice("A small display reveals that the box contains:\n")
		var/my_ores = list()
		for(var/obj/item/stack/ore/O in src)
			my_ores[O.type] += O.amount
		if(!length(my_ores))
			box_buf += span_notice("\tNothing.\n")

		for(var/my_type in my_ores)
			var/obj/item/stack/ore/O = my_type
			var/my_name = initial(O.name)
			box_buf += span_notice("\t[icon2html(my_type, user)] [my_name]: <b>[my_ores[my_type]]</b>\n")
	else
		box_buf += span_notice("There is a small display you could read if you were closer.")
	. += custom_boxed_message("blue_box", span_notice(box_buf))

/obj/structure/ore_box/proc/dump_box_contents(drop)
	for(var/obj/item/stack/ore/O in src)
		if(QDELETED(O))
			continue
		if(QDELETED(src))
			break
		O.forceMove(drop)
		if(TICK_CHECK)
			stoplag()
			drop = drop_location()

/obj/structure/ore_box/ui_data()
	var/contents = list()
	for(var/obj/item/stack/ore/O in src)
		contents[O.type] += O.amount

	var/data = list()
	data["materials"] = list()
	for(var/type in contents)
		var/obj/item/stack/ore/O = type
		var/name = initial(O.name)
		data["materials"] += list(list("name" = name, "amount" = contents[type], "id" = type))

	return data

/obj/structure/ore_box/attack_hand_secondary(mob/user, list/modifiers)
	. = ..()
	if(do_after(user, 1 SECONDS, src))
		dump_box_contents(drop_location())
		to_chat(usr, span_notice("You open the release hatch on the box."))
		playsound(src, 'sound/machines/crate_open.ogg', 50, FALSE)
	return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN

/obj/structure/ore_box/MouseDrop(atom/drop_atom, src_location, over_location)
	. = ..()
	var/mob/living/user = usr
	if(!isliving(user))
		return // no ghosts allowed
	if(!isturf(user.loc) || user.is_incapacitated() || user.body_position == LYING_DOWN)
		return // standing up and not incapacitated and shit
	if(get_dist(drop_atom, src) != 1 || get_dist(drop_atom, user) != 1)
		return // are we adjacent
	if(istype(drop_atom, /turf/open) && user.Adjacent(drop_atom))
		if(do_after(user, 1 SECONDS, src))
			dump_box_contents(drop_atom)
			to_chat(usr, span_notice("You open the release hatch on the box."))
			playsound(src, 'sound/machines/crate_open.ogg', 50, FALSE)
			return TRUE
		return FALSE


/obj/structure/ore_box/deconstruct(disassembled = TRUE, mob/user)
	var/obj/item/stack/sheet/metal/new_sheet = new (loc, 4)
	if(user)
		new_sheet.add_fingerprint(user)
	dump_box_contents(drop_location())
	qdel(src)
