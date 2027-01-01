# Changelog

## [01/01/2027]
- WiFi games: a capture opens the battle on both phones, and both boards take its result, decided on the attacker's phone; before, the attacked player's game stayed stuck in the battle
- WiFi games: both phones play with the same power fields, the host's. Both phones need this version
- A robot plays random games between two phones and compares them after every event

## [21/12/2026]
- The Ol1n Pass unlocks everything the Commander Edition does; packs bought earlier stay owned
- After a game won against the AI, the phone may now and then ask for a rating with its own dialog; never after a loss, and at most three times a year
- The lobby has a link to rate the app in the store
- The prices on the UNITS cards are readable: bold dark text on amber

## [09/12/2026]
- The lobby is made for children: rounded kid fonts, bright colors, the chosen world as a card with its two kings, big board tiles and big buttons for playing the AI or on one device; WiFi and online play sit in a smaller panel below
- On iOS the app's internal name is Archion

## [24/11/2026]
- In a world of figures the board leans back and the figures stand on it, taller than their cells, about half again as tall as before; a tap on a figure's head picks it. Space keeps its flat board with symbols
- In the worlds of figures, played on one device, pawns, knights, rooks and kings fight up close: the wind-up marks where the blow lands, the figure lunges at its enemy and slashes it, a raised shield blocks the blow with sparks and throws the striker back; bishops and queens keep shooting. Space and network games are unchanged
- When both units fall at the same moment, both pieces leave the board and the battle earns no credits; the result says so
- A melee unit's maneuvers strike in contact instead of firing; for figures the Loop is a Leap, the Barrel Roll a Tumble and the Volley a Flurry
- Sudden death also grows a strike's reach, so two fighters up close cannot keep apart forever
- The AI weighs losing both pieces when it attacks in a world of figures
- The UNITS cards say whether a unit fights up close or at range, and How to play explains blows, blocks and mutual destruction

## [23/11/2026]
- One choice, the world, decides both the pieces on the board and who fights in the arena: in Rome × Carthage a Roman figure fights a Carthaginian one, while Space keeps the chess symbols on the board and the fleet's ships in the arena
- The Comcenter opens on the WORLD tab (worlds, and the fleet while in Space), then UNITS (upgrades drawn as the chosen world's units), MANEUVERS and STORE; the lobby shows the chosen world next to the board picker
- Space, Rome × Carthage, Knights × Orcs and Heaven × Hell are free; the other worlds are sold for USD 0.99 each and are in the Commander Edition; a world already played in before the store sold worlds is kept
- The game is called Archion, with a new icon
- On the hex board a tap just beside a piece or a move target still lands on it

## [22/11/2026]
- Hexagonal board (91 hexes, six a side) for single player and local games, picked in the lobby; a slide through a corner stops when both hexes beside it are taken

## [21/11/2026]
- The game signs in to the online service only when you first play online; until then it sends no product events, and the lobby lists open games after a tap
- Sudden death: after 45 s of battle the hit zone grows, and 15 s later shots can no longer be dodged, so two careful pilots cannot stall a game

## [20/11/2026]
- Your own pieces are at the bottom of the board
- Every store product costs USD 0.99 and the Commander Edition USD 4.99; the Fleet Collection is gone; product ids follow com.ol1n.orbitrontactics.pack.*
- A payment that completes later is applied at once; a refunded maneuver pack's maneuvers lock again
- A finished online game is marked finished right away
- Privacy policy, support and landing pages on GitHub Pages; App Store screenshots for iPhone 6.9" and iPad 13"
- Release builds get the store and crash-report keys; the iOS build in CI works again

## [09/11/2026]
- The app speaks Czech on a Czech device and English everywhere else; maneuver names and descriptions are translated too
- Two more maneuver packs: Phantom (fades from sight and slips aside, no shots) and Strafing Run (two passes over the enemy, no cover); a balance test keeps them sidegrades
- Retro Arcade music pack: every battle theme as 8-bit chiptune, picked in the Store tab, with a ten-second preview
- Store screenshots and feature graphics in English and Czech, rendered from the real screens

## [08/11/2026]
- Store in the Comcenter: Commander Edition, Fleet Collection, six premium fleets and the Ace pack, all one-time purchases through Google Play and the App Store; Restore purchases
- Vanguard and the three AI fleets stay free; a premium fleet flown before the store is kept
- How to play on first launch and from the lobby; the first battle spells out the controls
- Online games belong to their two players: anonymous sign-in, row level security, stale games cleaned up, and the lobby lists only games of the same network protocol
- Crash reports (Sentry) and anonymous product events
- Release builds sign with the upload key from android/key.properties

## [13/09/2026]
- Maneuvers: draw a gesture on the 3×3 pad and the ship flies it on its own — sidesteps, loops, barrel rolls, slaloms, dashes and a signature move for every unit type, firing from the maneuver's own plan
- Every ship has twelve shared maneuver families in its own variant plus a signature of its own; the mirrored gesture flies the mirrored maneuver
- Energy pays for them: 50 at the start of a battle, 100 at most, 12 a second back
- Four armed slots per ship; new maneuvers come from battles won with that ship, credits, or a pack
- Comcenter splits into Units and Maneuvers, where gestures are armed, bought and trained
- Ships now travel the whole of their half of the arena: lowest at their own edge, highest just short of the divider
- The AI pilot flies maneuvers too — how many it knows and how often it reaches for one depends on the difficulty

## [11/09/2026]
- Battle music: every attacking unit type brings its own theme, from the pawn's fast synthwave to the king's dark orchestra
- Sound effects per element: a shot like firing a pistol and an explosion with a long echo; impacts play the head of the explosion, a destroyed ship the whole echo
- Sound on/off button in the battle header
- Climbing also carries a ship a little forward, toward the enemy, and diving back, so altitude changes read at a glance
- Altitude in the battle arena: drag forward to climb, back to dive; ships grow and cast longer shadows as they climb, and bank into their turns
- A shot flies at the altitude it was fired from and hits only a ship at about that altitude; shots off their target's altitude are dimmed
- Elemental shots and explosions: pawn slugs, knight water, bishop fire, rook ice, queen and king electricity; impacts scale with the shot's power, and the losing ship explodes before the result shows
- The AI pilot matches its target's altitude and also dodges by climbing or diving; WiFi battles sync altitude
- Ship art for the battle arena: ten fleets, each with a white and a black ship for every unit type
- Pick your fleet in the Comcenter; each AI difficulty flies its own (Easy Star Nomads, Medium Iron Armada, Hard Void Hive)
- Arena ships scale with the arena around the hit width, heavier ships larger; the unit panels show the ship

## [10/09/2026]
- Single Player mode against an on-device AI: Easy, Medium or Hard, playing either color
- Board AI: one-ply greedy play (Easy, Medium) and a Hard alpha-beta search that treats captures as battle chance nodes, running on a background isolate
- Battle AI flies its own ship in the arena: aims, dodges incoming fire, raises the shield
- Fleet progress for the player and each AI difficulty — battle credits, upgrades, win/loss record — saved on the device; AI fleets upgrade within a rubber band of the player's fleet
- Comcenter upgrades the saved player fleet; the board animates opponent moves

## [12/02/2026]
- Disconnect handling for multiplayer via Supabase Presence
- Fix turn bar visibility and multiplayer networking bugs

## [09/02/2026]
- Release APK added to project root for easy distribution
- Alpha 0.1.0-alpha.1: Android release build

## [08/02/2026]
- Phase 2b: Threat indicators — red badge on endangered pieces
- Phase 2: UI polish — animations, power field glow, game over overlay
- Supabase config secured, cloud deployment plan documented

## [07/02/2026]
- Phase 3: Supabase multiplayer transport + lobby UI
- Phase 3: Abstract transport layer + mock networking
- Phase 1: Core game logic, board UI, and local hot-seat mode
