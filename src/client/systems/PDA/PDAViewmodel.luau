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
local PDA_VIEWMODEL = PLAYER_ASSETS.PDAViewmodel.PDAViewmodel

local PLAYER = Players.LocalPlayer

--variables
local current_viewmodel: Model?
local current_item_type: string

local sway_multipler: number = 0.8
local last_cf: CFrame = CAMERA.CFrame
local sway: CFrame = CFrame.new()
local vm_lerp: number = 0

local sin_value: number = 0

local camera_entity: ECR.entity

local viewmodel_queue = ECR.queue()

-- functions
local function create_pda_viewmodel(vm: Model, world: ECR.Registry)
	if current_viewmodel then
		warn("Attempted to create PDA viewmodel without deleting existing one.")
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

	local player_id = PLAYER:GetAttribute("id")
	local character = world:try_get(player_id, CTS.PlayerCharacter) :: number
	if not character then
		repeat
			task.wait()
		until world:try_get(player_id, CTS.PlayerCharacter) ~= nil
		character = world:try_get(player_id, CTS.PlayerCharacter) :: number
	end

	world:set(camera_entity, CTS.PDAViewmodel, viewmodel)
end

--currently unused
local function _destroy_viewmodel(world: ECR.Registry)
	if not current_viewmodel then
		warn("Attempted to destroy PDA viewmodel when there isnt one.")
		return
	end

	current_viewmodel:Destroy()
	current_viewmodel = nil

	world:remove(camera_entity, CTS.PDAViewmodel)
	print("destroyed viewmodel")
end

local function add_viewmodel(vm_type: string, world: ECR.Registry)
	if current_viewmodel then
		warn("PDA VM alreadyh exists what")
		return
	end
	create_pda_viewmodel(PDA_VIEWMODEL, world)

	print("created viewmodel for " .. vm_type)
end

local function calc_sine(speed: number, dtr: number) --//for idle sway
	sin_value += speed * dtr
	if sin_value > (math.pi * 2) then
		sin_value = 0
	end
	local sine_y = 0.01 * math.sin(2 * sin_value)
	local sine_z = 0.01 * math.sin(sin_value)
	local sine_cframe = CFrame.new(sine_z, sine_y, 0)
	return sine_cframe
end

return function(world: ECR.Registry)
	--initial on_add for the camera entity. we'll also set the VM to the 'default' item here
	world:on_add(CTS.Camera):connect(function(entity: ECR.entity)
		camera_entity = entity
	end)

	world:on_add(CTS.Active):connect(function()
		viewmodel_queue:add("PDA")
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
		--local cam_bone = root_part.root.camera

		local delta_ratio = 60 / (1 / dt)
		local x, y = CAMERA.CFrame:toObjectSpace(last_cf):ToOrientation()
		--vm sway

		sway = sway:Lerp(CFrame.Angles(math.sin(x) * sway_multipler, math.sin(y) * sway_multipler, 0), 0.1)
		vm_lerp -= 0.1 / 5 * delta_ratio
		if vm_lerp < 0 then
			vm_lerp = 0
		end
		local sine = calc_sine(0.04, delta_ratio / 2)

		local pitch = math.asin(CAMERA.CFrame.lookVector.y)
		--local final_pitch = (pitch > 60) and 60 or pitch
		--print(final_pitch)

		root_part.CFrame = (CAMERA.CFrame * CFrame.Angles(math.rad(-pitch * 55), 0, 0) * sway) * sine
		last_cf = CAMERA.CFrame
	end
end :: TYPES.StatefulSystem
