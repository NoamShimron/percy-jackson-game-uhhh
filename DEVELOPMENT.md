# Development handoff

## Implemented

Continuous ten-region map, five chapters, six phased encounters, three endings, twelve petitions, sanctuary games, eight lineages, nine mastery tracks, seven armaments, allies, equipment, favor, oath, hubris, weather, procedural presentation, local saves and a Windows export preset.

## Current distribution

Windows uses an unmodified Godot 4.7.2 x64 runtime with a separate PCK. The portable ZIP and Windows test workflow live on the qa/ichor-windows-folder branch. Keep the two files together. The original single-file export remains withdrawn. See SECURITY.md for exact hashes, checks and limitations.

## Structure

- Asterion.tscn instantiates game.gd. Inheritance runs from combat through powers, encounters, adventure and games to game. The root owns the physics loop, menus, settings and input.
- chronicle.gd holds authored tables. Story rows contain chapter, region, encounter code, objective and optional dialogue and choices. Advance updates the checkpoint. Keep indices stable for existing saves.
- world.gd owns terrain sampling, collision bounds, weather, landmarks and culling. art.gd creates meshes, articulated actors, effects and static batches. hud.gd draws controls in canvas coordinates. audio.gd caches generated sounds.
- Test commands are in README.md. Run the three suites after changing story order, enemy timings or movement. Inspect output for script errors as well as exit codes.

## Next work

1. Profile a Windows GPU and controller. The Linux software renderer supports visual inspection only. Verify DPI, input mappings, audio mix and frame pacing.
2. Replace local steering with robust navigation, improve water and ledge transitions and add collision to more decorative objects. Test boss arenas with all seven weapons.
3. Expand individual NPC routines, reactive dialogue, distinct lineage quests and late-game missions. Separate ability behavior into resource definitions as the catalog grows.
4. Add save migrations, per-encounter checkpoint state and configurable input bindings. Current reloads restore progression and location but reset active fights, health, temporary effects and trials.
