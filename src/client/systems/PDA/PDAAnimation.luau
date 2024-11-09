--!strict
-- services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- constants
local SHARED = ReplicatedStorage.Shared
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local TYPES = require("@shared/types")
local PDA_CONFIG = SHARED.Modules.PDA
local PLAYER = Players.LocalPlayer

--variables
local viewmodel_requires = {}
local viewmodel_to_cleanup = {}
local current_vm_animations: any
local current_viewmodel: Model?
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
	local player_id = PLAYER:GetAttribute("id") :: number
	local player_character = world:try_get(player_id, CTS.PlayerCharacter) :: number

	if not player_character then
		repeat
			task.wait()
		until world:try_get(player_id, CTS.PlayerCharacter) ~= nil
		player_character = world:try_get(player_id, CTS.PlayerCharacter) :: number
	end
	player_model = world:try_get(player_character, CTS.Model)
end

local function play_anim(anim_name: string, override: boolean)
	if not override then
		if not current_vm_animations[anim_name].IsPlaying then
			current_vm_animations[anim_name]:Play()
		end
	else
		current_vm_animations[anim_name]:Play()
	end
end

local function stop_anim(anim_name: string, fade: number)
	fade = 0 and 0.1 or fade
	if current_vm_animations[anim_name].IsPlaying then
		current_vm_animations[anim_name]:Stop(fade)
	end
end

local function register_animations(vm_animations: any, animator: Animator)
	local animation_table = {}
	for anim_name, anim in vm_animations do
		local animation = Instance.new("Animation")
		animation.Name = anim_name
		animation.AnimationId = anim
		table.insert(viewmodel_to_cleanup, animation)
		--TODO: cleanup the loaded_anim on swap (optional?)
		local loaded_anim = animator:LoadAnimation(animation)
		animation_table[anim_name] = loaded_anim
	end

	return animation_table
end

local function create_pda_viewmodel(model: Model?, world: ECR.Registry)
	local viewmodel = model :: Model

	if not viewmodel then
		warn("ERROR: no pda vm found")
		return
	end

	for _, v in viewmodel_to_cleanup do
		v:Destroy()
	end
	viewmodel_to_cleanup = {}

	local vm_animation_controller = viewmodel:FindFirstChild("AnimationController")

	local animator = Instance.new("Animator")
	animator.Parent = vm_animation_controller

	current_viewmodel = viewmodel

	--require and cache the VMAnimations

	local anim_config = PDA_CONFIG:FindFirstChild("VMAnimations")
	if anim_config then
		local vm_animations = require(anim_config) :: any
		viewmodel_requires = vm_animations
	end
	current_vm_animations = register_animations(viewmodel_requires, animator)
	print("loaded vm animations for PDA")
	--play_anim("Main", "Equip", true)
end

--TODO: type to character_animation table
--[[local function play_action(action: string)
	print("play " .. action .. " animation for viewmodel")
	if action == "EquipItem" then
		play_anim("Main", "Equip", true)
	elseif action == "LootItem" then
		play_anim("Main", "LootItem", true)
	elseif action == "Shoot" then
		play_anim("Ranged", "Fire", true)
	elseif action == "Reload" then
		play_anim("Ranged", "Reload", true)
	end
end]]

return function(world: ECR.Registry)
	--init model
	world:on_add(CTS.Active):connect(function()
		warn("PDA Animation: Character now active")
		init(world)
	end)

	world:on_add(CTS.PDAViewmodel):connect(function(_, model: Model?)
		viewmodel_queue:add(model)
	end)

	return function(dt: number)
		for viewmodel in viewmodel_queue:iter() do
			create_pda_viewmodel(viewmodel, world)
		end

		if not current_viewmodel or not player_model then
			return
		end

		local player_id = PLAYER:GetAttribute("id") :: number
		if world:has(player_id, CTS.PDAOpen) then
			if world:has(player_id, CTS.Holstered) then
				if not current_vm_animations.IdleHold.IsPlaying then
					play_anim("HoldStart", true)
					play_anim("IdleHold", false)
					stop_anim("ActiveIdle", 0)
					stop_anim("InactiveIdle", 0)
				end
			else
				if not current_vm_animations.ActiveIdle.IsPlaying then
					play_anim("ActiveIdle", true)
					stop_anim("InactiveIdle", 0)
					stop_anim("IdleHold", 0)
				end
				--[[if not current_vm_animations.MonitorOpen.IsPlaying then
					play_anim("MonitorOpen", true)
				end]]
			end
		else
			if not current_vm_animations.InactiveIdle.IsPlaying then
				play_anim("InactiveIdle", true)
				stop_anim("ActiveIdle", 0)
				stop_anim("IdleHold", 0)
			end
			--[[if current_vm_animations.MonitorOpen.IsPlaying then
				stop_anim("MonitorOpen", 1)
			end]]
		end
	end
end :: TYPES.StatefulSystem
