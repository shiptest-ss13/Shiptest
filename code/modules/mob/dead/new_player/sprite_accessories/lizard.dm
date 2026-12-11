//Sarathi Mutantparts

//Start markings

/datum/sprite_accessory/body_markings
	icon = 'icons/mob/species/lizard/markings.dmi'
	feature_id = list(FEATURE_BODY_MARKINGS)
	allowed_species_list = list(/datum/species/lizard)
	color_src = MUTCOLORS_SECONDARY
	body_zone = BODY_ZONE_CHEST
	synthetic_icon_state = "none"
	state_prefix = "body_markings_"

/datum/sprite_accessory/body_markings/none
	name = "None"
	icon_state = "none"

/datum/sprite_accessory/body_markings/ltiger
	name = "Tiger"
	icon_state = "tiger"

/datum/sprite_accessory/body_markings/lbelly
	name = "Light Belly"
	icon_state = "lbelly"
	gender_specific = TRUE

/datum/sprite_accessory/body_markings/cracks
	name = "Cracks"
	icon_state = "cracks"

//Start Face markings

/datum/sprite_accessory/face_markings
	icon = 'icons/mob/species/lizard/markings.dmi'
	feature_id = list(FEATURE_FACE_MARKINGS)
	allowed_species_list = list(/datum/species/lizard)
	body_zone = BODY_ZONE_HEAD
	color_src = MUTCOLORS_SECONDARY
	synthetic_icon_state = "none"
	state_prefix = "face_markings_"

/datum/sprite_accessory/face_markings/none
	name = "None"
	icon_state = "none"

/datum/sprite_accessory/face_markings/jaw
	name = "Jaw"
	icon_state = "jaw"

/datum/sprite_accessory/face_markings/top
	name = "Top Stripe"
	icon_state = "top"

/datum/sprite_accessory/face_markings/eye
	name = "Alligator Skink"
	icon_state = "eye"

/datum/sprite_accessory/face_markings/dome
	name = "Dome"
	icon_state = "dome"

/datum/sprite_accessory/face_markings/nose
	name = "Nose"
	icon_state = "nose"

//Start Horns

/datum/sprite_accessory/horns
	icon = 'icons/mob/species/lizard/horns.dmi'
	feature_id = list(FEATURE_HORNS)
	allowed_species_list = list(/datum/species/lizard)
	state_prefix = "horns_"
	color_src = HAIR
	body_zone = BODY_ZONE_HEAD
	synthetic_color_src = MUTCOLORS_SECONDARY

/datum/sprite_accessory/horns/none
	name = "None"
	icon_state = "none"

//new horns
/datum/sprite_accessory/horns/broken
	name = "Broken"
	icon_state = "broken"
	//These are set to 'none' to force these horns into having no sprites, if randomgen selects them
	synthetic_icon_state = "none"

/datum/sprite_accessory/horns/lightning
	name = "Lightning"
	icon_state = "lightning"
	synthetic_icon_state = "none"

/datum/sprite_accessory/horns/brimstone
	name = "Brimstone"
	icon_state = "brimstone"
	synthetic_icon_state = "none"

//old horns
/datum/sprite_accessory/horns/simple
	name = "Simple"
	icon_state = "simple"
	synthetic_icon_state = "simple_synth"

/datum/sprite_accessory/horns/short
	name = "Short"
	icon_state = "short"
	synthetic_icon_state = "short_synth"

/datum/sprite_accessory/horns/curled
	name = "Curled"
	icon_state = "curled"
	synthetic_icon_state = "curled_synth"

/datum/sprite_accessory/horns/ram //remade
	name = "Ram"
	icon_state = "ram"
	synthetic_icon_state = "ram_synth"

/datum/sprite_accessory/horns/angler
	name = "Angeler"
	icon_state = "angler"

//Start Frills

/datum/sprite_accessory/frills
	icon = 'icons/mob/species/lizard/frills.dmi'
	feature_id = list(FEATURE_FRILLS)
	allowed_species_list = list(/datum/species/lizard)
	state_prefix = "frills_"
	secondary_color_overlay = TRUE

/datum/sprite_accessory/frills/none
	name = "None"
	icon_state = "none"

//Ears are here because having frills+ears would overlap and be weird.
/datum/sprite_accessory/frills/aquatic
	name = "Aquatic"
	icon_state = "aqua"

/datum/sprite_accessory/frills/droopy
	name = "Droopy"
	icon_state = "droopy"

/datum/sprite_accessory/frills/ears
	name = "Ears"
	icon_state = FEATURE_EARS

/datum/sprite_accessory/frills/ears_long
	name = "Ears (Long)"
	icon_state = "long"

/datum/sprite_accessory/frills/ears_curved
	name = "Ears (curved)"
	icon_state = "curved"
//End ears

/datum/sprite_accessory/frills/frillhawk
	name = "Frillhawk"
	icon_state = "frillhawk"

/datum/sprite_accessory/frills/neck
	name = "Neck"
	icon_state = "neck"

/datum/sprite_accessory/frills/neckbig
	name = "Frilled Dragon"
	icon_state = "neckbig"

/datum/sprite_accessory/frills/short
	name = "Short"
	icon_state = "short"

/datum/sprite_accessory/frills/simple
	name = "Simple"
	icon_state = "simple"

//Start Spines

/datum/sprite_accessory/spines
	icon = 'icons/mob/species/lizard/spines.dmi'
	feature_id = list(FEATURE_SPINES)
	allowed_species_list = list(/datum/species/lizard)
	state_prefix = "spines_"

/datum/sprite_accessory/spines_animated
	icon = 'icons/mob/species/lizard/spines.dmi'
	feature_id = list(FEATURE_SPINES_ANIMATED)
	allowed_species_list = list(/datum/species/lizard)
	//adds _wag to the suffix instead of prefix
	state_prefix = "spines_"

/datum/sprite_accessory/spines/none
	name = "None"
	icon_state = "none"

/datum/sprite_accessory/spines_animated/none
	name = "None"
	icon_state = "none"

/datum/sprite_accessory/spines/short
	name = "Short"
	icon_state = "short"

/datum/sprite_accessory/spines_animated/short
	name = "Short"
	icon_state = "short_wag"

/datum/sprite_accessory/spines/shortmeme
	name = "Short + Membrane"
	icon_state = "shortmeme"

/datum/sprite_accessory/spines_animated/shortmeme
	name = "Short + Membrane"
	icon_state = "shortmeme_wag"

/datum/sprite_accessory/spines/long
	name = "Long"
	icon_state = "long"

/datum/sprite_accessory/spines_animated/long
	name = "Long"
	icon_state = "long_wag"

/datum/sprite_accessory/spines/longmeme
	name = "Long + Membrane"
	icon_state = "longmeme"

/datum/sprite_accessory/spines_animated/longmeme
	name = "Long + Membrane"
	icon_state = "longmeme_wag"

/datum/sprite_accessory/spines/aquatic
	name = "Aquatic"
	icon_state = "aqua"

/datum/sprite_accessory/spines_animated/aquatic
	name = "Aquatic"
	icon_state = "aqua_wag"
