--!strict
local ECR = require("@packages/ecr")

export type SystemContainer = { system: any, event: "renderstepped" | "stepped" | "heartbeat", priority: number? }
export type System = (ECR.Registry, number) -> ()
export type StatefulSystem = (ECR.Registry) -> (number) -> ()

return nil
