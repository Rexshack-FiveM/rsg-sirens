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
| `Panel`, `PanelPosition` | The panel, and `bottom`, `top`, `left` or `right` |
| `Sets` | Horn and tones of a kind of vehicle |
| `Vehicles` | Vehicles with the control, and their set |

**A new emergency vehicle:** add its model to `Config.Vehicles`. **Another tone:** add it to a set, with its name as `tone_<label>` in the locales.

## Commands
| Command | Key |
|---|---|
| `/sirenlights` | Q |
| `/siren` | comma |
| `/sirentone` | period |

## Other resources
- **rsg-police, rsg-medic, rsg-firefighter:** nothing to set up. Being on duty is not needed, only the working job.
- The AI ambulance of rsg-medic and vehicles of the game's own police are left alone.
- A script can read `Entity(vehicle).state.rsg_siren` to see whether lights or siren are on.

## Security
The client only names what to switch. The server takes the vehicle the player really drives, checks the seat, the model, the job and that the player is not down, allows 10 requests a second, and ends the siren and horn when the driver is gone.

## Check in game
- Every tone and the air horn, in each vehicle. The fire truck, unmarked cruiser and police bike have their own sounds.
- The Ignus Pursuit (`polignus`): it is too new for the vehicle data that was used, so its lights are not confirmed.
- The Terminus Patrol, Outreach Faction, Caracara Pursuit and Coquette D10 Pursuit (`polterminus`, `polfaction2`, `polcaracara`, `polcoquette4`), added in 1.0.1.
- Lights only: no siren sound for the driver and for a second player.
- Lights stay on after getting out.
- The place of the panel above the dashboard.

## Discord log
None: there are no money, items or staff actions.

## Support
- https://buymeacoffee.com/rexshack
- https://rexshack.tebex.store
