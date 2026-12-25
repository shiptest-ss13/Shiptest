// Defines for AI grenade actions

// Explosives and grenades
// The least fuse a grenade can have left for AI to try throwing it back, rather than it going off in their hand
#define AI_THROW_BACK_MINIMUM_FUSE (1.5 SECONDS)
// How far from AI a live grenade can land for it to go and throw it back,
#define AI_THROW_BACK_REACH 2
// Extra fuse time it needs for each step to it on top of AI_THROW_BACK_MINIMUM_FUSE
#define AI_THROW_BACK_STEP_TIME (0.2 SECONDS)
// How long AI takes to react to a grenade landing by them before it can grab it to throw back
#define AI_THROW_BACK_REACTION_TIME (1 SECONDS)
// What AI's chance to throw a grenade back is multiplied by when it's boxed in with it, with no straight way out
#define AI_CORNERED_THROW_BACK_FACTOR 2
// How close a live explosive has to be for AI to notice it without seeing it, like an IED in a sack or something landing by them in the dark
#define AI_EXPLOSIVE_NOTICE_RANGE 3
// How much further than an explosive's blast AI gets clear by, and keeps clear of until it goes off
#define AI_EXPLOSIVE_SAFETY_MARGIN 2
// How often AI trapped near an explosive looks again for a way out, in case one's opened up
#define AI_TRAPPED_LOOK_INTERVAL (1 SECONDS)

// Blackboard keys
///The live explosive we're running from, like a primed grenade
#define BB_BASIC_MOB_FLEEING_EXPLOSIVE "BB_basic_fleeing_explosive"
///Where the explosive was when we made our route, so we replan if it moves
#define BB_BASIC_MOB_FLEEING_FROM_TURF "BB_basic_fleeing_from_turf"
///When we next look for a way out, if we're trapped in reach of the explosive, as a world.time
#define BB_BASIC_MOB_NEXT_ESCAPE_LOOK "BB_basic_next_escape_look"
///Percent chance we throw a grenade by us back rather than running from it, and TRUE while we're going to
#define BB_BASIC_MOB_THROW_BACK_CHANCE "BB_basic_throw_back_chance"
#define BB_BASIC_MOB_THROWING_BACK "BB_basic_throwing_back"
///When we'll have got over the surprise of a grenade landing by us enough to grab it, as a world.time
#define BB_BASIC_MOB_THROW_BACK_AT "BB_basic_throw_back_at"
///Whether the explosive we're fleeing was thrown by our side, so we got clear without calling it, and call it if someone picks it up to throw it back
#define BB_BASIC_MOB_FLEEING_OUR_OWN "BB_basic_fleeing_our_own"
///What grenade we throw, how many we've got left, and when we can next throw one
#define BB_BASIC_MOB_GRENADE_TYPE "BB_basic_grenade_type"
#define BB_BASIC_MOB_GRENADES_LEFT "BB_basic_grenades_left"
#define BB_BASIC_MOB_NEXT_GRENADE "BB_basic_next_grenade"
///When we next weigh up throwing a grenade, now there's reason to, and where we're throwing it once we have
#define BB_BASIC_MOB_GRENADE_DECISION_AT "BB_basic_grenade_decision_at"
#define BB_BASIC_MOB_GRENADE_AIM "BB_basic_grenade_aim"
///Somewhere we're moving to so we can throw from there, as we're too close, too far or have no clear throw from where we are, and when we give up getting there
#define BB_BASIC_MOB_GRENADE_SPOT "BB_basic_grenade_spot"
#define BB_BASIC_MOB_GRENADE_SPOT_UNTIL "BB_basic_grenade_spot_until"
///Who we're fighting that's stayed put, where, and since when, so we can tell when they're holding a spot and a grenade could be used
#define BB_BASIC_MOB_ENEMY_HELD_BY "BB_basic_enemy_held_by"
#define BB_BASIC_MOB_ENEMY_HELD_TURF "BB_basic_enemy_held_turf"
#define BB_BASIC_MOB_ENEMY_HELD_SINCE "BB_basic_enemy_held_since"
///Mid-throw: when we prime the grenade, the primed one in our hand, and when we let it go
#define BB_BASIC_MOB_GRENADE_PRIME_AT "BB_basic_grenade_prime_at"
#define BB_BASIC_MOB_HELD_GRENADE "BB_basic_held_grenade"
#define BB_BASIC_MOB_GRENADE_THROW_AT "BB_basic_grenade_throw_at"
