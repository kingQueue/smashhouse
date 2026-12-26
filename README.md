# Smash House

An offline, playable Godot 4.7 prototype. One human and one to three computer rivals compete for 15 minutes in a procedurally generated forest. Every match starts fresh.

## Play

Extract the entire project. On Windows, Play.cmd uses the standard Godot 4.7 Windows download in your Downloads folder or godot.exe on PATH. Otherwise import project.godot in Godot 4.7 and press F5. The Godot binary is not bundled. Choose the number of AI rivals with 1–3, then press Enter.

Walk close to loose valuables to collect them. Press E at your door, then E near your chest to deposit. Only stored valuables count. Flags and house icons mark your homes. Rival locations appear in red during the last minute. Claim an empty cabin at its chest or build a new foundation.

| Input | Action |
| --- | --- |
| Mouse wheel / 1–9 | Equip the next occupied slot or select a numbered slot. The bottom bar has five tools, empty hands and 20 cargo slots. |
| Left click | Use equipped gear. Hands punch, or tackle during a sprint. Swing an axe, shovel, pickaxe or hammer at structures to break glass and damage pieces. A hit pulses the crosshair and briefly kicks the camera. |
| E | Open a door or hatch, pick a lock, loot, disable an alarm, claim a cabin, deposit or board and exit a skiff or buggy. |
| Right-click | Drop selected cargo or a whole material stack. You have 1.75 seconds to move away before picking it up again. |
| WASD, mouse, Shift, Ctrl | Move, look, sprint or crouch in a bush disguise. |
| Space | Jump on land, including during placement. Break glass before jumping through a window. Hold in water to swim forward and rise. Release to sink. |
| A / D then E | Align the lockpick with the gold arc and try the lock. |
| Q | Revive a nearby unconscious rival. |
| B | Open the Workshop. Select a tab and a piece to start third-person placement. |
| R / Page Up / Page Down | Rotate the preview or change floor. Look down to build closer. |
| Left click / right-click while building | Place the piece or return to the catalog. Walk and aim normally. |
| F | Approach and aim at a piece you placed. Orange indicates that F can remove it. Removing a foundation also removes its attached components. Removing a bridge segment takes its attached walls with it. |
| Esc | Leave the current mode or pause and see controls. |
| Enter after results | Start over in a fresh wilderness. |

## Night raids and getaways

Night begins with 7:30 left. Chest theft and picking up another player’s knockout or destroyed-display drops are blocked until then for humans and bots. You can recover your own loot by day. Voluntary drops and wilderness finds are unclaimed. Crouching blends you into the surrounding bushes. Unalerted defenses lose sight beyond 5 m. Nearby traps and alarms still work. Equip the flashlight with 2 and left-click to switch it on. Listen for footsteps in stereo. Sprinting carries farther, sneaking softens steps, and intervening walls muffle them.

* In Traps, spend six metal on an automatic cannon or eight timber on a guard tower. Place a tower on clear ground or snap it beside a foundation or deck. Press E at the ladder to climb or descend. Aim Bridge or Deck at an open upper edge. Place two towers 12 m apart along an axis for a single 6 m crossing. Towers fire arrows. Cannons shoot slower, heavier rounds with extra knockback.
* In Vehicles, spend eight metal on a dune buggy. Place it in a clear area. Press E nearby to enter or exit, W/S for forward and reverse, A/D to steer and Space to brake. H toggles the headlights. Fast collisions knock back and damage players, shake the driving camera and send a rumble pulse to connected controllers. Anyone can use a parked buggy. It carries the driver's regular inventory. The driver still needs to deposit stolen loot at home.
* While placing pieces, check the yellow arrow and compass direction. Use R to rotate. Fence sections snap to either end, shorten at a drop and break where you excavate. The Gable roof has no chimney. The Flat roof extends a roofline. Both are walkable.

## Wilderness finds

Four unclaimed cabins have valuable displays and loose finds. Each cabin rolls independently for a parked buggy (16%) and an interior find. The interior roll gives an ordinary valuable (62.5%), a sword (12%), a lockpick set (12%), a shotgun (12%) or a single-use launcher (1.5%). A rare find is never guaranteed.

* Equip a find with the wheel and left-click to use it. A lockpick set instantly opens one locked door. The regular E lock puzzle stays available. A shotgun holds two shots. Collect shell packs outdoors and press R to reload. A rocket explodes on contact and can damage the shooter.
* Release Space to sink and use WASD to search the lake bed. Two sunken crowns per lake are worth $1,250 each. Underwater loot spawns are exclusively valuables.
* A knockout drops all carried items. The six permanent slots and stored wealth are retained. Harvested trees and rocks can return after two minutes, or sooner below 35% stock. The game checks every eight seconds and skips excavations, occupied sites and nearby players.
* Decorations includes a directional floodlight for three metal and a warm light post for two timber. Daytime music fades to quieter stealth music and crickets at dusk. Sprint footsteps are softer. Cannonballs travel at 30 m/s and destroy walls, windows, doors and buggies on direct impact. Turret shots travel at 24 m/s, arrows at 32 m/s and rockets at 36 m/s.

## Building and islands

* Trees and boulders take 2–5 strikes depending on size. Yields vary from 3–6 units for the smallest to 12–15 for the largest. Use the axe for timber and the pickaxe for stone or cyan metal deposits. Ramming trees, rocks or animals at speed also causes damage. Broken resources drop where you hit them.
* Shovel cuts yield 1–3 clay depending on depth. You can aim almost straight up to dig ceilings and strike overhead pieces. Equip clay and left-click inside a cut to restore one cell for one clay. To climb out, clear the ceiling, look straight down and fill under your feet. You rise with each layer if the space above is clear.
* Wood, Stone and Brick use timber, stone and clay respectively. Turrets and sensors cost metal. Spring traps and decorations cost timber.
* Aim down with the shovel to dig a 2 m square shaft in 3 m steps. Once two cuts down, aim horizontally to tunnel under intact ground. Dig a room at least 6 m across, then place a foundation inside. Space gives a higher jump in excavations. Leave steps or stairs to exit deep shafts.
* Use Decorations → Trapdoor over an open cut or on a foundation panel. Press E to open it, then dig through it. For a centered shaft, line up the panel with a square centered on odd grid coordinates. You can dig under enemy cabins. Removing three of four supports collapses a foundation and drops stored valuables.
* Pieces snap to a 1 m grid. A level foundation sits on variable-length stilts. Aim at an edge to align a wall. Page Up lets you stack another wall or attach a Deck to either side of the wall top. Stairs snap end to end. The yellow arrows point uphill. There is no preset storey limit.
* Rival foundations have a 12-meter construction exclusion radius. Bridges can cross a rival moat inside that radius while staying at least 3.25 m from the cabin center. Foundations need 7 meters of separation. A new foundation includes a scoring chest. Building a detached deck or bridge does not claim land.
* For a second floor, choose Deck, press Page Up, aim above the foundation and click. This replaces the sloping roof. Add walls and a roof at that level. At ground level, place Stairs six meters from the center with the high end facing the upper deck. Floors are 3 meters tall.
* Both lakes have an island and a skiff. Press E to board, steer with WASD and press E near land to step ashore.
* Choose Bridge and point the long side across a dug trench or toward the island. Place the first piece across the shore, then extend it from the end. Pieces shorten at the waterline. Choose Wall and aim near either long edge to snap a matching wall to a bridge section.
* Sensors sound until disabled. Turrets lead moving targets. Sidestep after a shot leaves the barrel or take cover behind a wall. Carrying loot leaves it vulnerable during a five-second knockout.

## Development

The approved design in GDD.md describes the target. This first build uses four directly harvested materials, a combined display chest, simplified breakable modules and animated knockdowns. The terrain includes two island lakes, a river and a rock arch. Starter buildings vary by player slot, with four additional abandoned properties. Wildlife moves on local paths. Trunk and animal collision is enabled for buggies. The four starting cabins are more than 120 m apart. The minimap follows the player. Bots do not drive, pilot boats or build bridges. The buggy uses arcade movement with collision and gravity. It has no independent suspension. Elevated construction checks support at placement. Full cascading structural failure on loss of a custom support is pending. Digging rebuilds nearby terrain chunks on dry land down to −60 m. Bots navigate on the surface and can get stuck in excavations. Bots use grid routes, local awareness and value-based decisions. Their planning, lockpicking, gathering and combat are simplified. The hiker mesh is generated with Blender using art/generate.py. The checked-in mesh data allows running without Blender. The alarm is a generated sound effect.

Still in development are advanced architectural pieces, natural cave networks, richer stealth and bot behavior, localized structural fracture, active ragdolls and the full art and audio pass. Steam, multiplayer, voice features and synchronization tests belong to the later online release. Integrated graphics performance has not been validated.

## Checks

Run from the project root with the Godot 4.7 executable on PATH.

```sh
godot --headless --fixed-fps 60 --script tests/unit.gd
godot --headless --fixed-fps 60 --script tests/interactions.gd
godot --headless --fixed-fps 60 --script tests/valley.gd
godot --headless --fixed-fps 60 --script tests/workshop.gd
godot --headless --fixed-fps 60 --script tests/mining.gd
godot --headless --fixed-fps 60 --script tests/forts.gd
godot --headless --fixed-fps 60 --script tests/outposts.gd
godot --headless --fixed-fps 60 --script tests/wilds.gd
godot --headless --fixed-fps 60 --script tests/match.gd
godot --headless --fixed-fps 60 --script tests/full.gd
```

The full simulation advances the complete 900-second match at fixed time steps with a stationary human and three active bots. Its runtime measures headless simulation throughput, not graphics performance. The short match test separately exercises score transfers, foundation loss and respawn. The workflow in .github/workflows checks errors and pass markers on Linux.


The workshop test checks tool switching, swimming, the third-person camera, both shore cuts, a physical crossing, wall attachment and removal permissions. To regenerate the thumbnail sheet with a graphical Godot session run godot --script art/thumbnails.gd from the project root. The forest and animal models use original procedural geometry inspired by the supplied forest image and the [animal reference](https://www.cgtrader.com/free-3d-models/animal/other/free-pack-lowpoly-animal).
