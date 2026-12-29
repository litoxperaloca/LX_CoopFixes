-- LX_CoopFixes: lee el ORIGINAL de Coop Melee Outline instalado
-- (media/lua/client/CoopMeleeOutline.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_coopfixes.py: no editar a mano.
require "LXCF_Core"
if LXCF.nativeOutline() then return end

LXCF.LoadPatched("CoopMeleeOutline", "media/lua/client/CoopMeleeOutline.lua", {
    {
        id = "contorno_solo_en_su_mitad",
        count = 1,
        find = [=[

        z:setOutlineHighlight(true)
        z:setOutlineHighlightCol(OUTLINE_R, OUTLINE_G, OUTLINE_B, OUTLINE_A)
]=],
        repl = [=[

        z:setOutlineHighlight(1, true)
        z:setOutlineHighlightCol(1, OUTLINE_R, OUTLINE_G, OUTLINE_B, OUTLINE_A)
]=],
    },
    {
        id = "no_borrar_el_del_jugador1",
        count = 1,
        find = [=[
        z:setOutlineHighlight(false)
]=],
        repl = [=[
        z:setOutlineHighlight(1, false)
]=],
    },
    {
        id = "buscar_15_veces_por_segundo",
        count = 1,
        find = [=[
local function UpdatePlayer2MeleeOutline()
]=],
        repl = [=[
local lxcfNext = 0
local function UpdatePlayer2MeleeOutline()
    -- (LX) entre busqueda y busqueda solo se mantiene el contorno de los ya elegidos
    local lxcfNow = getTimestampMs()
    if lxcfNow < lxcfNext then
        for z, _ in pairs(lastOutlinedZombies) do setOutline(z) end
        return
    end
    lxcfNext = lxcfNow + 66
]=],
    },
    {
        id = "distancia_antes_que_nada",
        count = 1,
        find = [=[
        if isValidZombie(z) then
            local zx, zy = getPos(z)

            if zx and zy then
]=],
        repl = [=[
        local zx, zy = z:getX(), z:getY()
        if math.abs(zx - px) <= maxRange and math.abs(zy - py) <= maxRange and isValidZombie(z) then
            if zx and zy then
]=],
    },
})
