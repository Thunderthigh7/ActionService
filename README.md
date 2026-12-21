# ActionService

I made ActionService for my Roblox framework so I can add shop purchases, crafting, and quest rewards without writing the same server checks for every button.

A RemoteEvent delivers the player’s request. I’d still have to check what they sent, whether their data is ready, and how often they can try again. **With ActionService, I register the action once, choose the checks, and give it a function to run.**

## Buying a sword

```lua
ActionService.Register(GameActions.Shop.BuyItem, {
	args = {{type = "string", maxLength = 32}},
	requireData = true,
	cooldown = Settings.cooldown,
	run = buyItem,
})
```

The [Buy button](Client/ShopController/Core/Methods.lua) sends `"IronSword"`. The server decides the price.

| Setting | What it does |
| --- | --- |
| `args` | Rejects anything other than an item ID string up to 32 characters long. |
| `requireData` | Stops the purchase if the player’s data hasn’t loaded. |
| `cooldown` | Limits each player to one purchase attempt every half second. |
| `run` | Calls my [buyItem function](Server/ShopService/Core/Methods.lua) once the checks pass. |

My shop checks ownership and funds, then charges the player and grants the sword together. ActionService sends the result back to the button. If I add crafting, I can reuse the checks and plug in my crafting function.

## A few more ways I use it

| I want to… | How I do it |
| --- | --- |
| Run a purchase from another server script with the same checks | `ActionService.Run(player, GameActions.Shop.BuyItem, nil, {"IronSword"})` |
| Check whether a temporary action is available | `ActionService.IsRegistered(actionName)` |
| Stop accepting new requests when an event ends | `ActionService.Unregister(actionName)` |

**I can also see why a purchase failed.** My Studio dashboard listens to `ActionService.OnCompleted` and shows who tried the action, how long it took, and why it was rejected. I don’t have to add logging to every shop.

[Shop settings](Server/ShopService/Config/Settings.lua) · [Shared action name](Shared/GameActions.lua) · [How the HUD updates](https://github.com/Thunderthigh7/ReplicationService) · [My portfolio](https://thunderblox.dev/)

*This example uses my private framework. The shop code is included here.*
