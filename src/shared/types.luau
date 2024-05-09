--!strict
local ECR = require("@packages/ecr")

export type SystemContainer = {
	system: { System | StatefulSystem },
	event: "renderstepped" | "stepped" | "heartbeat",
	priority: number | nil,
}
export type System = (ECR.Registry, number) -> ()
export type StatefulSystem = (ECR.Registry) -> (number) -> ()

return nil
