// 8x50mmR (Illestren, Vickland, etc.)
/obj/item/storage/box/ammo/a8_50r
	name = "box of 8x50mmR ammo"
	desc = "A box of standard 8x50mm ammo."
	icon_state = "8x50mmbox"

PREFAB_STACK_HELPER(a8_50r, a8_50r)

/obj/item/storage/box/ammo/a8_50r/hp
	name = "box of hollow-point 8x50mmR ammo"
	desc = "A box of hollow-point 8x50mm ammo, designed to cause massive damage at the cost of armor penetration."
	icon_state = "8x50mmbox-hp"

PREFAB_STACK_HELPER(a8_50r/hp, a8_50r/hp)

/obj/item/storage/box/ammo/a8_50r/match
	name = "box of 8x50mmR match ammo"
	desc = "A box of match-grade 8x50mmR ammo."
	icon_state = "8x50mmbox-match"

PREFAB_STACK_HELPER(a8_50r/match, a8_50r/match)

/obj/item/storage/box/ammo/a8_50r/trac
	name = "box of 8x50mmR trac ammo"
	desc = "A box of 8x50mmR trackers."
	icon_state = "8x50mmbox-trac"

PREFAB_STACK_HELPER(a8_50r/trac, a8_50r/trac)

// 5.56x42mm CLIP (CM82, Hydra, etc.)
/obj/item/storage/box/ammo/a556_42
	name = "box of 5.56x42mm CLIP ammo"
	desc = "A box of standard 5.56x42mm CLIP ammo."
	icon_state = "a556_42box_big"

PREFAB_STACK_HELPER(a556_42, a556_42)

/obj/item/storage/box/ammo/a556_42/hp
	name = "box of hollow-point 5.56x42mm CLIP ammo"
	desc = "A box of 5.56x42mm CLIP hollow-point ammo."
	icon_state = "a556_42box_big-hp"

PREFAB_STACK_HELPER(a556_42/hp, a556_42/hp)

/obj/item/storage/box/ammo/a556_42/ap
	name = "box of armor-piercing 5.56x42mm CLIP ammo"
	desc = "A box of standard 5.56x42mm CLIP armor-piercing ammo."
	icon_state = "a556_42box_big-ap"

PREFAB_STACK_HELPER(a556_42/ap, a556_42/ap)

// 7.62x40mm CLIP (FA2 Rifles)
/obj/item/storage/box/ammo/a762_40
	name = "box of 7.62x40mm CLIP ammo"
	desc = "A box of standard 7.62x40mm CLIP ammo."
	icon_state = "a762_40box_big"

PREFAB_STACK_HELPER(a762_40, a762_40)

/obj/item/storage/box/ammo/a762_40/inteq
	icon_state = "a762_40box_big_inteq"

/obj/item/storage/box/ammo/a762_40/hp
	name = "box of hollow-point 7.62x40mm CLIP ammo"
	desc = "A box of standard 7.62x40mm CLIP hollow-point ammo."
	icon_state = "a762_40box_big-hp"

PREFAB_STACK_HELPER(a762_40/hp, a762_40/hp)

/obj/item/storage/box/ammo/a762_40/ap
	name = "box of armor-piercing 7.62x40mm CLIP  ammo"
	desc = "A box of standard 7.62x40mm CLIP armor-piercing ammo."
	icon_state = "a762_40box_big-ap"

PREFAB_STACK_HELPER(a762_40/ap, a762_40/ap)

/obj/item/storage/box/ammo/a762_40/rubber
	name = "box of rubber 7.62x40mm CLIP ammo"
	desc = "A box of standard 7.62x40mm CLIP rubber ammo."
	icon_state = "a762_40box_big-rubbershot"

PREFAB_STACK_HELPER(a762_40/rubber, a762_40/rubber)

//.308 (F4, Invictus, etc.)

/obj/item/storage/box/ammo/a308
	name = "box of .308 ammo"
	desc = "A box of standard .308 ammo."
	icon_state = "a308box-HP"

PREFAB_STACK_HELPER(a308, a308)

/obj/item/storage/box/ammo/a308/inteq
	icon_state = "a308box"

/obj/item/storage/box/ammo/a308/hp
	name = "box of hollow-point .308 ammo"
	desc = "A box of .308 hollow-point ammo."
	icon_state = "a308box-hp-hp"

PREFAB_STACK_HELPER(a308/hp, a308/hp)

/obj/item/storage/box/ammo/a308/ap
	name = "box of armor-piercing .308 ammo"
	desc = "A box of .308 armor-piercing ammo."
	icon_state = "a308box-hp-ap"

PREFAB_STACK_HELPER(a308/ap, a308/ap)

//.299 Eoehoma Caseless (E-40)

/obj/item/storage/box/ammo/c299
	name = "box of .299 Eoehoma caseless ammo"
	desc = "A box of .299 Eoehoma caseless, for use with the E-40 hybrid assault rifle."
	icon_state = "299box"

PREFAB_STACK_HELPER(c299, caseless/c299)

//2x15/3x20 Tav/Deu'Sha

/obj/item/storage/box/ammo/c215
	name = "box of short 2x15mm dart magazines"
	desc = "A box of short 2x15mm dart magazines, for the Rectifier gauss pistol and Convergence light gauss rifle."
	icon_state = "2x15box"

/obj/item/storage/box/ammo/c215/PopulateContents()
	var/static/items_inside = list(
		/obj/item/ammo_box/magazine/cs_gauss/pistol = 4)
	generate_items_inside(items_inside,src)

/obj/item/storage/box/ammo/c215/shock
	name = "box of short 2x15mm shock dart magazines"
	desc = "A box of short 2x15mm shock dart magazines, for when it's better to bring someone back alive."
	icon_state = "2x15box"

/obj/item/storage/box/ammo/c215/shock/PopulateContents()
	var/static/items_inside = list(
		/obj/item/ammo_box/magazine/cs_gauss/pistol/shock = 4)
	generate_items_inside(items_inside,src)

/obj/item/storage/box/ammo/c215/long
	name = "box of long 2x15mm dart magazines"
	desc = "A box of long 2x15mm dart magazines, for the Convergence light gauss rifle."
	icon_state = "2x15box"

/obj/item/storage/box/ammo/c215/long/PopulateContents()
	var/static/items_inside = list(
		/obj/item/ammo_box/magazine/cs_gauss = 4)
	generate_items_inside(items_inside,src)

/obj/item/storage/box/ammo/c215/long/shock
	name = "box of long 2x15mm shock dart magazines"
	desc = "A box of long 2x15mm shock dart magazines, for the Convergence light gauss rifle."
	icon_state = "2x15box"

/obj/item/storage/box/ammo/c215/long/shock/PopulateContents()
	var/static/items_inside = list(
		/obj/item/ammo_box/magazine/cs_gauss/shock = 4)
	generate_items_inside(items_inside,src)

/obj/item/storage/box/ammo/c320
	name = "box of 3x20mm dart magazines"
	desc = "A box of long 3x20mm dart magazines, for the Vector gauss rifle."
	icon_state = "3x20box"

/obj/item/storage/box/ammo/c320/PopulateContents()
	var/static/items_inside = list(
		/obj/item/ammo_box/magazine/cs_gauss/rifle = 4)
	generate_items_inside(items_inside,src)

/obj/item/storage/box/ammo/c320/shock
	name = "box of 3x20mm dart magazines"
	desc = "A box of long 3x20mm shock dart magazines, for the Vector gauss rifle."
	icon_state = "3x20box"

/obj/item/storage/box/ammo/c320/shock/PopulateContents()
	var/static/items_inside = list(
		/obj/item/ammo_box/magazine/cs_gauss/rifle/shock = 4)
	generate_items_inside(items_inside,src)
