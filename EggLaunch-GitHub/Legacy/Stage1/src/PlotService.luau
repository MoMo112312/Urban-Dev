local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Config = require(ReplicatedStorage.RocketEgg.Shared.Config)
local Profiles = require(script.Parent.ProfileService)
local templates = ServerStorage.RocketEgg.Templates
local world = workspace.RocketEgg

local PlotService = {}
local plots = {}
local byPlayer = {}
local byPlot = {}

-- Each facing pair includes one full segment of the central walkway.
-- Columns expand away from the hub in the order 0, -1, 1, -2, 2 ...
local function addPair()
	local pair = #plots / 2
	local column = math.ceil(pair / 2) * (if pair % 2 == 1 then -1 else 1)
	for _, side in ipairs({ -1, 1 }) do
		local number = #plots + 1
		local plot = templates.Plot:Clone()
		plot.Name = string.format("Plot%02d", number)
		plot:SetAttribute("PlotNumber", number)
		local yaw = if side == -1 then 0 else math.pi
		plot:PivotTo(world.Hub:GetPivot() * CFrame.new(column * 50, 0, side * 35) * CFrame.Angles(0, yaw, 0))
		plot.Sign.Banner.Number.Text = string.format("%02d", number)
		plot.Parent = world.Plots
		table.insert(plots, plot)
	end
end

function PlotService.Init()
	if #plots > 0 then
		return
	end
	assert(#world.Plots:GetChildren() == 0, "Runtime plots folder must start empty")
	for _ = 1, 3 do
		addPair()
	end
end

-- Server-only authorization. Do not use the replicated signs or attributes
-- to check ownership. Future interactions must also check range and rate.
function PlotService.Owns(player: Player, plot: Model): boolean
	return player.Parent == Players and plot ~= nil
		and byPlayer[player] == plot and byPlot[plot] == player
		and plot.Parent == world.Plots
end

function PlotService.Get(player: Player)
	return byPlayer[player]
end

local function firstVacant()
	for _, plot in ipairs(plots) do
		if not byPlot[plot] then
			return plot
		end
	end
	addPair()
	return plots[#plots - 1]
end

function PlotService.Assign(player: Player)
	if player.Parent ~= Players then
		return nil
	end
	if byPlayer[player] then
		return byPlayer[player]
	end

	-- No yields between choosing a vacancy and committing its owner.
	local profile = assert(Profiles.Get(player), "Open a profile before assigning")
	local definition = Config.Rockets[profile.EquippedRocket]
	local rocket = templates.Rockets[definition.Template]:Clone()
	local plot = firstVacant()
	rocket:PivotTo(plot.Display:GetPivot())
	byPlayer[player] = plot
	byPlot[plot] = player
	rocket.Parent = plot.Display
	plot:SetAttribute("OwnerUserId", player.UserId)
	plot.Sign.Banner.Owner.Text = "@" .. player.Name
	player:SetAttribute("REPlot", plot:GetAttribute("PlotNumber"))
	return plot
end

function PlotService.Release(player: Player)
	local plot = byPlayer[player]
	if not plot or byPlot[plot] ~= player then
		return
	end
	byPlot[plot] = nil
	byPlayer[player] = nil
	plot.Display:ClearAllChildren()
	plot:SetAttribute("OwnerUserId", nil)
	plot.Sign.Banner.Owner.Text = "VACANT"
	player:SetAttribute("REPlot", nil)
end

return PlotService
