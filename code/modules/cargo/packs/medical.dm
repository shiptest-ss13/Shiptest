/datum/supply_pack/medical
	category = "Medical"
	crate_type = /obj/structure/closet/crate/medical

/*
		First aid kits
*/

/datum/supply_pack/medical/analyzer
	name = "Health Analyzer"
	desc = "An order for a single basic health analyzer."
	cost = 125
	contains = list(/obj/item/healthanalyzer)

/datum/supply_pack/medical/firstaid_single
	name = "First Aid Kit Single-Pack"
	desc = "Contains one first aid kit for healing most types of wounds."
	cost = 400
	contains = list(/obj/item/storage/firstaid/regular)

/datum/supply_pack/medical/firstaidbruises_single
	name = "Bruise Treatment Kit Single-Pack"
	desc = "Contains one first aid kit focused on healing bruises and broken bones."
	cost = 500
	contains = list(/obj/item/storage/firstaid/brute)

/datum/supply_pack/medical/firstaidburns_single
	name = "Burn Treatment Kit Single-Pack"
	desc = "Contains one first aid kit focused on healing severe burns."
	cost = 500
	contains = list(/obj/item/storage/firstaid/fire)

/datum/supply_pack/medical/firstaidoxygen_single
	name = "Oxygen Deprivation Kit Single-Pack"
	desc = "Contains one first aid kit focused on helping oxygen deprivation victims."
	cost = 500
	contains = list(/obj/item/storage/firstaid/o2)

/datum/supply_pack/medical/firstaidtoxins_single
	name = "Toxin Treatment Kit Single-Pack"
	desc = "Contains one first aid kit focused on healing damage dealt by heavy toxins."
	cost = 500
	contains = list(/obj/item/storage/firstaid/toxin)

/datum/supply_pack/medical/firstaid_rad_single
	name = "Radiation Treatment Kit Single-Pack"
	desc = "Contains one first aid kit focused on reducing the damage done by radiation."
	cost = 500
	contains = list(/obj/item/storage/firstaid/radiation)

/datum/supply_pack/medical/firstaidroumain_single
	name = "Roumain Medical Kit Single-Pack"
	desc = "Contains one first aid kit filled with natural medicine commonly used by the Saint-Roumain Militia."
	cost = 400
	contains = list(/obj/item/storage/firstaid/roumain)
	faction = /datum/faction/srm
	faction_discount = 10

/datum/supply_pack/medical/advancedfirstaid
	name = "Advanced First Aid Kit Single-Pack"
	desc = "Contains one advanced first aid kit, with treatment options for advanced and severe injuries."
	cost = 600
	contains = list(/obj/item/storage/firstaid/advanced)

/datum/supply_pack/medical/salbutamol_canister
	name = "Salbutamol Inhaler Canister Single-Pack"
	desc = "Contains one inhaler canister filled with aerosolized salbutamol, a potent bronchodilator."
	cost = 100
	contains = list(/obj/item/reagent_containers/inhaler_canister/salbutamol)

/*
		Tools
*/

/datum/supply_pack/medical/painkillers
	name = "Painkiller Supply Crate"
	desc = "Contains a supply of painkillers. Great for stopping headaches, feeling broken bones, and screaming people!"
	cost = 1000
	contains = list(
		/obj/item/reagent_containers/chem_pack/dimorlin,
		/obj/item/reagent_containers/glass/bottle/morphine,
		/obj/item/reagent_containers/glass/bottle/morphine,
		/obj/item/reagent_containers/glass/bottle/tramal,
		/obj/item/reagent_containers/glass/bottle/tramal,
	)

/datum/supply_pack/medical/painkillers/fill(obj/structure/closet/crate/cargo_crate)
	. = ..()
	if(prob(5))
		new /obj/item/reagent_containers/glass/bottle/painkiller_booze(cargo_crate)

/datum/supply_pack/medical/iv_drip
	name = "IV Drip Crate"
	desc = "Contains a single IV drip for administering blood to patients."
	cost = 200
	contains = list(/obj/machinery/iv_drip)
	crate_name = "iv drip crate"

/datum/supply_pack/medical/defibs
	name = "Defibrillator Crate"
	desc = "Contains a defibrillator for bringing the recently deceased back to life."
	cost = 750
	contains = list(/obj/item/defibrillator/loaded)
	crate_name = "defibrillator crate"

/datum/supply_pack/medical/compact_defib
	name = "Compact Defibrillator Crate"
	desc = "Contains a compact defibrillator for bringing the recently deceased back to life. Fits around your belt."
	cost = 1250
	contains = list(/obj/item/defibrillator/compact/loaded)
	crate_name = "defibrillator crate"

/datum/supply_pack/medical/surgery
	name = "Surgical Supplies Crate"
	desc = "Do you want to perform surgery, but don't have one of those fancy shmancy degrees? Just get started with this crate containing a medical case, Sterilizine spray and collapsible roller bed."
	cost = 3000
	contains = list(/obj/item/storage/case/surgery,
					/obj/item/reagent_containers/medigel/sterilizine,
					/obj/item/roller)
	crate_name = "surgical supplies crate"

/datum/supply_pack/medical/surgery/cybersun
	name = "Advanced Surgical Supplies Crate"
	desc = "An advanced surgical self-sterilizing tray that includes state of the art surgical tools. Comes with a Sterilizine spray made by Cybersun Industries, a collapsible roller bed, and a spare silver sheet for a proper medical bay."
	cost = 4500
	contains = list(/obj/item/storage/case/surgery/cybersun,
					/obj/item/reagent_containers/medigel/sterilizine/purifadine,
					/obj/item/roller,
					/obj/item/stack/sheet/mineral/silver)
	crate_name = "surgical supplies crate"
	faction = /datum/faction/cybersun
	faction_locked = TRUE
	faction_discount = 0

/datum/supply_pack/medical/filter
	name = "Blood Filter Crate"
	desc = "A tool for use in a surgery to filter toxins out of a patient."
	cost = 500
	contains = list(/obj/item/blood_filter)
	crate_name ="surgical supplies crate"

/datum/supply_pack/medical/disk
	name = "Advanced Surgical Procedure Disk"
	desc = "A disk containing Advanced T2 surgical procedures for wound tending. Requires an Operating Console."
	cost = 2000
	contains = list(/obj/item/disk/surgery/t2)
	crate_name = "surgical supplies crate"

/datum/supply_pack/medical/disk/t3
	name = "Experimental Surgical Procedure Disk"
	desc = "A disk containing Advanced T3 surgical procedures for wound tending. Requires an Operating Console."
	cost = 3000
	contains = list(/obj/item/disk/surgery/t3)
	crate_name = "surgical supplies crate"
	faction = /datum/faction/cybersun
	faction_locked = TRUE
	faction_discount = 0

/datum/supply_pack/medical/disk/cybersun
	name = "Cybersun Surgical Procedure Disk"
	desc = "A disk containing Advanced Cybersun-exclusive surgical procedures. Requires an Operating Console."
	cost = 4000
	contains = list(/obj/item/disk/surgery/cybersun)
	crate_name = "surgical supplies crate"
	faction = /datum/faction/cybersun
	faction_locked = TRUE
	faction_discount = 0

/datum/supply_pack/medical/console
	name = "Operating Console Crate"
	desc = "Contains a console board to construct an Operating Console. Required to install surgical disks and gives basic diagnostics on the patients vitals."
	cost = 500
	contains = list(/obj/item/circuitboard/computer/operating)
	crate_name = "surgical supplies crate"

/datum/supply_pack/medical/nitrus
	name = "Nitrous Oxide Anesthetic Tank"
	desc = "Contains a standard anesthetics tank, for standard surgical procedures."
	cost = 500
	contains = list(/obj/item/clothing/mask/breath/medical,
					/obj/item/tank/internals/anesthetic)
	crate_name = "anesthetics crate"

/datum/supply_pack/medical/iv_anesthetic
	name = "Anesthetic Bag"
	desc = "Contains a bag of chemical anesthetic for surgical procedures. Requires constant application via an IV drip, sold separately."
	cost = 500
	contains = list(/obj/item/reagent_containers/chem_pack/anesthetic)
	crate_name = "anesthetics crate"


/*
		Bundles and supplies
*/

/datum/supply_pack/medical/bloodpacks
	name = "Blood Pack Variety Crate"
	desc = "Contains several different blood packs for reintroducing blood to patients."
	cost = 1000
	contains = list(/obj/item/reagent_containers/blood,
					/obj/item/reagent_containers/blood,
					/obj/item/reagent_containers/blood/APlus,
					/obj/item/reagent_containers/blood/AMinus,
					/obj/item/reagent_containers/blood/BPlus,
					/obj/item/reagent_containers/blood/BMinus,
					/obj/item/reagent_containers/blood/OPlus,
					/obj/item/reagent_containers/blood/OMinus,
					/obj/item/reagent_containers/blood/lizard,
					/obj/item/reagent_containers/blood/elzuose,
					/obj/item/reagent_containers/blood/synthetic)
	crate_name = "blood freezer"
	crate_type = /obj/structure/closet/crate/freezer

/datum/supply_pack/medical/rezadone_bottle
	name = "Rezadone Bottle Crate"
	desc = "Contains one bottle of rezadone, used to restore dermal husking."
	cost = 1000
	contains = list(/obj/item/reagent_containers/glass/bottle/rezadone)

/datum/supply_pack/medical/salglucanister
	name = "Heavy-Duty Saline Canister"
	desc = "Contains a bulk supply of saline-glucose condensed into a single canister that should last a long time, with a large pump to fill containers with. Direct injection of saline should be left to medical professionals as the pump is capable of overdosing patients."
	cost = 5000
	contains = list(/obj/machinery/iv_drip/saline)
	crate_name = "saline glucose crate"
	crate_type = /obj/structure/closet/crate/large
	no_bundle = TRUE

/datum/supply_pack/medical/medigel_crate
	name = "Empty Medical Gel Crate"
	desc = "Contains a box of seven empty medical gels, for applying your own chemical mixes."
	cost = 210
	contains = list(/obj/item/storage/box/medigels)
	crate_name = "empty medical gel crate"

/datum/supply_pack/medical/inhalers
	name = "Empty Inhaler Crate"
	desc = "Contains an inhaler, capable of administering short bursts of aerosolized chemicals."
	cost = 50
	contains = list(/obj/item/inhaler)
	crate_name = "empty inhaler crate"

/datum/supply_pack/medical/sutures
	name = "Medical Suture Pack"
	desc = "Contains a pack of sutures, for refilling medical kits, or simply building up a stock."
	cost = 400
	contains = list(/obj/item/storage/medpack/sutures)

/datum/supply_pack/medical/bruise
	name = "Bruise Pack Pack"
	desc = "Contains a pack of bruise packs, for refilling medical kits, or simply building up a stock."
	cost = 300
	contains = list(/obj/item/storage/medpack/bruisepacks)

/datum/supply_pack/medical/mesh
	name = "Regenerative Mesh Pack"
	desc = "Contains a pack of regenerative mesh, for refilling medical kits, or simply building up a stock."
	cost = 200
	contains = list(/obj/item/storage/medpack/mesh)

/datum/supply_pack/medical/gauze
	name = "Medical Gauze Pack"
	desc = "Contains a pack of medical gauze, for refilling medical kits, or simply building up a stock."
	cost = 300
	contains = list(/obj/item/storage/medpack/gauze)

/datum/supply_pack/medical/epipens
	name = "Epinephrine Autoinjector Pack"
	desc = "Contains a pack of epinephrine autoinjectors, for refilling medical kits, or simply building up a stock."
	cost = 300
	contains = list(/obj/item/storage/medpack/epipens)

/datum/supply_pack/medical/blood_loss
	name = "Hypovolemic-response Autoinjector Pack"
	desc = "Contains a pack of four hypovolemic-response autoinjectors for use in medical emergencies. Produced by Matahari Pharmaceuticals."
	cost = 300
	contains = list(/obj/item/storage/medpack/blood_loss)

/datum/supply_pack/medical/temp_packs
	name = "Temperature Packs"
	desc = "Contains a pack of four temperature packs for use in mitigating pain."
	cost = 300
	contains = list(/obj/item/storage/medpack/temp_packs)

/datum/supply_pack/medical/shock_blankets
	name = "Shock Blanket Pack"
	desc = "Contains a pack of four shock blankets for mitigating the shift in body temperature that shock brings."
	cost = 300
	contains = list(/obj/item/storage/medpack/shock_blankets)

/datum/supply_pack/medical/crisis
	name = "Crisis Stimpacks"
	desc = "Contains a pack of four crisis stimpacks for use in medical emergencies. Produced by Matahari Pharmaceuticals."
	cost = 800
	contains = list(/obj/item/storage/medpack/crisis)
	faction = /datum/faction/warra
	faction_locked = TRUE
	faction_discount = 0

/datum/supply_pack/medical/badstop
	name = "Stabilizer Injectors"
	desc = "Contains a pack of four stabilizer injectors for use in medical emergencies. A Cybersun Biodynamics product."
	cost = 800
	contains = list(/obj/item/storage/medpack/badstop)
	faction = /datum/faction/cybersun
	faction_locked = TRUE
	faction_discount = 0

// maybe these could be a unique medipen eventually?
/datum/supply_pack/medical/crisis/pgf
	desc = "Contains a pack of four standard-issue crisis stimpacks for use in medical emergencies."
	faction = /datum/faction/pgf

/* Hypospray supplies */

/datum/supply_pack/medical/mkii_hypo
	name = "mk.II Hypospray kit"
	desc = "Contains a Matahari Pharmaceutical Hypospray, for on the field medical care. Comes with an assortment of Ready-To-Go Vials"
	cost = 1200
	contains = list(/obj/item/storage/box/hypospray)
	crate_name = "mk.II hypospray crate"
	faction = /datum/faction/warra

/datum/supply_pack/medical/mkiii_hypo
	name = "mk.III Hypospray kit"
	desc = "Contains a Matahari Pharmaceutical mk.III Hypospray, for on the field medical care. Comes with an assortment of Ready-To-Go Vials"
	cost = 2500
	contains = list(/obj/item/storage/box/hypospray/mkiii/cargo)
	crate_name = "mk.III hypospray crate"
	faction = /datum/faction/warra
	faction_locked = TRUE
	faction_discount = 0

/datum/supply_pack/medical/mkiii_hypo/cybersun
	desc = "Contains a mk.III Cybersun Hypospray, for on the field medical care. Comes with an assortment of Ready-To-Go Vials"
	faction = /datum/faction/cybersun

/datum/supply_pack/medical/mkii_hypo_standalone
	name = "Standalone mk.II Hypospray"
	desc = "Contains a standalone Matahari Pharmaceutical Hypospray, for on the field medical care."
	cost = 600
	contains = list(/obj/item/hypospray/mkii)
	crate_name = "mk.II hypospray crate"
	faction = /datum/faction/warra

/datum/supply_pack/medical/mkiii_hypo_standalone
	name = "Standalone mk.III Hypospray"
	desc = "Contains a standalone Matahari Pharmaceutical mk.III Hypospray, for on the field medical care."
	cost = 1250
	contains = list(/obj/item/hypospray/mkii/mkiii/empty)
	crate_name = "mk.III hypospray crate"
	faction = /datum/faction/warra
	faction_locked = TRUE
	faction_discount = 0

/datum/supply_pack/medical/mkiii_hypo/cybersun
	desc = "Contains a standalone mk.III Cybersun Hypospray, for on the field medical care."
	faction = /datum/faction/cybersun

/datum/supply_pack/medical/vials
	faction = /datum/faction/warra
	faction_discount = 50

/datum/supply_pack/medical/vials/empty_vial
	name = "Empty Vials Box"
	desc = "Contains seven empty hypospray vials, for usage in a Hypospray."
	cost = 100
	contains = list(
		/obj/item/storage/box/vials)
	crate_name = "empty vial crate"

/datum/supply_pack/medical/vials/empty_vial_large
	name = "Large Empty Vials Box"
	desc = "Contains seven empty large hypospray vials, for usage in a mk.III Hypospray."
	cost = 400
	contains = list(
		/obj/item/storage/box/vials_large)
	crate_name = "empty vial crate"

/datum/supply_pack/medical/vials/indo_vial
	name = "Indomide Vial Crate"
	desc = "Contains a spare indomide vial, for usage in a Hypospray."
	cost = 400
	contains = list(
		/obj/item/reagent_containers/glass/bottle/vial/small/preloaded/indomide,
	)
	crate_name = "indomide vial crate"

/datum/supply_pack/medical/vials/hadr_vial
	name = "Hadrakine Vial Crate"
	desc = "Contains a spare hadrakine vial, for usage in a Hypospray."
	cost = 600
	contains = list(
		/obj/item/reagent_containers/glass/bottle/vial/small/preloaded/hadrakine,
	)
	crate_name = "hadrakine vial crate"

/datum/supply_pack/medical/vials/silf_vial
	name = "Silfrine Vial Crate"
	desc = "Contains a spare silfrine vial, for usage in a Hypospray."
	cost = 800
	contains = list(
		/obj/item/reagent_containers/glass/bottle/vial/tiny/preloaded/silfrine,
	)
	crate_name = "silfrine vial crate"

/datum/supply_pack/medical/vials/alvi_vial
	name = "Alvitane Vial Crate"
	desc = "Contains a spare alvitane vial, for usage in a Hypospray."
	cost = 400
	contains = list(
		/obj/item/reagent_containers/glass/bottle/vial/small/preloaded/alvitane,
	)
	crate_name = "alvitane vial crate"

/datum/supply_pack/medical/vials/quar_vial
	name = "Quardexane Vial Crate"
	desc = "Contains a spare quardexane vial, for usage in a Hypospray."
	cost = 600
	contains = list(
		/obj/item/reagent_containers/glass/bottle/vial/small/preloaded/quardexane,
	)
	crate_name = "quardexane vial crate"

/datum/supply_pack/medical/vials/ysil_vial
	name = "Ysiltane Vial Crate"
	desc = "Contains a spare ysiltane vial, for usage in a Hypospray."
	cost = 800
	contains = list(
		/obj/item/reagent_containers/glass/bottle/vial/tiny/preloaded/ysiltane,
	)
	crate_name = "ysiltane vial crate"

/datum/supply_pack/medical/vials/panc_vial
	name = "Pancrazine Vial Crate"
	desc = "Contains a spare pancrazine vial, for usage in a Hypospray."
	cost = 400
	contains = list(
		/obj/item/reagent_containers/glass/bottle/vial/small/preloaded/pancrazine,
	)
	crate_name = "pancrazine vial crate"

/datum/supply_pack/medical/vials/gjal_vial
	name = "Gjalrazine Vial Crate"
	desc = "Contains a spare gjalrazine vial, for usage in a Hypospray."
	cost = 800
	contains = list(
		/obj/item/reagent_containers/glass/bottle/vial/tiny/preloaded/gjalrazine,
	)
	crate_name = "gjalrazine vial crate"

/datum/supply_pack/medical/vials/dexa_vial
	name = "Dexalin Vial Crate"
	desc = "Contains a spare dexalin vial, for usage in a Hypospray."
	cost = 400
	contains = list(
		/obj/item/reagent_containers/glass/bottle/vial/small/preloaded/dexalin,
	)
	crate_name = "dexalin vial crate"

/datum/supply_pack/medical/vials/tric_vial
	name = "Cureall Vial Crate"
	desc = "Contains a spare cureall vial, for usage in a Hypospray."
	cost = 300
	contains = list(
		/obj/item/reagent_containers/glass/bottle/vial/small/preloaded/cureall,
	)
	crate_name = "cureall vial crate"

/datum/supply_pack/medical/vials/morb_vial
	name = "Morphine Vial Crate"
	desc = "Contains a spare morphine vial, for usage in a Hypospray."
	cost = 500
	contains = list(
		/obj/item/reagent_containers/glass/bottle/vial/small/preloaded/morphine,
	)
	crate_name = "morphine vial crate"

/datum/supply_pack/medical/vials/atro_vial
	name = "Atropine Vial Crate"
	desc = "Contains a spare atropine vial, for usage in a Hypospray."
	cost = 500
	contains = list(
		/obj/item/reagent_containers/glass/bottle/vial/small/preloaded/atropine,
	)
	crate_name = "atropine vial crate"

/datum/supply_pack/medical/vials/stas_vial
	name = "Stasis Vial Crate"
	desc = "Contains a spare stasis vial, for usage in a Hypospray."
	cost = 800
	contains = list(
		/obj/item/reagent_containers/glass/bottle/vial/small/preloaded/stasis,
	)
	crate_name = "stasis vial crate"

/datum/supply_pack/medical/vials/erp_vial
	name = "Radiation Purgant Vial Crate"
	desc = "Contains one spare radiation purgant vial, for usage in a Hypospray."
	cost = 300
	contains = list(
		/obj/item/reagent_containers/glass/bottle/vial/small/preloaded/erp)
	crate_name = "radiation purgant vial crate"

/datum/supply_pack/medical/vials/sal_vial
	name = "SalGlu Vial Crate"
	desc = "Contains one spare SalGlu Solution vial, for usage in a Hypospray."
	cost = 300
	contains = list(
		/obj/item/reagent_containers/glass/bottle/vial/small/preloaded/salclu)
	crate_name = "SalGlu vial crate"

/datum/supply_pack/medical/vials/chit_vial
	name = "Chitosan Vial Crate"
	desc = "Contains one spare Chitosan vial, for usage in a Hypospray."
	cost = 300
	contains = list(
		/obj/item/reagent_containers/glass/bottle/vial/small/preloaded/chitosan)
	crate_name = "chitosan vial crate"

/datum/supply_pack/medical/stapler
	name = "Medical Stapler Crate"
	desc = "Contains a medical stapler for rapidly sealing bleeding wounds."
	cost = 200
	contains = list(/obj/item/med_stapler/full)
	crate_name = "medical stapler crate"

/datum/supply_pack/medical/stapler_refill
	name = "Medical Staple Cartridge"
	desc = "Contains a cartridge for refilling a medical stapler."
	cost = 100
	contains = list(/obj/item/med_staple_cart)
	crate_name = "medical staples crate"
