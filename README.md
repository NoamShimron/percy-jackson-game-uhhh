# ICHOR • The Forgotten Oath

A single-player, third-person mythological RPG built with Godot 4.7.2 and GDScript. Survive a bus crash, follow the missing names to the Sanctuary of Asterion, learn who claimed you and decide who must bear the cost of miracles.

## Play

1. [Download ICHOR for Windows x64](https://github.com/NoamShimron/percy-jackson-game-uhhh/raw/3a1a017b111fc7643b04c6a8670767e965cf9609/ICHOR-Portable-Windows-x64.zip).
2. Right-click the ZIP, choose **Extract All** and select an empty folder.
3. Open **ICHOR** in the extracted folder and double-click **ICHOR.exe**. Keep **ICHOR.pck** beside it. No editor, installation or setup script is needed.

The older single-file version remains withdrawn. Do not restore it. Keep protections enabled and stop if prompted by a security alert. Read the [security advisory](https://github.com/NoamShimron/percy-jackson-game-uhhh/blob/main/SECURITY.md) for the tested file hashes.

## Optional source edition

1. [Download the ICHOR source project](https://github.com/NoamShimron/percy-jackson-game-uhhh/raw/refs/heads/main/downloads/ICHOR-Source.zip). In File Explorer, right-click the ZIP and select **Extract All**. Choose a new folder.
2. Get the standard editor from [Godot’s official 4.7.2 release](https://github.com/godotengine/godot-builds/releases/tag/4.7.2-stable). On Windows x64 choose **Godot_v4.7.2-stable_win64.exe.zip** under **Assets**. Extract the editor into a separate folder. Skip this step if you already have the editor.
3. Open the Godot editor. Choose **Import**, browse to the extracted game folder and select **project.godot**. Open the project and let the assets import.
4. Press **F5** or click **Run Project** to play. Choose **New journey**. Press **F8** in the editor to stop. The world is generated at runtime, so the scene can appear empty in the editor.

The source download contains GDScript and assets. It requires no plugins, .NET SDK, export templates or game installer to play. Only open projects you trust.

[Player guide](PLAYER_GUIDE.md) · [Security advisory](SECURITY.md)

For command-line use with the official editor on your path, run the following from the extracted project folder.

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

## Windows distribution

The portable Windows folder contains the unmodified Godot 4.7.2 x64 runtime and a separate data file. Both files are required. The older single-file EXE remains withdrawn. See [build verification](SECURITY.md).

The Compatibility renderer uses a 1920×1080 design canvas and a 1280×720 starting window. Toggle fullscreen in Settings. Disabling shadows also disables MSAA.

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
