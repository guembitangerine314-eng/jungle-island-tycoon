# Roblox build

The Luau source of the Roblox version. The web prototype in the repo root is the design reference; nothing here is converted from it.

- `src/Shared` goes in ReplicatedStorage.Shared (ModuleScripts)
- `src/Server` goes in ServerScriptService.Server (`GameServer.server.luau` is a Script, the rest are ModuleScripts)
- `src/Client` goes in StarterPlayer.StarterPlayerScripts (LocalScripts)
- `src/Tools` are run once in Studio's Edit mode
- `test` runs with the plain `luau` command line tool: `luau test/odds_test.luau`
