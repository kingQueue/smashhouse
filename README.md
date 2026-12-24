# Smash House

An offline, playable Godot 4.7 prototype. One human and one to three computer rivals compete for 15 minutes in a procedurally generated forest. Every match starts fresh.

## Play

Extract the entire project. On Windows, Play.cmd uses the standard Godot 4.7 Windows download in your Downloads folder or godot.exe on PATH. Otherwise import project.godot in Godot 4.7 and press F5. The Godot binary is not bundled. Choose the number of AI rivals with 1–3, then press Enter.

Explore for a collectible and pick it up with E. Initial finds are at least 26 meters apart and at least 19 meters from a home. Face your teal door and use E to open it. Step inside and press E beside the chest to deposit. Only stored valuables count. Look for your flag and the little house icons on the minimap. During the last minute, rivals' homes appear in red. If you lose your last home, use E at an unclaimed cabin chest or build a foundation. Each new foundation includes a chest.

| Input | Action |
| --- | --- |
| WASD, mouse, Shift, Space | Move, look, sprint at 10.4 m/s, jump |
| Ctrl, F | Sneak or dive, draw or stow the handheld flashlight |
| E | Interact, vault window, loot, steal, disable sensor, claim or deposit |
| A / D then E | Align the lockpick with the gold arc, then open |
| Left click, sprint + click | Punch or tackle |
| Q | Hit the structure ahead or revive a nearby downed rival. If nothing is hit near a cabin, damage its foundation. |
| T, G | Strike a nearby pine three times for eight timber, dig outside claims |
| I | Open pack. Click a slot to drop it. |
| B | Toggle overhead construction. WASD pans, 1–9 or wheel selects, R rotates, Page Up / Page Down changes floor, click places. |
| Esc | Leave current mode or pause and see the controls |
| Enter after results | Generate a fresh match |

## Building and islands

* Start empty. Stand within 3 meters of a pine and tap T three times, waiting for each axe swing. The first two hits damage the tree. The third pays out eight timber.
* Build on open land or over a support. Rival foundations have a 12-meter exclusion radius. Separate foundations require 7 meters of spacing. Press C with Foundation selected to choose cedar, brick, stone or pine. A foundation establishes a home and a scoring chest. A detached deck or bridge does not claim land.
* For a second floor, scroll to Deck, press Page Up, center the preview above your foundation and click. This replaces the sloping roof. Add walls and a roof at that level. At ground level, place Stairs six meters from the center with the high end of the stairs facing the upper deck. Rotate with R. Floors are 3 meters tall.
* The two blue rings on the moving map mark island lakes. Each starts with a skiff on its west bank. Use E to board, WASD to steer, then E near land to step ashore. Place a foundation on the flat middle of the island.
* For a foot crossing, cycle the mouse wheel past Roof to Bridge. Rotate the long side toward the island. Start with one end touching level land. Extend in 6-meter sections, walking forward as you build. Four sections cost eight timber.
* Sensors sound until disabled. Turrets can also defend at close range. Carrying loot leaves it vulnerable during a five-second knockout.

## Development

The approved design in GDD.md describes the target. This first build uses timber for immediate construction, a combined display chest, simplified breakable modules and animated knockdowns. The terrain includes two island lakes, a river and a rock arch. Starter buildings vary by player slot, with one additional abandoned property. Wildlife is decorative and moves on short local paths. The forest uses instancing and decorative trees without trunk collision. The minimap follows the player. Bots do not pilot boats or build bridges. Elevated construction checks support at placement. Full cascading structural failure on loss of a custom support is pending. Digging rebuilds the terrain and can cause a hitch. Bots use grid routes, local awareness and value-based decisions. Their planning, lockpicking, gathering and combat are simplified. The hiker mesh is generated with Blender using art/generate.py. The checked-in mesh data allows running without Blender. The alarm is a generated sound effect.

Still in development are the other crafting materials and tools, advanced architectural pieces, underground networks, richer stealth and bot behavior, localized structural fracture, active ragdolls and the full art and audio pass. Steam, multiplayer, voice features and synchronization tests belong to the later online release. Integrated graphics performance has not been validated.

## Checks

Run from the project root with the Godot 4.7 executable on PATH.

```sh
godot --headless --fixed-fps 60 --script tests/unit.gd
godot --headless --fixed-fps 60 --script tests/interactions.gd
godot --headless --fixed-fps 60 --script tests/valley.gd
godot --headless --fixed-fps 60 --script tests/match.gd
godot --headless --fixed-fps 60 --script tests/full.gd
```

The full simulation advances the complete 900-second match at fixed time steps with a stationary human and three active bots. Its runtime measures headless simulation throughput, not graphics performance. The short match test separately exercises score transfers, foundation loss and respawn. The workflow in .github/workflows checks errors and pass markers on Linux.
