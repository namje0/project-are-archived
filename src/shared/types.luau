--!strict
--constants
local ECR = require("@packages/ecr")

export type Viewmodel = { viewmodel: Model?, camera_viewmodel: Model?, item_name: string? }
export type Inventory = { amount_of_items: number, items: { number } }
export type InventorySlots = { [number]: number }

export type SystemContainer = {
	system: { System | StatefulSystem },
	event: "renderstepped" | "stepped" | "heartbeat",
	priority: number | nil,
}
export type System = (ECR.Registry, number) -> ()
export type StatefulSystem = (ECR.Registry) -> (number) -> ()

return nil
