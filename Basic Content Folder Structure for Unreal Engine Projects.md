# Basic Content Folder Structure for a New Unreal Engine Project

**Authored by:** Kevin Pledger

**Verified (and occasionally updated) by:** Claude and ChatGPT/Codex

**Last updated:** December 18, 2026

**Instructions:** Set up this folder structure in any new Unreal Engine project. These will be populated as you build your project, putting assets into reliable locations.

> - Unreal's equivalent of `Assets/` is `Content/`. Folders created in File Explorer are fine while they are EMPTY. Once assets are in them, move and rename only in the Content Browser (see `Unreal Engine Quick Reference.md` §9).
> - Git tracks files. To recreate an otherwise empty folder on clone, commit a `.gitkeep` file inside it. Unity folder metadata does not change this Git behavior.
> - Fab packs install their own top-level folders directly under Content. Leave them where Fab puts them. That is the reason everything of yours lives under `_Project`.
> - `Movies/` is a magic folder, like `StreamingAssets` in Unity: media files there get packaged with the build. It must sit at the Content root.
> - `.gitkeep` is an ordinary placeholder filename with no special Git behavior.
> - `Developers/` content should have no production dependencies before excluding it from packaged builds.

---

## Directory Tree
```
Folder PATH listing for volume Windows
Volume serial number is xxxx-xxxx

D:\unreal-engine-projects\<ProjectName>\Content
├─── _Project
│    ├─── Animations
│    ├─── Audio
│    │    ├─── Music
│    │    ├─── SFX
│    │    ├─── SoundCues
│    │    └─── Voiceover
│    ├─── Blueprints
│    │    ├─── Characters
│    │    ├─── Components
│    │    ├─── Core
│    │    ├─── Cutscenes
│    │    ├─── Environment
│    │    ├─── Interaction
│    │    ├─── Interfaces
│    │    ├─── Libraries
│    │    └─── Player
│    ├─── Cinematics
│    │    └─── Cameras
│    ├─── Data
│    ├─── Input
│    ├─── Maps
│    ├─── Materials
│    │    ├─── Instances
│    │    └─── Masters
│    ├─── Meshes
│    │    ├─── Architecture
│    │    ├─── Characters
│    │    ├─── Cutscenes
│    │    ├─── Equipment
│    │    └─── Props
│    ├─── Physics
│    ├─── Sequences
│    ├─── Textures
│    ├─── UI
│    │    ├─── Textures
│    │    └─── Widgets
│    └─── VFX
├─── Developers
└─── Movies
```

---

## Unity → Unreal folder mapping

```
Prefabs + Scripts       → Blueprints (a Blueprint is both)
ScriptableObjects       → Data (Data Assets, Data Tables)
Timelines + Signals     → Sequences (Level Sequences; events live inside them)
Scenes                  → Maps (kept under _Project, not at the root)
Models                  → Meshes
Shaders                 → Materials/Masters (Material Instances go in Instances)
(new)                   → Input (Enhanced Input actions and mapping contexts)
(new)                   → Textures (Unreal imports textures as separate assets)
(new)                   → VFX (Niagara systems)
StreamingAssets / Video → Movies
Settings/BuildProfiles  → no folder; these live in Config\ outside Content
ThirdParty              → no folder; Fab content creates its own
Developers              → optional personal sandbox, one subfolder per person, exclude from builds only after checking dependencies
```
