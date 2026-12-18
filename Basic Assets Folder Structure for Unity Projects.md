# Basic Asset Folder Structure for a New Unity Project

**Authored by:** Kevin Pledger

**Verified (and occasionally updated) by:** Claude and ChatGPT/Codex

**Last updated:** December 18, 2026

**Instructions:** Set up this folder structure in any new Unity Project. These will be populated as you build your project, putting assets into reliable locations.

> - `Resources/`: create when needed. Assets under `Resources/` are included in the player build even if nothing directly references them.
> - `StreamingAssets/`: reserve for files that need to be copied into the build in their original form.
> - `Editor/`: special folder name for editor-only scripts.
> - `ThirdParty/`: leave imported packages in their original locations when their internal dependencies or update process require it.
> - Empty folders: Git tracks files. When the last tracked file disappears, the folder may disappear on checkout too (remember `.addedbykevin/`). To keep a folder, commit `DO-NOT-DELETE-ME.txt` inside it. Under `Assets/`, commit the folder and placeholder `.meta` files Unity generates. A folder `.meta` alone cannot recreate the directory on checkout.

---

## Directory Tree
```
Folder PATH listing for volume Windows
Volume serial number is xxxx-xxxx

D:\Unity Projects\<projectName>\Assets
├─── _Project
│    ├─── Animations
│    ├─── Audio
│    │    ├─── Music
│    │    ├─── SFX
│    │    └─── Voiceover
│    ├─── Input
│    ├─── Materials
│    │    ├─── Equipment
│    │    └─── Library
│    ├─── Models
│    │    ├─── Architecture
│    │    ├─── Characters
│    │    ├─── Cutscenes
│    │    ├─── Equipment
│    │    └─── Props
│    ├─── Prefabs
│    │    ├─── Characters
│    │    ├─── Cutscenes
│    │    ├─── Environment
│    │    └─── UI
│    ├─── ScriptableObjects
│    ├─── Scripts
│    │    ├─── Core
│    │    ├─── Cutscenes
│    │    ├─── Editor
│    │    ├─── Interactions
│    │    ├─── Player
│    │    └─── UI
│    ├─── Shaders
│    ├─── Signals
│    ├─── Textures
│    ├─── Timelines
│    ├─── UI
│    │    ├─── Fonts
│    │    ├─── Icons
│    │    └─── Sprites
│    ├─── VFX
│    └─── Video
├─── AIToolkit
├─── Resources
├─── Scenes
├─── Settings
│    └─── BuildProfiles
├─── StreamingAssets
└─── ThirdParty
```
