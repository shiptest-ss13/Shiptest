/obj/machinery/vending/snack
	name = "\improper Snack Vending Machine"
	desc = "A snack machine, you don't recognize the manufacturer."
	product_slogans = "Authentic snacks from Riso-Teceti, CLIP and more!;Too busy to cook? We've got you covered."
	product_ads = "The healthiest!;Award-winning chocolate bars!;Mmm! So good!;Have a snack.;Snacks are good for you!;Best quality snacks!;We love chocolate!;Try our new jerky!"
	icon_state = "snack"
	light_mask = "snack-light-mask"
	products = list(
		/obj/item/food/spacetwinkie = 6,
		/obj/item/food/gummycarps = 6,
		/obj/item/food/candy = 6,
		/obj/item/food/chips = 6,
		/obj/item/food/channeler_meats = 6,
		/obj/item/food/no_raisin = 6,
		/obj/item/reagent_containers/food/drinks/dry_ramen = 3,
		/obj/item/food/energybar = 6,
		/obj/item/food/syndicake = 6,
		/obj/item/food/reti = 6,
		/obj/item/food/lifosa = 6,
		/obj/item/food/dote = 6,
		/obj/item/storage/box/bubblegum = 6,
	)
	refill_canister = /obj/item/vending_refill/snack
	canload_access_list = list(ACCESS_KITCHEN)
	default_price = 5
	extra_price = 10
	input_display_header = "Chef's Food Selection"

/obj/item/vending_refill/snack
	machine_name = "Snack Machine Refill"

/obj/machinery/vending/snack/blue
	icon_state = "snackblue"

/obj/machinery/vending/snack/orange
	icon_state = "snackorange"

/obj/machinery/vending/snack/green
	icon_state = "snackgreen"

/obj/machinery/vending/snack/teal
	icon_state = "snackteal"
