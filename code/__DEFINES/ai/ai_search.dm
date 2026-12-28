// Defines for AI searching for someone, and cardboard box special interaction

// How a mob looks for a target it's lost sight of
///Walk to where we last saw them
#define AI_SEARCH_STYLE_INVESTIGATE "investigate"
///Stay put and watch where we last saw them
#define AI_SEARCH_STYLE_HOLD "hold"
///Stay put and fire at where we last saw them
#define AI_SEARCH_STYLE_SUPPRESS "suppress"

// How AI learnt about a target it can't see yet
///An ally called them out to us
#define AI_LEARNED_TOLD "told"
///We heard them shooting
#define AI_LEARNED_HEARD "heard"
///They shot us
#define AI_LEARNED_SHOT "shot"

// Cardboard boxes, see /datum/ai_planning_subtree/investigate_box
///The chance, each step a cardboard box with someone in it takes, that AI that can see it and isn't fighting anyone notices, from further than AI_BOX_NOTICE_NEAR_RANGE
#define AI_BOX_NOTICE_CHANCE 20
///Within this of AI, a moving box is noticed at AI_BOX_NOTICE_NEAR_CHANCE instead, and within AI_BOX_NOTICE_CLOSE_RANGE always, as there's no missing a box shuffling past your nose
#define AI_BOX_NOTICE_NEAR_RANGE 4
#define AI_BOX_NOTICE_NEAR_CHANCE 50
#define AI_BOX_NOTICE_CLOSE_RANGE 2
///Group boxes moving together as a single group
#define AI_BOX_GROUP_RANGE 3

// Searching for someone we've lost, or only heard
///Where we heard a noise with nobody to blame, like an explosion, near as we can tell, until when we look for it, and until when we look around once we're there
#define BB_BASIC_MOB_NOISE_TURF "BB_basic_noise_turf"
#define BB_BASIC_MOB_NOISE_UNTIL "BB_basic_noise_until"
#define BB_BASIC_MOB_NOISE_LOOK_UNTIL "BB_basic_noise_look_until"
///What we're breaking through to get to a noise we've no other way to
#define BB_BASIC_MOB_NOISE_SMASH_TARGET "BB_basic_noise_smash_target"
///A cardboard box we saw move, and how suspicious of it we are, 1 staring at it, 2 going to look at it, 3 sure someone is in it, and since when, see /datum/ai_planning_subtree/investigate_box
#define BB_BASIC_MOB_SUSPICIOUS_BOX "BB_basic_suspicious_box"
#define BB_BASIC_MOB_BOX_STAGE "BB_basic_box_stage"
#define BB_BASIC_MOB_BOX_STAGE_SINCE "BB_basic_box_stage_since"
///Where we stand to get a good look at BB_BASIC_MOB_SUSPICIOUS_BOX, and since when we've been stood there
#define BB_BASIC_MOB_BOX_LOOK_TURF "BB_basic_box_look_turf"
#define BB_BASIC_MOB_BOX_INSPECT_SINCE "BB_basic_box_inspect_since"
///Other boxes that moved along with BB_BASIC_MOB_SUSPICIOUS_BOX, within AI_BOX_GROUP_RANGE of it, as list(box = TRUE), which we're as suspicious of as it
#define BB_BASIC_MOB_BOX_GROUP "BB_basic_box_group"
///Boxes we looked into and decided were nothing, as list(box = until when we pay them no mind)
#define BB_BASIC_MOB_IGNORED_BOXES "BB_basic_ignored_boxes"
///TRUE once we've called out searching for our target, so we only say it once each time we lose them
#define BB_BASIC_MOB_SEARCH_CALLED_OUT "BB_basic_search_called_out"
///TRUE while all we know about our target is gunfire we heard
#define BB_BASIC_MOB_HEARD_TARGET "BB_basic_heard_target"
///Where we're sweeping around while looking for someone we only heard, how far out, how many more spots we'll check, and when we stop looking around the current one.
#define BB_BASIC_MOB_SWEEP_CENTER "BB_basic_sweep_center"
#define BB_BASIC_MOB_SWEEP_RADIUS "BB_basic_sweep_radius"
#define BB_BASIC_MOB_SWEEP_SPOTS_LEFT "BB_basic_sweep_spots_left"
#define BB_BASIC_MOB_SWEEP_PAUSE_UNTIL "BB_basic_sweep_pause_until"
///The search style we picked when we lost sight of our target, kept until we find them or give up
#define BB_BASIC_MOB_PICKED_SEARCH_STYLE "BB_basic_picked_search_style"
///How we're searching right now, after anything that changes our mind, so allies can tell who's already gone after them
#define BB_BASIC_MOB_ACTIVE_SEARCH_STYLE "BB_basic_active_search_style"
///Where we're moving up to, to keep one of ours who's gone after our target in sight while we cover them
#define BB_BASIC_MOB_OVERWATCH_TURF "BB_basic_overwatch_turf"
