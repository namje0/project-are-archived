--!strict

-- services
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
--local input_queue = ECR.queue()

return function(world: ECR.Registry)
	return function() end
end :: TYPES.StatefulSystem
