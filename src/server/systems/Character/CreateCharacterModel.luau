--!strict
-- services
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- constants
local SHARED = ReplicatedStorage.Shared
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local ASSETS = SHARED:WaitForChild("Assets")
local PLAYER_ASSETS = ASSETS.Player
local ROOT_PART = PLAYER_ASSETS.RootPart.RootPart
local TYPES = require("@shared/types")
local GAME_STORAGE = SHARED.GameStorage
local GAME_CHAR_STORAGE = GAME_STORAGE:WaitForChild("CharacterStorage")

local function set_up_character(model: Model)
	local root_part = model.PrimaryPart :: BasePart
	root_part.Transparency = 1
	CollectionService:AddTag(root_part, "CameraIgnore")
	root_part.CollisionGroup = "Players"

	local crouch_box = root_part:FindFirstChild("CrouchBox") :: BasePart
	if crouch_box then
		CollectionService:AddTag(crouch_box, "CameraIgnore")
		crouch_box.Massless = true
		crouch_box.Transparency = 1
		crouch_box.CanCollide = false
	end
	local controller_manager = Instance.new("ControllerManager")
	controller_manager.Name = "ControllerManager"
	controller_manager.Parent = model
	controller_manager.RootPart = root_part
	controller_manager.FacingDirection = Vector3.new(0, 0, 1)
	controller_manager.MovingDirection = Vector3.new(0, 0, 0)
	controller_manager.BaseMoveSpeed = 12
	controller_manager.BaseTurnSpeed = math.huge

	--TODO: add more here later
	local ground_controller = Instance.new("GroundController")
	ground_controller.Name = "GroundController"
	ground_controller.Parent = controller_manager
	ground_controller.BalanceRigidityEnabled = true
	ground_controller.GroundOffset = 1
	ground_controller.AccelerationTime = 0
	ground_controller.DecelerationTime = 0
	ground_controller.Friction = 10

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
		local owner = world:try_get(id, CTS.Owner) :: Player
		local model = Instance.new("Model")
		local root_part = ROOT_PART:Clone()

		root_part.Parent = model
		model.Name = owner.Name
		model.PrimaryPart = root_part

		set_up_character(model)

		model.Parent = GAME_CHAR_STORAGE
		world:set(id, CTS.Model, model)
		model:SetAttribute("id", id)

		print("Create character root model for " .. owner.Name)
	end
end :: TYPES.System
