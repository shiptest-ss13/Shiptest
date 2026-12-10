
/datum/admins/proc/create_mob(mob/user)
	var/static/create_mob_html
	if (!create_mob_html)
		var/mobjs = null
		mobjs = jointext(typesof(/mob), ";")
		create_mob_html = file2text('html/create_object.html')
		create_mob_html = replacetext(create_mob_html, "Create Object", "Create Mob")
		create_mob_html = replacetext(create_mob_html, "null; /* object types */", "\"[mobjs]\"")

	user << browse(create_panel_helper(create_mob_html), "window=create_mob;size=425x475")

/proc/randomize_human(mob/living/carbon/human/H)
	H.gender = pick(MALE, FEMALE)
	H.real_name = random_unique_name(H.gender)
	H.name = H.real_name
	H.underwear = random_underwear(H.gender)
	H.underwear_color = random_color()
	H.skin_tone = random_skin_tone()
	H.dna.blood_type = random_blood_type()
	H.generic_adjective = pick_species_adjective(H)

	// Mutant randomizing, doesn't affect the mob appearance unless it's the specific mutant.
	H.dna.features["mcolor"] = random_short_color()
	H.dna.features["mcolor2"] = random_short_color()
	H.dna.features["ethcolor"] = GLOB.color_list_ethereal[pick(GLOB.color_list_ethereal)]
	H.dna.features[SPECIES_FEATURE_FACE_MARKINGS] = pick(GLOB.mutant_bodypart_list[SPECIES_FEATURE_FACE_MARKINGS])
	H.dna.features[SPECIES_FEATURE_HORNS] = pick(GLOB.mutant_bodypart_list[SPECIES_FEATURE_HORNS])
	H.dna.features[SPECIES_FEATURE_FRILLS] = pick(GLOB.mutant_bodypart_list[SPECIES_FEATURE_FRILLS])
	H.dna.features[SPECIES_FEATURE_SPINES] = pick(GLOB.mutant_bodypart_list[SPECIES_FEATURE_SPINES])
	H.dna.features[SPECIES_FEATURE_BODY_MARKINGS] = pick(GLOB.mutant_bodypart_list[SPECIES_FEATURE_BODY_MARKINGS])
	H.dna.features[SPECIES_FEATURE_MOTH_WINGS] = pick(GLOB.mutant_bodypart_list[SPECIES_FEATURE_MOTH_WINGS])
	H.dna.features[SPECIES_FEATURE_MOTH_ANTENNAE] = pick(GLOB.mutant_bodypart_list[SPECIES_FEATURE_MOTH_ANTENNAE])
	H.dna.features[SPECIES_FEATURE_MOTH_HEAD] = pick(GLOB.mutant_bodypart_list[SPECIES_FEATURE_MOTH_HEAD])
	H.dna.features[SPECIES_FEATURE_MOTH_FLUFF] = pick(GLOB.mutant_bodypart_list[SPECIES_FEATURE_MOTH_FLUFF])
	H.dna.features[SPECIES_FEATURE_SPIDER_LEGS] = pick(GLOB.mutant_bodypart_list[SPECIES_FEATURE_SPIDER_LEGS])
	H.dna.features[SPECIES_FEATURE_SPIDER_SPINNERET] = pick(GLOB.mutant_bodypart_list[SPECIES_FEATURE_SPIDER_SPINNERET])
	H.dna.features[SPECIES_FEATURE_KEPORI_FEATHERS] = pick(GLOB.mutant_bodypart_list[SPECIES_FEATURE_KEPORI_FEATHERS])
	H.dna.features[SPECIES_FEATURE_KEPORI_BODY_FEATHERS] = pick(GLOB.mutant_bodypart_list[SPECIES_FEATURE_KEPORI_BODY_FEATHERS])
	H.dna.features[SPECIES_FEATURE_KEPORI_HEAD_FEATHERS] = pick(GLOB.mutant_bodypart_list[SPECIES_FEATURE_KEPORI_HEAD_FEATHERS])
	H.dna.features[SPECIES_FEATURE_VOX_HEAD_QUILLS] = pick(GLOB.mutant_bodypart_list[SPECIES_FEATURE_VOX_HEAD_QUILLS])
	H.dna.features[SPECIES_FEATURE_VOX_NECK_QUILLS] = pick(GLOB.mutant_bodypart_list[SPECIES_FEATURE_VOX_NECK_QUILLS])
	H.dna.features[SPECIES_FEATURE_ELZU_HORNS] = pick(GLOB.mutant_bodypart_list[SPECIES_FEATURE_ELZU_HORNS])

	H.hairstyle = random_hairstyle(H.gender)
	H.facial_hairstyle = random_facial_hairstyle(H.gender)
	H.hair_color = random_color_natural()
	H.facial_hair_color = H.hair_color
	H.eye_color = random_eye_color()

	H.update_body()
	H.update_hair()
