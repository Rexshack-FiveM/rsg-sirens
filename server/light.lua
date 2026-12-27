-- The brightness of the emergency lights: saved in the database and sent to every player in the global state rsg_siren_light.
local B = Config.Brightness
local current = { lamps = B.lamps, ground = B.ground }

local function publish() GlobalState:set('rsg_siren_light', { lamps = current.lamps, ground = current.ground }, true) end
publish()

local function whole(v, min, max) return math.type(v) == 'integer' and v >= min and v <= max end

MySQL.ready(function()
    if Config.AutoDatabase then
        MySQL.query.await([[CREATE TABLE IF NOT EXISTS rsg_sirens_settings (
            id TINYINT UNSIGNED NOT NULL PRIMARY KEY,
            lamps SMALLINT UNSIGNED NOT NULL,
            ground SMALLINT UNSIGNED NOT NULL,
            updated_by VARCHAR(64) DEFAULT NULL,
            updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
        )]])
    end
    local row = MySQL.single.await('SELECT lamps, ground FROM rsg_sirens_settings WHERE id = 1')
    if not row then return end
    current.lamps = math.max(B.lampsMin, math.min(B.lampsMax, row.lamps))
    current.ground = math.min(100, row.ground)
    publish()
end)

local function allowed(src) return IsPlayerAceAllowed(src, B.ace) end

Callback.register('brightness', function(src)
    if not allowed(src) then return { ok = false, err = 'bright_denied' } end
    return { ok = true, lamps = current.lamps, ground = current.ground }
end)

Callback.register('saveBrightness', function(src, lamps, ground)
    if not allowed(src) then
        if GetResourceState('rsg-anticheat') == 'started' then exports['rsg-anticheat']:Flag(src, 'sirens_admin', 'save brightness without permission', 1) end
        return { ok = false, err = 'bright_denied' }
    end
    if not whole(lamps, B.lampsMin, B.lampsMax) or not whole(ground, 0, 100) then return { ok = false, err = 'bright_failed' } end
    MySQL.query.await('INSERT INTO rsg_sirens_settings (id, lamps, ground, updated_by) VALUES (1, ?, ?, ?) ON DUPLICATE KEY UPDATE lamps = VALUES(lamps), ground = VALUES(ground), updated_by = VALUES(updated_by)',
        { lamps, ground, (GetPlayerName(src) or '?'):sub(1, 64) })
    local before = current
    current = { lamps = lamps, ground = ground }
    publish()
    if Config.LogBrightness then
        exports['rsg-core']:Log('sirens', 'brightness', { src = src, title = 'Emergency light brightness changed', level = 'admin', fields = {
            { name = 'Lamps', value = ('%d%% -> %d%%'):format(before.lamps, lamps) },
            { name = 'Surroundings', value = ('%d%% -> %d%%'):format(before.ground, ground) },
        } })
    end
    return { ok = true }
end)
