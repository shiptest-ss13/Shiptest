#define TANK_DISPENSER_CAPACITY 10

/obj/structure/tank_dispenser
	name = "tank dispenser"
	desc = "A simple yet bulky storage device for gas tanks. Holds up to 10 oxygen tanks and 10 plasma tanks."
	icon = 'icons/obj/objects.dmi'
	icon_state = "dispenser"
	density = TRUE
	anchored = TRUE
	max_integrity = 300
	var/oxygentanks = TANK_DISPENSER_CAPACITY
	var/plasmatanks = TANK_DISPENSER_CAPACITY

/obj/structure/tank_dispenser/oxygen
	plasmatanks = 0

/obj/structure/tank_dispenser/plasma
	oxygentanks = 0

/obj/structure/tank_dispenser/Initialize()
	. = ..()
	for(var/i in 1 to oxygentanks)
		new /obj/item/tank/internals/oxygen(src)
	for(var/i in 1 to plasmatanks)
		new /obj/item/tank/internals/plasma(src)
	update_appearance()

/obj/structure/tank_dispenser/examine(mob/examiner)
	. = ..()
	. += span_notice("It is currently holding <b>[oxygentanks]</b> oxygen tanks and <b>[plasmatanks]</b> plasma tanks.")
	. += span_notice("You could <b>left click</b> to take an oxygen tank and <b>right click</b> to take a plasma tank.")

/obj/structure/tank_dispenser/update_overlays()
	. = ..()
	switch(oxygentanks)
		if(1 to 4)
			. += "oxygen-[oxygentanks]"
		if(5 to TANK_DISPENSER_CAPACITY)
			. += "oxygen-5"
	switch(plasmatanks)
		if(1 to 4)
			. += "plasma-[plasmatanks]"
		if(5 to TANK_DISPENSER_CAPACITY)
			. += "plasma-5"

/obj/structure/tank_dispenser/attackby(obj/item/I, mob/user, params)
	var/full
	if(istype(I, /obj/item/tank/internals/plasma))
		if(plasmatanks < TANK_DISPENSER_CAPACITY)
			plasmatanks++
		else
			full = TRUE
	else if(istype(I, /obj/item/tank/internals/oxygen))
		if(oxygentanks < TANK_DISPENSER_CAPACITY)
			oxygentanks++
		else
			full = TRUE
	else if(I.tool_behaviour == TOOL_WRENCH)
		default_unfasten_wrench(user, I, time = 20)
		return
	else if(user.a_intent != INTENT_HARM)
		to_chat(user, span_notice("[I] does not fit into [src]."))
		return
	else
		return ..()
	if(full)
		to_chat(user, span_notice("[src] can't hold any more of [I]."))
		return

	if(!user.transferItemToLoc(I, src))
		return
	to_chat(user, span_notice("You put [I] in [src]."))
	update_appearance()

/obj/structure/tank_dispenser/attack_hand(mob/user)
	. = ..()
	if (!oxygentanks)
		balloon_alert(user, "no oxygen tanks left!")
		return
	var/obj/item/tank/internals/oxygen/tank = locate() in src
	if(tank && Adjacent(usr))
		to_chat(user, span_notice("You take [tank] from [src]."))
		usr.put_in_hands(tank)
		oxygentanks--
		playsound(src, 'sound/machines/machine_vend.ogg', 50, TRUE)
	. = TRUE
	update_appearance()

/obj/structure/tank_dispenser/attack_hand_secondary(mob/user, list/modifiers)
	. = ..()
	if (!plasmatanks)
		balloon_alert(user, "no plasma tanks left!")
		return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN
	var/obj/item/tank/internals/plasma/tank = locate() in src
	if(tank && Adjacent(usr))
		to_chat(user, span_notice("You take [tank] from [src]."))
		usr.put_in_hands(tank)
		plasmatanks--
		playsound(src, 'sound/machines/machine_vend.ogg', 50, TRUE)
	. = TRUE
	update_appearance()
	return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN


/obj/structure/tank_dispenser/deconstruct(disassembled = TRUE)
	if(!(flags_1 & NODECONSTRUCT_1))
		for(var/obj/item/I in src)
			I.forceMove(loc)
		new /obj/item/stack/sheet/metal (loc, 2)
	qdel(src)

#undef TANK_DISPENSER_CAPACITY
