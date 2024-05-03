opt server_output = "./src/shared/network/Server.luau"
opt client_output = "./src/shared/network/Client.luau"
opt casing = "snake_case"

event player_loaded = {
	from: Client,
	type: Reliable,
	call: SingleAsync,
}