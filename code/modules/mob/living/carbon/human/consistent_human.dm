/mob/living/carbon/human/dummy/consistent/setup_human_dna()
	create_dna()
	return //No randomisation

/mob/living/carbon/human/dummy/consistent/proc/seeded_randomization(seed = 0, species_list = null)
	seed = md5(seed)

	gender = list(MALE, FEMALE)[hex2num(copytext(seed, 1, 2)) % 2 + 1]
	skin_tone = GLOB.skin_tones[hex2num(copytext(seed, 2, 3)) % length(GLOB.skin_tones) + 1]

	hairstyle = GLOB.hairstyles_list[hex2num(copytext(seed, 1, 3)) % length(GLOB.hairstyles_list) + 1]
	facial_hairstyle = GLOB.facial_hairstyles_list[hex2num(copytext(seed, 3, 6)) % length(GLOB.facial_hairstyles_list) + 1]

	hair_color = color_natural_from_seed(copytext(seed, 1, 6))
	facial_hair_color = hair_color
	eye_color = color_from_seed(copytext(seed, 3, 9))

	dna.features["mcolor"] = color_from_seed(copytext(seed, 1, 9))
	dna.features["mcolor2"] = color_from_seed(copytext(seed, 2, 10))
	dna.features["ethcolor"] = color_from_seed(copytext(seed, 3, 11))

	dna.features[SPECIES_FEATURE_FACE_MARKINGS] = GLOB.mutant_bodypart_list[SPECIES_FEATURE_FACE_MARKINGS[hex2num(copytext(seed, 3, 4)) % length(GLOB.mutant_bodypart_list[SPECIES_FEATURE_FACE_MARKINGS]) + 1]]
	dna.features[SPECIES_FEATURE_HORNS] = GLOB.mutant_bodypart_list[SPECIES_FEATURE_HORNS[hex2num(copytext(seed, 4, 5)) % length(GLOB.mutant_bodypart_list[SPECIES_FEATURE_HORNS]) + 1]]
	dna.features[SPECIES_FEATURE_FRILLS] = GLOB.mutant_bodypart_list[SPECIES_FEATURE_FRILLS[hex2num(copytext(seed, 5, 6)) % length(GLOB.mutant_bodypart_list[SPECIES_FEATURE_FRILLS]) + 1]]
	dna.features[SPECIES_FEATURE_SPINES] = GLOB.mutant_bodypart_list[SPECIES_FEATURE_SPINES[hex2num(copytext(seed, 6, 7)) % length(GLOB.mutant_bodypart_list[SPECIES_FEATURE_SPINES]) + 1]]
	dna.features[SPECIES_FEATURE_BODY_MARKINGS] = GLOB.mutant_bodypart_list[SPECIES_FEATURE_BODY_MARKINGS[hex2num(copytext(seed, 7, 8)) % length(GLOB.mutant_bodypart_list[SPECIES_FEATURE_BODY_MARKINGS]) + 1]]
	dna.features[SPECIES_FEATURE_MOTH_WINGS] = GLOB.mutant_bodypart_list[SPECIES_FEATURE_MOTH_WINGS[hex2num(copytext(seed, 8, 9)) % length(GLOB.mutant_bodypart_list[SPECIES_FEATURE_MOTH_WINGS]) + 1]]
	dna.features[SPECIES_FEATURE_MOTH_ANTENNAE] = GLOB.mutant_bodypart_list[SPECIES_FEATURE_MOTH_ANTENNAE[hex2num(copytext(seed, 8, 9)) % length(GLOB.mutant_bodypart_list[SPECIES_FEATURE_MOTH_ANTENNAE]) + 1]]
	dna.features[SPECIES_FEATURE_MOTH_HEAD] = GLOB.mutant_bodypart_list[SPECIES_FEATURE_MOTH_HEAD[hex2num(copytext(seed, 8, 9)) % length(GLOB.mutant_bodypart_list[SPECIES_FEATURE_MOTH_HEAD]) + 1]]
	dna.features[SPECIES_FEATURE_MOTH_FLUFF] = GLOB.mutant_bodypart_list[SPECIES_FEATURE_MOTH_FLUFF[hex2num(copytext(seed, 9, 10)) % length(GLOB.mutant_bodypart_list[SPECIES_FEATURE_MOTH_FLUFF]) + 1]]
	dna.features[SPECIES_FEATURE_SPIDER_LEGS] = GLOB.mutant_bodypart_list[SPECIES_FEATURE_SPIDER_LEGS[hex2num(copytext(seed, 10, 11)) % length(GLOB.mutant_bodypart_list[SPECIES_FEATURE_SPIDER_LEGS]) + 1]]
	dna.features[SPECIES_FEATURE_SPIDER_SPINNERET] = GLOB.mutant_bodypart_list[SPECIES_FEATURE_SPIDER_SPINNERET[hex2num(copytext(seed, 11, 12)) % length(GLOB.mutant_bodypart_list[SPECIES_FEATURE_SPIDER_SPINNERET]) + 1]]
	dna.features[SPECIES_FEATURE_KEPORI_FEATHERS] = GLOB.mutant_bodypart_list[SPECIES_FEATURE_KEPORI_FEATHERS[hex2num(copytext(seed, 12, 13)) % length(GLOB.mutant_bodypart_list[SPECIES_FEATURE_KEPORI_FEATHERS]) + 1]]
	dna.features[SPECIES_FEATURE_KEPORI_BODY_FEATHERS] = GLOB.mutant_bodypart_list[SPECIES_FEATURE_KEPORI_BODY_FEATHERS[hex2num(copytext(seed, 13, 14)) % length(GLOB.mutant_bodypart_list[SPECIES_FEATURE_KEPORI_BODY_FEATHERS]) + 1]]
	dna.features[SPECIES_FEATURE_KEPORI_HEAD_FEATHERS] = GLOB.mutant_bodypart_list[SPECIES_FEATURE_KEPORI_HEAD_FEATHERS[hex2num(copytext(seed, 13, 14)) % length(GLOB.mutant_bodypart_list[SPECIES_FEATURE_KEPORI_HEAD_FEATHERS]) + 1]]
	dna.features[SPECIES_FEATURE_VOX_HEAD_QUILLS] = GLOB.mutant_bodypart_list[SPECIES_FEATURE_VOX_HEAD_QUILLS[hex2num(copytext(seed, 14, 15)) % length(GLOB.mutant_bodypart_list[SPECIES_FEATURE_VOX_HEAD_QUILLS]) + 1]]
	dna.features[SPECIES_FEATURE_VOX_NECK_QUILLS] = GLOB.mutant_bodypart_list[SPECIES_FEATURE_VOX_NECK_QUILLS[hex2num(copytext(seed, 15, 16)) % length(GLOB.mutant_bodypart_list[SPECIES_FEATURE_VOX_NECK_QUILLS]) + 1]]
	dna.features[SPECIES_FEATURE_ELZU_HORNS] = GLOB.mutant_bodypart_list[SPECIES_FEATURE_ELZU_HORNS[hex2num(copytext(seed, 16, 17)) % length(GLOB.mutant_bodypart_list[SPECIES_FEATURE_ELZU_HORNS]) + 1]]
	dna.features[SPECIES_FEATURE_IPC_CHASSIS] = GLOB.mutant_bodypart_list[SPECIES_FEATURE_IPC_CHASSIS[hex2num(copytext(seed, 18, 19)) % length(GLOB.mutant_bodypart_list[SPECIES_FEATURE_IPC_CHASSIS]) + 1]]
	dna.features[SPECIES_FEATURE_IPC_SCREEN] = GLOB.mutant_bodypart_list[SPECIES_FEATURE_IPC_SCREEN[hex2num(copytext(seed, 19, 20)) % length(GLOB.mutant_bodypart_list[SPECIES_FEATURE_IPC_SCREEN]) + 1]]

	if(!species_list)
		species_list = GLOB.species_list

	var/species = species_list[hex2num(copytext(seed, 3, 4)) % length(species_list) + 1]
	set_species(species)
