Config = {}

-- Working jobs that get the siren control. Anybody else who drives one of these vehicles keeps the game's own siren on the horn key.
Config.Jobs = { police = true, ambulance = true, fire = true }

-- Default keys. Players can rebind them in the game's key settings ('' leaves one unbound).
-- The air horn is the game's own horn key (E, or the left stick on a controller).
Config.Keys = { lights = 'Q', siren = 'COMMA', tone = 'PERIOD' }

-- Game controls that do nothing while the siren control is active: next and previous radio station, radio wheel.
Config.BlockControls = { 81, 82, 85 }

Config.PadTap = 250          -- ms: on a controller, a tap of the horn shorter than this switches lights and siren together
Config.SirenWithoutDriver = false -- false: the siren stops when the driver gets out. The lights always stay on
Config.HornSeconds = 15      -- the longest the air horn sounds without letting go
Config.Range = 350.0         -- metres from which a player's game plays a siren

Config.Panel = true               -- shows lights, siren and tone to the driver
Config.PanelPosition = 'bottom'   -- 'bottom' (above the dashboard of rsg-hud), 'top', 'left' or 'right'

-- Brightness of the emergency lights, set in game by staff (saved in the database, the same for everybody).
Config.Brightness = {
    command = 'sirenbrightness', -- opens the page
    ace = 'rsg.admin',           -- permission
    lamps = 100,                 -- percent, until staff saves something: how bright the lamps look. 100 is the game's own brightness
    lampsMin = 10, lampsMax = 1000,
    ground = 0,                  -- percent, until staff saves something: extra light thrown on the road and buildings. 0 is only the game's own
    intensity = 10.0,            -- strength of the extra light at 100 percent
    range = 25.0,                -- metres the extra light reaches
    distance = 100.0,            -- metres from which a player's game draws it ...
    vehicles = 6,                -- ... for this many vehicles, the nearest first
    flash = 250,                 -- ms the extra light stays on one side before it changes to the other
}
Config.AutoDatabase = true       -- create the table on start (false: import sql/rsg-sirens.sql yourself)
Config.LogBrightness = true      -- Discord log (rsg-core webhook channel "sirens")

-- Sets of sounds of the game. label: the text tone_<label> in the locales. colours: the extra light, left and right (red, green, blue).
Config.Sets = {
    police = {
        colours = { { 255, 0, 0 }, { 0, 40, 255 } },
        horn = 'SIRENS_AIRHORN',
        tones = {
            { label = 'wail', sound = 'VEHICLES_HORNS_SIREN_1' },
            { label = 'yelp', sound = 'VEHICLES_HORNS_SIREN_2' },
            { label = 'warning', sound = 'VEHICLES_HORNS_POLICE_WARNING' },
        },
    },
    unmarked = {
        colours = { { 255, 0, 0 }, { 0, 40, 255 } },
        horn = 'SIRENS_AIRHORN',
        tones = {
            { label = 'wail', sound = 'RESIDENT_VEHICLES_SIREN_WAIL_02' },
            { label = 'yelp', sound = 'RESIDENT_VEHICLES_SIREN_QUICK_02' },
            { label = 'warning', sound = 'VEHICLES_HORNS_POLICE_WARNING' },
        },
    },
    bike = {
        colours = { { 255, 0, 0 }, { 0, 40, 255 } },
        horn = 'SIRENS_AIRHORN',
        tones = {
            { label = 'wail', sound = 'RESIDENT_VEHICLES_SIREN_WAIL_03' },
            { label = 'yelp', sound = 'RESIDENT_VEHICLES_SIREN_QUICK_03' },
            { label = 'warning', sound = 'VEHICLES_HORNS_POLICE_WARNING' },
        },
    },
    ambulance = {
        colours = { { 255, 0, 0 }, { 255, 255, 255 } },
        horn = 'SIRENS_AIRHORN',
        tones = {
            { label = 'wail', sound = 'VEHICLES_HORNS_SIREN_1' },
            { label = 'yelp', sound = 'VEHICLES_HORNS_SIREN_2' },
            { label = 'warning', sound = 'VEHICLES_HORNS_AMBULANCE_WARNING' },
        },
    },
    fire = {
        colours = { { 255, 0, 0 }, { 255, 255, 255 } },
        horn = 'VEHICLES_HORNS_FIRETRUCK_WARNING',
        tones = {
            { label = 'wail', sound = 'RESIDENT_VEHICLES_SIREN_FIRETRUCK_WAIL_01' },
            { label = 'yelp', sound = 'RESIDENT_VEHICLES_SIREN_FIRETRUCK_QUICK_01' },
            { label = 'warning', sound = 'VEHICLES_HORNS_AMBULANCE_WARNING' },
        },
    },
}

-- Vehicles with the siren control, and the set each one uses. Add a new patrol car here.
Config.Vehicles = {
    police = 'police', police2 = 'police', police3 = 'police', police5 = 'police', polbuffalo = 'police', polbuffalo6 = 'police',
    polignus = 'police', polgauntlet = 'police', policet = 'police', sheriff = 'police', sheriff2 = 'police', pranger = 'police',
    polterminus = 'police', polfaction2 = 'police', polcaracara = 'police', polcoquette4 = 'police',
    riot = 'police', police4 = 'unmarked', fbi = 'unmarked', fbi2 = 'unmarked', policeb = 'bike',
    ambulance = 'ambulance', lguard = 'ambulance', firetruk = 'fire',
}

-- The set of a vehicle model (the number from GetEntityModel), or nil.
local byHash = {}
for model, name in pairs(Config.Vehicles) do byHash[joaat(model) & 0xFFFFFFFF] = Config.Sets[name] end
function SirenSet(hash) return byHash[(tonumber(hash) or 0) & 0xFFFFFFFF] end
