--[[
    LX_CoopFixes - nucleo (global LXCF).

    1) Que arreglos estan encendidos. Todos arrancan asi; LXCF_Options.lua pone lo que elija el jugador.
       Los de Java se le pasan a Fixes.java con el mismo nombre.
    2) Cargador de parches de texto para los archivos de OTROS mods (ver LXCF_Patch.lua).
    3) Mitad de pantalla de cada jugador.
]]

LXCF = LXCF or {}

LXCF.on = {
    -- Java
    vehicle = true, aim = true, firstPlayer = true, outline = true, mapFog = true,
    mannequins = true, tree = true, lunge = true, nullTexture = true,
    -- Lua
    menus = true, dialogs = true, inventoryPad = true, lifestyle = true, lockpicking = true,
}

require("LXCF_Patch").install(LXCF, require("LXCF_Target"), "LoadPatched")

function LXCF.javaLoaded()
    return type(lxcf_isLoaded) == "function"
end

-- El contorno de los jugadores 2 a 4 ya sale del juego mismo (OtherPlayers.java): Coop Melee Outline
-- haria lo mismo recorriendo todos los zombis de la celda.
function LXCF.nativeOutline()
    if not LXCF.javaLoaded() then return false end
    LXCF.log("contorno de blancos propio del juego para los jugadores 2 a 4: Coop Melee Outline no hace falta")
    return true
end

-- Mitad de pantalla de un jugador: izquierda, arriba, ancho, alto. Sin jugador, la ventana entera.
-- Fuera de pantalla dividida es lo mismo.
function LXCF.viewport(n)
    if type(n) ~= "number" or n < 0 or n > 3 then
        return 0, 0, getCore():getScreenWidth(), getCore():getScreenHeight()
    end
    return getPlayerScreenLeft(n), getPlayerScreenTop(n), getPlayerScreenWidth(n), getPlayerScreenHeight(n)
end
