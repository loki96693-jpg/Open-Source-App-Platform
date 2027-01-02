# Free Windows Cloud + AI-assisted Blender workflow

## What this workflow provides
- A disposable Windows VM hosted by GitHub Actions (windows-latest).
- Blender installed automatically on that VM.
- Aether's original stylized anime-inspired base mesh generated from the project character bible by a Blender Python scene script.
- An editable .blend source file and a self-contained animated .glb export.
- Automatic copy of the GLB to game/art/characters/aether/Aether.glb, commit to the repository, then dispatch of the Godot Android build/emulator workflow.

## Start it from Android
1. Open the repository's Actions tab.
2. Select **Generate Aether 3D Model (Free Windows Cloud)**.
3. Tap **Run workflow** and select the default branch.
4. Wait for the Windows job to finish.
5. The generated GLB is committed to the game folder. The workflow then starts **Build Echoes of Aether APK**.
6. Download the aether-blender-source-and-glb artifact if you also want the editable .blend source. The APK is a separate artifact from the Android build workflow.

## Important limits
- This is a Windows cloud build worker, not a persistent interactive Windows desktop or remote GUI session. GitHub-hosted VMs are created for a job and discarded after it ends.
- For a public repository, standard GitHub-hosted Windows runners are free under GitHub's published Actions policy. Availability and usage policy can change.
- The current generator is an original procedural base model, designed from the Aether character bible with AI-assisted design/code authoring. It is not yet a hand-sculpted production character, a full facial rig, or a complete combat animation set.
- The first exported idle is a subtle root-breathing animation. Further work is required for humanoid skinning, run/attack/hit/skill animation, optimized UV texture atlases, and visual review in Godot/Android.
- Do not claim the model passed Godot or emulator validation until the downstream workflow completes successfully.

## Asset contract
Runtime path: game/art/characters/aether/Aether.glb.
The existing player import hook looks for this exact path. The Godot model validation job checks that the GLB imports as a 3D scene and contains mesh nodes. The Android build workflow then validates, exports and smoke-tests the APK.
