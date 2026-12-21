# ActionService

I built ActionService so I can register a gameplay action once and reuse the same request checks across my Roblox games. Here's how I use it for a shop.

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

The framework checks the argument, makes sure the player's data is loaded, and applies a half-second cooldown. I skip the extra snapshot because the shop checks the balance inside the transaction.

The [shop handler](Server/ShopService/Core/Methods.lua) looks up the [server price](Server/ShopService/Config/Settings.lua), checks ownership and funds, then deducts the coins and grants the sword in the same profile update.

| Try it | Result |
| --- | --- |
| Buy with 150 coins | 50 coins left and one Iron Sword |
| Click again immediately | The cooldown blocks the request |
| Buy again after the cooldown | Already owned. No second charge. |
| Try with 80 coins and no sword | The balance stays at 80 |
| Send an unknown item ID | The shop rejects it |

The [buy button](Client/ShopController/Core/Methods.lua) uses the result to show a message. It never subtracts coins locally. [See how the HUD gets the updated balance](https://github.com/Thunderthigh7/ReplicationService).

### About this sample

This is one example of how I use my private framework. It includes the [shared action name](Shared/GameActions.lua), shop settings, registration, and client call. The framework supplies the action and data services, lifecycle, and networking. This example assumes a profile with `Coins` and an `OwnedItems` map, plus a persistent shop screen with a buy button and status label. A successful transaction updates the active profile. Saving it to storage is a separate step.

[My portfolio](https://thunderblox.dev/)
