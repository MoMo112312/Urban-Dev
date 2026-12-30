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
