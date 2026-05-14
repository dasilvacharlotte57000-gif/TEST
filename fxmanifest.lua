fx_version 'cerulean'
game 'gta5'

author 'TonNom'
description 'PvP Ranked + Copilot debug'
version '1.0.0'

shared_script 'config.lua'

client_scripts {
    'client/ranked.lua'
}

server_scripts {
    '@mysql-async/lib/MySQL.lua',
    'server/server.lua'
}
