# Rocket Egg: Cosmic Plinko — Stage 1

This is a standalone installer, not a saved place. It has not been installed in your project or playtested in Studio. All geometry is original Roblox Parts and meshes; there are no external assets, audio IDs, purchases, or enabled gameplay controls.

## Install on a blank Baseplate

1. Open a blank Baseplate in Roblox Studio. If you already have a game, keep it intact and use a separate blank test place for this package. Save a backup. Stop Play/Run.
2. Open the Command Bar and Output from Studio's Window or View menu. Open `InstallStage1.luau` as text, copy the entire file, paste it into the **Command Bar** in Edit mode and execute it once. Do not put it in a runtime script. There are no downloads, HTTP calls, plugins, API settings, or additional steps to enable.
3. The installer checks for existing scripts, remotes, UI, potential system names, nonstandard workspace content, and occupied terrain at the starting site. If it stops, review Output. Do not delete your project or disable the checks. Use a fresh Baseplate for testing or have the existing systems inspected and integrated separately. This guard isn't a comprehensive review of an existing game.
4. The installer adds six top-level entries to existing services (listed below), without changing the default spawn or baseplate. In Edit mode select `Workspace.RocketEgg.Hub` and press F to frame the hub at (0, 0.25, -80). Plots and occupied displays appear **during Play**. Use Play, not Run, for a player. Save locally after testing.
5. Optional: set `StarterCash` in `ReplicatedStorage.RocketEgg.Shared.Config` to a nonnegative whole number, then start a fresh session. Default: 250. Data resets on leave and is not persisted.

## Explorer hierarchy

Full paths below include every authored project folder and script, model groups, and functional markers. Decorative part, constraint, icon-shape and trim descendants are omitted. The installer creates the models and UI, not just the scripts.

| Path | Class / role |
|---|---|
| `ReplicatedStorage.RocketEgg` | Folder |
| `ReplicatedStorage.RocketEgg.Shared` | Folder |
| `ReplicatedStorage.RocketEgg.Shared.Config` | ModuleScript |
| `ReplicatedStorage.RocketEgg.Remotes` | Empty Folder. No client requests in Stage 1. |
| `ServerScriptService.RocketEgg` | Folder |
| `ServerScriptService.RocketEgg.Bootstrap` | Script |
| `ServerScriptService.RocketEgg.Services` | Folder |
| `ServerScriptService.RocketEgg.Services.ProfileService` | ModuleScript |
| `ServerScriptService.RocketEgg.Services.PlotService` | ModuleScript |
| `ServerStorage.RocketEgg` | Folder |
| `ServerStorage.RocketEgg.Templates` | Folder |
| `ServerStorage.RocketEgg.Templates.Plot` | Model, deck origin at its pivot |
| `ServerStorage.RocketEgg.Templates.Plot.Deck` | Model, includes half a promenade segment |
| `ServerStorage.RocketEgg.Templates.Plot.Pump` | Inactive decorative Model |
| `ServerStorage.RocketEgg.Templates.Plot.LaunchPad` | Inactive Model |
| `ServerStorage.RocketEgg.Templates.Plot.Arrival` | Invisible Part, character arrival transform |
| `ServerStorage.RocketEgg.Templates.Plot.Display` | Invisible Part, display anchor and rocket parent |
| `ServerStorage.RocketEgg.Templates.Plot.Sign` | Invisible Part |
| `ServerStorage.RocketEgg.Templates.Plot.Sign.Banner` | BillboardGui |
| `ServerStorage.RocketEgg.Templates.Plot.Sign.Banner.Number` | TextLabel |
| `ServerStorage.RocketEgg.Templates.Plot.Sign.Banner.Owner` | TextLabel |
| `ServerStorage.RocketEgg.Templates.Rockets` | Folder |
| `ServerStorage.RocketEgg.Templates.Rockets.Pipwing` | Model, pivot at feet |
| `ServerStorage.RocketEgg.Templates.Rockets.Pipwing.Airframe` | Model |
| `ServerStorage.RocketEgg.Templates.Rockets.Pipwing.Porthole` | Model |
| `ServerStorage.RocketEgg.Templates.Rockets.Pipwing.LandingGear` | Model |
| `StarterPlayer.StarterPlayerScripts.RocketEgg` | Folder |
| `StarterPlayer.StarterPlayerScripts.RocketEgg.Hud` | LocalScript |
| `StarterGui.RocketEggHUD` | ScreenGui, safe insets and persistent across respawns |
| `StarterGui.RocketEggHUD.Bar` | Frame |
| `StarterGui.RocketEggHUD.Bar.Cash` | Frame |
| `StarterGui.RocketEggHUD.Bar.Plot` | Frame |
| `StarterGui.RocketEggHUD.Bar.Rocket` | Frame |
| `Workspace.RocketEgg` | Folder |
| `Workspace.RocketEgg.Hub` | Model, central compass and beacons |
| `Workspace.RocketEgg.Plots` | Folder, populated by the server at runtime |

Each HUD field has an icon frame, a caption and a value label. Runtime plots are named `Workspace.RocketEgg.Plots.Plot01` through `Workspace.RocketEgg.Plots.Plot06` initially, with the same descendants as the template. Each occupied display has a separate cloned Model, e.g. `Workspace.RocketEgg.Plots.Plot01.Display.Pipwing`. The pool expands by facing pairs when full. Keep the hub pivot and the layout dimensions intact if editing. Leave the runtime plots folder empty in Edit mode.

## Script responsibilities

| Path | Purpose |
|---|---|
| `ReplicatedStorage.RocketEgg.Shared.Config` | Starter Cash, starter rocket ID, display metadata and template key. No secret data. |
| `ServerScriptService.RocketEgg.Services.ProfileService` | `Open`, `Get`, `Close` for immutable session records. Server emits Cash and equipped rocket attributes. |
| `ServerScriptService.RocketEgg.Services.PlotService` | Builds the plot pool. `Assign` takes a player only, never a requested plot. `Get`, `Owns`, `Release` consult private server mappings. Sets signs and clones or clears the rocket. |
| `ServerScriptService.RocketEgg.Bootstrap` | Handles joins, existing players, character arrivals, respawns, cleanup and profile lifetime. |
| `StarterPlayer.StarterPlayerScripts.RocketEgg.Hud` | Renders the local player's three server-supplied values and drops decorative icons on narrow screens. No inputs or requests. |

There are no claim prompts or remotes. Walking onto a plot never changes ownership. A local visual edit cannot change the server's ownership records. Future actions must validate the target, ownership, state, proximity and rate on the server before mutating anything.

## Studio acceptance checklist — not yet run

- [ ] **Join:** Play. Arrive on your plot facing the pad. See one ivory-and-orange Pipwing with a blue window, a matching name sign, and $250, your numbered plot and Pipwing in the HUD.
- [ ] **Two players:** Start Server & Clients with two players. Compare both windows. They must have distinct plot numbers and owner signs. Each should have one display rocket; the remaining plots should be vacant. Check Output for errors.
- [ ] **Server verification:** With both clients joined, switch to the **server** Command Bar, paste `VerifyServer.luau` and execute it. It asserts unique plot assignment, every player/plot ownership combination, rocket placement, default profiles and the values sent to the HUD. It does not inspect client pixels.
- [ ] **No claiming:** Walk the first player onto the second player's pad and pump. Nothing should activate or transfer. Run the server check again. Neither player's HUD or sign should change.
- [ ] **Respawn:** Reset one character. Their plot, rocket and profile must remain the same, with one HUD and one rocket.
- [ ] **Leave/reuse:** Close one client. On the server the old plot should display VACANT, with no owner attribute or rocket. The other player keeps their original plot. Join a replacement in the same server if supported and verify reuse of the first free slot.
- [ ] **Layout:** Test phone portrait/landscape, desktop and gamepad. All three values must be readable without covering core controls. There should be no selectable controls in this HUD.
- [ ] **Session reset:** Stop and start again. Profiles should use the configured defaults. Optional: try seven clients and check for eight plots with seven unique owners.

## Source notes

The five runtime sources are in `src/`. The `build/` files run only as part of the installer or during packaging; do not install them as game scripts. To regenerate the installer after changing the source, run `python build/package.py` from this folder. No Python installation is needed to use the prebuilt installer.
