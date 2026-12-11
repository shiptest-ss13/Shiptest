/datum/species/lizard
	// Reptilian humanoids with scaled skin and tails.
	name = "\improper Sarathi"
	id = SPECIES_SARATHI
	default_color = "00FF00"
	species_age_max = 175
	species_traits = list(MUTCOLORS, LIPS, EMOTE_OVERLAY, MUTCOLORS_SECONDARY)
	inherent_biotypes = MOB_ORGANIC|MOB_HUMANOID|MOB_REPTILE
	mutant_bodyparts = list(\
		FEATURE_FACE_MARKINGS,
		FEATURE_FRILLS,
		FEATURE_HORNS,
		FEATURE_SPINES,
		FEATURE_BODY_MARKINGS,
	)
	coldmod = 1.5
	heatmod = 0.67
	default_features = list(\
		FEATURE_MUTANT_COLOR = "0F0",
		FEATURE_FACE_MARKINGS = "None",
		FEATURE_HORNS = "None",
		FEATURE_FRILLS = "None",
		FEATURE_SPINES = "None",
		FEATURE_BODY_MARKINGS = "None",
	)
	changesource_flags = MIRROR_BADMIN | WABBAJACK | MIRROR_PRIDE | MIRROR_MAGIC | RACE_SWAP | ERT_SPAWN
	attack_verb = "slash"
	attack_sound = 'sound/weapons/slash.ogg'
	miss_sound = 'sound/weapons/slashmiss.ogg'
	skinned_type = /obj/item/stack/sheet/animalhide/lizard
	exotic_bloodtype = "L"
	disliked_food = GRAIN | DAIRY | CLOTH | GROSS
	liked_food = GORE | MEAT | EGG
	deathsound = 'sound/voice/lizard/deathsound.ogg'
	wings_icons = list("Dragon")
	species_language_holder = /datum/language_holder/lizard
	blush_color = COLOR_BLUSH_TEAL

	species_organs = list(
		ORGAN_SLOT_BRAIN = /obj/item/organ/brain,
		ORGAN_SLOT_HEART = /obj/item/organ/heart,
		ORGAN_SLOT_LUNGS = /obj/item/organ/lungs,
		ORGAN_SLOT_EYES = /obj/item/organ/eyes/lizard,
		ORGAN_SLOT_EARS = /obj/item/organ/ears,
		ORGAN_SLOT_TONGUE = /obj/item/organ/tongue/lizard,
		ORGAN_SLOT_LIVER = /obj/item/organ/liver,
		ORGAN_SLOT_STOMACH = /obj/item/organ/stomach,
		ORGAN_SLOT_APPENDIX = /obj/item/organ/appendix,
	)

	species_limbs = list(
		BODY_ZONE_CHEST = /obj/item/bodypart/chest/lizard,
		BODY_ZONE_HEAD = /obj/item/bodypart/head/lizard,
		BODY_ZONE_L_ARM = /obj/item/bodypart/l_arm/lizard,
		BODY_ZONE_R_ARM = /obj/item/bodypart/r_arm/lizard,
		BODY_ZONE_L_LEG = /obj/item/bodypart/leg/left/lizard/digitigrade,
		BODY_ZONE_R_LEG = /obj/item/bodypart/leg/right/lizard/digitigrade,
		BODY_ZONE_TAIL = /obj/item/bodypart/tail/lizard,
	)

	prosthetic_style = /datum/sprite_accessory/body/prosthetic/sarathi

	/// Sarathi regulate their temperature inefficiently and are therefore more susceptible to temperature change.
	bodytemp_heat_divisor = LIZARD_BODYTEMP_HEAT_DIVISOR
	bodytemp_cold_divisor = LIZARD_BODYTEMP_COLD_DIVISOR
	bodytemp_autorecovery_divisor = LIZARD_BODYTEMP_AUTORECOVERY_DIVISOR

	// Sarathi are mesothermic and can tolerate a greater temperature range than humans
	bodytemp_heat_damage_limit = HUMAN_BODYTEMP_HEAT_DAMAGE_LIMIT + 30
	bodytemp_cold_damage_limit = HUMAN_BODYTEMP_COLD_DAMAGE_LIMIT - 10
	max_temp_comfortable = HUMAN_BODYTEMP_NORMAL + 20
	min_temp_comfortable = HUMAN_BODYTEMP_NORMAL
	loreblurb = "The Sarathi are a mesothermic reptilian species originating from the planet Kalixcis, where they evolved alongside the Elzuosa. Kalixcian culture places little importance on blood-bonds, and those from it tend to consider their family anyone they are sufficiently close to, and choose their own names."

	ass_image = 'icons/ass/asslizard.png'
	var/datum/action/cooldown/liz_lighter/internal_lighter

/datum/species/lizard/on_species_loss(mob/living/carbon/C)
	if(internal_lighter)
		internal_lighter.Remove(C)
	..()

/datum/species/lizard/on_species_gain(mob/living/carbon/C, datum/species/old_species)
	..()
	if(ishuman(C))
		internal_lighter = new
		internal_lighter.Grant(C)

/datum/action/cooldown/liz_lighter
	name = "Ignite"
	desc = "Exhale a small flame from your mouth."
	check_flags = AB_CHECK_CONSCIOUS
	button_icon_state = "fire"
	icon_icon = 'icons/effects/fire.dmi'
	background_icon_state = "bg_alien"
	cooldown_time = 3 MINUTES


/datum/action/cooldown/liz_lighter/Trigger(trigger_flags)
	if(!..())
		return FALSE
	var/mob/living/carbon/human/human_owner = owner
	// Mouth covering check, has to be here or players won't get the prompt to remove their mask
	if(human_owner.wear_mask || (human_owner.head && human_owner.head.flags_inv & HIDEFACE))
		to_chat(human_owner, span_warning("Your mouth is covered. You can't ignite a flame."))
		return FALSE
	var/obj/item/lighter/liz/lighter = new(human_owner)
	if(human_owner.put_in_hands(lighter))
		human_owner.update_action_buttons_icon()
		human_owner.visible_message(message = span_notice("[human_owner] ignites a small flame in [human_owner.p_their()] mouth!"), self_message = span_usernotice("You ignite a small flame in your mouth."))
		StartCooldownSelf()
		return TRUE
	else
		qdel(lighter)
		to_chat(human_owner, span_warning("You don't have any free hands to direct your fire."))
		return FALSE

/datum/species/lizard/random_name(gender,unique,lastname)
	if(unique)
		return random_unique_lizard_name(gender)

	var/randname = lizard_name(gender)

	if(lastname)
		randname += " [lastname]"

	return randname
