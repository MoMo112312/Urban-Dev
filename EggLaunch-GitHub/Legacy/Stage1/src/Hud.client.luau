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
