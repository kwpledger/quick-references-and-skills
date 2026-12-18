# Blender Quick Reference
 
**Authored by:** Kevin Pledger
 
**Verified (and occasionally updated) by:** Claude and ChatGPT/Codex
 
**Last updated:** December 16, 2026
 
Navigation, the G/R/S grammar, modeling, export to Unity and Unreal, and getting un-lost.
 
---
 
**Constants:** Blender **5.x** via the **Microsoft Store** (auto-updates — don't trust a pinned version number) · **default keymap, left-click select** · numpad keys listed, laptop alternatives in §1
 
> ⚠️ **This file is general Blender knowledge. For anything headed into RHWM, `docs/PIPELINE.md` (Blender export conventions) wins.** §9 here is the short, general form.
 
---
 
## 1. Viewport Navigation
 
| Key | Does |
| --- | --- |
| Middle Click (hold) + drag | Orbit |
| `Shift` + Middle drag | Pan |
| Scroll / `Ctrl` + Middle drag | Zoom |
| `Numpad .` | **Frame selected** — the Blender equivalent of Unity's `F` |
| `Home` | Frame everything |
| `Numpad 1` / `3` / `7` | Front / Right / Top view (`Ctrl` + same = opposite side) |
| `Numpad 5` | Toggle perspective / orthographic |
| `Numpad 0` | Look through the active camera |
| `Ctrl` + `Alt` + `Numpad 0` | Snap the active camera to the current view |
| `Numpad /` | Local view — isolate selection (press again to return) |
| `` ` `` (backtick) | **View pie menu** — all the numpad views, no numpad needed |
| `Shift` + `` ` `` | Fly/walk navigation (WASD; `Esc` cancels back to where you started) |
 
**No numpad? No middle mouse?** `Edit --> Preferences --> Input`: **Emulate Numpad** (top-row numbers become view keys — but then they stop switching vertex/edge/face, see §5) and **Emulate 3 Button Mouse** (`Alt` + Left Click = Middle Click).
 
**Framing a camera shot:** `N` sidebar --> **View** tab --> **Lock Camera to View**. Now navigating moves the camera itself. **Turn it off when done**, or the next orbit wrecks your shot.
 
---
 
## 2. Selecting
 
| Key | Does |
| --- | --- |
| Left Click | Select |
| `Shift` + Click | Add to selection / make active (click twice to deselect) |
| `A` | Select all |
| `Alt` + `A` | Deselect all |
| `Ctrl` + `I` | Invert selection |
| `B` | Box select |
| `C` | Circle (paint) select — scroll to resize, Right Click or `Esc` to exit |
| `Alt` + Click (Edit Mode) | Select edge loop |
| `Ctrl` + `Alt` + Click (Edit Mode) | Select edge ring |
| `L` (Edit Mode) | Select linked geometry under the cursor |
| `Ctrl` + `L` (Edit Mode) | Select everything linked to the current selection |
 
**Active vs. selected:** the *active* object is the brighter orange outline — the last one clicked. Many operations (parenting, joining, copying modifiers) act on "selected onto active," so **click the target last**.
 
---
 
## 3. Moving, Rotating, Scaling — the Grammar
 
Blender transforms are sentences: **verb --> axis --> amount --> confirm.**
 
| Step | Keys | Example |
| --- | --- | --- |
| Verb | `G` (grab/move) · `R` (rotate) · `S` (scale) | `R` |
| Axis | `X` / `Y` / `Z` — press **twice** for local axis · `Shift` + axis = everything *except* that axis | `Z` |
| Amount | Type a number (negatives allowed) | `90` |
| Confirm / cancel | Left Click or `Enter` / Right Click or `Esc` | `Enter` |
 
> So `R` `Z` `9` `0` `Enter` rotates 90° around Z. `G` `G` (Edit Mode) is **edge/vertex slide**.
 
| Key | Does |
| --- | --- |
| Hold `Ctrl` while transforming | Snap |
| Hold `Shift` while transforming | Precision (slow) |
| `Shift` + `Tab` | Toggle snapping on/off |
| `O` | Toggle proportional editing (scroll during transform to resize the falloff) |
| `Alt` + `G` / `R` / `S` | Clear location / rotation / scale |
| `Ctrl` + `A` | **Apply** menu — bake transforms into the mesh (see the warning below) |
| `.` (period) | Pivot point pie (median, individual origins, 3D cursor…) |
| `Shift` + `S` | Snap pie — cursor to selected, selection to cursor, cursor to world origin |
| `F9` | Reopen the last operation's settings panel |
| `Shift` + `R` | Repeat last action |
 
> ⚠️ **Apply your scale.** A nonuniform Object Mode scale can make bevels look lopsided. In Object Mode, use `Ctrl` + `A` --> **Scale** before adjusting modifiers. For static props, use **Rotation & Scale** when you also want to bake rotation. **All Transforms** includes Location and can move the origin away from the hinge you just lined up.
 
---
 
## 4. Modes, Adding, Deleting, Organizing
 
| Key | Does |
| --- | --- |
| `Tab` | Toggle Object Mode ↔ Edit Mode |
| `Ctrl` + `Tab` | Mode pie (Sculpt, Weight Paint, Pose…) |
| `Shift` + `A` | Add menu (mesh, light, camera, empty…) — lands at the **3D cursor** |
| `X` or `Delete` | Delete |
| `Shift` + `D` | Duplicate (then move; Right Click drops it in place) |
| `Alt` + `D` | **Linked** duplicate — shares mesh data; edit one, all change |
| `Ctrl` + `J` | Join selected into the active object |
| `P` (Edit Mode) | Separate — split selection into its own object |
| `M` (Object Mode) | Move to collection |
| `H` / `Alt` + `H` / `Shift` + `H` | Hide / unhide all / hide everything unselected |
| `F2` | Rename active object |
| `F3` | **Search every operator by name** — when you know what you want but not where it lives |
| `Ctrl` + `Space` | Maximize the area under the mouse (again to restore) |
| `N` / `T` | Toggle sidebar / toolbar |
| `Ctrl` + `Z` / `Ctrl` + `Shift` + `Z` | Undo / redo (`Edit --> Undo History` to jump back several steps) |
 
**Origin:** Object Mode, Right Click --> **Set Origin** (to geometry, to 3D cursor…). Moving geometry in Edit Mode does **not** move the origin — which is why rotated objects sometimes swing around a point off in space.
 
**Splitting a mesh for separate materials in Unity** (the shared-`Element`-slot problem in the Unity reference §6): Edit Mode --> select the part --> `P` --> **Selection**.
 
---
 
## 5. Edit Mode Modeling
 
| Key | Does |
| --- | --- |
| `1` / `2` / `3` (top row) | Vertex / edge / face select mode |
| `E` | Extrude |
| `I` | Inset faces |
| `Ctrl` + `R` | Loop cut (scroll for more cuts, click, then slide) |
| `K` | Knife (`Enter` to confirm) |
| `Ctrl` + `B` | Bevel edges (`Ctrl` + `Shift` + `B` = bevel vertices) — scroll for segments |
| `F` | Fill — make a face/edge from selection |
| `M` | Merge menu — **By Distance** removes duplicate vertices |
| `Shift` + `N` | Recalculate normals outward (`Ctrl` + `Shift` + `N` = inward) |
| `Alt` + `E` | Extrude menu (along normals, individual faces…) |
| `Ctrl` + `V` / `Ctrl` + `E` / `Ctrl` + `F` | Vertex / edge / face menus |
| `Alt` + `Z` | X-ray toggle — select through the mesh |
 
> **Inside-out faces?** Viewport **Overlays** dropdown --> **Face Orientation**. Blue = facing out (good), red = facing in. Red faces often render invisible or black in Unity and Unreal because backfaces are culled. Fix: select all, `Shift` + `N`.
 
---
 
## 6. Modifiers (Non-Destructive Edits)
 
Properties panel --> wrench tab --> **Add Modifier**. The stack runs **top to bottom**, so order changes the result.
 
| Modifier | Typical use |
| --- | --- |
| **Mirror** | Model half, get both halves — enable **Clipping** so center vertices don't drift apart |
| **Subdivision Surface** | Smooth a low-poly cage. Shortcut: `Ctrl` + `1`–`5` in Object Mode sets the level |
| **Bevel** | Catch-light edges without hand-modeling them (needs applied scale — §3) |
| **Solidify** | Give a plane thickness |
| **Array** | Repeat along an axis (shelves, railings, stairs) |
| **Boolean** | Cut or combine shapes. Messy topology; good for hard-surface blockouts |
| **Decimate** | Reduce poly count — the fix for scan-quality meshes that blow up a Web build |
| **Weld** | Merge-by-distance, non-destructively |
 
**Apply** a modifier: hover over it --> `Ctrl` + `A`. The FBX exporter has an **Apply Modifiers** checkbox, so for export you usually don't need to apply them by hand.
 
---
 
## 7. Shading, Materials, Rendering
 
| Key / Path | Does |
| --- | --- |
| `Z` | Shading pie: Wireframe · Solid · Material Preview · Rendered |
| `Shift` + `Z` | Toggle wireframe |
| `F12` | Render a still image |
| `Ctrl` + `F12` | Render the animation |
| Properties --> **Render** tab | Choose **EEVEE** (fast, real-time-ish) or **Cycles** (path-traced, slow, accurate) |
 
**What survives export to a game engine:** a **Principled BSDF** with image textures plugged into Base Color, Roughness, Metallic, and Normal (through a Normal Map node). Procedural node trees — noise, gradients, math nodes — **do not export.** To keep them, bake them to image textures first (Cycles --> Render tab --> **Bake**).
 
**Textures going missing on another machine:** `File --> External Data --> Pack Resources` embeds them in the `.blend`. Or keep relative paths and move the texture folder with the file.
 
---
 
## 8. Animation Basics
 
| Key | Does |
| --- | --- |
| `I` | Insert keyframe on the default channels (location, rotation, scale) — no menu since Blender 4.1 |
| `K` | Keying set menu (choose exactly what gets keyed) |
| `Alt` + `I` | Delete keyframe on the current frame |
| `Space` | Play / pause |
| `Shift` + `Left Arrow` | Jump to start |
| `Left` / `Right Arrow` | Step one frame |
| `Up` / `Down Arrow` | Jump to next / previous keyframe |
| `T` (Graph Editor / Dope Sheet) | Interpolation (constant, linear, Bézier) |
 
> **Auto Keying** is the record button in the Timeline — same trap as Unity's record button. **Turn it off when done**, or every layout nudge becomes a keyframe.
 
**Frame rate** lives in Properties --> **Output**. Set it before animating. RHWM targets **60 fps**.

**Animation frame rate and game frame rate are independent.** Follow the project's animation and export conventions. Changing Blender's frame rate after placing keyframes changes the animation's duration unless you retime the keys.
 
---
 
## 9. Exporting to a Game Engine
 
`File --> Export --> glTF 2.0 (.glb/.gltf)`. Save these settings as an **Operator Preset** (the `+` beside the presets dropdown at the top of the export dialog) so you only set them once.

### The Differences Between the `.glb` and `.gltf`

GLB and glTF use the same glTF 2.0 data model. Packaging options depend on the Blender version. Only supported material features survive export. Test one material in the engine first.

1. glTF Binary (`.glb`)

    This packs everything into a single binary file.
    - What you get: One `.glb` file containing the JSON scene structure, binary geometry data, and all image textures.
    - Pros: With embedded textures you can move the model as one file.
    - Cons: Not human-readable. You cannot open it in a text editor to quickly tweak a material name or swap a texture without re-exporting.

2. glTF Separate (`.gltf` + `.bin` + textures)

    This splits your model into multiple linked files.
    - What you get: A human-readable `.gltf` text file (JSON) describing the scene hierarchy and materials, a `.bin` file holding the heavy mesh/animation data, and separate image files (`.png`, `.jpg`) for your textures.
    - Pros: Easy to inspect or edit in a text editor; great for version control (like Git) or projects where multiple 3D models share the exact same texture files without duplicating them.
    - Cons: If you move the .gltf file without its accompanying `.bin` or texture folder, the model breaks.

3. glTF Embedded (`.gltf`, only if your exporter offers it)

    This stores everything inside a single text-based JSON file.
    - What you get: One `.gltf` file where the geometry and textures are converted into long Base64 text strings inside the JSON.
    - Pros: Single file like a `.glb`, yet still readable as text.
    - Cons: Base64 encoding bloats the file size by roughly one third for the encoded data and takes longer to parse, making it rarely used in production.

| Feature | GLB (`.glb`) | glTF Separate (`.gltf`) | glTF Embedded (`.gltf`) |
| --- | --- | --- | --- |
| File Count | 1 single file | Multiple (`.gltf`, `.bin`, images) | 1 single file |
| File Size | Compact binary | Usually similar to GLB | Larger due to Base64 |
| Human-Readable | No (binary) | Yes (JSON) | Yes (JSON + Base64) |
| Best Use Case | Game engines, web/AR, sharing | Editing textures, Git, debugging | Quick text-based inspection |

> **Which should you pick?**
> 
> Use GLB by default. Unless you specifically need to swap out texture files manually after exporting or track asset changes in Git, `.glb` is cleaner, self-contained, and less prone to missing-asset errors. (Note: If you are importing into Unity, Unity doesn't support glTF/GLB natively out of the box—you'll need a free package like Unity's official glTFast package to read either format.)
 
### Before every export
 
- [ ] `Ctrl` + `A` --> **Rotation & Scale** on static props
- [ ] Verify the object's origin is where the engine should pivot
- [ ] Apply Location only when deliberately baking the object's position into its mesh
- [ ] Normals checked with Face Orientation (§5)
- [ ] Objects named meaningfully — the names become the engine's names

### FBX settings only

Use `File --> Export --> FBX (.fbx)` for the FBX pipeline. Save a separate preset. The glTF exporter has different controls.
 
| Setting | Recommended | Why |
| --- | --- | --- |
| **Limit to → Selected Objects** | ✓ | Export only what you meant to |
| **Object Types** | Mesh, Armature (Empty if needed) | ⚠️ **Leave Camera and Light unchecked** — this prevents the bundled-lights problem in the Unity reference §6 at the source |
| **Apply Scalings** | FBX Units Scale | Check the imported dimensions with the cube test below |
| **Apply Modifiers** | ✓ | Bakes the modifier stack into the exported mesh |
| **Path Mode / Embed Textures** | Copy + Embed | Textures travel inside the FBX (Unity extracts them to `.fbm`) |
| **Bake Animation** | ✓ only if the object is animated | Otherwise it's dead weight |
 
### The One-Meter Cube Test

Before trusting a new export preset, export a 1 m × 1 m × 1 m cube.

| Application | Expected dimensions |
| --- | --- |
| Blender | 1 × 1 × 1 meters |
| Unity | 1 × 1 × 1 units (standard convention) |
| Unreal | 100 × 100 × 100 centimeters |

Also verify the object's forward direction, pivot, and scale. Fix the pipeline before exporting an entire collection of assets.

### Unity FBX — the −90° rotation
 
Blender is **Z-up**; Unity is **Y-up**. Exported with defaults, props often arrive with **Rotation X = −90** on the root. Pick one fix:
 
1. Unity side: FBX importer --> Model tab --> **Bake Axis Conversion** ✓
2. Blender side: FBX export --> **Apply Transform** ✓ (marked experimental — fine for static meshes, can misbehave with armatures)

### Unreal FBX — different units, same up-axis
 
Unreal is **Z-up like Blender** but works in **centimeters**. Static meshes exported with the settings above generally arrive at correct size and orientation. Character rigs have known quirks (an extra root bone, scale surprises) — see `Unreal Engine Quick Reference.md` §8 and verify with your first character before trusting a pipeline.
 
---
 
## 10. Python & Scripting
 
Relevant for writing scripts and for reading what Blender MCP is doing.
 
| Where | What |
| --- | --- |
| **Scripting** workspace (top tabs) | Text editor + Python console + Info log |
| **Info** editor | Logs the Python equivalent of **every click you make** — the fastest way to learn the API |
| `Edit --> Preferences --> Interface --> Python Tooltips` | Hover any button to see its Python path |
| Hover a field + `Ctrl` + `Shift` + `C` | Copy its full data path |
 
**Blender 5.0 API changes that break older scripts and add-ons:**
 
- The EEVEE engine identifier is `BLENDER_EEVEE` again. It was `BLENDER_EEVEE_NEXT` in 4.2–4.5, so scripts written in that window check for the wrong name.
- Dictionary-style access to add-on property storage was removed — `bpy.context.scene['cycles']` no longer reaches Cycles' settings. Use the attribute form (`scene.cycles`).
If an add-on or MCP connection breaks right after an auto-update, suspect the add-on's compatibility with the new version before suspecting your file.
 
---
 
## 11. "I'm Lost" — Rescue Table
 
| Symptom | Fix |
| --- | --- |
| Can't find the object | Select it in the Outliner, hover viewport, `Numpad .` |
| View is sideways / upside down | `` ` `` pie --> pick a view, or `Numpad 1` |
| Everything else vanished | You're in local view — `Numpad /` |
| Object won't move where expected | Check you're in the right mode (`Tab`) and the pivot (`.`) |
| Keys do the wrong thing | Mouse is over a different editor — shortcuts follow the **mouse**, not the last click |
| Whole UI is one giant panel | `Ctrl` + `Space` to un-maximize |
| Crashed before saving | `File --> Recover --> Auto Save` (interval in `Preferences --> Save & Load`) |
| Saved over something important | The previous save is beside it as `filename.blend1` — rename to `.blend` |
 
---
 
## 12. Things I Learned the Hard Way
 
- The Microsoft Store version **auto-updates**, and an update can break add-ons (Blender MCP included) without touching your files. After an update, first launch may offer to import the previous version's settings — accept it, or your preferences and add-ons look "gone."
- Shortcuts act on the editor **under the mouse**. Half of "Blender ignored my keypress" is the cursor sitting over the Outliner.
- Scale applied, normals checked, cameras and lights left out — before every export.
