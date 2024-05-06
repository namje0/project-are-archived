--17371965261
--# selene: allow(incorrect_standard_library_use)
local fs = require("@lune/fs")
local remodel = require("./remodel")

local GAME = remodel.readPlaceAsset("17371965261")
local ASSETS = GAME.ServerStorage.assets
local MAPS = ASSETS.maps
local PLAYER_MODELS = ASSETS.player_models
local ENEMIES = ASSETS.enemies

--import maps
for _, model in ipairs(MAPS:GetChildren()) do
	remodel.writeModelFile("assets/maps/" .. model.Name .. ".rbxmx", model)
end

--import character models (effects later)
for _, char in ipairs(PLAYER_MODELS:GetChildren()) do
	local model = char:FindFirstChild("Model")
	if not model then
		warn("NO MODEL FOUND FOR " .. char.Name)
		return
	end
	local character = char:FindFirstChild("Model").Character
	local root_part = char:FindFirstChild("Model").RootPart
	fs.writeDir("assets/characters/" .. char.Name .. "/Model")
	remodel.writeModelFile("assets/characters/" .. char.Name .. "/Model/Character.rbxmx", character)
	remodel.writeModelFile("assets/characters/" .. char.Name .. "/Model/RootPart.rbxmx", root_part)
end

print("importing assets finished")
--lune run Remodel/importFromWarehouse
