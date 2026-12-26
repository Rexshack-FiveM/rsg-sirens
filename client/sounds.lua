-- Plays what the state bags of a vehicle say, on every player's game. The game's own siren is muted meanwhile; its lights are used.
Sirens = {}

local live = {}   -- [vehicle] = { siren = slot, horn = slot, on = has siren state }; slot = { name, id, at }
local broken = {} -- tones this game cannot play: the game's own siren is used for them
local fails = {}

local function yes(v) return v == true or v == 1 end

local function stop(l, key)
    local slot = l[key]
    if not slot then return end
    l[key] = nil
    StopSound(slot.id)
    ReleaseSoundId(slot.id)
end

-- Makes a slot play one sound, or none. A looping sound that ended by itself is started again.
local function play(l, key, veh, name, distance)
    local slot = l[key]
    if slot and slot.name == name then
        if GetGameTimer() - slot.at < 500 or not yes(HasSoundFinished(slot.id)) then return end
        if key == 'siren' and distance < 60.0 then
            fails[name] = (fails[name] or 0) + 1
            if fails[name] >= 3 then
                broken[name] = true
                print(('[rsg-sirens] the siren tone %s does not play here, using the siren of the vehicle'):format(name))
                return stop(l, key)
            end
        end
    end
    stop(l, key)
    if not name then return end
    local id = GetSoundId()
    if id == -1 then return end -- no sound free: the next check tries again
    PlaySoundFromEntity(id, name, veh, 0, false, 0)
    l[key] = { name = name, id = id, at = GetGameTimer() }
end

-- Lights on, number of the tone (0: silent) and air horn of a vehicle.
function Sirens.read(veh)
    local state = Entity(veh).state
    local s, horn = state.rsg_siren, state.rsg_airhorn == true
    if type(s) ~= 'table' then return false, 0, horn, false end
    return s.l == true, math.tointeger(tonumber(s.s)) or 0, horn, true
end

function Sirens.sync(veh)
    local set = SirenSet(GetEntityModel(veh))
    if not set then return end
    local lights, tone, horn, has = Sirens.read(veh)
    local l = live[veh]
    if not has and not horn and not l then return end
    l = l or {}
    live[veh] = l

    local distance = #(GetEntityCoords(veh) - GetEntityCoords(PlayerPedId()))
    local audible = distance < Config.Range and not IsEntityDead(veh)
    local t = set.tones[tone]
    play(l, 'siren', veh, audible and t and not broken[t.sound] and t.sound or nil, distance)
    play(l, 'horn', veh, audible and horn and set.horn or nil, distance)

    if has then
        l.on = true
        SetVehicleHasMutedSirens(veh, not (t and broken[t.sound]))
        if NetworkHasControlOfEntity(veh) and yes(IsVehicleSirenOn(veh)) ~= lights then SetVehicleSiren(veh, lights) end
    elseif l.on then
        l.on = nil
        if NetworkHasControlOfEntity(veh) then SetVehicleSiren(veh, false) end
        SetVehicleHasMutedSirens(veh, false)
    end
    if not l.on and not l.siren and not l.horn then live[veh] = nil end
end

for _, key in ipairs({ 'rsg_siren', 'rsg_airhorn' }) do
    AddStateBagChangeHandler(key, '', function(bag)
        CreateThread(function()
            Wait(0) -- the new value is stored after this handler
            local veh = GetEntityFromStateBagName(bag)
            if veh ~= 0 and IsEntityAVehicle(veh) then Sirens.sync(veh) end
        end)
    end)
end

-- Vehicles that come into view, get another owner or disappear.
CreateThread(function()
    while true do
        Wait(1000)
        for _, veh in ipairs(GetGamePool('CVehicle')) do Sirens.sync(veh) end
        for veh, l in pairs(live) do
            if not DoesEntityExist(veh) then
                stop(l, 'siren')
                stop(l, 'horn')
                live[veh] = nil
            end
        end
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    for veh, l in pairs(live) do
        stop(l, 'siren')
        stop(l, 'horn')
        if DoesEntityExist(veh) then
            if l.on and NetworkHasControlOfEntity(veh) then SetVehicleSiren(veh, false) end
            SetVehicleHasMutedSirens(veh, false)
        end
    end
end)
