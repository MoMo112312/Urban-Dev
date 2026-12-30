# Egg Launch — Studio source archive

This snapshot contains the locally saved Roblox code, including an early standalone prototype. **It is not a backup of the current Studio place.** Later in-place edits to the server, save system, client controllers and UI are not included. The source folders are separate tools, not one runnable game or a Rojo project.

## Studio tools

Use a separate test place. The FBX kits and textures are in the original art packages, outside this code repository.

1. **Map:** import `StarfallKit.fbx` with separate meshes, select its Model in Edit mode, run `Studio/Starfall/Assemble.luau` in the Command Bar and choose `Studio/Starfall/Layout.json`. Creates `Workspace.StarfallGrove`. This older layout has 13 bases with eight pet displays each; the current design calls for 15 displays per base.
2. **Rocket, egg, pet and wheel templates:** import `OrbitalsKit.fbx` as one Model with separate meshes. Select it in Edit mode, run `Studio/Orbitals/Install.luau` in the Command Bar and select `Studio/Orbitals/Parts.json`. Creates `ReplicatedStorage.Orbitals`. If needed, use local copies of the installer files to set the respective Grove or Orbitals texture ID.
3. **Modules:** add three ModuleScripts under `ReplicatedStorage.Orbitals`, named `OrbitRules`, `OrbitMotion` and `Skyward`. Paste the matching `.luau` files from `Studio/Orbitals` and `Studio/Skyward`. `OrbitMotion` requires its sibling `OrbitRules`. Call `Skyward.Play(rocketTemplate, uprightPadCFrame)` from a LocalScript for the exterior shot. The returned function stops the effect and restores the camera.
4. **Server integration:** `OrbitRules` is an example adapter, not a datastore or remote handler. Only the server should validate ownership and balances, roll outcomes and commit rewards and cooldowns. Its uniform 1–4 egg quantity roll is a prototype assumption, not final balancing. `OrbitMotion` and `Skyward` are client visuals only.

## Historical prototype

`Legacy/Stage1` includes the original source, build scripts, generated installer and checks. See its README for instance paths. Its placeholder rocket, plot system and session-only profiles predate the current progression. Do not run its installer over your existing place.

## Repository hygiene

Create a **private** repository first. Commit only this folder's contents, including `.gitignore`. Review the staged file list and diff before pushing. Enable GitHub secret scanning and push protection where available. Keep credentials in a server-side secret store, never in shared modules. Ignore rules do not remove previously committed data or detect credentials pasted inside source code.
