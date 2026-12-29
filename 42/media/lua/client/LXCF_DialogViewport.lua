--[[
    LX_CoopFixes - los dialogos largos se quedan en la mitad del jugador.

    Importante: B42.21 YA arregla esto en ISModalDialog y en ISTextBox, que
    centran usando getPlayerScreenLeft/Top. No hay nada que replicar ahi, y
    pisarlo seria empeorarlo.

    Queda un resto en ISModalRichText (el dialogo de texto largo con scroll:
    avisos del servidor, textos de mods). Ese SI centra bien al crearse, pero
    su update() vuelve a medirse cada frame contra la ventana entera:

        local maxHeight = getCore():getScreenHeight() - 40
        ...
        self:setY(20)

    O sea: crece hasta el alto de la VENTANA y, si se pasa, se pega a y=20,
    que es el borde superior de la ventana - la mitad del jugador 1. Con
    division horizontal, un dialogo largo del jugador 2 se le va a la pantalla
    del otro apenas crece.

    En pantalla dividida se corre el mismo update() con la altura disponible y
    el tope vertical de la mitad del jugador. Jugando solo corre el original.
]]

if ISModalRichText == nil or ISModalRichText.lxcfViewportPatched then return end
ISModalRichText.lxcfViewportPatched = true
require "LXCF_Core"

-- En el juego es una variable local de ese archivo. Hasta la 1.4 se leia como global: valia nil, el arreglo
-- fallaba en cada cuadro y quedaba siempre el comportamiento original.
local FONT_HGT_SMALL = getTextManager():getFontHeight(UIFont.Small)

local origUpdate = ISModalRichText.update

function ISModalRichText:update()
    if not LXCF.on.dialogs or getNumActivePlayers() < 2 then return origUpdate(self) end
    ISPanelJoypad.update(self)
    local btnHgt = math.max(25, FONT_HGT_SMALL + 3 * 2)

    -- lo unico que cambia respecto del original: la mitad, no la ventana
    local _, top, _, available = LXCF.viewport(self.player)
    local maxHeight, topY = available - 40, top + 20

    local minHeight = math.min(self.chatText:getScrollHeight() + btnHgt + 10, maxHeight)
    if self:getHeight() < minHeight then
        local dh = minHeight - self:getHeight()
        self:setHeight(minHeight)
        self:ignoreHeightChange()
        self:setY(math.max(self:getY() - dh / 2, topY))
        self:updateButtons()
    elseif self:getHeight() > maxHeight then
        self:setHeight(maxHeight)
        self:ignoreHeightChange()
        self:setY(topY)
        self:updateButtons()
    end
    self.chatText:setHeight(self.height - btnHgt - 10)
    self.chatText:updateScrollbars()
    if self.alwaysOnTop then self:bringToTop() end
end
