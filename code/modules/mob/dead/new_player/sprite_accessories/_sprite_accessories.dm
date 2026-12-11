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

/datum/sprite_accessory

	/// The icon file the accessory is located in
	var/icon
	/// The icon_state of this accessory
	var/icon_state
	/// The prefix that preceeds 'icon_state' when looking in a feature file. example being if icon_state="simple" and state_prefix="horn_", game lookds for 'horn_simple'
	var/state_prefix
	/// Preview name, what shows up in the charcter setup menu list
	var/name

	/// Does this look different depending on gender? Generally should be set to null, this is kept for compatablity
	var/gender_specific

	/// (UNDERWEAR ONLY) If true, ignores color preferences for this article of underwear, used for pre-colored sprites
	// it may occur to you this isn't really needed when color_src is RIGHT THERE
	// AND WE COULD JUST USE THAT INSTEAD, but for compatablity reasons we will keep this affront to god
	var/use_static

	/// This is the species feature that this accessory will get its color from.
	// Can be MUTCOLORS, MUTCOLORS_SECONDARY, SKINCOLORS, NECKFLUFFCOLORS, WINGCOLORS, ANTENNAECOLORS, MARKINGCOLORS,
	// BODYFLUFFCOLORS, HAIR, FACEHAIR, and EYECOLOR
	var/color_src = MUTCOLORS

	/// Decides if this sprite has a overlay that uses the primary mutant color. This is seperate from color_src, so this allows for bicolored parts.
	var/primary_color_overlay
	/// Decides if this sprite has a overlay that uses the secondary mutant color. This is seperate from color_src, so this allows for bicolored parts.
	var/secondary_color_overlay

	/// Is this part locked from roundstart selection? Meant for parts that apply buffs (eg. big wings that float you) but is not commonly used in practice
	var/locked = FALSE

	/// A list of text ids for the feature group we belong to, eg 'moth_markings'.
	/// If set, it appears in the category with any species that has the category set in mutant_bodyparts,
	var/feature_id

	///The list of all species that can select this. This is for a future where mutiple species use the same feature category, but dont want everything to be shared.
	// Or if the 'have_all_features' var is set on prefs, which should be only usable for testing (or bus, go figure)
	// If unset, defaults to allowing  any species to have this, if they have the features category.

	// The only example i could have thought of before is ipc tails since a lot were human tails duped. Since thats reworked, this is not taken full advantage of at the moment
	var/allowed_species_list

	/// The alpha/transparency this accessory uses. It's highly reccomended you should bake transparency into the sprite itself instead
	var/image_alpha = 255

	/// Should we center the sprite? if TRUE, see below
	var/center = FALSE
	/// If wider than 32, the game will adjust the sprite to center it on bigger sprite resolutions, used for things like long wings
	var/dimension_x = 32
	/// If wider than 32, the game will adjust the sprite to center it on bigger sprite resolutions, used for things like tall ears
	var/dimension_y = 32

	/// The body part this accessory 'belongs' to. This appears to be only used for synthetic versions of tails, though truthfully,
	// prosthetics should be a seperate option, as only sarathi horns use it, and nothing else (formerly tails did, not as if this comment)
	var/body_zone = BODY_ZONE_CHEST
	/// The icon_state to use when the bodypart it's attached to is synthetic
	var/synthetic_icon_state
	/// The color src to use instead of the normal src when synthetic. If unset, synthetic part inherits color_src instead.
	var/synthetic_color_src
