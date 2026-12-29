/// Direct combat-related skills. Pistol and longarm proficiency, hand-to-hand, etc.
#define SKILL_CAT_COMBAT "Combat"
/// Survival skills. Includes skills that improve survivability, or provide utility.
#define SKILL_CAT_SURVIVAL "Survival"
/// Medical and chemistry skills. Used for diagnosing and treating medical problems.
#define SKILL_CAT_MEDICINE "Medicine"
/// Practical skills. Repair robots, mine rocks, pilot exosuits.
#define SKILL_CAT_UTILITY "Utility"
/// Languages.
#define SKILL_CAT_LANGUAGE "Languages"

#define ALL_SKILL_CATEGORIES list(SKILL_CAT_COMBAT, SKILL_CAT_SURVIVAL, SKILL_CAT_MEDICINE, SKILL_CAT_UTILITY, SKILL_CAT_LANGUAGE)

#define ABILITY_STR "Strength"
#define ABILITY_FIN "Finesse"
#define ABILITY_END "Endurance"
#define ABILITY_INT "Intellect"
#define ABILITY_PER "Perception"

#define ALL_ABILITIES list(ABILITY_STR, ABILITY_FIN, ABILITY_END, ABILITY_INT, ABILITY_PER)

#define ABILITY_MIDPOINT 5
#define ABILITY_MAX 9
#define ABILITY_POINTS_TOTAL 27

/// Checks for a skill in a mob's mind.
#define HAS_SKILL(mob, skill) (mob?.mind?.skills[skill])
