--!strict

--player animations for all players that isnt the localplayer

-- services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- constants
local SHARED = ReplicatedStorage.Shared
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local REMOTES = require("@remotes/Client")
local TYPES = require("@shared/types")
local PLAYER = Players.LocalPlayer

local ASSETS = SHARED:WaitForChild("Assets")
local PLAYER_ASSETS = ASSETS.Player
local PLAYER_ANIMATIONS = PLAYER_ASSETS:WaitForChild("Animations")

--variables
local speeds = {
	Walk = 2.3,
	Sprint = 1.8,
	Crouch = 5,
}
local characters = {}
local animations = {
	Movement = {
		Walk = {},
		Sprint = {},
		Crouch = {},
	},
}

local function init_animations()
	local anim_data = require(PLAYER_ANIMATIONS) :: any
	if anim_data then
		local movement_anims = anim_data.Movement
		for movement_type, anims in movement_anims do
			for anim_name, anim in anims do
				local animation = Instance.new("Animation")
				animation.Name = anim_name
				animation.AnimationId = anim
				animations.Movement[movement_type][anim_name] = animation
			end
		end
	end
end

local function update_movement(local_velocity: Vector3, character: any)
	local stance = character.stance
	local character_animations = character.animations
	local speed = local_velocity.Magnitude

	if speed > 1 then
		local unit = local_velocity.Unit
		for name, animation in pairs(character_animations.Movement) do
			local state = string.match(name, "^" .. stance .. "_(.+)")
			if state then
				if state == "Idle" then
					if animation.IsPlaying then
						animation:Stop(0.4)
					end
				else
					if speeds[stance] then
						animation:AdjustSpeed(math.max(speeds[stance] * (speed / 20), 0.1))
					end
					if not animation.IsPlaying then
						animation:Play()
					end
				end
				if state == "Forward" then
					animation:AdjustWeight(math.abs(math.clamp(unit.Z, -1, 0.1)) ^ 2)
				elseif state == "Backward" then
					animation:AdjustWeight(math.abs(math.clamp(unit.Z, 0.1, 1)) ^ 2)
				elseif state == "Right" then
					animation:AdjustWeight(math.abs(math.clamp(unit.X, 0.1, 1)) ^ 2)
				elseif state == "Left" then
					animation:AdjustWeight(math.abs(math.clamp(unit.X, -1, 0.1)) ^ 2)
				end
			else
				if animation.IsPlaying then
					animation:Stop(0.1)
				end
			end
		end
	else
		for name, animation in pairs(character_animations.Movement) do
			local state = string.match(name, "^" .. stance .. "_(.+)")
			if state then
				if state == "Idle" then
					if not animation.IsPlaying then
						animation:Play()
					end
				else
					if animation.IsPlaying then
						animation:Stop()
					end
				end
			else
				if animation.IsPlaying then
					animation:Stop()
				end
			end
		end
	end
end

return function(world: ECR.Registry)
	init_animations()
	local init_anim_queue = ECR.queue(world:on_add(CTS.Model))

	world:on_add(CTS.Crouching):connect(function(character)
		if characters[character] then
			characters[character].stance = "Crouch"
		end
	end)

	world:on_remove(CTS.Crouching):connect(function(character)
		if characters[character] then
			characters[character].stance = "Walk"
		end
	end)

	world:on_add(CTS.Sprinting):connect(function(character)
		if characters[character] then
			characters[character].stance = "Sprint"
		end
	end)

	world:on_remove(CTS.Sprinting):connect(function(character)
		if characters[character] then
			characters[character].stance = "Walk"
		end
	end)

	return function()
		--init animations
		for entity_id: number, model: Model in init_anim_queue:iter() do
			local local_player_entity = PLAYER:GetAttribute("id")
			local local_char_entity = world:try_get(local_player_entity, CTS.PlayerCharacter)

			if not local_char_entity then
				repeat
					task.wait()
				until world:try_get(local_player_entity, CTS.PlayerCharacter) ~= nil
				local_char_entity = world:try_get(local_player_entity, CTS.PlayerCharacter)
			end

			if tonumber(entity_id) ~= tonumber(local_char_entity) then
				warn("initialize animations for character " .. entity_id)

				local animation_controller = Instance.new("AnimationController")
				local animator = Instance.new("Animator")
				animation_controller.Parent = model
				animator.Parent = animation_controller

				characters[entity_id] = {
					model = model,
					stance = "Walk",
					animations = {
						Movement = {},
					},
				}

				--load anims
				local movement_anims = animations.Movement
				for movement_type, anims in movement_anims do
					for anim_name, _ in anims do
						local anim = anim_name :: string
						characters[entity_id].animations.Movement[movement_type .. "_" .. anim] =
							animator:LoadAnimation(animations.Movement[movement_type][anim_name])
					end
				end
				warn(characters[entity_id])
			end
		end

		--anim movement loop
		for entity, info in characters do
			local model = info.model
			local root_part = model.PrimaryPart :: BasePart
			local velocity = Vector3.new(
				root_part.AssemblyLinearVelocity.X,
				root_part.AssemblyLinearVelocity.Y,
				root_part.AssemblyLinearVelocity.Z
			)
			local local_velocity = root_part.CFrame:VectorToObjectSpace(velocity)

			update_movement(local_velocity, info)
		end
	end
end :: TYPES.StatefulSystem
