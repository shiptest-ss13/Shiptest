#define JUMP_STATE_OFF 0
#define JUMP_STATE_CHARGING 1
#define JUMP_STATE_FIRING 2
#define JUMP_STATE_FINALIZED 3
#define JUMP_CHARGE_DELAY (7 SECONDS)
#define JUMP_CHARGEUP_TIME (20 SECONDS)

/obj/machinery/computer/helm
	name = "helm control console"
	desc = "Used to view or control the ship."
	icon_screen = "navigation"
	icon_keyboard = "tech_key"
	circuit = /obj/item/circuitboard/computer/shuttle/helm
	light_color = LIGHT_COLOR_CYAN
	clicksound = null

	/// The ship we reside on for ease of access
	var/datum/overmap/ship/controlled/current_ship
	/// All users currently using this
	var/list/concurrent_users = list()
	/// Is this console view only? I.E. cant dock/etc
	var/viewer = FALSE
	/// When are we allowed to jump
	var/jump_allowed
	/// The current state of our jump
	var/jump_state = JUMP_STATE_OFF
	/// Are we calibrating the jump?
	var/calibrating = FALSE
	/// Jump timer ID holder
	var/jump_timer
	/// Is the AI allowed to control this helm console?
	var/allow_ai_control = FALSE
	/// Store an ntnet relay for tablets on the ship
	var/obj/machinery/ntnet_relay/integrated/ntnet_relay
	/// Where are we jumping to, if null, deletes the ship
	var/datum/overmap_star_system/jump_destination
	/// If we are jumping, what cords are we jumping to?
	var/list/jump_coords

/obj/machinery/computer/helm/retro
	icon = 'icons/obj/machines/retro_computer.dmi'
	icon_state = "computer-retro"
	deconpath = /obj/structure/frame/computer/retro

/obj/machinery/computer/helm/solgov
	icon = 'icons/obj/machines/retro_computer.dmi'
	icon_state = "computer-solgov"
	deconpath = /obj/structure/frame/computer/solgov

/obj/machinery/computer/helm/Initialize(mapload, obj/item/circuitboard/C)
	. = ..()
	ntnet_relay = new(src)

/obj/machinery/computer/helm/examine(mob/user)
	. = ..()
	ui_interact(usr)

/obj/machinery/computer/helm/proc/calibrate_jump(datum/overmap_star_system/new_system, list/newpos)
	///We are already jumping, don't calibrate again!
	if(jump_state != JUMP_STATE_OFF || calibrating)
		return
	if(jump_allowed < 0)
		say("Bluespace Jump Calibration offline. Please contact your system administrator.")
		return
	if(current_ship.docked_to || current_ship.docking)
		say("Bluespace Jump Calibration detected interference in the local area.")
		return

	jump_timer = addtimer(CALLBACK(src, PROC_REF(jump_sequence), TRUE), JUMP_CHARGEUP_TIME, TIMER_STOPPABLE)
	if(new_system)
		priority_announce("Bluespace jump calibration to destination [new_system.name] initialized. Calibration completion in [JUMP_CHARGEUP_TIME/10] seconds.", sender_override="[current_ship.name] Bluespace Pylon", zlevel=virtual_z())
		jump_destination = new_system
		jump_coords = newpos
	else
		jump_destination = null
		jump_coords = null
		priority_announce("Bluespace jump calibration initialized. Exiting Frontier. Calibration completion in [JUMP_CHARGEUP_TIME/10] seconds.", sender_override="[current_ship.name] Bluespace Pylon", zlevel=virtual_z())
		message_admins("[ADMIN_LOOKUPFLW(usr)] has initiated a bluespace jump in [ADMIN_VERBOSEJMP(src)]")

	calibrating = TRUE
	return TRUE

/obj/machinery/computer/helm/Destroy()
	. = ..()
	SStgui.close_uis(src)
	QDEL_NULL(ntnet_relay)
	SSpoints_of_interest.remove_point_of_interest(src)
	if(current_ship)
		current_ship.helms -= src
		current_ship = null
	if(length(concurrent_users))
		stack_trace("Helm destroyed with [length(concurrent_users)] concurrent users still registered.")

/obj/machinery/computer/helm/proc/cancel_jump()
	if(!calibrating)
		return
	if(jump_state == JUMP_STATE_FINALIZED)
		say("Bluespace Pylon already firing. Unable to abort jump.")
		return
	say("Exiting jump sequence.")
	jump_state = JUMP_STATE_OFF
	calibrating = FALSE
	jump_destination = null
	jump_coords = null
	deltimer(jump_timer)

/obj/machinery/computer/helm/proc/jump_sequence()
	switch(jump_state)
		if(JUMP_STATE_OFF)
			jump_state = JUMP_STATE_CHARGING
		if(JUMP_STATE_CHARGING)
			jump_state = JUMP_STATE_FIRING
			say("Bluespace Jump Calibration completed. Ionizing Bluespace Pylon.")
		if(JUMP_STATE_FIRING)
			jump_state = JUMP_STATE_FINALIZED
			say("Bluespace Ionization finalized; Firing Bluespace Pylon.")
			addtimer(CALLBACK(src, PROC_REF(do_jump)), 10 SECONDS)
			return
	jump_timer = addtimer(CALLBACK(src, PROC_REF(jump_sequence), TRUE), JUMP_CHARGE_DELAY, TIMER_STOPPABLE)

/obj/machinery/computer/helm/proc/do_jump()
	if(!jump_destination)
		qdel(current_ship)
		return

	calibrating = FALSE

	if(jump_coords)
		current_ship.move_overmaps(jump_destination, jump_coords["x"], jump_coords["y"])
	else
		current_ship.move_overmaps(jump_destination)

	var/quote
	if(jump_destination.entry_quotes.len)
		quote = pick(jump_destination.entry_quotes)
	for(var/mob/looker as anything in GLOB.player_list)
		if(current_ship.shuttle_port.is_in_shuttle_bounds(looker))
			jump_announcement(jump_destination ? "Bluespace Jump Completed. Welcome to [jump_destination.name]" : "Bluespace Jump Completed", quote, current_ship.name, looker)

	jump_destination = null
	jump_state = JUMP_STATE_OFF
	jump_coords = null

/obj/machinery/computer/helm/proc/jump_announcement(message, quote, title = "Attention:", mob/living/target)
	if(!message)
		return
	target.play_screen_text("<span class='maptext' style=font-size:24pt;text-align:center valign='top'><u>[jump_destination.name] [jump_destination.faction ? "([jump_destination.faction.name]-controlled)" : ""]</u></span><br>[station_time_timestamp("hh:mm")][quote ? "<br><i>\"[quote]\"</i>" : ""]")
	to_chat(target, "[span_minorannounce("<font color = red>[title]</font color><BR>[message]")]<BR>")
	SEND_SOUND(target, sound('sound/effects/overmap/jump.ogg', volume = 50))

/obj/machinery/computer/helm/connect_to_shuttle(obj/docking_port/mobile/port, obj/docking_port/stationary/dock)
	if(!viewer)
		SSpoints_of_interest.make_point_of_interest(src)
	if(current_ship && current_ship != port.current_ship)
		current_ship.helms -= src
	current_ship = port.current_ship
	current_ship.helms |= src
	if(port.registered_faction)
		var/datum/language/official_language = port.registered_faction.official_language
		var/datum/language_holder/lang_holder = get_language_holder()
		grant_language(official_language)
		lang_holder.selected_language = official_language

/**
 * This proc manually rechecks that the helm computer is connected to a proper ship
 */
/obj/machinery/computer/helm/proc/reload_ship()
	var/obj/docking_port/mobile/port = SSshuttle.get_containing_shuttle(src)
	if(port?.current_ship)
		if(current_ship && current_ship != port.current_ship)
			current_ship.helms -= src
		current_ship = port.current_ship
		current_ship.helms |= src

/obj/machinery/computer/helm/ui_interact(mob/living/user, datum/tgui/ui)
	// Update UI
	if(!current_ship && !reload_ship())
		return

	if(isliving(user) && !viewer && check_keylock())
		return

	if(!current_ship.shipkey && istype(user) && Adjacent(user) && !viewer)
		say("Generated new shipkey, do not lose it!")
		var/key = new /obj/item/key/ship(get_turf(src), current_ship)
		user.put_in_hands(key)
		return

	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		// Open UI
		ui = new(user, src, "HelmConsole", name)
		if(!ui.open())
			return
		var/user_ref = REF(user)
		var/is_living = isliving(user)
		// Ghosts shouldn't count towards concurrent users, which produces
		// an audible terminal_on click.
		if(is_living)
			concurrent_users += user_ref
		// Turn on the console
		if(length(concurrent_users) == 1 && is_living)
			playsound(src, 'sound/machines/terminal_on.ogg', 25, FALSE)
			use_power(active_power_usage)

		// Register map objects
		if(current_ship)
			current_ship.token.cam_screen.display_to(user, ui.window)
			if(current_ship.cloaked_image)
				user.client.images += current_ship.cloaked_image
			current_ship.token.update_screen()

/obj/machinery/computer/helm/ui_data(mob/user)
	. = list()
	if(!current_ship)
		return

	var/datum/overmap_star_system/current_overmap = current_ship.current_overmap

	.["calibrating"] = calibrating
	.["canRename"] = COOLDOWN_FINISHED(current_ship, rename_cooldown)
	.["otherInfo"] = list()
	var/list/objects = current_ship.get_nearby_overmap_objects(empty_if_src_docked = FALSE)
	var/dequeue_pointer = 0
	while (dequeue_pointer++ < objects.len)
		var/datum/overmap/ship/controlled/object = objects[dequeue_pointer]
		if(!istype(object, /datum/overmap)) //Not an overmap object, ignore this
			continue

		var/available_dock = FALSE

		//Even if its full or incompatible with us, it should still show up.
		if(object in current_overmap.overmap_container[current_ship.x][current_ship.y])
			available_dock = TRUE

		//Detect any ships in this location we can dock to
		if(istype(object) && object.shuttle_port)
			for(var/obj/docking_port/stationary/docking_port as anything in object.shuttle_port.docking_points)
				if(current_ship.shuttle_port.check_dock(docking_port, silent = TRUE, intention_to_dock = FALSE))
					available_dock = TRUE
					break

		objects |= object.contents

		var/datum/overmap/dynamic/planet_object = object
		var/hidden = HAS_TRAIT(object, TRAIT_CLOAKED)
		var/list/other_data = list(
			name = object.name,
			candock = available_dock,
			object_class = object.ship_class,
			hidden = hidden,
			time_of_day = (!hidden && istype(planet_object) && planet_object.time_of_day) ? initial(planet_object.time_of_day.name) : null,
			ref = REF(object)
		)
		.["otherInfo"] += list(other_data)

	.["x"] = current_ship.x || current_ship.docked_to.x
	.["y"] = current_ship.y || current_ship.docked_to.y
	.["docking"] = current_ship.docking
	.["docked"] = current_ship.docked_to
	.["heading"] = dir2text(current_ship.get_heading()) || "None"
	.["sector"] = current_overmap.name
	.["speed"] = current_ship.get_speed()
	.["eta"] = current_ship.get_eta()
	.["estThrust"] = current_ship.est_thrust
	.["engineInfo"] = list()
	.["aiControls"] = allow_ai_control
	.["burnDirection"] = current_ship.autopilot_dest_x ? current_ship.autopilot_burn_direction : current_ship.burn_direction
	.["burnPercentage"] = current_ship.burn_percentage
	.["autopilot"] = !!current_ship.autopilot_dest_x
	.["autopilotTarget"] = current_ship.autopilot_dest_name
	.["mapSize"] = current_overmap.size
	.["cloaked"] = HAS_TRAIT_FROM(current_ship, TRAIT_CLOAKED, SHIPMODULE_CLOAKING)
	.["outposts"] = list()
	.["jump_points"] = list()
	.["jumpable"] = current_overmap.can_jump_to
	.["facts"] = current_overmap.fun_facts

	var/obj/machinery/power/cloak/cloaking_system = current_ship.ship_modules[SHIPMODULE_CLOAKING]
	if(cloaking_system)
		.["cloakChargePercent"] = 100 * cloaking_system.current_charge / max(cloaking_system.max_charge, 1)

	for(var/datum/overmap/jump_point/point as anything in current_overmap.jump_points)
		var/list/point_data
		point_data = list(
			name = point.name,
			x = point.x,
			y = point.y,
			ref = REF(point),
		)
		.["jump_points"] += list(point_data)

	for(var/datum/overmap/outpost/target_outpost as anything in current_overmap.outposts)
		var/list/outpost_data
		outpost_data = list(
			name = target_outpost.name,
			x = target_outpost.x,
			y = target_outpost.y,
			ref = REF(target_outpost),
		)
		.["outposts"] += list(outpost_data)

	for(var/datum/weakref/engine in current_ship.shuttle_port.engine_list)
		var/obj/machinery/power/shuttle/engine/real_engine = engine.resolve()
		if(!real_engine)
			current_ship.shuttle_port.engine_list -= engine
			continue
		var/list/engine_data
		if(!real_engine.thruster_active)
			engine_data = list(
				name = real_engine.name,
				fuel = 0,
				maxFuel = 100,
				enabled = real_engine.enabled,
				ref = REF(engine)
			)
		else
			engine_data = list(
				name = real_engine.name,
				fuel = real_engine.return_fuel(),
				maxFuel = real_engine.return_fuel_cap(),
				enabled = real_engine.enabled,
				ref = REF(engine)
			)
		.["engineInfo"] += list(engine_data)

/obj/machinery/computer/helm/ui_static_data(mob/user)
	. = list()
	.["isViewer"] = viewer || (!allow_ai_control && issilicon(user))
	.["mapRef"] = current_ship.token.map_name
	.["shipInfo"] = list(
		name = current_ship.real_name,
		prefixed = current_ship.name,
		class = current_ship.source_template.name,
		mass = current_ship.shuttle_port.turf_count,
		sensor_range = current_ship.sensor_range
	)
	.["hasCloaking"] = !isnull(current_ship.ship_modules[SHIPMODULE_CLOAKING])
	.["canFly"] = TRUE
	.["aiUser"] = issilicon(user)

/obj/machinery/computer/helm/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	if(viewer)
		return
	if(!current_ship)
		return
	if(check_keylock())
		return
	. = TRUE

	switch(action) // Universal topics
		if("rename_ship")
			var/new_name = params["newName"]
			if(!new_name)
				return
			new_name = trim(new_name)
			if (!length(new_name) || new_name == current_ship.real_name)
				return
			if(!reject_bad_text(new_name, MAX_CHARTER_LEN) || CHAT_FILTER_CHECK(new_name))
				say("Error: Replacement designation rejected by system.")
				return
			if(tgui_alert(usr, "Are you sure you want to rename the ship to the \"[current_ship.source_template.prefix] [new_name]\"?", "Rename Confirmation", list("Yes", "No")) != "Yes")
				return
			if(!current_ship.Rename(new_name))
				say("Error: [COOLDOWN_TIMELEFT(current_ship, rename_cooldown)/10] seconds until ship designation can be changed.")
				return
			update_static_data(usr, ui)
			return
		if("reload_ship")
			reload_ship()
			update_static_data(usr, ui)
			return
		if("reload_engines")
			current_ship.refresh_engines()
			return
		if("toggle_ai_control")
			if(issilicon(usr))
				to_chat(usr, span_warning("You are unable to toggle AI controls."))
				return
			allow_ai_control = !allow_ai_control
			say(allow_ai_control ? "AI Control has been enabled." : "AI Control is now disabled.")
			return
		if("toggle_cloak")
			var/obj/machinery/power/cloak/cloaking_system = current_ship.ship_modules[SHIPMODULE_CLOAKING]
			if(!cloaking_system)
				return
			cloaking_system.set_cloak(!cloaking_system.cloak_active)
			return TRUE
		if("act_overmap")
			var/datum/overmap/to_act = locate(params["ship_to_act"]) in current_ship.get_nearby_overmap_objects(include_docked = TRUE, empty_if_src_docked = FALSE)
			var/feedback_text = current_ship.show_interaction_menu(usr, to_act)
			if(feedback_text)
				say(feedback_text)
			return

	if(action == "bluespace_jump" && calibrating)
		cancel_jump()
		return

	if(action == "autopilot_disengage")
		current_ship.disengage_autopilot("Autopilot disengaged.")
		return

	if(jump_state != JUMP_STATE_OFF)
		say("Bluespace Jump in progress. Controls suspended.")
		return

	if(!current_ship.docked_to && !current_ship.docking)
		switch(action)
			if("quick_dock")
				var/datum/overmap/to_act = locate(params["ship_to_act"]) in current_ship.get_nearby_overmap_objects(include_docked = TRUE)
				say(current_ship.Dock(to_act))
				return
			if("toggle_engine")
				var/datum/weakref/engine = locate(params["engine"]) in current_ship.shuttle_port.engine_list
				var/obj/machinery/power/shuttle/engine/real_engine = engine.resolve()
				if(!real_engine)
					current_ship.shuttle_port.engine_list -= engine
					return
				real_engine.enabled = !real_engine.enabled
				real_engine.update_icon_state()
				current_ship.refresh_engines()
				return
			if("change_burn_percentage")
				var/new_percentage = clamp(text2num(params["percentage"]), 1, 100)
				current_ship.burn_percentage = new_percentage
				return
			if("change_heading")
				var/new_direction = text2num(params["dir"])
				if(new_direction == current_ship.burn_direction)
					current_ship.change_heading(BURN_NONE)
					return
				current_ship.change_heading(new_direction)
				return
			if("stop")
				if(current_ship.burn_direction == BURN_NONE)
					current_ship.change_heading(BURN_STOP)
					return
				current_ship.change_heading(BURN_NONE)
				return
			if("bluespace_jump")
				if(length(SSovermap.tracked_star_systems) >= 1)
					var/list/choices = LAZYCOPY(SSovermap.tracked_star_systems)
					for(var/datum/overmap_star_system/current_system as anything in choices)
						if(!current_system.can_jump_to)
							LAZYREMOVE(choices, current_system)

					LAZYADD(choices, "Out of the Frontier")
					LAZYREMOVE(choices, current_ship.current_overmap)
					var/selected_system = tgui_input_list(usr, "To which system?", "Bluespace Jump", choices)
					if(selected_system == "Out of the Frontier")
						if(tgui_alert(usr, "Do you want to bluespace jump? Your ship and everything on it will be removed from the round.", "Jump Confirmation", list("Yes", "No")) != "Yes")
							return
						calibrate_jump()
						return
					if(!selected_system)
						return
					calibrate_jump(selected_system)
					return


				else
					if(tgui_alert(usr, "Do you want to bluespace jump? Your ship and everything on it will be removed from the round.", "Jump Confirmation", list("Yes", "No")) != "Yes")
						return
					calibrate_jump()
					return
			if("dock_empty")
				current_ship.dock_in_empty_space(usr)
				return
			if("autopilot_object")
				var/datum/overmap/target = locate(params["target"]) in (current_ship.current_overmap.outposts + current_ship.current_overmap.jump_points)
				if(!target)
					return
				say(current_ship.engage_autopilot(target.x, target.y, target, target.name))
				return
			if("autopilot_coords")
				var/dest_x = text2num(params["x"])
				var/dest_y = text2num(params["y"])
				say(current_ship.engage_autopilot(dest_x, dest_y, null, "X[dest_x]/Y[dest_y]"))
				return
	else if(current_ship.docked_to)
		if(action == "undock")
			current_ship.calculate_avg_fuel()
			if(current_ship.avg_fuel_amnt < 25 && tgui_alert(usr, "Ship only has ~[round(current_ship.avg_fuel_amnt)]% fuel remaining! Are you sure you want to undock?", name, list("Yes", "No")) != "Yes")
				return
			current_ship.is_player_ship = TRUE
			current_ship.Undock()

/obj/machinery/computer/helm/ui_close(mob/user)
	var/user_ref = REF(user)
	var/is_living = isliving(user)
	// Living creature or not, we remove you anyway.
	concurrent_users -= user_ref
	// Unregister map objects
	if(current_ship && !QDELETED(current_ship))
		current_ship.token.cam_screen.hide_from(user)
		if(current_ship.burn_direction > BURN_NONE && !length(concurrent_users) && !viewer && is_living) // If accelerating with nobody else to stop it
			say("Pilot absence detected, engaging acceleration safeties.")
			current_ship.change_heading(BURN_NONE)
		if(current_ship.cloaked_image)
			user.client.images -= current_ship.cloaked_image

	// Turn off the console
	if(!length(concurrent_users) && is_living)
		playsound(src, 'sound/machines/terminal_off.ogg', 25, FALSE)
		use_power(0)

/obj/machinery/computer/helm/attackby(obj/item/key, mob/living/user, params)
	if(istype(key, /obj/item/clothing/accessory/medal/gold/captain))
		var/obj/item/clothing/accessory/medal/gold/captain/medal = key
		key = medal.shipkey

	if(!istype(key, /obj/item/key/ship))
		return ..()

	current_ship?.attempt_key_usage(user, key, src)
	return TRUE

/obj/machinery/computer/helm/emag_act(mob/user)
	. = ..()
	say("Warning, database corruption present, resetting local database state.")
	playsound(src, 'sound/effects/fuse.ogg')
	current_ship.helm_locked = FALSE

/obj/machinery/computer/helm/multitool_act(mob/living/user, obj/item/multitool/tool)
	if(!Adjacent(user))
		return

	if(istype(tool, /obj/item/multitool) && isweakref(tool.buffer))
		var/datum/weakref/buffer_ref = tool.buffer
		var/obj/machinery/power/cloak/linked_cloak = buffer_ref.resolve()
		if(istype(linked_cloak, /obj/machinery/power/cloak))
			var/obj/machinery/power/cloak/current_cloak = current_ship.ship_modules[SHIPMODULE_CLOAKING]
			if(current_cloak)
				current_cloak.unlink_from_ship()
			linked_cloak.link_to_ship(current_ship)
			balloon_alert(user, "[linked_cloak.name] linked!")
			return COMPONENT_BLOCK_TOOL_ATTACK

	to_chat(user, span_warning("You begin to manually override the local database..."))
	if(!do_after(user, 2 SECONDS, list(src)))
		return COMPONENT_BLOCK_TOOL_ATTACK

	priority_announce("Illegal access to local ship database detected.", sender_override="[src.name]", zlevel=virtual_z())
	if(!do_after(user, 10 SECONDS, list(src)))
		return COMPONENT_BLOCK_TOOL_ATTACK

	say("Warning, database corruption present, resetting local database state.")
	playsound(src, 'sound/effects/fuse.ogg')
	current_ship.helm_locked = FALSE
	return COMPONENT_BLOCK_TOOL_ATTACK

/// Checks if this helm is locked, or for the key being destroyed. Returns TRUE if locked.
/obj/machinery/computer/helm/proc/check_keylock(silent=FALSE)
	if(!current_ship.helm_locked)
		return FALSE
	if(!current_ship.shipkey)
		current_ship.helm_locked = FALSE
		return FALSE
	if(IsAdminAdvancedProcCall())
		return FALSE
	if(issilicon(usr) && allow_ai_control)
		return FALSE
	if(!silent)
		say("[src] is currently locked; please insert your key to continue.")
		playsound(src, 'sound/machines/buzz-two.ogg')
	return TRUE
//
/obj/machinery/computer/helm/viewscreen
	name = "ship viewscreen"
	icon = 'icons/obj/machines/wallconsole.dmi'
	icon_state = "wallmonitor"
	icon_screen = "wallmonitor_navigation"
	icon_keyboard = null
	layer = SIGN_LAYER
	density = FALSE
	viewer = TRUE
	unique_icon = TRUE

/obj/machinery/computer/helm/viewscreen/computer
	name = "viewscreen console"
	icon = 'icons/obj/machines/computer.dmi'
	icon_state = "oldcomp"
	icon_screen = "oldcomp_retro_rnd"
	density = TRUE

MAPPING_DIRECTIONAL_HELPERS(/obj/machinery/computer/helm/viewscreen, 17)

#undef JUMP_STATE_OFF
#undef JUMP_STATE_CHARGING
#undef JUMP_STATE_FIRING
#undef JUMP_STATE_FINALIZED
#undef JUMP_CHARGE_DELAY
#undef JUMP_CHARGEUP_TIME
