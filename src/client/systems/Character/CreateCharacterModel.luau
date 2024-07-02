--!strict
-- services
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- constants

local PLAYER = Players.LocalPlayer
local SHARED = ReplicatedStorage.Shared
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local TYPES = require("@shared/types")
local ASSETS = SHARED:WaitForChild("Assets")
local PLAYER_MODELS = ASSETS.PlayerModels

local function set_up_character(model: Instance)
	for _, v in ipairs(model:GetChildren()) do
		if v:IsA("BasePart") then
			v.CollisionGroup = "PlayerCharacters"
			v.CanCollide = false
			v.Massless = true
		end
	end
end

return function(world: ECR.Registry)
	local create_char_queue = ECR.queue(world:on_add(CTS.Model))

	return function()
		for entity_id: number, model: Model in create_char_queue:iter() do
			local owner = world:try_get(entity_id, CTS.Owner)
			local isOwner: boolean = owner == PLAYER

			if isOwner then
				continue
			end
			local model_type = world:try_get(entity_id, CTS.ModelType)
			local player_model_folder = PLAYER_MODELS:FindFirstChild(model_type)
			local character_model = player_model_folder.Model.Character:Clone()
			local root_part = model.PrimaryPart

			if not root_part then
				return
			end

			set_up_character(character_model)

			local root_motor = Instance.new("Motor6D")
			root_motor.Name = "Root"
			root_motor.Part0 = root_part
			root_motor.Part1 = character_model.LowerTorso
			root_motor.C0 = CFrame.new(0, -1.3, 0)
			root_motor.Parent = character_model.LowerTorso

			for _, v in character_model:GetChildren() do
				v.Massless = true
				v.Parent = model
			end

			Debris:AddItem(character_model)
		end
	end
end :: TYPES.StatefulSystem
