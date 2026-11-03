Some nice features:

- Randomize words: `[[Hi|Hello|Howd]]`
- Jump to a section: `=> tell_a_joke`
  - and `~tell_a_joke`
- You can use shake and other bbcode stuff
- See more [here](https://github.com/nathanhoad/godot_dialogue_manager/blob/main/docs/Basic_Dialogue.md)

To make something interactive on the map:

- Use existing Chest or NPC scene

If you need a new thing:

- Add a DialogueActionable2D node to the scene
- Set collision layer 5 ("Actionables")
- Add child node CollisionShape2D
- Give the CollisionShape2D a circle shape
