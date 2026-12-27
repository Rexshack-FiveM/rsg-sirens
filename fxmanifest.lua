fx_version 'cerulean'
game 'gta5'
name 'rsg-sirens'
author 'RexShack'
version '1.1.0'
repository 'https://github.com/Rexshack-FiveM/rsg-sirens'
description 'RSG siren control for FiveM for GTA V Enhanced: emergency lights without the siren, siren tones an air horn and a brightness setting for staff, the same for every player'
shared_scripts { '@rsg-core/shared/locale.lua', '@rsg-core/shared/callback.lua', 'shared/config.lua' }
client_scripts { 'client/sounds.lua', 'client/main.lua', 'client/light.lua' }
server_scripts { '@oxmysql/lib/MySQL.lua', 'server/main.lua', 'server/light.lua' }
ui_page 'html/index.html'
files { 'html/*', 'locales/*.json' }
dependencies { 'rsg-core', 'oxmysql' }
