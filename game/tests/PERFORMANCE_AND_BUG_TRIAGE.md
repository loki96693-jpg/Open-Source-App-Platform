# Android performance and bug triage

## Automated checks already wired into GitHub Actions
- Godot 4.8 headless editor import and script validation.
- Godot headless runtime smoke test.
- GdUnit4 gameplay tests.
- GDScript Toolkit lint report (currently informational/baseline, not a blocking gate).
- Android Emulator install/launch check with process and resumed-activity assertions.
- Emulator diagnostics: Logcat, `dumpsys meminfo`, `dumpsys gfxinfo`, and process CPU snapshot.

## Tools and what they can prove
| Tool | Purpose | Limitation |
|---|---|---|
| GdUnit4 | Unit/integration tests for gameplay logic | Does not measure real-device GPU performance |
| Godot headless | Script parse, resource import and basic runtime checks | Does not render the full Android UI path |
| Android Emulator + ADB | Install, launch, crash and log checks | Emulator results do not guarantee every physical phone |
| Logcat | Native crashes, ANRs, script errors and warnings | Logs need triage; not every warning is a defect |
| Godot Profiler/Monitors | Frame time, physics time, draw calls, object count, memory | Best inspected in a representative gameplay session |
| Android Studio Profiler / Perfetto | CPU, memory, rendering and system traces | Requires a longer profiling session and suitable device/emulator |
| GDScript Toolkit | Static style and common code-quality issues | Lint warnings are not necessarily runtime bugs |

## Practical performance budgets (initial targets, to be validated)
- Target 60 FPS on capable devices; maintain at least 30 FPS on lower-tier devices.
- Avoid sustained frame times above 33.3 ms on the low-tier target.
- Keep memory stable during a 10-minute repeated combat/farming loop; investigate monotonic growth.
- No crash, ANR, missing resource, script error or audio initialization error.
- Test both idle scene and high-load combat with boss, multiple enemies, loot and VFX.

These are targets, not measured results. Do not label the game as meeting them until measurements are collected.

## Bug triage order
1. Reproduce from a clean install and capture exact device/API, steps and Logcat.
2. Classify: startup/crash, rendering, gameplay, audio, save/load, performance or input.
3. Add a regression test where possible.
4. Fix the smallest responsible code/resource change.
5. Run headless validation, GdUnit4 and Android emulator checks.
6. Compare memory/frame diagnostics before and after.
7. Confirm on a physical Android device before claiming device compatibility.

## Manual Godot profiling procedure
Run a representative scene with the Godot editor Profiler and Monitors visible. Record FPS, frame time, physics frame time, draw calls, object/node count and memory at idle, normal combat and boss/VFX peak. Use Android Studio Profiler or Perfetto for CPU/memory/system traces on a real device. Record device model, Android version, resolution and renderer with every result.
