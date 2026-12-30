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
