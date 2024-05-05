--!strict
-- services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")

-- constants
local SHARED = ReplicatedStorage.Shared
local PACKAGES = SHARED.Packages
local ECR = require(PACKAGES.ecr)
local CTS = require(SHARED.CTS)
local ASSETS = SHARED:WaitForChild("Assets")
local CHARACTERS = ASSETS.Characters
local TYPES = require(SHARED.Types)

local function set_up_character(model: Instance)
	for _, v in ipairs(model:GetChildren()) do
		if v:IsA("BasePart") then
			v.CollisionGroup = "PlayerCharacters"
			v.Massless = true
		end
	end
end

return function(world: ECR.Registry)
	local create_char_queue = ECR.queue(world:on_add(CTS.Model))

	return function()
		for entity_id, model in create_char_queue:iter() do
			--cts.intname may not be available around this time (even though it should be?)
			local int_name = world:try_get(entity_id, CTS.IntName)
			local character_folder = CHARACTERS:FindFirstChild(int_name)
			local character_model = character_folder.Model.Character:Clone()
			local root_part = model.PrimaryPart

			set_up_character(character_model)

			local root_offset = character_model.LowerTorso:FindFirstChild("RootOffset")
			local root_motor = Instance.new("Motor6D")
			root_motor.Name = "Root"
			root_motor.Part0 = root_part
			root_motor.Part1 = character_model.LowerTorso
			root_motor.C0 = root_offset and CFrame.new(root_offset.Position * -1) or CFrame.new(0, 0, 0)
			root_motor.Parent = character_model.LowerTorso

			for _, v in character_model:GetChildren() do
				v.Parent = model
			end

			local objects = model:FindFirstChild("Objects")
			if objects then
				for _, v in objects:GetChildren() do
					v.CollisionGroup = "PlayerCharacters"
					v.Massless = true

					v.Position = root_part.Position
					local object_motor = Instance.new("Motor6D")
					object_motor.Name = "Object"
					object_motor.Part0 = root_part
					object_motor.Part1 = v
					object_motor.C0 = CFrame.new()
					object_motor.Parent = v
				end
			end

			Debris:AddItem(character_model)
		end
	end
end :: TYPES.StatefulSystem
