Config = {}

Config.Settings = {
    Target = {
        type = "ox_target", 
        targetIcon = "fa-solid fa-sack-dollar",
        distance = 1.0
    },
    Inventory = {
        type = "tgiann-inventory", -- ox_inventory
        requestItem = "weapon_crowbar",
        reworkItem = "black_money"
    },
    Notify = {
        type = "ox_lib", -- esx_notify, okokNotify 
        notifyDuration = 5000
    },
    ProgresBar = {
        duration = 10000 -- 10000
    },
    Cooldown = {
        useCooldown = true, -- false 
        cooldownTime = 300000 -- 5 min 300000
    }
}

Config.AtmProps = {
    {
        model = "prop_atm_02",
        rework = {
            min = 5000,
            max = 10000,
        }
    },
    {
        model = "prop_fleeca_atm",
        rework = {
            min = 5000,
            max = 10000,
        }
    },
    {
        model = "prop_atm_03",
        rework = {
            min = 5000,
            max = 10000,
        }
    },
    {
        model = "prop_atm_01",
        rework = {
            min = 5000,
            max = 10000,
        }
    }
}


