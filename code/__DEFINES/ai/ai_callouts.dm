// Defines for what human basicmob speaking and emotes

// Things a mob can call out in a fight
///Spotted someone for itself, rather than being told about them
#define AI_CALLOUT_SPOTTED "spotted"
///Shot by someone it can't see
#define AI_CALLOUT_TAKING_FIRE "taking fire"
///Hurt while fighting someone it can see
#define AI_CALLOUT_HURT "hurt"
///Its shot or blow put someone down, but they aren't dead
#define AI_CALLOUT_TARGET_DOWN "target down"
///Its shot or blow killed someone
#define AI_CALLOUT_TARGET_KILLED "target killed"
///Its shot hit someone in the head, and they're still up.
#define AI_CALLOUT_HEADSHOT "headshot"
///AI_CALLOUT_TARGET_DOWN for a hit that would've been AI_CALLOUT_HEADSHOT
#define AI_CALLOUT_HEADSHOT_DOWN "headshot down"
///AI_CALLOUT_TARGET_KILLED for a hit that would've been AI_CALLOUT_HEADSHOT
#define AI_CALLOUT_HEADSHOT_KILLED "headshot killed"
///Someone it's fighting went down where it could see, with nobody of its side having put them there, like from bleeding
#define AI_CALLOUT_TARGET_DROPPED "target dropped"
///Someone it's fighting died where it could see, with nobody of its side having killed them, like a downed one bleeding out
#define AI_CALLOUT_TARGET_DIED "target died"
///About to finish off someone downed up close, the warning to whoever might save them
#define AI_CALLOUT_EXECUTING "executing"
///An ally in earshot died
#define AI_CALLOUT_ALLY_DOWN "ally down"
///Lost sight of its target and is going to look for them
#define AI_CALLOUT_LOST_THEM "lost them"
///Lost sight of its target and is staying put
#define AI_CALLOUT_HOLDING "holding"
///Firing blind at where it last saw its target
#define AI_CALLOUT_SUPPRESSING "suppressing"
///Out of ammo and reloading
#define AI_CALLOUT_RELOADING "reloading"
///Closing in on someone it can see
#define AI_CALLOUT_PUSHING "pushing"
///Backing off from someone who's got too close, without running away
#define AI_CALLOUT_FALLING_BACK "falling back"
///Heard enemy gunfire it can't see, and is going to check it out
#define AI_CALLOUT_HEARD_GUNFIRE "heard gunfire"
///Going around something between it and its target
#define AI_CALLOUT_FLANKING "flanking"
///Getting out of air we can't breathe, or vacuum and too little air without a sealed suit
#define AI_CALLOUT_BAD_AIR "bad air"
///Getting out of somewhere too hot for us
#define AI_CALLOUT_TOO_HOT "too hot"
///Getting out of somewhere too cold for us
#define AI_CALLOUT_TOO_COLD "too cold"
///Getting out of the weather
#define AI_CALLOUT_WEATHER "weather"
///Now and then while fighting someone it can see
#define AI_CALLOUT_TAUNT "taunt"
///Now and then as it lands a blow on someone, who's still standing
#define AI_CALLOUT_MELEE "melee"
///Lost its nerve and is falling back
#define AI_CALLOUT_BROKEN "broken"
///Saw an explosive about to go off nearby, and is getting clear
#define AI_CALLOUT_GRENADE "grenade"
///Throwing a grenade of its own
#define AI_CALLOUT_GRENADE_OUT "grenade_out"
///One of its side's stingbangs or flashbangs put down someone they were fighting
#define AI_CALLOUT_TARGETS_STUNNED "targets_stunned"
///Someone it's fighting was seen changing magazines or heard dry firing, so its side can make the most of it
#define AI_CALLOUT_ENEMY_RELOADING "enemy_reloading"
///Enough of its side are lying in wait for the same someone, so they all go for them at once
#define AI_CALLOUT_CHARGE "charge"
///A commander ordering those of its side fighting with it to push up, see /datum/ai_planning_subtree/order_push
#define AI_CALLOUT_ORDER_PUSH "order push"
///One of its side who gives orders was attacked, so the rest turn on whoever did it, see ai_commander_attacked()
#define AI_CALLOUT_PROTECT_COMMANDER "protect commander"
///One of its side who gave orders has died, in place of AI_CALLOUT_ALLY_DOWN
#define AI_CALLOUT_COMMANDER_DOWN "commander down"
///A commander that's turned wary telling those of its side fighting with it to hold with it, see /datum/component/ai_morale/proc/order_squad()
#define AI_CALLOUT_ORDER_HOLD "order hold"
///A commander whose nerve's gone telling those of its side fighting with it to fall back with it
#define AI_CALLOUT_ORDER_RETREAT "order retreat"
///A cardboard box it can see just moved, see /datum/ai_planning_subtree/investigate_box
#define AI_CALLOUT_SUSPICIOUS "suspicious"
///It looked into something suspicious, like a box that moved, and decided it was nothing
#define AI_CALLOUT_LOST_INTEREST "lost interest"
///It's found someone hiding, like in a cardboard box that moved once too often
#define AI_CALLOUT_FOUND_HIDING "found hiding"
///Shooting anyway, past one of its own being used as a shield
#define AI_CALLOUT_SHOOTING_THROUGH_ALLY "shooting_through_ally"
///Throwing a grenade back where it came from
#define AI_CALLOUT_THROW_BACK "throw_back"
///Chatting to pass the time, with nobody to fight
#define AI_CALLOUT_IDLE "idle"
///Knocked flat
#define AI_CALLOUT_KNOCKED_DOWN "knocked_down"
///Blinded by a flash
#define AI_CALLOUT_FLASHED "flashed"
///Caught in tear gas or pepper spray
#define AI_CALLOUT_GASSED "gassed"
///Slowdown instead of knockdown, for mobs that we set to not get knocked down
#define AI_CALLOUT_STAGGERED "staggered"
///Pulled itself together after breaking
#define AI_CALLOUT_RALLIED "rallied"
///Whispered with its last breath
#define AI_CALLOUT_DEATH_RATTLE "death rattle"
///Just turned wary, as an ally died nearby
#define AI_CALLOUT_WARY "wary"
///Just turned emboldened, as its side put someone down and has the numbers
#define AI_CALLOUT_EMBOLDENED "emboldened"
///Shot at with nowhere to take cover, so staying put looks like the choice it is
#define AI_CALLOUT_NO_COVER "no cover"
///An ally just died, and there's nobody else of ours left in earshot
#define AI_CALLOUT_LAST_STANDING "last standing"
///Can see someone it has no way to get to
#define AI_CALLOUT_CANT_REACH "cant reach"
///Its kill left nobody for it or its allies in earshot to fight, so as far as they know, they've won
#define AI_CALLOUT_ALL_CLEAR "all clear"
///Gave up on someone who got away, and nobody in earshot has anyone else to fight
#define AI_CALLOUT_GOT_AWAY "got away"
///Breaking through to someone it can see but can't get at, like smashing or shooting out the window between them
#define AI_CALLOUT_BREACHING "breaching"
///Bringing allies it's come across into a fight they weren't in yet, like running past them
#define AI_CALLOUT_RAISING_ALARM "raising alarm"
///Someone it put down is back on their feet
#define AI_CALLOUT_GETTING_UP "getting up"
///It's caught fire
#define AI_CALLOUT_ON_FIRE "on fire"
///It's patting out one of its own who's on fire
#define AI_CALLOUT_PUTTING_OUT "putting out"
///It's burning, and walking into who it's fighting to set them alight too
#define AI_CALLOUT_SPREADING_FIRE "spreading fire"
///One of its own just shot it
#define AI_CALLOUT_FRIENDLY_FIRE "friendly fire"
///Starting to patch itself up with its medical supplies
#define AI_CALLOUT_PATCHING_UP "patching up"

// Answers, said by an ally a moment after the line they answer, so it's a conversation rather than one voice
///Asking an ally who just got hurt how they're doing, answered with AI_CALLOUT_STATUS_OK or AI_CALLOUT_STATUS_BAD
#define AI_CALLOUT_CHECK_IN "check in"
///Answering AI_CALLOUT_CHECK_IN, with more than half our health left
#define AI_CALLOUT_STATUS_OK "status ok"
///Answering AI_CALLOUT_CHECK_IN, with half our health or less
#define AI_CALLOUT_STATUS_BAD "status bad"
///Answering AI_CALLOUT_LOST_THEM with which way we last saw them, put in the line where it says %DIRECTION
#define AI_CALLOUT_LAST_SEEN "last seen"
///Answering AI_CALLOUT_LOST_THEM with nothing new
#define AI_CALLOUT_NO_SIGN "no sign"
///Answering AI_CALLOUT_RELOADING, as one who can see who we're fighting
#define AI_CALLOUT_COVERING "covering"

// How often a mob talks, and how long it waits to
///How long after one urgent callout, said over everything else, before another can be
#define AI_CALLOUT_INTERRUPT_GAP (2 SECONDS)
///How long after the fight seems over we check it still is, before saying so
#define AI_CALLOUT_FIGHT_OVER_DELAY (3 SECONDS)
///How long after one of a group speaks the rest in earshot stay quiet, so they talk one at a time. Urgent lines, answers and last words still cut in.
#define AI_CALLOUT_TURN_GAP (1.5 SECONDS)
///The most chatter (non action/urgent lines) a group says in one AI_CALLOUT_TURN_GAP.
#define AI_CALLOUT_CHATTER_PER_TURN 2
///How long after a line an ally answers it
#define AI_CALLOUT_ANSWER_DELAY rand(1 SECONDS, 1.5 SECONDS)
///How much damage, before armour, our shots have to do to someone's head within AI_HEADSHOT_CALLOUT_WINDOW for AI_CALLOUT_HEADSHOT
#define AI_HEADSHOT_CALLOUT_DAMAGE 30
///How long our head hits on someone add up towards AI_HEADSHOT_CALLOUT_DAMAGE, about a volley
#define AI_HEADSHOT_CALLOUT_WINDOW (1 SECONDS)
///How long AI takes to call out someone it downed or killed, picked between these, as if making sure first rather than the instant they drop
#define AI_CALLOUT_CONFIRM_DELAY_MIN (0.6 SECONDS)
#define AI_CALLOUT_CONFIRM_DELAY_MAX (1.2 SECONDS)
///How long after seeing someone go down or die AI waits to say so itself, so whoever of its side put them there gets to first, see AI_CALLOUT_TARGET_DROPPED
#define AI_CALLOUT_WITNESS_DELAY (0.5 SECONDS)
