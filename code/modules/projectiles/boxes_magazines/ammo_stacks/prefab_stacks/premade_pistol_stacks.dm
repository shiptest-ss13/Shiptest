// 10mm (Ringneck, Cobra, etc.)
/obj/item/storage/box/ammo/c10mm
	name = "box of 10mm ammo"
	desc = "A box of standard 10mm ammo."
	icon_state = "10mmbox"

PREFAB_STACK_HELPER(c10mm, c10mm)

/obj/item/storage/box/ammo/c10mm/surplus
	name = "box of surplus 10mm ammo"
	desc = "A box of low-quality 10mm ammo."
	icon_state = "10mmbox-surplus"

PREFAB_STACK_HELPER(c10mm/surplus, c10mm/surplus)

// no material duplication, please
/obj/item/ammo_box/magazine/ammo_stack/prefilled/c10mm/surplus
	custom_materials = list(/datum/material/iron = 4000)

/obj/item/storage/box/ammo/c10mm/ap
	name = "box of armor-piercing 10mm ammo"
	desc = "A box of 10mm armor-piercing ammo, designed to penetrate through armor at the cost of total damage."
	icon_state = "10mmbox-ap"

PREFAB_STACK_HELPER(c10mm/ap, c10mm/ap)

/obj/item/storage/box/ammo/c10mm/hp
	name = "box of hollow-point 10mm ammo"
	desc = "A box of 10mm hollow-point ammo, designed to cause massive tissue damage at the cost of armor penetration."
	icon_state = "10mmbox-hp"

PREFAB_STACK_HELPER(c10mm/hp, c10mm/hp)

/obj/item/storage/box/ammo/c10mm/rubber
	name = "box of rubber 10mm ammo"
	desc = "A box of 10mm rubbershot ammo, designed to disable targets without causing serious damage."
	icon_state = "10mmbox-rubbershot"

PREFAB_STACK_HELPER(c10mm/rubber, c10mm/rubber)

// 9mm (Challenger, Expedition, etc.)
/obj/item/storage/box/ammo/c9mm
	name = "box of 9mm ammo"
	desc = "A box of standard 9mm ammo."
	icon_state = "9mmbox"

PREFAB_STACK_HELPER(c9mm, c9mm)

/obj/item/storage/box/ammo/c9mm/surplus
	name = "box of surplus 9mm ammo"
	desc = "A box of low-quality 9mm ammo."
	icon_state = "9mmbox-surplus"

PREFAB_STACK_HELPER(c9mm/surplus, c9mm/surplus)

// no material duplication, please
/obj/item/ammo_box/magazine/ammo_stack/prefilled/c9mm/surplus
	custom_materials = list(/datum/material/iron = 4000)

/obj/item/storage/box/ammo/c9mm/ap
	name = "box of armor-piercing 9mm ammo"
	desc = "A box of 9mm armor-piercing ammo, designed to penetrate through armor at the cost of total damage."
	icon_state = "9mmbox-ap"

PREFAB_STACK_HELPER(c9mm/ap, c9mm/ap)

/obj/item/storage/box/ammo/c9mm/hp
	name = "box of hollow-point 9mm ammo"
	desc = "A box of 9mm hollow-point ammo, designed to cause massive tissue damage at the cost of armor penetration."
	icon_state = "9mmbox-hp"

PREFAB_STACK_HELPER(c9mm/hp, c9mm/hp)

/obj/item/storage/box/ammo/c9mm/rubber
	name = "box of rubber 9mm ammo"
	desc = "A box of 9mm rubbershot ammo, designed to disable targets without causing serious damage."
	icon_state = "9mmbox-rubbershot"

PREFAB_STACK_HELPER(c9mm/rubber, c9mm/rubber)

// .22 LR (Himehabu, Pounder, etc.)
/obj/item/storage/box/ammo/c22lr
	name = "box of .22 LR ammo"
	desc = "A box of standard .22 LR ammo."
	icon_state = "22lrbox"

PREFAB_STACK_HELPER(c22lr, c22lr)

/obj/item/storage/box/ammo/c22lr/surplus
	name = "box of surplus .22 LR ammo"
	desc = "A box of low-quality .22 LR ammo."
	icon_state = "22lrbox-surplus"

PREFAB_STACK_HELPER(c22lr/surplus, c22lr/surplus)

// no material duplication, please
/obj/item/ammo_box/magazine/ammo_stack/prefilled/c22lr/surplus
	custom_materials = list(/datum/material/iron = 4000)

/obj/item/storage/box/ammo/c22lr/ap
	name = "box of armor-piercing .22 LR ammo"
	desc = "A box of .22 LR armor-piercing ammo, designed to penetrate through armor at the cost of total damage."
	icon_state = "22lrbox-ap"

PREFAB_STACK_HELPER(c22lr/ap, c22lr/ap)

/obj/item/storage/box/ammo/c22lr/hp
	name = "box of hollow-point .22 LR ammo"
	desc = "A box of .22 LR hollow-point ammo, designed to cause massive tissue damage at the cost of armor penetration."
	icon_state = "22lrbox-hp"

PREFAB_STACK_HELPER(c22lr/hp, c22lr/hp)

/obj/item/storage/box/ammo/c22lr/rubber
	name = "box of .22 LR rubber ammo"
	desc = "A box of .22 LR rubber ammo."
	icon_state = "22lrbox-rubbershot"

PREFAB_STACK_HELPER(c22lr/rubber, c22lr/rubber)

// .357 (Viper, Absolution, etc.)
/obj/item/storage/box/ammo/a357
	name = "box of .357 ammo"
	desc = "A box of standard .357 ammo."
	icon_state = "357box"

PREFAB_STACK_HELPER(a357, a357)

/obj/item/ammo_box/magazine/ammo_stack/prefilled/a357/match
	ammo_type = /obj/item/ammo_casing/a357/match

/obj/item/storage/box/ammo/a357/match
	name = "box of match .357 ammo"
	desc = "A box of match-grade .357 ammo."
	icon_state = "357box-match"

PREFAB_STACK_HELPER(a357/match, a357/match)

/obj/item/storage/box/ammo/a357/hp
	name = "box of hollow-point .357 ammo"
	desc = "A box of .357 hollow-point ammo."
	icon_state = "357box-hp"

PREFAB_STACK_HELPER(a357/hp, a357/hp)

// .45-70 (Ashhand, Beacon, etc.)
/obj/item/storage/box/ammo/a4570
	name = "box of .45-70 ammo"
	desc = "A box of top grade .45-70 ammo. These rounds do significant damage with average performance against armor."
	icon_state = "4570"

PREFAB_STACK_HELPER(a4570, a4570)

/obj/item/storage/box/ammo/a4570/match
	name = "box of match .45-70 ammo"
	desc = "A 12-round ammo box for .45-70 revolvers. These match rounds travel faster, perform better against armor, and can ricochet off targets."
	icon_state = "4570-match"

PREFAB_STACK_HELPER(a4570/match, a4570/match)

/obj/item/storage/box/ammo/a4570/hp
	name = "box of hollow-point .45-70 ammo"
	desc = "A 12-round ammo box for .45-70 revolvers. These hollow point rounds do legendary damage against soft targets, but are nearly ineffective against armored ones."
	icon_state = "4570-hp"

PREFAB_STACK_HELPER(a4570/hp, a4570/hp)

/obj/item/storage/box/ammo/a4570/explosive
	name = "box of explosive .45-70 ammo"
	desc = "A 12-round ammo box for .45-70 revolvers. These explosive rounds contain a small explosive charge that detonates on impact, creating large wounds and potentially removing limbs."
	icon_state = "4570-explosive"

PREFAB_STACK_HELPER(a4570/explosive, a4570/explosive)

// .38 Special
/obj/item/storage/box/ammo/c38
	name = "box of .38 ammo"
	desc = "A box of standard .38 Special ammo."
	icon_state = "38box"

PREFAB_STACK_HELPER(c38, c38)

/obj/item/storage/box/ammo/c38_surplus
	name = "box of surplus .38 ammo"
	desc = "A box of low-quality .38 Special ammo."
	icon_state = "38box-surplus"

PREFAB_STACK_HELPER(c38/surplus, c38/surplus)

// no material duplication, please
/obj/item/ammo_box/magazine/ammo_stack/prefilled/c38/surplus
	custom_materials = list(/datum/material/iron = 4000)

/obj/item/storage/box/ammo/c38/hotshot
	name = "box of .38 hearth ammo"
	desc = "An unorthodox .38 Special cartridge infused with hearthflame. Catches the target on fire."
	icon_state = "38hotshot"

PREFAB_STACK_HELPER(c38/hotshot, c38/hotshot)

/obj/item/storage/box/ammo/c38/iceblox
	name = "box of .38 chilled ammo"
	desc = "An unorthodox .38 Special cartridge infused with wine of ice. Chills the target, slowing them down."
	icon_state = "38iceblox"

PREFAB_STACK_HELPER(c38/iceblox, c38/iceblox)

// 44 Roumain

/obj/item/storage/box/ammo/a44roum
	name = "box of .44 roumain ammo"
	desc = "A box of standard .44 roumain ammo."
	icon_state = "a44roum"

PREFAB_STACK_HELPER(a44roum, a44roum)

/obj/item/storage/box/ammo/a44roum/rubber
	name = "box of rubber .44 roumain ammo"
	desc = "A box of .44 roumain rubbershot ammo, designed to disable targets without causing serious damage."
	icon_state = "a44roum-rubber"

PREFAB_STACK_HELPER(a44roum/rubber, a44roum/rubber)

/obj/item/storage/box/ammo/a44roum_hp
	name = "box of hollow-point .44 roumain ammo"
	desc = "A box of .44 roumain hollow-point ammo, designed to disable targets without causing serious damage."
	icon_state = "a44roum-hp"

PREFAB_STACK_HELPER(a44roum/hp, a44roum/hp)
