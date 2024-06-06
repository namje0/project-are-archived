--!strict

-- services
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- constants
local SHARED = ReplicatedStorage.Shared
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local TYPES = require("@shared/types")
local PLAYER = Players.LocalPlayer
local ASSETS = SHARED:WaitForChild("Assets")
local ITEMS_ASSETS = ASSETS.Items
local ITEM_CONFIGS = SHARED.ItemConfigs

--variables
local input_queue = ECR.queue()
local item_queue = ECR.queue()

local function handle_item(item)
	--[[local config = require(item:WaitForChild("Config"))

	if ITEM_MODULES:FindFirstChild(config.Type) then
		local module = require(ITEM_MODULES[config.Type])
		local itemModule = module:Create(item)

		itemModules[item] = itemModule
		itemModule:Connect()
	end]]
end

return function(world: ECR.Registry)
	return function() end
end :: TYPES.StatefulSystem
