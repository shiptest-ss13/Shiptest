/datum/supply_pack/ammo
	category = "Bulk Ammunition"
	crate_type = /obj/structure/closet/crate/secure/gear
	crate_name = "ammo crate"

/* Misc */

/datum/supply_pack/ammo/blank_ammo_disk
	name = "Blank Ammo Design Disk Crate"
	desc = "Run your own training drills!"
	cost = 1000
	contains = list(/obj/item/disk/design_disk/blanks)

/* .22lr */

/datum/supply_pack/ammo/c22lr
	name = ".22 LR Ammo Box Crate"
	desc = "Contains a 100-round .22 LR ammo box for weapons such as the Sporter or Himehabu."
	contains = list(/obj/item/storage/box/ammo/c22lr)
	cost = 250 //8 ammo efficiency at 20 damage

/datum/supply_pack/ammo/c22lr_hp
	name = ".22 LR HP Ammo Box Crate"
	desc = "Contains a 100-round .22 LR ammo box loaded with hollow-point ammo, great against unarmored targets."
	contains = list(/obj/item/storage/box/ammo/c22lr/hp)
	cost = 310

/datum/supply_pack/ammo/c22lr_ap
	name = ".22 LR AP Ammo Box Crate"
	desc = "Contains a 100-round .22 LR ammo box loaded with armor-piercing ammo."
	contains = list(/obj/item/storage/box/ammo/c22lr/ap)
	cost = 310


/* 9mm */

/datum/supply_pack/ammo/c9mm_ammo_box
	name = "9mm Ammo Box Crate"
	desc = "Contains a 60-round 9mm ammo box for pistols and SMGs such as the Challenger or Expedition."
	contains = list(/obj/item/storage/box/ammo/c9mm)
	cost = 200 //6 ammo efficiency at 20 damage

/datum/supply_pack/ammo/c9mmap_ammo_box
	name = "9mm AP Ammo Box Crate"
	desc = "Contains a 60-round 9mm ammo box loaded with armor-piercing ammo."
	contains = list(/obj/item/storage/box/ammo/c9mm/ap)
	cost = 250

/datum/supply_pack/ammo/c9mmhp_ammo_box
	name = "9mm HP Ammo Box Crate"
	desc = "Contains a 60-round 9mm ammo box loaded with hollow-point ammo, great against unarmored targets."
	contains = list(/obj/item/storage/box/ammo/c9mm/hp)
	cost = 250

/datum/supply_pack/ammo/c9mmrubber_ammo_box
	name = "9mm Rubber Ammo Box Crate"
	desc = "Contains a 60-round 9mm ammo box loaded with less-than-lethal rubber rounds."
	contains = list(/obj/item/storage/box/ammo/c9mm/rubber)
	cost = 200

/* .38 */

/datum/supply_pack/ammo/c38
	name = ".38 Ammo Boxes Crate"
	desc = "Contains a 50-round .38 ammo box for weapons such as the HP Flaming Arrow."
	cost = 125 //8 ammo efficiency at 20 damage
	contains = list(/obj/item/storage/box/ammo/c38)
	crate_name = "ammo crate"

/* 10mm */

/datum/supply_pack/ammo/c10mm_ammo_box
	name = "10mm Ammo Box Crate"
	desc = "Contains a 48-round 10mm ammo box for pistols and SMGs such as the Ringneck or the Mongrel."
	contains = list(/obj/item/storage/box/ammo/c10mm)
	cost = 210 //5.7 ammo efficiency at 25 damage

/datum/supply_pack/ammo/c10mmap_ammo_box
	name = "10mm AP Ammo Box Crate"
	desc = "Contains a 48-round 10mm ammo box loaded with armor-piercing ammo."
	contains = list(/obj/item/storage/box/ammo/c10mm/ap)
	cost = 260

/datum/supply_pack/ammo/c10mmhp_ammo_box
	name = "10mm HP Ammo Box Crate"
	desc = "Contains a 48-round 10mm ammo box loaded with hollow-point ammo, great against unarmored targets."
	contains = list(/obj/item/storage/box/ammo/c10mm/hp)
	cost = 260

/datum/supply_pack/ammo/c10mmrubber_ammo_box
	name = "10mm Rubber Ammo Box Crate"
	desc = "Contains a 48-round 10mm ammo box loaded with less-than-lethal rubber rounds."
	contains = list(/obj/item/storage/box/ammo/c10mm/rubber)
	cost = 210

/* .357 */

/datum/supply_pack/ammo/a357_ammo_box
	name = ".357 Ammo Box Crate"
	desc = "Contains a 48-round .357 ammo box for revolvers such as the Viper and the HP Absolution."
	contains = list(/obj/item/storage/box/ammo/a357)
	cost = 255 //5.6 ammo efficiency at 30 damage //TTD: boost this to 300 if revolvers get 35 damage

/datum/supply_pack/ammo/a357hp_ammo_box
	name = ".357 HP Ammo Box Crate"
	desc = "Contains a 48-round .357 ammo box loaded with hollow-point ammo, great against unarmored targets."
	contains = list(/obj/item/storage/box/ammo/a357/hp)
	cost = 320 //375 at 35 base

/datum/supply_pack/ammo/a357match_ammo_box
	name = ".357 Match Ammo Box Crate"
	desc = "Contains a 48-round .357 match ammo box for better performance against armor."
	contains = list(/obj/item/storage/box/ammo/a357/match)
	cost = 320 // 375 at 35 base

/* .44 */

/datum/supply_pack/ammo/a44roum
	name = ".44 Roumain Ammo Box Crate"
	desc = "Contains a 48-round .44 roumain ammo box for revolvers and heavy pistols such as the Shadow and Auto Elite."
	contains = list(/obj/item/storage/box/ammo/a44roum)
	cost = 210 //5.6 ammo efficiency at 25 damage

/datum/supply_pack/ammo/a44roum_rubber
	name = ".44 Roumain Rubber Ammo Box Crate"
	desc = "Contains a 48-round .44 roumain ammo box loaded with less-than-lethal rubber rounds."
	contains = list(/obj/item/storage/box/ammo/a44roum/rubber)
	cost = 210

/datum/supply_pack/ammo/a44roum_hp
	name = ".44 Roumain Hollow Point Ammo Box Crate"
	desc = "Contains a 48-round .44 roumain ammo box loaded with hollow-point ammo, great against unarmored targets."
	contains = list(/obj/item/storage/box/ammo/a44roum/hp)
	cost = 265

/* 4.6x30 */

/datum/supply_pack/ammo/c46x30mm_boxcrate
	name = "4.6x30mm Ammo Box Crate"
	desc = "Contains an 80-round 4.6x30mm ammo box for PDWs such as the Resolution."
	contains = list(/obj/item/storage/box/ammo/c46x30mm)
	cost = 295 //5.4 ammo efficiency at 20 damage

/datum/supply_pack/ammo/c46x30mm_ap
	name = "4.6x30mm AP Ammo Box Crate"
	desc = "Contains a 80-round 4.6x30mm ammo box loaded with armor-piercing ammo."
	contains = list(/obj/item/storage/box/ammo/c46x30mm/ap)
	cost = 370

/datum/supply_pack/ammo/c46x30mm_hp
	name = "4.6x30mm HP Ammo Box Crate"
	desc = "Contains a 80-round 4.6x30mm ammo box loaded with hollow-point ammo, great against unarmored targets."
	contains = list(/obj/item/storage/box/ammo/c46x30mm/hp)
	cost = 370


/* 5.7x39 */

/datum/supply_pack/ammo/c57x39mm_boxcrate
	name = "5.7x39mm Ammo Box Crate"
	desc = "Contains one 80-round 5.7x39mm ammo box for PDWs such as the Sidewinder and the Heater."
	contains = list(/obj/item/storage/box/ammo/c57x39mm)
	cost = 295 //5.4 ammo efficiency at 20 damage

/datum/supply_pack/ammo/c57x39mm_ap
	name = "5.7x39mm AP Ammo Box Crate"
	desc = "Contains one 80-round 5.7x39mm ammo box loaded with armor-piercing ammo."
	contains = list(/obj/item/storage/box/ammo/c57x39mm/ap)
	cost = 370

/datum/supply_pack/ammo/c57x39mm_hp
	name = "5.7x39mm HP Ammo Box Crate"
	desc = "Contains one 80-round 5.7x39mm ammo box loaded with hollow-point ammmo, great against unarmored targets."
	contains = list(/obj/item/storage/box/ammo/c57x39mm/hp)
	cost = 370

/* shotgun shells */

/datum/supply_pack/ammo/buckshot
	name = "Buckshot Crate"
	desc = "Contains a box of 32 buckshot shells for use in lethal persuasion."
	cost = 350
	contains = list(/obj/item/storage/box/ammo/a12g_buckshot)

/datum/supply_pack/ammo/slugs
	name = "Shotgun Slug Crate"
	desc = "Contains a box of 32 slug shells for use in lethal persuasion."
	cost = 225 //5.6 ammo efficiency at 40 damage
	contains = list(/obj/item/storage/box/ammo/a12g_slug)

/datum/supply_pack/ammo/blank_shells
	name = "Blank Shell Crate"
	desc = "Contains a box of blank shells."
	cost = 110
	contains = list(/obj/item/storage/box/ammo/a12g_blank)

/datum/supply_pack/ammo/rubbershot
	name = "Rubbershot Crate"
	desc = "Contains a box of 32 12 gauge rubbershot shells. Perfect for crowd control and training."
	cost = 350
	contains = list(/obj/item/storage/box/ammo/a12g_rubbershot)

/datum/supply_pack/ammo/pulseshells
	name = "Pulse Slug Crate"
	desc = "Contains a box of 32 shells modified to fire a strong pulse projectile. Decent damage and respectable at demolishing fortifications."
	cost = 300
	contains = list(/obj/item/storage/box/ammo/a12g_pulseslug)

/datum/supply_pack/ammo/incenshells
	name = "Incendiary Shell Crate"
	desc = "Contains a box of 32 shells filled with an incendiary payload. Low damage but catches targets on fire."
	cost = 400
	contains = list(/obj/item/storage/box/ammo/a12g_incen)

/datum/supply_pack/ammo/ion
	name = "Ion Shell Crate"
	desc = "Contains a box of 32 shells filled with an electromagnetic payload. No damage but EMPs the target."
	cost = 800
	contains = list(/obj/item/storage/box/ammo/a12g_ion)

/datum/supply_pack/ammo/fourborebuckshot
	name = "Four Bore Buckshot Crate"
	desc = "Contains a box of 32 4-gauge buckshot shells. For when you really need more bang for your buck."
	cost = 500
	contains = list(/obj/item/storage/box/ammo/a4g_buckshot)

/datum/supply_pack/ammo/fourboreslug
	name = "Four Bore Slug Crate"
	desc = "Contains a box of 32 4-gauge slugs. They are rated to render a ship's engine inoperable in one shot."
	cost = 600
	contains = list(/obj/item/storage/box/ammo/a4g_slug)

/datum/supply_pack/ammo/fourboreshrapnel
	name = "Four Bore Shrapnel Crate"
	desc = "Contains a box of 32 4-gauge shrapnel shells. Fitted to hold 16 normal buckshot pellets. Beware of its higher spread."
	cost = 550
	contains = list(/obj/item/storage/box/ammo/a4g_shrapnel)

/* .45-70 */

/datum/supply_pack/ammo/a4570_box
	name = ".45-70 Ammo Box Crate"
	desc = "Contains a 24-round ammo box containing devastatingly powerful .45-70 caliber ammunition."
	contains = list(/obj/item/storage/box/ammo/a4570)
	cost = 175 //5.6 ammo efficiency at 45 damage

/datum/supply_pack/ammo/a4570_match
	name = ".45-70 Match Crate"
	desc = "Contains a 24-round ammo box containing devastatingly powerful .45-70 caliber ammunition, that travels faster, pierces armor better, and ricochets off walls."
	contains = list(/obj/item/storage/box/ammo/a4570/match)
	cost = 235

/datum/supply_pack/ammo/a4570_hp
	name = ".45-70 HP Ammo Box Crate"
	desc = "Contains a 24-round ammo box containing devastatingly powerful .45-70 hollow-point caliber ammunition."
	contains = list(/obj/item/storage/box/ammo/a4570/hp)
	cost = 235

/* 7.62 */

/datum/supply_pack/ammo/a762_ammo_box
	name = "7.62x40mm CLIP Ammo Box Crate"
	desc = "Contains one 60-round 7.62x40mm CLIP ammo box for various rifles, such as the FA2."
	contains = list(/obj/item/storage/box/ammo/a762_40)
	cost = 360 //5 ammo efficiency at 30 damage

/datum/supply_pack/ammo/a762_ap
	name = "7.62x40mm CLIP AP Ammo Box Crate"
	desc = "Contains one 60-round 7.62x40mm CLIP ammo box loaded with armor-piercing ammo."
	contains = list(/obj/item/storage/box/ammo/a762_40/ap)
	cost = 450

/datum/supply_pack/ammo/a762_hp
	name = "7.62x40mm CLIP HP Ammo Box Crate"
	desc = "Contains one 60-round 7.62x40mm CLIP ammo box loaded with hollow-point ammo, great against unarmored targets."
	contains = list(/obj/item/storage/box/ammo/a762_40/hp)
	cost = 450

/* 5.56 */

/datum/supply_pack/ammo/a556_ammo_box
	name = "5.56x42mm CLIP Ammo Box Crate"
	desc = "Contains one 60-round 5.56x42mm CLIP ammo box for most newer rifles, such as the Hydra or CM-82"
	contains = list(/obj/item/storage/box/ammo/a556_42)
	cost = 300 //5 ammo efficiency at 25 damage

/datum/supply_pack/ammo/a556_ap
	name = "5.56x42mm CLIP AP Ammo Box Crate"
	desc = "Contains one 60-round 5.56x42mm CLIP ammo box loaded with armor-piercing ammo."
	contains = list(/obj/item/storage/box/ammo/a556_42/ap)
	cost = 375

/datum/supply_pack/ammo/a556_hp
	name = "5.56x42mm CLIP HP Ammo Box Crate"
	desc = "Contains one 60-round 5.56x42mm CLIP ammo box loaded with hollow-point ammo, great against unarmored targets."
	contains = list(/obj/item/storage/box/ammo/a556_42/hp)
	cost = 375

/* 6mm caseless */

/datum/supply_pack/ammo/c6mmHITP_ammo_box
	name = "6mm Caseless Ammo Box Crate"
	desc = "Contains a 48-round 6mm caseless box for SolGov sidearms like the Model Eiger."
	contains = list(/obj/item/storage/box/ammo/c6mm)
	cost = 165 //5.7 ammo efficiency at 20 damage

/datum/supply_pack/ammo/c6mmHITPap_ammo_box
	name = "6mm Caseless AP Ammo Box Crate"
	desc = "Contains a 48-round 6mm caseless ammo box loaded with armor-piercing ammo."
	contains = list(/obj/item/storage/box/ammo/c6mm/ap)
	cost = 205

/datum/supply_pack/ammo/c6mmhitphp_ammo_box
	name = "6mm Caseless HP Ammo Box Crate"
	desc = "Contains a 48-round 6mm caseless ammo box loaded with hollow-point ammo, great against unarmored targets."
	contains = list(/obj/item/storage/box/ammo/c6mm/hp)
	cost = 205

/datum/supply_pack/ammo/c6HITPrubber_ammo_box
	name = "6mm Caseless Rubber Ammo Box Crate"
	desc = "Contains a 48-round 6mm caseless ammo box loaded with less-than-lethal rubber rounds."
	contains = list(/obj/item/storage/box/ammo/c6mm/rubber)
	cost = 165

/* .299 */

/datum/supply_pack/ammo/c299
	name = ".299 Eoehoma Caseless Ammo Box Crate"
	desc = "Contains one 60-round box of .299 Caseless ammo from the defunct Eoehoma. Used for the E-40 Hybrid Rifle."
	contains = list(/obj/item/storage/box/ammo/c299)
	cost = 220 //5.4 ammo efficiency at 20 damage

/* 8x50 */

/datum/supply_pack/ammo/c8x50mm_boxcrate
	name = "8x50mmR Ammo Box Crate"
	desc = "Contains a 40-round 8x50mmR ammo box for rifles such as the Illestren."
	contains = list(/obj/item/storage/box/ammo/a8_50r)
	cost = 290 //4.8 ammo efficiency at 35 damage //TTD 37 damage 308 cr DMR buff

/datum/supply_pack/ammo/c8x50mm_boxhp_boxcrate
	name = "8x50mmR HP Crate"
	desc = "Contains a 40-round 8x50mmR ammo box loaded with hollow-point ammo, great against unarmored targets."
	contains = list(/obj/item/storage/box/ammo/a8_50r/hp)
	cost = 360 //TTD 385

/datum/supply_pack/ammo/c8x50mm_tracbox
	name = "8x50mmR Tracker Crate"
	desc = "Contains a 30-round 8x50mmR ammo box loaded with tracker ammo, great for sustained hunts."
	contains = list(/obj/item/storage/box/ammo/a8_50r/trac)
	cost = 360 //TTD 385


/* .300 */

/datum/supply_pack/ammo/a300_box
	name = ".300 Ammo Box Crate"
	desc = "Contains a 20-round .300 Magnum ammo box for sniper rifles such as the HP Scout."
	contains = list(/obj/item/storage/box/ammo/a300)
	cost = 200 //4 ammo efficiency at 40 damage //TTD 50 damage 250 cr DMR buff

/datum/supply_pack/ammo/a300_trac
	name = ".300 Trac Ammo Box Crate"
	desc = "Contains a 10-round .300 TRAC ammo box, great for following targets."
	contains = list(/obj/item/storage/box/ammo/a300/trac)
	cost = 250 //TTD 310


/* .308 */

/datum/supply_pack/ammo/a308_ammo_box
	name = ".308 Ammo Box Crate"
	desc = "Contains a 30-round .308 ammo box for DMRs such as the CM-F4 and Invictus."
	contains = list(/obj/item/storage/box/ammo/a308)
	cost = 185 //4.8 ammo efficiency at 30 damage //TTD 35 damage 215 cr DMR buff

/datum/supply_pack/ammo/a308_ap
	name = ".308 AP Ammo Box Crate"
	desc = "Contains a 30-round .308 ammo box loaded with armor-piercing ammo."
	contains = list(/obj/item/storage/box/ammo/a308/ap)
	cost = 230 //TTD 270

/datum/supply_pack/ammo/a308_hp
	name = ".308 HP Ammo Box Crate"
	desc = "Contains a 30-round .308 ammo box loaded with hollow-point ammo, great against unarmored targets."
	contains = list(/obj/item/storage/box/ammo/a308/hp)
	cost = 230 //TTD 270

/* 6.5mm */

/datum/supply_pack/ammo/a65clip_box
	name = "6.5mm CLIP Ammo Box Crate"
	desc = "Contains a 20-round 6.5mm CLIP ammo box for various sniper rifles such as the CM-F90 and the Boomslang series."
	contains = list(/obj/item/storage/box/ammo/a65clip)
	cost = 200 //4 ammo efficiency at 40 damage

/datum/supply_pack/ammo/a65clip_trackers
	name = "6.5mm CLIP Tracker Shell Crate"
	desc = "Contains a 10-round 6.5mm CLIP ammo box loaded with tracking ammo, great for following targets."
	contains = list(/obj/item/storage/box/ammo/a65clip/trac)
	cost = 250

/* 8x58 */

/datum/supply_pack/ammo/a858
	name = "8x58mm Ammo Box Crate"
	desc = "Contains a 20-round 8x58mm ammo box for Solarian-manufactured sniper rifles, such as the Jura."
	contains = list(/obj/item/storage/box/ammo/a858)
	cost = 200 //4 ammo efficiency at 40 damage //TTD 225

/* 4.73x33mm caseless */
/datum/supply_pack/ammo/sweese
	name = "4.73x33mm Caseless Ammo Box Crate"
	desc = "Contains a 60-round 4.73x33mm caseless ammo box for those lucky enough to have antique Solarian weapons that fire such a round."
	contains = list(/obj/item/storage/box/ammo/c47x33mm)
	cost = 350

/* .50 BMG */

/datum/supply_pack/ammo/a50
	name = ".50 BMG Ammo Box Crate"
	desc = "Contains a 20-round .50 BMG ammo box for the Taipan Anti-Material Rifle. Make them count, they aren't cheap."
	contains = list(/obj/item/storage/box/ammo/a50box)
	cost = 1000 //1.4 ammo efficiency at 70 damage. Yes, 70.


/* ferro pellets */

/datum/supply_pack/ammo/ferropelletboxcrate
	name = "Ferromagnetic Pellet Box Crate"
	desc = "Contains a 88-round ferromagnetic pellet ammo box for gauss guns such as the Claris."
	contains = list(/obj/item/storage/box/ammo/ferropellet)
	cost = 250 //5.7 ammo efficiency at 25 damage

/datum/supply_pack/ammo/hcpellets
	name = "High Conductivity Pellet Box Crate"
	desc = "Contains a 48-round high conductivity pellet ammo box for gauss guns such as the Claris."
	contains = list(/obj/item/storage/box/ammo/ferropellet/hc)
	cost = 310

/* ferroslugs */

/datum/supply_pack/ammo/ferroslugboxcrate
	name = "Ferromagnetic Slug Box Crate"
	desc = "Contains a 20-round ferromagnetic slug ammo box for gauss guns such as the Model-H."
	contains = list(/obj/item/storage/box/ammo/ferroslug)
	cost = 175 //5.7 ammo efficiency at 50 damage

/datum/supply_pack/ammo/hcslugs
	name = "High Conductivity Slug Box Crate"
	desc = "Contains a 20-round ferromagnetic slug ammo box. These are highly conductive, greatly improving bullet speed and penetration while notably reducing damage."
	contains = list(/obj/item/storage/box/ammo/ferroslug/hc)
	cost = 215

/* ferro lances */

/datum/supply_pack/ammo/ferrolanceboxcrate
	name = "Ferromagnetic Lance Box Crate"
	desc = "Contains a 60-round ferromagnetic lance ammo box for high-powered gauss guns such as the Lucerne carbine."
	contains = list(/obj/item/storage/box/ammo/ferrolance)
	cost = 300 //5 ammo efficiency at 30 damage - I don't know how this formula works so I just eyeballed it to be on par with 556CLIP

/datum/supply_pack/ammo/ferrolanceboxcrate_hc
	name = "High Conductivity Lance Box Crate"
	desc = "Contains a 60-round ferromagnetic lance ammo box for high-powered gauss guns such as the Lucerne carbine. These are highly conductive, greatly improving bullet speed and penetration while notably reducing damage."
	contains = list(/obj/item/storage/box/ammo/ferrolance/hc)
	cost = 380

/* ferro rods */

/datum/supply_pack/ammo/ferrorodboxcrate
	name = "Ferromagnetic Rod Box Crate"
	desc = "Contains a 20-round ferromagnetic rod box for high-powered gauss guns such as the Model 'Atelier' Railgun."
	contains = list(/obj/item/storage/box/ammo/ferrorods)
	cost = 500

/* ferro flechettes */

/datum/supply_pack/ammo/flechette
	name = "Ferromagnetic Flechette Box Crate"
	desc = "Contains 40 bundles of ferromagnetic flechettes for gauss scatterguns such as the Bielersee."
	contains = list(/obj/item/storage/box/ammo/flechette)
	cost = 400 // bit over buckshot

/datum/supply_pack/ammo/hcflechette
	name = "High Conductivity Flechette Box Crate"
	desc = "Contains 40 bundles of high conductivity flechettes for gauss scatterguns such as the Bielersee."
	contains = list(/obj/item/storage/box/ammo/flechette/hc)
	cost = 480

/* cybersun gauss darts */

/datum/supply_pack/ammo/c215
	name = "2x15mm Short Magazine Box Crate"
	desc = "Contains a 4 30-round box magazines for the SG27 Rectifier and SG11 Amend."
	contains = list(/obj/item/storage/box/ammo/c215)
	cost = 200

/datum/supply_pack/ammo/c215_big
	name = "2x15mm Magazine Box Crate"
	desc = "Contains a 4 60 round box magazines for the SG49 Convergence and SG48 Divergence."
	contains = list(/obj/item/storage/box/ammo/c215/long)
	cost = 400

/datum/supply_pack/ammo/c320
	name = "3x20mm Magazine Box Crate"
	desc = "Contains 4 40 round box magazines for the SG95 Vector and SG90 Director"
	contains = list(/obj/item/storage/box/ammo/c320)
	cost = 600

/datum/supply_pack/ammo/c215/shock
	name = "2x15mm Short Shock Magazine Box Crate"
	desc = "Contains a 4 30-round box shock magazines for the SG27 and SG11. Ideal for nonlethal takedowns."
	contains = list(/obj/item/storage/box/ammo/c215/shock)
	cost = 200

/datum/supply_pack/ammo/c215_big/shock
	name = "2x15mm Shock Magazine Box Crate"
	desc = "Contains a 4 60 round box shock magazines for the SG49 and SG48. Ideal for nonlethal takedowns."
	contains = list(/obj/item/storage/box/ammo/c215/long/shock)
	cost = 400

/datum/supply_pack/ammo/c320/shock
	name = "3x20mm Shock Magazine Box Crate"
	desc = "Contains 4 40 round box shock magazines for the SG95 and SG90. Ideal for nonlethal takedowns."
	contains = list(/obj/item/storage/box/ammo/c320/shock)
	cost = 600

/* Arrows I guess */

/datum/supply_pack/ammo/arrow
	name = "Arrow Crate"
	desc = "Contains 4 handcrafted arrows for hunting large game."
	cost = 200
	contains = list(
		/obj/item/ammo_casing/caseless/arrow,
		/obj/item/ammo_casing/caseless/arrow,
		/obj/item/ammo_casing/caseless/arrow,
		/obj/item/ammo_casing/caseless/arrow)
	faction = /datum/faction/srm
	faction_discount = 10

/* Flechette rounds (rifle edition) */

/datum/supply_pack/ammo/needle_boxcrate
	name = "5.8x42mm Needle Flechette Ammo Box Crate"
	desc = "Contains one 80-round 5.8x42mm flechette box for the FL-R Needle."
	contains = list(/obj/item/storage/box/ammo/needle)
	cost = 410 //vibes based I'm Not whipping the calc out

/datum/supply_pack/ammo/thorn_boxcrate
	name = "5.8x20mm Thorn Flechette Ammo Box Crate"
	desc = "Contains one 100-round 5.8x20mm flechette box for the FL-M Thorn."
	contains = list(/obj/item/storage/box/ammo/thorn)
	cost = 375 //vibes based I'm Not whipping the calc out

/datum/supply_pack/ammo/nail_boxcrate
	name = "7x55mm Nail Flechette Ammo Box Crate"
	desc = "Contains one 60-round 7x55mm flechette box for the FL-S Nail."
	contains = list(/obj/item/storage/box/ammo/nail)
	cost = 375 //vibes based I'm Not whipping the calc out
