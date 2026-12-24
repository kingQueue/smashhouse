# Smash House

An offline, playable Godot 4.7 prototype. One human and one to three computer rivals compete for 15 minutes in a procedurally generated forest. Every match starts fresh.

## Play

Extract the entire project. On Windows, Play.cmd uses the standard Godot 4.7 Windows download in your Downloads folder or godot.exe on PATH. Otherwise import project.godot in Godot 4.7 and press F5. The Godot binary is not bundled. Choose the number of AI rivals with 1–3, then press Enter.

Right-click a nearby collectible to pick it up. Face your teal door, right-click to open it, then right-click your chest to deposit. Only stored valuables count. Flags and house icons mark your homes. Rival locations appear in red during the last minute. Claim an empty cabin at its chest or build a new foundation.

| Input | Action |
| --- | --- |
| Mouse wheel / 1–9 | Equip the next occupied slot or select a numbered slot. The bottom bar has four permanent tools and all 20 cargo slots. |
| E | Use the selected tool. Chop with the axe, switch the flashlight on or off, dig with the shovel or strike with the hammer. Selected timber opens the workshop. Selected loot can be deposited by your display. |
| Right-click | Pick up, open, vault, loot, disable an alarm, claim a cabin, deposit or board and exit a skiff. |
| G | Drop the selected cargo item or stack. |
| WASD, mouse, Shift, Ctrl | Move, look, sprint or sneak. |
| Space | Jump on land. Hold in water to swim forward and rise. Release to sink. |
| A / D then E | Align the lockpick with the gold arc and try the lock. |
| Left click / sprint + click | Punch or tackle. |
| Q | Revive a nearby unconscious rival or smash ahead. Without a target near a cabin, this strikes its foundation. |
| B | Open the Workshop. Select a tab and a piece to start third-person placement. |
| R / Page Up / Page Down | Rotate the preview or change floor. Look down to build closer. |
| Left click / right-click while building | Place the piece or return to the catalog. Walk and aim normally. |
| F | Approach and aim at a piece you placed. Orange indicates that F can remove it. Removing a foundation also removes its attached components. Removing a bridge segment takes its attached walls with it. |
| Esc | Leave the current mode or pause and see controls. |
| Enter after results | Start over in a fresh wilderness. |

## Building and islands

* Equip the axe. Within three meters of a tree, tap E three times, allowing each swing to finish. A felled tree gives eight timber.
* Wood, Stone and Brick select material finishes. All three currently cost timber. Traps include sensors, turrets and spring traps. Decorations include lanterns, fences, campfires, planters and signs.
* Rival foundations have a 12-meter exclusion radius. Foundations need 7 meters of separation. A new foundation includes a scoring chest. Building a detached deck or bridge does not claim land.
* For a second floor, choose Deck, press Page Up, aim above the foundation and click. This replaces the sloping roof. Add walls and a roof at that level. At ground level, place Stairs six meters from the center with the high end facing the upper deck. Floors are 3 meters tall.
* Both lakes have an island and a skiff. Right-click to board, steer with WASD and right-click near land to step ashore.
* Choose Bridge and point the long side toward the island. Place the first piece across the shore, then extend it from the end. Pieces shorten at the waterline. Choose Wall and aim near either long edge to snap a matching wall to a bridge section.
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
godot --headless --fixed-fps 60 --script tests/workshop.gd
godot --headless --fixed-fps 60 --script tests/match.gd
godot --headless --fixed-fps 60 --script tests/full.gd
```

The full simulation advances the complete 900-second match at fixed time steps with a stationary human and three active bots. Its runtime measures headless simulation throughput, not graphics performance. The short match test separately exercises score transfers, foundation loss and respawn. The workflow in .github/workflows checks errors and pass markers on Linux.


The workshop test checks tool switching, swimming, the third-person camera, both shore cuts, a physical crossing, wall attachment and removal permissions. To regenerate the thumbnail sheet with a graphical Godot session run godot --script art/thumbnails.gd from the project root. The forest and animal models use original procedural geometry inspired by the supplied forest image and the [animal reference](https://www.cgtrader.com/free-3d-models/animal/other/free-pack-lowpoly-animal).
