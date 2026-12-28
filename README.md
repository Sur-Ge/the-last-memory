# THE LAST MEMORY

A complete 2D top-down narrative pixel-art RPG adventure built with **Godot 4.4.1 (GDScript)** and targeted for **Android** (`gl_compatibility` mobile renderer).

## Story
Three hundred years ago, the **Pale Quiet** began erasing names, memories, and eventually entire lives across the continent of Aethelgard. You awaken as **Elian** in the **Whispering Forest**, clutching a flickering Memory Lantern and a weathered letter written in your own handwriting:

> *"If you are reading this, it means you have forgotten me again. It doesn't matter how many times it happens. Find me before the world forgets us completely."*

## World & Regions
1. **Whispering Forest** — Awakening clearing, flowing river & wooden bridges, mossy ancient ruins, Elder Bram's campfire, Cedar Locket side quest, Memory Echo I, and Briar Stalkers.
2. **Valley of Waters** — Cascading waterfalls, stone & timber bridges, Star-Iron mineral cavern, Vesper the River Warden, Memory Echo II, and Boss: **Leviathan of the Sunken Weir**.
3. **Village of the Forgotten** — Ruined & candle-lit cottages, Mira & Blacksmith Garret, Village Ledger of Names, Bell Tower, Memory Echo III, and Boss: **The Name-Thief**.
4. **Ashen Forest** — Charred dead trees, ember fissures, thick drifting ash fog, Ash Wraiths, Lyra's Torn Diary, Memory Echo IV, and a pivotal moral choice with **Soren, the Hollowed**.
5. **Mountains of Silence** — Frost pines, snow-dusted plateaus, Observatory of Echoes, Chronicle of the Twin Archivists, Stone Sentinels, Memory Echo V, and Boss: **Archivist Sentinel**.
6. **Sanctuary of the Last Memory** — Astral waters, marble colonnade, Memory Echo VI, **Lyra**, Final Boss: **The Hollow Silence**, and **3 distinct endings** shaped by your choices and recovered memories.

## Controls
- **Android Touch**:
  - Left-side **Virtual Joystick** (8-directional movement; dynamic or fixed mode in Settings)
  - Right-side **Attack**, **Dodge**, **Run** toggle, and context-sensitive **Interact** button
  - Top HUD: Quick-Heal, World Map (fast travel to visited regions), Quest Journal & Memories, Inventory, Pause
- **Keyboard (Desktop testing)**:
  - `WASD` / `Arrow Keys`: Move
  - `Shift`: Run
  - `Space` / `J`: Attack
  - `K`: Dodge Roll
  - `E`: Interact

## Project Structure
- `autoload/` — `GameManager`, `SaveManager`, `InventoryManager`, `QuestManager`, `DialogueManager`, `TimeWeatherManager`, `AudioManager`
- `data/` — `StoryData.gd`, `DialogueScripts.gd`
- `scenes/systems/` — `Player`, `EnemyBase`, `NPC`, `Interactable`, `WeatherOverlay`
- `scenes/ui/` — `TitleScreen`, `HUD` (touch controls + all in-game menus & ending epilogue)
- `scenes/regions/` — `RegionBase` + all 6 interconnected region scenes
- `assets/` — Procedural pixel-art spritesheets, tilesets, portraits, UI icons, shaders, and synthesized WAV music/SFX
- `tools/` — Asset generators (`generate_world_art.py`, `generate_character_art.py`, `generate_audio.py`), `test_game.gd`, `build_apk.py`
- `build/` — Exported `game.pck` and installable `the_last_memory.apk`
