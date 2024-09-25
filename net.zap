opt server_output = "./src/shared/network/Server.luau"
opt client_output = "./src/shared/network/Client.luau"
opt casing = "snake_case"

event player_loaded = {
	from: Client,
	type: Reliable,
	call: SingleAsync,
}

event start_world_on_client = {
	from: Server,
	type: Reliable,
	call: SingleAsync,
}

event create_player_on_client = {
	from: Server,
	type: Reliable,
	call: SingleAsync,
	data: struct {
		id: unknown
	}
}

event create_character_on_client = {
	from: Server,
	type: Reliable,
	call: SingleAsync,
	data: struct {
		id: unknown
	}
}

--network replication
event initial_item_replication = {
	from: Server,
	type: Reliable,
	call: SingleAsync,
	data: struct {
        items: unknown 
    },
}

event item_replication = {
	from: Server,
	type: Reliable,
	call: SingleAsync,
	data: struct {
        payload: unknown 
    },
}

event player_replication = {
	from: Server,
	type: Reliable,
	call: SingleAsync,
	data: struct {
        payload: unknown 
    },
}

event character_replication = {
	from: Server,
	type: Reliable,
	call: SingleAsync,
	data: struct {
        payload: unknown 
    },
}

--character
event loot_item = {
	from: Client,
	type: Reliable,
	call: SingleAsync,
	data: struct {
        item: unknown 
    },
}

event drop_item = {
	from: Client,
	type: Reliable,
	call: SingleAsync,
	data: struct {
        item: unknown 
    },
}

event equip_item = {
	from: Client,
	type: Reliable,
	call: SingleAsync,
	data: struct {
        item: unknown 
    },
}

event holster_item = {
	from: Client,
	type: Reliable,
	call: SingleAsync,
	data: struct {
        item: unknown 
    },
}


event character_sprint_update = {
	from: Client,
	type: Reliable,
	call: SingleAsync,
	data: struct {
        payload: unknown 
    },
}

event character_crouch_update = {
	from: Client,
	type: Reliable,
	call: SingleAsync,
	data: struct {
        payload: unknown 
    },
}

event character_action_update = {
	from: Client,
	type: Reliable,
	call: SingleAsync,
	data: struct {
        payload: unknown 
    },
}

--char animation
event character_update_look = {
	from: Client,
	type: Unreliable,
	call: SingleAsync,
	data: struct {
		id: u32,
        angle: AlignedCFrame,
    },
}
--TODO: make it into number again?
event character_send_look_data = {
	from: Server,
	type: Unreliable,
	call: SingleAsync,
	data: struct {
		id: u32,
        angle: AlignedCFrame,
    },
}


