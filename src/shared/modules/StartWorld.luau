--!strict
-- services
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- constants
local SHARED = ReplicatedStorage.Shared
local PACKAGES = SHARED.Packages
local ECR = require(PACKAGES.ecr)
local TYPES = require(SHARED.Types)

--system format:
--[[
local system_test = { system = SYSTEMS.Player:GetChildren(), event = "renderstepped", priority = Enum.RenderPriority.Camera.Value }

local systems_to_run = { 
	renderstepped = { systems = {}, priority = 1 },
}
]]

local systems_to_run = {
	["stepped"] = {},
	["renderstepped"] = {},
	["heartbeat"] = {},
}
local function start(containers: TYPES.SystemContainer)
	local registry = ECR.registry()
	--TODO: Fix this so it can work with --!strict.
	--local systemsToRun: { callback: () -> (), type: "stateful" | "stateless" } = {}

	local function loop(systems: { TYPES.System | TYPES.StatefulSystem }, world: ECR.Registry, dt: number)
		--fix system
		for _, system in systems do
			if system["type"] == "stateful" then
				system["callback"](dt)
			else
				system["callback"](world, dt)
			end
		end
	end

	for _, container in containers do
		local priority = container["priority"]
		if not priority then
			container["priority"] = 0
		end
	end
	table.sort(containers, function(v1, v2)
		return v1["priority"] < v2["priority"]
	end)
	for _, container in containers do
		local event = container["event"]
		local systems = container["system"]
		for _, v in systems do
			local system = require(v)
			local stateful_system = system(registry, 0)
			if stateful_system then
				table.insert(systems_to_run[event], { callback = stateful_system, type = "stateful" })
			else
				table.insert(systems_to_run[event], { callback = system, type = "stateless" })
			end
		end
	end
	--TODO: make this look nicer later
	if next(systems_to_run["stepped"]) then
		RunService.Stepped:Connect(function(_, dt)
			loop(systems_to_run["stepped"], registry, dt)
		end)
	end
	--TODO: this works for now, but in the future we'll probably want to use BindToRenderstep so that input and camera are on the correct priority.
	if next(systems_to_run["renderstepped"]) then
		RunService.RenderStepped:Connect(function(dt)
			loop(systems_to_run["renderstepped"], registry, dt)
		end)
	end
	if next(systems_to_run["heartbeat"]) then
		RunService.Heartbeat:Connect(function(dt)
			loop(systems_to_run["heartbeat"], registry, dt)
		end)
	end

	if RunService:IsClient() then
		print("started ecr registry on client")
	else
		print("started ecr registry on server")
	end

	return registry
end

return start
