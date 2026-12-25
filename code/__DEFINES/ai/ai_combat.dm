// Defines for how AI-controlled basic mobs fight

// What a mob sees and hears, and how long it keeps someone in mind
///How long after losing sight of whoever we were fighting we still count as mid-fight, so someone ducking behind cover isn't a stranger again
#define AI_FIGHT_MEMORY (10 SECONDS)
///How far controller's mob can see, as it's set on its blackboard or the default
#define AI_VISION_RANGE(controller) (controller?.blackboard[BB_BASIC_MOB_VISION_RANGE] || AI_DEFAULT_VISION_RANGE)
///Whether controller's mob had eyes on someone it was fighting within memory
#define AI_RECENTLY_SAW_ENEMY(controller, memory) (!isnull(controller.blackboard[BB_BASIC_MOB_LAST_SAW_ENEMY_TIME]) && world.time - controller.blackboard[BB_BASIC_MOB_LAST_SAW_ENEMY_TIME] < (memory))
///Whether controller's mob was shot at within memory, never having been shot at counting as not
#define AI_RECENTLY_SHOT_AT(controller, memory) (!isnull(controller.blackboard[BB_BASIC_MOB_LAST_SHOT_TIME]) && world.time - controller.blackboard[BB_BASIC_MOB_LAST_SHOT_TIME] < (memory))
///Whether anything hurt controller's mob within memory
#define AI_RECENTLY_HURT(controller, memory) (!isnull(controller.blackboard[BB_BASIC_MOB_LAST_HURT_TIME]) && world.time - controller.blackboard[BB_BASIC_MOB_LAST_HURT_TIME] < (memory))
///Whether controller's movement gave up finding a way to thing within memory
#define AI_NO_PATH_TO_RECENTLY(controller, thing, memory) (controller.blackboard[BB_BASIC_MOB_NO_PATH_TO] == (thing) && world.time - controller.blackboard[BB_BASIC_MOB_NO_PATH_SINCE] < (memory))
///As AI_NO_PATH_TO_RECENTLY, but only while thing's still on spot, as somewhere else there might be a way to them
#define AI_NO_PATH_TO_THERE_RECENTLY(controller, thing, spot, memory) (AI_NO_PATH_TO_RECENTLY(controller, thing, memory) && controller.blackboard[BB_BASIC_MOB_NO_PATH_TARGET_TURF] == (spot))
// Planning a way through by breaking things
///How far past us and them, each way, we look for a way through
#define AI_BREACH_PLAN_MARGIN 4
///How many steps each hit to break something counts as, so a short way through a window beats a long way through crates
#define AI_BREACH_HIT_COST 2
///How many steps climbing something counts as, rather than breaking it
#define AI_BREACH_CLIMB_COST 3
///How long a planned way through holds, for as long as we and they stay put
#define AI_BREACH_PLAN_MEMORY (5 SECONDS)
// The least of its usual range a sound carries for AI, even with no air
#define AI_MINIMUM_SOUND_FACTOR 0.1
// How far AI with /datum/element/ai_hears_gunfire hears gunshots, in tiles. Walls can muffle sounds. Guns can set their own, see gunfire_hearing_range and suppressed_gunfire_hearing_range
#define AI_GUNFIRE_HEARING_RANGE 12
///Lasers are quieter than an unsuppressed gunshot
#define AI_LASER_HEARING_RANGE 8
///Suppressed shots carry this many times less far, as a divisor
#define AI_SUPPRESSED_HEARING_REDUCTION 3
///A shooter firing from the same spot, no louder, alerts mobs at most this often, so automatic fire isn't a scan per shot
#define AI_GUNFIRE_ALERT_COOLDOWN (2 SECONDS)
///Each wall between an AI mob and something it's trying to hear counts as this many more tiles of distance
#define AI_HEARING_WALL_PENALTY 3
// How far AI hears an explosion, in tiles, before adding twice its biggest blast range
#define AI_EXPLOSION_HEARING_RANGE 12
// How long AI goes looking for a noise it heard before giving up, and how far from home it'll go to, unless it has a leash of its own
#define AI_NOISE_MEMORY (20 SECONDS)
#define AI_NOISE_LEASH_DISTANCE 15
///Below this much light, as from /turf/proc/get_lumcount(), AI only makes someone out up close, see ai_can_see()
#define AI_DARKNESS_THRESHOLD SHADOW_SPECIES_LIGHT_THRESHOLD
/// How far AI sees into or through tactical smoke
#define AI_SMOKE_SPOTTING_RANGE 2
/// How far AI sees while stood in tactical smoke
#define AI_INSIDE_SMOKE_VISION_RANGE 4
///With at least this see_in_dark, AI sees in the dark as well as the light
#define AI_NIGHT_VISION 8
///How far AI sees, unless its sensor or BB_BASIC_MOB_VISION_RANGE says otherwise
#define AI_DEFAULT_VISION_RANGE 9
///How far a player sees around them before a scope widens it, which an AI's scope is worked out from
#define AI_PLAYER_VIEW_RADIUS 7

// Fighting at range: how far, how well aimed, and how many shots
// The range a mob fights at from range, unless it or its controller sets its own
#define AI_DEFAULT_RETREAT_DISTANCE 3
#define AI_DEFAULT_ENGAGE_DISTANCE 6
// How long after last firing at someone a mob's aim on them stays settled, after which its next volley at them counts as first contact again
#define AI_AIM_SETTLED_MEMORY (8 SECONDS)
// How many shots an AI with an automatic gun fires in a volley, if its type doesn't ask for more
#define AI_AUTOMATIC_BURST_SHOTS 4
// How many shots an AI with a single-shot handgun, like a pistol or revolver, fires in a volley
#define AI_HANDGUN_VOLLEY_SHOTS 2
// How much more to reduce the firerate of AI, and it's minimum interval
#define AI_VOLLEY_INTERVAL_MULTIPLIER 1.10
#define AI_MINIMUM_VOLLEY_INTERVAL (0.10 SECONDS)
///What AI assumes other people's shots get through, when working out if it's safe somewhere. Lasers that pass glass are the worst case, so glass is never cover.
#define AI_THREAT_SHOT_PASS_FLAGS (PASSTABLE | PASSGLASS | PASSGRILLE)
// The most shots a mob will put into something in its way, like a window, to shoot through it
#define AI_MAX_SHOTS_THROUGH_COVER 10

// How much a mob moves about in a fight
///Holds its ground, like someone lugging a machine gun or lining up a sniper shot, or wearing heavy gear
#define AI_MOBILITY_LOW 1
#define AI_MOBILITY_NORMAL 2
///Always on the move, darting about and jinking out of the way
#define AI_MOBILITY_HIGH 3
// How fast melee mobs move, whatever they're wearing, a touch slower than a running player, see RUN_DELAY
#define AI_MELEE_MOVE_DELAY 1.9

// Up close: pressing in, shoves, staggers and getting back up
///How long AI rushes in when one of its side's stingbangs or flashbangs put down everyone it was fighting, or one of its own is being used as a shield
#define AI_PRESS_TIME (6 SECONDS)
///How long one of its own can be in the way of its shots before AI closes in instead, like someone dragging one about as a shield
#define AI_SHIELDED_PUSH_TIME (4 SECONDS)
///How long a helpless one of its own can be kept in the way of its shots, like stunned over and over and dragged about as a shield, before AI shoots anyway
#define AI_SHIELDED_FIRE_TIME (10 SECONDS)
///Multiplier for how much more risk it'll take shooting any of their allies when broken, like panicked
#define AI_BROKEN_FRIENDLY_FIRE_TOLERANCE_MULT 2
///Multiplier for how much more risk it'll take friendly firing when blind firing
#define AI_BLIND_FRIENDLY_FIRE_TOLERANCE_MULT 0.5
///How long an ally can keep AI from firing before it looks for fighting cover or a way round with a clear shot
#define AI_ALLY_IN_LANE_MOVE_TIME (2 SECONDS)
///How far AI looks for an ally in the way of a shot that carries on past what it can see, like firing blind
#define AI_FRIENDLY_FIRE_LONG_LOOK_RANGE 15
// How long AI shoved away is off balance and can't swing, and how long after that before another shove can put it off balance again
#define AI_SHOVE_OFF_BALANCE_TIME (1.5 SECONDS)
#define AI_SHOVE_OFF_BALANCE_IMMUNITY (2 SECONDS)
// The longest AI that only staggers, rather than being knocked down, stays slowed
#define AI_STAGGER_MAX_TIME (5 SECONDS)
// How long AI takes after getting up from a knockdown before it can fire again, getting its gun back on target
#define AI_GET_UP_FIRE_DELAY (0.5 SECONDS)
// How far from where it was firing from AI can be and still go back there after getting out of sight to reload, so further means something else has since moved it on
#define AI_RELOAD_RETURN_RANGE 7

// Making sure someone's down
///How long AI with a gun holds its fire on someone who's just gone down, watching them to be sure.
#define AI_CONFIRM_DOWN_TIME (1 SECONDS)

// Finishing off a downed but alive target
///How far off someone downed can be for AI to walk over to finish them
#define AI_EXECUTION_RANGE 6
///How long since AI was last shot at before it'll walk over to finish someone off
#define AI_EXECUTION_CALM_TIME (5 SECONDS)
///How long a mob takes to finish an execution
#define AI_EXECUTION_TIME (6 SECONDS)
///How long AI leaves it before trying again, after being hurt in the middle of finishing someone off
#define AI_EXECUTION_RETRY_DELAY (5 SECONDS)
///Once AI's started finishing someone off, how close one of theirs still standing has to come for it to break off, rather than seeing it through while they look on
#define AI_EXECUTION_THREAT_RANGE 4
///How often AI in the middle of a fight looks for someone downed it could finish off from somewhere covered from the rest of theirs
#define AI_EXECUTION_CHANCE_INTERVAL (2 SECONDS)
///How long AI keeps following someone it's finishing off after losing sight of them, like round a corner, before looking for them like anyone else
#define AI_EXECUTION_LOST_SIGHT_TIME (3 SECONDS)
///A gun to the head
#define AI_EXECUTION_GUN "gun"
///A blade across the throat
#define AI_EXECUTION_BLADE "blade"
///A heavy weapon brought down on the head
#define AI_EXECUTION_HEAVY "heavy"

// Getting at someone past something in the way
// The most shots a mob will put into something in its way to break through to someone it can't otherwise get at, up to two of its magazines
#define AI_MAX_SHOTS_TO_BREACH 30
// Something in the way of someone a mob can't get at this quick to smash, like a bare grille, it always smashes rather than waiting
#define AI_CHEAP_BREACH_HITS 4
// How near someone we gave up on getting to has to be for us to check if there's a straight way to them now
#define AI_IGNORE_RECHECK_RANGE 8

// How long before harmful weather starts that AI heads for shelter
#define AI_WEATHER_SHELTER_LEAD (10 SECONDS)

// How a mob's feeling about a fight, for morale
///An ally just died nearby, so it digs in rather than pushing into whatever got them
#define AI_MORALE_WARY "wary"
///Its side just put someone down and has the numbers, so it presses the attack
#define AI_MORALE_EMBOLDENED "emboldened"
///Too many allies dead, or too badly outnumbered, so it falls back until it can pull itself together
#define AI_MORALE_BROKEN "broken"
///Whether controller's mob is feeling morale, one of the AI_MORALE_ defines
#define AI_MORALE_IS(controller, morale) (controller.blackboard[BB_BASIC_MOB_MORALE] == morale && controller.blackboard[BB_BASIC_MOB_MORALE_UNTIL] > world.time)

// Working together: raising the alarm, hotheads and commanders
///How long after last seeing whoever it was fighting AI still brings allies it comes across into it, as long as track_target keeps them in mind, so running a long way to its friends still raises the alarm
#define AI_REALERT_MEMORY (20 SECONDS)
///The chance a mob that fights up close is reckless, unless its type or a mapper says, charging rather than lying in wait for those with guns, see /mob/living/basic/human/var/melee_reckless
#define AI_MELEE_RECKLESS_CHANCE 25
///How recently one of its side has to have fired on whoever it's after, with a clear line, for AI that fights up close to go in under that covering fire rather than lie in wait
#define AI_COVERING_FIRE_TIME (3 SECONDS)
///How far a commander with a gun keeps from anyone closing in, at the least, so it isn't stood in the front line
#define AI_COMMANDER_RETREAT_DISTANCE 5
///How long after its side turned on whoever attacked a commander before they will again
#define AI_COMMANDER_GUARD_COOLDOWN (10 SECONDS)
///How long after its side saw one of theirs get shot before they'll react to seeing it shot again, see ai_witness_shooting()
#define AI_WITNESS_COOLDOWN (5 SECONDS)
///How far someone shooting at us from out of view has to have moved since their last shot before we change where we're heading for them
#define AI_SHOOTER_MOVED_DISTANCE 3
///Cooldown until the next time a commander can sound the alarm with a callout that has an alarm range
#define AI_COMMANDER_ALARM_COOLDOWN (60 SECONDS)

// Making the most of someone reloading
///How long after AI notices someone reloading or out of ammo it treats them as unable to shoot back, see ai_note_enemy_reloading()
#define AI_ENEMY_RELOAD_WINDOW (4 SECONDS)
///How far AI hears a gun dry firing, a quiet click
#define AI_DRY_FIRE_HEARING_RANGE 5
///How long before AI will take notice of the same someone reloading again, so it isn't a push every magazine
#define AI_ENEMY_RELOAD_NOTICE_COOLDOWN (10 SECONDS)
///The chance AI near someone reloading takes notice at all
#define AI_ENEMY_RELOAD_NOTICE_CHANCE 75
///Someone armed of theirs within this of whoever's reloading covers them, so those who'd rush in don't, see ai_reloader_covered()
#define AI_ENEMY_RELOAD_COVER_RANGE 5
///Whether who controller's mob is fighting is reloading or out of ammo, as far as it knows
#define AI_TARGET_RELOADING(controller) (world.time < controller.blackboard[BB_BASIC_MOB_TARGET_RELOADING_UNTIL])

///How long AI holding a post stays off it after breaking from it, for someone right on top of it or coming round where it can't cover from, kept up for as long as that lasts
#define AI_POST_BREAK_TIME (8 SECONDS)
///How much further than its post_radius AI that's broken from its post can go
#define AI_POST_BREAK_EXTRA_RADIUS 3
///Whether controller's mob has broken from the post it holds, for now
#define AI_POST_BROKEN(controller) (world.time < controller.blackboard[BB_BASIC_MOB_POST_BROKEN_UNTIL])

// Fire
///The cooldown for how often a mob tries to set someone else on fire
#define AI_FIRE_SPREAD_COOLDOWN (3 SECONDS)
///For fireproof mobs, how close to overheating they need to get before they want to stop being on fire.
#define AI_FIRE_SUIT_OVERHEAT_MARGIN 20

// What can be wrong with where a mob is stood
///The air's no good, or there's next to none of it
#define AI_ENVIRONMENT_UNBREATHABLE "unbreathable"
///Hot enough to hurt us
#define AI_ENVIRONMENT_TOO_HOT "too hot"
///Cold enough to hurt us
#define AI_ENVIRONMENT_TOO_COLD "too cold"
///Out in weather that's hurting us, or about to
#define AI_ENVIRONMENT_WEATHER "weather"
