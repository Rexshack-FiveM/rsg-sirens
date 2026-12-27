-- The driver's keys and the panel.
local core = exports['rsg-core']
local player = core:GetPlayerData()
AddEventHandler('rsg-core:client:dataChanged', function(data) player = data end)

local HORN = 86
local mine       -- the vehicle under control, or nil
local tones      -- its tones
local chosen = 1 -- the tone the siren starts with

local function working() return player and player.job and Config.Jobs[player.job.name] == true end

local function find()
    local ped = PlayerPedId()
    local veh = GetVehiclePedIsIn(ped, false)
    if veh == 0 or GetPedInVehicleSeat(veh, -1) ~= ped or IsEntityDead(ped) or not working() then return end
    if not NetworkGetEntityIsNetworked(veh) then return end
    local set = SirenSet(GetEntityModel(veh))
    if set then return veh, set.tones end
end

local function send(action, value) TriggerServerEvent('rsg-sirens:server:set', action, value) end
local function click() PlaySoundFrontend(-1, 'NAV_UP_DOWN', 'HUD_FRONTEND_DEFAULT_SOUNDSET', true) end

---------------------------------------------------------------- keys
local actions = {
    lights = function() send('lights', not Sirens.read(mine)) end,
    siren = function()
        local _, tone = Sirens.read(mine)
        send('siren', tone > 0 and 0 or chosen)
    end,
    tone = function() -- while the siren is off this picks the tone it will start with
        local _, tone = Sirens.read(mine)
        chosen = (tone > 0 and tone or chosen) % #tones + 1
        if tone > 0 then send('siren', chosen) end
    end,
}
local COMMANDS = { lights = 'sirenlights', siren = 'siren', tone = 'sirentone' }
for name, fn in pairs(actions) do
    RegisterCommand(COMMANDS[name], function()
        if not mine or IsNuiFocused() or IsPauseMenuActive() then return end
        click()
        fn()
    end, false)
    RegisterKeyMapping(COMMANDS[name], L('key_' .. name), 'keyboard', Config.Keys[name])
end

-- On a controller there are no keys to spare: a tap of the horn does what it does in the game, lights and siren together.
local function tap()
    click()
    if Sirens.read(mine) then send('lights', false) else send('siren', chosen) end
end

---------------------------------------------------------------- panel
local shown
local function keyName(command)
    local text = GetControlInstructionalButton(2, joaat(command) | 0x80000000, true)
    return type(text) == 'string' and text:match('^t_(.+)$') or nil -- only keys with a letter or sign on them
end

local function panel()
    if not Config.Panel then return end
    local data = { visible = false }
    if mine and not IsPauseMenuActive() and IsScreenFadedIn() then
        local lights, tone, horn = Sirens.read(mine)
        local t = tones[tone > 0 and tone or chosen]
        data = {
            visible = true, position = Config.PanelPosition,
            parts = {
                { label = L('lights'), value = L(lights and 'on' or 'off'), on = lights, key = keyName(COMMANDS.lights) },
                { label = L('siren'), value = L(tone > 0 and 'on' or 'off'), on = tone > 0, key = keyName(COMMANDS.siren) },
                { label = L('tone'), value = t and L('tone_' .. t.label) or '', on = tone > 0, key = keyName(COMMANDS.tone) },
                { label = L('horn'), value = L(horn and 'on' or 'off'), on = horn },
            },
        }
    end
    local key = json.encode(data)
    if key == shown then return end
    shown = key
    SendNUIMessage(data)
end

CreateThread(function()
    while true do
        panel()
        Wait(mine and 100 or 500)
    end
end)

-- Where rsg-hud draws its parts right now, so the panel stays clear of them wherever the player puts them.
local function sendAreas(areas) SendNUIMessage({ kind = 'areas', areas = areas or {} }) end
local function fetchAreas()
    local ok, areas = pcall(function() return exports['rsg-hud']:GetAreas() end)
    sendAreas(ok and areas)
end
AddEventHandler('rsg-hud:client:areas', sendAreas)
AddEventHandler('onClientResourceStop', function(res) if res == 'rsg-hud' then sendAreas() end end)

RegisterNUICallback('ready', function(_, cb)
    shown = nil
    fetchAreas()
    cb({})
end)

---------------------------------------------------------------- the horn key
local function drive(veh)
    local sounding, since = false, nil -- since: when the horn key went down
    while true do
        Wait(0)
        if find() ~= veh then break end
        DisableControlAction(0, HORN, true) -- the game would switch its siren with it
        for _, c in ipairs(Config.BlockControls) do DisableControlAction(0, c, true) end

        local down = IsDisabledControlPressed(0, HORN) and not IsNuiFocused() and not IsPauseMenuActive()
        local now = GetGameTimer()
        if down then
            since = since or now
            local pad = not IsUsingKeyboard(0)
            if not sounding and (not pad or now - since >= Config.PadTap) then
                sounding = true
                send('horn', true)
            end
        elseif since then
            since = nil
            if sounding then
                sounding = false
                send('horn', false)
            else
                tap()
            end
        end
    end
    if sounding then send('horn', false) end -- too late when already outside: then the server ends it
end

CreateThread(function()
    while true do
        local veh, list = find()
        if veh then
            mine, tones = veh, list
            local _, tone = Sirens.read(veh)
            chosen = tone > 0 and tone or 1
            drive(veh)
            mine, tones = nil, nil
        end
        Wait(300)
    end
end)
