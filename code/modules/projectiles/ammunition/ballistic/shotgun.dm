// Shotgun

/obj/item/ammo_casing/shotgun
	name = "shotgun slug"
	desc = "A 12-gauge lead slug."
	icon_state = "slug"
	caliber = "12ga"
	custom_materials = list(/datum/material/iron=4000)
	projectile_type = /obj/projectile/bullet/slug
	stack_size = 8 //Make sure this matches max_ammo variable on prefilled stacks (magazine/ammo_stack/prefilled)

	bounce_sfx_override = 'sound/weapons/gun/general/bulletcasing_shotgun_bounce.ogg'

	wear_modifier = 0.5

/obj/item/ammo_casing/shotgun/update_icon_state()
	icon_state = "[initial(icon_state)][BB ? "" : "-spent"]"
	return ..()

/obj/item/ammo_casing/shotgun/buckshot
	name = "buckshot shell"
	desc = "A 12-gauge buckshot shell."
	icon_state = "buckshot"
	projectile_type = /obj/projectile/bullet/pellet/buckshot
	pellets = 8
	variance = 25

	wear_modifier = 1

/obj/item/ammo_casing/shotgun/beanbag
	name = "beanbag slug"
	desc = "A weak beanbag slug for riot control."
	icon_state = "beanbag"
	custom_materials = list(/datum/material/iron=250)
	projectile_type = /obj/projectile/bullet/slug/beanbag

/obj/item/ammo_casing/shotgun/rubbershot
	name = "rubber shot"
	desc = "A shotgun casing filled with densely-packed rubber balls, used to incapacitate crowds from a distance."
	icon_state = "rubber"
	projectile_type = /obj/projectile/bullet/pellet/rubbershot
	pellets = 8
	variance = 25
	custom_materials = list(/datum/material/iron=4000)

	wear_modifier = 1

/obj/item/ammo_casing/shotgun/incendiary
	name = "incendiary slug"
	desc = "An incendiary-coated shotgun slug."
	icon_state = "incendiary"
	projectile_type = /obj/projectile/bullet/incendiary/shotgun

/obj/item/ammo_casing/shotgun/blank
	name = "blank shell"
	desc = "A shell packed with powder but no projectile."
	icon_state = "blank"
	projectile_type = /obj/projectile/bullet/pellet/blank
	wear_modifier = 0.1
	custom_materials = list(/datum/material/iron=250)

/obj/item/ammo_casing/shotgun/improvised
	name = "surplus buckshot shell"
	desc = "A makeshift shotgun shell with multiple small pellets made out of metal shards."
	icon_state = "improvised"
	projectile_type = /obj/projectile/bullet/pellet/improvised
	custom_materials = list(/datum/material/iron=250)
	pellets = 10
	variance = 25

	wear_modifier = 1

/obj/item/ammo_casing/shotgun/incapacitate
	name = "custom incapacitating shot"
	desc = "A shotgun casing filled with... something. Used to incapacitate targets."
	icon_state = "bounty"
	projectile_type = /obj/projectile/bullet/pellet/rubbershot/incapacitate
	pellets = 12//double the pellets, but half the stun power of each, which makes this best for just dumping right in someone's face.
	variance = 25
	custom_materials = list(/datum/material/iron=4000)

/obj/item/ammo_casing/shotgun/stunslug
	name = "taser slug"
	desc = "A stunning taser slug."
	icon_state = "taser"
	projectile_type = /obj/projectile/bullet/slug/stun
	custom_materials = list(/datum/material/iron=250)

/obj/item/ammo_casing/shotgun/dart
	name = "shotgun dart"
	desc = "A dart for use in shotguns. Can be injected with up to ten units of any chemical."
	icon_state = "dart"
	projectile_type = /obj/projectile/bullet/dart
	var/reagent_amount = 10

/obj/item/ammo_casing/shotgun/dart/Initialize()
	. = ..()
	create_reagents(reagent_amount, OPENCONTAINER)

/obj/item/ammo_casing/shotgun/dart/attackby()
	return

/obj/item/ammo_casing/shotgun/dart/bioterror
	desc = "A shotgun dart filled with deadly toxins."

/obj/item/ammo_casing/shotgun/dart/bioterror/Initialize()
	. = ..()
	reagents.add_reagent(/datum/reagent/consumable/ethanol/neurotoxin, 6)
	reagents.add_reagent(/datum/reagent/toxin/spore, 6)
	reagents.add_reagent(/datum/reagent/toxin/mutetoxin, 6) //;HELP OPS IN MAINT
	reagents.add_reagent(/datum/reagent/toxin/coniine, 6)
	reagents.add_reagent(/datum/reagent/toxin/sodium_thiopental, 6)

/*
		Tech Shells
*/

/obj/item/ammo_casing/shotgun/techshell
	name = "unloaded technological shell"
	desc = "A high-tech shotgun shell which can be loaded with materials to produce unique effects."
	icon_state = "techblank"
	projectile_type = null

/obj/item/ammo_casing/shotgun/dragonsbreath
	name = "dragonsbreath shell"
	desc = "A shotgun shell which fires a spread of incendiary pellets."
	icon_state = "dragonsbreath"
	projectile_type = /obj/projectile/bullet/incendiary/shotgun/dragonsbreath
	pellets = 8
	variance = 45

	wear_modifier = 4

/obj/item/ammo_casing/shotgun/meteorslug
	name = "meteorslug shell"
	desc = "A shotgun shell rigged with CMC technology, which launches a massive slug when fired."
	icon_state = "meteor"
	projectile_type = /obj/projectile/bullet/slug/meteor

	wear_modifier = 4

/obj/item/ammo_casing/shotgun/frag12
	name = "FRAG-12 slug"
	desc = "A high explosive breaching round for a 12 gauge shotgun."
	icon_state = "frag12"
	projectile_type = /obj/projectile/bullet/slug/frag12

	wear_modifier = 4

/obj/item/ammo_casing/shotgun/ion
	name = "ion shell"
	desc = "An advanced shotgun shell which uses a micro laser to focus the effects of an EMP reaction to produce an effect similar to a standard ion rifle. \
	The more uncontrolled nature of the reaction causes the pulse to spread into multiple individually weaker bolts."
	icon_state = "ion"
	projectile_type = /obj/projectile/ion/weak
	pellets = 8
	variance = 25

	wear_modifier = 4

/obj/item/ammo_casing/shotgun/pulseslug
	name = "pulse slug"
	desc = "A delicate device which can be loaded into a shotgun. The primer acts as a button which triggers the gain medium and fires a powerful \
	energy blast. While the heat and power drain limit it to one use, it can still allow an operator to engage targets that ballistic ammunition \
	would have difficulty with."
	icon_state = "pulse"
	projectile_type = /obj/projectile/beam/pulse/shotgun

	wear_modifier = 2

/obj/item/ammo_casing/shotgun/buckshot/twobore
	autowiki_hidden = TRUE //twobore only, admeme i think?
	name = "two-bore shell"
	desc = "A massive fucking two-bore shell."
	caliber = "twobore"
	projectile_type = /obj/projectile/bullet/pellet/buckshot/twobore
	pellets = 6
	variance = 20
	transform = matrix(2, 0, 0, 0, 2, 0)

	wear_modifier = 1

/obj/item/ammo_casing/shotgun/buckshot/fourbore
	autowiki_hidden = TRUE
	name = "four-bore shell"
	desc = "A massive four-bore shell."
	icon_state = "fourbore"
	caliber = "fourbore"
	projectile_type = /obj/projectile/bullet/pellet/fourbore
	pellets = 8
	variance = 20
	transform = matrix(1, 0, 0, 0, 1, 0)

	wear_modifier = 1

/obj/item/ammo_casing/shotgun/fourbore
	autowiki_hidden = TRUE
	name = "four-bore shotgun slug"
	desc = "A hefty four-bore lead-steel alloyed slug capable of wrecking a ship's engine with one round."
	icon_state = "fourboreslug"
	caliber = "fourbore"
	custom_materials = list(/datum/material/iron=4000)
	projectile_type = /obj/projectile/bullet/slug/fourbore
	transform = matrix(1, 0, 0, 0, 1, 0)


	wear_modifier = 1

/obj/item/ammo_casing/shotgun/buckshot/fourbore/shrapnel
	autowiki_hidden = TRUE
	name = "four-bore shrapnel shell"
	desc = "A four-bore shrapnel shell. Rated for extreme close quarters environments. Use on soft-body targets only."
	icon_state = "fourboreshrapnel"
	caliber = "fourbore"
	projectile_type = /obj/projectile/bullet/pellet/fourbore/shrapnel
	pellets = 16
	variance = 30
	transform = matrix(1, 0, 0, 0, 1, 0)


	wear_modifier = 1

/obj/item/ammo_casing/shotgun/fourbore/flashbang
	autowiki_hidden = TRUE
	name = "four-bore flashbang shell"
	desc = "A four-bore flashbang shell. Often utilized by SWAT breaching teams to quickly clear a room."
	icon_state = "fourboreflashbang"
	caliber = "fourbore"
	custom_materials = list(/datum/material/iron=4000)
	projectile_type = /obj/projectile/bullet/slug/fourbore/flashbang
	transform = matrix(1, 0, 0, 0, 1, 0)


	wear_modifier = 1

/obj/item/ammo_casing/shotgun/fourbore/teargas
	autowiki_hidden = TRUE
	name = "four-bore teargas shell"
	desc = "A four-bore teargas shell. Commonly seen in riot suppression and control. However, it is not uncommon to see them used by policing forces to dissipate a rowdy croud."
	icon_state = "fourboreteargas"
	caliber = "fourbore"
	custom_materials = list(/datum/material/iron=4000)
	projectile_type = /obj/projectile/bullet/slug/fourbore/teargas
	transform = matrix(1, 0, 0, 0, 1, 0)


	wear_modifier = 1

/obj/item/ammo_casing/needle
	name = "5.8x42mm needle flechette shell"
	desc = "A 5.8x42mm needle flechette shell."
	icon_state = "needleround"
	projectile_type = /obj/projectile/bullet/slug/needle
	pellets = 4
	variance = 7
	stack_size = 20
	caliber = "needle"
	wear_modifier = 1

/obj/item/ammo_casing/thorn
	name = "5.8x20mm thorn flechette shell"
	desc = "A 5.8x20mm thorn flechette shell."
	icon_state = "thornround"
	pellets = 4
	projectile_type = /obj/projectile/bullet/slug/thorn
	variance = 10
	stack_size = 25
	caliber = "thorn"

	wear_modifier = 1

/obj/item/ammo_casing/nail
	name = "7x55mm nail flechette shell"
	desc = "A 7x55mm nail flechette shell."
	icon_state = "nailround"
	pellets = 3
	projectile_type = /obj/projectile/bullet/slug/nail
	variance = 5
	stack_size = 15
	caliber = "nail"

	wear_modifier = 1
