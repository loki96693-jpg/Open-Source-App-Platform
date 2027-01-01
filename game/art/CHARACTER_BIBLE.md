# ECHOES OF AETHER — Anime Character Bible

## Visual target
Replace the current primitive capsule/box placeholder meshes with original, production-ready anime action-RPG characters. Target: premium 2D anime key-art quality translated into a 2.5D game presentation. Do not treat a single concept illustration as a finished in-game character.

## Main hero: AETHER
- Role: young male Aether wielder; agile sword-and-spell protagonist.
- Silhouette: lean athletic build, medium-long layered black hair with blue highlights, asymmetric fringe, bright cyan eyes.
- Costume: fitted midnight-blue/black combat coat with white split tails, restrained gold filigree, high collar, one armored shoulder, fitted gloves, layered belt and boots.
- Signature motif: cyan crystal at the sternum and a luminous single-edged Aether blade.
- Palette: midnight navy #101A35, cobalt #2457A8, cyan #54DFFF, ivory #E9EDF5, antique gold #C99B4B.
- Personality read: reserved, observant, determined; not a generic knight.
- Animation personality: controlled footwork, quick precise sword arcs, brief magical afterimages.

## Supporting cast
### SERIS — the archivist
Silver-lavender hair, violet eyes, white/navy mage uniform, gold star-map ornaments, floating grimoire. Calm and analytical. Palette: #D9D7F2, #7770C8, #24345B, #E5C878.
### KAEL — the frontier lancer
Short ash-brown hair, amber eyes, dark green travel armor, long spear and weathered mantle. Blunt but loyal. Palette: #243B32, #8DAD78, #C78A49.
### NYX — the void rival
Long charcoal hair, magenta-red eyes, asymmetrical black armor, fractured violet crystal and shadow ribbons. Palette: #171323, #6F3AA8, #D44C83.

## Enemy design language
- Voidling: small corrupted creature with readable head/torso/limb separation and a bright exposed core.
- Aether Warden: elite humanoid knight with a distinct weapon silhouette and layered armor.
- Stage boss: large readable silhouette, unique head shape, signature attack tell, separate damaged/phase-two appearance. Bosses every fifth stage must not be scaled-up copies of normal enemies.

## Required model / sprite deliverables
Every playable character needs:
1. Clean front, 3/4, side and back turnaround on neutral background.
2. Face sheet: neutral, determined, hurt, surprised, angry.
3. Costume callouts: hair, eyes, chest emblem, shoulder armor, gloves, boots, weapon and material swatches.
4. Gameplay animation set: idle (6 frames), run (8), dash (5), jump (4), basic combo (8), hit (3), skill cast (8), victory (6).
5. Separate transparent PNG layers for body, hair, weapon, cape/coat tails, and VFX where possible.
6. Sprite sheet JSON/atlas metadata with frame rectangles, pivot/origin, frame rate and animation names.
7. Source file (Krita .kra / Blender .blend) and exported runtime asset.

## Technical acceptance for Godot
- Prefer a rigged GLB for 3D 2.5D characters or transparent PNG sprite sheets for 2D billboards.
- GLB: apply transforms, humanoid proportions, named skeleton, animations, PBR textures, sensible mobile polygon budget, no missing external textures.
- Sprite sheets: power-of-two texture where practical, transparent background, consistent character scale and pivot, no baked UI/text, no background.
- Export PNG in sRGB; keep source files outside runtime import folders if large.
- Every asset must have a documented source and license. Do not copy copyrighted game characters or use unlicensed commercial packs.

## Current state / honesty
The existing Godot hero is still a procedural 3D placeholder built from primitive meshes. The concept art direction is defined here, but production-quality rigged/animated game assets have not yet been integrated. A concept sheet alone is not a playable animation asset.
