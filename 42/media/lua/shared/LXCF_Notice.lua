--[[
    LXCF_Notice - aviso en pantalla al empezar la partida, uno solo para todos los mods LX.
    COPIA de _claude_work/comun/LXNotice.lua (la escribe scripts/comun.py): no editar aca.

    Cada mod registra una funcion que devuelve la lista de textos a mostrar (vacia = todo bien).
    El primero que carga engancha el evento y junta lo de todos en un solo cartel.
]]

local Notice = {}

LX_NOTICES = LX_NOTICES or {}

local TEXTS = {
    en = { title = "LX mods: heads-up", foot = "Details in console.txt. Click to close." },
    es = { title = "Mods LX: para tener en cuenta", foot = "El detalle está en console.txt. Clic para cerrar." },
    ru = { title = "Моды LX: обратите внимание", foot = "Подробности в console.txt. Щёлкните, чтобы закрыть." },
}

-- "en", "es" o "ru".
function Notice.language()
    local ok, name = pcall(function() return Translator.getLanguage():name() end)
    name = ok and tostring(name) or "EN"
    if name == "ES" or name == "AR" then return "es" end
    return name == "RU" and "ru" or "en"
end

local SECONDS, WIDTH, PAD = 25, 520, 12

local function wrap(text, font, width)
    local lines, line = {}, ""
    for word in string.gmatch(text, "%S+") do
        local longer = line == "" and word or line .. " " .. word
        if line ~= "" and getTextManager():MeasureStringX(font, longer) > width then
            lines[#lines + 1] = line
            line = word
        else
            line = longer
        end
    end
    lines[#lines + 1] = line
    return lines
end

-- Cartel arriba en la mitad del jugador 1. Se va solo a los 25 segundos o con un clic.
function Notice.show(messages)
    local t, font = TEXTS[Notice.language()], UIFont.Small
    local width = math.min(WIDTH, getPlayerScreenWidth(0) - 40)
    local rows = { t.title }
    for _, message in ipairs(messages) do
        for _, line in ipairs(wrap(message, font, width - PAD * 2)) do rows[#rows + 1] = line end
    end
    rows[#rows + 1] = t.foot
    local step = getTextManager():getFontHeight(font) + 3
    local panel = ISPanel:new(getPlayerScreenLeft(0) + (getPlayerScreenWidth(0) - width) / 2,
        getPlayerScreenTop(0) + 40, width, #rows * step + PAD * 2)
    panel.backgroundColor = { r = 0, g = 0, b = 0, a = 0.85 }
    panel.borderColor = { r = 0.9, g = 0.65, b = 0.2, a = 0.9 }
    panel.lxRows = rows
    local untilMs = getTimestampMs() + SECONDS * 1000
    panel.render = function(self)
        ISPanel.render(self)
        for i, row in ipairs(rows) do
            local y = PAD + (i - 1) * step
            if i == 1 then
                self:drawText(row, PAD, y, 1, 0.75, 0.3, 1, font)
            else
                local shade = i == #rows and 0.6 or 1
                self:drawText(row, PAD, y, shade, shade, shade, 1, font)
            end
        end
        if getTimestampMs() > untilMs then self:removeFromUIManager() end
    end
    panel.onMouseUp = function(self) self:removeFromUIManager() end
    panel:initialise()
    panel:addToUIManager()
    return panel
end

local function onGameStart()
    local all = {}
    for _, review in ipairs(LX_NOTICES) do
        for _, message in ipairs(review()) do all[#all + 1] = message end
    end
    if #all > 0 then Notice.show(all) end
end

function Notice.register(review)
    if isServer and isServer() then return end
    if #LX_NOTICES == 0 then Events.OnGameStart.Add(onGameStart) end
    LX_NOTICES[#LX_NOTICES + 1] = review
end

return Notice
