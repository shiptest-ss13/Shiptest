/obj/item/reagent_containers/chem_pack
	name = "intravenous medicine bag"
	desc = "A plastic pressure bag, or 'chem pack', for IV administration of drugs. It is fitted with a thermosealing strip."
	icon = 'icons/obj/bloodpack.dmi'
	icon_state = "chempack"
	volume = 100
	reagent_flags = OPENCONTAINER
	spillable = TRUE
	obj_flags = UNIQUE_RENAME
	resistance_flags = ACID_PROOF
	fill_icon_thresholds = list(10, 20, 30, 40, 50, 60, 70, 80, 90, 100)
	custom_materials = list(/datum/material/plastic = 600)
	var/sealed = FALSE

/obj/item/reagent_containers/chem_pack/AltClick(mob/living/user)
	if(user.canUseTopic(src, BE_CLOSE, NO_DEXTERITY) && !sealed)
		if(iscarbon(user) && (HAS_TRAIT(user, TRAIT_CLUMSY) && prob(50)))
			to_chat(user, span_warning("Uh... whoops! You accidentally spill the content of the bag onto yourself."))
			SplashReagents(user)
			return

		reagents.flags = NONE
		reagent_flags = DRAWABLE | INJECTABLE //To allow for sabotage or usage without an IV stand.
		reagents.flags = reagent_flags
		spillable = FALSE
		sealed = TRUE
		to_chat(user, span_notice("You seal the bag."))

/obj/item/reagent_containers/chem_pack/examine()
	. = ..()
	if(sealed)
		. += span_notice("The bag is sealed shut.")
	else
		. += span_notice("Alt-click to seal it.")


/obj/item/reagent_containers/chem_pack/attack_self(mob/user)
	if(sealed)
		return
	..()

/obj/item/reagent_containers/chem_pack/dimorlin
	name = "dimorlin mixture bag"
	desc = "A plastic pressure bag filled with a semi-safe mixture of Dimorlin and Saline-Glucose, for surgical usage."
	list_reagents = list(/datum/reagent/medicine/painkiller/dimorlin = 20, /datum/reagent/medicine/salglu_solution = 80)
	sealed = TRUE

/obj/item/reagent_containers/chem_pack/anesthetic
	name = "surgical anesthetic bag"
	desc = "A plastic pressure bag filled with Dexacaine, a powerful, fast acting anesthetic for surgical usage. A label reads: Recommended feed rate: 0.1u."
	list_reagents = list(/datum/reagent/medicine/surgical_anesthetic = 100)
	sealed = TRUE
