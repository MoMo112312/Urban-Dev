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
