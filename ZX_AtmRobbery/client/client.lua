local isTarget = false
local cooldown = 0

-----
--| Pomocne Funkcije 
-----

local function HasCooldown()
    local now = GetGameTimer()

    if cooldown and (now - cooldown) < Config.Settings.Cooldown.cooldownTime then
        return false
    end 

    return true
end

local function HasRequiredRobberyItem(item)
    if Config.Settings.Inventory.type == "tgiann-inventory" then
        local itemCount = exports["tgiann-inventory"]:GetItemCount(item)

        if itemCount < 1 then
            return false
        end         
    end

    if Config.Settings.inventory == "ox_inventory" then
        local itemCount = exports.ox_inventory:Search('count', item)

        if itemCount < 1 then
            return false
        end  
    end

    return true
end


local function ShowNotify(title, description, type, duration)
    if Config.Settings.Notify.type == "ox_lib" then
        lib.notify({
            title = title,
            description = description,
            duration = duration or 5000,
            type = type or "info"
        })
    end
    
    if Config.Settings.Notify.type == "esx_notify" then
        exports['esx_notify']:Notify(type or info, title, duration or 5000, description) 
    end

    if Config.Settings.Notify.type == "okokNotify" then
        exports['okokNotify']:Alert(title, description, duration or 5000, type)
    end
end

local function HasCurrentRobberyItem(item)
    if Config.Settings.Inventory.type == "tgiann-inventory" then
        local currentTool = exports["tgiann-inventory"]:GetCurrentWeapon()

        if not currentTool or currentTool.name ~= item then
            return false
        end  
        
        return true 
    end

    if Config.Settings.inventory == "ox_inventory" then
        local currentTool = exports.ox_inventory:getCurrentWeapon()

        if not currentTool or currentTool.name ~= item then
            return false
        end  
    end

    return true
end

local function StartProgressBar(IndexAtm)
    local progress = lib.progressBar({
        duration = Config.Settings.ProgresBar.duration,
        label = Locales.ProgresBarLabel,
        useWhileDead = false,
        canCancel = true,
        disable = {
            car = true,
            move = true,
            combat = true,
        },
        anim = {
            dict = "amb@world_human_hammering@male@base",
            clip = "base"
        },
        prop = nil
    })  
    

    if progress then
        TriggerServerEvent("ZX_AtmRobbery:AtmHesRobbed", IndexAtm)
    else
        ShowNotify(Locales.AtmRobberyFailTitle, Locales.AtmRobberyFailDescription, "error", Config.Settings.Notify.notifyDuration)
    end
end

local function StartSkillCheck(IndexAtm) 
    local skillCheck = lib.skillCheck({'medium', 'medium', {areaSize = 60, speedMultiplier = 2}, 'medium'}, {'w', 'a', 's', 'd'})

    if not skillCheck then
        ShowNotify(Locales.AtmRobberyFailTitle, Locales.AtmRobberyFailDescription, "error", Config.Settings.Notify.notifyDuration)
        return 
    end

    StartProgressBar(IndexAtm)
end

local function ShowAlertDialog(atmIndex) 
    local alertDialog = lib.alertDialog({
        header = Locales.AlertDialogHeader,
        content = Locales.AlertDialogContent,
        centered = true,
        cancel = true
    })

    if Config.Settings.Cooldown.useCooldown and not HasCooldown() then
        local now = GetGameTimer()

        local cooldownRemaining = math.floor((Config.Settings.Cooldown.cooldownTime - (now - cooldown)) / 1000)
        ShowNotify(Locales.HasCooldownTitle, Locales.HasCooldownDescription .. cooldownRemaining, "error", Config.Settings.Notify.notifyDuration)
        return
    end

    if alertDialog == "confirm" then 
        StartSkillCheck(atmIndex)
    end
end

local function AttachTarget()
    if Config.Settings.Target.type == "ox_target" then
        for i, atm in ipairs(Config.AtmProps) do 
            local atmModel = GetHashKey(atm.model) 

            if not IsModelValid(atmModel) then
                print("WARNING: Invalid ATM model: " .. atm.model)
                return 
            end

            exports.ox_target:addModel(atmModel, {
                {
                    name = "atm_robbery_type_1",
                    label = Locales.TargetLabel,
                    distance = Config.Settings.Target.distance,
                    icon = Config.Settings.Target.targetIcon,
                    onSelect = function()
                        ShowAlertDialog(atm)
                    end
                }
            })
        end 
        isTarget = true
    end 
end

-----
--| Glavne Funkcije 
-----

AddEventHandler("onResourceStop", function(resourceName)
    if resourceName ~= GetCurrentResourceName() then
        return
    end

    for _, atm in ipairs(Config.AtmProps) do
        exports.ox_target:removeModel(atm.model, "atm_robbery_type_1")
    end
end)

RegisterNetEvent("ZX_AtmRobbery:RobberyCompleted")
AddEventHandler("ZX_AtmRobbery:RobberyCompleted", function()
    ShowNotify(Locales.AtmRobberySuccessTitle, Locales.AtmRobberySuccessDescription, "success", Config.Settings.Notify.notifyDuration)
    local now = GetGameTimer()

    cooldown = now
end)

-----
--| Thread
-----

CreateThread(function()
    while true do 
        local sleep = 1000
        
        if HasRequiredRobberyItem(Config.Settings.Inventory.requestItem) then 
            if HasCurrentRobberyItem(Config.Settings.Inventory.requestItem) then

                if not isTarget then

                    AttachTarget()
                end
            end
        end
        Wait(sleep)
    end
end)

