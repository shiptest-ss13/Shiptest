/////////////////////////////////////////////
//// SMOKE SYSTEMS
/////////////////////////////////////////////

/obj/effect/particle_effect/smoke
	name = "smoke"
	icon = 'icons/effects/96x96.dmi'
	icon_state = "smoke"
	pixel_x = -32
	pixel_y = -32
	opacity = FALSE
	layer = FLY_LAYER
	anchored = TRUE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	animate_movement = 0
	var/amount = 4
	var/lifetime = 5
	///whether the smoke can block a view
	var/opaque = TRUE
	///Does this smoke force coughing / potential item drops?
	var/toxic = FALSE

/obj/effect/particle_effect/smoke/proc/fade_out(frames = 16)
	if(alpha == 0) //Handle already transparent case
		return
	if(frames == 0)
		frames = 1 //We will just assume that by 0 frames, the coder meant "during one frame".
	var/step = alpha / frames
	for(var/i = 0, i < frames, i++)
		alpha -= step
		if(alpha < 160)
			set_opacity(0) //if we were blocking view, we aren't now because we're fading out
		stoplag()

/obj/effect/particle_effect/smoke/Initialize()
	. = ..()
	create_reagents(500)
	START_PROCESSING(SSobj, src)

/obj/effect/particle_effect/smoke/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/effect/particle_effect/smoke/proc/kill_smoke()
	STOP_PROCESSING(SSobj, src)
	INVOKE_ASYNC(src, PROC_REF(fade_out))
	QDEL_IN(src, 10)

/obj/effect/particle_effect/smoke/process(seconds_per_tick)
	lifetime--
	if(lifetime < 1)
		kill_smoke()
		return 0
	for(var/mob/living/occupant in range(0,src))
		smoke_mob(occupant, seconds_per_tick)
	return 1

/obj/effect/particle_effect/smoke/proc/smoke_mob(mob/living/carbon/smoked, seconds_per_tick = SSOBJ_DT)
	//perform our checks
	if(!istype(smoked))
		return FALSE
	if(lifetime<1)
		return FALSE
	if(smoked.internal != null || smoked.has_smoke_protection())
		return FALSE
	if(smoked.smoke_delay)
		return FALSE
	smoked.smoke_delay++
	addtimer(CALLBACK(src, PROC_REF(remove_smoke_delay), smoked), 10)
	SEND_SIGNAL(smoked, COMSIG_CARBON_EXPOSED_TO_SMOKE, seconds_per_tick)
	//then our actions
	if(opaque)
		smoked.apply_status_effect(/datum/status_effect/concealed)
	if(toxic)
		if(SPT_PROB(20, seconds_per_tick))
			smoked.drop_all_held_items()
		smoked.adjustOxyLoss(1)
		smoked.emote(pick("cough","gasp"))
	return TRUE

/obj/effect/particle_effect/smoke/proc/remove_smoke_delay(mob/living/carbon/smoked)
	if(smoked)
		smoked.smoke_delay = 0

/obj/effect/particle_effect/smoke/proc/spread_smoke()
	var/turf/t_loc = get_turf(src)
	if(!t_loc)
		return
	var/list/newsmokes = list()
	for(var/turf/spread_turf in t_loc.get_atmos_adjacent_turfs())
		if(!can_spread_to(spread_turf))
			continue
		var/obj/effect/particle_effect/smoke/foundsmoke = locate() in spread_turf //Don't spread smoke where there's already smoke!
		if(foundsmoke)
			if(foundsmoke.alpha >= alpha)
				continue
			qdel(foundsmoke) //Unless our smoke is thicker
		for(var/mob/living/occupant in spread_turf)
			smoke_mob(occupant)
		var/obj/effect/particle_effect/smoke/new_smoke = new type(spread_turf)
		reagents.copy_to(new_smoke, reagents.total_volume)
		new_smoke.setDir(pick(GLOB.cardinals))
		new_smoke.amount = amount-1
		new_smoke.add_atom_colour(color, FIXED_COLOUR_PRIORITY)
		new_smoke.lifetime = lifetime
		new_smoke.on_spread_from(src)
		if(new_smoke.amount>0)
			if(opaque)
				new_smoke.set_opacity(TRUE)
			newsmokes.Add(new_smoke)

	//the smoke spreads rapidly but not instantly
	for(var/obj/effect/particle_effect/smoke/spreading_smoke in newsmokes)
		addtimer(CALLBACK(spreading_smoke, TYPE_PROC_REF(/obj/effect/particle_effect/smoke, spread_smoke)), 1)

/obj/effect/particle_effect/smoke/proc/can_spread_to(turf/spot)
	return TRUE

// called on newly spread smoke
/obj/effect/particle_effect/smoke/proc/on_spread_from(obj/effect/particle_effect/smoke/parent)
	return

/datum/effect_system/smoke_spread
	var/amount = 10
	effect_type = /obj/effect/particle_effect/smoke

/datum/effect_system/smoke_spread/set_up(radius = 5, loca)
	if(isturf(loca))
		location = loca
	else
		location = get_turf(loca)
	amount = radius

/datum/effect_system/smoke_spread/start()
	if(holder)
		location = get_turf(holder)
	var/obj/effect/particle_effect/smoke/new_smoke = new effect_type(location)
	new_smoke.amount = amount
	if(new_smoke.amount)
		new_smoke.spread_smoke()


/////////////////////////////////////////////
// Bad smoke
/////////////////////////////////////////////

/obj/effect/particle_effect/smoke/bad
	lifetime = 8
	toxic = TRUE

/datum/effect_system/smoke_spread/bad
	effect_type = /obj/effect/particle_effect/smoke/bad

/////////////////////////////////////////////
// Hazard smoke
/////////////////////////////////////////////

/obj/effect/particle_effect/smoke/hazard
	lifetime = 8
	toxic = TRUE

/datum/effect_system/smoke_spread/hazard
	effect_type = /obj/effect/particle_effect/smoke/hazard

/////////////////////////////////////////////
// Tactical smoke
/////////////////////////////////////////////

// differs from normal smoke in that you can see out from inside, and it doesn't choke
/obj/effect/particle_effect/smoke/tactical
	plane = TACTICAL_SMOKE_PLANE
	lifetime = 10
	opaque = FALSE
	var/thinning_lifetime = 3
	var/thinned = FALSE
	var/turf/cloud_center
	var/cloud_radius
	var/list/turf/skipped_turfs

/obj/effect/particle_effect/smoke/tactical/Initialize()
	. = ..()
	GLOB.tactical_smokes += src
	smoke_sight_changed(loc)
	START_PROCESSING(SSfastprocess, GLOB.tactical_smoke_watcher)
	var/static/list/connections = list(
		COMSIG_ATOM_ENTERED = PROC_REF(on_entered),
	)
	AddElement(/datum/element/connect_loc, connections)
	for(var/mob/living/occupant in loc)
		conceal(occupant)

/obj/effect/particle_effect/smoke/tactical/Destroy()
	GLOB.tactical_smokes -= src
	if(!thinned)
		smoke_sight_changed(get_turf(src))
	return ..()

/obj/effect/particle_effect/smoke/tactical/process(seconds_per_tick)
	. = ..()
	if(!. || thinned || lifetime > thinning_lifetime)
		return
	thinned = TRUE
	smoke_sight_changed(get_turf(src))
	animate(src, alpha = 25, time = 2 SECONDS)

/obj/effect/particle_effect/smoke/tactical/spread_smoke()
	if(!cloud_center)
		cloud_center = get_turf(src)
		cloud_radius = sqrt((2 * amount * (amount + 1) + 1) / PI)
		amount = CEILING(cloud_radius * 1.5, 1)
		skipped_turfs = list()
	return ..()

/obj/effect/particle_effect/smoke/tactical/can_spread_to(turf/spot)
	if(skipped_turfs[spot])
		return FALSE
	var/distance = sqrt((spot.x - cloud_center.x) ** 2 + (spot.y - cloud_center.y) ** 2)
	if(distance > cloud_radius)
		return FALSE
	if(distance > cloud_radius - 0.5 && !(locate(/obj/effect/particle_effect/smoke) in spot) && prob(25))
		skipped_turfs[spot] = TRUE
		return FALSE
	return TRUE

/obj/effect/particle_effect/smoke/tactical/on_spread_from(obj/effect/particle_effect/smoke/tactical/parent)
	cloud_center = parent.cloud_center
	cloud_radius = parent.cloud_radius
	skipped_turfs = parent.skipped_turfs
	lifetime = initial(lifetime) + rand(-1, 1) // so it thins out in patches

/obj/effect/particle_effect/smoke/tactical/proc/on_entered(datum/source, atom/movable/arrived)
	SIGNAL_HANDLER
	if(!isliving(arrived))
		return
	conceal(arrived)
	if(is_ai_revealed_in_dark(arrived))
		smoke_sight_changed(loc)

/obj/effect/particle_effect/smoke/tactical/proc/conceal(mob/living/occupant)
	occupant.apply_status_effect(/datum/status_effect/smoke_concealed)

/datum/effect_system/smoke_spread/tactical
	effect_type = /obj/effect/particle_effect/smoke/tactical

/////////////////////////////////////////////
// Nanofrost smoke
/////////////////////////////////////////////

/obj/effect/particle_effect/smoke/freezing
	name = "nanofrost smoke"
	color = "#B2FFFF"
	opaque = 0

/datum/effect_system/smoke_spread/freezing
	effect_type = /obj/effect/particle_effect/smoke/freezing
	var/blast = 0
	var/temperature = 2
	var/weldvents = TRUE
	var/distcheck = TRUE

/datum/effect_system/smoke_spread/freezing/proc/Chilled(atom/chilled_atom)
	if(isopenturf(chilled_atom))
		var/turf/open/chilled_turf = chilled_atom
		if(chilled_turf.air)
			var/datum/gas_mixture/turf_air = chilled_turf.air
			if(!distcheck || get_dist(chilled_turf, location) < blast) // Otherwise we'll get silliness like people using Nanofrost to kill people through walls with cold air
				turf_air.set_temperature(temperature)
			chilled_turf.air_update_turf()
			for(var/obj/effect/hotspot/fire in chilled_turf)
				qdel(fire)
			if(turf_air.get_moles(GAS_PLASMA))
				turf_air.adjust_moles(GAS_N2, turf_air.get_moles(GAS_PLASMA))
				turf_air.set_moles(GAS_PLASMA, 0)
		if (weldvents)
			for(var/obj/machinery/atmospherics/components/unary/frozen_vent in chilled_turf)
				if(!isnull(frozen_vent.welded) && !frozen_vent.welded) //must be an unwelded vent pump or vent scrubber.
					frozen_vent.welded = TRUE
					frozen_vent.update_appearance()
					frozen_vent.visible_message(span_danger("[frozen_vent] is frozen shut!"))
		for(var/mob/living/occupant in chilled_turf)
			occupant.extinguish_mob()
		for(var/obj/item/Item in chilled_turf)
			Item.extinguish()

/datum/effect_system/smoke_spread/freezing/set_up(radius = 5, loca, blast_radius = 0)
	..()
	blast = blast_radius

/datum/effect_system/smoke_spread/freezing/start()
	if(blast)
		for(var/turf/blasted_turf in RANGE_TURFS(blast, location))
			Chilled(blasted_turf)
	..()

/datum/effect_system/smoke_spread/freezing/decon
	temperature = 293.15
	distcheck = FALSE
	weldvents = FALSE

/////////////////////////////////////////////
// Chem smoke
/////////////////////////////////////////////

/obj/effect/particle_effect/smoke/chem
	lifetime = 10

/obj/effect/particle_effect/smoke/chem/thin
	alpha = 100
	opaque = FALSE
	opaque = TRUE

/obj/effect/particle_effect/smoke/chem/process(seconds_per_tick)
	if(..())
		var/turf/our_turf = get_turf(src)
		var/fraction = 1/initial(lifetime)
		for(var/atom/movable/exposed in our_turf)
			if(exposed.type == src.type)
				continue
			reagents.expose(exposed, TOUCH, fraction)

		reagents.expose(our_turf, TOUCH, fraction)
		return 1

/obj/effect/particle_effect/smoke/chem/smoke_mob(mob/living/carbon/smoked, seconds_per_tick = SSOBJ_DT)
	if(lifetime<1)
		return 0
	var/mob/living/basic/human/basic_human = smoked
	if(istype(basic_human))
		if(reagents.has_reagent(/datum/reagent/consumable/condensedcapsaicin))
			basic_human.pepper_act()
		return TRUE
	if(!istype(smoked))
		return 0
	if(smoked.internal != null || smoked.has_smoke_protection())
		return 0
	var/fraction = 1/initial(lifetime)
	reagents.expose(smoked, INHALE, fraction)
	SEND_SIGNAL(smoked, COMSIG_CARBON_EXPOSED_TO_SMOKE, seconds_per_tick)
	return TRUE

/datum/effect_system/smoke_spread/chem
	var/obj/chemholder
	/// Fixed color for this smoke regardless of reagents
	var/fixed_color
	effect_type = /obj/effect/particle_effect/smoke/chem

/datum/effect_system/smoke_spread/chem/New()
	..()
	chemholder = new /obj()
	var/datum/reagents/smoke_reagents = new/datum/reagents(500)
	chemholder.reagents = smoke_reagents
	smoke_reagents.my_atom = chemholder

/datum/effect_system/smoke_spread/chem/Destroy()
	qdel(chemholder)
	chemholder = null
	return ..()

/datum/effect_system/smoke_spread/chem/set_up(datum/reagents/carry = null, radius = 1, loca, silent = FALSE)
	if(isturf(loca))
		location = loca
	else
		location = get_turf(loca)
	amount = radius
	carry.copy_to(chemholder, carry.total_volume)

	if(!silent)
		var/contained = ""
		for(var/reagent in carry.reagent_list)
			contained += " [reagent] "
		if(contained)
			contained = "\[[contained]\]"

		var/where = "[AREACOORD(location)]"
		if(carry.my_atom.fingerprintslast)
			var/mob/last_toucher = get_mob_by_key(carry.my_atom.fingerprintslast)
			var/more = ""
			if(last_toucher)
				more = "[ADMIN_LOOKUPFLW(last_toucher)] "
			if(!istype(carry.my_atom, /obj/machinery/plumbing))
				message_admins("Smoke: ([ADMIN_VERBOSEJMP(location)])[contained]. Key: [more ? more : carry.my_atom.fingerprintslast].")
			log_game("A chemical smoke reaction has taken place in ([where])[contained]. Last touched by [carry.my_atom.fingerprintslast].")
		else
			if(!istype(carry.my_atom, /obj/machinery/plumbing))
				message_admins("Smoke: ([ADMIN_VERBOSEJMP(location)])[contained]. No associated key.")
			log_game("A chemical smoke reaction has taken place in ([where])[contained]. No associated key.")


/datum/effect_system/smoke_spread/chem/start()
	var/mixcolor = fixed_color || mix_color_from_reagents(chemholder.reagents.reagent_list)
	if(holder)
		location = get_turf(holder)
	var/obj/effect/particle_effect/smoke/chem/new_smoke = new effect_type(location)

	if(chemholder.reagents.total_volume > 1) // can't split 1 very well
		chemholder.reagents.copy_to(new_smoke, chemholder.reagents.total_volume)
	if(mixcolor)
		new_smoke.add_atom_colour(mixcolor, FIXED_COLOUR_PRIORITY) // give the smoke color, if it has any to begin with
	new_smoke.amount = amount
	if(new_smoke.amount)
		new_smoke.spread_smoke() //calling process right now so the smoke immediately attacks mobs.

/datum/effect_system/smoke_spread/chem/thin
	effect_type = /obj/effect/particle_effect/smoke/chem/thin

/////////////////////////////////////////////
// Transparent smoke
/////////////////////////////////////////////

//Same as the base type, but the smoke produced is not opaque
/datum/effect_system/smoke_spread/transparent
	effect_type = /obj/effect/particle_effect/smoke/transparent

/obj/effect/particle_effect/smoke/transparent
	opaque = FALSE

/datum/effect_system/smoke_spread/transparent/bad
	effect_type = /obj/effect/particle_effect/smoke/transparent/bad

/obj/effect/particle_effect/smoke/transparent/bad
	opaque = FALSE
	toxic = TRUE

/datum/effect_system/smoke_spread/transparent/cigarette
	effect_type = /obj/effect/particle_effect/smoke/transparent/cigarette

/obj/effect/particle_effect/smoke/transparent/cigarette
	alpha = 5

/datum/effect_system/smoke_spread/transparent/sandbag
	effect_type = /obj/effect/particle_effect/smoke/transparent/sandbag

/obj/effect/particle_effect/smoke/transparent/sandbag
	color = LIGHT_COLOR_YELLOW
	opaque = FALSE
	alpha = 30

/datum/effect_system/smoke_spread/transparent/concrete
	effect_type = /obj/effect/particle_effect/smoke/transparent/concrete

/obj/effect/particle_effect/smoke/transparent/concrete
	color = COLOR_GRAY
	opaque = FALSE
	alpha = 30

/proc/do_smoke(range=0, location=null, smoke_type=/obj/effect/particle_effect/smoke)
	var/datum/effect_system/smoke_spread/smoke = new
	smoke.effect_type = smoke_type
	smoke.set_up(range, location)
	smoke.start()
