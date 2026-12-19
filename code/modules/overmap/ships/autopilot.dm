#define AUTOPILOT_MIN_CRUISE_SPEED 5
#define AUTOPILOT_FIELD_SPEED_FACTOR 0.8 // percent of safe speed it will travel should hazards
#define AUTOPILOT_CRUISE_BURN_SECONDS 2 // cruise speed is this many seconds of full thrust
#define AUTOPILOT_LOW_FUEL 10 // low fuel threshold
#define AUTOPILOT_NO_THRUST_GRACE (3 SECONDS) // engines can read 0 thrust for a burn under lag

// tile costs
#define AUTOPILOT_SOFT_HAZARD_COST 4
#define AUTOPILOT_FIELD_COST 1
#define AUTOPILOT_BLIND_GAP_COST 4
#define AUTOPILOT_TILE_BLOCKED -1 // route cost for blocked tile. DON'T CHANGE

#define AUTOPILOT_SPEED_TO_VELOCITY(speed) ((speed) / (60 SECONDS))

// convert coords to indices and back
#define AUTOPILOT_TILE_INDEX(tile_x, tile_y, map_size) (((tile_y) - 1) * (map_size) + (tile_x))
#define AUTOPILOT_INDEX_X(tile_index, map_size) (((tile_index) - 1) % (map_size) + 1)
#define AUTOPILOT_INDEX_Y(tile_index, map_size) (round(((tile_index) - 1) / (map_size)) + 1)

/datum/overmap/ship
	var/autopilot_dest_x
	var/autopilot_dest_y
	var/autopilot_dest_name
	var/datum/weakref/autopilot_target_ref
	var/list/autopilot_legs // route split into straight or diagonal legs
	var/list/autopilot_leg_start
	var/list/autopilot_known_hazards
	var/list/autopilot_visible_turfs
	var/list/autopilot_seen_tiles // memory for the current route only
	var/autopilot_burn_direction = BURN_NONE
	var/autopilot_no_thrust_since

/datum/overmap/ship/proc/engage_autopilot(dest_x, dest_y, datum/overmap/target, dest_name)
	if(docked_to || docking)
		return
	if(!isnum(dest_x) || !isnum(dest_y) || dest_x != round(dest_x) || dest_y != round(dest_y))
		return "Invalid autopilot destination."
	if(dest_x < 1 || dest_y < 1 || dest_x > current_overmap.size || dest_y > current_overmap.size)
		return "Autopilot destination out of range."
	if(dest_x == x && dest_y == y)
		return "Already at [dest_name]."
	if(get_throttle_acceleration() <= 0)
		return "Insufficient thrust, unable to engage autopilot."

	var/was_engaged = !!autopilot_dest_x
	autopilot_dest_x = dest_x
	autopilot_dest_y = dest_y
	autopilot_dest_name = dest_name
	autopilot_target_ref = target ? WEAKREF(target) : null
	autopilot_known_hazards = list()
	autopilot_seen_tiles = new /list(current_overmap.size * current_overmap.size)
	autopilot_scan_hazards()
	var/failure_message
	if(autopilot_destination_hazardous())
		failure_message = "Hazard on destination tile, unable to engage autopilot."
	else if(!autopilot_plan())
		failure_message = "Autopilot unable to plot a safe route to [dest_name]."
	if(failure_message)
		// already flying the old route, so stop rather than drift
		if(was_engaged)
			disengage_autopilot(brake = TRUE)
		else
			clear_autopilot()
		return failure_message

	burn_direction = BURN_NONE
	START_PROCESSING(SSphysics, src)
	return "Autopilot engaged. Destination: [dest_name]."

/datum/overmap/ship/proc/disengage_autopilot(message, brake = FALSE, ship_wide = FALSE)
	if(!autopilot_dest_x)
		return
	clear_autopilot()
	if(brake && !is_still() && !docked_to && !docking)
		change_heading(BURN_STOP)
	else
		change_heading(BURN_NONE)
	if(message)
		autopilot_announce(message, ship_wide)

/datum/overmap/ship/proc/clear_autopilot()
	autopilot_dest_x = null
	autopilot_dest_y = null
	autopilot_dest_name = null
	autopilot_target_ref = null
	autopilot_legs = null
	autopilot_leg_start = null
	autopilot_known_hazards = null
	autopilot_visible_turfs = null
	autopilot_seen_tiles = null
	autopilot_burn_direction = BURN_NONE
	autopilot_no_thrust_since = null

/datum/overmap/ship/proc/autopilot_announce(message, ship_wide = FALSE)
	return

// ship acceleration potential
/datum/overmap/ship/proc/get_max_acceleration()
	return acceleration_speed

/datum/overmap/ship/proc/get_throttle_acceleration()
	return get_max_acceleration() * burn_percentage / 100

// cruise velocity scales with max thrust
/datum/overmap/ship/proc/get_autopilot_cruise_velocity()
	return max(get_max_acceleration() * AUTOPILOT_CRUISE_BURN_SECONDS, AUTOPILOT_SPEED_TO_VELOCITY(AUTOPILOT_MIN_CRUISE_SPEED))

/datum/overmap/ship/move_overmaps(datum/overmap_star_system/new_system, new_x, new_y)
	disengage_autopilot("Left the star system, autopilot disengaged.")
	return ..()

/datum/overmap/ship/proc/autopilot_tick(seconds_per_tick)
	autopilot_burn_direction = BURN_NONE
	if(docked_to || docking)
		disengage_autopilot()
		return
	if(autopilot_target_ref && !autopilot_target_ref.resolve())
		disengage_autopilot("Autopilot destination lost, disengaging.", brake = TRUE, ship_wide = TRUE)
		return
	if(autopilot_scan_hazards() && !autopilot_replan())
		return
	// check on final approach in case destination safety changes
	if(max(abs(autopilot_dest_x - x), abs(autopilot_dest_y - y)) <= 1 && autopilot_destination_hazardous())
		disengage_autopilot("Hazard on destination tile, aborting.", brake = TRUE, ship_wide = TRUE)
		return
	var/acceleration = get_throttle_acceleration() / 10
	if(acceleration <= 0)
		autopilot_no_thrust_since ||= world.time
		if(world.time - autopilot_no_thrust_since >= AUTOPILOT_NO_THRUST_GRACE)
			disengage_autopilot("Insufficient thrust, autopilot disengaged.", brake = TRUE, ship_wide = TRUE)
			return
		autopilot_burn_direction = BURN_NONE
		return
	autopilot_no_thrust_since = null

	if(!length(autopilot_legs))
		if(!is_still())
			autopilot_brake(seconds_per_tick)
		else if(x == autopilot_dest_x && y == autopilot_dest_y)
			disengage_autopilot("Arrived at [autopilot_dest_name].", ship_wide = TRUE)
		else
			autopilot_replan()
		return

	var/list/leg_end = autopilot_legs[1]
	var/leg_x = leg_end[1] - x
	var/leg_y = leg_end[2] - y
	if(!leg_x && !leg_y)
		if(is_still())
			autopilot_legs.Cut(1, 2)
			autopilot_leg_start = leg_end
		else
			autopilot_brake(seconds_per_tick)
		return

	// knocked off the planned line, stop and replan
	if(!autopilot_on_leg(leg_x, leg_y, leg_end))
		if(!is_still())
			autopilot_brake(seconds_per_tick)
		else
			autopilot_replan()
		return

	var/leg_dir = autopilot_leg_dir(leg_x, leg_y)
	var/current_speed = MAGNITUDE(speed_x, speed_y)
	// moving any other way than straight along the leg, stop before turning
	if(!is_still() && (get_heading() != leg_dir || (speed_x && speed_y && abs(abs(speed_x) - abs(speed_y)) > current_speed * 0.01)))
		autopilot_brake(seconds_per_tick)
		return

	var/step_fraction = autopilot_step_fraction()
	var/distance_left = max(abs(leg_x), abs(leg_y)) - 1 + step_fraction
	// welcome back secondary school physics. adaptation of stopping distance formula d = v^2/ (2a). 0.5 is so it doesn't stall short
	var/target_speed = min(get_autopilot_cruise_velocity(), sqrt(2 * acceleration * (distance_left + 0.5)))
	var/field_speed = autopilot_field_speed_limit(SIGN(leg_x), SIGN(leg_y))
	if(field_speed)
		target_speed = min(target_speed, field_speed)
	// always able to stop on the last tile it can see, creeping when it sees none
	var/seen_steps = autopilot_seen_steps(leg_end)
	if(!isnull(seen_steps))
		target_speed = min(target_speed, sqrt(2 * acceleration * (max(seen_steps, 1) - 0.5 + step_fraction)))

	if(current_speed < target_speed * 0.95)
		autopilot_burn(leg_dir, target_speed - current_speed, seconds_per_tick)
	else if(current_speed > target_speed)
		autopilot_burn(DIRFLIP(leg_dir), current_speed - target_speed, seconds_per_tick)

// whether the ship is still on current planned leg, or has drifted off
/datum/overmap/ship/proc/autopilot_on_leg(leg_x, leg_y, list/leg_end)
	var/planned_x = leg_end[1] - autopilot_leg_start[1]
	var/planned_y = leg_end[2] - autopilot_leg_start[2]
	if(autopilot_leg_dir(leg_x, leg_y) != autopilot_leg_dir(planned_x, planned_y))
		return FALSE
	if(leg_x && leg_y && abs(leg_x) != abs(leg_y))
		return FALSE
	return max(abs(leg_x), abs(leg_y)) <= max(abs(planned_x), abs(planned_y))

// how much a of tile a ship has to "move through" to get to the next one
/datum/overmap/ship/proc/autopilot_step_fraction()
	var/current_speed = MAGNITUDE(speed_x, speed_y)
	if(!movement_callback_id || !current_speed)
		return 1
	return clamp(timeleft(movement_callback_id, SSovermap_movement) * current_speed, 0, 1)

/datum/overmap/ship/proc/autopilot_burn(direction, wanted_change, seconds_per_tick)
	var/full_change = get_throttle_acceleration() * seconds_per_tick
	var/percentage = burn_percentage
	if(full_change > wanted_change)
		percentage = max(1, percentage * wanted_change / full_change)
	autopilot_burn_direction = direction
	var/list/added_velocity = calculate_burn(direction, min(burn_engines(percentage, seconds_per_tick), wanted_change))
	adjust_speed(added_velocity["x"], added_velocity["y"])

/datum/overmap/ship/proc/autopilot_brake(seconds_per_tick)
	autopilot_burn_direction = BURN_STOP
	var/list/added_velocity = calculate_burn(BURN_STOP, burn_engines(burn_percentage, seconds_per_tick))
	clamp_burn_to_stop(added_velocity)
	adjust_speed(added_velocity["x"], added_velocity["y"])

/datum/overmap/ship/proc/autopilot_leg_dir(leg_x, leg_y)
	. = NONE
	if(leg_x > 0)
		. |= EAST
	else if(leg_x < 0)
		. |= WEST
	if(leg_y > 0)
		. |= NORTH
	else if(leg_y < 0)
		. |= SOUTH

// if a destination is on a hazard turf
/datum/overmap/ship/proc/autopilot_destination_hazardous()
	for(var/datum/weakref/hazard_ref as anything in autopilot_known_hazards)
		var/datum/overmap/hazard = hazard_ref.resolve()
		if(!hazard || hazard.autopilot_hazard != AUTOPILOT_HAZARD_BLOCK || hazard.current_overmap != current_overmap)
			continue
		if(max(abs(autopilot_dest_x - hazard.x), abs(autopilot_dest_y - hazard.y)) <= hazard.autopilot_hazard_radius)
			return TRUE
	return FALSE

// visible steps along the leg, or null if it can see all of it
/datum/overmap/ship/proc/autopilot_seen_steps(list/leg_end)
	if(!autopilot_visible_turfs)
		return null
	var/walk_x = x
	var/walk_y = y
	var/steps = 0
	while(walk_x != leg_end[1] || walk_y != leg_end[2])
		walk_x += SIGN(leg_end[1] - walk_x)
		walk_y += SIGN(leg_end[2] - walk_y)
		if(!autopilot_visible_turfs[OVERMAP_TOKEN_TURF(walk_x, walk_y, current_overmap)])
			return steps
		steps++
	return null

/datum/overmap/ship/proc/autopilot_field_speed_limit(step_x, step_y)
	. = 0
	for(var/steps_ahead in 0 to 1)
		for(var/datum/overmap/event/meteor/field in current_overmap.overmap_container[x + step_x * steps_ahead][y + step_y * steps_ahead])
			if(field.autopilot_hazard != AUTOPILOT_HAZARD_FIELD || !field.safe_speed || !autopilot_known_hazards[WEAKREF(field)])
				continue
			var/field_limit = AUTOPILOT_SPEED_TO_VELOCITY(field.safe_speed * AUTOPILOT_FIELD_SPEED_FACTOR)
			. = . ? min(., field_limit) : field_limit

/datum/overmap/ship/proc/autopilot_eta()
	var/acceleration = get_throttle_acceleration() / 10
	if(acceleration <= 0)
		return 0
	var/current_speed = MAGNITUDE(speed_x, speed_y)
	var/top_speed = get_autopilot_cruise_velocity()
	var/walk_x = x
	var/walk_y = y
	var/first_leg = TRUE
	for(var/list/leg_end as anything in autopilot_legs)
		var/distance = max(abs(leg_end[1] - walk_x), abs(leg_end[2] - walk_y))
		var/start_speed = 0
		if(first_leg && current_speed)
			if(get_heading() == autopilot_leg_dir(leg_end[1] - walk_x, leg_end[2] - walk_y))
				start_speed = current_speed
				distance += autopilot_step_fraction() - 1
			else
				. += current_speed / acceleration
		first_leg = FALSE
		. += autopilot_leg_time(max(distance, 0), start_speed, top_speed, acceleration)
		walk_x = leg_end[1]
		walk_y = leg_end[2]
	if(!length(autopilot_legs))
		. += current_speed / acceleration

// time to speed up, cruise and brake to a stop over one leg
/datum/overmap/ship/proc/autopilot_leg_time(distance, start_speed, top_speed, acceleration)
	if(start_speed ** 2 / (2 * acceleration) >= distance)
		return start_speed ? 2 * distance / start_speed : 0
	var/peak_speed = min(top_speed, sqrt(acceleration * distance + start_speed ** 2 / 2))
	var/ramp_distance = (2 * peak_speed ** 2 - start_speed ** 2) / (2 * acceleration)
	return (2 * peak_speed - start_speed) / acceleration + max(distance - ramp_distance, 0) / peak_speed

/datum/overmap/ship/proc/autopilot_scan_hazards()
	. = FALSE
	var/list/visible_turfs
	var/turf/ship_turf = get_turf(token)
	if(ship_turf)
		visible_turfs = list()
		for(var/turf/seen_turf in view(sensor_range, ship_turf))
			visible_turfs[seen_turf] = TRUE
	autopilot_visible_turfs = visible_turfs
	var/list/route_tiles
	var/map_size = current_overmap.size
	for(var/tile_x in max(x - sensor_range, 1) to min(x + sensor_range, map_size))
		for(var/tile_y in max(y - sensor_range, 1) to min(y + sensor_range, map_size))
			if(visible_turfs && !visible_turfs[OVERMAP_TOKEN_TURF(tile_x, tile_y, current_overmap)])
				continue
			autopilot_seen_tiles[AUTOPILOT_TILE_INDEX(tile_x, tile_y, map_size)] = TRUE
			for(var/datum/overmap/hazard in current_overmap.overmap_container[tile_x][tile_y])
				if(!hazard.autopilot_hazard)
					continue
				var/datum/weakref/hazard_ref = WEAKREF(hazard)
				if(autopilot_known_hazards[hazard_ref])
					continue
				autopilot_known_hazards[hazard_ref] = TRUE
				if(. || hazard.autopilot_hazard == AUTOPILOT_HAZARD_FIELD)
					continue
				route_tiles ||= autopilot_route_tiles()
				var/radius = hazard.autopilot_hazard_radius
				for(var/cover_x in max(tile_x - radius, 1) to min(tile_x + radius, map_size))
					for(var/cover_y in max(tile_y - radius, 1) to min(tile_y + radius, map_size))
						if(route_tiles[AUTOPILOT_TILE_INDEX(cover_x, cover_y, map_size)])
							. = TRUE

/datum/overmap/ship/proc/autopilot_route_tiles()
	var/map_size = current_overmap.size
	. = new /list(map_size * map_size)
	var/walk_x = x
	var/walk_y = y
	for(var/list/leg_end as anything in autopilot_legs)
		while(walk_x != leg_end[1] || walk_y != leg_end[2])
			walk_x += SIGN(leg_end[1] - walk_x)
			walk_y += SIGN(leg_end[2] - walk_y)
			.[AUTOPILOT_TILE_INDEX(walk_x, walk_y, map_size)] = TRUE

/datum/overmap/ship/proc/autopilot_replan()
	if(autopilot_plan())
		return TRUE
	disengage_autopilot("No safe route to [autopilot_dest_name], autopilot disengaged.", brake = TRUE, ship_wide = TRUE)
	return FALSE

// plots a* route around known hazards, straightened into autopilot_legs
/datum/overmap/ship/proc/autopilot_plan()
	var/map_size = current_overmap.size
	var/tile_count = map_size * map_size
	var/start_index = AUTOPILOT_TILE_INDEX(x, y, map_size)
	var/goal_index = AUTOPILOT_TILE_INDEX(autopilot_dest_x, autopilot_dest_y, map_size)

	var/list/extra_cost = new /list(tile_count)
	var/list/opaque_tiles = new /list(tile_count)
	// generate cost map
	for(var/datum/weakref/hazard_ref as anything in autopilot_known_hazards.Copy())
		var/datum/overmap/hazard = hazard_ref.resolve()
		if(!hazard || hazard.current_overmap != current_overmap)
			autopilot_known_hazards -= hazard_ref
			continue
		if(hazard.token?.opacity)
			opaque_tiles[AUTOPILOT_TILE_INDEX(hazard.x, hazard.y, map_size)] = TRUE
		var/radius = hazard.autopilot_hazard_radius
		for(var/cover_x in max(hazard.x - radius, 1) to min(hazard.x + radius, map_size))
			for(var/cover_y in max(hazard.y - radius, 1) to min(hazard.y + radius, map_size))
				var/tile_index = AUTOPILOT_TILE_INDEX(cover_x, cover_y, map_size)
				if(extra_cost[tile_index] == AUTOPILOT_TILE_BLOCKED)
					continue
				switch(hazard.autopilot_hazard)
					if(AUTOPILOT_HAZARD_BLOCK)
						extra_cost[tile_index] = AUTOPILOT_TILE_BLOCKED
					if(AUTOPILOT_HAZARD_SOFT)
						extra_cost[tile_index] = max(extra_cost[tile_index], AUTOPILOT_SOFT_HAZARD_COST)
					if(AUTOPILOT_HAZARD_FIELD)
						extra_cost[tile_index] = max(extra_cost[tile_index], AUTOPILOT_FIELD_COST)
	// leaving start and arriving at final destination are always allowed
	extra_cost[start_index] = null
	extra_cost[goal_index] = null

	var/list/best_cost = new /list(tile_count)
	var/list/came_from = new /list(tile_count)
	var/list/closed = new /list(tile_count)
	// bucket queue that holds tiles by estimated total route cost
	var/list/buckets = list(list(start_index))
	best_cost[start_index] = 0
	var/current_bucket = 1
	var/found = FALSE
	while(current_bucket <= length(buckets))
		var/list/bucket = buckets[current_bucket]
		if(!length(bucket))
			current_bucket++
			continue
		var/tile_index = bucket[length(bucket)]
		bucket.len--
		if(closed[tile_index])
			continue
		closed[tile_index] = TRUE
		if(tile_index == goal_index)
			found = TRUE
			break
		var/tile_x = AUTOPILOT_INDEX_X(tile_index, map_size)
		var/tile_y = AUTOPILOT_INDEX_Y(tile_index, map_size)
		for(var/offset_x in -1 to 1)
			for(var/offset_y in -1 to 1)
				if(!offset_x && !offset_y)
					continue
				var/next_x = tile_x + offset_x
				var/next_y = tile_y + offset_y
				if(next_x < 1 || next_y < 1 || next_x > map_size || next_y > map_size)
					continue
				var/next_index = AUTOPILOT_TILE_INDEX(next_x, next_y, map_size)
				var/tile_cost = extra_cost[next_index]
				if(tile_cost == AUTOPILOT_TILE_BLOCKED || closed[next_index])
					continue
				var/new_cost = best_cost[tile_index] + 1 + (tile_cost || 0)
				if(autopilot_blind_gap(tile_x, tile_y, offset_x, offset_y, opaque_tiles, map_size))
					new_cost += AUTOPILOT_BLIND_GAP_COST
				if(!isnull(best_cost[next_index]) && best_cost[next_index] <= new_cost)
					continue
				best_cost[next_index] = new_cost
				came_from[next_index] = tile_index
				var/bucket_index = new_cost + max(abs(autopilot_dest_x - next_x), abs(autopilot_dest_y - next_y)) + 1
				if(length(buckets) < bucket_index)
					buckets.len = bucket_index
				if(!buckets[bucket_index])
					buckets[bucket_index] = list()
				buckets[bucket_index] += next_index
	if(!found)
		return FALSE

	var/list/path = list(goal_index)
	while(path[1] != start_index)
		path.Insert(1, came_from[path[1]])
	var/list/path_tiles = new /list(tile_count)
	for(var/tile_index in path)
		path_tiles[tile_index] = TRUE

	// skip ahead to the furthest tile the ship can fly to directly
	var/list/corners = list(list(x, y))
	var/from_step = 1
	while(from_step < length(path))
		var/to_step = from_step + 1
		for(var/candidate = length(path), candidate > from_step + 1, candidate--)
			if(autopilot_trajectory_clear(path[from_step], path[candidate], extra_cost, path_tiles, came_from, opaque_tiles, map_size))
				to_step = candidate
				break
		var/from_x = AUTOPILOT_INDEX_X(path[from_step], map_size)
		var/from_y = AUTOPILOT_INDEX_Y(path[from_step], map_size)
		var/to_x = AUTOPILOT_INDEX_X(path[to_step], map_size)
		var/to_y = AUTOPILOT_INDEX_Y(path[to_step], map_size)
		var/diagonal_steps = min(abs(to_x - from_x), abs(to_y - from_y))
		var/corner_x = from_x + SIGN(to_x - from_x) * diagonal_steps
		var/corner_y = from_y + SIGN(to_y - from_y) * diagonal_steps
		if(diagonal_steps)
			corners += list(list(corner_x, corner_y))
		if(corner_x != to_x || corner_y != to_y)
			corners += list(list(to_x, to_y))
		from_step = to_step

	// merge legs heading the same way
	var/list/new_legs = list()
	for(var/corner_number in 2 to length(corners))
		var/list/corner = corners[corner_number]
		if(corner_number < length(corners))
			var/list/previous = corners[corner_number - 1]
			var/list/next = corners[corner_number + 1]
			if(autopilot_leg_dir(corner[1] - previous[1], corner[2] - previous[2]) == autopilot_leg_dir(next[1] - corner[1], next[2] - corner[2]))
				continue
		new_legs += list(corner)
	autopilot_legs = new_legs
	autopilot_leg_start = list(x, y)
	return TRUE

// whether a shortcut between two path tiles avoids hazards the A* path avoided
/datum/overmap/ship/proc/autopilot_trajectory_clear(from_index, to_index, list/extra_cost, list/path_tiles, list/came_from, list/opaque_tiles, map_size)
	var/walk_x = AUTOPILOT_INDEX_X(from_index, map_size)
	var/walk_y = AUTOPILOT_INDEX_Y(from_index, map_size)
	var/to_x = AUTOPILOT_INDEX_X(to_index, map_size)
	var/to_y = AUTOPILOT_INDEX_Y(to_index, map_size)
	while(walk_x != to_x || walk_y != to_y)
		var/step_x = SIGN(to_x - walk_x)
		var/step_y = SIGN(to_y - walk_y)
		var/previous_index = AUTOPILOT_TILE_INDEX(walk_x, walk_y, map_size)
		var/tile_index = AUTOPILOT_TILE_INDEX(walk_x + step_x, walk_y + step_y, map_size)
		var/tile_cost = extra_cost[tile_index]
		if(tile_cost == AUTOPILOT_TILE_BLOCKED)
			return FALSE
		if(tile_cost && !path_tiles[tile_index])
			return FALSE
		// only through a blind gap the A* path itself took
		if(autopilot_blind_gap(walk_x, walk_y, step_x, step_y, opaque_tiles, map_size))
			if(!path_tiles[tile_index] || came_from[tile_index] != previous_index)
				return FALSE
		walk_x += step_x
		walk_y += step_y
	return TRUE

// tells the planner if its trying to squeeze diagonalyly between opaque tiles (like nebula) to one it cannot see
/datum/overmap/ship/proc/autopilot_blind_gap(from_x, from_y, step_x, step_y, list/opaque_tiles, map_size)
	if(!step_x || !step_y)
		return FALSE
	if(!opaque_tiles[AUTOPILOT_TILE_INDEX(from_x + step_x, from_y, map_size)] || !opaque_tiles[AUTOPILOT_TILE_INDEX(from_x, from_y + step_y, map_size)])
		return FALSE
	return !autopilot_seen_tiles[AUTOPILOT_TILE_INDEX(from_x + step_x, from_y + step_y, map_size)]

/datum/overmap/ship/controlled/engage_autopilot(dest_x, dest_y, datum/overmap/target, dest_name)
	refresh_engines()
	calculate_avg_fuel()
	if(avg_fuel_amnt < AUTOPILOT_LOW_FUEL)
		return "Low fuel, unable to engage autopilot."
	return ..()

/datum/overmap/ship/controlled/autopilot_tick(seconds_per_tick)
	if(avg_fuel_amnt < AUTOPILOT_LOW_FUEL)
		disengage_autopilot("Fuel reserves low, autopilot disengaged.", brake = TRUE, ship_wide = TRUE)
		return
	return ..()

/datum/overmap/ship/controlled/get_max_acceleration()
	return est_thrust

/datum/overmap/ship/controlled/autopilot_announce(message, ship_wide = FALSE)
	if(ship_wide)
		minor_announce(message, "[name] Autopilot", zlevel = shuttle_port.virtual_z())
		return
	for(var/obj/machinery/computer/helm/helm as anything in helms)
		if(helm.viewer)
			continue
		helm.say(message)

#undef AUTOPILOT_MIN_CRUISE_SPEED
#undef AUTOPILOT_FIELD_SPEED_FACTOR
#undef AUTOPILOT_CRUISE_BURN_SECONDS
#undef AUTOPILOT_LOW_FUEL
#undef AUTOPILOT_NO_THRUST_GRACE

#undef AUTOPILOT_SOFT_HAZARD_COST
#undef AUTOPILOT_FIELD_COST
#undef AUTOPILOT_BLIND_GAP_COST
#undef AUTOPILOT_TILE_BLOCKED

#undef AUTOPILOT_SPEED_TO_VELOCITY
#undef AUTOPILOT_TILE_INDEX
#undef AUTOPILOT_INDEX_X
#undef AUTOPILOT_INDEX_Y
