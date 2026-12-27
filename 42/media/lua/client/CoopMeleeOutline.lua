-- LX_CoopFixes: reemplaza CoopMeleeOutline.lua de "Coop Melee Outline" por un cargador que lee
-- el ORIGINAL instalado y le aplica estos parches en memoria. Si ese mod no esta activo, no hace nada.
--
-- El original recorre TODOS los zombis de la celda en cada cuadro, con tres llamadas protegidas
-- por zombi: con una horda es trabajo constante para marcar uno o dos. Ademas pinta y borra el
-- contorno en las dos pantallas, y al borrar se lleva el que el juego le puso al jugador 1.
require "LXCF_Patcher"

LXCF.LoadPatched("CoopMeleeOutline", "media/lua/client/CoopMeleeOutline.lua", {
    {
        id = "contorno_solo_en_su_mitad",
        count = 1,
        find = [==[
        z:setOutlineHighlight(true)
        z:setOutlineHighlightCol(OUTLINE_R, OUTLINE_G, OUTLINE_B, OUTLINE_A)
]==],
        repl = [==[
        z:setOutlineHighlight(1, true)
        z:setOutlineHighlightCol(1, OUTLINE_R, OUTLINE_G, OUTLINE_B, OUTLINE_A)
]==],
    },
    {
        id = "no_borrar_el_del_jugador1",
        count = 1,
        find = [==[
        z:setOutlineHighlight(false)
]==],
        repl = [==[
        z:setOutlineHighlight(1, false)
]==],
    },
    {
        id = "buscar_15_veces_por_segundo",
        count = 1,
        find = [==[
local function UpdatePlayer2MeleeOutline()
]==],
        repl = [==[
local lxcfNext = 0
local function UpdatePlayer2MeleeOutline()
    -- (LX) entre busqueda y busqueda solo se mantiene el contorno de los ya elegidos
    local lxcfNow = getTimestampMs()
    if lxcfNow < lxcfNext then
        for z, _ in pairs(lastOutlinedZombies) do setOutline(z) end
        return
    end
    lxcfNext = lxcfNow + 66
]==],
    },
    {
        id = "distancia_antes_que_nada",
        count = 1,
        find = [==[
        if isValidZombie(z) then
            local zx, zy = getPos(z)

            if zx and zy then
]==],
        repl = [==[
        local zx, zy = z:getX(), z:getY()
        if math.abs(zx - px) <= maxRange and math.abs(zy - py) <= maxRange and isValidZombie(z) then
            if zx and zy then
]==],
    },
})
