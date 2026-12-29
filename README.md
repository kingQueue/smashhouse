# Nut & Run

Play a 15-minute, third-person forest heist against one to three computer rivals. Everyone starts with a flagged hollow and a chest. Only treasure in your own chests scores. Each day and each night lasts 90 seconds. The clock shows time until dusk, dawn or the finish. Raids open at dusk and end at dawn. At one minute remaining, the map reveals rival hollows.

## Play

Extract the entire folder. On Windows run Play.cmd with Godot 4.7 in your Downloads folder or godot.exe on PATH. Alternatively import project.godot in Godot 4.7 and press F5. The engine is separate.

Click either side of each menu row to change the animal, coat, markings, headwear, outfit, pack, number of rivals or difficulty. Left and right arrows cycle animals. Press Enter to start.

Press D in the menu to cycle through Relaxed, Standard and Fierce. Try Relaxed for building or Fierce for more aggressive competition.

## Race for the Moon Acorn

Watch for a star 15 seconds before dusk. At nightfall a $1,000 Moon Acorn appears under a blue beam. Beat the rivals there and bring it back to your treasure chest to score. If someone drops it, grab it. At dawn, look for fresh treasure near the hollows. Gold dots on the map show nearby valuables.

Stay close to your treasure chest after a fight to recover health. Each successful theft locks that chest for eight seconds. After a knockout you return inside your hollow with three seconds of protection.

## Your first trip

1. Open the door with E and find the central chest. Walk over valuables to collect them and press E at the chest to bank them.
2. Select Teeth with 1 and hold left click next to a tree for wood. Forage for bark and leaves. Collect pine resin on every bite and pinecones on about 22% of bites. Mine rocks for pebbles. Dig for clay. Search the forest floor for extra supplies including silk, moss and acorn shells.
3. Follow a green tree marker. Face the elder oak from its south side and build a ladder or rope six steps from the trunk center, facing north. Press E to reach the branch. To hollow the oak, select Teeth and press E next to the trunk.
4. At the purple diamond, take the silk rope to the glowing cave. Take a leaf boat to an island or bridge the lake.
5. Build a hollow with six bark from the Grove tab in B, or claim an unowned hollow at its chest. Stump-shaped seed turrets fire acorns. Stand beside your pinecone launcher and press E or R to load up to three collected cones. It starts empty. Use E at the indoor ladder to access the loft.

## Pack and workshop

Press Tab or I to open your pack. Click an item to equip it. Right-click an item to drop it, or hold Shift and right-click to split one off a stack. Step away and return to collect it again. Teeth and paws are permanent. Dropped starting tools return to their own slots when recovered. You can carry one of each tool or weapon, including single-use weapons. Materials, pinecones and seeds stack.

Hold left click with a thorn bow to draw, then release to fire. A full draw takes 0.88 seconds. Switching items cancels the shot. Elder oaks have a 20% chance to hold a random field weapon. Unclaimed homes have a 15% chance of a rare tool or weapon.

A kart sheds parts as it takes damage and collapses on hit three. Park and press R beside it to spend two wood and restore one hit. The Brick decor tab offers indoor hearths and lamps. Both wooden and brick planters work indoors and outdoors. Clay still fills excavations.

## Branch rooms and furniture

Open B, choose Rooms and select Branch room. Face any of the four walls on the ground floor or loft of a hollow you own. The loft gallery wraps around the ladder opening. A green doorway means the branch has clearance. Each room costs eight wood. Five shuffled designs vary in width and length. Press R to try another design if one is too large. A front extension leaves an open outer entrance and keeps your original door lock. Add more rooms from the end or either side of an extension. Remove outer rooms first.

Press E at the green chest with logs on its lid to manage materials. Click Store or Withdraw for a full stack, or hold Shift to move one. Press E or Esc to close. The central chest still scores valuables.

Use the same tab to place a table (three wood), woven chair (two cattails) or reed lamp (three cattails). Look down to place closer and use R to rotate. Press E near a patch of brown cattails by a lake or river to gather two to four stalks. Furniture fits in your main room, loft or branches. Removing a branch with F restores its wall and removes its furnishings.

## Moonlight

Listen for the change in music when the antlered cryptid closes in. It hunts outdoors and cannot be killed. Run into any hollow for shelter, including its loft. Tools and weapons make directional sounds.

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
godot --headless --fixed-fps 60 --script tests/hollows.gd
godot --headless --fixed-fps 60 --script tests/afterdark.gd
godot --headless --fixed-fps 60 --script tests/rooms.gd
godot --headless --fixed-fps 60 --script tests/canopy.gd
godot --headless --fixed-fps 60 --script tests/balance.gd
godot --headless --fixed-fps 60 --script tests/full.gd
```

The full simulation advances the complete 900-second match at fixed time steps with a stationary human and three active bots. Its runtime measures headless simulation throughput, not graphics performance. The short match test separately exercises score transfers, foundation loss and respawn. The workflow in .github/workflows checks errors and pass markers on Linux.


The workshop test checks tool switching, swimming, the third-person camera, both shore cuts, a physical crossing, wall attachment and removal permissions. To regenerate the thumbnail sheet with a graphical Godot session run godot --script art/thumbnails.gd from the project root. The forest and animal models use original procedural geometry inspired by the supplied forest image and the [animal reference](https://www.cgtrader.com/free-3d-models/animal/other/free-pack-lowpoly-animal).
