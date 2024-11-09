--!strict
-- services
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

-- constants
local SHARED = ReplicatedStorage.Shared
local CAMERA = workspace.CurrentCamera
local CHARACTER_MODULE = require("@client/modules/Character")
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local TYPES = require("@shared/types")
local ASSETS = SHARED:WaitForChild("Assets")
local ITEMS = ASSETS.Items
local ITEM_CONFIGS = SHARED.Modules.Items.ItemConfigs
local PLAYER_MODELS = ASSETS.PlayerModels
--local DEFAULT_VM = ITEMS:WaitForChild("Default"):WaitForChild("Viewmodel").Viewmodel
--local PLAYER_ASSETS = ASSETS.Player
--local DEFAULT_VM = PLAYER_ASSETS:WaitForChild("default-viewmodel"):WaitForChild("Viewmodel")

local PLAYER = Players.LocalPlayer

--variables
local local_character: ECR.entity
local local_model: Model
local local_controller: ControllerManager

local current_viewmodel: Model?
local current_camera_viewmodel: Model?
local current_item_type: string

local sway_multipler: number = 0.8
local last_cf: CFrame = CAMERA.CFrame
local sway: CFrame = CFrame.new()
local vm_lerp: number = 0

local sin_value: number = 0
local stride = 0
local viewbob = 0
local move_sway = CFrame.identity
local camera_entity: ECR.entity

local viewmodel_queue = ECR.queue()

-- functions
local function lerp(a: number, b: number, d: number)
	return a + (b - a) * d
end

--by nickibreeki
local function sinewave(amp, freq)
	return math.sin(tick() * amp * 1.3) * freq
end

--[[
	I really don't feel like editing the viewmodel again, if we want to revisit the camera animation we'll do it later. this has already caused me enough pain.
	Duplicate the viewmodel and remove everything except the rootpart, the root bone and the camera bone.
	Use this separate 'camera viewmodel' for the camera bone, animating it in Camera.luau. This means we'll need to play the animation twice, one for
	the actual viewmodel and one for the camera viewmodel

	TODO: pretty sure camera_viewmodel isnt needed, just edit the camera_point on the viewmodel instead
]]
local function create_camera_viewmodel(viewmodel: Model)
	local cam_vm = viewmodel:Clone()
	cam_vm.Name = "CameraAnimationViewmodel"
	local root_part = cam_vm.PrimaryPart :: BasePart
	local root_bone = root_part:FindFirstChild("root") :: Bone
	local camera_bone = root_bone:FindFirstChild("camera") :: Bone
	local camera_point = cam_vm:FindFirstChild("camera_point") :: BasePart

	for _, v in cam_vm:GetChildren() do
		if not v:IsA("AnimationController") and v ~= root_part and v ~= camera_point then
			v:Destroy()
		else
			CollectionService:AddTag(v, "CameraIgnore")
		end
	end

	for _, bone in root_bone:GetChildren() do
		if bone.Name ~= "camera" then
			bone:Destroy()
		end
	end

	camera_point:ClearAllChildren()
	camera_point.Transparency = 1

	local attachment = Instance.new("Attachment")
	attachment.Parent = camera_point
	local constraint = Instance.new("RigidConstraint")
	constraint.Attachment0 = attachment
	constraint.Attachment1 = camera_bone
	constraint.Parent = camera_point

	cam_vm.Parent = CAMERA

	return cam_vm
end

local function create_viewmodel(vm: Model, world: ECR.Registry, item_name: string)
	if current_viewmodel or current_camera_viewmodel then
		warn("Attempted to create viewmodel without deleting existing one.")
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

	local camera_viewmodel = create_camera_viewmodel(viewmodel)
	current_camera_viewmodel = camera_viewmodel :: Model
	current_viewmodel = viewmodel :: Model

	--make things invisible, wait before making arms + misc visible. This is because animations dont load fast enough, so any items will appear in the center of the cam
	for _, v in viewmodel:GetChildren() do
		if v:IsA("BasePart") then
			v.Transparency = 1
		end
	end

	task.spawn(function()
		task.wait(0.1)
		for _, v in viewmodel:GetChildren() do
			if v.Name ~= "camera_point" and v ~= viewmodel.PrimaryPart and v:IsA("BasePart") then
				v.Transparency = 0
			end
		end
	end)

	--set the player's skin tone and arm texture. Grab from cosmetics later, set to default for now
	local arms = viewmodel:FindFirstChild("arm") :: MeshPart
	arms.Color = Color3.fromRGB(245, 205, 48)
	local existing_texture = arms:FindFirstChild("texture")
	if existing_texture then
		existing_texture:Destroy()
	end

	local player_id = PLAYER:GetAttribute("id")
	local character = world:try_get(player_id, CTS.PlayerCharacter) :: number
	if not character then
		repeat
			task.wait()
		until world:try_get(player_id, CTS.PlayerCharacter) ~= nil
		character = world:try_get(player_id, CTS.PlayerCharacter) :: number
	end

	local model_type = world:try_get(character, CTS.ModelType)
	local player_model_folder = PLAYER_MODELS:FindFirstChild(model_type)
	local arm_texture = player_model_folder.Arms.texture:Clone()
	arm_texture.Parent = arms

	world:set(
		camera_entity,
		CTS.Viewmodel,
		{ viewmodel = viewmodel, camera_viewmodel = camera_viewmodel, item_name = item_name }
	)
end

local function destroy_viewmodel(world: ECR.Registry)
	if not current_viewmodel or not current_camera_viewmodel then
		warn("Attempted to destroy viewmodel when there isnt one.")
		return
	end

	current_viewmodel:Destroy()
	current_viewmodel = nil
	current_camera_viewmodel:Destroy()
	current_camera_viewmodel = nil

	world:set(camera_entity, CTS.Viewmodel, { viewmodel = nil, camera_viewmodel = nil, item_name = nil })
	print("destroyed viewmodel")
end

local function swap_viewmodel(item_name: string, world: ECR.Registry)
	local item_config = ITEM_CONFIGS:FindFirstChild(item_name, true)
	if not item_config then
		warn("item config for " .. item_name .. " not found")
		return
	end
	local item_type = item_config.Parent.Name
	local vm_asset = item_name ~= "Default" and ITEMS[item_type]:FindFirstChild(item_name).Viewmodel
		or ITEMS.Default.Viewmodel
	local viewmodel = vm_asset:FindFirstChild("Viewmodel")

	if viewmodel then
		if current_viewmodel then
			destroy_viewmodel(world)
		end
		create_viewmodel(viewmodel, world, item_name)
	else
		warn("ERROR: Viewmodel not found?")
	end
	print("swapped viewmodel to " .. item_name)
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

local function add_character(world: ECR.Registry, entity: ECR.entity)
	local player_entity_id = PLAYER:GetAttribute("id") :: number
	local player_character = world:try_get(player_entity_id, CTS.PlayerCharacter)

	if not player_character then
		repeat
			task.wait()
		until world:try_get(player_entity_id, CTS.PlayerCharacter) ~= nil
		player_character = world:try_get(player_entity_id, CTS.PlayerCharacter)
	end

	if tonumber(entity) == player_character then
		local_character = entity
		local_model = world:try_get(local_character, CTS.Model) :: Model
		local_controller = local_model:FindFirstChild("ControllerManager") :: ControllerManager
	end
end

return function(world: ECR.Registry)
	--initial on_add for the camera entity. we'll also set the VM to the 'default' item here
	world:on_add(CTS.Camera):connect(function(entity: ECR.entity)
		camera_entity = entity
		viewmodel_queue:add("Default")
	end)

	world:on_add(CTS.Active):connect(function(entity)
		warn("Animation: Character now active")
		add_character(world, entity)
	end)

	--on_add, on_change, on_remove for items here. swap vms for the selected item. this will be 'Default' at the start.
	world:on_add(CTS.CurrentItem):connect(function(entity: ECR.entity, item: number)
		local local_player_id = PLAYER:GetAttribute("id") :: number
		if local_player_id == tonumber(entity) then
			local item_name = world:try_get(item, CTS.ItemIntName)
			if not item_name then
				warn("error: item int name not found for item " .. item)
				return
			end
			local item_type = world:try_get(item, CTS.ItemType) :: string
			current_item_type = item_type
			viewmodel_queue:add(item_name)
		end
	end)

	world:on_change(CTS.CurrentItem):connect(function(entity: ECR.entity, item: number)
		local local_player_id = PLAYER:GetAttribute("id") :: number
		if local_player_id == tonumber(entity) then
			local item_name = world:try_get(item, CTS.ItemIntName)
			if not item_name then
				warn("error: item int name not found for item " .. item)
				return
			end
			local item_type = world:try_get(item, CTS.ItemType) :: string
			current_item_type = item_type
			viewmodel_queue:add(item_name)
		end
	end)

	world:on_remove(CTS.CurrentItem):connect(function(entity: ECR.entity)
		local local_player_id = PLAYER:GetAttribute("id") :: number
		if local_player_id == tonumber(entity) then
			current_item_type = "none"
			viewmodel_queue:add("Default")
		end
	end)

	return function(dt: number)
		for model in viewmodel_queue:iter() do
			swap_viewmodel(model, world)
		end

		if not current_viewmodel then
			--warn("no viewmodel")
			return
		end
		local vm = current_viewmodel :: Model
		local camera_vm = current_camera_viewmodel :: Model
		local root_part = vm.PrimaryPart :: BasePart
		local camera_root_part = camera_vm.PrimaryPart :: BasePart
		--local cam_bone = root_part.root.camera

		local delta_ratio = 60 / (1 / dt)
		local x, y = CAMERA.CFrame:toObjectSpace(last_cf):ToOrientation()

		--movement bob
		local bobbing = 0
		local bobbingSpeed = 0
		local bobbingCFrame = CFrame.identity
		if local_model and local_controller then
			local intensity = 1
			local walkspeed = 13 --local_controller.BaseMoveSpeed
			local primary_part = local_model.PrimaryPart :: BasePart
			local velocity = primary_part.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
			local magnitude = velocity.Magnitude
			if magnitude < 30 and CHARACTER_MODULE.grounded(local_model) then
				bobbingSpeed = magnitude * 0.4
				bobbing = math.min(bobbingSpeed, 1)
				stride = (stride + bobbingSpeed * dt) % (math.pi * 2)
				viewbob = lerp(viewbob, (magnitude > 1) and bobbing or 0, math.min(dt * 10, 1))
			end

			move_sway = move_sway:Lerp(
				(magnitude > 1) and CFrame.Angles(0, -sinewave(4, 0.03) * 0.5, math.abs(sinewave(2, 0.225)) * 0.5)
					or CFrame.new(0, (not CHARACTER_MODULE.grounded(local_model) and -0.25 or 0), 0),
				0.065
			)

			local bob_x = math.sin(stride)
			local bob_y = math.sin(stride * 2)
			local bobbingOffset = Vector3.new(bob_x, bob_y, 0) * 0.05 * viewbob
			bobbingCFrame = CFrame.new(bobbingOffset) * sway * move_sway
		end

		--vm sway
		local mouse_delta = UserInputService:GetMouseDelta() * 0.002
		sway = sway:Lerp(CFrame.Angles(mouse_delta.Y, mouse_delta.X, mouse_delta.X * 0.5), 0.1)

		vm_lerp -= 0.1 / 5 * delta_ratio
		if vm_lerp < 0 then
			vm_lerp = 0
		end
		local sine = calc_sine(0.04, delta_ratio / 2)
		--root_part.CFrame = ((CAMERA.CFrame:lerp(CAMERA.CFrame, vm_lerp) * sway) * sine) * bobbingCFrame
		current_viewmodel:PivotTo((CAMERA.CFrame * bobbingCFrame) * sine)
		camera_root_part.CFrame = CAMERA.CFrame

		if world:has(camera_entity, CTS.PDAViewmodel) then
			local pda_vm = world:try_get(camera_entity, CTS.PDAViewmodel)

			if not pda_vm then
				return
			end
			local primary_part = pda_vm.PrimaryPart :: BasePart
			pda_vm:PivotTo(primary_part.CFrame * (CFrame.Angles(bobbingCFrame.X * 0.3, 0, 0)))
		end

		last_cf = CAMERA.CFrame
	end
end :: TYPES.StatefulSystem
