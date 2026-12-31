# rsg-sirens

> **For FiveM for GTA V Enhanced only.** Not tested on a live server.

Siren control for police, medics and firefighters. In the game, the horn key switches lights and siren together. With this resource they are separate: lights only for a traffic stop, three siren tones and an air horn. Every player nearby sees and hears the same.

## For drivers
Drive a police car, ambulance or fire truck while police, medic or firefighter is your working job (`/jobs`).

| Key | What it does |
|---|---|
| **Q** | Emergency lights on and off. Off also stops the siren |
| **,** (comma) | Siren on and off. On also switches the lights on |
| **.** (period) | Next siren tone. With the siren off, this picks the tone it will start with |
| **E** (hold) | Air horn, also over the siren |

A small panel shows what is on. It sits above the dashboard of rsg-hud and stays clear of it when players move or resize their HUD (rsg-hud 1.4.0 or newer). Change the first three keys in the game's settings under Key Bindings > FiveM. The air horn is always the horn key of the game.

**With a controller:** tap the horn (left stick) for lights and siren together, hold it for the air horn.

When you get out, the siren stops and the lights stay on. Anybody without one of these jobs, for example a car thief, has the game's own siren on the horn key.

The keys Q, comma and period normally change the radio. They do not do that in these vehicles while you have the siren control.

## Brightness (staff)
`/sirenbrightness` opens a page with two sliders (permission `rsg.admin`). Stand near an emergency vehicle with its lights on and you see the change at once. **Save** sets it for every player, also after a restart.

- **Lamps** (10% to 1000%): how bright the lamps themselves look.
- **Light on the surroundings** (0% to 100%): extra light on the road and buildings. 0% is only the game's own light.

What it cannot do:
- It is one setting for all emergency vehicles, including those of the game's own police. The game has no setting for one vehicle.
- The light that the game itself throws on the surroundings cannot be made weaker.
- The extra light flashes left and right in its own rhythm, not exactly with the lamps.
- The lamp setting is the game's setting for "other" vehicle lamps, so a few special lamps on other vehicles can change with it. Headlights, brake lights and indicators do not.

## Install
1. Requires oxmysql and rsg-core. rsg-core 2.24.3 adds the Discord channel. Add `ensure rsg-sirens` to server.cfg after rsg-core.
2. The table `rsg_sirens_settings` is created on the first start. To do it yourself, import `sql/rsg-sirens.sql` and set `Config.AutoDatabase = false`. No items.
3. Do not run another siren script next to it.

Settings: `shared/config.lua`. Language: `setr rsg_locale "en"` (en, de, el, es, fr, ja, nl, pl, pt-br, ro).

See DOCS.md for details.

## Discord log
Uses the shared webhook system of rsg-core, channel `sirens`. Set `set rsg_webhook_sirens "https://discord.com/api/webhooks/..."` (or the default `set rsg_webhook`) in server.cfg. Nothing is sent until a webhook is set.
Logged: staff changing the brightness (`Config.LogBrightness`). Lights and sirens are not logged.

## Support
- https://buymeacoffee.com/rexshack
- https://rexshack.tebex.store

## License
Copyright (C) 2026 RexShack. Released under the [GNU General Public License v3.0](LICENSE) (GPLv3).
