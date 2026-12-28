class_name StoryData
extends RefCounted

const REGION_INFO := {
	"whispering_forest": {
		"title": "Whispering Forest",
		"subtitle": "Where the wind still remembers a single name",
		"scene": "res://scenes/regions/WhisperingForest.tscn",
		"music": "forest_ambient",
		"map_pos": Vector2(0.16, 0.72)
	},
	"valley_of_waters": {
		"title": "Valley of Waters",
		"subtitle": "Ancient cascades washing away centuries of silence",
		"scene": "res://scenes/regions/ValleyOfWaters.tscn",
		"music": "water_ambient",
		"map_pos": Vector2(0.32, 0.56)
	},
	"village_forgotten": {
		"title": "Village of the Forgotten",
		"subtitle": "Cold hearths waiting for doors to open again",
		"scene": "res://scenes/regions/VillageOfTheForgotten.tscn",
		"music": "village_ambient",
		"map_pos": Vector2(0.49, 0.45)
	},
	"ashen_forest": {
		"title": "Ashen Forest",
		"subtitle": "Charred roots beneath a weeping sky",
		"scene": "res://scenes/regions/AshenForest.tscn",
		"music": "ashen_ambient",
		"map_pos": Vector2(0.64, 0.62)
	},
	"mountains_silence": {
		"title": "Mountains of Silence",
		"subtitle": "Monoliths of the twin archivists",
		"scene": "res://scenes/regions/MountainsOfSilence.tscn",
		"music": "mountain_ambient",
		"map_pos": Vector2(0.76, 0.34)
	},
	"sanctuary_last_memory": {
		"title": "Sanctuary of the Last Memory",
		"subtitle": "Heart of the three-hundred-year vow",
		"scene": "res://scenes/regions/SanctuaryOfTheLastMemory.tscn",
		"music": "sanctuary_ambient",
		"map_pos": Vector2(0.88, 0.18)
	}
}

const ITEMS := {
	"forest_berry": {
		"name": "Sunlit Berries",
		"type": "consumable",
		"icon": "res://assets/sprites/ui/icon_berry.png",
		"heal": 20,
		"desc": "Sweet crimson berries growing near ancient moss. Restores 20 HP."
	},
	"healing_herb": {
		"name": "Silverleaf Herb",
		"type": "material",
		"icon": "res://assets/sprites/ui/icon_herb.png",
		"heal": 15,
		"desc": "Fragrant restorative leaf. Eat directly (+15 HP) or brew at a campfire."
	},
	"memory_tonic": {
		"name": "Lantern Brew",
		"type": "consumable",
		"icon": "res://assets/sprites/ui/icon_tonic.png",
		"heal": 55,
		"desc": "Warm herbal tonic brewed over campfire embers. Restores 55 HP."
	},
	"star_iron": {
		"name": "Star-Iron Ore",
		"type": "material",
		"icon": "res://assets/sprites/ui/icon_ore.png",
		"heal": 0,
		"desc": "Luminous meteoric iron prized by old smiths. Can reforge an Echo Blade."
	},
	"memory_shard": {
		"name": "Memory Shard",
		"type": "special",
		"icon": "res://assets/sprites/ui/icon_shard.png",
		"heal": 0,
		"desc": "Crystallized fragment of a preserved recollection. Strengthens Elian's lantern."
	},
	"letter_elian": {
		"name": "Letter in My Own Hand",
		"type": "document",
		"icon": "res://assets/sprites/ui/icon_letter.png",
		"doc_id": "letter_elian",
		"desc": "A weathered letter clutched when you awoke. Written in your own handwriting."
	},
	"wooden_locket": {
		"name": "Carved Cedar Locket",
		"type": "quest",
		"icon": "res://assets/sprites/ui/icon_locket.png",
		"desc": "Elder Bram's sister's locket, recovered from the mossy ruins."
	},
	"bell_clapper": {
		"name": "Bronze Bell Clapper",
		"type": "quest",
		"icon": "res://assets/sprites/ui/icon_clapper.png",
		"desc": "The missing heart of the Village Bell Tower."
	},
	"ledger_names": {
		"name": "Village Ledger of Names",
		"type": "document",
		"icon": "res://assets/sprites/ui/icon_letter.png",
		"doc_id": "ledger_names",
		"desc": "Pages of ink fading to blank parchment—save for three names at the end."
	},
	"lyra_diary_1": {
		"name": "Lyra's Torn Page",
		"type": "document",
		"icon": "res://assets/sprites/ui/icon_letter.png",
		"doc_id": "lyra_diary_1",
		"desc": "Found beside a charred ash tree. The ink smells faintly of lavender."
	},
	"archivist_seal": {
		"name": "Seal of the Twin Archivists",
		"type": "quest",
		"icon": "res://assets/sprites/ui/icon_shard.png",
		"desc": "Ancient stone key granting passage into the Sanctuary of the Last Memory."
	},
	"echo_blade_reforged": {
		"name": "Reforged Echo Blade",
		"type": "special",
		"icon": "res://assets/sprites/ui/icon_sword.png",
		"desc": "Tempered by Garret with Star-Iron. Greatly increases attack power."
	}
}

const DOCUMENTS := {
	"letter_elian": {
		"title": "Letter in My Own Hand",
		"body": "Elian,\n\nIf you are reading this, it means you have forgotten me again.\n\nEach time the lantern dims, you step back into the forest with empty eyes and a quiet heart. Do not blame yourself—that was the price we chose.\n\nIt doesn't matter how many times it happens. Follow the rivers north through the Valley, past the silent village, beyond the ash and the stone observatory.\n\nFind me before the world forgets us completely.\n\n— E."
	},
	"ruins_tablet": {
		"title": "Moss-Covered Tablet",
		"body": "\"Year 1 of the Pale Quiet:\nFirst the songs slipped from the shepherds' tongues. Then mothers hesitated before calling their children indoors at dusk. By winter, whole streets stood empty—not from war or plague, but because no living soul could picture the faces of those who dwelt there.\""
	},
	"ledger_names": {
		"title": "Village Ledger of Names",
		"body": "Most pages are completely blank—only faint indentations where ink once dried.\n\nOn the final sheet, scratched deeply with a trembling nib:\n\"Mira — baker's daughter, still lights the east lamp.\nGarret — smith, keeps cold tongs by his chair.\nToma — bell-ringer, waiting for one last chime.\"\n\nBeneath them, written in a different hand:\n\"Do not erase these three. Let them remember enough to grieve.\""
	},
	"lyra_diary_1": {
		"title": "Lyra's Diary — Entry 1,094",
		"body": "\"Elian came up the mountain thirty winters ago, looked right through me, and asked what ruin I was guarding.\n\nI could not bear to tell him how many times he had already promised to save me. So I smiled, lit his lantern, and let him go back down to try again.\n\nThe Hollow Silence inside me grows heavier every cycle. Soon there will be nothing left of 'Lyra'—only the grief of a world that forgot how to mourn.\""
	},
	"observatory_scroll": {
		"title": "Chronicle of the Twin Archivists",
		"body": "\"To arrest the Pale Quiet, Archivist Lyra drew the world's unmourned sorrow into the Sanctuary vessel—herself. Archivist Elian bound the Memory Lantern to human persistence: whenever the seal frays, he surrenders his past to rekindle the flame anew.\n\nYet a vessel cannot hold sorrow forever. Only a memory shared by living witnesses—not hoarded by two—can break the Silence.\""
	}
}

const MEMORIES := {
	"mem_1": {
		"title": "Memory I: Warm Ink & Rain",
		"region": "Whispering Forest",
		"text": "A flash of rain against stone glass. Someone laughs beside you, wiping ink from your knuckles. 'You always sign your letters too darkly, Elian.' You remember the weight of her hand—but not yet her name."
	},
	"mem_2": {
		"title": "Memory II: The Stone Weir",
		"region": "Valley of Waters",
		"text": "You stand beside a younger Vesper on an unfinished bridge. 'If the valley floods,' he laughs, 'who will cross?' You answer: 'Someone who refuses to leave anyone behind.'"
	},
	"mem_3": {
		"title": "Memory III: The Village Bell",
		"region": "Village of the Forgotten",
		"text": "Lanterns swinging in warm twilight. Bread cooling on Mira's sill, Garret's hammer ringing in rhythm. A festival before the Silence fell—you promised them the night would never swallow their homes."
	},
	"mem_4": {
		"title": "Memory IV: The Burning Oath",
		"region": "Ashen Forest",
		"text": "Smoke and desperate shouting. Soren begs you to stop: 'Let them forget! Pain is worse than absence!' You push forward with Lyra at your shoulder, refusing a painless lie."
	},
	"mem_5": {
		"title": "Memory V: The Twin Archivists",
		"region": "Mountains of Silence",
		"text": "The truth strikes like thunder. You were never a wanderer seeking a stranger. Three hundred years ago, you and Lyra split the burden of the world—she held the Silence, while you walked the endless loop to find a way to free her."
	},
	"mem_6": {
		"title": "Memory VI: Her Name",
		"region": "Sanctuary of the Last Memory",
		"text": "The lantern flares pure gold. You remember the exact cadence of her voice, the smell of crushed lavender, and the vow spoken before the seal closed: 'Wait for me—not as a monument, but as yourself.'"
	}
}

const QUESTS := {
	"q_awakening": {
		"title": "Fragments in the Mist",
		"type": "main",
		"desc": "Explore the Whispering Forest, speak with Elder Bram at his campfire, and seek the path north toward the Valley of Waters.",
		"steps": [
			"Speak with Elder Bram by the campfire",
			"Find the Memory Echo in the ancient ruins",
			"Cross the eastern bridge to the Valley of Waters"
		]
	},
	"q_bram_locket": {
		"title": "A Sister's Cedar Locket",
		"type": "side",
		"desc": "Elder Bram lost his sister's carved locket among the mossy ruins guarded by Briar Stalkers.",
		"steps": [
			"Recover the Carved Cedar Locket from the mossy ruins",
			"Return the locket to Elder Bram"
		]
	},
	"q_valley_shrine": {
		"title": "Voice of the Cascades",
		"type": "main",
		"desc": "Vesper the River Warden says the bridge to the Village is sealed by the Tide Serpent. Awaken the Valley Shrine and calm the waters.",
		"steps": [
			"Speak with Vesper by the broken river bridge",
			"Defeat the Tide Serpent at the Sunken Weir",
			"Cross into the Village of the Forgotten"
		]
	},
	"q_village_bell": {
		"title": "Ring for Those Who Remain",
		"type": "main",
		"desc": "Mira and the survivors are fading under the Name-Thief's veil. Restore the bell tower and confront the shadow stalking the square.",
		"steps": [
			"Speak with Mira in the Village square",
			"Defeat the Name-Thief haunting the Bell Tower",
			"Decide what truth to share with Mira"
		]
	},
	"q_garret_forge": {
		"title": "Star-Iron Echo",
		"type": "side",
		"desc": "Blacksmith Garret can reforge your Echo Blade if you bring him Star-Iron Ore from the Valley cave or Mountains.",
		"steps": [
			"Gather 2 Star-Iron Ore",
			"Bring the ore to Garret at his forge"
		]
	},
	"q_ashen_truth": {
		"title": "Through the Weeping Ash",
		"type": "main",
		"desc": "Cross the suffocating fog of the Ashen Forest, uncover Lyra's diary, and face Soren, the Hollowed Wanderer.",
		"steps": [
			"Find Lyra's Torn Page in the Ashen Forest",
			"Confront Soren at the northern ash gate",
			"Ascend the Mountains of Silence"
		]
	},
	"q_mountain_trial": {
		"title": "The Twin Archivists",
		"type": "main",
		"desc": "Reach the Observatory of Echoes, defeat the Archivist Sentinel, and claim the Seal to enter the Sanctuary.",
		"steps": [
			"Read the Chronicle at the Mountain Observatory",
			"Defeat the Archivist Sentinel",
			"Enter the Sanctuary of the Last Memory"
		]
	},
	"q_last_memory": {
		"title": "The Last Memory",
		"type": "main",
		"desc": "Confront the Hollow Silence inside the Sanctuary and decide the fate of Lyra, yourself, and Aethelgard.",
		"steps": [
			"Speak with Lyra in the Sanctuary",
			"Overcome the Hollow Silence",
			"Choose how the cycle ends"
		]
	}
}
