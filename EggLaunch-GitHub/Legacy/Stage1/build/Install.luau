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

-- EMBED_SOURCES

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
