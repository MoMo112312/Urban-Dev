-- ROCKET EGG: COSMIC PLINKO | STAGE 1
-- Paste this entire file into Studio's Command Bar in Edit mode, not into a Script.
-- Only intended for a blank Baseplate. Does not edit, delete or move existing objects.
local RunService = game:GetService("RunService")
assert(RunService:IsStudio() and not RunService:IsRunning(), "Stop Play/Run before installing.")

local storage = game:GetService("ServerStorage")
local replicated = game:GetService("ReplicatedStorage")
local server = game:GetService("ServerScriptService")
local starterGui = game:GetService("StarterGui")
local starter = game:GetService("StarterPlayer")
local client = starter:FindFirstChildOfClass("StarterPlayerScripts")
assert(client, "StarterPlayerScripts not found")

local origin = Vector3.new(0, 0.25, -80)
local conflicts = {}
local function inspect(root)
	for _, object in ipairs(root:GetDescendants()) do
		if object:IsA("LuaSourceContainer") or object:IsA("LayerCollector")
			or object:IsA("RemoteEvent") or object:IsA("RemoteFunction")
			or object:IsA("UnreliableRemoteEvent") or object.Name:lower():find("rocketegg", 1, true)
			or object.Name:lower():find("plot", 1, true) then
			table.insert(conflicts, object:GetFullName())
		end
	end
end
for _, service in ipairs({ workspace, storage, replicated, server, starterGui, starter,
	game:GetService("StarterPack"), game:GetService("ReplicatedFirst") }) do
	inspect(service)
end
local spawnCount = 0
for _, item in ipairs(workspace:GetChildren()) do
	if item:IsA("SpawnLocation") then
		spawnCount += 1
		if spawnCount > 1 or item.Position.Z - item.Size.Magnitude / 2 < -20 then
			table.insert(conflicts, item:GetFullName())
		end
	elseif item:IsA("Part") and item.Name == "Baseplate" and item.Anchored
		and item.CFrame.UpVector.Y > 0.99999 and item.Position.Y + item.Size.Y / 2 <= 0 then
		-- Keep the original baseplate.
	elseif not item:IsA("Terrain") and not item:IsA("Camera") then
		table.insert(conflicts, item:GetFullName())
	end
end
local region = Region3.new(origin - Vector3.new(80, 4, 60), origin + Vector3.new(80, 24, 60)):ExpandToGrid(4)
local _, occupancy = workspace.Terrain:ReadVoxels(region, 4)
local function occupied()
	for _, slice in ipairs(occupancy) do
		for _, row in ipairs(slice) do
			for _, fill in ipairs(row) do
				if fill > 0 then
					return true
				end
			end
		end
	end
	return false
end
if occupied() then
	table.insert(conflicts, "Workspace.Terrain in the build area")
end
if #conflicts > 0 then
	error("Stage 1 stopped before writing. Review the existing project; do not install a duplicate system:\n"
		.. table.concat(conflicts, "\n"))
end
