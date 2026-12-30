-- Local logic harness only. These stubs are NOT Roblox or a rendering test.
local function signal()
	local object = {}
	function object:Connect(callback)
		self.callback = callback
		return { Disconnect = function() self.callback = nil end }
	end
	return object
end

local function attributes(t)
	local data = {}
	function t:SetAttribute(key, value)
		data[key] = value
	end
	function t:GetAttribute(key)
		return data[key]
	end
	return t
end

local Players = { PlayerAdded = signal(), PlayerRemoving = signal(), GetPlayers = function() return {} end }
local CFrame = {
	new = function(x, y, z) return string.format("%d/%d/%d", x, y, z) end,
	Angles = function() return 1 end,
}
local frame = {}
function frame.__mul(_, target)
	return setmetatable({ point = target }, {
		__mul = function(t) return t.point end,
	})
end
local world = { Hub = { GetPivot = function() return setmetatable({}, frame) end },
	Plots = { GetChildren = function() return {} end } }
local workspace = { RocketEgg = world }
local created = {}
local templates = { Plot = {}, Rockets = { Pipwing = {} } }
function templates.Plot:Clone()
	local t = attributes({
		Sign = { Banner = { Number = {}, Owner = {} } },
		Arrival = {}, Display = {},
	})
	function t:PivotTo(point)
		self.Display.position = point
		self.Arrival.CFrame = point
	end
	function t.Display:GetPivot() return self.position end
	function t.Display:ClearAllChildren() self.ship = nil end
	table.insert(created, t)
	return t
end
function templates.Rockets.Pipwing:Clone()
	return setmetatable({
		PivotTo = function(t, target) t.target = target end,
	}, { __newindex = function(t, key, value)
		if key == "Parent" then
			assert(not value.ship and t.target == value.position)
			value.ship = t
		else
			rawset(t, key, value)
		end
	end })
end

local config = (function()
-- INSERT Config
end)()
local services = {
	Players = Players,
	ServerStorage = { RocketEgg = { Templates = templates } },
	ReplicatedStorage = { RocketEgg = { Shared = { Config = config } } },
}
local game = { GetService = function(_, name) return services[name] end }
local script = { Parent = {} }
local function require(module) return assert(module) end
local profiles = (function()
-- INSERT ProfileService
end)()
script.Parent.ProfileService = profiles
local plots = (function()
-- INSERT PlotService
end)()
script.Parent.Services = { PlotService = plots, ProfileService = profiles }
do
-- INSERT Bootstrap.server
end
assert(#created == 6)
local function join(n)
	local p = attributes({ Parent = Players, UserId = n, Name = "Tester" .. n, CharacterAdded = signal() })
	Players.PlayerAdded.callback(p)
	Players.PlayerAdded.callback(p)
	local plot = plots.Get(p)
	assert(plot and plots.Owns(p, plot) and plots.Assign(p) == plot)
	assert(plot.Display.ship and plot:GetAttribute("OwnerUserId") == n)
	assert(plot.Sign.Banner.Owner.Text == "@" .. p.Name)
	assert(p:GetAttribute("RECash") == 250 and p:GetAttribute("RERocketId") == "Pipwing")
	assert(p:GetAttribute("REPlot") == plot:GetAttribute("PlotNumber"))
	assert(table.isfrozen(profiles.Get(p)) and table.isfrozen(profiles.Get(p).OwnedRockets))
	local ship = plot.Display.ship
	for _ = 1, 2 do
		p.Character = {
			WaitForChild = function() return true end,
			PivotTo = function(t, cf) t.position = cf end,
		}
		p.CharacterAdded.callback(p.Character)
		assert(p.Character.position == plot.Arrival.CFrame and plot.Display.ship == ship)
	end
	return p
end
local active, positions = {}, {}
for id = 1, 13 do
	active[id] = join(id)
	local plot = plots.Get(active[id])
	assert(not positions[plot.Arrival.CFrame])
	positions[plot.Arrival.CFrame] = true
end
assert(#created == 14)
for _, p in ipairs(active) do
	for _, plot in ipairs(created) do
		assert(plots.Owns(p, plot) == (plots.Get(p) == plot))
	end
end
local first = active[1]
local other = plots.Get(active[2])
first:SetAttribute("REPlot", 2)
first:SetAttribute("RECash", 9999)
other:SetAttribute("OwnerUserId", first.UserId)
assert(not plots.Owns(first, other) and plots.Owns(active[2], other))
assert(profiles.Get(first).Cash == 250)
local original = plots.Get(first)
local oldShip = original.Display.ship
Players.PlayerRemoving.callback(first)
assert(not plots.Get(first) and not profiles.Get(first) and not original.Display.ship)
assert(not first.CharacterAdded.callback and not original:GetAttribute("OwnerUserId"))
local replacement = join(20)
assert(plots.Get(replacement) == original and original.Display.ship ~= oldShip)
plots.Release(first)
assert(plots.Owns(replacement, original))
assert(plots.Owns(active[2], other))
print("PASS: 13 simultaneous mock players, 182 ownership checks, respawns, attribute isolation, cleanup and reuse.")

-- Test the real HUD script with a minimal mock UI. No screen rendering.
local function waitForChild(self, key) return assert(self[key], key) end
local function field()
	local function label()
		return { Position = { Y = { Offset = 8 } }, Size = { Y = { Offset = 16 } } }
	end
	return { Icon = {}, Caption = label(), Value = label() }
end
local resized = signal()
local bar = {
	AbsoluteSize = { X = 508 }, Cash = field(), Plot = field(), Rocket = field(),
	WaitForChild = waitForChild, GetPropertyChangedSignal = function() return resized end,
}
local UDim2 = {
	fromOffset = function(_, y) return { Y = { Offset = y } } end,
	new = function(_, _, _, y) return { Y = { Offset = y } } end,
}
local rs = services.ReplicatedStorage
rs.WaitForChild = waitForChild
rs.RocketEgg.WaitForChild = waitForChild
rs.RocketEgg.Shared.WaitForChild = waitForChild
local changed = {}
Players.LocalPlayer = replacement
replacement.WaitForChild = waitForChild
replacement.PlayerGui = { WaitForChild = waitForChild, RocketEggHUD = { WaitForChild = waitForChild, Bar = bar } }
function replacement:GetAttributeChangedSignal(key)
	changed[key] = signal()
	return changed[key]
end
do
-- INSERT Hud.client
end
assert(bar.Cash.Value.Text == "$250" and bar.Plot.Value.Text == "#01" and bar.Rocket.Value.Text == "Pipwing")
assert(bar.Rocket.Icon.Visible)
bar.AbsoluteSize.X = 305
resized.callback()
assert(not bar.Rocket.Icon.Visible and not bar.Cash.Icon.Visible and not bar.Plot.Icon.Visible)
replacement:SetAttribute("RECash", 1250000)
changed.RECash.callback()
assert(bar.Cash.Value.Text == "$1,250,000")
replacement:SetAttribute("RERocketId", nil)
changed.RERocketId.callback()
assert(bar.Rocket.Value.Text == "—")
print("PASS: mock HUD values, formatting, changes, missing data and compact layout switch.")
