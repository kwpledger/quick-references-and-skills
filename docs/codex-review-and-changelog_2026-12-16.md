# Codex review · December 16, 2026

The ZIP contains the eight revised files under their original names. This note stays outside the ZIP.

## Git Quick Reference

- §1a uses `git status --show-stash` so the expected branch and local stash reminder appear together. Confirm the branch before pulling. The two rebase reminders stay where each workflow needs them.
- §1b makes 2a and 2b alternatives and includes deletions. §1c stops if main cannot fast-forward after a PR. Keep the temporary branch until you understand any divergence.
- §2 points to §2c and explains what gets staged for an amendment. §3 clarifies tagging an older commit. §4 keeps investigation commands together and separates aborting an operation from inspecting history.
- §6b and §11 repeat the same two-PC warning. The old emergency table stays out. §7 shows untracked files when inspecting a stash. §10 distinguishes push rejection causes and checks the intended branch before switching.

## Blender Quick Reference

- §3 changes the warning below the transform table. The command grammar stays intact. §8 distinguishes animation timing from the project target. §9 separates glTF packaging from FBX settings and qualifies file-size and texture claims.

## Terminal Quick Reference

- §§2–6 distinguish recursive listings, CMD and PowerShell flags, and Bash paths.
- §8 repairs the profile creation command and leaves the built-in `clh` alias alone. The example uses `Clear-FullHistory` explicitly. Loading the function and erasing history are separate steps. Existing profiles were untouched.

## Unity and Unreal Engine Quick References

- Unity §6 removes the table promising that every clip and reference survives an FBX replacement. The swap checklist stays. §8 updates the Version Control setting path.
- Unreal §§4, 6, 8 and 9 clarify Save, Blueprint compilation, armature import, plugin binaries and conflicting edits. Git LFS now points to §10c. The project version replaces the moving latest-version claim and roadmap predictions.

## Both folder templates and README

- Both templates explain how to preserve a folder on clone. The Unity template keeps the .addedbykevin example and DO-NOT-DELETE-ME.txt convention. Unreal keeps .gitkeep and the Developers dependency check.
- README retains all seven links. Skill dates remain pending because the skill version histories were not included. Cross-document link conversion is deferred.

## Checks

Verified stash visibility in a disposable Git repository, README targets, table widths, code fences and archived file contents. No changes to live profiles, repos or projects. Application versions, service pricing and project-specific behavior were not independently tested.
