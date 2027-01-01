# Echoes of Aether — Android 2.5D Action RPG

A free-to-play anime-inspired fantasy action RPG prototype built with Godot 4.8.

## Gameplay systems
- 2.5D fantasy arena combat with touch and keyboard controls
- Toggleable **AUTO battle**: the hero finds the nearest enemy, moves into range, attacks and uses the burst skill
- Stage progression: clear enemy waves to advance; every fifth stage includes a boss
- Farming rewards: enemies grant EXP and gold; defeated enemies drop collectible crafting materials
- Character progression: EXP levels the hero, increasing maximum HP and attack power
- Gold upgrades: spend gold on additional attack power
- Inventory: collect Aether Shards, Slime Cores and Boss Crystals
- Local save: current/best stage, level, EXP, gold, inventory and total kills persist on device

## Controls
- Android: directional pad, ATTACK, BURST, DODGE and AUTO toggle
- Keyboard: WASD to move, Space to attack, E for burst, Shift to dodge
- AUTO ON: the hero automatically approaches enemies and attacks; AUTO OFF returns movement to manual control
- UPGRADE ATK: spend gold to increase attack power

## Build APK in the cloud
1. Open the repository Actions tab.
2. Select **Build Echoes of Aether APK**.
3. Choose **Run workflow** on branch main.
4. Download artifact `echoes-of-aether-android-apk` after a successful run.
5. Extract the ZIP and install the debug APK on Android.

The APK is a debug build for testing, not a Play Store release. Progress is saved locally on the device. Auto battle is an in-game feature and does not run while the app is closed.

## Quality checks
- Godot 4.8 headless project import and runtime smoke test
- Android debug APK export
- GDScript Toolkit static review report
- GdUnit4 gameplay regression tests

## Development notes
The current build uses procedural placeholder character/enemy meshes. The next visual milestone is replacing them with animated anime-style characters, boss models, skill effects, UI art and sound assets under compatible free licenses.
