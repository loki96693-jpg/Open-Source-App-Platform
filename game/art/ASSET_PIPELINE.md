# Free art production pipeline

## Recommended toolchain
| Task | Tool | Use |
|---|---|---|
| Anime character concept, line art, paint, sprite cleanup | Krita | Desktop source art (.kra), transparent PNG exports |
| 2.5D character modeling, rigging, animation, environment props | Blender | .blend source, export animated GLB |
| Low-poly props and quick stylized models | Blockbench | GLB/OBJ props; not a substitute for detailed anime character illustration |
| Sprite atlas editing | Pixelorama | Sprite sheets, frame timing, pixel-art assets |
| Level/map blockout | LDtk or Tiled | Layout and collision planning |
| Narrative branching | Twine or Ink | Dialogue, choices and quest branches |
| Runtime | Godot 4.8 | Import, animation, materials, effects and Android export |

Krita and Blender are desktop-oriented tools; do not assume they can be installed and run comfortably on an Android phone. Use browser-based story/map planning on mobile, and use GitHub Actions/cloud desktop workflows for repeatable builds. No paid tool is required by this pipeline.

## Production sequence
1. Lock the character bible and silhouette before modeling.
2. Create Aether turnaround and face sheet in Krita.
3. Build a clean humanoid model in Blender, UV unwrap and texture it.
4. Rig with a humanoid skeleton and author the required animation set.
5. Export GLB with embedded textures and animation tracks.
6. Import into Godot and create an AnimationTree/AnimationPlayer controller.
7. Validate idle/run/attack/hit/skill transitions in a dedicated test scene.
8. Profile on Android: draw calls, texture memory, polygon count, frame time and APK size.
9. Only after validation replace the existing placeholder visuals in the gameplay scene.

## Runtime asset folder convention
- `game/art/source/`: editable source files; do not load these at runtime.
- `game/art/characters/aether/`: Aether GLB or sprite atlas and metadata.
- `game/art/characters/seris/`, `kael/`, `nyx/`: supporting cast.
- `game/art/enemies/`: enemy and boss assets.
- `game/art/environments/`: environment meshes and textures.
- `game/art/vfx/`: transparent effect textures and shaders.
- `game/art/ui/`: icons, portraits and panels.

## Asset acceptance checklist
- [ ] Correct silhouette and character-bible palette
- [ ] Front/side/back proportions match
- [ ] No text, logos or interface baked into character textures
- [ ] Transparent or cleanly masked background for sprite assets
- [ ] All animation frames share a stable pivot and scale
- [ ] GLB has a named skeleton and all expected animation tracks
- [ ] Textures are embedded or included with relative paths
- [ ] Asset license/source recorded in `ASSET_CREDITS.md`
- [ ] Android import and emulator smoke test pass
