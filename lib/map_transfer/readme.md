To connect maps together (source map to destination map) with a transfer:

## Destination map:

1. Add **RPGMapArrival** using the Add Node dialog (search for `rpg`), or drag `map_arrival.tscn` onto the map. Position it where the player should arrive.
2. Set its **Arrival Id** in the Inspector (for example, `shore-east`). IDs must be unique within the map; node names do not need to match them.
3. Save the map.

Arrival points display a pink target ring and their Arrival Id above map tiles in the 2D editor, matching the transfer collision debug color. The label updates when the ID changes. These visuals are editor-only and do not appear during gameplay.

## Source map:

3. Add **RPGMapTransfer** using the Add Node dialog (search for `rpg`), or drag `map_transfer.tscn` onto the map. Select the `shape` child and resize it using the handles.
4. Select the **Destination** map in the Inspector, then choose its arrival point from the **Marker** dropdown. Choices come from the saved destination scene, so save new arrival points before configuring the transfer.
5. Enable **Preserve X** or **Preserve Y** for coordinates that should remain unchanged during transfer.

If a selected arrival is renamed or removed, its saved ID remains visible and the transfer displays a configuration warning. Select a valid arrival rather than retyping the ID. After editing arrivals in another scene, reselect the transfer to refresh its Inspector.
