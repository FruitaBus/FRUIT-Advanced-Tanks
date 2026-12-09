-- Additive command definition; loaded by Zero-K's stock modCommandsDefs.lua.
return {
 name = "FRUIT_REDOUBT_GROUNDING",
 cmdID = 39861,
 commandType = CMDTYPE.ICON,
 isState = false,
 isInstant = true,
 humanName = "Grounding Protocol",
 actionName = "fruitground",
 image = "LuaUI/Images/commands/fruit/grounding.png",
 onCommandMenuByDefault = true,
 position = {pos = 7, priority = 0.1},
 tooltip = "Deploy or retract stabilizers in 8 seconds. Grounded mode locks movement and enables both siege cannons (range 350-1500). Alt+G.",
}
