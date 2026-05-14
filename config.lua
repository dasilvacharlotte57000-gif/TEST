Config = {}

Config.Ranked = {
    RequiredRounds = 5,
    Loadout = {
        weapon = 'WEAPON_PISTOL',
        ammo = 36
    },
    Maps = {
        [1] = {
            name = "Arena #1",
            spawns = {
                { x = 2000.0, y = 3000.0, z = 45.0, w = 90.0 },
                { x = 2004.0, y = 3000.0, z = 45.0, w = 270.0 },
            }
        },
        [2] = {
            name = "Arena #2",
            spawns = {
                { x = 2100.0, y = 3100.0, z = 45.0, w = 90.0 },
                { x = 2104.0, y = 3100.0, z = 45.0, w = 270.0 },
            }
        }
    }
}

Config.StarterPack = {
    money = 10000,
    items = {
        {type = 'item', name = 'bread', count = 5 },
        {type = 'weapon', name = 'WEAPON_PISTOL', ammo = 36 }
    }
}
