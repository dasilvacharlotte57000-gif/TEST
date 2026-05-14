-- Protection multiple load
print("##### [DEBUG] ranked.lua loaded - instance", math.random(10000,99999), "time", GetGameTimer(), GetCurrentResourceName())

local ESX = exports['es_extended']:getSharedObject()
local rankedCountdown, rankedDeathHandled, sessionKills, rankedRoundGuard = nil, false, 0, 0

local rankedState = {
    inQueue = false,
    inMatch = false,
    fightStarted = false,
    mapIndex = nil,
    mySpawnIndex = nil,
    score = { me = 0, enemy = 0 },
    mode = '1v1',
    teamLabel = 'MOI',
    enemyLabel = 'ENNEMI',
    twoVtwo = { inTeam = false, queued = false, captain = '', mate = '' }
}

RegisterNetEvent('pvp_spawn:rankedQueueJoined', function()
    rankedState.inQueue = true
    rankedState.mode = '1v1'
    ESX.ShowNotification('Tu es entré dans la file Ranked 1v1.')
    SendNUIMessage({ action = "ranked:update", data = rankedState })
end)
RegisterNetEvent('pvp_spawn:rankedQueueLeft', function()
    rankedState.inQueue = false
    ESX.ShowNotification('Tu as quitté la file Ranked.')
    SendNUIMessage({ action = "ranked:update", data = rankedState })
end)

RegisterNetEvent('pvp_spawn:rankedStartMatch', function(data)
    SetNuiFocus(false, false)
    SendNUIMessage({ action = "ranked:close" })
    rankedState.inQueue = false
    rankedState.inMatch = true
    rankedState.fightStarted = false
    rankedState.mapIndex = data.mapIndex
    rankedState.mySpawnIndex = data.spawnIndex
    rankedState.mode = data.mode or '1v1'
    rankedState.teamLabel = data.teamLabel or 'MOI'
    rankedState.enemyLabel = data.enemyLabel or 'ENNEMI'
    rankedState.score = { me = 0, enemy = 0 }
    rankedCountdown = nil
    rankedDeathHandled = false
    sessionKills = 0
    rankedRoundGuard = 0

    ESX.ShowNotification('~b~Match démarré !')
    SendNUIMessage({ action = "ranked:update", data = rankedState })
end)

RegisterNetEvent('pvp_spawn:rankedResetRound', function(data)
    -- PATCH ANTI-DOUBLON
    if rankedRoundGuard == 1 then
        return
    end
    rankedRoundGuard = 1

    rankedDeathHandled = false
    rankedState.fightStarted = false
    rankedCountdown = nil
    rankedState.score.me = data.myScore
    rankedState.score.enemy = data.enemyScore
    sessionKills = data.myScore or 0

    SendNUIMessage({
        action = "round:result",
        victory = (data.myScore or 0) > (data.enemyScore or 0),
        myScore = data.myScore or 0,
        enemyScore = data.enemyScore or 0
    })
    Wait(5000)
    SendNUIMessage({ action = "round:hideResult" })

    rankedCountdown = {
        time = 5,
        label = 'Prochain round dans',
        startedAt = GetGameTimer()
    }
    Wait(5000)
    rankedState.fightStarted = true
    SendNUIMessage({ action = "ranked:update", data = rankedState })
    rankedRoundGuard = 0
end)

RegisterNetEvent('pvp_spawn:rankedUpdateScore', function(myScore, enemyScore)
    if rankedRoundGuard == 2 then
        return
    end
    rankedRoundGuard = 2

    rankedState.score.me = myScore
    rankedState.score.enemy = enemyScore
    sessionKills = myScore or 0
    SendNUIMessage({ action = "ranked:update", data = rankedState })
end)

RegisterNetEvent('pvp_spawn:rankedEndMatch', function(win, myScore, enemyScore)
    rankedState.inMatch = false
    rankedState.fightStarted = false
    rankedState.mapIndex = nil
    rankedState.mySpawnIndex = nil
    rankedState.score = { me = 0, enemy = 0 }
    rankedCountdown = nil
    rankedDeathHandled = false
    rankedState.inQueue = false
    rankedState.mode = '1v1'
    rankedState.teamLabel = 'MOI'
    rankedState.enemyLabel = 'ENNEMI'
    sessionKills = 0

    ESX.ShowNotification(win and ('Tu as gagné le match ~g~%s-%s~s~'):format(myScore, enemyScore) or ('Tu as perdu le match ~r~%s-%s~s~'):format(myScore, enemyScore))
    SendNUIMessage({ action = "ranked:update", data = rankedState })
    SendNUIMessage({ action = "ranked:close" })
    SetNuiFocus(false, false)
    rankedRoundGuard = 0
end)

-- Timer UI PATCH : asynchrone anti-nil
CreateThread(function()
    while true do
        local timerData = rankedCountdown
        if timerData and timerData.startedAt and timerData.time and timerData.label then
            Wait(0)
            local elapsed = math.floor((GetGameTimer() - timerData.startedAt) / 1000)
            local remaining = timerData.time - elapsed
            if remaining <= 0 then
                rankedCountdown = nil
            else
                SetTextFont(4)
                SetTextProportional(1)
                SetTextScale(1.3, 1.3)
                SetTextColour(255, 255, 255, 255)
                SetTextCentre(true)
                SetTextEntry('STRING')
                AddTextComponentString(('%s\n~r~%s'):format(timerData.label, remaining))
                DrawText(0.5, 0.42)
            end
        else
            Wait(250)
        end
    end
end)
