--[[
    LXCF_Patch - cargador de parches de texto.
    COPIA de _claude_work/comun/LXPatch.lua (la escribe scripts/comun.py): no editar aca.

    Lee el archivo ORIGINAL del mod instalado, aplica reemplazos literales verificados y ejecuta
    el resultado en memoria. Nada del autor se redistribuye ni se pisa en disco. Un parche que no
    encaja (el autor cambio ese texto) se omite y se avisa en pantalla; el resto del archivo sigue andando.

    Cada parche es { id=, find=, repl=, count=, group=, alts=, optional= }:
      count     ocurrencias exactas esperadas (1 si falta), o "*" para una o mas.
      group     los del mismo grupo dependen entre si: entran todos o ninguno.
      alts      variantes { find=, repl=, count= } para otras versiones; se usa la primera que encaje.
      optional  algo que el autor quito en versiones nuevas: si no aparece no es un problema.
]]

local Notice = require "LXCF_Notice"

local Patch = {}

-- =====================================================================
-- Texto
-- =====================================================================

local function readModFile(modId, rel)
    local ok, reader = pcall(getModFileReader, modId, rel, false)
    if not ok or not reader then return nil end
    local lines = {}
    local line = reader:readLine()
    while line ~= nil do
        lines[#lines + 1] = line
        line = reader:readLine()
    end
    reader:close()
    return table.concat(lines, "\n") .. "\n"
end

local function escapePattern(s)
    return (string.gsub(s, "[%^%$%(%)%%%.%[%]%*%+%-%?]", function(c) return "%" .. c end))
end

-- Reemplazo literal (sin patrones). Devuelve texto nuevo y cantidad de reemplazos.
function Patch.replace(src, find, repl)
    local pat = escapePattern(find)
    local parts, pos, count = {}, 1, 0
    while true do
        local s, e = string.find(src, pat, pos)
        if not s then break end
        parts[#parts + 1] = string.sub(src, pos, s - 1)
        parts[#parts + 1] = repl
        pos = e + 1
        count = count + 1
    end
    if count == 0 then return src, 0 end
    parts[#parts + 1] = string.sub(src, pos)
    return table.concat(parts), count
end

-- Texto cambiado y reemplazos, o nil, detalle y cuantas veces aparecio algo parecido.
local function applyOne(text, p)
    local found, detail = 0, nil
    for i = 0, p.alts and #p.alts or 0 do
        local v = i == 0 and p or p.alts[i]
        local want = v.count or 1
        local changed, n = Patch.replace(text, v.find, v.repl)
        if n > 0 and (want == "*" or n == want) then return changed, n end
        found = found + n
        if detail == nil or n > 0 then
            detail = p.id .. " (encontrado " .. n .. ", esperado " .. tostring(want) .. ")"
        end
    end
    return nil, detail, found
end

-- Aplica la lista. Devuelve texto, ids aplicados, omitidos (con detalle), opcionales ausentes y
-- la cantidad de reemplazos hechos.
function Patch.apply(src, patches)
    local text, applied, skipped, absent, changes = src, {}, {}, {}, 0
    local done = {}
    for index, p in ipairs(patches) do
        if not done[index] then
            local batch = { index }
            if p.group then
                for other = index + 1, #patches do
                    if patches[other].group == p.group then batch[#batch + 1] = other end
                end
            end
            local trial, problem, ids, count = text, nil, {}, 0
            for _, i in ipairs(batch) do
                done[i] = true
                local q = patches[i]
                if problem == nil then
                    local changed, n, found = applyOne(trial, q)
                    if changed then
                        trial, count = changed, count + n
                        ids[#ids + 1] = q.id
                    elseif q.optional and found == 0 then
                        absent[#absent + 1] = q.id
                    else
                        problem = n
                    end
                end
            end
            if problem == nil then
                text, changes = trial, changes + count
                for _, id in ipairs(ids) do applied[#applied + 1] = id end
            else
                skipped[#skipped + 1] = (p.group and ("grupo " .. p.group .. ": ") or "") .. problem
            end
        end
    end
    return text, applied, skipped, absent, changes
end

-- =====================================================================
-- Que avisar
-- =====================================================================

local TEXTS = {
    en = {
        skipped = "%s: %d of %d changes do not fit the installed version of %s. That part works like the original.",
        version = "%s: %s changed from %s to %s. Every change still fits, but it was not tested with that version.",
    },
    es = {
        skipped = "%s: %d de %d cambios no encajan con la versión instalada de %s. Esa parte funciona como el original.",
        version = "%s: %s pasó de la versión %s a la %s. Los cambios encajan, pero no se probaron con esa versión.",
    },
    ru = {
        skipped = "%s: %d из %d изменений не подходят к установленной версии %s. Эта часть работает как в оригинале.",
        version = "%s: %s обновился с %s до %s. Все изменения подходят, но с этой версией не проверялись.",
    },
}

-- La version que ya se aviso, para no repetirlo en cada partida.
local SEEN_FILE = "versiones_avisadas.txt"

local function readSeen()
    local seen = {}
    pcall(function()
        local reader = getModStorage():exists(SEEN_FILE) and getModStorage():reader(SEEN_FILE) or nil
        local line = reader and reader:readLine() or nil
        while line do
            local id, version = string.match(line, "^(.-)=(.*)$")
            if id then seen[id] = version end
            line = reader:readLine()
        end
        if reader then reader:close() end
    end)
    return seen
end

local function writeSeen(seen)
    pcall(function()
        local writer = getModStorage():writer(SEEN_FILE)
        for id, version in pairs(seen) do writer:write(id .. "=" .. version .. "\n") end
        writer:close()
    end)
end

local function installedVersion(modId)
    local ok, version = pcall(function() return getModInfoByID(modId):getModVersion() end)
    version = ok and version and tostring(version) or ""
    return version ~= "" and version or nil
end

-- Que hay para avisar de un mod LX: lista de textos (vacia = todo bien) y resumen para console.txt.
function Patch.review(owner)
    local t, state = TEXTS[Notice.language()], owner.patchState
    local messages, notes, seen, news = {}, {}, nil, false
    for modId, target in pairs(state.targets) do
        local sum = state.sums[modId]
        if sum and sum.failed > 0 then
            messages[#messages + 1] = string.format(t.skipped, state.mod, sum.failed, sum.total, target.name)
        end
        local now = sum and installedVersion(modId)
        if now and target.tested and now ~= target.tested then
            notes[#notes + 1] = target.name .. " " .. now .. " (probado con " .. target.tested .. ")"
            seen = seen or readSeen()
            if sum.failed == 0 and seen[modId] ~= now then
                messages[#messages + 1] = string.format(t.version, state.mod, target.name, target.tested, now)
                seen[modId], news = now, true
            end
        end
    end
    if news then writeSeen(seen) end
    return messages, notes
end

-- =====================================================================
-- Enganche con el nucleo de cada mod
-- =====================================================================

-- owner: tabla global del mod. info: lo que escribe el generador en LXCF_Target.lua:
--   { mod = "LX_...", targets = { [modId] = { name =, tested = } }, only = modId si hay uno solo }
-- Deja owner[method](rel, patches) si hay un solo mod original, u owner[method](modId, rel, patches).
function Patch.install(owner, info, method)
    owner.report = owner.report or {}
    local state = { mod = info.mod, targets = info.targets, sums = {} }
    owner.patchState = state
    owner._plainReplace, owner._applyPatches = Patch.replace, Patch.apply
    local function log(text) print("[" .. info.mod .. "] " .. tostring(text)) end
    owner.log = owner.log or log

    -- El original instalado pero apagado tambien se puede leer: hay que mirar la lista de activos.
    function owner.isTargetActive(modId)
        local mods = getActivatedMods()
        modId = modId or info.only
        return mods ~= nil and (mods:contains(modId) or mods:contains("\\" .. modId))
    end

    -- Devuelve lo mismo que devolveria el original: algunos archivos se cargan con require().
    local function load(modId, rel, patches)
        if not owner.isTargetActive(modId) then return nil end
        local sum = state.sums[modId] or { total = 0, failed = 0, files = 0, changes = 0 }
        state.sums[modId] = sum
        sum.files = sum.files + 1
        local src = readModFile(modId, rel)
        if not src then
            sum.total, sum.failed = sum.total + #patches, sum.failed + #patches
            log("ERROR: no pude leer " .. rel .. " de " .. modId .. " (archivo NO cargado)")
            return nil
        end
        local text, applied, skipped, absent, changes = Patch.apply(src, patches)
        local chunk, err = loadstring(text, "@" .. modId .. "/" .. rel)
        if not chunk then
            log("ERROR compilando " .. rel .. " parcheado: " .. tostring(err) .. " -> uso el ORIGINAL sin parches")
            applied, changes = {}, 0
            skipped[#skipped + 1] = "todo el archivo (no compila con los parches)"
            chunk, err = loadstring(src, "@" .. modId .. "/" .. rel)
            if not chunk then log("ERROR compilando el original " .. rel .. ": " .. tostring(err)) end
        end
        local wanted = #patches - #absent
        sum.total, sum.failed = sum.total + wanted, sum.failed + wanted - #applied
        sum.changes = sum.changes + changes
        owner.report[info.only and rel or modId .. "/" .. rel] =
            { applied = applied, skipped = skipped, absent = absent, total = wanted, changes = changes }
        if #skipped > 0 then
            log(rel .. ": " .. #applied .. "/" .. wanted .. " parches OK, OMITIDOS: " .. table.concat(skipped, "; "))
        end
        if chunk == nil or owner.DRY_RUN then return nil end -- DRY_RUN: solo las pruebas offline
        return chunk()
    end

    if info.only then
        owner[method] = function(rel, patches) return load(info.only, rel, patches) end
    else
        owner[method] = load
    end

    Notice.register(function()
        local messages, notes = Patch.review(owner)
        local ok, total, files, changes = 0, 0, 0, 0
        for _, sum in pairs(state.sums) do
            ok, total = ok + sum.total - sum.failed, total + sum.total
            files, changes = files + sum.files, changes + sum.changes
        end
        if files > 0 then
            log(ok .. "/" .. total .. " parches activos (" .. changes .. " cambios en " .. files .. " archivos)"
                .. (#notes > 0 and ". Version nueva: " .. table.concat(notes, ", ") or ""))
        end
        return messages
    end)
end

return Patch
