--!strict

--TODO: The typing on this needs to seriously be fixed.

-- services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

-- constants
local SHARED = ReplicatedStorage.Shared
local ECR = require("@packages/ecr")
local GORP = require("@packages/gorp-ecr")
local TYPES = require("@shared/types")
--[[
	keep this CTS require here or ECR will error with "cannot use component __, component must be created before registry creation"
]]
local CTS = require("@shared/cts")

local systems_to_run = {
	["stepped"] = {},
	["renderstepped"] = {},
	["heartbeat"] = {},
}

local function start(containers: { TYPES.SystemContainer })
	local registry = ECR.registry() :: ECR.Registry
	--TODO: Fix this so it can work with --!strict.
	--local systemsToRun: { callback: () -> (), type: "stateful" | "stateless" } = {}
	--local function loop(systems: { TYPES.System | TYPES.StatefulSystem }, world: ECR.Registry, dt: number)
	local function loop(systems: any, world: ECR.Registry, dt: number)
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
		for _, v: TYPES.System | TYPES.StatefulSystem in systems do
			local system = require(v) :: any
			local stateful_system = system(registry, 0)
			if event == "renderstepped" then
				local priority = container["priority"]
				if stateful_system then
					table.insert(
						systems_to_run[event],
						{ callback = stateful_system, type = "stateful", priority = priority }
					)
				else
					table.insert(systems_to_run[event], { callback = system, type = "stateless", priority = priority })
				end
			else
				if stateful_system then
					table.insert(systems_to_run[event], { callback = stateful_system, type = "stateful" })
				else
					table.insert(systems_to_run[event], { callback = system, type = "stateless" })
				end
			end
		end
	end
	--TODO: make this look nicer later
	if next(systems_to_run["stepped"]) then
		RunService.Stepped:Connect(function(_, dt)
			loop(systems_to_run["stepped"], registry, dt)
		end)
	end

	if next(systems_to_run["renderstepped"]) then
		--[[RunService.RenderStepped:Connect(function(dt)
			loop(systems_to_run["renderstepped"], registry, dt)
		end)]]
		for _, system in systems_to_run["renderstepped"] do
			print(system)
			RunService:BindToRenderStep("system", system.priority, function(dt: number)
				if system["type"] == "stateful" then
					system["callback"](dt)
				else
					system["callback"](registry, dt)
				end
			end)
		end
	end
	if next(systems_to_run["heartbeat"]) then
		RunService.Heartbeat:Connect(function(dt)
			loop(systems_to_run["heartbeat"], registry, dt)
		end)
	end

	--gorp
	GORP.names(CTS)
	local new_registry = GORP.hook_world(registry)

	if RunService:IsClient() then
		local client = GORP.get_client()
		client.gorp_selector()
		--client.enabled(true)
		local gorp_enabled = false
		UserInputService.InputBegan:Connect(function(input)
			if input.KeyCode == Enum.KeyCode.F4 then
				if not gorp_enabled then
					client.enabled(true)
					gorp_enabled = true
				else
					client.enabled(false)
					gorp_enabled = false
				end
			end
		end)
		print("started ecr registry on client")
	else
		print("started ecr registry on server")
	end

	return new_registry
end

return start
