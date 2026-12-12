//Rachnid mutantparts

//Start legs

/datum/sprite_accessory/spider_legs
	icon = 'icons/mob/species/rachnid/spider_legs.dmi'
	feature_id = list(FEATURE_SPIDER_LEGS)
	allowed_species_list = list(/datum/species/spider)
	color_src = null
	secondary_color_overlay = TRUE
	state_prefix = "spider_legs_"

/datum/sprite_accessory/spider_legs/carapace
	name = "Carapace"
	icon_state = "carapace"

//Start spinner

/datum/sprite_accessory/spider_spinneret
	icon = 'icons/mob/species/rachnid/spider_spinneret.dmi'
	feature_id = list(FEATURE_SPIDER_SPINNERET)
	allowed_species_list = list(/datum/species/spider)
	color_src = MUTCOLORS
	secondary_color_overlay = TRUE
	state_prefix = "spider_spinneret_"

/datum/sprite_accessory/spider_spinneret/spikecore
	name = "Spikecore"
	icon_state = "spikecore"

/datum/sprite_accessory/spider_spinneret/cerberus
	name = "Cerberus"
	icon_state = "cerberus"

/datum/sprite_accessory/spider_spinneret/queen
	name = "Queen"
	icon_state = "queen"

/datum/sprite_accessory/spider_spinneret/folds
	name = "Folds"
	icon_state = "folds"
	secondary_color_overlay = FALSE

/datum/sprite_accessory/spider_spinneret/prongs
	name = "Prongs"
	icon_state = "prongs"
