/datum/supply_pack/magazine
	category = "Magazines"
	crate_type = /obj/structure/closet/crate/secure/gear
	crate_name = "magazine crate"
	faction_discount = 0


/* VI */

/datum/supply_pack/magazine/co9mm_mag
	name = "9mm Pistol Magazine Crate"
	desc = "Contains a 9mm magazine for the Challenger and Champion pistols, with a capacity of twelve rounds."
	contains = list(/obj/item/ammo_box/magazine/co9mm/empty)
	cost = 150
	faction = /datum/faction/warra

/datum/supply_pack/magazine/smgm9mm_mag
	name = "9mm SMG Magazine Crate"
	desc = "Contains a 9mm magazine for the Vector and Saber SMGs, with a capacity of thirty rounds."
	contains = list(/obj/item/ammo_box/magazine/m9mm_expedition/empty)
	cost = 250
	faction = /datum/faction/warra

/* Hunter's Pride */

/datum/supply_pack/magazine/c38_mag
	name = ".38 Speedloader Crate"
	desc = "Contains a .38 speedloader for revolvers, containing six rounds."
	contains = list(/obj/item/ammo_box/c38/empty)
	cost = 100
	faction_discount = 20
	faction = /datum/faction/srm

/datum/supply_pack/magazine/m44_mag
	name = ".44 Roumain Candor Magazine Crate"
	desc = "Contains a .44 Roumain magazine for the Candor pistol, with a capacity of eight rounds."
	contains = list(/obj/item/ammo_box/magazine/m44/empty)
	cost = 100
	faction = /datum/faction/srm

/datum/supply_pack/magazine/a44roum_speedloader
	name = ".44 Roumain Speedloader Crate"
	desc = "Contains a .44 Roumain speedloader for the HP Montagne, with a capacity of six rounds."
	contains = list(/obj/item/ammo_box/a44roum_speedloader/empty)
	cost = 100
	faction = /datum/faction/srm

/datum/supply_pack/magazine/firestorm_mag

	name = "Firestorm Stick Magazine Crate"
	desc = "Contains a 24-round magazine for the Hunter's Pride Firestorm SMG."
	contains = list(/obj/item/ammo_box/magazine/c44_firestorm_mag/empty)

	cost = 300
	faction = /datum/faction/srm

/datum/supply_pack/magazine/firestorm_pan_mag
	name = "Firestorm Pan Magazine Crate"
	desc = "Contains a 40-round pan magazine for the Hunter's Pride Firestorm SMG."
	contains = list(/obj/item/ammo_box/magazine/c44_firestorm_mag/pan/empty)
	cost = 750
	faction = /datum/faction/srm

/datum/supply_pack/magazine/invictus_mag
	name = "Invictus Magazine Crate"
	desc = "Contains a 20-round magazine for the Hunter's Pride Invictus Automatic Rifle."
	contains = list(/obj/item/ammo_box/magazine/invictus_308_mag/empty)
	cost = 300
	faction = /datum/faction/srm

/* Serene Sporting */

/datum/supply_pack/magazine/m17_mag
	name = "Micro Target Magazine Crate"
	desc = "Contains a .22lr magazine for the Micro Target pistol, with a capacity of ten rounds."
	contains = list(/obj/item/ammo_box/magazine/m17/empty)
	cost = 100

/datum/supply_pack/magazine/m12_mag
	name = "Sporter Magazine Crate"
	desc = "Contains a .22lr magazine for the Sporter Rifle, with a capacity of 25 rounds."
	contains = list(/obj/item/ammo_box/magazine/m12_sporter/empty)
	cost = 200

/datum/supply_pack/magazine/m15_mag
	name = "Super Sporter Magazine Crate"
	desc = "Contains a 7.62 CLIP magazine for the Super Sporter Rifle, with a capacity of 20 rounds."
	contains = list(/obj/item/ammo_box/magazine/m15/empty)
	cost = 300

/datum/supply_pack/magazine/woodsman_mag
	name = "Woodsman Magazine Crate"
	desc = "Contains an 8x50mmR magazine for the Woodsman Rifle, with a capacity of five rounds."
	contains = list(/obj/item/ammo_box/magazine/m23/empty)
	cost = 200

/datum/supply_pack/magazine/m20_auto_elite
	name = "Auto Elite Magazine Crate"
	desc = "Contains a .44 Roumain magazine for the Auto Elite pistol, with a capacity of nine rounds."
	contains = list(/obj/item/ammo_box/magazine/m20_auto_elite/empty)
	cost = 250

/* Scarbie */

/datum/supply_pack/magazine/himehabu_mag
	name = "Himehabu Magazine Crate"
	desc = "Contains a .22lr magazine for the Himehabu pistol, with a capacity of ten rounds."
	contains = list(/obj/item/ammo_box/magazine/m22lr_himehabu/empty)
	cost = 100
	faction = /datum/faction/scarborough

/*
/datum/supply_pack/magazine/hognose_mag
	name = "Hognose Magazine Crate"
	desc = "Contains a .22lr magazine for the Hognose underbarrel pistol, with a capacity of eight rounds."
	contains = list(/obj/item/ammo_box/magazine/m22lr_himehabu/hognose/empty)
	cost = 100
	faction = /datum/faction/scarborough
*/

/datum/supply_pack/magazine/asp_mag
	name = "Asp Magazine Crate"
	desc = "Contains a 5.7x39mm magazine for the Asp pistol, with a capacity of 12 rounds."
	contains = list(/obj/item/ammo_box/magazine/m57_39_asp/empty)
	cost = 250
	faction = /datum/faction/scarborough

/datum/supply_pack/magazine/podium_mag
	name = "Podium Magazine Crate"
	desc = "Contains a 4.6x30mm magazine for the Podium and Schnauzer pistols, with a capacity of 12 rounds."
	contains = list(/obj/item/ammo_box/magazine/m46_30_podium)
	cost = 250
	faction = /datum/faction/warra

/datum/supply_pack/magazine/m10mm_mag
	name = "Ringneck Magazine Crate"
	desc = "Contains a 10mm magazine for the Ringneck pistol, with a capacity of eight rounds."
	contains = list(/obj/item/ammo_box/magazine/m10mm_ringneck/empty)
	cost = 150
	faction = /datum/faction/scarborough

/datum/supply_pack/magazine/m9mm_rattlesnake
	name = "Rattlesnake Magazine Crate"
	desc = "Contains a 9mm magazine for the Rattlesnake machine pistol, with a capacity of 18 rounds."
	contains = list(/obj/item/ammo_box/magazine/m9mm_rattlesnake/empty)
	cost = 300
	faction = /datum/faction/scarborough

/datum/supply_pack/magazine/a357_mag
	name = ".357 Speedloader Crate"
	desc = "Contains a .357 speedloader for revolvers, with a capacity of six rounds."
	contains = list(/obj/item/ammo_box/a357/empty)
	cost = 250
	faction_discount = 20
	faction = /datum/faction/scarborough

/datum/supply_pack/magazine/sidewinder_mag
	name = "Sidewinder Magazine Crate"
	desc = "Contains a 30 round magazine for the Sidewinder SMG."
	contains = list(/obj/item/ammo_box/magazine/m57_39_sidewinder/empty)
	cost = 300
	faction = /datum/faction/scarborough

/datum/supply_pack/magazine/c10_cobra_mag
	name = "Cobra Magazine Crate"
	desc = "Contains a 10mm magazine for the Cobra-20, with a capacity of 24 rounds."
	cost = 300
	contains = list(/obj/item/ammo_box/magazine/m10_cobra/empty)
	faction = /datum/faction/scarborough

/datum/supply_pack/magazine/short_hydra_mag
	name = "SBR-80 DMR Short Magazine Crate"
	desc = "Contains a 5.56x42mm CLIP made specially for the SBR-80 Designated Marksman Rifle, with a capacity of 20 rounds."
	contains = list(/obj/item/ammo_box/magazine/m556_42_hydra/small/empty)
	cost = 300
	faction = /datum/faction/scarborough

/datum/supply_pack/magazine/hydra_mag
	name = "SMR-80 Rifle Magazine Crate"
	desc = "Contains a 5.56x42mm CLIP for the SMR-80 assault rifle, with a capacity of 30 rounds."
	contains = list(/obj/item/ammo_box/magazine/m556_42_hydra/empty)
	cost = 400
	faction = /datum/faction/scarborough

/datum/supply_pack/magazine/saw_mag
	name = "Hydra Extended Magazine Crate"
	desc = "Contains a 5.56x42mm CLIP magazine for the Hydra, with a capacity of sixty rounds."
	contains = list(/obj/item/ammo_box/magazine/m556_42_hydra/extended/empty)
	cost = 750
	faction = /datum/faction/scarborough
	faction_discount = 0
	faction_locked = TRUE

/datum/supply_pack/magazine/boomslang_mag
	name = "Boomslang-90 Magazine Crate"
	desc = "Contains a 6.5mm CLIP magazine for the Boomslang rifle platform, with a capacity of five rounds."
	contains = list(/obj/item/ammo_box/magazine/boomslang/short/empty)
	cost = 200
	faction = /datum/faction/scarborough

/datum/supply_pack/magazine/boomslang_mag_extended
	name = "MSR-90 'Boomslang' Magazine Crate"
	desc = "Contains a 6.5mm CLIP magazine for the Boomslang rifle platform, with a capacity of ten rounds."
	contains = list(/obj/item/ammo_box/magazine/boomslang/empty)
	cost = 750
	faction = /datum/faction/scarborough

/datum/supply_pack/magazine/python
	name = "SAW-90 Python Magazine Crate"
	desc = "Contains a 90-round 5.56x42mm CLIP box for the Python Squad Automatic Weapon. Consider designating an ammo bearer."
	contains = list(/obj/item/ammo_box/magazine/python_box/empty)
	cost = 1000
	faction = /datum/faction/scarborough

/* CM Lancaster */

/datum/supply_pack/magazine/cm23_mag
	name = "CM-23 Magazine Crate"
	desc = "Contains a 10mm magazine for the CM-23 handgun with a capacity of 10 rounds."
	contains = list(/obj/item/ammo_box/magazine/cm23/empty)
	cost = 150
	faction = /datum/faction/clip

/datum/supply_pack/magazine/cm70_mag
	name = "CM-70 Magazine Crate"
	desc = "Contains a 9mm magazine for the CM-70 machinepistol."
	contains = list(/obj/item/ammo_box/magazine/m9mm_cm70/empty)
	cost = 150
	faction = /datum/faction/clip
	faction_discount = 20

/datum/supply_pack/magazine/cm357_mag
	name = "CM-357 Magazine Crate"
	desc = "Contains a .357 magazine for the CM-357 automag pistol with a capacity of 7 rounds."
	contains = list(/obj/item/ammo_box/magazine/cm357/empty)
	cost = 150
	faction = /datum/faction/clip

/datum/supply_pack/magazine/cm5_mag
	name = "CM-5 Magazine Crate"
	desc = "Contains a 9mm magazine for the CM-5 SMG with a capacity of 30 rounds."
	contains = list(/obj/item/ammo_box/magazine/cm5_9mm/empty)
	cost = 300
	faction = /datum/faction/clip
	faction_discount = 20

/datum/supply_pack/magazine/cm82_mag
	name = "CM-82 Magazine Crate"
	desc = "Contains a 5.56mm magazine for the CM-82 rifle, with a capacity of thirty rounds."
	contains = list(/obj/item/ammo_box/magazine/p16/empty)
	cost = 300
	faction = /datum/faction/clip

/datum/supply_pack/magazine/cm82_extended_mag
	name = "Extended CM-82 Magazine Crate"
	desc = "Contains a 5.56mm magazine for the CM-82 rifle, with a capacity of sixty rounds."
	contains = list(/obj/item/ammo_box/magazine/p16/extended/empty)
	cost = 750
	faction = /datum/faction/clip

/datum/supply_pack/magazine/fa2_ammo
	name = "FA2 Magazine Crate"
	desc = "Contains a 7.62x40mm magazine for the FA2 rifles, with a capacity of twenty rounds."
	contains = list(/obj/item/ammo_box/magazine/fa2_762_40/empty)
	cost = 300

/datum/supply_pack/magazine/heater
	name = "Heater Magazine Crate"
	desc = "Contains a 30-round 5.7 magazine for the Heater."
	contains = list(/obj/item/ammo_box/magazine/heater)
	cost = 300

/datum/supply_pack/magazine/fa2_ammo_extended
	name = "FA2 Extended Magazine Crate"
	desc = "Contains a 7.62x40mm magazine for the FA2 rifles, with a capacity of fourty rounds."
	contains = list(/obj/item/ammo_box/magazine/fa2_762_40/extended/empty)
	cost = 750
	faction = /datum/faction/inteq
	faction_discount = 0
	faction_locked = TRUE

/datum/supply_pack/magazine/f4_mag
	name = "F4 Magazine Crate"
	desc = "Contains a .308 magazine for CM-F4 platform rifles, with a capacity of ten rounds."
	contains = list(/obj/item/ammo_box/magazine/f4_308/empty)
	cost = 300
	faction = /datum/faction/clip

/datum/supply_pack/magazine/f90
	name = "CM-F90 Magazine Crate"
	desc = "Contains a 6-round 6.5mm magazine for use with the CM-F90 sniper rifle."
	contains = list(/obj/item/ammo_box/magazine/f90/empty)
	cost = 200
	faction = /datum/faction/clip

/datum/supply_pack/magazine/cm15
	name = "CM-15 Magazine Crate"
	desc = "Contains an 8-round 12ga magazine for the CM-15 Automatic Shotgun."
	contains = list(/obj/item/ammo_box/magazine/cm15_12g/empty)
	cost = 400
	faction = /datum/faction/clip

/datum/supply_pack/magazine/cm40
	name = "CM-40 Magazine Crate"
	desc = "Contains an 80-round 7.62x40mm CLIP box for the CM-40 Squad Automatic Weapon. Consider designating an ammo bearer."
	contains = list(/obj/item/ammo_box/magazine/cm40_762_40_box/empty)
	cost = 1000
	faction = /datum/faction/clip

/* Makosso-Warra Advantage */

/datum/supply_pack/magazine/wt550_mag
	name = "Resolution Auto Rifle Magazine Crate"
	desc = "Contains a 20-round magazine for the Resolution Auto Rifle. Each magazine is designed to facilitate rapid tactical reloads."
	cost = 300
	contains = list(/obj/item/ammo_box/magazine/wt550m9/empty)
	faction = /datum/faction/warra

/datum/supply_pack/magazine/expedition_mag
	name = "SGL9 Expedition Submachinegun Magazine Crate"
	desc = "Contains a 30-round magazine for the Expedition Submachinegun, chambered in 9mm."
	cost = 250
	contains = list(/obj/item/ammo_box/magazine/m9mm_expedition)
	faction = /datum/faction/warra

/* SolGov */

/datum/supply_pack/magazine/mag_556mm
	name = "Model Eiger Magazine Crate"
	desc = "Contains a 5.56mm magazine for the Model Eiger handgun, with a capacity of twelve rounds."
	contains = list(/obj/item/ammo_box/magazine/pistol556mm/empty)
	cost = 150
	faction = /datum/faction/solgov

/datum/supply_pack/magazine/fms_mag
	name = "Model Hasenmatt Ferromagnetic Slug Magazine Crate"
	desc = "Contains a ferromagnetic slug magazine for the Model Hasenmatt pistol, with a capacity of ten rounds."
	contains = list(/obj/item/ammo_box/magazine/modelh/empty)
	cost = 350
	faction = /datum/faction/solgov

/datum/supply_pack/magazine/lucerne_ammo
	name = "Model Lucerne Ferromagnetic Lance Magazine Crate"
	desc = "Contains a ferromagnetic lance magazine for the Model Lucerne carbine, with a capacity of thirty two rounds."
	contains = list(/obj/item/ammo_box/magazine/lucerne/empty)
	cost = 500
	faction = /datum/faction/solgov

/datum/supply_pack/magazine/claris_ammo
	name = "Claris Ferromagnetic Pellet Speedloader Crate"
	desc = "Contains a ferromagnetic pellet speedloader for the Claris rifle, with a capacity of twenty two rounds."
	contains = list(/obj/item/ammo_box/amagpellet_claris/empty)
	cost = 400
	faction = /datum/faction/solgov

/* Inteq */

/datum/supply_pack/magazine/mongrel_mag
	name = "Mongrel Magazine Crate"
	desc = "Contains a 10mm magazine for the PM-25 'Mongrel' SMG, with a capacity of twenty-four rounds."
	contains = list(/obj/item/ammo_box/magazine/smgm10mm/empty)
	cost = 200
	faction = /datum/faction/inteq

/datum/supply_pack/magazine/rottweiler_mag

	name = "Rottweiler Box Magazine Crate"
	desc = "Contains a .308 box magazine for the KM-05 'Rottweiler' LMG, with a capacity of fifty rounds."
	contains = list(/obj/item/ammo_box/magazine/rottweiler_308_box/empty)
	cost = 750
	faction = /datum/faction/inteq

/* Shotguns */

/datum/supply_pack/magazine/bulldog
	name = "Bulldog Box Magazine Crate"
	desc = "Contains an 8-round 12ga box magazine for the Bulldog weapons platform."
	contains = list(/obj/item/ammo_box/magazine/m12g_bulldog/empty)
	cost = 400
	faction = /datum/faction/scarborough

/datum/supply_pack/magazine/bulldog_12
	name = "Bulldog Drum Magazine Crate"
	desc = "Contains a 12-round 12ga drum magazine for the Bulldog weapons platform."
	contains = list(/obj/item/ammo_box/magazine/m12g_bulldog/drum/empty)
	cost = 1200
	faction = /datum/faction/scarborough

/datum/supply_pack/magazine/slammer
	name = "Slammer Magazine Crate"
	desc = "Contains a 6-round 12ga magazine for the Slammer shotgun."
	contains = list(/obj/item/ammo_box/magazine/m12g_slammer)
	cost = 300

/* E-40 */

/datum/supply_pack/magazine/e40
	name = "E-40 Caseless Magazine Crate"
	desc = "Contains a 30-round magazine for the E-40 Hybrid Rifle in .299 Eohoma Caseless."
	contains = list(/obj/item/ammo_box/magazine/e40/empty)
	cost = 400

/* CS Gauss */

/datum/supply_pack/magazine/convergence
	name = "Convergence Magazine"
	desc = "Contains a 60-round magazine for the SG49 Convergence filled with 2x15mm Tav'Sha Dart."
	contains = list(/obj/item/ammo_box/magazine/cs_gauss)
	cost = 100

/datum/supply_pack/magazine/rectifier
	name = "Rectifier Magazine"
	desc = "Contains a 30-round magazine for the SG29 Convergence filled with 2x15mm Tav'Sha Dart."
	contains = list(/obj/item/ammo_box/magazine/cs_gauss/pistol)
	cost = 50

/datum/supply_pack/magazine/vector
	name = "Vector Magazine"
	desc = "Contains a 40-round magazine for the SG95 Vector filled with 3x20mm Deu'Sha Dart."
	contains = list(/obj/item/ammo_box/magazine/cs_gauss/rifle)
	cost = 150

/* energy weapons */

/datum/supply_pack/magazine/miniguncell
	name = "Eoehoma-style Mini Power Cell"
	desc = "Contains a Clover Photonics copy of an Eoehoma Mini Cell, compatable with systems that use Eoehoma Mini-style cells."
	contains = list(/obj/item/stock_parts/cell/gun/mini)
	cost = 200

/datum/supply_pack/magazine/guncell
	name = "Eoehoma-style Power Cell"
	desc = "Contains a Clover Photonics copy of an Eoehoma cell, compatible with Eoehoma weapons, and systems that still use Eoehoma-style cells."
	contains = list(/obj/item/stock_parts/cell/gun)
	cost = 500

/datum/supply_pack/magazine/upgradedguncellclip
	name = "High-Capacity Eoehoma-style Power Cell"
	desc = "Contains a Clover Photonics copy of a High-Cap Eoehoma cell, compatible with Eoehoma weapons, and systems that still use Eoehoma-style cells."
	contains = list(/obj/item/stock_parts/cell/gun/upgraded)
	cost = 800
	faction = /datum/faction/clip
	faction_discount = 0
	faction_locked = TRUE

/datum/supply_pack/magazine/heavyguncell
	name = "Clover Heavy Power Cell"
	desc = "Contains a Clover Photonics heavy Eoehoma cell, compatible with Clover Photonic's heavier entries."
	contains = list(/obj/item/stock_parts/cell/gun/heavy)
	cost = 900

/datum/supply_pack/magazine/heavyupgradedguncellclip
	name = "High-Capacity Clover Heavy Power Cell"
	desc = "Contains a Clover Photonics High-Cap heavy Eoehoma cell, compatible with Clover Photonic's heavier entries."
	contains = list(/obj/item/stock_parts/cell/gun/heavy/upgraded)
	cost = 1200
	faction = /datum/faction/clip
	faction_discount = 0
	faction_locked = TRUE

/datum/supply_pack/magazine/heavyupgradedguncellinteq
	name = "High-Capacity Clover Heavy Power Cell"
	desc = "Contains a Clover Photonics High-Cap heavy Eoehoma cell, compatible with Clover Photonic's heavier entries."
	contains = list(/obj/item/stock_parts/cell/gun/heavy/upgraded)
	cost = 1400
	faction = /datum/faction/inteq
	faction_discount = 0
	faction_locked = TRUE

/datum/supply_pack/magazine/solgovcell
	name = "SolCon Weapon Cell Crate"
	desc = "Contains a Solarian weapon cell, compatible with Solarian gauss weaponry."
	contains = list(/obj/item/stock_parts/cell/gun/solgov)
	cost = 1000
	faction = /datum/faction/solgov
	faction_discount = 0
	faction_locked = TRUE

/datum/supply_pack/magazine/warra_guncell
	name = "Sharplite Power Cell"
	desc = "Contains a proprietary weapon cell, compatible with most Sharplite energy weapons."
	contains = list(/obj/item/stock_parts/cell/gun/sharplite)
	faction = /datum/faction/warra
	faction_discount = 25 /*300 credits*/
	cost = 500

/datum/supply_pack/magazine/tinyguncell
	name = "Sharplite Mini Power Cell"
	desc = "Contains a proprietary weapon cell, compatible with the Ohm self-defence pistol."
	contains = list(/obj/item/stock_parts/cell/gun/sharplite/mini)
	faction = /datum/faction/warra
	faction_discount = 20 /*200 credits*/
	cost = 250

/datum/supply_pack/magazine/upgradedguncell
	name = "Sharplite Plus Proprietary Weapon Cell"
	desc = "Contains an upgraded weapon cell, compatible with most Sharplite models. For MW use only."
	contains = list(/obj/item/stock_parts/cell/gun/sharplite/plus)
	cost = 900
	faction = /datum/faction/warra
	faction_discount = 0
	faction_locked = TRUE

/datum/supply_pack/magazine/upgradedguncellinteq
	name = "Sharplite Plus Proprietary Weapon Cell"
	desc = "Contains an upgraded weapon cell, compatible with most Sharplite models."
	contains = list(/obj/item/stock_parts/cell/gun/sharplite/plus)
	cost = 900
	faction = /datum/faction/inteq
	faction_discount = 0
	faction_locked = TRUE

/datum/supply_pack/magazine/warra_heavy_guncell
	name = "Sharplite Heavy Power Cell"
	desc = "Contains a proprietary heavy weapon cell, compatible with most Sharplite heavy energy weapons."
	contains = list(/obj/item/stock_parts/cell/gun/sharplite/heavy)
	faction = /datum/faction/warra
	faction_discount = 15 /*680 credits*/
	cost = 800

/datum/supply_pack/magazine/upgraded_heavy_guncell
	name = "Sharplite Super Proprietary Heavy Weapon Cell"
	desc = "Contains an upgraded weapon cell, compatible with the heaviest Sharplite models. For MW use only."
	contains = list(/obj/item/stock_parts/cell/gun/sharplite/heavy/plus)
	cost = 1200
	faction = /datum/faction/warra
	faction_discount = 0
	faction_locked = TRUE

/* etherbor */

/datum/supply_pack/magazine/kalixcell
	name = "Etherbor Cell Crate"
	desc = "Contains an Etherbor weapon cell, compatible with Etherbor armaments with a slightly higher capacity."
	contains = list(/obj/item/stock_parts/cell/gun/kalix)
	cost = 500
	faction = /datum/faction/pgf

/datum/supply_pack/magazine/pgfcell
	name = "Military-Grade Etherbor Cell Crate"
	desc = "Contains a military-grade Etherbor weapon cell produced for the PGFMC, compatible with Etherbor armaments with a significantly higher capacity."
	contains = list(/obj/item/stock_parts/cell/gun/pgf)
	cost = 750
	faction = /datum/faction/pgf
	faction_discount = 0
	faction_locked = TRUE

/datum/supply_pack/magazine/g12
	name = "G-12 Breaching Tool Magazine Crate"
	desc = "Contains an empty 4 round box magazine for the G-12 'Torch' breaching tool."
	contains = list(/obj/item/ammo_box/magazine/g12/empty)
	cost = 200
	faction = /datum/faction/pgf
	faction_discount = 0
	faction_locked = TRUE

/* Expand once the energy weapons have been actually expanded upon */

/datum/supply_pack/magazine/cybersun_cell
	name = "Cybersun Plasma Cell"
	desc = "Contains a Cybersun Plasma Cell, compatible with most Cybersun energy weapons"
	contains = list(/obj/item/stock_parts/cell/gun/cybersun)
	cost = 750
	faction = /datum/faction/cybersun
	faction_discount = 10

/datum/supply_pack/magazine/cybersun_cell/mini
	name = "Micro Cybersun Plasma Cell"
	desc = "Contains a micro Cybersun Plasma Cell, compatible with pistol-scale Cybersun energy weapons"
	contains = list(/obj/item/stock_parts/cell/gun/cybersun/mini)
	cost = 300

/datum/supply_pack/magazine/cybersun_cell/heavy
	name = "Heavy Cybersun Plasma Cell"
	desc = "Contains the heaviest plasma cell manufactured by Cybersun. Perfect for heavy weaponry."
	contains = list(/obj/item/stock_parts/cell/gun/cybersun/heavy)
	cost = 1500
	faction_discount = 0
	faction_locked = TRUE

// workshop

/datum/supply_pack/magazine/needle
	name = "Needle Helical Magazine Crate"
	desc = "Contains a 5.8x42mm flechette helical magazine, with a 40 round capacity. Hit your target guaranteed."
	contains = list(/obj/item/ammo_box/magazine/needle/empty)
	cost = 700

/datum/supply_pack/magazine/thorn
	name = "Thorn Magazine Crate"
	desc = "Contains a 5.8x20mm flechette box magazine, with a 20 round capacity. Hit your target guaranteed."
	contains = list(/obj/item/ammo_box/magazine/thorn/empty)
	cost = 500

/datum/supply_pack/magazine/nail
	name = "Nail Magazine Crate"
	desc = "Contains a 7x55mm flechette box magazine, with a 15 round capacity. Hit your target guaranteed."
	contains = list(/obj/item/ammo_box/magazine/nail/empty)
	cost = 400
