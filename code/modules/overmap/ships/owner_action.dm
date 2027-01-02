/datum/action/ship_owner
	name = "Manage ship"
	desc = "Manage OOC ship settings and applications."
	background_icon_state = ACTION_BUTTON_DEFAULT_BACKGROUND
	button_icon_state = "ship_owner_0"

	/// We don't use the "target" var on /datum/action, since that's meant for atoms, not arbitrary datums.
	var/datum/overmap/ship/controlled/parent_ship
	var/blinking = FALSE
	/// Coefficient of the job slot change cooldown. Used so that the admin ship owner panel doesn't get cooldowns.
	var/cooldown_coeff = 1

/datum/action/ship_owner/New(...)
	. = ..()
	check_blinking()

// called in /datum/action/New(). the base implementation thinks it's dealing with an obj, but fuck that
/datum/action/ship_owner/link_to(datum/overmap/ship/controlled/_target)
	if(!istype(_target, /datum/overmap/ship/controlled))
		CRASH("Ship owner action [REF(src)] given invalid target [_target.type] [_target] ([REF(_target)])!")
	parent_ship = _target

/datum/action/ship_owner/Destroy()
	SStgui.close_uis(src)
	if(parent_ship.owner_act == src)
		parent_ship.owner_act = null
	parent_ship = null
	. = ..()

/datum/action/ship_owner/Trigger(trigger_flags)
	. = ..()
	if(!.)
		return FALSE
	ui_interact(owner)

/datum/action/ship_owner/proc/check_blinking()
	var/should_blink = parent_ship.memo == null || (length(parent_ship.memo) <= 0)
	if(!should_blink)
		for(var/a_key in parent_ship.applications)
			var/datum/ship_application/app = parent_ship.applications[a_key]
			if(app.status == SHIP_APPLICATION_PENDING)
				should_blink = TRUE
				break
	set_blinking(should_blink)

/datum/action/ship_owner/proc/set_blinking(_blinking)
	if(blinking == _blinking)
		return
	blinking = _blinking
	switch(blinking)
		if(TRUE)
			background_icon_state = "bg_blink"
			button_icon_state = "ship_owner_1"
		if(FALSE)
			background_icon_state = ACTION_BUTTON_DEFAULT_BACKGROUND
			button_icon_state = "ship_owner_0"
	UpdateButtons()

/datum/action/ship_owner/ui_state(mob/user)
	return GLOB.always_state

/datum/action/ship_owner/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "ShipOwner", name)
		ui.open()

/datum/action/ship_owner/proc/allow_job_slot_increase(datum/job/job_target)
	var/default_slots = parent_ship.source_template.job_slots[job_target]
	var/current_slots = parent_ship.job_slots[job_target]

	var/used_slots = 0
	var/job_holders = parent_ship.job_holder_refs[job_target]

	for(var/datum/weakref/job_holder_ref as anything in job_holders)
		var/mob/living/job_holder = job_holder_ref.resolve()
		if(isnull(job_holder))
			continue

		if(job_holder.client)
			used_slots += 1
			continue

		var/mob/dead/observer/job_holder_ghost
		for(var/mob/dead/observer/ghost in GLOB.dead_mob_list)
			if(ghost.mind == job_holder.mind)
				job_holder_ghost = ghost
				break
		if(!isnull(job_holder_ghost))
			used_slots += 1
			continue

	var/actual_slots = current_slots + used_slots
	return actual_slots < default_slots

/datum/action/ship_owner/ui_data(mob/user)
	. = list()
	.["memo"] = parent_ship.memo
	// .["noMemo"] = parent_ship.memo == null || (length(parent_ship.memo) <= 0)
	.["pending"] = FALSE
	.["joinMode"] = parent_ship.join_mode
	.["cooldown"] = COOLDOWN_TIMELEFT(parent_ship, job_slot_adjustment_cooldown)
	.["isAdmin"] = !!user.client?.holder
	.["crew_share"] = parent_ship.crew_share
	.["applications"] = list()
	for(var/a_key as anything in parent_ship.applications)
		var/datum/ship_application/app = parent_ship.applications[a_key]
		// don't show unfinished applications
		if(app.status == SHIP_APPLICATION_UNFINISHED || app.status == SHIP_APPLICATION_CANCELLED)
			continue
		if(app.status == SHIP_APPLICATION_PENDING)
			.["pending"] = TRUE
		.["applications"] += list(list(
			// we could send along the key to identify, but we don't want to expose that to the owner if show_key is false
			ref = REF(app),
			key = (app.show_key ? app.app_key : "<Empty>"),
			name = app.app_name,
			job = app.app_job,
			text = app.app_msg,
			status = app.status
		))
	var/list/job_increase_allowed = list()
	for(var/datum/job/job as anything in parent_ship.job_slots)
		job_increase_allowed[job.name] = allow_job_slot_increase(job)
	.["jobIncreaseAllowed"] = job_increase_allowed

/datum/action/ship_owner/ui_static_data(mob/user)
	. = list()
	.["crew"] = list()
	for(var/datum/mind/crew_mind as anything in parent_ship.owner_candidates)
		var/list/mind_info = parent_ship.owner_candidates[crew_mind]
		// not sure i want to be exposing the refs directly but.
		.["crew"] += list(list(
			name = mind_info["name"],
			ref = REF(crew_mind),
			allowed = mind_info["eligible"]
			// successor =
		))

	.["jobs"] = list()
	for(var/datum/job/J as anything in parent_ship.job_slots)
		if(J.officer)
			continue
		.["jobs"] += list(list(
			name = J.name,
			slots = parent_ship.job_slots[J],
			ref = REF(J),
			def = parent_ship.source_template.job_slots[J],
			max = min(parent_ship.source_template.job_slots[J] * 2, parent_ship.source_template.job_slots[J] + 3)
		))

/datum/action/ship_owner/ui_act(action, list/params)
	. = ..()
	if(.)
		return

	var/mob/user = usr
	// admins get to use the panel even if they're not the owner
	if(!user.client?.holder && user != parent_ship.owner_mob)
		return TRUE

	switch(action)
		if("cycleJoin")
			switch(parent_ship.join_mode)
				if(SHIP_JOIN_MODE_OPEN)
					parent_ship.join_mode = SHIP_JOIN_MODE_APPLY
				if(SHIP_JOIN_MODE_APPLY)
					parent_ship.join_mode = SHIP_JOIN_MODE_CLOSED
				if(SHIP_JOIN_MODE_CLOSED)
					parent_ship.join_mode = SHIP_JOIN_MODE_OPEN
			GLOB.ship_select_tgui?.update_static_data_for_all_viewers()
			return TRUE

		if("memo")
			var/memo_result = sanitize_simple(stripped_multiline_input(
				user, "Enter a message for prospective players joining your ship. This information could include your goals for the outing, or details about the way your ship may play.",
				"Ship Memo", html_decode(parent_ship.memo)
			), repl_chars = list("\n" = " ", "\t" = " "))
			// stripped_multiline_input returns an empty string if people press Cancel, but
			// we don't want to delete the current memo if people press Cancel unwittingly.
			if(memo_result && length(memo_result))
				parent_ship.memo = memo_result
				check_blinking()
			GLOB.ship_select_tgui?.update_static_data_for_all_viewers()
			return TRUE

		if("adjustshare")
			var/value = params["adjust"]
			if(value)
				parent_ship.crew_share = round(value) / 100
			return TRUE


		if("setApplication")
			var/datum/ship_application/target_app = locate(params["ref"])
			// if the app isn't found, or it's not in the parent ship's application list
			if(!target_app || target_app != parent_ship.applications[ckey(target_app.app_key)])
				return TRUE
			switch(params["newStatus"])
				if("yes")
					target_app.application_status_change(SHIP_APPLICATION_ACCEPTED)
				if("no")
					target_app.application_status_change(SHIP_APPLICATION_DENIED)
			check_blinking()
			return TRUE

		if("removeApplication")
			var/datum/ship_application/target_app = locate(params["ref"])
			// if the app isn't found, or it's not in the parent ship's application list
			if(!target_app || target_app != parent_ship.applications[ckey(target_app.app_key)])
				return TRUE
			qdel(target_app)
			return TRUE

		if("toggleCandidate")
			var/datum/mind/target_mind = locate(params["ref"]) in parent_ship.owner_candidates
			if(!target_mind)
				return TRUE
			// swaps their eligibility
			parent_ship.owner_candidates[target_mind]["eligible"] = !parent_ship.owner_candidates[target_mind]["eligible"]
			update_static_data(user)
			return TRUE

		if("transferOwner")
			var/datum/mind/target_mind = locate(params["ref"]) in parent_ship.owner_candidates
			if(!target_mind)
				return TRUE
			var/mob/new_owner = parent_ship.get_mob_if_valid_owner(target_mind)
			if(!new_owner)
				to_chat(user, span_notice("Selected candidate is currently ineligible for ownership."), MESSAGE_TYPE_INFO)
				return TRUE
			else if(!user.client?.holder && new_owner == user) // admins get an exception, in case they want to reclaim ownership
				to_chat(user, span_notice("You can't transfer ownership to yourself!"), MESSAGE_TYPE_INFO)
				return TRUE

			parent_ship.set_owner_mob(new_owner)
			if(!QDELETED(src))
				update_static_data(usr) // so that admins see the update
			return TRUE

		if("adjustJobSlot")
			// ensures that the job they're modifying is one they should be able to
			var/datum/job/target_job = locate(params["toAdjust"]) in parent_ship.job_slots
			if(!target_job || target_job.officer || !COOLDOWN_FINISHED(parent_ship, job_slot_adjustment_cooldown))
				return TRUE

			var/change_amount = params["delta"]
			if(change_amount > 0 && !allow_job_slot_increase(target_job))
				if(!user.client.holder)
					to_chat(user, span_warning("You cannot increase the number of slots for this job."))
					return TRUE
				message_admins("[key_name_admin(user)] has increased the number of slots for [target_job.name] on [parent_ship.name] by [change_amount].")

			var/new_amount = parent_ship.job_slots[target_job] + change_amount
			var/job_default_slots = parent_ship.source_template.job_slots[target_job]
			var/job_max_slots = min(job_default_slots * 2, job_default_slots + 3)
			if(new_amount < 0 || new_amount > job_max_slots)
				return TRUE

			COOLDOWN_START(parent_ship, job_slot_adjustment_cooldown, (5 SECONDS) * cooldown_coeff)
			parent_ship.job_slots[target_job] = new_amount
			GLOB.ship_select_tgui?.update_static_data_for_all_viewers()
			return TRUE

		if("sendMessage")
			var/datum/ship_application/target_app = locate(params["ref"])
			// if the app isn't found, or it's not in the parent ship's application list
			if(!target_app || target_app != parent_ship.applications[ckey(target_app.app_key)])
				return TRUE
			send_application_message(user, target_app)
			return TRUE

/datum/action/ship_owner/Topic(href, href_list)
	. = ..()
	if(href_list["sendMessage"])
		if(usr != parent_ship.owner_mob)
			return
		var/datum/ship_application/target_app = locate(href_list["ref"])
		if(!istype(target_app, /datum/ship_application))
			return
		send_application_message(usr, target_app)
	else if(href_list["response"])
		var/datum/ship_application/target_app = locate(href_list["ref"])
		if(!istype(target_app, /datum/ship_application))
			return
		respond_to_ship(target_app)

/datum/action/ship_owner/proc/send_application_message(mob/sender, datum/ship_application/target_app)
	if(usr.client.prefs.muted & MUTE_SHIPAPP)
		to_chat(sender, span_danger("You cannot send ship application messages (muted)."), MESSAGE_TYPE_INFO)
		return
	// to prevent being able to use the message button
	if(!target_app || target_app.status != SHIP_APPLICATION_PENDING)
		to_chat(sender, span_warning("Application no longer valid."), MESSAGE_TYPE_INFO)
		return
	// if the app isn't found, or it's not in the parent ship's application list
	if(!target_app.app_mob || !target_app.app_key || target_app != LAZYACCESS(parent_ship.applications, ckey(target_app.app_key)))
		to_chat(sender, span_warning("Application no longer valid."), MESSAGE_TYPE_INFO)
		return TRUE
	var/message = tgui_input_text(sender, "Enter a message for the applicant to receive", "Ship Application Message", , 1024, FALSE, TRUE)
	if(message && length(message) && target_app.status == SHIP_APPLICATION_PENDING)
		to_chat(sender, span_notice("Message sent."), MESSAGE_TYPE_INFO)
		SEND_SOUND(target_app.app_mob, sound('sound/misc/mail.ogg', volume=50))
		message_admins("APP MESSAGE: [ADMIN_LOOKUPFLW(usr)] sent application message: (\"[message]\") to: ([ADMIN_LOOKUP(target_app.app_mob)] : [parent_ship.name]).")
		usr.log_talk(message, LOG_LOOC, tag="ship application message: [parent_ship.owner_mob] to [target_app.app_mob]")
		to_chat(target_app.app_mob,
			"<span class='looc'>You have received a message to your application from ([parent_ship.name]): [message]\n" + "<a href='byond://?src=[REF(src)];response=1;ref=[REF(target_app)]'>(RESPOND)</a></span>", MESSAGE_TYPE_INFO)

/datum/action/ship_owner/proc/respond_to_ship(datum/ship_application/target_app)
	if(usr.client.prefs.muted & MUTE_SHIPAPP)
		to_chat(usr, span_danger("You cannot send ship application responses (muted)."), MESSAGE_TYPE_INFO)
		return
	// to prevent being able to use the message button
	if(!target_app || target_app.status != SHIP_APPLICATION_PENDING)
		to_chat(usr, span_warning("Application no longer valid."), MESSAGE_TYPE_INFO)
		return
	// if the app isn't found, or it's not in the parent ship's application list
	if(!target_app || !target_app.app_key || target_app != LAZYACCESS(parent_ship.applications, ckey(target_app.app_key)))
		to_chat(usr, span_warning("Application no longer valid."), MESSAGE_TYPE_INFO)
		return TRUE
	var/message = tgui_input_text(target_app.app_mob, "Enter a message to respond with", "Application Response", , 1024, FALSE, TRUE)
	if(message && length(message) && target_app.status == SHIP_APPLICATION_PENDING)
		to_chat(target_app.app_mob, span_notice("Message sent."), MESSAGE_TYPE_INFO)
		SEND_SOUND(parent_ship.owner_mob, sound('sound/misc/mail.ogg', volume=50))
		message_admins("APP RESPONSE: [ADMIN_LOOKUP(usr)] sent application response: (\"[message]\") to: ([ADMIN_LOOKUPFLW(parent_ship.owner_mob)] : [parent_ship.name]).")
		usr.log_talk(message, LOG_LOOC, tag="ship application response: [target_app.app_mob] to [parent_ship.owner_mob]")
		to_chat(parent_ship.owner_mob, "<span class='looc'>You have received a message from applicant ([target_app.app_name]: [target_app.app_job]): [message]\n" + "<a href='byond://?src=[REF(src)];sendMessage=1;ref=[REF(target_app)]'>(RESPOND)</a></span>", MESSAGE_TYPE_INFO)
	return TRUE
// Admin-only ship owner action.

/datum/action/ship_owner/admin
	name = "Manage ship (ADMIN)"
	desc = "Please don't fuck things up."

	cooldown_coeff = 0

/datum/action/ship_owner/admin/ui_state(mob/user)
	return GLOB.admin_debug_state

/datum/action/ship_owner/admin/ui_close(mob/user)
	qdel(src)
