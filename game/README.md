# COUNTDOWN

## Run
Open this folder in Godot 4.4.1, or run `godot --headless --import` followed by `godot --path .`. Ready-to-run Windows and Linux builds are not included in this source project.

## Export
Install export templates for your version of Godot. From the directory containing project.godot:

    godot --headless --export-release Linux ../Countdown.x86_64
    godot --headless --export-release 'Windows Desktop' ../Countdown.exe

## Operator's guide
Use the arrow keys, Enter and mouse in menus. WASD moves, the mouse looks, Shift walks quietly, E interacts and closes documents, Tab toggles the receiver, and Esc pauses. Do not press keys while loading unless you want a distorted picture.

Red panels are equipment, yellow panels are documents, and green panels are airlocks. Find all devices and read the document before leaving. The receiver indicates the direction even in interference; only the silent indicator works in the core. In the archive, listen to the code near the equipment. Each time the receiver is switched on, it selects the next tape frequency. Press E on valves until they lock. In the medical block, stop occasionally. In the core, keep Shift held while walking after the first shutdown. You can save while paused after visiting and leaving an empty dead end. Each save permanently closes one such dead end. The game uses one overwriteable save slot at `user://bunker.dat`.

## Structure
- `project.godot`, `export_presets.cfg` — project and export settings
- `scenes/` — menus, levels, player and credits
- `scripts/main.gd` — scene management, menus, interaction and transitions
- `scripts/world.gd` — geometry, procedural noise textures and material assembly
- `scripts/` — gameplay subsystems
- `shaders/` — PSX-style shaders
- `audio/` — WAV files. To regenerate them, install eSpeak with an English voice and run `godot --headless --script scripts/generate.gd`. eSpeak is not required to play.

Godot Engine: https://godotengine.org/license/ (MIT). Third-party notices: https://godotengine.org/license/#third-party-components
