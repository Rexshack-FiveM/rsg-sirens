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

A small panel shows what is on. Change the first three keys in the game's settings under Key Bindings > FiveM. The air horn is always the horn key of the game.

**With a controller:** tap the horn (left stick) for lights and siren together, hold it for the air horn.

When you get out, the siren stops and the lights stay on. Anybody without one of these jobs, for example a car thief, has the game's own siren on the horn key.

The keys Q, comma and period normally change the radio. They do not do that in these vehicles while you have the siren control.

## Install
1. Requires rsg-core. Add `ensure rsg-sirens` to server.cfg after rsg-core.
2. No tables and no items.
3. Do not run another siren script next to it.

Settings: `shared/config.lua`. Language: `setr rsg_locale "en"` (en, de, el, es, fr, ja, nl, pl, pt-br, ro).

See DOCS.md for details.

## Discord log
None. The resource only switches lights and sounds, so there is nothing worth logging.

## Support
- https://buymeacoffee.com/rexshack
- https://rexshack.tebex.store
