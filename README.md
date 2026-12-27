# Nut & Run

Play a 15-minute, third-person forest heist against one to three computer rivals. Everyone starts with a flagged hollow and a chest. Only treasure in your own chests scores. At 7:30 remaining, rivals can start stealing. At one minute remaining, the map reveals rival hollows.

## Play

Extract the entire folder. On Windows run Play.cmd with Godot 4.7 in your Downloads folder or godot.exe on PATH. Alternatively import project.godot in Godot 4.7 and press F5. The engine is separate.

Click either side of each menu row to change the animal, coat, markings, headwear, outfit, pack or number of rivals. Left and right arrows cycle animals. Press Enter to start.

## Your first trip

1. Open the door with E and find the central chest. Walk over valuables to collect them and press E at the chest to bank them.
2. Use the axe on trees for twigs, bark and leaves. Mine rocks for pebbles or amber pine resin. Dig for clay. Search the forest floor for extra supplies including silk, moss and acorn shells.
3. Follow a green tree marker. Face the elder oak from its south side and build a ladder or rope six steps from the trunk center, facing north. Press E to reach the branch. To hollow the oak, equip the axe and press E next to the trunk.
4. At the purple diamond, take the silk rope to the glowing cave. Take a leaf boat to an island or bridge the lake.
5. Build a hollow with six bark from B → Grove, or claim an unowned hollow at its chest. Protect your stash with alarms, acorn cannons and nest towers.

## Controls

| Input | Action |
| --- | --- |
| WASD, mouse | Move and look |
| Shift, Ctrl | Sprint on four paws, hide as a bush |
| Space | Jump, swim forward and up, or brake a kart |
| Mouse wheel or number keys | Equip tools or cargo |
| Left click | Swing, fire, switch torch, dig or fill with clay |
| Right click | Drop cargo or reopen the workshop while building |
| E | Use doors, locks, chests, ladders, boats and karts |
| B, R, Page Up/Down | Build, rotate, change floor |
| F | Remove your highlighted construction |
| H, Q, R | Kart headlights, revive, reload seed shotgun |
| Esc | Pause and field guide |

## Verification

Run from the project directory with Godot 4.7 on PATH.

```sh
godot --headless --fixed-fps 60 --script tests/unit.gd
godot --headless --fixed-fps 60 --script tests/interactions.gd
godot --headless --fixed-fps 60 --script tests/valley.gd
godot --headless --fixed-fps 60 --script tests/workshop.gd
godot --headless --fixed-fps 60 --script tests/mining.gd
godot --headless --fixed-fps 60 --script tests/forts.gd
godot --headless --fixed-fps 60 --script tests/outposts.gd
godot --headless --fixed-fps 60 --script tests/wilds.gd
godot --headless --fixed-fps 60 --script tests/woodland.gd
godot --headless --fixed-fps 60 --script tests/match.gd
godot --headless --fixed-fps 60 --script tests/full.gd
```

The full simulation advances the complete 900-second match at fixed time steps with a stationary human and three active bots. Its runtime measures headless simulation throughput, not graphics performance. The short match test separately exercises score transfers, foundation loss and respawn. The workflow in .github/workflows checks errors and pass markers on Linux.


The workshop test checks tool switching, swimming, the third-person camera, both shore cuts, a physical crossing, wall attachment and removal permissions. To regenerate the thumbnail sheet with a graphical Godot session run godot --script art/thumbnails.gd from the project root. The forest and animal models use original procedural geometry inspired by the supplied forest image and the [animal reference](https://www.cgtrader.com/free-3d-models/animal/other/free-pack-lowpoly-animal).
