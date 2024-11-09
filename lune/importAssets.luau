--17371965261
--# selene: allow(incorrect_standard_library_use)
local fs = require("@lune/fs")
local remodel = require("./remodel")

local GAME = remodel.readPlaceAsset("17371965261")
local ASSETS = GAME.ReplicatedStorage.assets
local MAPS = ASSETS.maps
local PLAYER = ASSETS.player
local PLAYER_MODELS = ASSETS.player_models
local ITEMS = ASSETS.items
local HUD = ASSETS.hud_assets
local ENEMIES = ASSETS.enemies

--import player assets
--pda vm
remodel.writeModelFile("assets/player/PDAViewmodel/PDAViewmodel.rbxmx", PLAYER.pda_viewmodel.Viewmodel)
--hud vm
remodel.writeModelFile("assets/player/HUDViewmodel/HUDViewmodel.rbxmx", PLAYER.hud_viewmodel.Viewmodel)
--rootpart
remodel.writeModelFile("assets/player/RootPart/RootPart.rbxmx", PLAYER.root_part.RootPart)

--import hud/pda assets
remodel.writeModelFile("assets/ui/pda/screen/Screen.rbxmx", HUD.pda.screen.Screen)
for _, channel in ipairs(HUD.pda.channels:GetChildren()) do
	remodel.writeModelFile("assets/ui/pda/channels/" .. channel.Name .. ".rbxmx", channel)
end
for _, hud_asset in ipairs(HUD.hud:GetChildren()) do
	local asset = hud_asset.gui
	remodel.writeModelFile("assets/ui/hud/" .. hud_asset.Name .. "/gui.rbxmx", asset)
end

--import maps
for _, model in ipairs(MAPS:GetChildren()) do
	remodel.writeModelFile("assets/maps/" .. model.Name .. ".rbxmx", model)
end

--import items
for _, item_category in ipairs(ITEMS:GetChildren()) do
	--the 'default' isnt a category, this is the 'item' for when the player has holstered any items.
	if item_category.Name == "Default" then
		local item = item_category
		fs.writeDir("assets/items/Default")
		fs.writeDir("assets/items/Default/Viewmodel")
		local viewmodel = item.Viewmodel.Viewmodel
		remodel.writeModelFile("assets/items/default/Viewmodel/Viewmodel.rbxmx", viewmodel)
	else
		local category = item_category.Name
		fs.writeDir("assets/items/" .. category)
		for _, item in ipairs(item_category:GetChildren()) do
			local directory = "assets/items/" .. category .. "/" .. item.Name
			fs.writeDir(directory)

			local viewmodel = item:FindFirstChild("Viewmodel").Viewmodel
			local equipped_model = item:FindFirstChild("EquippedModel").EquippedModel
			local world_model = item:FindFirstChild("Worldmodel").Worldmodel
			if viewmodel then
				fs.writeDir(directory .. "/Viewmodel")
				remodel.writeModelFile(directory .. "/Viewmodel/Viewmodel.rbxmx", viewmodel)
			end
			if equipped_model then
				fs.writeDir(directory .. "/EquippedModel")
				remodel.writeModelFile(directory .. "/EquippedModel/EquippedModel.rbxmx", equipped_model)
			end
			if world_model then
				fs.writeDir(directory .. "/Worldmodel")
				remodel.writeModelFile(directory .. "/Worldmodel/Worldmodel.rbxmx", world_model)
			end
		end
	end
end

--import player models
for _, char in ipairs(PLAYER_MODELS:GetChildren()) do
	local arms = char:FindFirstChild("Arms")
	if not arms then
		warn("NO ARMS FOUND FOR " .. char.Name)
	end
	local texture = arms.texture
	fs.writeDir("assets/player-models/" .. char.Name .. "/Arms")
	remodel.writeModelFile("assets/player-models/" .. char.Name .. "/Arms/texture.rbxmx", texture)
	local model = char:FindFirstChild("Model")
	if not model then
		warn("NO MODEL FOUND FOR " .. char.Name)
		return
	end
	local character = model.Character
	fs.writeDir("assets/player-models/" .. char.Name .. "/Model")
	remodel.writeModelFile("assets/player-models/" .. char.Name .. "/Model/Character.rbxmx", character)
end

print("importing assets finished")
--lune run lune/importAssets
