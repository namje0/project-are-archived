--!strict
-- services
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

-- constants
local SHARED = ReplicatedStorage.Shared
local CHARACTER_MODULE = require("@client/modules/Character")
local CAMERA = workspace.CurrentCamera
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local TYPES = require("@shared/types")
local ASSETS = SHARED:WaitForChild("Assets")
local ITEMS = ASSETS.Items
local ITEM_CONFIGS = SHARED.Modules.Items.ItemConfigs
local PLAYER = Players.LocalPlayer

--variables
local viewmodel_requires = {}
local viewmodel_to_cleanup = {}
local current_vm_animations: any
local current_cam_vm_animations: any
local current_viewmodel: Model?
local current_camera_viewmodel: Model?
local speeds = {
	Walk = 1,
	Sprint = 1,
	Crouch = 1,
}
local player_model: Model?
local current_stance: string = "Walk"
local viewmodel_queue = ECR.queue()

-- functions
local function init(world: ECR.Registry)
	local player_entity_id = PLAYER:GetAttribute("id") :: number
	local player_character = world:try_get(player_entity_id, CTS.PlayerCharacter) :: number

	if not player_character then
		repeat
			task.wait()
		until world:try_get(player_entity_id, CTS.PlayerCharacter) ~= nil
		player_character = world:try_get(player_entity_id, CTS.PlayerCharacter) :: number
	end
	player_model = world:try_get(player_character, CTS.Model)
end

local function play_anim(category: string, anim_name: string, override: boolean)
	if not override then
		if not current_vm_animations[category][anim_name].IsPlaying then
			current_vm_animations[category][anim_name]:Play()
			current_cam_vm_animations[category][anim_name]:Play()
		end
	else
		current_vm_animations[category][anim_name]:Play()
		current_cam_vm_animations[category][anim_name]:Play()
	end
end

local function stop_anim(category: string, anim_name: string, fade: number)
	fade = 0 and 0.1 or fade
	if current_vm_animations[category][anim_name].IsPlaying then
		current_vm_animations[category][anim_name]:Stop(fade)
		current_cam_vm_animations[category][anim_name]:Stop(fade)
	end
end

local function register_animations(vm_animations: any, animator: Animator)
	local animation_table = {
		Main = {},
		Movement = {},
	}

	local movement_anims = vm_animations.Movement
	for anim_name, anim in movement_anims do
		local animation = Instance.new("Animation")
		animation.Name = anim_name
		animation.AnimationId = anim
		table.insert(viewmodel_to_cleanup, animation)
		--TODO: cleanup the loaded_anim on swap (optional?)
		local loaded_anim = animator:LoadAnimation(animation)
		animation_table.Movement[anim_name] = loaded_anim
	end

	local main_anims = vm_animations.Main
	for anim_name, anim in main_anims do
		local animation = Instance.new("Animation")
		animation.Name = anim_name
		animation.AnimationId = anim
		table.insert(viewmodel_to_cleanup, animation)
		--TODO: cleanup the loaded_anim on swap (optional?)
		local loaded_anim = animator:LoadAnimation(animation)
		animation_table.Main[anim_name] = loaded_anim
	end

	local ranged_anims = vm_animations.Ranged
	if ranged_anims then
		animation_table.Ranged = {}
		for anim_name, anim in ranged_anims do
			local animation = Instance.new("Animation")
			animation.Name = anim_name
			animation.AnimationId = anim
			table.insert(viewmodel_to_cleanup, animation)
			--TODO: cleanup the loaded_anim on swap (optional?)
			local loaded_anim = animator:LoadAnimation(animation)
			animation_table.Ranged[anim_name] = loaded_anim
		end
	end
	return animation_table
end

local function swap_viewmodel(vm_table: TYPES.Viewmodel, world: ECR.Registry)
	local viewmodel = vm_table.viewmodel
	local camera_viewmodel = vm_table.camera_viewmodel
	local item_name = vm_table.item_name :: string

	if not viewmodel or not camera_viewmodel then
		warn("ERROR: no viewmodel/camera viewmodel found!")
		return
	end

	for _, v in viewmodel_to_cleanup do
		v:Destroy()
	end
	viewmodel_to_cleanup = {}
	current_vm_animations = {}
	current_cam_vm_animations = {}

	local vm_animation_controller = viewmodel:FindFirstChild("AnimationController")
	local camera_animation_controller = camera_viewmodel:FindFirstChild("AnimationController")

	local animator = Instance.new("Animator")
	animator.Parent = vm_animation_controller

	local camera_animator = Instance.new("Animator")
	camera_animator.Parent = camera_animation_controller

	current_viewmodel = viewmodel
	current_camera_viewmodel = camera_viewmodel

	--require and cache the VMAnimations
	local item_config = ITEM_CONFIGS:FindFirstChild(item_name, true)
	if not item_config then
		warn("item config for " .. item_name .. " not found")
		return
	end
	if not viewmodel_requires[item_name] then
		local anim_config = item_config:FindFirstChild("VMAnimations")
		if anim_config then
			local vm_animations = require(anim_config) :: any
			viewmodel_requires[item_name] = vm_animations
		end
	end
	current_vm_animations = register_animations(viewmodel_requires[item_name], animator)
	current_cam_vm_animations = register_animations(viewmodel_requires[item_name], camera_animator)
	print("loaded vm animations for " .. item_name)
	play_anim("Main", "Equip", true)
end

--TODO: type to character_animation table
local function play_action(action: string)
	print("play " .. action .. " animation for viewmodel")
	if action == "EquipItem" then
		play_anim("Main", "Equip", true)
	elseif action == "UnequipItem" then
		play_anim("Main", "Unequip", true)
	elseif action == "LootItem" then
		play_anim("Main", "LootItem", true)
	elseif action == "Shoot" then
		play_anim("Ranged", "Fire", true)
	elseif action == "Reload" then
		play_anim("Ranged", "Reload", true)
	end
end

local function update_movement(local_velocity: Vector3)
	local speed = local_velocity.Magnitude

	if speed > 1 then
		for name, animation in pairs(current_vm_animations.Movement) do
			if name == "Idle" then
				if animation.IsPlaying then
					stop_anim("Movement", name, 0)
				end
			else
				if name == current_stance then
					if speeds[current_stance] then
						animation:AdjustSpeed(math.max(speeds[current_stance] * (speed / 20), 0.1))
					end
					if not animation.IsPlaying then
						animation:Play()
					end
				else
					if animation.IsPlaying then
						stop_anim("Movement", name, 0)
					end
				end
			end
		end
	else
		for name, animation in pairs(current_vm_animations.Movement) do
			if name == "Idle" then
				if not animation.IsPlaying then
					play_anim("Movement", name, false)
				end
			else
				if animation.IsPlaying then
					stop_anim("Movement", name, 0)
				end
			end
		end
	end
end

return function(world: ECR.Registry)
	--init model
	world:on_add(CTS.Active):connect(function()
		warn("VM Animation: Character now active")
		init(world)
	end)

	world:on_add(CTS.Viewmodel):connect(function(_, table: TYPES.Viewmodel)
		viewmodel_queue:add(table)
	end)

	world:on_change(CTS.Viewmodel):connect(function(_, table: TYPES.Viewmodel)
		if table.viewmodel ~= nil then
			viewmodel_queue:add(table)
		end
	end)

	--play actions here
	world:on_add(CTS.LastAction):connect(function(character, value)
		local model = world:try_get(character, CTS.Model)
		if model == player_model then
			play_action(value)
		end
	end)

	world:on_change(CTS.LastAction):connect(function(character, value)
		local model = world:try_get(character, CTS.Model)
		if model == player_model then
			play_action(value)
		end
	end)

	world:on_add(CTS.Crouching):connect(function(character)
		local model = world:try_get(character, CTS.Model)
		if model == player_model then
			current_stance = "Crouch"
		end
	end)

	world:on_remove(CTS.Crouching):connect(function(character)
		local model = world:try_get(character, CTS.Model)
		if model == player_model then
			current_stance = "Walk"
		end
	end)

	world:on_add(CTS.Sprinting):connect(function(character)
		local model = world:try_get(character, CTS.Model)
		if model == player_model then
			current_stance = "Sprint"
		end
	end)

	world:on_remove(CTS.Sprinting):connect(function(character)
		local model = world:try_get(character, CTS.Model)
		if model == player_model then
			current_stance = "Walk"
		end
	end)

	return function(dt: number)
		for viewmodel in viewmodel_queue:iter() do
			swap_viewmodel(viewmodel, world)
		end

		if not current_viewmodel or not player_model then
			return
		end

		if world:has(PLAYER:GetAttribute("id"), CTS.Holstered) then
			for name, animation in pairs(current_vm_animations.Movement) do
				if animation.IsPlaying then
					stop_anim("Movement", name, 0)
				end
			end
			if not current_vm_animations.Main.Holstered.IsPlaying then
				--play_anim("Main", "HolsterStart", true)
				play_anim("Main", "Holstered", false)
			end
		else
			--[[if current_vm_animations.Main.HolsterStart.IsPlaying then
				stop_anim("Main", "HolsterStart", 0)
			end]]
			if current_vm_animations.Main.Holstered.IsPlaying then
				stop_anim("Main", "Holstered", 0.2)
			end
			if CHARACTER_MODULE.grounded(player_model) then
				if current_vm_animations.Main.AirIdle.IsPlaying then
					stop_anim("Main", "AirIdle", 0)
				end

				local root_part = player_model.PrimaryPart :: BasePart
				local velocity = Vector3.new(
					root_part.AssemblyLinearVelocity.X,
					root_part.AssemblyLinearVelocity.Y,
					root_part.AssemblyLinearVelocity.Z
				)
				local local_velocity = root_part.CFrame:VectorToObjectSpace(velocity)
				update_movement(local_velocity)
			else
				for name, animation in pairs(current_vm_animations.Movement) do
					if animation.IsPlaying then
						stop_anim("Movement", name, 0)
					end
				end
				if not current_vm_animations.Main.AirIdle.IsPlaying then
					play_anim("Main", "AirIdle", true)
				end
			end
		end
	end
end :: TYPES.StatefulSystem
