# Loot the Jungle (Roblox build)

The Luau source and the art of the Roblox version. The web prototype in the repo root is the design reference; the island's terrain is baked from it.

## What is where

| Folder | Goes to | What |
|---|---|---|
| `src/Shared` | `ReplicatedStorage.Shared` | ModuleScripts: game data, odds, models, UI kit |
| `src/Server` | `ServerScriptService.Server` | `GameServer.server.luau` is a Script, the rest are ModuleScripts |
| `src/Client` | `StarterPlayer.StarterPlayerScripts` | LocalScripts |
| `src/First` | `ReplicatedFirst` | the loading screen |
| `src/Tools` | run in Studio's Edit mode | builders, tests, `Install`, `UploadArt` |
| `art/pack.txt` | `ServerStorage.MeshPack` | all 412 shapes, one zipped file |
| `art/make` | not in the game | the Python that makes the shapes: `python3 export.py` |
| `test` | not in the game | `luau test/odds_test.luau`, `luau test/economy_sim.luau` |

Install everything into the open place (Edit mode, command bar, HTTP requests allowed):

```lua
local root = "https://raw.githubusercontent.com/guembitangerine314-eng/jungle-island-tycoon/<commit>/roblox/"
loadstring(game:GetService("HttpService"):GetAsync(root .. "src/Tools/Install.luau"))(root)
```

## How the graphics work

- Every shape is made in code as triangles with painted corner colours. No textures to load, no toolbox models.
- The server keeps only plain blocks for walking and bumping into. The good-looking version is drawn on each player's device:
  `Client/Forest` (7,114 trees, four levels of detail), `Undergrowth` (grass, ferns, flowers round the camera), `Scenery` (camps, hub,
  temple, wreck, waterfall, volcano, far sea), `Life` (birds, butterflies, leaves, sun shafts), `Animals`.
- `Shared/Quality` follows the frame rate: three levels of detail, and as a last resort no shadows, bloom, sun rays or clouds.
- Animals, birds, flames and petals are moved only as often as you can see them move (`Shared/Eye`): every frame up close, a few
  times a second when small or behind the camera.
- Until the art is uploaded, the server builds the shapes from the pack each time it starts (`Server/MeshBuilder`, about 4 s).
  In a published place that needs Game Settings > Security > Allow Mesh / Image APIs, or run `Tools/UploadArt` once instead.

## How the interface works

- `Shared/UiKit` draws everything: bamboo panels, wooden signs, jelly buttons, icons. The pictures are one 1024 x 1024 sheet
  (`Shared/UiArt`, `UiArt1`), rendered by `art/make/ui` (`icons.js`, `icons.py`, `atlas.py`) and unpacked on each device.
- The screen stays empty on purpose: upgrades show at camp or when the guide points at them, health only when hurt.
- `Client/Controls`: mouse look (L or the wheel lets go, Left Alt while held), V first person, C zoom. The other keys are read
  next to their buttons in `Client/Hud`, `Map` and `Settings`; Settings lists them all.

## Rules the code keeps

- The server decides every result: odds, coins, purchases, damage. Clients only ask.
- Paid items never change odds without saying by how much. Nothing is offered for sale in the first five minutes.
- Prices on the buttons come from MarketplaceService.
- All text in the game is English, no emoji.

## Before release

1. Publish the place (private), set server size 8, avatar type R15, and allow Studio access to API services.
2. Run `Tools/UploadArt`.
3. Create the passes and products from `GameData.STORE` and put their ids there; set `GROUP_ID` if the game moves to a group.
   Make the five badges in `GameData.BADGES` the same way (five a day are free) and put their ids there.
4. Test saving, one real purchase of each kind, the all-server boards and invites with two accounts.
5. Maturity questionnaire, icon, three thumbnails, private servers.
