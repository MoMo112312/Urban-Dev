local Players = game:GetService("Players")
local Profiles = require(script.Parent.Services.ProfileService)
local Plots = require(script.Parent.Services.PlotService)

Plots.Init()
local connections = {}

local function arrive(player: Player, character: Model)
	local root = character:WaitForChild("HumanoidRootPart", 10)
	local plot = Plots.Get(player)
	if root and player.Character == character and plot and Plots.Owns(player, plot) then
		character:PivotTo(plot.Arrival.CFrame)
	end
end

local function joined(player: Player)
	if connections[player] or player.Parent ~= Players then
		return
	end
	Profiles.Open(player)
	Plots.Assign(player)
	connections[player] = player.CharacterAdded:Connect(function(character)
		arrive(player, character)
	end)
	if player.Character then
		task.spawn(arrive, player, player.Character)
	end
end

Players.PlayerRemoving:Connect(function(player)
	if connections[player] then
		connections[player]:Disconnect()
		connections[player] = nil
	end
	Plots.Release(player)
	Profiles.Close(player)
end)
Players.PlayerAdded:Connect(joined)
for _, player in ipairs(Players:GetPlayers()) do
	joined(player)
end
