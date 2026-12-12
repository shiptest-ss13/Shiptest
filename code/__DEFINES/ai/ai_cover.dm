// Defines for AI taking cover and picking where they want to fight from

// Picking somewhere to hide or fight from
///The nearest spot out of their sight that'll do
#define AI_HIDE_NEAREST "nearest"
///The spot that'll do nearest to the enemy, like lying in wait to jump them when they come out
#define AI_HIDE_NEAR_THREAT "near threat"
///The spot that'll do furthest from them, like falling back
#define AI_HIDE_FAR_FROM_THREAT "far from threat"
///Penalise cover if it knows it's exposed to threats
#define AI_COVER_EXPOSED_PENALTY 3
#define AI_COVER_ENEMY_MEMORY (5 SECONDS)
///How much worse cover is for each tile outside the range it fights at
#define AI_COVER_OUT_OF_RANGE_PENALTY 2

// Cover
///Where we're taking cover. While set, the cover subtree is in charge of where we stand
#define BB_BASIC_MOB_TAKING_COVER_TURF "BB_basic_taking_cover_turf"
///Where we're stepping out of cover to fire from, while we do
#define BB_BASIC_MOB_PEEK_TURF "BB_basic_peek_turf"
///Where we were firing from before we got out of sight to reload, so we can go back
#define BB_BASIC_MOB_RELOAD_LEFT_FROM "BB_basic_reload_left_from"
///Somewhere we thought was cover, until we got shot there, so we don't go back to it
#define BB_BASIC_MOB_BAD_COVER_TURF "BB_basic_bad_cover_turf"
///When we last checked our cover was still safe, and from where, so we don't trace every shot line every time we plan
#define BB_BASIC_MOB_COVER_CHECKED_AT "BB_basic_cover_checked_at"
#define BB_BASIC_MOB_COVER_CHECKED_FROM "BB_basic_cover_checked_from"
///Where we're fighting from, behind cover like sandbags or out of sight of a target dug in behind theirs
#define BB_BASIC_MOB_FIGHTING_COVER_TURF "BB_basic_fighting_cover_turf"
///Until when we're keeping out of sight of a target dug in behind cover we can't match, rather than walking back into their line of fire
#define BB_BASIC_MOB_HIDING_FROM_ENTRENCHED_UNTIL "BB_basic_hiding_from_entrenched_until"
///When we next look for somewhere to fight from
#define BB_BASIC_MOB_NEXT_COVER_SEARCH "BB_basic_next_cover_search"
///When we next look for somewhere to hide, after looking and finding nowhere
#define BB_BASIC_MOB_NEXT_HIDE_SEARCH "BB_basic_next_hide_search"
