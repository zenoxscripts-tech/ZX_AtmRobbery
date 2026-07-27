local cooldown = {}

RegisterNetEvent("ZX_AtmRobbery:AtmHesRobbed")
AddEventHandler("ZX_AtmRobbery:AtmHesRobbed", function(AtmIndex)
    local now = GetGameTimer()

    if cooldown[source] and (now - cooldown[source]) < Config.Settings.Cooldown.cooldownTime then
        return 
    end

    if Config.Settings.Inventory.type == "tgiann-inventory" then
        local itemCount = exports["tgiann-inventory"]:GetItemCount(source, Config.Settings.Inventory.requestItem)

        if itemCount < 1 then
            return 
        end 
    end
    
    if Config.Settings.Inventory.type == "ox_inventory" then
        local itemCount = exports.ox_inventory:GetItemCount(source, Config.Settings.Inventory.requestItem)

        if itemCount < 1 then
            return
        end
    end

    local rewardAmount = math.random(AtmIndex.rework.min, AtmIndex.rework.max)

    if Config.Settings.Inventory.type == "tgiann-inventory" then 
        exports["tgiann-inventory"]:AddItem(source, Config.Settings.Inventory.reworkItem, rewardAmount)
    end

    if Config.Settings.Inventory.type == "ox_inventory" then 
        exports.ox_inventory:AddItem(source, Config.Settings.Inventory.reworkItem, rewardAmount)
    end    

    cooldown[source] = now 

    TriggerClientEvent("ZX_AtmRobbery:RobberyCompleted", source)
end)