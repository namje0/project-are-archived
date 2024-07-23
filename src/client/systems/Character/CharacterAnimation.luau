--!strict

--player animations for all players that isnt the localplayer

-- services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- constants
local CAMERA = workspace.CurrentCamera
local CHARACTER_MODULE = require("@client/modules/Character")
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
local last_look_update = 0

local local_character: ECR.entity
local local_model: Model

local speeds = {
	Walk = 2.3,
	Sprint = 1.8,
	Crouch = 4,
}
local characters = {}
local animations = {
	Movement = {
		Walk = {},
		Sprint = {},
		Crouch = {},
	},
	Air = {},
	Misc = {},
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

		local air_anims = anim_data.Air
		for air, anim in air_anims do
			local animation = Instance.new("Animation")
			animation.Name = air
			animation.AnimationId = anim
			animations.Air[air] = animation
		end

		local misc_anims = anim_data.Misc
		for misc, anim in misc_anims do
			local animation = Instance.new("Animation")
			animation.Name = misc
			animation.AnimationId = anim
			animations.Misc[misc] = animation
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

--TODO: type to character_animation table
local function play_action(character: any, action: string)
	print("play " .. action .. " animation for " .. character.model.Name)
	local character_animations = character.animations
	if action == "LootItem" then
		character_animations.Misc.LootItem:Play()
	elseif action == "Jump" then
		character_animations.Air.Jump:Play()
	end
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
	end
end

return function(world: ECR.Registry)
	init_animations()
	local init_anim_queue = ECR.queue(world:on_add(CTS.Model))

	world:on_add(CTS.LastAction):connect(function(character, value)
		if characters[character] then
			play_action(characters[character], value)
		end
	end)

	world:on_change(CTS.LastAction):connect(function(character, value)
		if characters[character] then
			play_action(characters[character], value)
		end
	end)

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

	world:on_add(CTS.Active):connect(function(entity)
		warn("Animation: Character now active")
		add_character(world, entity)
	end)

	REMOTES.character_send_look_data.set_callback(function(packet)
		local id: number = packet.id :: number
		local angle: CFrame = packet.angle :: CFrame

		local char_id = tostring(id)
		if characters[char_id] then
			characters[char_id].look_goal = angle
		end
	end)

	return function(dt: number)
		--init animations
		for entity_id: number, model: Model in init_anim_queue:iter() do
			if not local_character then
				repeat
					task.wait()
				until local_character
			end
			if tonumber(entity_id) ~= tonumber(local_character) then
				warn("initialize animations for character " .. entity_id)

				local animation_controller = Instance.new("AnimationController")
				local animator = Instance.new("Animator")
				animation_controller.Parent = model
				animator.Parent = animation_controller

				warn(model.Name)
				warn(#model:GetChildren())
				local head = model:WaitForChild("Head") :: BasePart
				local neck = head:FindFirstChild("Neck") :: Motor6D
				local torso = model:FindFirstChild("UpperTorso") :: BasePart
				local waist = torso:FindFirstChild("Waist") :: Motor6D

				characters[entity_id] = {
					model = model,
					stance = "Walk",
					look_joints = { neck = neck, waist = waist },
					look_c0 = { neck = neck.C0, waist = waist.C0 },
					look_goal = CFrame.new(),
					animations = {
						Movement = {},
						Air = {},
						Misc = {},
					},
				}

				--load anims
				local movement_anims = animations.Movement
				for movement_type, anims in movement_anims :: any do
					for anim_name, _ in anims :: any do
						local anim = anim_name :: string
						characters[entity_id].animations.Movement[movement_type .. "_" .. anim] =
							animator:LoadAnimation(animations.Movement[movement_type][anim_name])
					end
				end

				local air_anims = animations.Air
				for air_anim, _ in air_anims :: any do
					characters[entity_id].animations.Air[air_anim] = animator:LoadAnimation(animations.Air[air_anim])
				end

				local misc_anims = animations.Misc
				for misc_anim, _ in misc_anims :: any do
					characters[entity_id].animations.Misc[misc_anim] =
						animator:LoadAnimation(animations.Misc[misc_anim])
				end
				warn(characters[entity_id])
			end
		end

		--update camera for other players
		--TODO: disable in singleplayer
		if os.clock() - last_look_update >= 0.3 and local_model then
			--if alive then
			local local_root_part = local_model.PrimaryPart :: any
			if local_root_part then
				local look_vector = CAMERA.CFrame.LookVector
				local angle = CFrame.new(look_vector)

				REMOTES.character_update_look.fire({
					id = local_character,
					angle = angle,
				})
			end
			last_look_update = os.clock()
		end

		--anim movement loop + update camera
		for _, info in characters do
			local model = info.model
			local character_animations = info.animations :: any

			local neck = info.look_joints.neck
			local waist = info.look_joints.waist
			local neck_c0 = info.look_c0.neck
			local waist_c0 = info.look_c0.waist
			local angle = info.look_goal
			--if alive then
			--TODO: make into Transform?
			waist.C0 = waist.C0:Lerp(waist_c0 * CFrame.Angles(angle.Y * 0.3, 0, 0), math.min(dt * 6, 1))
			neck.C0 = neck.C0:Lerp(neck_c0 * CFrame.Angles(angle.Y, 0, 0), math.min(dt * 6, 1))

			if CHARACTER_MODULE.grounded_ray(model) then
				if character_animations.Air.Idle.IsPlaying then
					character_animations.Air.Idle:Stop()
				end

				local root_part = model.PrimaryPart :: BasePart
				local velocity = Vector3.new(
					root_part.AssemblyLinearVelocity.X,
					root_part.AssemblyLinearVelocity.Y,
					root_part.AssemblyLinearVelocity.Z
				)
				local local_velocity = root_part.CFrame:VectorToObjectSpace(velocity)
				update_movement(local_velocity, info)
			else
				for _, animation in pairs(character_animations.Movement) do
					if animation.IsPlaying then
						animation:Stop()
					end
				end
				if not character_animations.Air.Idle.IsPlaying then
					character_animations.Air.Idle:Play()
				end
			end
		end
	end
end :: TYPES.StatefulSystem
