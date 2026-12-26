# Smash House

**Game design document · Approved design 1.0 · 24 December 2026**

A third-person 3D physics party game for 2–4 competitors. Build homes in the wilderness, find treasures and rob rivals. At the buzzer, the player with the greatest total monetary value stored at home wins.

**First playable release** — One human plays a complete match against one to three strategic AI opponents. Online multiplayer follows. This document records nine rounds of design decisions, including the approved rules in section 6. Example values and test setups are illustrative.

## Wilderness and night theft

Separate player spawns by over 120 meters. Permit theft only after dark, including loot spilled by knockout or the destruction of a display. Match the crouch disguise to natural shrubbery. Unalerted defenses only detect a disguised player within 5 m. Size determines the hits and randomized yields of timber, stone and ore. Clay restores excavations one cell at a time. Allow near-vertical tool aim, overhead mining and raising the floor under the player.

## Outposts and scavenging

Build freestanding towers with climbable ladders and six-meter upper platforms. Link them by elevated bridges or decks. Build warm light posts or directional floodlights. H controls buggy headlights. Fast car impacts cause damage, knockback, driver camera shake and controller rumble. Fast cannon rounds destroy any wall or buggy they strike. Buggies also collide with and damage trees, rocks and wildlife. Mix quieter footsteps with a daytime instrumental, a stealth instrumental and nighttime crickets.

Cabins can contain rare equipment and parked cars. A two-shot shotgun reloads with scavenged shells. Swords, single-use lockpick sets and very rare explosive launchers are carried equipment. Lake-bed loot spawns contain valuables only. Harvested wood, stone and ore replenish at clear sites. Excavations remain intact.

## Night raids and fortifications

Near-dark nights reward flashlight use and listening for spatial footsteps. Sneaking reduces footstep volume and range. Tools can swing freely and damage structures. Provide brief camera and crosshair feedback on contact.

Let bridges span excavations, including rival moats inside the usual exclusion zone. Keep the cabin footprint clear. Clear surface vegetation when digging through its support and under house floors. Fences follow endpoints and stop at drops. Mark orientation before placement. Hatches visibly hinge upward. Add walkable gabled, chimney-free and flat roof options, corner-mounted arrow towers, automatic cannons and a buildable single-driver dune buggy.

## Wilderness update

Sprint at 10.4 m/s. Jump with an 8.5 m/s launch and 16.2 m/s² gravity. The flashlight draws into the hand. Start without timber and chop pines for construction materials. Homes have flags and owner map icons. Use a skiff or a bridge to reach buildable islands. Allow independent construction and multiple floors with a 12 m exclusion zone around rival foundations. The 12 m restriction supersedes the claim-only building rules below.

## 1. A match in fifteen minutes

| Elapsed time | World rules | Player decisions |
| --- | --- | --- |
| 00:00 | Each competitor starts with a cabin and basic tools. | Secure the cabin, gather supplies or head straight for loot. |
| 00:00–07:30 | Daylight. Live standings show everyone's wealth. | Build more homes, scout opponents or search caves and lakes. |
| 07:30–14:00 | Darkness favors stealth. | Sneak through a window, pick a lock or risk a noisy breach. |
| 14:00–15:00 | All players' houses are revealed. | Protect the lead, deny a rival points or race to deposit a stolen item. |
| 15:00 | Compare deposited wealth. | Show the result. A new match resets the world, possessions and progression. |

These are opportunities, not mandatory phases. Raiding, gathering and construction are available throughout play. The normal minimap shows terrain and the player's own homes. The last-minute reveal overrides that privacy.

### A robbery that changes the winner

With 20 seconds left, Rowan has $900 on display, including a $400 golden duck. Kit has $650 at home. Kit steals the duck through an open window. Rowan falls to $500 immediately. Kit still has $650 because carried loot earns nothing. If Kit deposits the duck at a second cabin before time expires, Kit finishes with $1,050. If Kit is knocked out en route, another player can take the duck. Only a successful deposit scores.

## 2. The wilderness and its valuables

Generate a fresh 500 × 500 m Pacific Northwest wilderness with noise-based mountains, forests, rivers, large lakes, underground cave networks and abandoned cabins. Players can dig and deform terrain. They can walk, sprint, crouch and jump. In water, hold Space to swim forward and rise or release it to sink. Use a third-person camera during ordinary play.

Treasure sources include abandoned cabins, caves, underwater sites, world events and rival homes. Loot includes jewelry, diamonds, precious metals, rare collectibles, artwork, sculptures, antiques and absurd luxury items such as golden toilets. Each valuable has a monetary value. Live rankings use money, regardless of item count.

| Random event | Effect |
| --- | --- |
| Cargo plane crash | Creates a contested loot site. |
| Earthquake | Damages structures and can trigger collapses. |
| Rare treasure | Places a high-value item in the world. |
| Hidden cave | Opens a previously inaccessible entrance. |

Event timing, frequency, warning cues and damage are tuning variables. Test for reachable treasure, safe spawns and enough time to return home.

## 3. Building and protecting a home

**Resources and tools.** Gather timber from trees, stone and metal from boulders, and clay by digging. Spend materials directly on construction. Use the axe, flashlight, shovel, hammer or pickaxe with left click. Select hands for punching and tackling. Press E to interact and right-click to drop cargo.

**Excavation.** Keep the natural terrain smooth outside square cuts. Cut underground rooms and tunnels beneath hills and rival houses. Hide access with a trapdoor. Losing three corner supports collapses a foundation. Construction uses a permanent 1 m grid, leveling stilts and stackable stories without a height cap. Continue jumping while placing pieces. Stair arrows point up.

**Ownership.** Placing a foundation claims surrounding land. Players may own multiple properties and build anywhere outside opposing claims. Rivals cannot build inside another player's territory. They can enter, steal and destroy. A player who loses every home can claim an abandoned cabin or continue without a home.

**Construction.** Use the third-person camera while walking and placing pieces. Select thumbnails in Wood, Stone, Brick, Traps, Decorations or Vehicles. Clip bridges at the shore and snap walls onto either side. F removes a highlighted piece built by the player. Snap together foundations, floors, walls, roofs, windows, doors, stairs, ladders, balconies, trapdoors, secret passages, fences, gates, bridges and elevated platforms. Freely position furniture, decorations, hidden storage and defenses. Support wooden cabins, stone cottages, reinforced metal bunkers and treehouses.

**Destruction.** Damage occurs at the impact location. Component health and structural connections determine what breaks. Unsupported sections fall under gravity and can trigger further failures. Physical debris makes damage visible. A destroyed home releases its valuables onto the ground for anyone to collect.

**Storage.** Players deliberately place valuables on display or in containers inside a home. An item can occupy only one location at a time. Theft and destruction remove the affected item's score when it leaves storage. A rival must deposit it at home to earn its value.

**Burglary.** Crouch to reduce footstep noise, break glass and jump through windows or rotate a lockpick to find the correct opening angle. A forced breach trades discretion for speed. Defenses include locks, reinforced doors, fences, barricades, cameras, motion sensors, tripwires, concealed rooms, physical traps, comedic launch traps and rubber-projectile turrets. Equipment powers up automatically. Triggered alarms sound locally and activate automated defenses. Intruders can disable a triggered alarm. Slow visible rounds lead the target at launch, stop at cover and knock players backward.

## 4. Competitors and presentation

**Combat.** Players punch, tackle and knock each other back. Active ragdolls and impact reactions provide physical comedy. A defeated player drops all carried loot and can be revived. After five seconds without revival, the player respawns at home, or at a random safe wilderness location if homeless.

**AI.** Each opponent weighs risk and reward, builds multi-step plans and reassesses them when circumstances change. Give bots the same gathering costs, inventory limits, perception and public scoreboard information as humans. For example, a bot that sees a reinforced door can scout for a window or acquire a grappling hook. If a collapse destroys its route, it must replan. Hidden loot and undiscovered properties remain unknown until observed or revealed by a match rule.

**Art and feedback.** Use custom Blender models, stylized semi-realistic scenery and humans with slightly exaggerated proportions. Contrast quiet exploration with tense burglaries and chaotic impacts. Keep the HUD minimal with floating prompts, a terrain minimap, time and live wealth rankings. Make deposit, theft, alarm, unconsciousness and final scoring changes legible.

**Online voice.** Distance attenuates speech. Walls and doors muffle it. Whispering shortens the audible range and shouting extends it. Mouth movement follows voice activity. AI responds to audible speech activity within the same environmental limits as players.

## 5. Delivery and technical scope

| Area | Decision |
| --- | --- |
| Development | Direct implementation by the assistant after approval. Keep this document as the single design reference. |
| Project | One Godot project in the planned public GitHub repository kingQueue/smash_house. Custom Blender source assets. |
| Engine | Godot and GDScript. Godot 4.7 is proposed pending local verification. |
| Hardware | PC first, targeting low-spec systems with integrated graphics. Future console support is a goal. |
| First playable | Full offline match with AI, procedural world, building, raiding, destruction, scoring, events, results and restart. |
| Later online release | Steam distribution, player-hosted direct connections, Steam lobby discovery for friends and public matchmaking, configurable private lobbies, proximity voice and voice-driven animation. Host controls authoritative physics. |
| Verification | Unit tests, automated gameplay simulations, multiplayer synchronization tests, performance benchmarks and GitHub Actions CI. |

**Proposed implementation order.** Establish shared match rules and item ownership first. Test movement, map traversal, breakable homes and scoring in a small internal test scene. Add complete construction, security, AI, events and match flow. Validate the offline release before integrating online play. Preserve one source of truth for physics and scoring throughout.

**Technical risks.** Benchmark digging beneath supports, large collapses, four active ragdolls and AI route updates together on representative integrated graphics. Measure frame times and memory before choosing debris limits or terrain detail. No performance target has been verified. For online play, test connection failures separately from lobby discovery. A relay fallback and host migration remain undecided.

## 6. Approved edge cases

| Open decision | Rule | Reason |
| --- | --- | --- |
| Multiple properties | Each starter cabin begins claimed. Sum deposits across all active homes. Reveal every active home in the final minute. Respawn at the last home used for a deposit, falling back to the most recently claimed surviving home. | Owning a second house creates an escape route and another place to defend. |
| Claim loss | Use a fixed radius around the first foundation of each property. Reject overlapping claims. Release the claim when its last foundation falls. An abandoned cabin can be claimed by an interaction at its foundation. | A broken wall leaves ownership intact. A demolished base cannot lock up the land. |
| Partial breaches | An intact display or container keeps scoring after a wall or roof breaks. Destroyed storage drops its items immediately. Losing the last foundation drops all remaining deposits once. | A single hole in a wall cannot erase an entire collection. |
| Knockout and inventory | Drop all cargo immediately and keep permanent tools. A successful revive cancels respawn. Resources stack by type. Five tools, hands and 20 inventory slots occupy the bottom bar. Scroll to equip. Collect loose items automatically after a brief cooldown for your own drops. Each valuable takes one slot. A full inventory leaves the attempted pickup in place. | Leaves cargo available to everyone after a knockout. |
| Alarm counterplay | Disabling an alarm stops its sound and linked turret fire until the owner resets it. Independent physical traps remain armed. | Burglars gain a useful countermeasure while mechanical defenses retain value. |
| Ties and buzzer | Share the win on equal wealth. Only deposits completed before the timer expires count. Freeze scores at expiry. | Preserves the 15-minute limit and avoids ambiguous last-second transfers. |

## 7. Acceptance scenarios

These checks describe intended behavior. See README.md for implementation and test coverage.

| Test | Passing result |
| --- | --- |
| Complete offline match | One human and three bots start at separate cabins, darkness begins at 07:30, homes appear at 14:00, results freeze at 15:00 and a restart clears all progress. Repeat with one bot. |
| Score transfer | Reproduce the golden duck example. Neither theft, a knockout nor a failed pickup creates extra money or a second duck. |
| Building boundaries | A player establishes a second home. A rival cannot build inside either claim but can enter an open window. |
| Breach and collapse | Break a wall, then destroy a support and finally the last foundation. Check falling sections, surviving storage, released loot and claim removal at each step. |
| Security | Compare quiet entry with a sensor-triggered raid. Verify audible warning, turret knockback, successful alarm disabling and trap behavior. |
| Recovery | Revive a player before five seconds. Repeat without revival, then with no home. Verify one recovery per defeat, safe placement and no return of stolen items. |
| AI fairness | Hide a valuable from a bot, expose an entry route and then block it. Verify that the bot uses observed information, pays normal costs and revises its plan. |
| World and performance | Sample multiple worlds, check spawn safety and access to loot, force each event and profile a collapse while bots navigate altered terrain. |
| Online release | Join private and public Steam lobbies. Compare host and client scores, item locations and collapse outcomes. Verify distance, walls, whispering and shouting affect both listeners and bots. |
