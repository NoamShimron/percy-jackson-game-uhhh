# ICHOR • The Forgotten Oath

A single-player, third-person mythological RPG built with Godot 4.7.2 and GDScript. Survive a bus crash, follow the missing names to the Sanctuary of Asterion, learn who claimed you and decide who must bear the cost of miracles.

## Play

[Download ICHOR for Windows x64](https://github.com/NoamShimron/percy-jackson-game-uhhh/raw/refs/heads/main/downloads/ICHOR-Windows.zip) · [Player guide](PLAYER_GUIDE.md)

On Windows x64, launch **ICHOR.exe** from the release. The executable contains its own game data. No account, network connection, plugins or paid assets are required.

To run the source, install the standard Godot 4.7.2 editor. Extract the source archive, import **project.godot**, let Godot import Cinzel, then press **F5**. Alternatively, with the editor binary available as `godot`, run these commands from the project root.

```sh
godot --headless --editor --quit
godot --path .
```

Choose New journey, then a destiny. Hidden uses combat, exploration, training choices and decisions. Random conceals a fixed assignment. Choosing a parent also keeps most powers sealed until the story revelation.

## Controls

| Action | Keyboard and mouse | Xbox-style controller |
| --- | --- | --- |
| Move, look | WASD, mouse | Left stick, right stick |
| Sprint, jump or climb | Shift, Space | L3, A |
| Dive, dodge | C, Ctrl | Guide if available, B |
| Lock, interact | Q, E | R3, X |
| Light, heavy | Left mouse or F, hold R and release | RT or RB, hold Y and release |
| Block or parry | Right mouse | LT |
| Invoke 1–4 | 1 through 4 | D-pad up, right, down, left |
| Area attack, ultimate | 5, 6 | LB, Back |
| Archive | Tab or Esc | Start |
| Journal, map, armory | J, M, I | Through archive |
| Select, accept, back | Up/down, Enter, Esc or click | D-pad, A, B |

Follow gold diamonds and interact at close range. Cyan tracks a petition. A red ring warns where damage will land. Dodge out or guard just before impact. Break posture for a damage window. A bow and lock-on help against moving enemies. Alternate abilities within three seconds for synergy. Mastery grows with use and with trials. An eastern seal and practice in Control and Environment unlock the secret combination.

At camp, meet the residents walking around the fire. Learn from Mira, Ion and Orsa, recruit a friend after earning trust and take petitions from the others. The fire hosts team games. Check western shores for chests. Take the east causeway before heading north to Lake Mneme. Revisit discovered islands via the map. After the ending you can finish petitions, train and face roaming enemies.

The single chronicle autosaves at story and petition milestones. Use Archive → Save game between milestones. New journey asks before replacing an existing save. Progress lives in `user://oath.json` under Godot's application data directory. On Windows look in `%APPDATA%\Godot\app_userdata\ICHOR The Forgotten Oath`. Encounters restart on reload. Settings use a separate preferences file.

## Export Windows x64

Install the matching **4.7.2 stable** export templates via Editor → Manage Export Templates. Create a `build` directory in the project root. Use Project → Export → Windows Desktop → Export Project, or run

```sh
godot --headless --editor --quit
godot --headless --export-release "Windows Desktop" build/ICHOR.exe
```

The Compatibility renderer uses a 1920×1080 design canvas and a 1280×720 starting window. Toggle fullscreen in Settings. Disabling shadows also disables MSAA. The build is unsigned.

## Tests

After the initial import run each from the root.

```sh
godot --headless --script tests/run.gd
godot --headless --script tests/activities.gd
godot --headless --script tests/journey.gd
```

Tests use separate user-data files. The systems suite exercises movement, damage, casting, save/load and story transitions with accelerated combat. Activities exercises all petitions, festival events and endings with direct state setup. Journey drives a seeded bow playthrough using simulated inputs and camera steering, including travel and combat without teleporting to objectives. On Linux with a display, `godot --audio-driver Dummy --script tests/render.gd` writes PNGs to /tmp.

## Design and scope

The ten compact islands share one continuous height field. Asterion.tscn starts the script stack described in DEVELOPMENT.md. The five chapters use 17 main events, six bosses and three ending texts. Eight lineages each use six slots with shared casting rules and elemental effects. Fifteen sanctuary residents support twelve short branching petitions. Music and sound use generated waveforms. Models, animations, effects and materials are built locally. Cinzel is from [Google Fonts](https://github.com/google/fonts/tree/main/ofl/cinzel) under the [SIL Open Font License](art/OFL.txt). Godot is distributed under the [MIT license](https://godotengine.org/license/).

This is a compact indie interpretation. Many locations share architecture. The moving gates are a small maze. Schedules, companion behavior, enemy navigation, swimming and climbing are simplified. Some props are decorative and actors can clip or get stuck. Dialogue uses panels and limited camera movement. There is no voice acting, full mount simulation, fully destructible scenery or separate simulation for every mythological body part. Windows performance, gamepad hardware and 60 FPS at 1080p still need verification.
