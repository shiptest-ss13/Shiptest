SUBSYSTEM_DEF(mobs)
	name = "Mobs"
	priority = FIRE_PRIORITY_MOBS
	flags = SS_KEEP_TIMING | SS_NO_INIT
	runlevels = RUNLEVEL_GAME | RUNLEVEL_POSTGAME
	wait = 2 SECONDS

	var/list/currentrun = list()

	/// List of player mobs by their stringified virtual z-level
	var/static/list/list/players_by_virtual_z = list()

	/// List of all dead player mobs by virtual z-level
	var/static/list/list/dead_players_by_virtual_z = list()

	var/static/list/cubemonkeys = list()
	var/static/list/cheeserats = list()

/datum/controller/subsystem/mobs/stat_entry(msg)
	msg = "P:[length(GLOB.mob_living_list)]"
	return ..()

/datum/controller/subsystem/mobs/get_metrics()
	. = ..()
	var/list/cust = list()
	cust["processing"] = length(GLOB.mob_living_list)
	.["custom"] = cust

/datum/controller/subsystem/mobs/fire(resumed = FALSE)
	if (!resumed)
		src.currentrun = GLOB.mob_living_list.Copy()

	//cache for sanic speed (lists are references anyways)
	var/list/currentrun = src.currentrun
	var/times_fired = src.times_fired
	var/seconds_per_tick = wait / (1 SECONDS)
	while(currentrun.len)
		var/mob/living/living_mob = currentrun[currentrun.len]
		currentrun.len--
		if(living_mob)
			if(!living_mob.client && !living_mob.mind) //dont throttle player bodies
				if(!length(LAZYACCESS(players_by_virtual_z, "[living_mob.virtual_z()]")))
					continue // no one in the z level, dont bother
				var/life_interval = 0
				if(living_mob.stat == DEAD && iscarbon(living_mob) && !living_mob.on_fire)
					life_interval = CORPSE_LIFE_INTERVAL
				else if(living_mob.life_can_slow_down())
					life_interval = DORMANT_LIFE_INTERVAL
				if(life_interval)
					var/since_last_life = world.time - living_mob.last_life_time
					if(since_last_life < life_interval)
						continue
					living_mob.last_life_time = world.time
					living_mob.Life(min(since_last_life, life_interval * 2) / (1 SECONDS), times_fired)
					if (MC_TICK_CHECK)
						return
					continue
			living_mob.last_life_time = world.time
			living_mob.Life(seconds_per_tick, times_fired)
		else
			GLOB.mob_living_list.Remove(living_mob)
			stack_trace("[living_mob] no longer exists in mob_living_list")
		if (MC_TICK_CHECK)
			return
