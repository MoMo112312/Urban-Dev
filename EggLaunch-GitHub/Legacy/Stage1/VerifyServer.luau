-- READ-ONLY. Run in the SERVER Command Bar during a Studio test with 2+ players.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsServer())
local Players = game:GetService("Players")
local services = game:GetService("ServerScriptService").RocketEgg.Services
local plots = require(services.PlotService)
local profiles = require(services.ProfileService)
local config = require(game:GetService("ReplicatedStorage").RocketEgg.Shared.Config)
local participants = Players:GetPlayers()
assert(#participants >= 2, "Start a server with two players and wait for both characters.")
local taken = {}
local numbers = {}
for _, player in ipairs(participants) do
	local plot = assert(plots.Get(player), "No plot for " .. player.Name)
	local profile = assert(profiles.Get(player), "No profile for " .. player.Name)
	local number = plot:GetAttribute("PlotNumber")
	assert(number and not taken[plot] and not numbers[number], "Duplicate assignment")
	taken[plot], numbers[number] = player, true
	assert(plots.Owns(player, plot) and plot:GetAttribute("OwnerUserId") == player.UserId)
	assert(plot.Sign.Banner.Owner.Text == "@" .. player.Name)
	assert(player:GetAttribute("REPlot") == number)
	assert(profile.Cash == config.StarterCash and player:GetAttribute("RECash") == profile.Cash)
	assert(profile.EquippedRocket == config.StarterRocket and profile.OwnedRockets[profile.EquippedRocket])
	assert(player:GetAttribute("RERocketId") == profile.EquippedRocket)
	local ship = assert(plot.Display:FindFirstChild(config.Rockets[profile.EquippedRocket].Template))
	assert(#plot.Display:GetChildren() == 1 and ship:IsA("Model"))
	assert((ship:GetPivot().Position - plot.Display.Position).Magnitude < 0.01)
end
local all = workspace.RocketEgg.Plots:GetChildren()
assert(#all >= math.max(6, #participants))
for _, plot in ipairs(all) do
	for _, player in ipairs(participants) do
		assert(plots.Owns(player, plot) == (taken[plot] == player), "Incorrect authorization")
	end
	if not taken[plot] then
		assert(plot:GetAttribute("OwnerUserId") == nil and #plot.Display:GetChildren() == 0)
	end
end
assert(#game:GetService("ReplicatedStorage").RocketEgg.Remotes:GetChildren() == 0)
print("PASS: unique plots, server ownership matrix, starting profiles, display rockets and HUD attributes for", #participants, "players.")
