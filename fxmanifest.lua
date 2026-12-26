fx_version 'cerulean'
game 'gta5'
name 'rsg-sirens'
author 'RexShack'
version '1.0.0'
repository 'https://github.com/Rexshack-FiveM/rsg-sirens'
description 'RSG siren control for FiveM for GTA V Enhanced: emergency lights without the siren, siren tones and an air horn, the same for every player'
shared_scripts { '@rsg-core/shared/locale.lua', 'shared/config.lua' }
client_scripts { 'client/sounds.lua', 'client/main.lua' }
server_scripts { 'server/main.lua' }
ui_page 'html/index.html'
files { 'html/*', 'locales/*.json' }
dependencies { 'rsg-core' }
