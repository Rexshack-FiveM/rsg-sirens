# rsg-sirens documentation

> **For FiveM for GTA V Enhanced only.**

## How it works
The driver's keys send a request to the server. The server checks it and stores the result on the vehicle in two state bags. The game of every player nearby reads those and plays the sounds, so somebody who arrives later hears the same.

| State bag | Value |
|---|---|
| `rsg_siren` | `{ l = true, s = tone }`: lights on, and the number of the tone (0 for silent). `nil` when everything is off |
| `rsg_airhorn` | `true` while the air horn sounds |

The lights are the game's own. Its siren is muted, and the tones are other sounds that are part of the game, so nothing is streamed.

If a player's game cannot play a tone (it ends three times by itself close by), that player hears the vehicle's own siren instead, and F8 says which tone it was.

## Brightness
The server keeps two numbers in the table `rsg_sirens_settings` and sends them to every player in the global state `rsg_siren_light` (`{ lamps, ground }`).

- `lamps`: percent of the player's own value of the visual settings `car.defaultlight.day.emissive.on` and `car.defaultlight.night.emissive.on`. At 100 nothing is touched, so graphics packs keep their look. If the game resets a value, it is set again within half a second.
- `ground`: strength of a light that this script draws above vehicles in `Config.Vehicles` with their lights on, in the `colours` of the set. At 0 nothing is drawn and it costs nothing.

While the page is open, only the member of staff sees the new values. Closing without saving goes back.

## Configuration
`shared/config.lua`:
| Option | Purpose |
|---|---|
| `Jobs` | Working jobs that get the control |
| `Keys` | Default keys |
| `BlockControls` | Game controls that do nothing meanwhile (radio) |
| `PadTap` | Longest tap of the horn on a controller, in milliseconds |
| `SirenWithoutDriver` | `true`: the siren goes on when the driver gets out |
| `HornSeconds` | Longest air horn |
| `Range` | Metres from which a siren is played |
| `Panel`, `PanelPosition` | The panel, and `bottom`, `top`, `left` or `right`. It moves to the nearest place that is clear of the parts of rsg-hud |
| `Brightness` | Command, permission, starting values, limits, and reach, distance, number of vehicles and rhythm of the extra light |
| `AutoDatabase` | Create the table on start |
| `LogBrightness` | Discord log of brightness changes |
| `Sets` | Colours, horn and tones of a kind of vehicle |
| `Vehicles` | Vehicles with the control, and their set |

**A new emergency vehicle:** add its model to `Config.Vehicles`. **Another tone:** add it to a set, with its name as `tone_<label>` in the locales.

## Commands
| Command | Key |
|---|---|
| `/sirenlights` | Q |
| `/siren` | comma |
| `/sirentone` | period |
| `/sirenbrightness` | none, staff only |

## Other resources
- **rsg-hud (1.4.0 or newer):** tells the panel where its parts are, so the panel stays clear of them after a change in the HUD editor, at any screen size and with any dashboard style. Without it the panel keeps a fixed place above the default dashboard.
- **rsg-police, rsg-medic, rsg-firefighter:** nothing to set up. Being on duty is not needed, only the working job.
- The AI ambulance of rsg-medic and vehicles of the game's own police are left alone.
- A script can read `Entity(vehicle).state.rsg_siren` to see whether lights or siren are on.

## Security
The client only names what to switch. The server takes the vehicle the player really drives, checks the seat, the model, the job and that the player is not down, allows 10 requests a second, and ends the siren and horn when the driver is gone. The brightness needs the permission on the server for opening and for saving, and only whole numbers within the limits are taken. Saving without permission is reported to rsg-anticheat.

## Check in game
- Every tone and the air horn, in each vehicle. The fire truck, unmarked cruiser and police bike have their own sounds.
- The Ignus Pursuit (`polignus`): it is too new for the vehicle data that was used, so its lights are not confirmed.
- The Terminus Patrol, Outreach Faction, Caracara Pursuit and Coquette D10 Pursuit (`polterminus`, `polfaction2`, `polcaracara`, `polcoquette4`), added in 1.0.1.
- Lights only: no siren sound for the driver and for a second player.
- Lights stay on after getting out.
- The place of the panel above the dashboard, also after moving the dashboard in `/hudsettings`.
- `/sirenbrightness`: how far the lamps and the extra light have to go up to look right, by day and at night, and whether other lamps change with them.

## Discord log
Channel `sirens` (`set rsg_webhook_sirens`), event `brightness`: who changed it, and the old and new values.

## Support
- https://buymeacoffee.com/rexshack
- https://rexshack.tebex.store
