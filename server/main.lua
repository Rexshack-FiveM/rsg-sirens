-- Keeps the lights, siren and air horn of every vehicle. The state is in two state bags of the vehicle, so every player gets the same:
--   rsg_siren    { l = lights on, s = number of the tone, 0 for silent }, or nil when everything is off
--   rsg_airhorn  true while the air horn sounds
local core = exports['rsg-core']
local active = {} -- vehicles with something on: [entity] = { horn = time the air horn started }
local used = {}   -- requests per player in the current second

local function working(src)
    local job = core:GetJob(src)
    return type(job) == 'table' and Config.Jobs[job.name] == true
end

-- The player at the wheel, or nil.
local function driverOf(veh)
    local ped = GetPedInVehicleSeat(veh, -1)
    if not ped or ped == 0 or not IsPedAPlayer(ped) then return end
    local src = NetworkGetEntityOwner(ped)
    return src and src > 0 and src or nil
end

-- The vehicle the player drives, as the server sees it, and its set of sounds.
local function driving(src)
    local ped = GetPlayerPed(src)
    local veh = ped and ped ~= 0 and GetVehiclePedIsIn(ped, false) or 0
    if veh == 0 or GetPedInVehicleSeat(veh, -1) ~= ped then return end
    local set = SirenSet(GetEntityModel(veh))
    if set then return veh, set end
end

local function read(veh)
    local s = Entity(veh).state.rsg_siren
    if type(s) ~= 'table' then return false, 0 end
    return s.l == true, tonumber(s.s) or 0
end

local function write(veh, lights, tone)
    local old, oldTone = read(veh)
    if old == lights and oldTone == tone then return end
    Entity(veh).state:set('rsg_siren', lights and { l = true, s = tone } or nil, true)
    if lights then active[veh] = active[veh] or {} end
end

local function horn(veh, on)
    local a = active[veh]
    if on then
        if a and a.horn then return end
        a = a or {}
        active[veh] = a
        a.horn = GetGameTimer()
    else
        if not a or not a.horn then return end
        a.horn = nil
    end
    Entity(veh).state:set('rsg_airhorn', on or nil, true)
end

RegisterNetEvent('rsg-sirens:server:set', function(action, value)
    local src = source
    local veh, set = driving(src)
    if not veh then return end
    -- Letting go of the horn always counts, or it would go on.
    if action == 'horn' and value == false then return horn(veh, false) end

    local now, u = GetGameTimer(), used[src]
    if not u or now - u.at > 1000 then u = { at = now, n = 0 } used[src] = u end
    u.n = u.n + 1
    if u.n > 10 or core:IsDead(src) ~= false or not working(src) then return end

    if action == 'horn' and value == true then
        horn(veh, true)
    elseif action == 'lights' and type(value) == 'boolean' then
        local _, tone = read(veh)
        write(veh, value, value and tone or 0)
    elseif action == 'siren' and math.type(value) == 'integer' and value >= 0 and value <= #set.tones then
        local lights = read(veh)
        write(veh, lights or value > 0, value) -- the siren brings the lights with it, and leaves them on
    end
end)

-- Drivers who got out, went down or left the server, and other people who took the vehicle.
CreateThread(function()
    while true do
        Wait(1000)
        for veh, a in pairs(active) do
            if not DoesEntityExist(veh) then
                active[veh] = nil
            else
                local src = driverOf(veh)
                local fit = src ~= nil and core:IsDead(src) == false
                if a.horn and (not fit or GetGameTimer() - a.horn > Config.HornSeconds * 1000) then horn(veh, false) end
                if src and not working(src) then
                    horn(veh, false)
                    write(veh, false, 0) -- the game's own siren takes over
                elseif not fit and not Config.SirenWithoutDriver then
                    local lights, tone = read(veh)
                    if tone > 0 then write(veh, lights, 0) end
                end
                if not a.horn and not read(veh) then active[veh] = nil end
            end
        end
    end
end)

AddEventHandler('playerDropped', function() used[source] = nil end)
AddEventHandler('rsg-core:server:playerUnloaded', function(src) used[src] = nil end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for veh in pairs(active) do
        if DoesEntityExist(veh) then
            Entity(veh).state:set('rsg_siren', nil, true)
            Entity(veh).state:set('rsg_airhorn', nil, true)
        end
    end
end)
