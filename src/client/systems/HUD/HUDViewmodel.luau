--!strict
-- services
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

-- constants
local SHARED = ReplicatedStorage.Shared
local CAMERA = workspace.CurrentCamera
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local TYPES = require("@shared/types")
local ASSETS = SHARED:WaitForChild("Assets")
local PLAYER_ASSETS = ASSETS.Player
local HUD_VIEWMODEL = PLAYER_ASSETS.HUDViewmodel.HUDViewmodel
local PLAYER_MODELS = ASSETS.PlayerModels

local PLAYER = Players.LocalPlayer

--variables
local current_viewmodel: Model?

local camera_entity: ECR.entity

local viewmodel_queue = ECR.queue()

-- functions
local function create_pda_viewmodel(vm: Model, world: ECR.Registry)
	if current_viewmodel then
		warn("Attempted to create HUD viewmodel without deleting existing one.")
		return
	end

	--TODO: fix strict typing here
	local viewmodel = vm:Clone()
	for _, v in viewmodel:GetChildren() do
		if v:IsA("BasePart") then
			v.CanCollide = false
			CollectionService:AddTag(v, "CameraIgnore")
		end
	end
	viewmodel.Parent = CAMERA

	current_viewmodel = viewmodel :: Model
	world:set(camera_entity, CTS.HUDViewmodel, viewmodel)
end

--currently unused
local function _destroy_viewmodel(world: ECR.Registry)
	if not current_viewmodel then
		warn("Attempted to destroy HUD viewmodel when there isnt one.")
		return
	end

	current_viewmodel:Destroy()
	current_viewmodel = nil

	world:remove(camera_entity, CTS.HUDViewmodel)
	print("destroyed viewmodel")
end

local function add_viewmodel(vm_type: string, world: ECR.Registry)
	if current_viewmodel then
		warn("HUD VM alreadyh exists what")
		return
	end
	create_pda_viewmodel(HUD_VIEWMODEL, world)

	print("created viewmodel for " .. vm_type)
end

return function(world: ECR.Registry)
	--initial on_add for the camera entity. we'll also set the VM to the 'default' item here
	world:on_add(CTS.Camera):connect(function(entity: ECR.entity)
		camera_entity = entity
	end)

	world:on_add(CTS.Active):connect(function()
		viewmodel_queue:add("HUD")
	end)
	return function(dt: number)
		for model in viewmodel_queue:iter() do
			add_viewmodel(model, world)
		end

		if not current_viewmodel then
			--warn("no viewmodel")
			return
		end
		local vm = current_viewmodel :: Model
		local root_part = vm.PrimaryPart :: BasePart

		root_part.CFrame = CAMERA.CFrame
	end
end :: TYPES.StatefulSystem
