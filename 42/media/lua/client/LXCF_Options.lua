--[[
    LX_CoopFixes - opciones (Menu principal -> Opciones -> MODS -> "LX Coop Fixes").
    Un interruptor por arreglo, todos encendidos de fabrica: sirven para descartar cual molesta si
    otro mod toca lo mismo.
]]

require "LXCF_Core"

local function noJava()
    if LXCF.javaLoaded() then return {} end
    return { getText("UI_LXCF_no_java") }
end
require("LXCF_Notice").register(noJava)

if not PZAPI or not PZAPI.ModOptions then return end

local opts = PZAPI.ModOptions:create("LXCoopFixes", getText("UI_LXCF_name"))
if not LXCF.javaLoaded() then opts:addDescription(getText("UI_LXCF_no_java")) end
opts:addDescription(getText("UI_LXCF_desc"))

local ticks = {}
for _, section in ipairs({
    { "split", "aim", "outline", "firstPlayer", "menus", "dialogs", "inventoryPad", "mapFog" },
    { "game", "mannequins", "vehicle", "tree", "lunge", "nullTexture" },
    { "mods", "lifestyle", "lockpicking" },
}) do
    opts:addTitle(getText("UI_LXCF_section_" .. section[1]))
    for i = 2, #section do
        local name = section[i]
        ticks[name] = opts:addTickBox(name, getText("UI_LXCF_" .. name), true, getText("UI_LXCF_" .. name .. "_tip"))
    end
end

opts.apply = function()
    local off = {}
    for name, tick in pairs(ticks) do
        local on = tick:getValue() == true
        LXCF.on[name] = on
        if not on then off[#off + 1] = name end
        if LXCF.javaLoaded() then lxcf_set(name, on) end -- los que son de Lua, Java los ignora
    end
    -- Coop Melee Outline marca los blancos aunque la opcion del juego este apagada: quien lo tiene lo quiere siempre
    if LXCF.javaLoaded() then lxcf_set("outlineAlways", LXCF.isTargetActive("CoopMeleeOutline")) end
    if #off > 0 then LXCF.log("arreglos apagados en las opciones: " .. table.concat(off, ", ")) end
end

-- PZAPI no llama apply() al cargar: lo forzamos al entrar al menu y al iniciar partida.
Events.OnMainMenuEnter.Add(function() opts:apply() end)
Events.OnGameStart.Add(function() opts:apply() end)
