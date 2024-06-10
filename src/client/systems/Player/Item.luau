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
--local ITEM_CONFIGS = ASSETS.ItemConfigs

--variables
local input_queue = ECR.queue()
local item_queue = ECR.queue()

local cached_configs = {}

--TODO: change later
local max_slots: number = 0

local function handle_item(world: ECR.Registry, item: ECR.entity)
	--[[local config = require(item:WaitForChild("Config"))

	if ITEM_MODULES:FindFirstChild(config.Type) then
		local module = require(ITEM_MODULES[config.Type])
		local itemModule = module:Create(item)

		itemModules[item] = itemModule
		itemModule:Connect()
	end]]
end

return function(world: ECR.Registry)
	world:on_add(CTS.MaxInventory):connect(function(_, num)
		max_slots = num
	end)

	world:on_add(CTS.ItemOwner):connect(function(entity: ECR.entity, player: Player)
		--set up the item when the player equips it
	end)

	world:on_remove(CTS.ItemOwner):connect(function(entity: ECR.entity)
		--disconnect the item when the player drops it
	end)

	world:on_add(CTS.PlayerInput):connect(function(_, input: string)
		input_queue:add(input)
	end)
	world:on_change(CTS.PlayerInput):connect(function(_, input: string)
		input_queue:add(input)
	end)

	return function()
		for key in input_queue:iter() do
			local release = string.find(key, "-") and true or false
			if key:match("use_item") then
				print("use item - LMB")
			elseif key:match("use_item2") then
				print("use item - RMB")
			end
		end
	end
end :: TYPES.StatefulSystem
