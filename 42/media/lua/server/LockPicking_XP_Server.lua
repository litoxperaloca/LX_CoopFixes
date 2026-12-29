-- LX_CoopFixes: lee el ORIGINAL de Lock Picking Skill instalado
-- (media/lua/server/LockPicking_XP_Server.lua),
-- le aplica estos parches en memoria y lo ejecuta. Si el original cambia y un parche no
-- encaja, se omite y se avisa en pantalla y en console.txt.
-- Generado por gen_coopfixes.py: no editar a mano.
require "LXCF_Core"

LXCF.LoadPatched("Cf_LockpickingSkill", "media/lua/server/LockPicking_XP_Server.lua", {
    {
        id = "xp_lockpicking_sin_crash",
        count = 1,
        find = [=[
xp:AddXP(
    Perks.LockPicking,
    amount,
    false,
    true,
    true
)]=],
        repl = [=[
do
    -- sin esa opcion, experiencia sin multiplicadores de rasgos (antes se perdia toda)
    local lxcfBoost = not LXCF.on.lockpicking
        or getSandboxOptions():getOptionByName("MultiplierConfig." .. tostring(Perks.LockPicking)) ~= nil
    xp:AddXP(Perks.LockPicking, amount, false, lxcfBoost, true)
end]=],
    },
})
