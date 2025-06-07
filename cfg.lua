Config = {}

Config.JobMode = 'whitelist' -- 'whitelist', 'blacklist', 'all'

Config.AllowedJobs = {
    'police',
    'ambulance',
    'mechanic',
    'taxi',
    'lawyer',
    'judge',
    'cardealer',
}

Config.BlacklistedJobs = {
    'unemployed',
    'citizen',
}

Config.Notifications = {
    onDuty = 'You are now on duty!',
    offDuty = 'You are now off duty!',
    alreadyOnDuty = 'You are already on duty!',
    alreadyOffDuty = 'You are already off duty!',
    noPermission = 'You do not have permission to use this command!',
    jobNotAllowed = 'Your job does not support duty status!'
}

Config.ShowDutyInChat = true

Config.DutyDisplay = {
    enabled = true,
    position = 'top-right',
    showWhenOffDuty = false
}