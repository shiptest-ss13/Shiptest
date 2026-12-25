#define OVERMAP_GENERATOR_NONE "none"
#define OVERMAP_GENERATOR_SOLAR "solar_system"
#define OVERMAP_GENERATOR_RANDOM "random"
#define OVERMAP_GENERATOR_JSON "json"

// Star spectral types. A star's visible color is based on this.
// Only loosely adherent to real spectral types, because real spectral types
// are actually just a tool for classifying stellar emission spectra and
// don't exactly correspond to different "types" of star.
#define STAR_O 0 // Very hot/bright blue giant (IRL some of these are main-sequence)
#define STAR_B 1 // Bright blue main sequence star / blue giant / white dwarf
#define STAR_A 2 // Light blue main sequence star / cool blue giant/dwarf
#define STAR_F 3 // White main sequence star
#define STAR_G 4 // Yellow main sequence star / yellow giant
#define STAR_K 5 // Orange main sequence star / hot red giant
#define STAR_M 6 // Red dwarf or red giant
#define STAR_L 7 // Cool red dwarf/giant OR very warm brown dwarf
#define STAR_T 8 // Medium brown dwarf
#define STAR_Y 9 // Very cool brown dwarf

//Amount of times the overmap generator will attempt to place something before giving up
#define MAX_OVERMAP_PLACEMENT_ATTEMPTS 5


//Possible dynamic encounter types
#define DYNAMIC_WORLD_LAVA "lava"
#define DYNAMIC_WORLD_ICE "ice"
#define DYNAMIC_WORLD_SAND "sand"
#define DYNAMIC_WORLD_JUNGLE "jungle"
#define DYNAMIC_WORLD_ROCKPLANET "rock"
#define DYNAMIC_WORLD_BEACHPLANET "beach"
#define DYNAMIC_WORLD_WASTEPLANET "waste"
#define DYNAMIC_WORLD_MOON "moon"

//spawnable but unused dynamic encounter types
#define DYNAMIC_WORLD_WATERPLANET "waterplanet" //minor planets
#define DYNAMIC_WORLD_DESERT "desertplanet"
#define DYNAMIC_WORLD_SHROUDED "shroudedplanet"
#define DYNAMIC_WORLD_BATTLEFIELD "battlefieldplanet"
#define DYNAMIC_WORLD_SNOWBALL "snowball"
#define DYNAMIC_WORLD_DUSTBALL "dustball"
#define DYNAMIC_WORLD_SUPERFLAT "superflat"

#define DYNAMIC_WORLD_ASTEROID "asteroid" //celestial bodies
#define DYNAMIC_WORLD_MINOR_PLANET "minor"
#define DYNAMIC_WORLD_SPACERUIN "space"
#define DYNAMIC_WORLD_SPACE_NO_RUIN "empty space"
#define DYNAMIC_WORLD_GAS_GIANT "gas giant"
#define DYNAMIC_WORLD_PLASMA_GIANT "plasma giant"

#define DYNAMIC_WORLD_TEST "test"

// Default time_of_day_weights for planet types
// can override at the planet level
#define PLANET_DEFAULT_TIMES_OF_DAY list(\
	/datum/time_of_day/day = 50,\
	/datum/time_of_day/dawn = 18,\
	/datum/time_of_day/dusk = 18,\
	/datum/time_of_day/night = 14,\
)

// no atmos no dawn/dusk but run surprise!
#define PLANET_MOON_TIMES_OF_DAY list(\
	/datum/time_of_day/day = 55,\
	/datum/time_of_day/night = 35,\
	/datum/time_of_day/eclipse = 10,\
)

// update_planet_lighting results
#define PLANET_LIGHTING_FAILED 0
#define PLANET_LIGHTING_APPLIED 1
/// Stored, and used when the level loads
#define PLANET_LIGHTING_PENDING 2

//Possible ship states
#define OVERMAP_SHIP_IDLE "idle"
#define OVERMAP_SHIP_FLYING "flying"
#define OVERMAP_SHIP_ACTING "acting"
#define OVERMAP_SHIP_DOCKING "docking"
#define OVERMAP_SHIP_UNDOCKING "undocking"

// Ship join modes. The string values are player-facing, so be careful modifying them. Be sure to update ShipSelect.js if you add to/change these!
#define SHIP_JOIN_MODE_CLOSED "Locked"
#define SHIP_JOIN_MODE_APPLY "Apply"
#define SHIP_JOIN_MODE_OPEN "Open"

// Ship application states. Some of the string values are player-facing, so be careful modifying them.
#define SHIP_APPLICATION_UNFINISHED "unfinished"
#define SHIP_APPLICATION_CANCELLED "cancelled"
#define SHIP_APPLICATION_PENDING "pending"
#define SHIP_APPLICATION_ACCEPTED "accepted"
#define SHIP_APPLICATION_DENIED "denied"

///Used to get the turf on the "physical" overmap representation.
#define OVERMAP_TOKEN_TURF(x_pos, y_pos, system) locate(system.overmap_vlevel.low_x + system.overmap_vlevel.reserved_margin + x_pos - 1, system.overmap_vlevel.low_y + system.overmap_vlevel.reserved_margin + y_pos - 1, system.overmap_vlevel.z_value)

///Name of the file used for ship name random selection, if any new categories are added be sure to add them to the schema, too!
#define SHIP_NAMES_FILE "ship_names.json"

// Burn direction defines
#define BURN_NONE 0
#define BURN_STOP -1

// How the autopilot treats an overmap event
#define AUTOPILOT_HAZARD_BLOCK "block" // Routed around
#define AUTOPILOT_HAZARD_FIELD "field" // Flown through under the event's safe_speed
#define AUTOPILOT_HAZARD_SOFT "soft" // Avoided when a reasonable detour exists

// The filepath used to store the admin-controlled next round outpost map override.
#define SAFEZONE_OVERRIDE_FILEPATH "data/safezone_override.json"
//filepath used to store the admin-controlled wilderness overrides
#define WILDERNESS_OVERRIDE_FILEPATH "data/wildzone_override.json"

// Converts ores to colors, meant for examining planets on the overmap
#define ORES_TO_COLORS_LIST list(\
		/obj/item/stack/ore/iron = "#87423b",\
		/obj/item/stack/ore/silver = "#593441",\
		/obj/item/stack/ore/uranium = "#d2d46e",\
		/obj/item/stack/ore/gold = "#ffe88c",\
		/obj/item/stack/ore/plasma =  "#dd4cc0",\
		/obj/item/stack/ore/diamond = "#7a95c4",\
		/obj/item/stack/ore/titanium = "#ab9a61",\
		)

// Ship interactions with overmap objects and such.

//Used by ships
#define INTERACTION_OVERMAP_DOCK "Dock to Specific Location"
#define INTERACTION_OVERMAP_QUICKDOCK "Quick Dock"
#define INTERACTION_OVERMAP_HAIL "Hail"
#define INTERACTION_OVERMAP_INTERDICTION "Reverse Dock (Interdiction)"
//Used by empty space
#define INTERACTION_OVERMAP_SETSIGNALSPRITE "Set Signal Appearance"
//Used by jump points
#define INTERACTION_OVERMAP_JUMPTO "Jump to Next System?"

//Used to end an interaction if a target object has them
#define INTERACTION_OVERMAP_SELECTED "ERROR" //use this to end the interaction without failing

//All the 'shipmodules' a ship can have.
#define SHIPMODULE_BSDRIVE "bluespace_drive"
#define SHIPMODULE_HELMCONSOLE "helm_console"
#define SHIPMODULE_TRANSPONDER "transponder"
#define SHIPMODULE_CLOAKING "cloaking"

//the color assignments used by overmaps TODO: make overmap objects use these instead of the old hardcoded assignments
#define STARSYSTEM_COLOR_PRIMARY_COLOR "primary"
#define STARSYSTEM_COLOR_SECONDARY_COLOR "secondary"

#define STARSYSTEM_COLOR_HAZARD_PRIMARY_COLOR "hazard_primary"
#define STARSYSTEM_COLOR_HAZARD_SECONDARY_COLOR "hazard_secondary"

#define STARSYSTEM_COLOR_PRIMARY_STRUCTURE_COLOR "structure_primary"
#define STARSYSTEM_COLOR_SECONDARY_STRUCTURE_COLOR "structure_secondary"
