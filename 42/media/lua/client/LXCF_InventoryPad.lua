--[[
    LX_CoopFixes - la cruceta en el inventario no pierde la primera pulsacion.

    ISInventoryPage:onJoypadDirUp/Down resta o suma sobre inventoryPane.joyselection, que es nil
    hasta que el panel se redibuja con el mando. Si se aprieta la cruceta antes, el juego tira
    "__sub not defined for operands" y esa pulsacion no hace nada. Se arranca en la primera fila,
    que es el valor que el propio panel pone al redibujarse.

    No se reemplaza la funcion del juego: se envuelve.
]]

if ISInventoryPage == nil or ISInventoryPage.lxcfPadPatched then return end
ISInventoryPage.lxcfPadPatched = true
require "LXCF_Core"

for _, name in ipairs({ "onJoypadDirUp", "onJoypadDirDown" }) do
    local original = ISInventoryPage[name]
    if original then
        ISInventoryPage[name] = function(self, joypadData)
            local pane = self.inventoryPane
            if LXCF.on.inventoryPad and pane and pane.joyselection == nil then pane.joyselection = 0 end
            return original(self, joypadData)
        end
    end
end
