local QBCore = exports['qb-core']:GetCoreObject()
local PlayerData = {}
local isOnDuty = false
local currentJob = nil
local dutyBlip = nil

RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function()
    PlayerData = QBCore.Functions.GetPlayerData()
    currentJob = PlayerData.job.name
    isOnDuty = PlayerData.job.onduty
    
    if Config.DutyDisplay.enabled then
        CreateDutyDisplay()
    end
end)

RegisterNetEvent('QBCore:Client:OnJobUpdate', function(JobInfo)
    PlayerData.job = JobInfo
    currentJob = JobInfo.name
    isOnDuty = JobInfo.onduty
    
    if Config.DutyDisplay.enabled then
        UpdateDutyDisplay()
    end
end)

RegisterNetEvent('qb-duty:client:DutyChanged', function(onDuty, jobName)
    isOnDuty = onDuty
    currentJob = jobName
    
    if Config.DutyDisplay.enabled then
        UpdateDutyDisplay()
    end
    
    if jobName == 'police' then
        if onDuty then
            CreateDutyBlip()
        else
            RemoveDutyBlip()
        end
    end
    
    TriggerEvent('qb-duty:client:OnDutyStatusChanged', onDuty, jobName)
end)

function CreateDutyDisplay()
    if not Config.DutyDisplay.enabled then return end
    
    CreateThread(function()
        while true do
            Wait(0)
            
            if PlayerData.job and isJobAllowed(PlayerData.job.name) then
                if isOnDuty or Config.DutyDisplay.showWhenOffDuty then
                    local dutyText = isOnDuty and "~g~ON DUTY" or "~r~OFF DUTY"
                    local jobLabel = PlayerData.job.label or PlayerData.job.name
                    
                    local x, y = GetDutyDisplayPosition()
                    
                    SetTextFont(4)
                    SetTextScale(0.35, 0.35)
                    SetTextColour(255, 255, 255, 255)
                    SetTextDropshadow(0, 0, 0, 0, 255)
                    SetTextEdge(1, 0, 0, 0, 255)
                    SetTextEntry("STRING")
                    AddTextComponentString(string.format("%s\n%s", jobLabel:upper(), dutyText))
                    DrawText(x, y)
                end
            else
                Wait(1000)
            end
        end
    end)
end

function UpdateDutyDisplay()

end

function GetDutyDisplayPosition()
    local x, y = 0.0, 0.0
    
    if Config.DutyDisplay.position == 'top-left' then
        x, y = 0.02, 0.02
    elseif Config.DutyDisplay.position == 'top-right' then
        x, y = 0.85, 0.02
    elseif Config.DutyDisplay.position == 'bottom-left' then
        x, y = 0.02, 0.85
    elseif Config.DutyDisplay.position == 'bottom-right' then
        x, y = 0.85, 0.85
    end
    
    return x, y
end

function CreateDutyBlip()
    if dutyBlip then RemoveDutyBlip() end
    
    local ped = PlayerPedId()
    dutyBlip = AddBlipForEntity(ped)
    
    if currentJob == 'police' then
        SetBlipSprite(dutyBlip, 1)
        SetBlipColour(dutyBlip, 3)
        SetBlipAsShortRange(dutyBlip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString("Police Officer")
        EndTextCommandSetBlipName(dutyBlip)
    elseif currentJob == 'ambulance' then
        SetBlipSprite(dutyBlip, 1)
        SetBlipColour(dutyBlip, 1)
        SetBlipAsShortRange(dutyBlip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString("EMS")
        EndTextCommandSetBlipName(dutyBlip)
    end
end

function RemoveDutyBlip()
    if dutyBlip then
        RemoveBlip(dutyBlip)
        dutyBlip = nil
    end
end

function isJobAllowed(jobName)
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

exports('IsOnDuty', function()
    return isOnDuty
end)

exports('GetCurrentJob', function()
    return currentJob
end)

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        RemoveDutyBlip()
    end
end)