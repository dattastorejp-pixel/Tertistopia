extends RefCounted
class_name ElementalReactionCatalogue

# 70 authored reaction definitions. Mixed triples with two unique elements
# normalize to their pair key in ElementalReactionEngine.
const REACTIONS: Dictionary = {
	"Water+Water": {"name":"Tidal Crush","elements":["Water","Water"],"multiplier":1,"target":"single","effects":["slow"],"healing_percent":0,"shield_percent":0},
	"Earth+Earth": {"name":"Stonebreaker","elements":["Earth","Earth"],"multiplier":1.1,"target":"single","effects":["attack_weaken"],"healing_percent":0,"shield_percent":0},
	"Chaos+Chaos": {"name":"Entropic Rupture","elements":["Chaos","Chaos"],"multiplier":1.2,"target":"single","effects":["skip"],"healing_percent":0,"shield_percent":0},
	"Wind+Wind": {"name":"Gale Cutter","elements":["Wind","Wind"],"multiplier":1.05,"target":"single","effects":[],"healing_percent":0,"shield_percent":0},
	"Fire+Fire": {"name":"Flameburst","elements":["Fire","Fire"],"multiplier":1.15,"target":"single","effects":["burn"],"healing_percent":0,"shield_percent":0},
	"Electric+Electric": {"name":"Shockwave","elements":["Electric","Electric"],"multiplier":1.1,"target":"single","effects":["skip"],"healing_percent":0,"shield_percent":0},
	"Heal+Heal": {"name":"Restoration","elements":["Heal","Heal"],"multiplier":0.7,"target":"single","effects":[],"healing_percent":10,"shield_percent":0},
	"Water+Water+Water": {"name":"Tsunami","elements":["Water","Water","Water"],"multiplier":1.25,"target":"all","effects":[],"healing_percent":0,"shield_percent":0},
	"Earth+Earth+Earth": {"name":"Cataclysm","elements":["Earth","Earth","Earth"],"multiplier":1.2,"target":"all","effects":[],"healing_percent":0,"shield_percent":0},
	"Chaos+Chaos+Chaos": {"name":"Reality Collapse","elements":["Chaos","Chaos","Chaos"],"multiplier":1.3,"target":"all","effects":[],"healing_percent":0,"shield_percent":0},
	"Wind+Wind+Wind": {"name":"Worldstorm","elements":["Wind","Wind","Wind"],"multiplier":1.15,"target":"all","effects":[],"healing_percent":0,"shield_percent":0},
	"Fire+Fire+Fire": {"name":"Inferno","elements":["Fire","Fire","Fire"],"multiplier":1.25,"target":"all","effects":["burn"],"healing_percent":0,"shield_percent":0},
	"Electric+Electric+Electric": {"name":"Thunderstorm","elements":["Electric","Electric","Electric"],"multiplier":1.2,"target":"all","effects":[],"healing_percent":0,"shield_percent":0},
	"Heal+Heal+Heal": {"name":"Divine Renewal","elements":["Heal","Heal","Heal"],"multiplier":0.85,"target":"all","effects":[],"healing_percent":20,"shield_percent":0},
	"Earth+Water": {"name":"Mudslide","elements":["Water","Earth"],"multiplier":1.2,"target":"single","effects":["slow"],"healing_percent":0,"shield_percent":0},
	"Chaos+Water": {"name":"Abyssal Surge","elements":["Water","Chaos"],"multiplier":1.25,"target":"single","effects":["skip"],"healing_percent":0,"shield_percent":0},
	"Water+Wind": {"name":"Tempest Tide","elements":["Water","Wind"],"multiplier":0.9,"target":"all","effects":[],"healing_percent":0,"shield_percent":0},
	"Fire+Water": {"name":"Vapor","elements":["Water","Fire"],"multiplier":1.15,"target":"single","effects":["burn"],"healing_percent":0,"shield_percent":0},
	"Electric+Water": {"name":"Overload Current","elements":["Water","Electric"],"multiplier":1,"target":"all","effects":[],"healing_percent":0,"shield_percent":0},
	"Heal+Water": {"name":"Sacred Spring","elements":["Water","Heal"],"multiplier":0.8,"target":"single","effects":[],"healing_percent":10,"shield_percent":0},
	"Chaos+Earth": {"name":"Ruinfall","elements":["Earth","Chaos"],"multiplier":1.3,"target":"single","effects":["attack_weaken"],"healing_percent":0,"shield_percent":0},
	"Earth+Wind": {"name":"Dust Devil","elements":["Earth","Wind"],"multiplier":1,"target":"all","effects":[],"healing_percent":0,"shield_percent":0},
	"Earth+Fire": {"name":"Magma Burst","elements":["Earth","Fire"],"multiplier":1.25,"target":"single","effects":["burn"],"healing_percent":0,"shield_percent":0},
	"Earth+Electric": {"name":"Seismic Discharge","elements":["Earth","Electric"],"multiplier":1.15,"target":"all","effects":[],"healing_percent":0,"shield_percent":0},
	"Earth+Heal": {"name":"Living Fortress","elements":["Earth","Heal"],"multiplier":0.75,"target":"single","effects":[],"healing_percent":10,"shield_percent":20},
	"Chaos+Wind": {"name":"Rift Cyclone","elements":["Chaos","Wind"],"multiplier":1.2,"target":"all","effects":["skip"],"healing_percent":0,"shield_percent":0},
	"Chaos+Fire": {"name":"Entropy Flare","elements":["Chaos","Fire"],"multiplier":1.35,"target":"single","effects":["burn"],"healing_percent":0,"shield_percent":0},
	"Chaos+Electric": {"name":"Paradox Surge","elements":["Chaos","Electric"],"multiplier":1.25,"target":"single","effects":["skip"],"healing_percent":0,"shield_percent":0},
	"Chaos+Heal": {"name":"Transmutation","elements":["Chaos","Heal"],"multiplier":0.9,"target":"single","effects":[],"healing_percent":10,"shield_percent":0},
	"Fire+Wind": {"name":"Firestorm","elements":["Wind","Fire"],"multiplier":1.25,"target":"all","effects":["burn"],"healing_percent":0,"shield_percent":0},
	"Electric+Wind": {"name":"Tempest Circuit","elements":["Wind","Electric"],"multiplier":1.15,"target":"all","effects":["skip"],"healing_percent":0,"shield_percent":0},
	"Heal+Wind": {"name":"Zephyr Blessing","elements":["Wind","Heal"],"multiplier":0.85,"target":"single","effects":[],"healing_percent":10,"shield_percent":0},
	"Electric+Fire": {"name":"Plasma Nova","elements":["Fire","Electric"],"multiplier":1.35,"target":"all","effects":[],"healing_percent":0,"shield_percent":0},
	"Fire+Heal": {"name":"Phoenix Rebirth","elements":["Fire","Heal"],"multiplier":1,"target":"single","effects":["burn"],"healing_percent":20,"shield_percent":0},
	"Electric+Heal": {"name":"Divine Current","elements":["Electric","Heal"],"multiplier":0.9,"target":"all","effects":["attack_weaken"],"healing_percent":10,"shield_percent":0},
	"Chaos+Earth+Water": {"name":"Abyssal Cataclysm","elements":["Water","Earth","Chaos"],"multiplier":1.55,"target":"all","effects":["attack_weaken"],"healing_percent":0,"shield_percent":0},
	"Earth+Water+Wind": {"name":"Monsoon Rupture","elements":["Water","Earth","Wind"],"multiplier":1.35,"target":"all","effects":["slow"],"healing_percent":0,"shield_percent":0},
	"Earth+Fire+Water": {"name":"Volcanic Deluge","elements":["Water","Earth","Fire"],"multiplier":1.6,"target":"all","effects":["burn"],"healing_percent":0,"shield_percent":0},
	"Earth+Electric+Water": {"name":"Stormquake","elements":["Water","Earth","Electric"],"multiplier":1.5,"target":"all","effects":["skip"],"healing_percent":0,"shield_percent":0},
	"Earth+Heal+Water": {"name":"Sanctuary of Tides","elements":["Water","Earth","Heal"],"multiplier":1.15,"target":"single","effects":[],"healing_percent":20,"shield_percent":20},
	"Chaos+Water+Wind": {"name":"Maelstrom Rift","elements":["Water","Chaos","Wind"],"multiplier":1.5,"target":"all","effects":["skip"],"healing_percent":0,"shield_percent":0},
	"Chaos+Fire+Water": {"name":"Abyssal Inferno","elements":["Water","Chaos","Fire"],"multiplier":1.7,"target":"single","effects":["burn"],"healing_percent":0,"shield_percent":0},
	"Chaos+Electric+Water": {"name":"Voidstorm","elements":["Water","Chaos","Electric"],"multiplier":1.65,"target":"all","effects":["skip"],"healing_percent":0,"shield_percent":0},
	"Chaos+Heal+Water": {"name":"Abyssal Renewal","elements":["Water","Chaos","Heal"],"multiplier":1.2,"target":"single","effects":["attack_weaken"],"healing_percent":20,"shield_percent":0},
	"Fire+Water+Wind": {"name":"Steam Tempest","elements":["Water","Wind","Fire"],"multiplier":1.5,"target":"all","effects":["burn"],"healing_percent":0,"shield_percent":0},
	"Electric+Water+Wind": {"name":"Thunder Monsoon","elements":["Water","Wind","Electric"],"multiplier":1.55,"target":"all","effects":["skip"],"healing_percent":0,"shield_percent":0},
	"Heal+Water+Wind": {"name":"Celestial Rain","elements":["Water","Wind","Heal"],"multiplier":1.15,"target":"all","effects":[],"healing_percent":20,"shield_percent":0},
	"Electric+Fire+Water": {"name":"Plasma Eruption","elements":["Water","Fire","Electric"],"multiplier":1.7,"target":"all","effects":["burn"],"healing_percent":0,"shield_percent":0},
	"Fire+Heal+Water": {"name":"Phoenix Spring","elements":["Water","Fire","Heal"],"multiplier":1.25,"target":"single","effects":["burn"],"healing_percent":25,"shield_percent":0},
	"Electric+Heal+Water": {"name":"Sacred Storm","elements":["Water","Electric","Heal"],"multiplier":1.25,"target":"all","effects":[],"healing_percent":20,"shield_percent":0},
	"Chaos+Earth+Wind": {"name":"Shattered Dimension","elements":["Earth","Chaos","Wind"],"multiplier":1.55,"target":"all","effects":["attack_weaken"],"healing_percent":0,"shield_percent":0},
	"Chaos+Earth+Fire": {"name":"Worldbreaker","elements":["Earth","Chaos","Fire"],"multiplier":1.75,"target":"single","effects":["burn"],"healing_percent":0,"shield_percent":0},
	"Chaos+Earth+Electric": {"name":"Ruin Engine","elements":["Earth","Chaos","Electric"],"multiplier":1.65,"target":"all","effects":["skip"],"healing_percent":0,"shield_percent":0},
	"Chaos+Earth+Heal": {"name":"Eternal Bastion","elements":["Earth","Chaos","Heal"],"multiplier":1.2,"target":"single","effects":[],"healing_percent":20,"shield_percent":20},
	"Earth+Fire+Wind": {"name":"Scorched Lands","elements":["Earth","Wind","Fire"],"multiplier":1.5,"target":"all","effects":["burn"],"healing_percent":0,"shield_percent":0},
	"Earth+Electric+Wind": {"name":"Thundercrag","elements":["Earth","Wind","Electric"],"multiplier":1.45,"target":"all","effects":["skip"],"healing_percent":0,"shield_percent":0},
	"Earth+Heal+Wind": {"name":"Verdant Shelter","elements":["Earth","Wind","Heal"],"multiplier":1.15,"target":"all","effects":[],"healing_percent":20,"shield_percent":20},
	"Earth+Electric+Fire": {"name":"Magma Reactor","elements":["Earth","Fire","Electric"],"multiplier":1.7,"target":"all","effects":["burn"],"healing_percent":0,"shield_percent":0},
	"Earth+Fire+Heal": {"name":"Phoenix Crucible","elements":["Earth","Fire","Heal"],"multiplier":1.3,"target":"single","effects":["burn"],"healing_percent":20,"shield_percent":0},
	"Earth+Electric+Heal": {"name":"Aegis Conductor","elements":["Earth","Electric","Heal"],"multiplier":1.25,"target":"all","effects":[],"healing_percent":20,"shield_percent":20},
	"Chaos+Fire+Wind": {"name":"Apocalypse Vortex","elements":["Chaos","Wind","Fire"],"multiplier":1.75,"target":"all","effects":["burn"],"healing_percent":0,"shield_percent":0},
	"Chaos+Electric+Wind": {"name":"Rift Lightning","elements":["Chaos","Wind","Electric"],"multiplier":1.65,"target":"all","effects":["skip"],"healing_percent":0,"shield_percent":0},
	"Chaos+Heal+Wind": {"name":"Astral Rebirth","elements":["Chaos","Wind","Heal"],"multiplier":1.25,"target":"all","effects":[],"healing_percent":20,"shield_percent":0},
	"Chaos+Electric+Fire": {"name":"Annihilation Core","elements":["Chaos","Fire","Electric"],"multiplier":1.85,"target":"single","effects":["burn"],"healing_percent":0,"shield_percent":0},
	"Chaos+Fire+Heal": {"name":"Infernal Salvation","elements":["Chaos","Fire","Heal"],"multiplier":1.35,"target":"single","effects":["burn"],"healing_percent":20,"shield_percent":0},
	"Chaos+Electric+Heal": {"name":"Divine Paradox","elements":["Chaos","Electric","Heal"],"multiplier":1.3,"target":"all","effects":["skip"],"healing_percent":20,"shield_percent":0},
	"Electric+Fire+Wind": {"name":"Solar Tempest","elements":["Wind","Fire","Electric"],"multiplier":1.75,"target":"all","effects":["burn"],"healing_percent":0,"shield_percent":0},
	"Fire+Heal+Wind": {"name":"Radiant Phoenix","elements":["Wind","Fire","Heal"],"multiplier":1.35,"target":"all","effects":["burn"],"healing_percent":20,"shield_percent":0},
	"Electric+Heal+Wind": {"name":"Heavenly Circuit","elements":["Wind","Electric","Heal"],"multiplier":1.3,"target":"all","effects":[],"healing_percent":20,"shield_percent":20},
	"Electric+Fire+Heal": {"name":"Eternal Supernova","elements":["Fire","Electric","Heal"],"multiplier":1.5,"target":"all","effects":["burn"],"healing_percent":20,"shield_percent":0}
}


static func get_definition(reaction_key: String) -> Dictionary:
	return REACTIONS.get(reaction_key, {}).duplicate(true)


static func has_definition(reaction_key: String) -> bool:
	return REACTIONS.has(reaction_key)


static func all_definitions() -> Dictionary:
	return REACTIONS.duplicate(true)
