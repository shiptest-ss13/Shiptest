//////////////////////////
/////Initial Building/////
//////////////////////////

/proc/make_datum_references_lists()
	//hair
	init_sprite_accessory_subtypes(/datum/sprite_accessory/hair, GLOB.hairstyles_list, GLOB.hairstyles_male_list, GLOB.hairstyles_female_list)
	//facial hair
	init_sprite_accessory_subtypes(/datum/sprite_accessory/facial_hair, GLOB.facial_hairstyles_list, GLOB.facial_hairstyles_male_list, GLOB.facial_hairstyles_female_list)
	//underwear
	init_sprite_accessory_subtypes(/datum/sprite_accessory/underwear, GLOB.underwear_list)
	//undershirt
	init_sprite_accessory_subtypes(/datum/sprite_accessory/undershirt, GLOB.undershirt_list)
	//socks
	init_sprite_accessory_subtypes(/datum/sprite_accessory/socks, GLOB.socks_list)
	//all sprite features, all non-fixed, non-clothing things that add overlays to the base sprite, like frills, socks, wings, and hair
	stack_trace("test")
	stack_trace("hello breakpoints???")
	init_all_sprite_accessories()

	//Species
	for(var/spath in subtypesof(/datum/species))
		var/datum/species/S = new spath()
		GLOB.species_list[S.id] = spath
	sortList(GLOB.species_list, /proc/cmp_typepaths_asc)

	//Species clothing
	for(var/spath in subtypesof(/datum/species))
		var/datum/species/S = new spath()
		GLOB.species_clothing_icons[S.id] = list()

	//Surgeries
	for(var/path in subtypesof(/datum/surgery))
		GLOB.surgeries_list += new path()
	sortList(GLOB.surgeries_list, /proc/cmp_typepaths_asc)

	// Hair Gradients - Initialise all /datum/sprite_accessory/hair_gradient into an list indexed by gradient-style name
	for(var/path in subtypesof(/datum/sprite_accessory/hair_gradient))
		var/datum/sprite_accessory/hair_gradient/H = new path()
		GLOB.hair_gradients_list[H.name] = H

	//Materials
	for(var/path in subtypesof(/datum/material))
		var/datum/material/D = new path()
		GLOB.materials_list[D.id] = D
	sortList(GLOB.materials_list, /proc/cmp_typepaths_asc)

	//Default Jobs
	for(var/path in subtypesof(/datum/job))
		var/datum/job/new_job = new path()
		GLOB.occupations += new_job
		GLOB.name_occupations[new_job.name] = new_job
		GLOB.type_occupations[path] = new_job

	// Keybindings
	init_keybindings()

	GLOB.emote_list = init_emote_list()

	init_subtypes(/datum/crafting_recipe, GLOB.crafting_recipes)

//creates every subtype of prototype (excluding prototype) and adds it to list L.
//if no list/L is provided, one is created.
/proc/init_subtypes(prototype, list/L)
	if(!istype(L))
		L = list()
	for(var/path in subtypesof(prototype))
		L += new path()
	return L

//returns a list of paths to every subtype of prototype (excluding prototype)
//if no list/L is provided, one is created.
/proc/init_paths(prototype, list/L)
	if(!istype(L))
		L = list()
		for(var/path in subtypesof(prototype))
			L+= path
		return L

/proc/init_all_sprite_accessories()
	for(var/datum/sprite_accessory/cur_accessory_path as anything in subtypesof(/datum/sprite_accessory))
		// a lot of legacy code relies on this global list being initalized instead of just a path
		// hence i'm keeping the behavior here
		var/datum/sprite_accessory/new_accessory = new cur_accessory_path()

		///if what we're iterating is a list, use this
		var/list/feature_list = new_accessory.feature_id

		//Likely a parent type if it has no name
		if(!new_accessory::name)
			continue
		//if locked is TRUE, it means the accessory should not be in the setup menu
		if(new_accessory::locked)
			continue
		//Broken or unset
		if(!new_accessory::feature_id)
			stack_trace("[new_accessory::name] ([new_accessory]) has no feature_id set. Probably fix this.")
			continue

		for(var/cur_feature in feature_list)
			if(!GLOB.mutant_bodypart_list[cur_feature])
				//creates a new assoc val with the list
				GLOB.mutant_bodypart_list[cur_feature] = list()
				log_world("CREATED NEW LIST FOR FEATURE [cur_feature].")
				to_chat(world, "CREATED NEW LIST FOR FEATURE [cur_feature].")

			// the list in the glob that's the one we used
			var/list/our_bodypart_list = GLOB.mutant_bodypart_list[cur_feature]

			// if no icon state, we assume it's like a 'none' option, basically selecting nothing.
			if(new_accessory.icon_state)
				our_bodypart_list[new_accessory.name] = new_accessory
				log_world("ADDED [new_accessory.name] TO [our_bodypart_list[our_bodypart_list]]")
				to_chat(world, "ADDED [new_accessory.name] TO [our_bodypart_list[our_bodypart_list]]")
			else
				our_bodypart_list += new_accessory.name
				log_world("ADDED [new_accessory.name] (EMPTY) TO [our_bodypart_list[our_bodypart_list]]")
				to_chat(world, "ADDED [new_accessory.name] (EMPTY) TO [our_bodypart_list[our_bodypart_list]]")

/proc/get_feature_list_from_global_mutant_bodypart_list(feature_to_look_for)
	return GLOB.mutant_bodypart_list[feature_to_look_for]
