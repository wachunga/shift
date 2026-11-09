# How to add a new map

1. In Godot's FileSystem dock, right-click `_template.tscn` → **Duplicate…** and give it a meaningful name.
2. Add the new map to `enum MAPS` and `map_scenes` in `scripts/scene_manager.gd`.

# Choosing where the player starts

Drag `lib/starting_position/starting_position.tscn` into a map and move it to where the player should spawn. The game loads that map on start.

Only one map should contain a `StartingPosition`. If several do, the game warns and uses the first one listed in `map_scenes`.
