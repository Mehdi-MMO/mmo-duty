# MMO Duty System

A flexible duty management system for QBCore that allows players to go on and off duty with customizable job filtering and user interface.

[![Discord](https://cdn.discordapp.com/attachments/715130970294059088/1044855172494532628/discord.png)](https://discord.gg/FqQFzndxZ4)

### Dependencies:
- qb-core

## Features

- **Simple Commands**: `/duty` and `/offduty` commands
- **Flexible Job Filtering**: Choose between whitelist, blacklist, or allow all jobs
- **Visual Indicators**: On screen duty status display
- **Duty Blips**: Optional map blips for on duty emergency services
- **Real time Updates**: Instant status updates when changing jobs

## Installation

1. Download the script and put it in your FiveM resources directory
2. Add the following to your server.cfg:

```
ensure mmo-duty
```

3. Restart your server

## Configuration

Edit `config.lua` to customize the duty system:

### Job Filtering Options

```lua
Config.JobMode = 'whitelist' -- 'whitelist', 'blacklist', 'all'
```

**Whitelist Mode** - Only specified jobs can use duty:
```lua
Config.JobMode = 'whitelist'
Config.AllowedJobs = {
    'police',
    'ambulance',
    'mechanic',
    'taxi'
}
```

**Blacklist Mode** - All jobs except specified ones can use duty:
```lua
Config.JobMode = 'blacklist'
Config.BlacklistedJobs = {
    'unemployed',
    'citizen'
}
```

**All Mode** - Every job can use duty commands:
```lua
Config.JobMode = 'all'
```

### Display Settings

```lua
Config.DutyDisplay = {
    enabled = true,                    -- Show duty status on screen
    position = 'top-right',           -- 'top-left', 'top-right', 'bottom-left', 'bottom-right'
    showWhenOffDuty = false           -- Show "OFF DUTY" text when off duty
}
```

## Commands

- `/duty` - Go on duty
- `/offduty` - Go off duty

## Preview

![Duty System Preview]()