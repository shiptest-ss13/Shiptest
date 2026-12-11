//Mutant parts for moths

//Start wings
/datum/sprite_accessory/moth_wings
	icon = 'icons/mob/species/moth/moth_wings.dmi'
	feature_id = list(FEATURE_MOTH_WINGS)
	allowed_species_list = list(/datum/species/moth)
	color_src = null
	state_prefix = "wings_"

/datum/sprite_accessory/moth_wings/none
	name = "None"
	icon_state = null

/datum/sprite_accessory/moth_wings/plain
	name = "Plain"
	icon_state = "plain"
	color_src = WINGCOLORS

/datum/sprite_accessory/moth_wings/luna
	name = "Luna"
	icon_state = "luna"
	color_src = WINGCOLORS

/datum/sprite_accessory/moth_wings/atlas
	name = "Atlas"
	icon_state = "atlas"
	color_src = WINGCOLORS

/datum/sprite_accessory/moth_wings/punished
	name = "Burnt Off"
	icon_state = "burnt"
	locked = TRUE

/datum/sprite_accessory/moth_wings/deathhead
	name = "Deathshead"
	icon_state = "deathhead"

/datum/sprite_accessory/moth_wings/ragged
	name = "Ragged"
	icon_state = "ragged"
	color_src = WINGCOLORS

/datum/sprite_accessory/moth_wings/oakworm
	name = "Oak Worm"
	icon_state = "oakworm"

/datum/sprite_accessory/moth_wings/jungle
	name = "Jungle"
	icon_state = "jungle"

/datum/sprite_accessory/moth_wings/brown
	name = "Brown"
	icon_state = "brown"

/datum/sprite_accessory/moth_wings/feathery
	name = "Feathery"
	icon_state = "feathery"

/datum/sprite_accessory/moth_wings/small
	name = "Tiny"
	icon_state = "moth_tiny"
	color_src = WINGCOLORS

/datum/sprite_accessory/moth_wings/rosy
	name = "Rosy"
	icon_state = "rosy"

/datum/sprite_accessory/moth_wings/plasmafire
	name = "Plasmafire"
	icon_state = "plasmafire"

//Start markings
/datum/sprite_accessory/moth_markings
	icon = 'icons/mob/species/moth/moth_markings.dmi'
	feature_id = list(FEATURE_MOTH_MARKINGS)
	allowed_species_list = list(/datum/species/moth)
	color_src = null
	state_prefix = "moth_markings_"

/datum/sprite_accessory/moth_markings/none
	name = "None"
	icon_state = "none"

/datum/sprite_accessory/moth_markings/striations
	name = "Striations"
	icon_state = "striations"
	color_src = MARKINGCOLORS

/datum/sprite_accessory/moth_markings/light
	name = "Striations (small)"
	icon_state = "light"
	color_src = MARKINGCOLORS

/datum/sprite_accessory/moth_markings/midsection
	name = "Striations (midsection)"
	icon_state = "mid"
	color_src = MARKINGCOLORS

//Moth fluff, the bit around the neck
/datum/sprite_accessory/moth_fluff
	icon = 'icons/mob/species/moth/moth_fluff.dmi'
	feature_id = list(FEATURE_MOTH_FLUFF)
	allowed_species_list = list(/datum/species/moth)
	color_src = null
	state_prefix = "moth_fluff_"

/datum/sprite_accessory/moth_fluff/plain
	name = "Plain"
	icon_state = "plain"
	color_src = NECKFLUFFCOLORS

/datum/sprite_accessory/moth_fluff/disheveled
	name = "Disheveled"
	icon_state = "disheveled"
	color_src = NECKFLUFFCOLORS

/datum/sprite_accessory/moth_fluff/neat
	name = "Neat"
	icon_state = "neat"
	color_src = NECKFLUFFCOLORS

/datum/sprite_accessory/moth_fluff/punished
	name = "Burnt"
	icon_state = "burnt"

/datum/sprite_accessory/moth_fluff/deathhead
	name = "Deathshead"
	icon_state = "deathhead"

/datum/sprite_accessory/moth_fluff/oakworm
	name = "Oak Worm"
	icon_state = "oakworm"

/datum/sprite_accessory/moth_fluff/jungle
	name = "Jungle"
	icon_state = "jungle"

/datum/sprite_accessory/moth_fluff/shaved
	name = "Shaved"
	icon_state = "shaved"

/datum/sprite_accessory/moth_fluff/brown
	name = "Brown"
	icon_state = "brown"

/datum/sprite_accessory/moth_fluff/feathery
	name = "Feathery"
	icon_state = "feathery"

/datum/sprite_accessory/moth_fluff/rosy
	name = "Rosy"
	icon_state = "rosy"

/datum/sprite_accessory/moth_fluff/plasmafire
	name = "Plasmafire"
	icon_state = "plasmafire"

//Moth Antennae
/datum/sprite_accessory/moth_antennae
	icon = 'icons/mob/species/moth/moth_antennae.dmi'
	feature_id = list(FEATURE_MOTH_ANTENNAE)
	allowed_species_list = list(/datum/species/moth)
	color_src = null
	state_prefix = "moth_antennae_"

/datum/sprite_accessory/moth_antennae/none
	name = "Tucked Away"
	icon_state = null

/datum/sprite_accessory/moth_antennae/plain
	name = "Plain"
	icon_state = "plain"
	color_src = ANTENNAECOLORS

/datum/sprite_accessory/moth_antennae/bent
	name = "Bent"
	icon_state = "bent"
	color_src = ANTENNAECOLORS

/datum/sprite_accessory/moth_antennae/droopy
	name = "Droopy"
	icon_state = "droopy"
	color_src = ANTENNAECOLORS

/datum/sprite_accessory/moth_antennae/punished
	name = "Burnt"
	icon_state = "burnt"

/datum/sprite_accessory/moth_antennae/deathhead
	name = "Deathshead"
	icon_state = "deathhead"

/datum/sprite_accessory/moth_antennae/oakworm
	name = "Oak Worm"
	icon_state = "oakworm"

/datum/sprite_accessory/moth_antennae/jungle
	name = "Jungle"
	icon_state = "jungle"

/datum/sprite_accessory/moth_antennae/brown
	name = "Brown"
	icon_state = "brown"

/datum/sprite_accessory/moth_antennae/feathery
	name = "Feathery"
	icon_state = "feathery"

/datum/sprite_accessory/moth_antennae/rosy
	name = "Rosy"
	icon_state = "rosy"

/datum/sprite_accessory/moth_antennae/plasmafire
	name = "Plasmafire"
	icon_state = "plasmafire"

//Moth head types
/datum/sprite_accessory/moth_head
	icon = 'icons/mob/species/moth/moth_head.dmi'
	feature_id = list(FEATURE_MOTH_HEAD)
	allowed_species_list = list(/datum/species/moth)
	color_src = BODYFLUFFCOLORS
	state_prefix = "moth_head_"

/datum/sprite_accessory/moth_head/flat
	name = "Flat"
	icon_state = null //the default moth head type is flat, so this allows the overlay to be removed in the case of full body prosthetics (fbp)

/datum/sprite_accessory/moth_head/probiscis
	name = "Probiscis"
	icon_state = "probiscis"

/datum/sprite_accessory/moth_head/mandible
	name = "Mandible"
	icon_state = "mandible"

