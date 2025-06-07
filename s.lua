local QBCore = exports['qb-core']:GetCoreObject()

local function isJobAllowed(jobName)
    if Config.JobMode == 'all' then
        return true
    elseif Config.JobMode == 'whitelist' then
        for _, allowedJob in pairs(Config.AllowedJobs) do
            if jobName == allowedJob then
                return true
            end
        end
        return false
    elseif Config.JobMode == 'blacklist' then
        for _, blacklistedJob in pairs(Config.BlacklistedJobs) do
            if jobName == blacklistedJob then
                return false
            end
        end
        return true
    end
    return false
end

local function setDutyStatus(source, onDuty)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    
    Player.Functions.SetJobDuty(onDuty)
    TriggerClientEvent('qb-duty:client:DutyChanged', source, onDuty, Player.PlayerData.job.name)
    
    if Config.ShowDutyInChat then
        print(('[DUTY] %s (%s) - %s went %s duty'):format(
            Player.PlayerData.charinfo.firstname .. ' ' .. Player.PlayerData.charinfo.lastname,
            Player.PlayerData.citizenid,
            Player.PlayerData.job.label,
            onDuty and 'ON' or 'OFF'
        ))
    end
end

QBCore.Commands.Add('duty', 'Go on duty', {}, false, function(source, args)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    
    local playerJob = Player.PlayerData.job.name
    
    if not isJobAllowed(playerJob) then
        TriggerClientEvent('QBCore:Notify', source, Config.Notifications.jobNotAllowed, 'error')
        return
    end
    
    if Player.PlayerData.job.onduty then
        TriggerClientEvent('QBCore:Notify', source, Config.Notifications.alreadyOnDuty, 'error')
        return
    end
    
    setDutyStatus(source, true)
    TriggerClientEvent('QBCore:Notify', source, Config.Notifications.onDuty, 'success')
end)

QBCore.Commands.Add('offduty', 'Go off duty', {}, false, function(source, args)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    
    local playerJob = Player.PlayerData.job.name
    
    if not isJobAllowed(playerJob) then
        TriggerClientEvent('QBCore:Notify', source, Config.Notifications.jobNotAllowed, 'error')
        return
    end
    
    if not Player.PlayerData.job.onduty then
        TriggerClientEvent('QBCore:Notify', source, Config.Notifications.alreadyOffDuty, 'error')
        return
    end
    
    setDutyStatus(source, false)
    TriggerClientEvent('QBCore:Notify', source, Config.Notifications.offDuty, 'success')
end)

exports('IsPlayerOnDuty', function(source)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return false end
    return Player.PlayerData.job.onduty
end)

exports('ToggleDuty', function(source)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return end
    
    local playerJob = Player.PlayerData.job.name
    if not isJobAllowed(playerJob) then return end
    
    local isOnDuty = Player.PlayerData.job.onduty
    setDutyStatus(source, not isOnDuty)
    
    local message = not isOnDuty and Config.Notifications.onDuty or Config.Notifications.offDuty
    TriggerClientEvent('QBCore:Notify', source, message, 'success')
end)

exports('GetOnDutyPlayers', function(jobName)
    local onDutyPlayers = {}
    local Players = QBCore.Functions.GetQBPlayers()
    
    for _, Player in pairs(Players) do
        if Player.PlayerData.job.name == jobName and Player.PlayerData.job.onduty then
            table.insert(onDutyPlayers, {
                source = Player.PlayerData.source,
                citizenid = Player.PlayerData.citizenid,
                name = Player.PlayerData.charinfo.firstname .. ' ' .. Player.PlayerData.charinfo.lastname,
                grade = Player.PlayerData.job.grade
            })
        end
    end
    
    return onDutyPlayers
end)

RegisterNetEvent('QBCore:Server:PlayerLoaded', function(Player)
    local source = Player.PlayerData.source
    if isJobAllowed(Player.PlayerData.job.name) then
        TriggerClientEvent('qb-duty:client:DutyChanged', source, Player.PlayerData.job.onduty, Player.PlayerData.job.name)
    end
end)

RegisterNetEvent('QBCore:Server:OnJobUpdate', function(source, job)
    local Player = QBCore.Functions.GetPlayer(source)
    if Player and isJobAllowed(job.name) then
        TriggerClientEvent('qb-duty:client:DutyChanged', source, job.onduty, job.name)
    end
end)