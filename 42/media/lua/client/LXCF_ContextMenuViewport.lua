--[[
    LX_CoopFixes - los menus contextuales se quedan en la mitad del jugador.

    ISContextMenu.lua del juego no tiene UNA SOLA referencia al viewport del
    jugador: mide y recorta todo contra la ventana ENTERA. En pantalla dividida
    eso rompe tres cosas:

      1. calcHeight() decide cuantas opciones entran y si hace falta scroll
         usando getScreenHeight(). Con division horizontal cada jugador tiene
         la mitad de alto, asi que un menu largo se derrama en la del otro.
      2. El submenu se pasa a la izquierda solo si choca con el borde DERECHO
         DE LA VENTANA. Para el jugador 1 (mitad izquierda) eso nunca pasa, asi
         que sus submenus invaden la mitad del jugador 2 en lugar de plegarse.
      3. Nada reubica el menu si se abre cerca del borde de su mitad.

    Esto nos pega mas que a nadie: LX Split-Screen Quick Build genera menus
    largos y con submenus profundos, que es el peor caso posible.

    Fuera de pantalla dividida no hace nada: quien juega solo corre el codigo
    del juego. No se reemplaza ninguna funcion: se envuelven.
]]

if ISContextMenu == nil or ISContextMenu.lxcfViewportPatched then return end
ISContextMenu.lxcfViewportPatched = true
require "LXCF_Core"

local function active()
    return LXCF.on.menus and getNumActivePlayers() > 1
end

-- Mete un rectangulo dentro de [lo, lo+span]. Si no entra, pega al borde lo.
local function fitInto(v, size, lo, span)
    return math.max(lo, math.min(v, lo + span - size))
end

-- =====================================================================
-- 1. El menu se mide contra la mitad del jugador, no contra la ventana
-- =====================================================================
-- Igual que el original salvo la altura disponible, y una guarda que no tiene: con una mitad
-- muy baja numVisibleItems podia dar 0 y dejar un menu de alto cero.

local origCalcHeight = ISContextMenu.calcHeight

function ISContextMenu:calcHeight()
    if not active() then return origCalcHeight(self) end
    local _, _, _, available = LXCF.viewport(self.player)
    local itemsHgt = (self.numOptions - 1) * self.itemHgt
    if itemsHgt + self.padTopBottom * 2 > available then
        local usable = available - self.padTopBottom * 2 - self.scrollIndicatorHgt * 2
        self.scrollAreaHeight = math.max(1, math.floor(usable / self.itemHgt)) * self.itemHgt
        self:setHeight(self.scrollAreaHeight + self.padTopBottom * 2 + self.scrollIndicatorHgt * 2)
    else
        self.scrollAreaHeight = itemsHgt
        self:setHeight(itemsHgt + self.padTopBottom * 2)
    end
    self:setScrollHeight(itemsHgt)
end

-- =====================================================================
-- 2. El menu no se sale de su mitad
-- =====================================================================

local origPrerender = ISContextMenu.prerender

function ISContextMenu:prerender()
    if active() then
        local l, t, w, h = LXCF.viewport(self.player)
        local x, y = self:getX(), self:getY()
        local nx, ny = fitInto(x, self:getWidth(), l, w), fitInto(y, self:getHeight(), t, h)
        if nx ~= x then self:setX(nx) end
        if ny ~= y then self:setY(ny) end
    end
    origPrerender(self)
end

-- =====================================================================
-- 3. El submenu se pliega contra SU mitad, no contra la ventana
-- =====================================================================
-- El juego decide la X del submenu dentro de render(), o sea cada frame, asi que la correccion va
-- DESPUES. self.subMenu es el unico que render() pudo haber puesto (el de la opcion resaltada):
-- no hace falta recorrer las opciones.

local origRender = ISContextMenu.render

function ISContextMenu:render()
    origRender(self)
    local sub = self.subMenu
    if not sub or not active() or not sub:isVisible() then return end
    local l, _, w = LXCF.viewport(self.player)
    local x, width = sub:getX(), sub:getWidth()
    if x + width > l + w then x = self:getX() - width - 1 end -- no entra a la derecha: del otro lado
    x = math.max(l, x)                                         -- tampoco a la izquierda: al borde
    if x ~= sub:getX() then sub:setX(x) end
end
