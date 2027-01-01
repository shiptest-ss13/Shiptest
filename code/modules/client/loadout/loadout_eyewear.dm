/datum/gear/eyewear
	subtype_path = /datum/gear/eyewear
	slot = ITEM_SLOT_EYES
	sort_category = "Eyewear"

//Prescription glasses
/datum/gear/eyewear/glasses
	display_name = "glasses, prescription"
	path = /obj/item/clothing/glasses/regular

/datum/gear/eyewear/glasses/thin
	display_name = "glasses, thin prescription"
	path = /obj/item/clothing/glasses/regular/thin

/datum/gear/eyewear/glasses/pincher
	display_name = "glasses, armless prescription"
	path = /obj/item/clothing/glasses/regular/pincher

/datum/gear/eyewear/glasses/pincher/thin
	display_name = "glasses, armless thin prescription"
	path = /obj/item/clothing/glasses/regular/pincher/thin

/datum/gear/eyewear/glasses/large
	display_name = "glasses, large prescription"
	path = /obj/item/clothing/glasses/regular/circle

/datum/gear/eyewear/glasses/jamjar
	display_name = "glasses, jamjar prescription"
	path = /obj/item/clothing/glasses/regular/jamjar

/datum/gear/eyewear/hipster_glasses
	display_name = "glasses, hipster prescription"
	path = /obj/item/clothing/glasses/regular/hipster
/datum/gear/eyewear/tinted_glasses
	display_name = "glasses, tinted prescription"
	path = /obj/item/clothing/glasses/regular/tinted

//Misc
/datum/gear/eyewear/eyepatch
	display_name = "eyepatch"
	path = /obj/item/clothing/glasses/eyepatch

/datum/gear/eyewear/eyepatch/spawn_item(location, mob/living/carbon/owner)
	var/obj/item/clothing/glasses/eyepatch/patch = ..()
	if(owner.get_eye_scars() & LEFT_EYE_SCAR)
		patch.flip_eyepatch()
	return patch

/datum/gear/eyewear/cheapsuns
	display_name = "cheap sunglasses"
	path = /obj/item/clothing/glasses/cheapsuns

/datum/gear/eyewear/bigsuns
	display_name = "big sunglasses"
	path = /obj/item/clothing/glasses/sunglasses/big

/datum/gear/eyewear/blindfold
	display_name = "blindfold"
	path = /obj/item/clothing/glasses/blindfold

/datum/gear/eyewear/trickblindfold
	display_name = "trick blindfold"
	description = "A blindfold you can still see through."
	path = /obj/item/clothing/glasses/trickblindfold

/datum/gear/eyewear/doubleeyepatch
	display_name = "double eyepatch"
	description = "Two eyepatches at once! Effectively a blindfold, though."
	path = /obj/item/clothing/glasses/blindfold/eyepatch

/datum/gear/eyewear/glasses/cold
	display_name = "cold goggles"
	path = /obj/item/clothing/glasses/cold

/datum/gear/eyewear/glasses/heat
	display_name = "heat goggles"
	path = /obj/item/clothing/glasses/heat

/datum/gear/eyewear/glasses/safety
	display_name = "safety goggles"
	path = /obj/item/clothing/glasses/safety

/datum/gear/eyewear/glasses/orange
	display_name = "orange sunglasses"
	path = /obj/item/clothing/glasses/orange

/datum/gear/eyewear/glasses/red
	display_name = "red glasses"
	path = /obj/item/clothing/glasses/red
