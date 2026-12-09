-- Additive command registration; do not override shared Zero-K UI configuration.
return {
 name = "FRUIT_REDOUBT_ROCKET", cmdID = 39863,
 commandType = CMDTYPE.ICON_MAP, isState = false, isInstant = false,
 humanName = "Pocket Merlin", actionName = "fruitrocket", cursor = "Attack",
 image = "LuaUI/Images/commands/fruit/rocket.png", onCommandMenuByDefault = true,
 position = {pos = 9, priority = 0.1},
 tooltip = "Pocket Merlin: target ground at range 200-1050, brace 2.5s, launch eight rockets, recover 1.5s, 75s cooldown. Mobile only. Alt+R.",
}
