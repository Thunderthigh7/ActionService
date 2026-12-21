--[[
    Methods

        Sends the selected item ID to the server and displays the result.
    -
--]]

--============================--
--          SERVICES          --
--============================--
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

--========================--
--      DEPENDENCIES      --
--========================--
local ActionController = require(ReplicatedStorage.Client.Controllers.Framework.ActionController.API)
local GameActions = require(ReplicatedStorage.SharedScripts.Config.GameActions)

--============================--
--         PUBLIC API         --
--============================--
local Methods = {}

--- Connects the sword button after the shop appears in PlayerGui.
--- @return nil
function Methods.Start()
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local shop = playerGui:WaitForChild("Shop")
	local button = shop:WaitForChild("BuySword")
	local status = shop:WaitForChild("Status")

	button.Activated:Connect(function()
		ActionController.RunAsync(GameActions.Shop.BuyItem, function(ok, result)
			if ok then
				status.Text = "Iron Sword purchased!"
			else
				status.Text = result.message or "Try again in a moment."
			end
		end, "IronSword")
	end)
end

return Methods
