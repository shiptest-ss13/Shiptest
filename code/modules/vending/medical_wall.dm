/obj/machinery/vending/wallmed
	name = "\improper OutpostMed"
	desc = "A vending machine filled with medical supplies, provided to you free of charge by the Outpost Authority."
	icon_state = "wallmed"
	icon_deny = "wallmed-deny"
	density = FALSE
	product_ads = "Dr. Pills approved!;Only the finest for the frontier.;Need a pick-me-up?.;Lanchester sourced equipment.;Don't be a fool. Plus yourself up.;Don't you want some?;Ping!"
	armor = list("melee" = 100, "bullet" = 100, "laser" = 100, "energy" = 100, "bomb" = 0, "bio" = 0, "rad" = 0, "fire" = 100, "acid" = 50)
	resistance_flags = FIRE_PROOF
	refill_canister = /obj/item/vending_refill/wallmed
	default_price = 50
	extra_price = 100
	tiltable = FALSE
	restock_hourly = TRUE
	light_mask = "wallmed-light-mask"

	//holy fucking shit we gotta split these up into different machines. DM me if you want like 20 dollars for a few sprites and We can make it happen.
	products = list(
		/obj/item/stack/medical/gauze = 8,
		/obj/item/stack/medical/splint = 8,
		/obj/item/stack/medical/bruise_pack = 8,
		/obj/item/stack/medical/ointment = 8,
		/obj/item/stack/medical/bone_gel = 8,
		/obj/item/stack/sticky_tape/surgical = 8,
		/obj/item/inhaler/medical = 5,
		/obj/item/storage/pill_bottle/licarb = 4,
		/obj/item/storage/pill_bottle/charcoal/less = 2,
		/obj/item/storage/pill_bottle/sydrin = 2,
		/obj/item/reagent_containers/syringe/stasis = 4,
		/obj/item/reagent_containers/syringe/antibiotic = 4,
		/obj/item/shock_blanket/emergency = 2,
		/obj/item/temperature_pack/cold = 1,
		/obj/item/temperature_pack/heat = 1,
		/obj/item/shock_blanket = 3,
		/obj/item/temperature_pack/cold = 2,
		/obj/item/temperature_pack/heat = 2,
		/obj/item/storage/pill_bottle/placebatol = 10,
		/obj/item/reagent_containers/inhaler_canister/placebatol = 10,
		/obj/item/reagent_containers/inhaler_canister/salbutamol = 10,
	)
	premium = list(
		/obj/item/reagent_containers/medigel/hadrakine = 3,
		/obj/item/reagent_containers/medigel/quardexane = 3,
		/obj/item/storage/pill_bottle/stardrop = 5,
		/obj/item/storage/pill_bottle/rcyte = 5,
		/obj/item/reagent_containers/inhaler_canister/sting = 5,
	)

/obj/item/vending_refill/wallmed
	machine_name = "OutpostMed"
	icon_state = "refill_medical"
