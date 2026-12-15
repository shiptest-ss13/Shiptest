//the random offset applied to square coordinates, causes intermingling at biome borders
#define BIOME_RANDOM_SQUARE_DRIFT 1

/datum/map_generator/planet_generator
	/// Higher values of this variable result in larger biomes.
	var/perlin_zoom = 65

	/// If a turf's perlin-calculated "height" is above this value, a cave biome will be used to generate it.
	/// For best results, avoid values around 0.5; basic perlin noise can create noticeable straight-line artifacts
	/// around the midpoint value. A value of 1 or greater disables caves entirely.
	var/mountain_height = 0.85

	/// Chance for a cell in the cavegen cellular automaton to start closed
	var/initial_closed_chance = 45
	/// # of steps that the cellular automaton is run for
	var/smoothing_iterations = 20
	/// If an open (dead) cell has greater than this many neighbors, it become closed (alive).
	var/birth_limit = 4
	/// If a closed (alive) cell has fewer than this many neighbors, it will become open (dead).
	var/death_limit = 3

	/// The type of the area that will be used for all non-cave biomes.
	var/area/primary_area_type
	/// The area instance that will be used for all non-cave biomes.
	var/area/primary_area

	/// The type of the area that will be used for all cave biomes.
	var/area/cave_area_type = /area/overmap_encounter/planetoid/cave
	/// The area instance that will be used for all cave biomes.
	var/area/cave_area

	/// Effectively a 2D array of biomes, organized by heat categories, then humidity.
	/// Note that the heat categories are NOT all equal-size.
	var/list/biome_table

	/// A 2D array of "cave" biomes that generate at "heights" above the mountain_height variable.
	/// Like normal biomes, they are organized by heat, then humidity; however, they do NOT
	/// use the same heat categories as the normal biome table does.
	var/list/cave_biome_table

	// temporary internal vars for the perlin noise
	var/height_seed
	var/humidity_seed
	var/heat_seed

	// temporary internal var used during planet generation to store the output of the cave-automaton
	var/string_gen

	// temporary internal lists, storing created features / mobs to speedup spawning
	// it takes too long to look at nearby turfs, so we just store them and then
	// iterate through the list when we want to see if there is anything nearby.
	// yes, this does mean that creatures / features can spawn adjacent to ones mapped into ruins
	// this is unfortunate, but mostly irrelevant
	var/list/created_features
	var/list/created_mobs

	// Temporary associative list matching generated turfs to biomes. Used to get
	// a turf's biome for populating it without having to recalculate (which is impossible, due to drift)
	var/list/turf_biome_cache

	// Tiles between noise samples
	var/noise_sample_step
	// Noise samples per row of the sample grid
	var/noise_grid_width
	// Sampled noise values
	var/list/height_samples
	var/list/humidity_samples
	var/list/heat_samples


/datum/map_generator/planet_generator/New(...)
	// initialize the perlin seeds
	height_seed = rand(0, 50000)
	humidity_seed = rand(0, 50000)
	heat_seed = rand(0, 50000)
	if(mountain_height < 1)
		//Generate the raw CA data
		// This generates a CA for the entire game map, which is sort of inefficient, but not too big a deal.
		string_gen = rustg_cnoise_generate("[initial_closed_chance]", "[smoothing_iterations]", "[birth_limit]", "[death_limit]", "[world.maxx]", "[world.maxy]")

	primary_area = GLOB.areas_by_type[primary_area_type] || new primary_area_type
	cave_area = GLOB.areas_by_type[cave_area_type] || new cave_area_type

	turf_biome_cache = list()

	noise_sample_step = clamp(floor(perlin_zoom / 16), 1, 4) // zoomed in noise changes faster, so it's sampled closer together
	noise_grid_width = floor((world.maxx + BIOME_RANDOM_SQUARE_DRIFT) / noise_sample_step) + 2
	var/grid_size = noise_grid_width * (floor((world.maxy + BIOME_RANDOM_SQUARE_DRIFT) / noise_sample_step) + 2)
	height_samples = new /list(grid_size)
	humidity_samples = new /list(grid_size)
	heat_samples = new /list(grid_size)
	return ..()

/datum/map_generator/planet_generator/generate_turf(turf/gen_turf, changeturf_flags)
	var/area/A = get_area(gen_turf)
	if(!(A.area_flags & CAVES_ALLOWED))
		return

	var/datum/biome/turf_biome = get_biome(gen_turf)

	// using istype() here suuuuucks, i'm sorry.
	var/area/used_area = istype(turf_biome, /datum/biome/cave) ? cave_area : primary_area
	turf_biome.generate_turf(gen_turf, used_area, changeturf_flags, string_gen)

/datum/map_generator/planet_generator/populate_turfs()
	created_features = list()
	created_mobs = list()
	. = ..()
	// clear the lists, so we don't get harddels
	created_features = null
	created_mobs = null

/datum/map_generator/planet_generator/populate_turf(turf/gen_turf)
	var/area/A = gen_turf.loc
	if(!(A.area_flags & CAVES_ALLOWED))
		return

	var/datum/biome/turf_biome = get_biome(gen_turf)
	turf_biome.populate_turf(gen_turf, created_features, created_mobs)

/// Blends the four samples around a point, weighted by how close it is to each
#define BLEND_NOISE(samples, bottom_left, top_left, weight_x, weight_y) LERP(LERP(samples[bottom_left], samples[bottom_left + 1], weight_x), LERP(samples[top_left], samples[top_left + 1], weight_x), weight_y)

/// Checks the turf biome cache for the biome of the passed turf; if none is found, it is generated.
/datum/map_generator/planet_generator/proc/get_biome(turf/a_turf)
	// if it's in the turf biome cache, just return that
	if(turf_biome_cache[a_turf])
		return turf_biome_cache[a_turf]

	// random offset coordinates to fuzz biome borders.
	// not actually huge on this for several reasons but it works alright to cover up small perlin artifacts
	var/drift_x = a_turf.x + rand(-BIOME_RANDOM_SQUARE_DRIFT, BIOME_RANDOM_SQUARE_DRIFT)
	var/drift_y = a_turf.y + rand(-BIOME_RANDOM_SQUARE_DRIFT, BIOME_RANDOM_SQUARE_DRIFT)

	var/heat_level
	var/humidity_level

	var/datum/biome/sel_biome

	// blend the four samples around us
	var/grid_x = floor(drift_x / noise_sample_step)
	var/grid_y = floor(drift_y / noise_sample_step)
	var/blend_x = (drift_x - grid_x * noise_sample_step) / noise_sample_step
	var/blend_y = (drift_y - grid_y * noise_sample_step) / noise_sample_step
	var/index_bottom_left = grid_y * noise_grid_width + grid_x + 1
	var/index_top_left = index_bottom_left + noise_grid_width
	// most corners are already sampled, so check before calling the proc
	if(isnull(height_samples[index_bottom_left]))
		sample_noise(index_bottom_left, grid_x, grid_y)
	if(isnull(height_samples[index_bottom_left + 1]))
		sample_noise(index_bottom_left + 1, grid_x + 1, grid_y)
	if(isnull(height_samples[index_top_left]))
		sample_noise(index_top_left, grid_x, grid_y + 1)
	if(isnull(height_samples[index_top_left + 1]))
		sample_noise(index_top_left + 1, grid_x + 1, grid_y + 1)
	var/height = BLEND_NOISE(height_samples, index_bottom_left, index_top_left, blend_x, blend_y)
	var/humidity = BLEND_NOISE(humidity_samples, index_bottom_left, index_top_left, blend_x, blend_y)
	var/heat = BLEND_NOISE(heat_samples, index_bottom_left, index_top_left, blend_x, blend_y)

	// gets humidity
	switch(humidity)
		if(0 to 0.20)
			humidity_level = BIOME_LOWEST_HUMIDITY
		if(0.20 to 0.40)
			humidity_level = BIOME_LOW_HUMIDITY
		if(0.40 to 0.60)
			humidity_level = BIOME_MEDIUM_HUMIDITY
		if(0.60 to 0.80)
			humidity_level = BIOME_HIGH_HUMIDITY
		if(0.80 to 1)
			humidity_level = BIOME_HIGHEST_HUMIDITY

	// gets height
	if(height <= mountain_height)
		switch(heat)
			if(0 to 0.20)
				heat_level = BIOME_COLDEST
			if(0.20 to 0.40)
				heat_level = BIOME_COLD
			if(0.40 to 0.60)
				heat_level = BIOME_WARM
			if(0.60 to 0.65)
				heat_level = BIOME_TEMPERATE
			if(0.65 to 0.80)
				heat_level = BIOME_HOT
			if(0.80 to 1)
				heat_level = BIOME_HOTTEST

		sel_biome = SSmapping.biomes[biome_table[heat_level][humidity_level]]
	else
		switch(heat)
			if(0 to 0.25)
				heat_level = BIOME_COLDEST_CAVE
			if(0.25 to 0.5)
				heat_level = BIOME_COLD_CAVE
			if(0.5 to 0.75)
				heat_level = BIOME_WARM_CAVE
			if(0.75 to 1)
				heat_level = BIOME_HOT_CAVE

		sel_biome = SSmapping.biomes[cave_biome_table[heat_level][humidity_level]]

	turf_biome_cache[a_turf] = sel_biome
	return sel_biome

#undef BLEND_NOISE

/// Fills in the noise at a sample grid point.
/datum/map_generator/planet_generator/proc/sample_noise(index, grid_x, grid_y)
	var/noise_x = "[grid_x * noise_sample_step / perlin_zoom]"
	var/noise_y = "[grid_y * noise_sample_step / perlin_zoom]"
	height_samples[index] = text2num(rustg_noise_get_at_coordinates("[height_seed]", noise_x, noise_y))
	humidity_samples[index] = text2num(rustg_noise_get_at_coordinates("[humidity_seed]", noise_x, noise_y))
	heat_samples[index] = text2num(rustg_noise_get_at_coordinates("[heat_seed]", noise_x, noise_y))

#undef BIOME_RANDOM_SQUARE_DRIFT


/datum/map_generator/planet_generator/post_generation(list/turf/turfs)
	var/start_time = REALTIMEOFDAY
	var/message = "MAPGEN: MAPGEN REF [REF(src)] ([type]) STARTING POST GEN"
	log_shuttle(message)
	log_world(message)

	//We first spawn greebles...
	for(var/turf/check_turf as anything in turfs)

		var/obj/effect/greeble_spawner/our_greeble = locate(/obj/effect/greeble_spawner) in check_turf
		if(our_greeble)
			our_greeble.start_load()

		CHECK_TICK

	//Then, we smooth and finalize planetgen since after everything spawns, we can gurantee that everything has spawned by now
	for(var/turf/gen_turf as anything in turfs)
		postgen_check_turf(gen_turf)
		gen_turf.AfterChange(CHANGETURF_IGNORE_AIR)

		QUEUE_SMOOTH(gen_turf)

		for(var/turf/open/space/adj in RANGE_TURFS(1, gen_turf))
			adj.check_starlight(gen_turf)

		// CHECK_TICK here is fine -- we are assuming that the turfs we're generating are staying relatively constant
		CHECK_TICK


	message = "MAPGEN: MAPGEN REF [REF(src)] ([type]) HAS FINISHED POST GEN IN [(REALTIMEOFDAY - start_time)/10]s"
	log_shuttle(message)
	log_world(message)
	return
