--[[
    Methods

        Lets a player buy a permanent item once using their saved coins.
    -
--]]

--============================--
--          SERVICES          --
--============================--
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

--========================--
--      DEPENDENCIES      --
--========================--
local framework = ServerScriptService.Server.Services.Framework
local ActionService = require(framework.Core.ActionService.API)
local PlayerDataService = require(framework.GameSetup.PlayerDataService.API)
local GameActions = require(ReplicatedStorage.SharedScripts.Config.GameActions)
local Settings = require(script.Parent.Parent.Config.Settings)

--===========================--
--          HELPERS          --
--===========================--

local function buyItem(context, itemId: string)
	local price = Settings.prices[itemId]
	if not price then
		return false, "That item isn't for sale."
	end

	-- Check the same profile copy that receives the sword and pays for it.
	local ok, reason = PlayerDataService.Transaction(context.player, function(data)
		if data.OwnedItems[itemId] then
			return false, "ALREADY_OWNED"
		end

		if data.Coins < price then
			return false, "INSUFFICIENT_COINS"
		end

		data.Coins -= price
		data.OwnedItems[itemId] = true
		return true
	end)

	if not ok then
		if reason == "ALREADY_OWNED" then
			return false, "You already own this item."
		elseif reason == "INSUFFICIENT_COINS" then
			return false, "You don't have enough coins."
		end

		return false, "Couldn't complete your purchase."
	end

	return true, {itemId = itemId}
end

--============================--
--         PUBLIC API         --
--============================--
local Methods = {}

--- Registers the purchase once during server initialization.
--- @return nil
function Methods.Init()
	local ok, reason = ActionService.Register(GameActions.Shop.BuyItem, {
		args = {{type = "string", maxLength = 32}},
		requireData = true,
		includeDataSnapshot = false,
		cooldown = Settings.cooldown,
		run = buyItem,
	})

	if not ok then
		warn(reason)
	end
end

return Methods
