--17371965261
--# selene: allow(incorrect_standard_library_use)
local fs = require("@lune/fs")
local remodel = require("./remodel")

local GAME = remodel.readPlaceAsset("17371965261")
local ASSETS = GAME.ReplicatedStorage.assets
local MAPS = ASSETS.maps
local PLAYER = ASSETS.player
local PLAYER_MODELS = ASSETS.player_models
local ENEMIES = ASSETS.enemies

--import player assets
--default vm
remodel.writeModelFile("assets/player/default-viewmodel/Viewmodel.rbxmx", PLAYER.default_viewmodel.Viewmodel)
--hud vm
remodel.writeModelFile("assets/player/hud-viewmodel/HUDViewmodel.rbxmx", PLAYER.hud_viewmodel.HUDViewmodel)
--rootpart
remodel.writeModelFile("assets/player/rootpart/RootPart.rbxmx", PLAYER.root_part.RootPart)

--[[for _, asset in ipairs(PLAYER:GetChildren()) do
	--remodel.writeModelFile("assets/player/" .. asset.Name .. ".rbxmx", asset)
end]]

--import maps
for _, model in ipairs(MAPS:GetChildren()) do
	remodel.writeModelFile("assets/maps/" .. model.Name .. ".rbxmx", model)
end

--import player models
for _, char in ipairs(PLAYER_MODELS:GetChildren()) do
	local model = char:FindFirstChild("Model")
	if not model then
		warn("NO MODEL FOUND FOR " .. char.Name)
		return
	end
	local character = char:FindFirstChild("Model").Character
	local root_part = char:FindFirstChild("Model").RootPart
	fs.writeDir("assets/player-models/" .. char.Name .. "/Model")
	remodel.writeModelFile("assets/player-models/" .. char.Name .. "/Model/Character.rbxmx", character)
	remodel.writeModelFile("assets/player-models/" .. char.Name .. "/Model/RootPart.rbxmx", root_part)
end

print("importing assets finished")
--lune run lune/importAssets
