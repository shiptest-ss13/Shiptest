/datum/ship_select

/datum/ship_select/ui_state(mob/user)
	return GLOB.always_state

/datum/ship_select/ui_status(mob/user, datum/ui_state/state)
	return (isnewplayer(user) || isobserver(user)) ? UI_INTERACTIVE : UI_CLOSE

/// Observers still need to return to lobby to do respawn checks
/datum/ship_select/proc/get_lobby_mob(mob/dead/user)
	if(isnewplayer(user))
		return user
	return user.return_to_lobby()

/datum/ship_select/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if (!ui)
		ui = new(user, src, "ShipSelect")
		ui.open()

/datum/ship_select/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	if(!isnewplayer(usr) && !isobserver(usr))
		return
	var/mob/dead/user = usr
	// only set if they're already in the lobby, observers don't have a panel to return to
	var/mob/dead/new_player/lobby_mob = isnewplayer(user) ? user : null
	switch(action)
		if("join")
			var/datum/overmap/ship/controlled/target = locate(params["ship"]) in SSovermap.controlled_ships
			if(!target)
				to_chat(user, span_danger("Unable to locate ship. Please contact admins!"))
				lobby_mob?.new_player_panel()
				return
			if(!target.is_join_option())
				to_chat(user, span_danger("This ship is not currently accepting new players!"))
				lobby_mob?.new_player_panel()
				return

			var/datum/job/selected_job = locate(params["job"]) in target.job_slots

			var/did_application = FALSE
			if(target.join_mode == SHIP_JOIN_MODE_APPLY)
				var/datum/ship_application/current_application = target.get_application(user)
				if(isnull(current_application))
					var/datum/ship_application/app = new(user, target, selected_job)
					if(app.get_user_response())
						to_chat(user, span_notice("Ship application sent. You will be notified if the application is accepted."))
					else if(QDELETED(target))
						to_chat(user, span_warning("[target] no longer exists, application cancelled."))
					else if(!target.has_applications_open())
						to_chat(user, span_warning("[target] stopped accepting applications before submission."))
					else
						to_chat(user, span_notice("Application cancelled, or there was an error sending the application."))
					return
				switch(current_application.status)
					if(SHIP_APPLICATION_UNFINISHED)
						alert(user, "You already have an application window open for this ship!")
						return
					if(SHIP_APPLICATION_CANCELLED)
						alert(user, "Your previous application is still closing. Please try again.")
						return
					if(SHIP_APPLICATION_ACCEPTED)
						to_chat(user, span_notice("Your ship application was accepted, continuing..."))
					if(SHIP_APPLICATION_PENDING)
						alert(user, "You already have a pending application for this ship!")
						return
					if(SHIP_APPLICATION_DENIED)
						alert(user, "You can't join this ship, as a previous application was denied!")
						return
				did_application = TRUE

			if(target.join_mode == SHIP_JOIN_MODE_CLOSED || (target.join_mode == SHIP_JOIN_MODE_APPLY && !did_application))
				to_chat(user, span_warning("You cannot join this ship anymore, as its join mode has changed!"))
				return

			var/datum/faction/registered_faction = target.shuttle_port.registered_faction
			var/datum/language/official_lang = initial(registered_faction.official_language)
			if(official_lang != user.client.prefs.native_language && user.client.prefs.learned_languages[official_lang] != LANGUAGE_FLUENT && \
				tgui_alert(user, "Your character does not fully understand this faction's official language ([initial(official_lang.name)]), are you sure?", "Official language", list("Yes", "No")) != "Yes")
				return // pop-up warning for new players that forgot to set their

			ui.close()
			//boots you out if you're banned from officer roles
			if(selected_job.officer && is_banned_from(user.ckey, "Ship Command"))
				to_chat(user, span_danger("You are banned from Officer roles!"))
				lobby_mob?.new_player_panel()
				ui.close()
				return

			var/mob/dead/new_player/spawnee = get_lobby_mob(user)
			if(!spawnee)
				return
			usr = spawnee

			// Attempts the spawn itself. This checks for playtime requirements.
			if(!spawnee.AttemptLateSpawn(selected_job, target))
				to_chat(spawnee, span_danger("Unable to spawn on ship!"))
				spawnee.new_player_panel()

		if("buy")
			if(is_banned_from(user.ckey, "Ship Purchasing"))
				to_chat(user, span_danger("You are banned from purchasing ships!"))
				lobby_mob?.new_player_panel()
				ui.close()
				return

			var/datum/map_template/shuttle/template = SSmapping.ship_purchase_list[params["name"]]
			if(SSovermap.ship_spawning)
				to_chat(user, span_danger("A ship is currently spawning. Try again in a little while."))
				return
			if(!SSovermap.player_ship_spawn_allowed())
				to_chat(user, span_danger("No more ships may be spawned at this time!"))
				return
			if(!template.enabled)
				to_chat(user, span_danger("This ship is not currently available for purchase!"))
				return
			if(!template.has_ship_spawn_playtime(user.client))
				to_chat(user, span_danger("You do not have enough playtime to spawn this ship!"))
				return

			var/num_ships_with_template = 0
			for(var/datum/overmap/ship/controlled/Ship as anything in SSovermap.controlled_ships)
				if(template == Ship.source_template)
					num_ships_with_template += 1
			if(num_ships_with_template >= template.limit)
				to_chat(user, span_danger("There are already [num_ships_with_template] ships of this type; you cannot spawn more!"))
				return

			ui.close()

			var/ship_name = tgui_input_text(lobby_mob, "Give your ship a name? Leave blank for a random name.", "Name your vessel", null, 32, FALSE)
			if(isnull(ship_name))
				return

			var/ship_loc
			var/datum/overmap_star_system/selected_system //the star system we want to spawn in

			var/list/valid_spawns = SSovermap.get_spawn_outposts()

			if(valid_spawns > 1)
				var/datum/overmap/outpost/temp_loc = input(user, "Select outpost to spawn at") as null|anything in valid_spawns
				if(!temp_loc)
					return
				selected_system = temp_loc.current_overmap
				ship_loc = temp_loc

			else
				ship_loc = SSovermap.outposts[1]
				selected_system = SSovermap.tracked_star_systems[1]

			if(!selected_system)
				CRASH("Ship attemped to be bought at spawn menu, but spawning outpost was not selected! This is bad!") //if selected_system didnt get selected, we nope out, this is very bad

			var/mob/dead/new_player/spawnee = get_lobby_mob(user)
			if(!spawnee)
				return
			usr = spawnee

			to_chat(spawnee, "<span class='danger'>Your [template.name] is being prepared. Please be patient!</span>")
			var/datum/overmap/ship/controlled/target = SSovermap.spawn_ship_at_start(template, ship_loc, selected_system, ship_name, TRUE)

			if(!target?.shuttle_port)
				to_chat(spawnee, span_danger("There was an error loading the ship. Please contact admins!"))
				spawnee.new_player_panel()
				return
			SSblackbox.record_feedback("tally", "ship_purchased", 1, template.name)
			SSblackbox.record_feedback("tally", "faction_ship_purchased", 1, template.faction.name)
			// Try to spawn as the first listed job in the job slots (usually captain)
			// Playtime checks are overridden, to ensure the player gets to join the ship they spawned.
			if(!spawnee.AttemptLateSpawn(target.job_slots[1], target, FALSE))
				to_chat(spawnee, span_danger("Ship spawned, but you were unable to be spawned. You can likely try to spawn in the ship through joining normally, but if not, please contact an admin."))
				spawnee.new_player_panel()

/datum/ship_select/ui_data(mob/user)
	. = list()
	.["shipSpawning"] = SSovermap.ship_spawning

/datum/ship_select/ui_static_data(mob/user)
	// tracks the number of existing ships of each template type so that their unavailability for purchase can be communicated to the user
	var/list/template_num_lookup = list()

	. = list()
	.["ships"] = list()
	.["shipSpawnAllowed"] = SSovermap.player_ship_spawn_allowed()
	.["purchaseBanned"] = is_banned_from(user.ckey, "Ship Purchasing")
	.["officerBanned"] = is_banned_from(user.ckey, "Ship Command")
	// if the player has a client which is not eligible for playtime restriction (for admin + player DB flag playtime exemption), they "auto meet" playtime requirements
	.["autoMeet"] = user.client && !user.client.is_playtime_restriction_eligible()
	.["playMin"] = user.client ? user.client.get_exp_living(TRUE) : 0

	for(var/datum/overmap/ship/controlled/listed_ship as anything in SSovermap.controlled_ships)
		if(listed_ship.source_template)
			if(!template_num_lookup[listed_ship.source_template])
				template_num_lookup[listed_ship.source_template] = 1
			else
				template_num_lookup[listed_ship.source_template] += 1
		if(!listed_ship.is_join_option())
			continue

		var/list/ship_jobs = list()
		for(var/datum/job/job as anything in listed_ship.job_slots)
			var/slots = listed_ship.job_slots[job]
			if(slots <= 0)
				continue
			ship_jobs += list(list(
				"name" = job,
				"slots" = slots,
				"minTime" = job.officer ? listed_ship.source_template.get_req_officer_minutes() : 0,
				"officer" = job.officer,
				"ref" = REF(job),
			))

		var/list/ship_data = list(
			"name" = listed_ship.name,
			"faction" = listed_ship.source_template.faction.name,
			"factionColor" = listed_ship.source_template.faction.color,
			"class" = listed_ship.source_template.short_name,
			"desc" = listed_ship.source_template.description,
			"tags" = listed_ship.source_template.tags,
			"memo" = listed_ship.memo,
			"jobs" = ship_jobs,
			"manifest" = listed_ship.manifest,
			"joinMode" = listed_ship.join_mode,
			"ref" = REF(listed_ship)
		)

		.["ships"] += list(ship_data)

	.["templates"] = list()
	for(var/template_name as anything in SSmapping.ship_purchase_list)
		var/datum/map_template/shuttle/ship_template = SSmapping.ship_purchase_list[template_name]
		if(!ship_template.enabled)
			continue
		var/list/ship_data = list(
			"name" = ship_template.name,
			"faction" = ship_template.faction.name,
			"factionColor" = ship_template.faction.color,
			"desc" = ship_template.description,
			"tags" = ship_template.tags,
			"crewCount" = length(ship_template.job_slots),
			"limit" = ship_template.limit,
			"curNum" = template_num_lookup[ship_template] || 0,
			"minTime" = ship_template.get_req_spawn_minutes(),
		)
		.["templates"] += list(ship_data)
