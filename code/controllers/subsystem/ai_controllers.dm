/// The subsystem used to tick [/datum/ai_controllers] instances. Handling the re-checking of plans.
SUBSYSTEM_DEF(ai_controllers)
	name = "AI Controller Ticker"
	flags = SS_POST_FIRE_TIMING|SS_BACKGROUND
	priority = FIRE_PRIORITY_NPC
	runlevels = RUNLEVEL_GAME | RUNLEVEL_POSTGAME
	init_order = INIT_ORDER_AI_CONTROLLERS
	wait = 0.5 SECONDS //Plan every half second if required, not great not terrible.

	///List of all ai_subtree singletons, key is the typepath while assigned value is a newly created instance of the typepath. See setup_subtrees()
	var/list/ai_subtrees = list()
	///List of all ai_sensor singletons, as list(typepath = instance)
	var/list/ai_sensors = list()
	///List of all ai controllers currently running
	var/list/active_ai_controllers = list()
	///AI controllers that are asleep because nobody's around, as list("virtual z" = list(controllers))
	var/list/list/sleeping_ai_by_virtual_level = list()
	///If FALSE, AI that nobody alive can see thinks just as often as AI that someone can
	var/low_priority_enabled = TRUE
	///The active AI controllers still to plan this fire, so we can pick back up from where we had to yield
	var/list/currentrun = list()
	///Whether there's anyone alive on each virtual z-level, worked out once each fire
	var/list/watched_levels = list()
	///If TRUE, AI with no player near goes to sleep
	var/dormant_enabled = TRUE
	///A player this close wakes sleeping AI
	var/dormant_wake_range = 30
	///Awake AI with no player this close goes to sleep. Make it bigger than the wake range please
	var/dormant_sleep_range = 36
	///Anything else fighting in this range wakes sleeping AI
	var/fight_wake_range = 12
	///How often the SS looks for players or fights near sleeping AI
	var/dormant_sweep_interval = 1 SECONDS
	///How long newly woken AI gets to look around before it can be put back to sleep
	var/dormant_wake_grace = 5 SECONDS
	///How often sleeping AI looks around independent of player proximity
	var/dormant_look_interval = 10 SECONDS
	///When we next look
	var/next_dormant_sweep = 0

/datum/controller/subsystem/ai_controllers/Initialize(timeofday)
	setup_subtrees()
	return ..()

/datum/controller/subsystem/ai_controllers/proc/setup_subtrees()
	ai_subtrees = list()
	for(var/subtree_type in subtypesof(/datum/ai_planning_subtree))
		var/datum/ai_planning_subtree/subtree = new subtree_type
		ai_subtrees[subtree_type] = subtree
	ai_sensors = list()
	for(var/sensor_type in subtypesof(/datum/ai_sensor))
		ai_sensors[sensor_type] = new sensor_type

/datum/controller/subsystem/ai_controllers/fire(resumed)
	if(!resumed)
		clear_ai_tick_caches() // so they don't hold onto anything deleted since they were last asked for
		if(world.time >= next_dormant_sweep)
			update_dormant_ai()
		currentrun = active_ai_controllers.Copy()
		watched_levels = list()
	var/list/current_run = currentrun
	while(current_run.len)
		var/datum/ai_controller/ai_controller = current_run[current_run.len]
		current_run.len--
		if(MC_TICK_CHECK)
			current_run += ai_controller // not got to yet, so it's first when we pick back up
			return
		if(QDELETED(ai_controller) || ai_controller.ai_status != AI_STATUS_ON)
			continue // gone to sleep, switched off or deleted since this fire began
		var/virtual_level = "[ai_controller.pawn?.virtual_z()]"
		if(isnull(watched_levels[virtual_level]))
			watched_levels[virtual_level] = length(LAZYACCESS(SSmobs.players_by_virtual_z, virtual_level)) > 0
		ai_controller.low_priority = low_priority_enabled && !watched_levels[virtual_level]
		if(ai_controller.low_priority)
			if(world.time < ai_controller.next_low_priority_plan)
				continue
			ai_controller.next_low_priority_plan = world.time + AI_LOW_PRIORITY_INTERVAL
		if(!COOLDOWN_FINISHED(ai_controller, failed_planning_cooldown))
			continue

		if(ai_controller.able_to_plan())
			ai_controller.SelectBehaviors(wait * 0.1)
			if(!LAZYLEN(ai_controller.current_behaviors)) //Still no plan
				if(!live_explosive_on_level(ai_controller.pawn))
					COOLDOWN_START(ai_controller, failed_planning_cooldown, AI_FAILED_PLANNING_COOLDOWN)
				ai_controller.check_should_sleep() // nothing to do, so if nobody's around, sleep until someone is

/// Wakes up the AI asleep on a virtual z-level, as a player's arrived there.
/datum/controller/subsystem/ai_controllers/proc/wake_virtual_level(virtual_level)
	var/list/sleeping_here = LAZYACCESS(sleeping_ai_by_virtual_level, "[virtual_level]")
	for(var/datum/ai_controller/sleeping_controller as anything in sleeping_here?.Copy())
		sleeping_controller.wake_up()

/// Puts idle AI to sleep, and wakes them when appropriate
// actually kinda horrifying proc
/datum/controller/subsystem/ai_controllers/proc/update_dormant_ai()
	next_dormant_sweep = world.time + dormant_sweep_interval
	if(!dormant_enabled)
		return
	var/list/fighters_by_virtual_level = list()
	for(var/datum/ai_controller/awake_controller as anything in active_ai_controllers.Copy())
		if(!awake_controller.pawn)
			continue
		if(awake_controller.in_a_fight())
			LAZYADDASSOCLIST(fighters_by_virtual_level, "[awake_controller.pawn.virtual_z()]", awake_controller.pawn)
		else if(!awake_controller.current_movement_target && world.time >= awake_controller.woke_at + dormant_wake_grace)
			awake_controller.check_should_sleep()
	for(var/mob/living/simple_animal/hostile/hostile_animal in GLOB.simple_animals[AI_ON])
		if(hostile_animal.target)
			LAZYADDASSOCLIST(fighters_by_virtual_level, "[hostile_animal.virtual_z()]", hostile_animal)
	for(var/virtual_level in sleeping_ai_by_virtual_level?.Copy())
		var/list/players = LAZYACCESS(SSmobs.players_by_virtual_z, virtual_level)
		if(!length(players))
			continue
		var/list/fighters = fighters_by_virtual_level[virtual_level]
		var/list/sleeping_here = sleeping_ai_by_virtual_level[virtual_level]
		if(!length(sleeping_here))
			continue
		for(var/datum/ai_controller/sleeping_controller as anything in sleeping_here.Copy())
			if(ai_anything_near(sleeping_controller.pawn, players, dormant_wake_range) || ai_anything_near(sleeping_controller.pawn, fighters, fight_wake_range))
				sleeping_controller.wake_up()
				continue
			if(world.time < sleeping_controller.next_dormant_look)
				continue
			sleeping_controller.next_dormant_look = world.time + dormant_look_interval
			if(sleeping_controller.dormant_look())
				sleeping_controller.wake_up()

/// Check if there are any atoms in the atoms_to_check list near the center atom
/proc/ai_anything_near(atom/center, list/atoms_to_check, range)
	var/turf/center_turf = get_turf(center)
	if(!center_turf)
		return FALSE
	for(var/atom/checked_atom as anything in atoms_to_check)
		var/turf/checked_turf = get_turf(checked_atom)
		if(checked_turf && get_dist(center_turf, checked_turf) <= range)
			return TRUE
	return FALSE
