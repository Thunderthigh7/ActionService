# ActionService

ActionService is a server-side library I made for my Roblox framework. I use it for things like buying items, crafting, and claiming rewards so I don’t have to set up a RemoteEvent and write the same checks for every feature.

**I register an action once, tell it what to check, and give it a function to run.**

```lua
-- Register this once when the shop initializes.
ActionService.Register(GameActions.Shop.BuyItem, {
    args = {{type = "string", maxLength = 32}},
    requireData = true,
    includeDataSnapshot = false,
    cooldown = Settings.cooldown,
    run = buyItem,
})
```

When a player clicks Buy, the [button](Client/ShopController/Core/Methods.lua) sends the item ID, `"IronSword"`. A RemoteEvent on its own would just deliver the request. Here’s what ActionService does before my shop code runs.

| Setting | What it does here |
| --- | --- |
| `args` | Checks that the item ID is a string up to 32 characters long. |
| `requireData` | Rejects the request if the player’s data hasn’t loaded. |
| `includeDataSnapshot` | Skips an extra copy of the profile because the shop reads it inside a transaction. |
| `cooldown` | Makes each player wait half a second between purchase attempts. |
| `run` | Calls `buyItem` with the player’s context and item ID once the checks pass. |

My [shop function](Server/ShopService/Core/Methods.lua) decides what’s for sale, what it costs, and whether the player can buy it. ActionService sends the result back to the button.

If I add crafting tomorrow, I can reuse those checks, change the cooldown, and set `run` to `craftItem`. All I have to write on the server is the recipe logic and the registration.

[Shop settings](Server/ShopService/Config/Settings.lua) · [Shared action name](Shared/GameActions.lua) · [How the HUD updates](https://github.com/Thunderthigh7/ReplicationService) · [My portfolio](https://thunderblox.dev/)

*This example uses my private framework. The shop code is included here.*
