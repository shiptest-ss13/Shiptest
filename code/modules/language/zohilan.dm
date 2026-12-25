/datum/language/zohil_kalixcian
	name = "Zohilan"
	desc = "A Kalixcian language commonly spoken in the Zohil Explorat and its former colonies, notably in the Maxin system. Speakers of other Kalixcian languages often find it difficult to pronounce."
	speech_verb = "hisses"
	ask_verb = "hisses"
	exclaim_verb = "roars"
	sing_verb = "sings"
	key = "z"
	flags = TONGUELESS_SPEECH | LANGUAGE_HIDE_ICON_IF_NOT_UNDERSTOOD | ROUNDSTART_LANGUAGE | NO_HISS
	space_chance = 12
	sentence_chance = 0
	between_word_sentence_chance = 10
	between_word_space_chance = 50
	additional_syllable_low = -1
	additional_syllable_high = 2
	syllables = list(
		"zah", "az", "zeh", "ez", "zie", "iz", "zou", "ozh", "zu", "uz", "zs", "sz",
		"hah", "ah", "heh", "eh", "hie", "ih", "hou", "ohm", "hu", "uh", "hs", "sh",
		"lah", "al", "leh", "el", "lie", "il", "lou", "ole", "lu", "ul", "ls", "sl",
		"kah", "ak", "keh", "eek", "kie", "ik", "kou", "okh", "kue", "uke", "ksh", "skh",
		"sah", "as", "seh", "eas", "sie", "is", "sou", "osu", "sue", "us", "ss", "ss",
		"rah", "ar", "reh", "err", "rie", "ir", "roe", "ore", "rue", "ur", "rs", "sr",
		"a",  "a",  "e",  "e",  "i",  "i",  "o",  "o",  "u",  "u",  "s",  "s"
	)
	special_characters = list("'")
	special_character_chance = 20
	icon_state = "clip_kalixcian"
	default_priority = 80
	mutual_understanding = list(
		/datum/language/gezena_kalixcian = 70,
	)
