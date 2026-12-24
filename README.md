# Smash House

An offline, playable Godot 4.7 prototype. One human and one to three computer rivals compete for 15 minutes in a procedurally generated forest. Every match starts fresh.

## Play

Extract the entire project. On Windows, Play.cmd uses the standard Godot 4.7 Windows download in your Downloads folder or godot.exe on PATH. Otherwise import project.godot in Godot 4.7 and press F5. The Godot binary is not bundled. Choose the number of AI rivals with 1–3, then press Enter.

Pick up a nearby collectible with E. Face your teal door and use E to open it. Step inside and press E beside the chest to deposit. Only stored valuables count. The gold squares on the map are your homes. During the last minute, rivals' homes appear in red. If you lose your last home, use E at an unclaimed cabin chest or build a foundation. Each new foundation includes a chest.

| Input | Action |
| --- | --- |
| WASD, mouse, Shift, Space | Move, look, sprint, jump |
| Ctrl, F | Sneak or dive, toggle flashlight |
| E | Interact, vault window, loot, steal, disable sensor, claim or deposit |
| A / D then E | Align the lockpick with the gold arc, then open |
| Left click, sprint + click | Punch or tackle |
| Q | Hit the structure ahead or revive a nearby downed rival. If nothing is hit near a cabin, damage its foundation. |
| T, G | Gather timber near a pine, dig outside claims |
| I | Open pack. Click a slot to drop it. |
| B | Toggle overhead construction. WASD pans, 1–9 or wheel selects, R rotates, click places. |
| Esc | Leave current mode or pause and see the controls |
| Enter after results | Generate a fresh match |

Build on flat land. New claims require 12 meters of separation. Each property has four wall sockets. Rotate to choose a side. Doors and windows replace an empty side. Place red alarm sensors, knockback turrets and spring pads inside your claim. Once triggered, a sensor sounds locally until disabled. Reset it as the owner. A turret can also defend at close range. Carrying loot leaves it vulnerable during a five-second knockout.

## Development

The approved design in GDD.md describes the target. This first build uses timber for immediate construction, a combined display chest, simplified breakable modules and animated knockdowns. The terrain includes a lake, a river and a rock arch. The forest uses instancing and decorative trees without trunk collision. The minimap covers the central valley. Digging rebuilds the terrain and can cause a hitch. Bots use grid routes, local awareness and value-based decisions. Their planning, lockpicking, gathering and combat are simplified. The hiker mesh is generated with Blender using art/generate.py. The checked-in mesh data allows running without Blender. The alarm is a generated sound effect.

Still in development are the other crafting materials and tools, advanced architectural pieces, underground networks, richer stealth and bot behavior, localized structural fracture, active ragdolls and the full art and audio pass. Steam, multiplayer, voice features and synchronization tests belong to the later online release. Integrated graphics performance has not been validated.

## Checks

Run from the project root with the Godot 4.7 executable on PATH.

```sh
godot --headless --fixed-fps 60 --script tests/unit.gd
godot --headless --fixed-fps 60 --script tests/interactions.gd
godot --headless --fixed-fps 60 --script tests/match.gd
godot --headless --fixed-fps 60 --script tests/full.gd
```

The full simulation advances the complete 900-second match at fixed time steps with a stationary human and three active bots. Its runtime measures headless simulation throughput, not graphics performance. The short match test separately exercises score transfers, foundation loss and respawn. The workflow in .github/workflows checks errors and pass markers on Linux.
