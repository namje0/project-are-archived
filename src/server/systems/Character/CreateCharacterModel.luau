--!strict
-- services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

-- constants
local SHARED = ReplicatedStorage.Shared
local PACKAGES = SHARED.Packages
local ECR = require(PACKAGES.ecr)
local CTS = require(SHARED.CTS)
local ASSETS = SHARED:WaitForChild("Assets")
local CHARACTERS = ASSETS.Characters
local TYPES = require(SHARED.Types)
local GAME_STORAGE = SHARED.GameStorage
local GAME_CHAR_STORAGE = GAME_STORAGE:WaitForChild("CharacterStorage")

local function set_up_character(model: Instance)
	local root_part = model.PrimaryPart

	local controller_manager = Instance.new("ControllerManager")
	controller_manager.Name = "ControllerManager"
	controller_manager.Parent = model
	controller_manager.RootPart = root_part
	controller_manager.BaseMoveSpeed = 16
	controller_manager.BaseTurnSpeed = 8
	controller_manager.FacingDirection = Vector3.new(0, 0, 1)
	controller_manager.MovingDirection = Vector3.new(0, 0, 0)
	controller_manager.BaseMoveSpeed = 25
	controller_manager.BaseTurnSpeed = 10

	--TODO: add more here later
	local ground_controller = Instance.new("GroundController")
	ground_controller.Name = "GroundController"
	ground_controller.Parent = controller_manager
	ground_controller.BalanceRigidityEnabled = true
	ground_controller.GroundOffset = 1
	ground_controller.AccelerationTime = 0
	ground_controller.DecelerationTime = 0

	local ground_sensor = Instance.new("ControllerPartSensor")
	ground_sensor.Name = "GroundSensor"
	ground_sensor.Parent = root_part
	ground_sensor.SearchDistance = 2
	ground_sensor.SensorMode = Enum.SensorMode.Floor

	controller_manager.ActiveController = ground_controller
	controller_manager.GroundSensor = ground_sensor
	CollectionService:AddTag(model, "Character")
end

return function(world: ECR.Registry)
	for id, _ in world:view(CTS.Character):exclude(CTS.Model) do
		local owner = world:try_get(id, CTS.Owner)
		local char_storage = GAME_CHAR_STORAGE:FindFirstChild(owner.UserId .. "_storage")

		if char_storage then
			local int_name = world:try_get(id, CTS.IntName)
			local character_folder = CHARACTERS:FindFirstChild(int_name)
			local model = Instance.new("Model")
			local root_part = character_folder.Model.RootPart:Clone()
			root_part.Parent = model
			model.Name = int_name
			model.PrimaryPart = root_part

			set_up_character(model)

			model.Parent = char_storage
			world:set(id, CTS.Model, model)
			model:SetAttribute("id", id)

			print("Create " .. int_name .. " character root model for " .. owner.Name)
		end
	end
end :: TYPES.System
