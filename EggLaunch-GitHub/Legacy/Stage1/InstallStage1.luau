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

-- Original anchored geometry. All coordinates are relative to a deck at Y=0.
local V = Vector3.new
local C = CFrame.new
local turn = CFrame.Angles
local rgb = Color3.fromRGB
local navy = rgb(29, 45, 73)
local edge = rgb(63, 90, 124)
local road = rgb(89, 121, 148)
local ice = rgb(197, 223, 231)
local white = rgb(248, 249, 239)
local teal = rgb(13, 174, 177)
local mint = rgb(95, 255, 224)
local orange = rgb(255, 108, 53)
local honey = rgb(255, 193, 66)
local glass = rgb(29, 122, 191)
local neon = Enum.Material.Neon

local function group(parent, name, kind)
	local object = Instance.new(kind or "Model")
	object.Name = name
	object.Parent = parent
	return object
end

local function block(parent, name, size, cf, color, solid, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.CanCollide = solid == true
	p.CanTouch = false
	p.CanQuery = p.CanCollide
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = material or Enum.Material.SmoothPlastic
	p.Color = color
	p.Size = size
	p.CFrame = cf
	p.Parent = parent
	return p
end

local function disc(parent, name, diameter, height, cf, color, solid, material)
	local p = block(parent, name, V(height, diameter, diameter), cf * turn(0, 0, math.pi / 2), color, solid, material)
	p.Shape = Enum.PartType.Cylinder
	return p
end

local function oval(parent, name, size, cf, color)
	local p = block(parent, name, size, cf, color)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	return p
end

local function marker(parent, name, cf)
	local p = block(parent, name, V(0.25, 0.25, 0.25), cf, white)
	p.Transparency = 1
	p.CastShadow = false
	return p
end

local function rocketTemplate(parent)
	local ship = group(parent, "Pipwing")
	local body = group(ship, "Airframe")
	disc(body, "Bell", 3.3, 1.2, C(0, 1.3, 0), navy)
	disc(body, "NozzleRim", 3.6, 0.28, C(0, 0.76, 0), edge)
	disc(body, "EngineCollar", 4, 0.85, C(0, 2.1, 0), teal)
	oval(body, "Shell", V(6.2, 10.4, 6.2), C(0, 6.35, 0), white)
	disc(body, "Waist", 5.67, 0.65, C(0, 3.82, 0), teal)
	disc(body, "Pinstripe", 5.91, 0.14, C(0, 4.29, 0), honey)
	oval(body, "Crown", V(4.68, 5.5, 4.68), C(0, 9.9, 0), orange)
	disc(body, "CrownBand", 4.95, 0.32, C(0, 9.66, 0), honey)
	disc(body, "Aerial", 0.15, 1.35, C(0, 12.92, 0), navy)
	oval(body, "Beacon", V(0.64, 0.64, 0.64), C(0, 13.63, 0), mint).Material = neon

	local window = group(ship, "Porthole")
	local face = C(0, 6.96, 2.83) * turn(math.pi / 2, 0, 0)
	disc(window, "Gasket", 3.08, 0.44, face, navy)
	disc(window, "Brass", 2.8, 0.42, face * C(0, 0.12, 0), honey)
	disc(window, "Seal", 2.3, 0.42, face * C(0, 0.2, 0), navy)
	oval(window, "Glass", V(2.02, 2.02, 0.83), C(0, 6.96, 3.16), glass)
	oval(window, "Reflection", V(0.38, 0.7, 0.12), C(-0.36, 7.3, 3.53) * turn(0, 0, -0.6), white)
	oval(window, "Spark", V(0.22, 0.22, 0.11), C(0.19, 7.49, 3.52), mint)
	for i = 0, 7 do
		local a = math.pi * i / 4
		oval(window, "Rivet", V(0.13, 0.13, 0.12), C(math.cos(a) * 1.27, 6.96 + math.sin(a) * 1.27, 3.18), white)
	end

	local feet = group(ship, "LandingGear")
	for _, yaw in ipairs({ -math.pi / 2, math.pi / 2, math.pi }) do
		local base = turn(0, yaw, 0)
		oval(feet, "SweptFin", V(1.42, 5.66, 2.06), base * C(0, 2.9, 3.21) * turn(-0.47, 0, 0), orange)
		disc(feet, "Strut", 0.84, 1.55, base * C(0, 1, 4.21), edge)
		disc(feet, "Boot", 1.52, 0.43, base * C(0, 0.22, 4.21), navy)
		disc(feet, "Trim", 1.43, 0.13, base * C(0, 0.5, 4.21), honey)
	end
	ship.WorldPivot = C()
	return ship
end

local function buildPad(plot, base)
	local pad = group(plot, "LaunchPad")
	disc(pad, "Apron", 19, 0.18, base * C(0, 0.09, 0), edge, true)
	disc(pad, "OuterRing", 17.3, 0.36, base * C(0, 0.3, 0), navy, true)
	disc(pad, "GuideLight", 15.5, 0.16, base * C(0, 0.49, 0), mint, false, neon)
	disc(pad, "Plate", 14.8, 0.32, base * C(0, 0.57, 0), teal, true)
	disc(pad, "Well", 12, 0.12, base * C(0, 0.76, 0), navy, true)
	disc(pad, "InnerRing", 7.8, 0.08, base * C(0, 0.84, 0), edge, true)
	for i = 1, 16 do
		local point = base * turn(0, i * math.pi / 8, 0)
		local main = i % 4 == 0
		block(pad, "Index", V(if main then 1.55 else 0.44, 0.06, 0.58),
			point * C(0, 0.5, 8.17), if main then honey else white)
	end
	marker(plot, "Display", base * C(0, 0.88, 0))
end

local function buildPump(plot, base)
	local pump = group(plot, "Pump")
	disc(pump, "Footing", 7.6, 0.18, base * C(0, 0.09, 0), edge, true)
	disc(pump, "Trim", 6.8, 0.21, base * C(0, 0.2, 0), honey, true)
	disc(pump, "Plinth", 6, 0.3, base * C(0, 0.29, 0), navy, true)
	disc(pump, "Tank", 2.75, 3.5, base * C(0, 2.18, 0), orange, true)
	for _, y in ipairs({ 0.76, 3.69 }) do
		disc(pump, "Band", 3, 0.4, base * C(0, y, 0), edge, true)
	end
	disc(pump, "Piston", 0.68, 1.6, base * C(0, 4.52, 0), white, true)
	block(pump, "Handle", V(4.4, 0.52, 0.58), base * C(0, 5.34, 0), navy, true)
	for _, side in ipairs({ -1, 1 }) do
		block(pump, "Grip", V(1.25, 0.66, 0.72), base * C(side * 1.72, 5.34, 0), teal)
	end
	local gauge = base * C(0, 2.28, 1.34) * turn(math.pi / 2, 0, 0)
	disc(pump, "Gauge", 1.99, 0.41, gauge, navy)
	disc(pump, "Dial", 1.58, 0.44, gauge, white)
	block(pump, "Needle", V(0.13, 0.68, 0.08), base * C(-0.21, 2.43, 1.6) * turn(0, 0, 0.94), orange)
	disc(pump, "Spindle", 0.23, 0.6, gauge, navy)
	pump.WorldPivot = base
end

local function buildSign(plot)
	local pin = marker(plot, "Sign", C(-12, 8.6, -6))
	local board = group(pin, "Banner", "BillboardGui")
	board.Size = UDim2.fromOffset(178, 36)
	board.MaxDistance = 68
	board.LightInfluence = 0
	local function label(name, text, left, width, bg, color)
		local item = group(board, name, "TextLabel")
		item.Size = UDim2.fromOffset(width, 32)
		item.Position = UDim2.fromOffset(left, 2)
		item.BorderSizePixel = 0
		item.BackgroundColor3 = bg
		item.TextColor3 = color
		item.Font = Enum.Font.GothamBold
		item.Text = text
		item.TextScaled = true
		Instance.new("UICorner", item).CornerRadius = UDim.new(0, 9)
		Instance.new("UITextSizeConstraint", item).MaxTextSize = 15
		local padding = Instance.new("UIPadding", item)
		padding.PaddingLeft = UDim.new(0, 5)
		padding.PaddingRight = UDim.new(0, 5)
	end
	label("Number", "00", 0, 37, mint, navy)
	label("Owner", "VACANT", 40, 138, navy, white)
end

local function plotTemplate(parent)
	local plot = group(parent, "Plot")
	local deck = group(plot, "Deck")
	block(deck, "Foundation", V(46, 2, 42), C(0, -1.24, 0), navy, true)
	block(deck, "Rim", V(45.8, 0.34, 41.8), C(0, -0.36, 0), teal, true)
	block(deck, "Surface", V(45, 0.28, 41.6), C(0, -0.14, 0), ice, true)
	block(deck, "Promenade", V(50, 2.2, 14), C(0, -1.1, 28), road, true)
	block(deck, "Threshold", V(14, 0.12, 1.7), C(0, 0, 20.9), edge, true)
	block(deck, "Lane", V(50, 0.04, 0.25), C(0, 0.02, 23), white)
	for _, x in ipairs({ -20, -10, 0, 10, 20 }) do
		block(deck, "LaneDash", V(4, 0.05, 0.28), C(x, 0.03, 34.45), ice)
	end
	for _, side in ipairs({ -1, 1 }) do
		block(deck, "Curb", V(0.8, 0.76, 40), C(side * 22, 0.37, 0), edge, true)
		block(deck, "EdgeLight", V(0.28, 0.08, 37), C(side * 22, 0.78, 0), mint, false, neon)
		block(deck, "ApronMark", V(12, 0.05, 0.35), C(side * 14, 0.03, 19.5), white)
		for _, z in ipairs({ -19, 19 }) do
			local point = C(21.9 * side, 0, z)
			disc(deck, "Bollard", 1.46, 2.24, point * C(0, 1.12, 0), navy, true)
			disc(deck, "Lens", 1.36, 0.52, point * C(0, 2.45, 0), mint, false, neon)
			disc(deck, "Cap", 1.44, 0.18, point * C(0, 2.77, 0), edge)
		end
	end
	block(deck, "Backstop", V(43, 1.2, 0.85), C(0, 0.6, -20), edge, true)
	for _, x in ipairs({ -16, -10, -4, 4, 10, 16 }) do
		block(deck, "BackLight", V(3.5, 0.25, 0.1), C(x, 0.78, -19.55), mint, false, neon)
	end
	for _, z in ipairs({ 9, 12, 15 }) do
		block(deck, "Walkway", V(7, 0.07, 2.4), C(2, 0.04, z), white)
	end
	buildPad(plot, C(3, 0, -4))
	buildPump(plot, C(-12, 0, 1) * turn(0, 0.48, 0))
	buildSign(plot)
	marker(plot, "Arrival", CFrame.lookAt(V(1, 4, 16), V(2, 4, -4)))
	plot.WorldPivot = C()
	return plot
end

local function buildHub(parent, origin)
	local hub = group(parent, "Hub")
	disc(hub, "Roundel", 23, 0.18, C(0, 0.09, 0), navy, true)
	disc(hub, "Halo", 21.6, 0.12, C(0, 0.2, 0), mint, false, neon)
	disc(hub, "Center", 20.7, 0.22, C(0, 0.26, 0), teal, true)
	disc(hub, "Compass", 16, 0.13, C(0, 0.41, 0), navy, true)
	for index = 1, 8 do
		local axis = turn(0, index * math.pi / 4, 0)
		local major = index % 2 == 0
		block(hub, "CompassPoint", V(1.35, 0.07, if major then 5.7 else 3.4),
			axis * C(0, 0.51, if major then 4 else 3.3), if major then white else honey)
		block(hub, "Tick", V(0.5, 0.07, 1.55), axis * C(0, 0.41, 9.1), ice)
	end
	disc(hub, "Sun", 6.25, 0.16, C(0, 0.56, 0), honey, true)
	disc(hub, "Core", 4.35, 0.09, C(0, 0.68, 0), orange, true)
	for _, side in ipairs({ -1, 1 }) do
		local post = C(16 * side, 0, 0)
		disc(hub, "Foot", 3.8, 0.8, post * C(0, 0.4, 0), navy, true)
		disc(hub, "Tower", 1.1, 10, post * C(0, 5, 0), edge, true)
		disc(hub, "Beacon", 1.25, 2.4, post * C(0, 10, 0), mint, false, neon)
		disc(hub, "Crown", 1.5, 0.46, post * C(0, 11.4, 0), navy)
		for i = 1, 3 do
			local width = 4.5 - i * 0.72
			block(hub, "Pennant", V(width, 0.82, 0.21), post * C(side * (width / 2 + 0.58), 9.12 - i * 0.98, 0),
				if i == 2 then honey else orange)
		end
	end
	hub.WorldPivot = C()
	hub:PivotTo(C(origin))
end

-- Runs once at install time. The resulting UI is editable in StarterGui.
local function makeHUD()
	local ink = Color3.fromRGB(14, 26, 51)
	local cream = Color3.fromRGB(247, 252, 255)
	local gold = Color3.fromRGB(255, 194, 69)
	local mint = Color3.fromRGB(80, 235, 209)
	local peach = Color3.fromRGB(255, 139, 96)

	local function box(parent, name, pos, size, color, radius)
		local f = Instance.new("Frame")
		f.Name = name
		f.Position = pos
		f.Size = size
		f.BorderSizePixel = 0
		if color then
			f.BackgroundColor3 = color
		else
			f.BackgroundTransparency = 1
		end
		if radius then
			Instance.new("UICorner", f).CornerRadius = UDim.new(0, radius)
		end
		f.Parent = parent
		return f
	end

	local function label(parent, name, text, y, height, color, font, max)
		local t = Instance.new("TextLabel")
		t.Name = name
		t.BackgroundTransparency = 1
		t.Position = UDim2.fromOffset(49, y)
		t.Size = UDim2.new(1, -55, 0, height)
		t.Font = font
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.TextColor3 = color
		t.Text = text
		t.TextScaled = true
		local limits = Instance.new("UITextSizeConstraint", t)
		limits.MinTextSize = 8
		limits.MaxTextSize = max
		t.Parent = parent
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "RocketEggHUD"
	gui.ResetOnSpawn = false
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local bar = box(gui, "Bar", UDim2.new(0.5, 0, 0, 10), UDim2.new(0.94, 0, 0, 60), ink, 18)
	bar.AnchorPoint = Vector2.new(0.5, 0)
	Instance.new("UISizeConstraint", bar).MaxSize = Vector2.new(508, 60)
	local outline = Instance.new("UIStroke", bar)
	outline.Color = Color3.fromRGB(81, 112, 144)
	outline.Thickness = 1.5
	local wash = Instance.new("UIGradient", bar)
	wash.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(171, 196, 231))
	wash.Rotation = 80

	local function field(name, caption, x, w, color)
		local cell = box(bar, name, UDim2.fromScale(x, 0), UDim2.fromScale(w, 1))
		if x > 0 then
			box(cell, "Rule", UDim2.fromOffset(0, 13), UDim2.fromOffset(1, 34), Color3.fromRGB(53, 73, 99))
		end
		label(cell, "Caption", caption, 8, 15, color, Enum.Font.GothamBold, 11)
		label(cell, "Value", "—", 23, 28, cream, Enum.Font.GothamBold, 21)
		return box(cell, "Icon", UDim2.fromOffset(12, 16), UDim2.fromOffset(28, 28))
	end

	local function mark(icon, name, x, y, w, h, color, radius, angle)
		local part = box(icon, name, UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), color, radius)
		part.Rotation = angle or 0
	end

	local coin = field("Cash", "CASH", 0, 0.34, gold)
	mark(coin, "Edge", 1, 3, 26, 26, Color3.fromRGB(192, 100, 34), 13)
	mark(coin, "Coin", 1, 0, 26, 26, gold, 13)
	mark(coin, "Stamp", 8, 7, 12, 12, Color3.fromRGB(224, 132, 26), 2, 45)
	mark(coin, "Glint", 11, 10, 6, 6, cream, 1, 45)

	local flag = field("Plot", "PLOT", 0.34, 0.27, mint)
	mark(flag, "Foot", 2, 23, 19, 4, mint, 2)
	mark(flag, "Mast", 7, 1, 3, 24, cream, 2)
	mark(flag, "Flag", 9, 2, 16, 11, mint, 3)

	local ship = field("Rocket", "EQUIPPED ROCKET", 0.61, 0.39, peach)
	ship.Rotation = 35
	mark(ship, "Fins", 2, 14, 24, 11, peach, 5)
	mark(ship, "Flame", 11, 20, 6, 10, gold, 3)
	mark(ship, "Hull", 6, -1, 16, 24, cream, 8)
	mark(ship, "Port", 10, 5, 8, 8, ink, 4)
	mark(ship, "Glass", 11, 6, 5, 5, mint, 3)
	return gui
end

-- Stage everything off-tree. Only the six new roots are ever parented to the place.
local sharedRoot = group(nil, "RocketEgg", "Folder")
local shared = group(sharedRoot, "Shared", "Folder")
group(sharedRoot, "Remotes", "Folder")
local serverRoot = group(nil, "RocketEgg", "Folder")
local services = group(serverRoot, "Services", "Folder")
local clientRoot = group(nil, "RocketEgg", "Folder")
local storageRoot = group(nil, "RocketEgg", "Folder")
local templates = group(storageRoot, "Templates", "Folder")
local ships = group(templates, "Rockets", "Folder")
local world = group(nil, "RocketEgg", "Folder")
group(world, "Plots", "Folder")
local function source(parent, class, name, text)
	local item = Instance.new(class)
	item.Name = name
	item.Source = text
	item.Parent = parent
end

source(shared, "ModuleScript", "Config", [===[
-- Shared display metadata and defaults. Only the server initializes profiles.
return table.freeze({
	StarterCash = 250,
	StarterRocket = "Pipwing",
	Rockets = table.freeze({
		Pipwing = table.freeze({ DisplayName = "Pipwing", Template = "Pipwing" }),
	}),
})
]===])
source(services, "ModuleScript", "ProfileService", [===[
-- Session memory only. Replace the backing store here in Stage 3.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.RocketEgg.Shared.Config)

local profiles = {}
local ProfileService = {}

function ProfileService.Open(player: Player)
	if profiles[player] then
		return profiles[player]
	end

	local rocket = Config.StarterRocket
	assert(Config.Rockets[rocket], "Invalid starter rocket")
	local cash = Config.StarterCash
	assert(cash >= 0 and cash < math.huge and cash % 1 == 0, "Invalid starter Cash")

	local profile = table.freeze({
		Cash = cash,
		EquippedRocket = rocket,
		OwnedRockets = table.freeze({ [rocket] = true }),
	})
	profiles[player] = profile
	-- These are output mirrors for the HUD, never inputs to gameplay.
	player:SetAttribute("RECash", profile.Cash)
	player:SetAttribute("RERocketId", profile.EquippedRocket)
	return profile
end

function ProfileService.Get(player: Player)
	return profiles[player]
end

function ProfileService.Close(player: Player)
	profiles[player] = nil
	player:SetAttribute("RECash", nil)
	player:SetAttribute("RERocketId", nil)
end

return ProfileService
]===])
source(services, "ModuleScript", "PlotService", [===[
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
]===])
source(serverRoot, "Script", "Bootstrap", [===[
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
]===])
source(clientRoot, "LocalScript", "Hud", [===[
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local config = require(ReplicatedStorage:WaitForChild("RocketEgg"):WaitForChild("Shared"):WaitForChild("Config"))
local gui = player:WaitForChild("PlayerGui"):WaitForChild("RocketEggHUD")
local bar = gui:WaitForChild("Bar")
local cash = bar:WaitForChild("Cash")
local plot = bar:WaitForChild("Plot")
local rocket = bar:WaitForChild("Rocket")

local function formatCash(amount: number)
	local digits = tostring(amount):reverse():gsub("(%d%d%d)", "%1,")
	return "$" .. digits:reverse():gsub("^,", "")
end

local function refresh()
	local amount = player:GetAttribute("RECash")
	local number = player:GetAttribute("REPlot")
	local definition = config.Rockets[player:GetAttribute("RERocketId")]
	cash.Value.Text = if amount then formatCash(amount) else "—"
	plot.Value.Text = if number then string.format("#%02d", number) else "—"
	rocket.Value.Text = if definition then definition.DisplayName else "—"
end

local function resize()
	local compact = bar.AbsoluteSize.X < 400
	for _, field in ipairs({ cash, plot, rocket }) do
		field.Icon.Visible = not compact
		local margin = if compact then 10 else 49
		for _, text in ipairs({ field.Caption, field.Value }) do
			text.Position = UDim2.fromOffset(margin, text.Position.Y.Offset)
			text.Size = UDim2.new(1, -margin - 6, 0, text.Size.Y.Offset)
		end
	end
end

for _, key in ipairs({ "RECash", "REPlot", "RERocketId" }) do
	player:GetAttributeChangedSignal(key):Connect(refresh)
end
bar:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
resize()
refresh()
]===])

plotTemplate(templates)
rocketTemplate(ships)
buildHub(world, origin)
local gui = makeHUD()
local additions = {
	{ sharedRoot, replicated },
	{ storageRoot, storage },
	{ world, workspace },
	{ gui, starterGui },
	{ clientRoot, client },
	{ serverRoot, server },
}
for _, pair in ipairs(additions) do
	assert(not pair[2]:FindFirstChild(pair[1].Name), "Conflict: " .. pair[2]:GetFullName() .. "." .. pair[1].Name)
end
local ok, err = pcall(function()
	for _, pair in ipairs(additions) do
		pair[1].Parent = pair[2]
	end
end)
if not ok then
	for _, pair in ipairs(additions) do
		pair[1]:Destroy()
	end
	error(err)
end
print("Rocket Egg Stage 1 installed. Press Play to generate the six plots and assign a rocket. Save a local copy after testing.")
