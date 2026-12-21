# ActionService

**When I build a shop, I want to spend my time on what players can buy and what it costs.**

Without ActionService, I'd wire up the request and response, validate the arguments, check that player data is loaded, and track cooldowns. I'd need most of that again for crafting or claiming a quest reward.

I built ActionService so I can pick the checks each action needs in one place and get straight to the gameplay code.

**The player clicks Buy. What does the client send?** Just `"IronSword"`. The server already knows who's asking and what the sword costs.

```lua
ActionService.Register(GameActions.Shop.BuyItem, {
	args = {{type = "string", maxLength = 32}},
	requireData = true,
	includeDataSnapshot = false,
	cooldown = Settings.cooldown,
	run = buyItem,
})
```

The framework checks the item ID is a short string, requires loaded data, and applies a half-second cooldown. I skip the extra profile copy because the shop reads the balance inside the transaction.

The [shop handler](Server/ShopService/Core/Methods.lua) checks the [server price](Server/ShopService/Config/Settings.lua), ownership, and funds. It charges the player and grants the sword in the same profile update. **The cooldown slows down clicks. The ownership check prevents a second charge even after the cooldown ends.**

| Try it | Result |
| --- | --- |
| Buy with 150 coins | 50 coins left and one Iron Sword |
| Click again immediately | The cooldown blocks the request |
| Buy again after the cooldown | Already owned. No second charge. |
| Try with 80 coins and no sword | The balance stays at 80 |
| Send an unknown item ID | The shop rejects it |

The [buy button](Client/ShopController/Core/Methods.lua) uses the result to show a message. It never subtracts coins locally. [See how the HUD gets the updated balance](https://github.com/Thunderthigh7/ReplicationService).

### What changes when the game grows?

For another permanent item, I add its price and point its button at the same action with a different ID. For crafting, I register a new action and write the ingredient checks. Both use the same request handling, so a fix to how I validate arguments applies across the game.

### About this sample

This [shop action](Shared/GameActions.lua) requires my private Roblox framework, a profile with `Coins` and `OwnedItems`, and a persistent shop screen. The transaction updates the active profile. Saving it to storage is a separate step.

[My portfolio](https://thunderblox.dev/)
