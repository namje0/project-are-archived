--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SHARED = ReplicatedStorage.Shared
local PACKAGES = SHARED.Packages
local ECR = require(PACKAGES.ecr)

export type SystemContainer = { system: any, event: "renderstepped" | "stepped" | "heartbeat", priority: number? }
export type System = (ECR.Registry, number) -> ()
export type StatefulSystem = (ECR.Registry) -> (number) -> ()

return nil
