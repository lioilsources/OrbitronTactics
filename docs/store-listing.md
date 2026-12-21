# Store listing — Archion

## Graphics

Rendered from the real screens by `STORE_SCREENSHOTS=1 flutter test
test/store_screenshots`; regenerate after any UI change.

| File | Use |
|---|---|
| `docs/store/screenshots/{en,cs}/01_lobby.png` … `07_how_to_play.png` | Phone screenshots, 1080 x 1920, in this order |
| `docs/store/screenshots_ios/{en,cs}/…` | App Store iPhone 6.9", 1320 x 2868, same order |
| `docs/store/screenshots_ipad/{en,cs}/…` | App Store iPad 13", 2064 x 2752, same order |
| `docs/store/feature_graphic_{en,cs}.png` | Play feature graphic, 1024 x 500, per language |
| `fastlane/metadata/android/{en-US,cs-CZ}/images/icon.png` | Play hi-res icon, 512 x 512, from `assets/icon/icon.png`; the App Store icon comes from the build |

Tablet screenshots (7" and 10") are optional on Play and not made.

## Names and short descriptions

| | English | Čeština |
|---|---|---|
| App name (30) | Archion | Archion |
| Short description (80) | Chess-like tactics where every capture is a real-time battle. | Taktika jako šachy, kde je každé braní bitva v reálném čase. |

## Full description

The store texts live in `fastlane/metadata/`: Play in
`android/{en-US,cs-CZ}/full_description.txt`, App Store in
`ios/<locale>/description.txt` (the same text), with the subtitle,
promotional text and keywords next to them.

## In-app products (one-time, non-consumable)

Product ids are the same on Google Play and in App Store Connect.

Price: **USD 0.99** for each single product, **USD 4.99** for the Commander Edition (everything); store price points in USD, other currencies by the store's automatic conversion, the same on Google Play.

| Product id | Name | USD |
|---|---|---|
| `com.ol1n.orbitrontactics.pack.commander` | Commander Edition | 4.99 |
| `com.ol1n.orbitrontactics.pack.world_olympus_titans` | Olympus × Titans (world) | 0.99 |
| `com.ol1n.orbitrontactics.pack.world_samurai_yokai` | Samurai × Yōkai (world) | 0.99 |
| `com.ol1n.orbitrontactics.pack.world_hussites_crusaders` | Hussites × Crusaders (world) | 0.99 |
| `com.ol1n.orbitrontactics.pack.world_asgard_ragnarok` | Asgard × Ragnarök (world) | 0.99 |
| `com.ol1n.orbitrontactics.pack.world_bogatyrs_koschei` | Bogatyrs × Koschei (world) | 0.99 |
| `com.ol1n.orbitrontactics.pack.world_camelot_morgana` | Round Table × Morgana (world) | 0.99 |
| `com.ol1n.orbitrontactics.pack.world_dwarves_dragons` | Dwarves × Dragons (world) | 0.99 |
| `com.ol1n.orbitrontactics.pack.world_egypt_assyria` | Egypt × Assyria (world) | 0.99 |
| `com.ol1n.orbitrontactics.pack.world_elves_goblins` | Elves × Goblins (world) | 0.99 |
| `com.ol1n.orbitrontactics.pack.world_horus_seth` | Horus × Seth (world) | 0.99 |
| `com.ol1n.orbitrontactics.pack.world_living_undead` | Living × Undead (world) | 0.99 |
| `com.ol1n.orbitrontactics.pack.world_vampires_werewolves` | Vampires × Werewolves (world) | 0.99 |
| `com.ol1n.orbitrontactics.pack.world_white_black_magic` | White Magic × Black Magic (world) | 0.99 |
| `com.ol1n.orbitrontactics.pack.fleet_solar_crusade` | Solar Crusade | 0.99 |
| `com.ol1n.orbitrontactics.pack.fleet_neon_runners` | Neon Runners | 0.99 |
| `com.ol1n.orbitrontactics.pack.fleet_crystal_choir` | Crystal Choir | 0.99 |
| `com.ol1n.orbitrontactics.pack.fleet_ronin_blades` | Ronin Blades | 0.99 |
| `com.ol1n.orbitrontactics.pack.fleet_atomic_age` | Atomic Age | 0.99 |
| `com.ol1n.orbitrontactics.pack.fleet_abyssal_tide` | Abyssal Tide | 0.99 |
| `com.ol1n.orbitrontactics.pack.ace` | Ace pack | 0.99 |
| `com.ol1n.orbitrontactics.pack.phantom` | Phantom pack | 0.99 |
| `com.ol1n.orbitrontactics.pack.striker` | Striker pack | 0.99 |
| `com.ol1n.orbitrontactics.pack.music_retro` | Retro Arcade music | 0.99 |

Free worlds: Space, Rome × Carthage, Knights × Orcs and Heaven × Hell
(`PieceSkin.free`). Every other
world is sold and is in the Commander Edition. Fleets show only in the
Space world, which their store text says. A Google Play product can only
be created once an AAB that knows it has been uploaded; then import it
into RevenueCat.

The ids come from `StoreCatalog` in the app; a product the app does not
know is ignored, and an item the store does not list shows "Not in the
store yet".

## Google Play — Data safety answers

- Collects data: **yes**. Shares data with third parties: **no** (service
  providers processing on our behalf do not count as sharing).
- Encrypted in transit: **yes**. Users can request deletion: **yes**
  (by email, see the privacy policy).
- Data types, all **collected**, none optional except the nickname:
  - Personal info → **Name**: the lobby nickname; app functionality.
  - Personal info → **User IDs**: the anonymous player id; app
    functionality, analytics.
  - Financial info → **Purchase history**: app functionality.
  - App activity → **App interactions**: product events; analytics.
  - App info and performance → **Crash logs**, **Diagnostics**: analytics.
- No ads, no advertising id.

## Apple — App Privacy answers

- Data linked to the user: none (no account, no email) until the first
  build with Ol1n Pass. From that build on: **Purchases** and **User ID**
  are linked (the random Pass ID stays the same on the device and the
  purchases are kept under it), purpose App Functionality.
- Data not linked to the user: Product Interaction, Crash Data, Other
  Diagnostic Data, Other User Content (nickname); before the Pass build also
  Purchases and User ID (anonymous).
- Tracking: **no**.

## Content rating

Stylized ship explosions, no blood, no chat, no user-generated content
beyond a nickname shown to one opponent, no gambling. Expected: PEGI 3 /
Everyone / Apple 4+. Target audience in Play Console: 13+, so the Families
policy does not apply.

## App Store Connect

Store texts for en-GB, en-US and cs live in `fastlane/metadata/ios/<locale>/`
(Play texts in `fastlane/metadata/android/{en-US,cs-CZ}/`). Upload the
iPhone and iPad screenshots, replacing what is there:

    APP_STORE_CONNECT_API_KEY_PATH=<api key json> python3 tools/store/upload_app_store_screenshots.py
