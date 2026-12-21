# ActionService

**I register a gameplay action once on the server. Any button that buys an item can call it by name.**

### Why I built this on top of RemoteEvents

A RemoteEvent delivers a message. It doesn't check whether the request makes sense or send a result back automatically. If I handle every event separately, it's easy to check for loaded data in the shop and forget that same check when I add crafting.

ActionService runs the checks I choose for each feature and returns the result to the caller.

### How I register a purchase

During server initialization, I link a [shared action name](Shared/GameActions.lua) to its rules and the function to run.

```lua
ActionService.Register(GameActions.Shop.BuyItem, {
	args = {{type = "string", maxLength = 32}},
	requireData = true,
	includeDataSnapshot = false,
	cooldown = Settings.cooldown,
	run = buyItem,
})
```

1. **The [button](Client/ShopController/Core/Methods.lua)** calls `RunAsync` with that name and `"IronSword"`. The player never supplies the price.
2. **ActionService** requires a string up to 32 characters, loaded player data, and a half-second cooldown between requests. A failed check stops the request before `buyItem` runs.
3. **The [shop](Server/ShopService/Core/Methods.lua)** looks up the [price](Server/ShopService/Config/Settings.lua) and checks ownership and funds inside the same transaction that charges the player and grants the sword. That's why I skip the extra data snapshot.
4. **The button** gets a result to display. [ReplicationService updates the HUD](https://github.com/Thunderthigh7/ReplicationService) from the server's balance.

**Why both checks matter** — Buy with 150 coins and you have 50 left. Click again immediately and the cooldown blocks it. Try again later and the shop sees you already own the sword. Either way, you only pay once.

### What changes when the game grows?

Another sword uses the same action with a different item ID and server price. Crafting gets its own action and ingredient checks. I reuse the validation, cooldown handling, and response code in both.

### About this sample

This example requires my private Roblox framework, a profile with `Coins` and `OwnedItems`, and a persistent shop screen. Saving the updated profile to storage is a separate step.

[My portfolio](https://thunderblox.dev/)
