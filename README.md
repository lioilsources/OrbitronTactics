# Archion

The game is called **Archion**; Orbitron Tactics is its old name, which the repo, the Dart package and the bundle ids still carry.


A strategic 2-player chess variant with custom piece movement rules, power field domination victory conditions, and real-time multiplayer via Supabase. Features local hot-seat mode, a single-player mode against an on-device AI, threat indicators, custom formations, and a cloud-based lobby system.

## Platforms

| Platform | Status |
|----------|--------|
| iOS | Supported |
| Android | Supported |

## Features

- 8×8 board with custom piece types and movement rules
- 5 power fields — control all five at the end of your turn to win
- Real-time multiplayer via Supabase Realtime (Broadcast + Presence)
- Local hot-seat mode
- Single Player against an on-device AI, with fleet progress
- Ten fleets of ship art for the battle arena
- Battle arena with altitude, banking ships and elemental explosions
- Battle music per attacking unit type and sound effects per element
- Maneuvers drawn as gestures: 11–13 per ship, armed four at a time
- Free to play, no ads; a store for premium fleets, maneuver packs and music
- English and Czech, following the device's language
- How to play pages on first launch, control hints in the first battle
- Threat indicators (red badge on endangered pieces)
- Disconnect handling via Supabase Presence
- 344 unit and widget tests

## Single Player

Pick a difficulty and your color in the lobby. The AI plays the board and flies its own ship in every battle.

| Difficulty | Board | Arena |
|------------|-------|-------|
| Easy | One move ahead, noisy judgement, ignores threats | Slow reactions and ship, sloppy aim, rarely shields |
| Medium | One move ahead, weighs battle odds and threats | Quicker reactions and dodging |
| Hard | Searches up to three plies, captures weighed by battle odds, within an 800 ms budget on a background isolate | Fast reactions, leads its aim, dodges early, shields reliably |

Difficulty is skill only; unit strength comes from **fleet progress**. Battles earn credits for the winner's fleet. You spend yours in the Comcenter, while each difficulty has its own AI fleet that upgrades itself after every game — never more than 0 / 1 / 2 levels (Easy / Medium / Hard) ahead of your fleet. Credits, upgrades and win/loss records are saved on the device.

Every fleet has its own ship art, a white and a black ship for each unit type. Pick one of ten fleets in the Comcenter; Easy, Medium and Hard fly Star Nomads, Iron Armada and Void Hive.

## Battle

A capture is decided in a realtime arena. Drag across your half to dodge, forward to climb and back to dive — your ship travels the whole of its half, from its own edge to just short of the divider. A shot flies at the altitude it was fired from and only hits a ship at about that altitude, so to hit the enemy you have to fly where it can hit you too. Each unit fires its own element and explodes in it: pawns slugs, knights water, bishops fire, rooks ice, queens and kings electricity.

## Maneuvers

Let go of the helm and draw a gesture on the 3×3 pad, as on a lock screen, and the ship takes over: it flies the maneuver and fires from its own plan. A sidestep drops onto the enemy's altitude, a loop goes over the top with shots passing underneath, a barrel roll rides through a lane, a dash crosses the arena, a shadow sticks to the enemy wherever it goes — and every ship has a signature of its own, from the knight's Leap to the king's Crown. The mirrored gesture flies the mirrored maneuver.

Maneuvers cost energy: a ship starts a battle half charged and wins 12 back a second, so there is room for one every few seconds. Four are armed at a time, on a pad that shows what they cost and what they look like.

New ones are earned by winning battles with that ship, bought with credits in the Comcenter, or come in a pack. Owned maneuvers can be trained twice: cheaper, quicker, and either an extra shot or a longer window where shots pass through.

The attacker's unit type picks the battle music, and every element has its own shot and an explosion with a long echo. The speaker button in the battle header turns the sound off.

## Store

The whole game is free. The Comcenter's Store tab sells looks and sidegrades,
all one-time purchases at USD 0.99 each, the Commander Edition at USD 4.99:

| Product | Contents |
|---------|----------|
| Commander Edition | Everything below, and everything added later |
| A premium fleet | Solar Crusade, Neon Runners, Crystal Choir, Ronin Blades, Atomic Age or Abyssal Tide |
| Ace, Phantom and Striker packs | The corkscrew, the cloaked Phantom and the two-pass Strafing Run for every ship |
| Retro Arcade music | Every battle theme again as 8-bit chiptune |

Vanguard and the three AI fleets (Star Nomads, Iron Armada, Void Hive) stay
free, and so do the standard themes. The packs are sidegrades: a slow
balance test pits each pack maneuver against the closest earnable one in
every ship, and neither wins more than 44 % of 900 battles. Purchases go through RevenueCat to Google Play and the App Store;
Restore purchases is at the bottom of the Store tab. Debug builds sell
everything for free.

## Tech Stack

- Flutter / Dart 3.10.7
- Riverpod 2.6.1 (StateNotifier pattern)
- Supabase Flutter 2.8.0
- Freezed 2.x (immutable models with JSON serialization)
- shared_preferences (fleet progress, purchases cache, onboarding)
- purchases_flutter (RevenueCat in-app purchases)
- sentry_flutter (crash reports)
- Pure Dart game logic and AI (no Flutter dependencies)

## Build

```bash
# iOS
flutter run -d ios

# Android
flutter run -d android

# Release, with the keys from release.example.json
flutter build appbundle --release --dart-define-from-file=release.json

# Store screenshots and feature graphics into docs/store
STORE_SCREENSHOTS=1 flutter test test/store_screenshots

# Tests (as CI runs them)
flutter test --exclude-tags slow

# Two-phone robot: random online and WiFi games, both phones compared after
# every event. A long run, and the replay of a seed it reported
GAME_BOT_RUNS=5000 flutter test test/features/game/data/two_phones_bot_test.dart
GAME_BOT_SEED=42 flutter test test/features/game/data/two_phones_bot_test.dart

# AI self-play, Hard vs Medium (~1 min)
flutter test --tags slow
```

## Documentation

- [CHANGELOG.md](CHANGELOG.md) — development history
- [GALLERY.md](GALLERY.md) — screenshots and videos
- [docs/privacy.html](docs/privacy.html), [docs/support.html](docs/support.html) — privacy policy and support, served by GitHub Pages at `https://lioilsources.github.io/OrbitronTactics/`
- [docs/store-listing.md](docs/store-listing.md) — store texts, products, Data safety
- [Prompts/10-RELEASE-checklist.md](Prompts/10-RELEASE-checklist.md) — release steps that need accounts and keys
