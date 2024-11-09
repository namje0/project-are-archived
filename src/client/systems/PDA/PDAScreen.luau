--!strict
-- services
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

-- constants
local SHARED = ReplicatedStorage.Shared
local CAMERA = workspace.CurrentCamera
local CTS = require("@shared/cts")
local ECR = require("@packages/ecr")
local TYPES = require("@shared/types")
local ASSETS = SHARED:WaitForChild("Assets")
local HUD_ASSETS = ASSETS.UI
local PDA_ASSETS = HUD_ASSETS.pda
local CHANNEL_ASSETS = PDA_ASSETS.channels
local SCREEN = PDA_ASSETS.screen.Screen

local PLAYER = Players.LocalPlayer
local PLAYER_GUI = PLAYER.PlayerGui

local ANGLE_THRESHOLD = -1
local CHARGE_TIME = 0.1

local CHANNELS = { "info", "obj", "scan" }

--variables
local input_queue = ECR.queue()

local current_screen
local channel_count = 0
local channel_space
local button_bar

local hold = false
local last_key
local pressing = false
local pressed_time = 0

-- functions

local function create_channels()
	if not current_screen then
		warn("no screen! come on man")
	end
	for _, v in CHANNELS do
		local name = string.upper(string.sub(v, 1, 1)) .. string.sub(v, 2, -1)
		local channel = CHANNEL_ASSETS:FindFirstChild(name):Clone()
		if channel then
			channel.Parent = channel_space
			channel.Visible = false
		end
	end
end

local function loading_screen()
	--cosmetic loading screen.
	local load_screen = Instance.new("Frame")
	load_screen.AnchorPoint = Vector2.new(0, 1)
	load_screen.Position = UDim2.new(0, 0, 1, 0)
	load_screen.Size = UDim2.new(1, 0, 1, 0)
	load_screen.BackgroundColor3 = Color3.fromRGB(195, 195, 195)
	load_screen.BorderSizePixel = 0
	load_screen.ZIndex = 2
	load_screen.Name = "loadscreen"
	load_screen.Parent = channel_space
	task.spawn(function()
		for _ = 1, 4 do
			task.wait(0.15)
			load_screen.Size = UDim2.new(1, 0, load_screen.Size.Y.Scale - 0.25, 0)
		end
		load_screen:Destroy()
	end)
end

local function swap_channel(channel: string)
	for _, v in channel_space:GetChildren() do
		if not v:IsA("UIFlexItem") then
			if string.lower(v.Name) == channel then
				v.Visible = true
			else
				v.Visible = false
			end
		end
	end
	--navbar highlight
	for _, v in button_bar:GetChildren() do
		if not v:IsA("UIFlexItem") and not v:IsA("UIListLayout") then
			if string.lower(v.Name) == channel then
				v.BackgroundTransparency = 0.5
			else
				v.BackgroundTransparency = 1
			end
		end
	end
	loading_screen()
end

local function init(world: ECR.Registry, model: Model?)
	if not model then
		return
	end
	local vm_screenspace = model:FindFirstChild("Screen") :: BasePart
	local screen = SCREEN:Clone()
	screen.Parent = PLAYER_GUI
	screen.Adornee = vm_screenspace
	screen.Enabled = true
	current_screen = screen

	channel_space = screen.Main.Contents.ScreenArea.MainArea
	button_bar = screen.Main.Contents.ButtonBar.Buttons
	--start on info channel
	create_channels()
	swap_channel("info")
end

local function toggle_PDA(world: ECR.Registry)
	--TODO: replace with world:find() when released
	local player_id = PLAYER:GetAttribute("id")

	print("toggle pda")
	if world:has(player_id, CTS.PDAOpen) then
		world:remove(player_id, CTS.PDAOpen)
	else
		world:set(player_id, CTS.PDAOpen)
	end
end
--[[
local function focusPDA(world: ECR.Registry)
	--TODO: replace with world:find() when released
	local player_id = PLAYER:GetAttribute("id")

	print("focus pda")
	if not world:has(player_id, CTS.PDAOpen) then
		togglePDA(world)
	end

	if world:has(player_id, CTS.PDAFocused) then
		world:remove(player_id, CTS.PDAFocused)
	else
		world:set(player_id, CTS.PDAFocused)
	end
end]]

return function(world: ECR.Registry)
	world:on_add(CTS.PDAViewmodel):connect(function(_, model: Model?)
		warn("PDA Screen: PDAVM created - create pda screen")
		init(world, model)
	end)
	world:on_add(CTS.PlayerInput):connect(function(_, input: string)
		input_queue:add(input)
	end)
	world:on_change(CTS.PlayerInput):connect(function(_, input: string)
		input_queue:add(input)
	end)
	return function(dt: number)
		for key in input_queue:iter() do
			local release = string.find(key, "-") and true or false
			last_key = key
			--TODO: detect if hold/tap, for now just do tap
			if key:match("pda") then
				if not release then
					toggle_PDA(world)
				end
			elseif key:match("swap_channel") then
				if not release then
					if channel_count > 3 then
						channel_count = 1
					end
					local channel = CHANNELS[channel_count]
					swap_channel(channel)
					channel_count += 1
				end
			end
		end

		--[[if last_key == "+pda" and hold and os.time() - pressed_time > CHARGE_TIME then
			focusPDA(world)
			hold = false
		elseif last_key == "-pda" and hold then
			togglePDA(world)
			hold = false
		end]]

		--holster when looking down with open pda
		--TODO: replace with actual holstered function
		local player_id = PLAYER:GetAttribute("id")
		if world:has(player_id, CTS.PDAOpen) then
			local pitch = math.asin(CAMERA.CFrame.lookVector.y)
			if pitch < ANGLE_THRESHOLD then
				if not world:has(player_id, CTS.Holstered) then
					world:add(player_id, CTS.Holstered)
				end
			else
				if world:has(player_id, CTS.Holstered) then
					world:remove(player_id, CTS.Holstered)
				end
			end
		else
			if world:has(player_id, CTS.Holstered) then
				world:remove(player_id, CTS.Holstered)
			end
		end
	end
end :: TYPES.StatefulSystem
