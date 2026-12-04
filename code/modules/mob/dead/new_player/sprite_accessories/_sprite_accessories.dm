/*
	Hello and welcome to sprite_accessories: For sprite accessories, such as hair,
	facial hair, and possibly tattoos and stuff somewhere along the line. This file is
	intended to be friendly for people with little to no actual coding experience.
	The process of adding in new hairstyles has been made pain-free and easy to do.
	Enjoy! - Doohl

	Notice: This all gets automatically compiled in a list in dna.dm, so you do not
	have to define any UI values for sprite accessories manually for hair and facial
	hair. Just add in new hair types and the game will naturally adapt.

	!!WARNING!!: changing existing hair information can be VERY hazardous to savefiles,
	to the point where you may completely corrupt a server's savefiles. Please refrain
	from doing this unless you absolutely know what you are doing, and have defined a
	conversion in savefile.dm
*/

//Roundstart argument builds a specific list for roundstart parts where some parts may be locked
/proc/init_sprite_accessory_subtypes(prototype, list/L, list/male, list/female, roundstart = FALSE)
	if(!istype(L))
		L = list()
	if(!istype(male))
		male = list()
	if(!istype(female))
		female = list()

	for(var/datum/sprite_accessory/path as anything in subtypesof(prototype))
		if(roundstart)
			var/datum/sprite_accessory/P = path
			if(initial(P.locked))
				continue

		if(!path::name)
			continue

		var/datum/sprite_accessory/D = new path()

		if(D.icon_state)
			L[D.name] = D
		else
			L += D.name

		switch(D.gender)
			if(MALE)
				male += D.name
			if(FEMALE)
				female += D.name
			else
				male += D.name
				female += D.name
	return L

/datum/sprite_accessory

	/// The icon file the accessory is located in
	var/icon
	/// The icon_state of this accessory
	var/icon_state
	/// Preview name, what shows up in the charcter setup menu list
	var/name
	/// Determines if the accessory will be skipped or included in random hair generations
	var/gender = NEUTER
	///TODO: remove Does this look different depending on gender?
	var/gender_specific

	/// (UNDERWEAR ONLY) If true, ignores color preferences for this article of underwear, used for pre-colored sprites
	// TODO: not really a todo, can't underwear just use the same color_src system...?
	var/use_static

	/// This is the species feature that this accessory will get its color from.
	// Can be MUTCOLORS, MUTCOLORS_SECONDARY, SKINCOLORS, NECKFLUFFCOLORS, WINGCOLORS, ANTENNAECOLORS, MARKINGCOLORS,
	// BODYFLUFFCOLORS, HAIR, FACEHAIR, and EYECOLOR
	var/color_src = MUTCOLORS

	/// Decides if this sprite has a overlay that uses the primary mutant color. This is seperate from color_src, so this allows for bicolored parts.
	var/primary_color_overlay
	/// Decides if this sprite has a overlay that uses the secondary mutant color. This is seperate from color_src, so this allows for bicolored parts.
	var/secondary_color_overlay

	var/locked = FALSE					//Is this part locked from roundstart selection? Used for parts that apply effects

	/// Our text id for our feature, eg 'moth_markings'. If set, it appears in the category with any species that has the category set in mutant_bodyparts,
	// Or if the 'have_all_features' var is set, which should be only usable for testing (or bus, go figure)
	var/feature_id
	/// Name of the feature. Shows up in Character Setup's header
	var/feature_name

	///The limbs id supplied for full-body replacing features. TODO: unused? remove
	var/limbs_id

	/// The alpha/transparency this accessory uses. It's reccomended you should bake transparency into the sprite itself instead
	var/image_alpha = 255

	/// Should we center the sprite? if TRUE, see below
	var/center = FALSE
	/// If wider than 32, the game will adjust the sprite to center it on bigger sprite resolutions, used for things like long wings
	var/dimension_x = 32
	/// If wider than 32, the game will adjust the sprite to center it on bigger sprite resolutions, used for things like tall ears
	var/dimension_y = 32

	/// The body part this accessory 'belongs' to. This appears to be only used for synthetic versions of tails, though truthfully, prosthetic tails should be a thing
	var/body_zone = BODY_ZONE_CHEST
	/// The icon_state to use when the bodypart it's attached to is synthetic
	var/synthetic_icon_state
	/// The color src to use instead of the normal src when synthetic. If unset, synthetic part inherits color_src instead.
	var/synthetic_color_src
