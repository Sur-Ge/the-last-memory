class_name DialogueScripts
extends RefCounted

static func get_npc_dialogue(npc_id: String, gm) -> Dictionary:
	match npc_id:
		"bram":
			return _bram_dialogue(gm)
		"vesper":
			return _vesper_dialogue(gm)
		"mira":
			return _mira_dialogue(gm)
		"garret":
			return _garret_dialogue(gm)
		"soren":
			return _soren_dialogue(gm)
		"lyra":
			return _lyra_dialogue(gm)
	return {}

static func _bram_dialogue(gm) -> Dictionary:
	if gm.get_flag("bram_locket_returned"):
		return {
			"speaker": "Elder Bram",
			"portrait": "res://assets/sprites/portraits/portrait_bram.png",
			"nodes": {
				"start": {
					"text": "The fire burns steadier with her locket warm in my palm. Thank you, Elian. Keep following the river east—Vesper waits at the stone weir.",
					"choices": [
						{"label": "Rest well, Bram.", "next": "end"}
					]
				}
			}
		}
	if gm.get_node("/root/InventoryManager").has_item("wooden_locket"):
		return {
			"speaker": "Elder Bram",
			"portrait": "res://assets/sprites/portraits/portrait_bram.png",
			"nodes": {
				"start": {
					"text": "Is that... cedarwood? You went into the mossy ruins for an old man's ghosts?",
					"choices": [
						{"label": "Give him the Carved Cedar Locket.", "next": "give_locket", "effects": {"remove_item": ["wooden_locket", 1], "set_flag": ["bram_locket_returned", true], "complete_quest": "q_bram_locket", "add_item": ["memory_tonic", 2], "rel": ["bram", 2]}},
						{"label": "Ask who the locket belonged to first.", "next": "ask_sister"}
					]
				},
				"ask_sister": {
					"text": "Her name was Clara. The Pale Quiet took her voice two centuries ago, and I was terrified I'd forget her face too. Only this carving kept her real.",
					"choices": [
						{"label": "Hand him the locket gently.", "next": "give_locket", "effects": {"remove_item": ["wooden_locket", 1], "set_flag": ["bram_locket_returned", true], "complete_quest": "q_bram_locket", "add_item": ["memory_tonic", 2], "rel": ["bram", 2]}}
					]
				},
				"give_locket": {
					"text": "May your lantern never gutter out, my friend. Take these Lantern Brews—and listen closely: I have met you before, Elian. Every thirty years you wake in that clearing with a new letter and the same fierce eyes.",
					"choices": [
						{"label": "What?! Why didn't you tell me sooner?", "next": "truth"},
						{"label": "Thank you, Bram. I'll find the truth ahead.", "next": "end"}
					]
				},
				"truth": {
					"text": "Because the last time I told you everything at once, the grief broke you before you even reached the Valley. Walk the path one memory at a time. She is waiting.",
					"choices": [
						{"label": "I understand. I won't stop.", "next": "end"}
					]
				}
			}
		}

	if not gm.get_flag("met_bram"):
		return {
			"speaker": "Elder Bram",
			"portrait": "res://assets/sprites/portraits/portrait_bram.png",
			"nodes": {
				"start": {
					"text": "Careful, traveler—step into the firelight. That amber lantern at your hip... I haven't seen a Memory Flame burn so clearly in thirty winters.",
					"choices": [
						{"label": "Do you know me? I woke up with no memories—only this letter.", "next": "letter", "effects": {"set_flag": ["met_bram", true], "advance_quest": ["q_awakening", 1]}},
						{"label": "Who are you, and what happened to this forest?", "next": "forest", "effects": {"set_flag": ["met_bram", true], "advance_quest": ["q_awakening", 1]}}
					]
				},
				"letter": {
					"text": "Your own handwriting, isn't it? Keep that letter close. A curse called the Pale Quiet has been erasing names for three hundred years. North-east of here stand mossy ruins—something calls to your lantern there.",
					"choices": [
						{"label": "Could I help you with anything while I'm out there?", "next": "locket_quest"},
						{"label": "I'll search the ruins right away.", "next": "end"}
					]
				},
				"forest": {
					"text": "I am Bram, a keeper of embers. Three centuries ago the world began forgetting itself—first songs, then faces, then whole villages. Only flames and stubborn hearts push back the mist.",
					"choices": [
						{"label": "Is there anything you lost in these woods?", "next": "locket_quest"},
						{"label": "Where should I go first?", "next": "letter"}
					]
				},
				"locket_quest": {
					"text": "In truth... Briar Stalkers dragged my sister's cedar locket toward the old ruins to the northeast. If you chance upon it, I would be deeply grateful. And watch your blade—dodge when their eyes flare violet!",
					"choices": [
						{"label": "I'll recover your sister's locket.", "next": "end", "effects": {"start_quest": "q_bram_locket", "rel": ["bram", 1]}},
						{"label": "I'll keep an eye out if it's on my way.", "next": "end", "effects": {"start_quest": "q_bram_locket"}}
					]
				}
			}
		}

	return {
		"speaker": "Elder Bram",
		"portrait": "res://assets/sprites/portraits/portrait_bram.png",
		"nodes": {
			"start": {
				"text": "The ruins lie northeast of the river bend, and the eastern bridge leads to the Valley of Waters. Remember to rest by any campfire if your strength fades.",
				"choices": [
					{"label": "I'll return once I've searched the ruins.", "next": "end"}
				]
			}
		}
	}

static func _vesper_dialogue(gm) -> Dictionary:
	if gm.get_flag("boss_tide_serpent_defeated"):
		return {
			"speaker": "Vesper, River Warden",
			"portrait": "res://assets/sprites/portraits/portrait_vesper.png",
			"nodes": {
				"start": {
					"text": "Listen to the river now—clear as glass! When that serpent dissolved, a piece of my own past rushed back. We built this stone weir together once, Elian. Cross north to the Village whenever you are ready.",
					"choices": [
						{"label": "Wait—we knew each other?", "next": "remember"},
						{"label": "Thank you, Vesper. Take care of the valley.", "next": "end"}
					]
				},
				"remember": {
					"text": "Aye... you had a stubborn smile even then. You told me bridges aren't made of stone—they're made of people refusing to leave others stranded. Go find Lyra. I'll keep the waters safe.",
					"choices": [
						{"label": "I won't forget you, Vesper.", "next": "end", "effects": {"rel": ["vesper", 1]}}
					]
				}
			}
		}
	return {
		"speaker": "Vesper, River Warden",
		"portrait": "res://assets/sprites/portraits/portrait_vesper.png",
		"nodes": {
			"start": {
				"text": "Halt there, lantern-bearer. The northern bridge into the Village is cut off by a churning malice—the Tide Serpent has nested beneath the sunken weir.",
				"choices": [
					{"label": "How do I calm the waters?", "next": "serpent", "effects": {"start_quest": "q_valley_shrine", "advance_quest": ["q_valley_shrine", 1], "set_flag": ["met_vesper", true]}},
					{"label": "What's inside the waterfall cave to the west?", "next": "cave", "effects": {"start_quest": "q_valley_shrine", "set_flag": ["met_vesper", true]}}
				]
			},
			"serpent": {
				"text": "Cross the southern timber bridge toward the sunken weir island. When the Serpent coils, dodge its lunge and strike its glowing crest! Here—take some berries before you wade in.",
				"choices": [
					{"label": "I'll defeat the Tide Serpent.", "next": "end", "effects": {"add_item": ["forest_berry", 2], "rel": ["vesper", 1]}}
				]
			},
			"cave": {
				"text": "An old miner's grotto behind the spray. Rumor says veins of Star-Iron still gleam on the cavern floor—valuable to any smith left alive in the Village.",
				"choices": [
					{"label": "Good to know. Now tell me about the Tide Serpent.", "next": "serpent"}
				]
			}
		}
	}

static func _mira_dialogue(gm) -> Dictionary:
	if gm.get_flag("mira_resolved"):
		var told_truth = gm.get_flag("choice_mira_truth")
		return {
			"speaker": "Mira",
			"portrait": "res://assets/sprites/portraits/portrait_mira.png",
			"nodes": {
				"start": {
					"text": "The square feels quiet without the Name-Thief lurking... " + ("Hurts as it does, knowing their names gives my grief somewhere to rest. Thank you for telling me the truth." if told_truth else "Maybe one morning I'll look up and see them walking up the lane again. Thank you for keeping the lamp lit with me."),
					"choices": [
						{"label": "Stay safe, Mira. The dawn will come.", "next": "end"}
					]
				}
			}
		}
	if gm.get_flag("boss_name_thief_defeated"):
		return {
			"speaker": "Mira",
			"portrait": "res://assets/sprites/portraits/portrait_mira.png",
			"nodes": {
				"start": {
					"text": "The bell... I heard it ring! And that awful shadow at the tower is gone. You found the Ledger of Names, didn't you? Tell me honestly... are my neighbors coming back?",
					"choices": [
						{"label": "[Truth] They dissolved into the Pale Quiet, Mira. But their names remain in the ledger—we can remember them.", "next": "truth", "effects": {"set_flags": {"mira_resolved": true, "choice_mira_truth": true}, "complete_quest": "q_village_bell", "add_item": ["memory_shard", 1], "rel": ["mira", 2]}},
						{"label": "[Comfort] Keep lighting the candles, Mira. When the curse breaks, perhaps the mist will return them.", "next": "comfort", "effects": {"set_flags": {"mira_resolved": true, "choice_mira_truth": false}, "complete_quest": "q_village_bell", "add_item": ["memory_tonic", 2], "rel": ["mira", 1]}}
					]
				},
				"truth": {
					"text": "(Mira presses the ledger to her chest, tears catching the lantern light.) ...Thank you for not lying to me. It hurts, Elian—but forgetting them would have hurt worse. Take this Memory Shard I kept hidden beneath my sill.",
					"choices": [
						{"label": "We will carry their names forward.", "next": "end"}
					]
				},
				"comfort": {
					"text": "(Mira wipes her eyes and manages a fragile smile.) Then I won't stop tending these lamps. Take these warm tonics for the road ahead—the Ashen Forest east of here is merciless.",
					"choices": [
						{"label": "Keep the flame alive, Mira.", "next": "end"}
					]
				}
			}
		}
	return {
		"speaker": "Mira",
		"portrait": "res://assets/sprites/portraits/portrait_mira.png",
		"nodes": {
			"start": {
				"text": "Oh—a living traveler! Please keep your voice low... Something stalks the Bell Tower to the north. Every night it steals another word from my mind. Yesterday I forgot my mother's bread recipe.",
				"choices": [
					{"label": "I'll drive the shadow from the Bell Tower.", "next": "help", "effects": {"start_quest": "q_village_bell", "advance_quest": ["q_village_bell", 1]}},
					{"label": "Who else is still here?", "next": "others", "effects": {"start_quest": "q_village_bell"}}
				]
			},
			"help": {
				"text": "Be careful—it splits into illusions and strikes fast. Also check the eastern cottages for the Village Ledger if you can.",
				"choices": [
					{"label": "I'll return once the tower is safe.", "next": "end"}
				]
			},
			"others": {
				"text": "Only Garret at the cold forge to the south. He barely speaks unless someone brings him Star-Iron to hammer.",
				"choices": [
					{"label": "I'll talk to Garret and clear the Bell Tower.", "next": "end"}
				]
			}
		}
	}

static func _garret_dialogue(gm) -> Dictionary:
	if gm.get_flag("blade_reforged"):
		return {
			"speaker": "Garret, Smith",
			"portrait": "res://assets/sprites/portraits/portrait_garret.png",
			"nodes": {
				"start": {
					"text": "That Star-Iron edge sings when you swing it, doesn't it? Good steel remembers the hands that shaped it.",
					"choices": [
						{"label": "Best blade I could ask for, Garret.", "next": "end"}
					]
				}
			}
		}
	if gm.get_node("/root/InventoryManager").get_count("star_iron") >= 2:
		return {
			"speaker": "Garret, Smith",
			"portrait": "res://assets/sprites/portraits/portrait_garret.png",
			"nodes": {
				"start": {
					"text": "Hold on... that blue gleam in your pack—Star-Iron Ore! Give me two chunks and a breath of bellows, and I'll reforge your Echo Blade properly.",
					"choices": [
						{"label": "Reforge the Echo Blade! (-2 Star-Iron Ore)", "next": "forged", "effects": {"remove_item": ["star_iron", 2], "add_item": ["echo_blade_reforged", 1], "set_flag": ["blade_reforged", true], "complete_quest": "q_garret_forge", "upgrade_attack": 15, "rel": ["garret", 2]}},
						{"label": "Maybe in a moment.", "next": "end"}
					]
				},
				"forged": {
					"text": "CLANG! ...Hah! Look at that edge—bright as memory at midnight. Your strikes hit far harder now. Make it count.",
					"choices": [
						{"label": "Thank you, Garret!", "next": "end"}
					]
				}
			}
		}
	return {
		"speaker": "Garret, Smith",
		"portrait": "res://assets/sprites/portraits/portrait_garret.png",
		"nodes": {
			"start": {
				"text": "Hmph. Cold anvil, cold forge... Nothing worth hammering anymore. Unless you bring me 2 Star-Iron Ore from the Valley caverns or the eastern ridges—then I'll reforge your blade.",
				"choices": [
					{"label": "I'll bring you 2 Star-Iron Ore.", "next": "end", "effects": {"start_quest": "q_garret_forge"}}
				]
			}
		}
	}

static func _soren_dialogue(gm) -> Dictionary:
	if gm.get_flag("soren_resolved"):
		return {
			"speaker": "Soren",
			"portrait": "res://assets/sprites/portraits/portrait_soren.png",
			"nodes": {
				"start": {
					"text": "Go on up the mountain pass, Elian. I'll stay here and keep the ash from swallowing the road behind you.",
					"choices": [
						{"label": "See you on the other side, Soren.", "next": "end"}
					]
				}
			}
		}
	return {
		"speaker": "Soren, the Hollowed",
		"portrait": "res://assets/sprites/portraits/portrait_soren.png",
		"nodes": {
			"start": {
				"text": "Stop right there, Elian. Three hundred years ago you refused to listen to me—and now you don't even remember why you fought me.",
				"choices": [
					{"label": "Soren... I found Lyra's diary. Why are you guarding the Mountain Gate?", "next": "argument"},
					{"label": "Step aside. I am going to free her.", "next": "argument"}
				]
			},
			"argument": {
				"text": "Free her?! Look around! Ash and ghosts! Every time you reset your memories, you bleed the world a little drier. Let the Silence finish its work—forgetting is painless! Why force people to remember what they lost?",
				"choices": [
					{"label": "[Compassion] Pain means they mattered, Soren. Share my lantern's warmth—you don't have to carry that bitterness alone.", "next": "spare", "effects": {"set_flags": {"soren_resolved": true, "choice_soren_spared": true}, "advance_quest": ["q_ashen_truth", 2], "add_item": ["memory_shard", 1], "rel": ["soren", 2]}},
					{"label": "[Resolve] I won't let you surrender everyone else's lives to silence. Stand down or fall.", "next": "strike", "effects": {"set_flags": {"soren_resolved": true, "choice_soren_spared": false}, "advance_quest": ["q_ashen_truth", 2], "add_item": ["memory_tonic", 2], "rel": ["soren", -1]}}
				]
			},
			"spare": {
				"text": "(The ash swirling around Soren's shoulders settles as your lantern light touches his face.) ...Still the same reckless fool. Fine. Go climb the Observatory. If you truly find a way to save her without destroying yourself... I'll witness it.",
				"choices": [
					{"label": "Thank you, old friend.", "next": "end"}
				]
			},
			"strike": {
				"text": "(Soren steps back into the drifting embers, his eyes hollow.) Then climb to your doom, Archivist. When the Sanctuary breaks you again, don't look for mercy in the ash.",
				"choices": [
					{"label": "Move past the gate toward the Mountains.", "next": "end"}
				]
			}
		}
	}

static func _lyra_dialogue(gm) -> Dictionary:
	if not gm.get_flag("boss_hollow_silence_defeated"):
		return {
			"speaker": "Lyra",
			"portrait": "res://assets/sprites/portraits/portrait_lyra.png",
			"nodes": {
				"start": {
					"text": "Elian...? You came back. No—wait—don't step closer! The Hollow Silence is waking around me. It feeds on every unmourned memory in Aethelgard!",
					"choices": [
						{"label": "I remember your name now, Lyra. I won't leave you inside the seal.", "next": "fight_start", "effects": {"advance_quest": ["q_last_memory", 1], "set_flag": ["trigger_final_boss", true]}},
						{"label": "Hold on—I will shatter the Silence right here!", "next": "fight_start", "effects": {"advance_quest": ["q_last_memory", 1], "set_flag": ["trigger_final_boss", true]}}
					]
				},
				"fight_start": {
					"text": "Then strike the Silence with everything your lantern holds—before it swallows us both!",
					"choices": [
						{"label": "Draw the Echo Blade!", "next": "end"}
					]
				}
			}
		}

	# Post-final-boss climax choices!
	var mem_count: int = gm.unlocked_memories.size()
	var can_true_ending: bool = mem_count >= 4 and gm.get_flag("choice_soren_spared")
	var choices := []
	if can_true_ending:
		choices.append({
			"label": "[True Ending — Dawn of Remembered Names] Bind the lantern to the living memories of Bram, Vesper, Mira, and Soren—breaking the curse forever while surrendering your immortality.",
			"next": "ending_true",
			"effects": {"set_flag": ["ending_id", "true_dawn"], "complete_quest": "q_last_memory"}
		})
	choices.append({
		"label": "[The Eternal Watch] Step into the Sanctuary seal yourself so Lyra can walk free in the sunlit world.",
		"next": "ending_watch",
		"effects": {"set_flag": ["ending_id", "eternal_watch"], "complete_quest": "q_last_memory"}
	})
	choices.append({
		"label": "[The Quiet Mercy] Extinguish the Memory Lantern together, granting the weary world a gentle, painless rest.",
		"next": "ending_quiet",
		"effects": {"set_flag": ["ending_id", "quiet_mercy"], "complete_quest": "q_last_memory"}
	})

	var intro := "The Hollow Silence is broken for a heartbeat, Elian... Look at the seal—it's cracking. Only one vessel can mend it, unless..."
	if can_true_ending:
		intro += " Wait. Your lantern isn't burning alone anymore! I can hear Bram's campfire, Vesper's river, Mira's bell, even Soren's quiet vigil echoing inside it!"
	else:
		intro += " (Tip: Uncovering at least 4 Memory Echoes and showing compassion to Soren unlocks a third way.)"

	return {
		"speaker": "Lyra",
		"portrait": "res://assets/sprites/portraits/portrait_lyra.png",
		"nodes": {
			"start": {
				"text": intro,
				"choices": choices
			},
			"ending_true": {
				"text": "You really found another way... Not two archivists hiding from sorrow, but an entire world willing to remember together. Take my hand, Elian. Let's walk down the mountain before the snow melts.",
				"choices": [
					{"label": "Watch the Ending", "next": "end", "effects": {"trigger_ending": "true_dawn"}}
				]
			},
			"ending_watch": {
				"text": "No, Elian—please! Don't lock yourself in the dark for me! ...Wait—why are you smiling? ...I swear I will find a way to bring you back, no matter how many lifetimes it takes.",
				"choices": [
					{"label": "Watch the Ending", "next": "end", "effects": {"trigger_ending": "eternal_watch"}}
				]
			},
			"ending_quiet": {
				"text": "Three hundred years of holding back the tide... Perhaps rest is not defeat. Hold me as the last ember fades, Elian.",
				"choices": [
					{"label": "Watch the Ending", "next": "end", "effects": {"trigger_ending": "quiet_mercy"}}
				]
			}
		}
	}
