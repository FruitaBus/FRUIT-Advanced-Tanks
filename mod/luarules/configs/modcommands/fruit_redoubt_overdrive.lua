-- Additive command definition; loaded by Zero-K's stock modCommandsDefs.lua.
return {
 name = "FRUIT_REDOUBT_OVERDRIVE",
 cmdID = 39862,
 commandType = CMDTYPE.ICON_UNIT_OR_MAP,
 isState = false,
 isInstant = false,
 humanName = "Overdrive Barrage",
 actionName = "fruitoverdrive",
 cursor = "Attack",
 image = "LuaUI/Images/commands/fruit/overdrive.png",
 onCommandMenuByDefault = true,
 position = {pos = 8, priority = 0.1},
 tooltip = "Select a target at range 200-580. Brace 2s, four rapid twin-cannon volleys, 750 damage per shell (8s maximum), recover 2s, cooldown 120s. Mobile only. Alt+B.",
}
