# Adding a new map

1. In Godot's FileSystem dock, right-click `_template.tscn` → **Duplicate…** and give it a meaningful name.
2. Add the new map to `enum MAPS` and `map_scenes` in `scripts/scene_manager.gd`.

# Choosing where the player starts

Drag `lib/starting_position/starting_position.tscn` into a map and move it to where the player should spawn. The game loads that map on start.

Only one map should contain a `StartingPosition`. If several do, the game warns and uses the first one listed in `map_scenes`.

# Adding NPCs

1. Drag `lib/npc/npc.tscn` onto a map.
1. In the Inspector on the right, customize their Appearance, Movement, etc.
  * Example: under Sprite Frames, you can change their sprite art by using Quick Load and selecting something from the `spriteframes` folder.
