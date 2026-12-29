--[[
    LX_CoopFixes - Lifestyle: el menu contextual ya no se rompe para el segundo jugador.

    Lifestyle prepara los datos de necesidades (LSMoodles) cuando se crea un personaje, pero ignora
    QUE personaje se creo: usa getPlayer(). Al entrar el jugador 2 vuelve a preparar al 1, y el 2 se
    queda sin la tabla. Desde ahi, cada vez que abre el menu contextual salta
    "attempted index: BladderNeed of non-table: null" y el menu queda cortado.

    Aca se llama a la misma funcion de Lifestyle, para el jugador que corresponde. Sin Lifestyle
    no hace nada. Las necesidades del segundo jugador siguen sin avanzar: eso es otro arreglo.
]]

require "LXCF_Core"

local function prepare(player)
    if not LXCF.on.lifestyle or type(LSMoodleManager) ~= "table" or type(LSMoodleManager.init) ~= "function" then return end
    if player == nil or player:isDead() or player:getModData().LSMoodles ~= nil then return end
    local ok, err = pcall(LSMoodleManager.init, player)
    if ok then
        print("[LX_CoopFixes] Lifestyle: necesidades preparadas para el jugador " .. (player:getPlayerNum() + 1))
    else
        print("[LX_CoopFixes] Lifestyle: " .. tostring(err))
    end
end

local function prepareAll()
    for i = 0, 3 do prepare(getSpecificPlayer(i)) end
end

Events.OnCreatePlayer.Add(function(_, player) prepare(player) end)
Events.EveryOneMinute.Add(prepareAll) -- por si otro mod borra la tabla o cambia el orden de carga
