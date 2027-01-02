# Android-only character modeling and Godot import

## Mobile modeling app
Use [Prisma3D on Google Play](https://play.google.com/store/apps/details?id=com.prisma3D.prisma3D) as the first modeling/rigging option on Android. Its Play listing describes modeling, texturing, rigging/skinning, keyframe animation and export formats including glTF. The app has in-app purchases; check the export options available in the installed version before committing to a workflow.

A second option is [Modeler 3D: Polygon Modeling](https://play.google.com/store/apps/details?id=com.modeler.app), whose Play listing states that the free tier exports GLB, OBJ and FBX, with limits on projects and image resolution. It may be more suitable for mesh construction than a fully animated anime hero.

## First asset: Aether
Create the hero using the character requirements in `CHARACTER_BIBLE.md`. Prioritize a clean readable silhouette, layered midnight-blue coat, cyan chest crystal, black hair with blue accents, and a single-edged energy blade.

### Export contract
- Preferred runtime format: **GLB (.glb)**, one self-contained file.
- Required filename and path: `game/art/characters/aether/Aether.glb`.
- Root: a 3D scene / Node3D.
- Include mesh, materials, UVs and textures in the GLB; avoid external texture paths.
- If animated, include a named humanoid skeleton and an AnimationPlayer with an animation whose name contains `idle` (case-insensitive). Add run, attack, hit and skill animations next.
- Apply transforms and orient the character facing Godot's forward direction (-Z); keep feet near the ground plane.
- Keep the model mobile-friendly: start around 10k-25k triangles, one 1K-2K texture atlas, limited materials; profile before raising budgets.
- Record the source project and asset license in `ASSET_CREDITS.md`.

## Import to the game using Android only
1. Export `Aether.glb` from the modeling app to the phone's Downloads folder.
2. Open the GitHub repository in the Android browser/app and upload the file to `game/art/characters/aether/Aether.glb` (GitHub web upload supports binary assets). Keep the file reasonably small; use Git LFS only if configured for the repository.
3. Commit the file. The APK workflow imports the GLB as part of the Godot project.
4. The player script automatically loads this GLB when present. If it is absent or not a valid PackedScene, the procedural fallback remains active.
5. Download the APK artifact from the successful GitHub Actions run, install it, and inspect the character on-device.

## Integration already prepared
`game/scripts/player.gd` looks for the exact GLB path above. It replaces the procedural hero visuals only after the GLB loads as a Node3D scene, and starts the first animation whose name contains `idle`. Collision and gameplay logic remain controlled by the existing CharacterBody3D.

## Acceptance checks before replacing the fallback permanently
- Model is visible, correctly scaled, facing the camera/gameplay direction and grounded.
- No missing textures/materials or pink surfaces.
- Idle animation plays; movement does not break the skeleton.
- Attack/hit/skill animations are added and driven by gameplay states in a later integration pass.
- Emulator screenshot and logcat show no import, rendering or script errors.
- Test on a real Android device before claiming device performance.

**Current status:** import hook is implemented, but no user-created GLB has been committed yet. The existing placeholder remains until the first model file is uploaded and passes the Android build/emulator checks.
