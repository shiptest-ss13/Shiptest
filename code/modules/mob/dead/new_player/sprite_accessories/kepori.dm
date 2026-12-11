// "Hair" feathers

/datum/sprite_accessory/kepori_feathers
	feature_id = list(FEATURE_KEPORI_FEATHERS)
	allowed_species_list = list(/datum/species/kepori)
	color_src = HAIR
	body_zone = BODY_ZONE_HEAD
	icon = 'icons/mob/species/kepori/kepori_parts.dmi'
	state_prefix = "kepori_feathers_"

/datum/sprite_accessory/kepori_feathers/none
	name = "None"

/datum/sprite_accessory/kepori_feathers/sleek
	name = "Sleek"
	icon_state = "sleek"

/datum/sprite_accessory/kepori_feathers/peel
	name = "The Peel"
	icon_state = "peel"

/datum/sprite_accessory/kepori_feathers/sweep
	name = "Swept Up"
	icon_state = "sweep"

/datum/sprite_accessory/kepori_feathers/aerodynamic
	name = "Aerodynamic"
	icon_state = "aerodynamic"

/datum/sprite_accessory/kepori_feathers/mohawk
	name = "Mo-Hawk"
	icon_state = "mohawk"

/datum/sprite_accessory/kepori_feathers/cowlick
	name = "Cow-lick"
	icon_state = "cowlick"

/datum/sprite_accessory/kepori_feathers/spikey
	name = "Spikey"
	icon_state = "spikey"

/datum/sprite_accessory/kepori_feathers/crowned
	name = "Crowned"
	icon_state = "crowned"

/datum/sprite_accessory/kepori_feathers/crested
	name = "Crested"
	icon_state = "crested"

/datum/sprite_accessory/kepori_feathers/ponytail
	name = "Ponytail"
	icon_state = "ponytail"

/datum/sprite_accessory/kepori_feathers/bun
	name = "Bun"
	icon_state = "bun"

// Head/Face feathers

/datum/sprite_accessory/kepori_head_feathers
	feature_id = list(FEATURE_KEPORI_HEAD_FEATHERS)
	color_src = MUTCOLORS_SECONDARY
	body_zone = BODY_ZONE_HEAD
	icon = 'icons/mob/species/kepori/kepori_parts.dmi'
	state_prefix = "kepori_head_feathers_"
	//b

/datum/sprite_accessory/kepori_head_feathers/none
	name = "None"

/datum/sprite_accessory/kepori_head_feathers/full
	name = "Full"
	icon_state = "full"

/datum/sprite_accessory/kepori_head_feathers/half
	name = "Half"
	icon_state = "half"

// Body feathers

/datum/sprite_accessory/kepori_body_feathers
	feature_id = list(FEATURE_KEPORI_BODY_FEATHERS)
	allowed_species_list = list(/datum/species/kepori)
	color_src = MUTCOLORS_SECONDARY
	body_zone = BODY_ZONE_CHEST
	icon = 'icons/mob/species/kepori/kepori_parts.dmi'
	state_prefix = "kepori_body_feathers_"

/datum/sprite_accessory/kepori_body_feathers/none
	name = "None"

/datum/sprite_accessory/kepori_body_feathers/belly
	name = "Belly"
	icon_state = "belly"

/datum/sprite_accessory/kepori_body_feathers/belly_wings
	name = "Belly + Wings"
	icon_state = "bwings"

/datum/sprite_accessory/kepori_body_feathers/soap
	name = "Soap"
	icon_state = "soap"

/datum/sprite_accessory/kepori_body_feathers/soap_wings
	name = "Soap + Wings"
	icon_state = "swings"

/datum/sprite_accessory/kepori_body_feathers/wings
	name = "Wings"
	icon_state = FEATURE_WINGS

// Tail feathers

/datum/sprite_accessory/kepori_tail_feathers
	feature_id = list(FEATURE_KEPORI_TAIL_FEATHERS)
	allowed_species_list = list(/datum/species/kepori)
	color_src = MUTCOLORS_SECONDARY
	body_zone = BODY_ZONE_CHEST
	icon = 'icons/mob/species/kepori/kepori_parts.dmi'
	state_prefix = "kepori_tail_feathers_"

/datum/sprite_accessory/kepori_tail_feathers/none
	name = "None"

/datum/sprite_accessory/kepori_tail_feathers/fan
	name = "Fan"
	icon_state = "fan"

/datum/sprite_accessory/kepori_tail_feathers/back
	name = "Back"
	icon_state = "back"

/datum/sprite_accessory/kepori_tail_feathers/fanback
	name = "Fan and Back"
	icon_state = "fanback"

/datum/sprite_accessory/kepori_tail_feathers/prosthetic
	name = "Prosthetic Tail"
	icon_state = "prosthetic"
	color_src = null
