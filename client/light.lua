-- The brightness of the emergency lights. The game has no setting for one vehicle, so there are two parts:
--   lamps   the game's visual settings for the lamps of vehicles (the headlights, tail lights and indicators have their own)
--   ground  light drawn by this script around vehicles with their emergency lights on, next to the game's own
local B = Config.Brightness
local LAMPS = { ['car.defaultlight.day.emissive.on'] = 400.0, ['car.defaultlight.night.emissive.on'] = 100.0 } -- used when the game does not tell its own value
local preview -- what an open page shows, only for this player
local normal = {}
for name, fallback in pairs(LAMPS) do
    local v = GetVisualSettingFloat(name)
    normal[name] = v and v > 0.0 and v or fallback
end

local function wanted()
    local s = preview or GlobalState.rsg_siren_light
    if type(s) ~= 'table' then return B.lamps, B.ground end
    return tonumber(s.lamps) or B.lamps, tonumber(s.ground) or B.ground
end

local changed = false
local function applyLamps()
    local lamps = wanted()
    if lamps == 100 and not changed then return end -- never touched: leave a player's graphics pack alone
    changed = lamps ~= 100
    for name, v in pairs(normal) do
        local value = v * lamps / 100
        if math.abs((GetVisualSettingFloat(name) or 0.0) - value) > 0.01 then SetVisualSettingFloat(name, value) end
    end
end

-- The nearest vehicles with their emergency lights on, also those of the game's own police.
local lit = {}
local function find()
    local me, list = GetEntityCoords(PlayerPedId()), {}
    for _, veh in ipairs(GetGamePool('CVehicle')) do
        local set = SirenSet(GetEntityModel(veh))
        local on = set and set.colours and IsVehicleSirenOn(veh)
        if on == true or on == 1 then
            local d = #(GetEntityCoords(veh) - me)
            if d < B.distance and not IsEntityDead(veh) then
                local _, max = GetModelDimensions(GetEntityModel(veh))
                list[#list + 1] = { veh = veh, d = d, colours = set.colours, x = max.x * 0.6, z = max.z + 0.3 }
            end
        end
    end
    table.sort(list, function(a, b) return a.d < b.d end)
    for i = #list, B.vehicles + 1, -1 do list[i] = nil end
    lit = list
end

CreateThread(function()
    while true do
        applyLamps()
        local _, ground = wanted()
        if ground > 0 then find() else lit = {} end
        Wait(500)
    end
end)

CreateThread(function()
    while true do
        if #lit == 0 then
            Wait(250)
        else
            local _, ground = wanted()
            local side = GetNetworkTime() // B.flash % 2 + 1
            for _, l in ipairs(lit) do
                if DoesEntityExist(l.veh) then
                    local c = l.colours[side]
                    local p = GetOffsetFromEntityInWorldCoords(l.veh, side == 1 and -l.x or l.x, 0.0, l.z)
                    DrawLightWithRange(p.x, p.y, p.z, c[1], c[2], c[3], B.range, B.intensity * ground / 100)
                end
            end
            Wait(0)
        end
    end
end)

---------------------------------------------------------------- the page for staff
local open, busy = false, false

local function notify(key, kind) exports['rsg-core']:Notify({ description = L(key), type = kind }) end

local function close()
    if not open then return end
    open, preview = false, nil
    SetNuiFocusKeepInput(false)
    SetNuiFocus(false, false)
    SendNUIMessage({ kind = 'bright', visible = false })
    applyLamps()
end

RegisterCommand(B.command, function()
    if open or busy or IsNuiFocused() then return end
    busy = true
    local res = Callback.await('brightness')
    busy = false
    if not res or not res.ok then return notify(res and res.err or 'bright_failed', 'error') end
    open, preview = true, { lamps = res.lamps, ground = res.ground }
    SetNuiFocus(true, true)
    SetNuiFocusKeepInput(true) -- push-to-talk keeps working
    SendNUIMessage({ kind = 'bright', visible = true, labels = LocaleTable(), lamps = res.lamps, ground = res.ground,
        min = B.lampsMin, max = B.lampsMax, defaults = { lamps = B.lamps, ground = B.ground } })
    CreateThread(function()
        local till = 0
        while open or GetGameTimer() < till do -- a moment longer, so Escape does not open the pause menu
            if open then till = GetGameTimer() + 300 end
            DisableAllControlActions(0)
            EnableControlAction(0, 249, true)
            if open and IsEntityDead(PlayerPedId()) then close() end
            Wait(0)
        end
    end)
end, false)

local function values(d)
    local lamps, ground = type(d) == 'table' and tonumber(d.lamps), type(d) == 'table' and tonumber(d.ground)
    if lamps and ground then return math.floor(lamps), math.floor(ground) end
end

RegisterNUICallback('brightPreview', function(d, cb)
    cb({})
    local lamps, ground = values(d)
    if open and lamps then preview = { lamps = lamps, ground = ground } applyLamps() end
end)

RegisterNUICallback('brightSave', function(d, cb)
    cb({})
    local lamps, ground = values(d)
    if not open or busy or not lamps then return end
    busy = true
    local res = Callback.await('saveBrightness', lamps, ground)
    busy = false
    if not res or not res.ok then return notify(res and res.err or 'bright_failed', 'error') end
    notify('bright_saved', 'success')
    close()
end)

RegisterNUICallback('brightClose', function(_, cb) cb({}) close() end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    if open then SetNuiFocusKeepInput(false) SetNuiFocus(false, false) end
    if changed then for name, v in pairs(normal) do SetVisualSettingFloat(name, v) end end
end)
