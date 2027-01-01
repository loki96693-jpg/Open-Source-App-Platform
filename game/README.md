# Echoes of Aether — Android Prototype

A free-to-play 2.5D fantasy action-survival prototype built with Godot 4.8.

## Current prototype
- 3D arena with a fixed angled camera for a 2.5D presentation
- Touch movement controls and keyboard support
- Basic melee attack, area burst and short dodge dash
- Chasing enemies, health, waves and kill counter
- Local save for best wave and total kills
- Android debug APK export through GitHub Actions

## Controls
- Android: directional pad, ATTACK, BURST and DODGE
- Keyboard: WASD to move, Space to attack, E for burst, Shift to dodge

## Build APK in the cloud
1. Open the repository Actions tab.
2. Select Build Echoes of Aether APK.
3. Choose Run workflow on branch main.
4. Download artifact echoes-of-aether-android-apk after success.
5. Extract the ZIP and install the debug APK on Android.

The APK is a debug build for testing, not a Play Store release. Progress is saved locally on the device.

## Next milestones
1. Test APK on multiple Android aspect ratios and touch layouts.
2. Add animated character models, VFX, sound and boss patterns.
3. Add stage selection, equipment and persistent player progression.
4. Profile and optimise performance on real Android hardware.

## Automated code review and testing

- **CodeRabbit** reviews pull requests and suggests code changes. The repository includes `.coderabbit.yaml`; activate the GitHub App for this repository at https://github.com/marketplace/coderabbit-ai. App installation and repository authorization must be completed by the repository owner.
- **GDScript Toolkit** runs `gdlint` in GitHub Actions and publishes a `gdscript-static-review` report artifact.
- **GdUnit4** runs gameplay regression tests in GitHub Actions. The workflow pins a Godot 4.8-compatible GdUnit4 revision because the latest stable 6.2.x line does not list Godot 4.8 as compatible.
- Current unit tests cover player starting health, damage/invulnerability, dash cooldown behavior and basic enemy damage.

Open the repository Actions tab to inspect each tool's test result and download available reports.
