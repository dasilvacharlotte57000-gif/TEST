local ESX = exports['es_extended']:getSharedObject()

-- File d'attente pour le ranked
local rankedQueue, rankedMatches, playerToMatch = {}, {}, {}

-- Patch anti-doublon file
local function RemoveFromQueue(src)
    for i = #rankedQueue, 1, -1 do
        if rankedQueue[i] == src then
            table.remove(rankedQueue, i)
        end
    end
end

RegisterNetEvent('pvp_spawn:rankedJoinQueue', function()
    local src = source

    -- Patch anti-doublon : on supprime toutes les occurrences avant d'ajouter
    RemoveFromQueue(src)

    if playerToMatch[src] then
        TriggerClientEvent('esx:showNotification', src, 'Tu es déjà en match.')
        return
    end

    table.insert(rankedQueue, src)
    TriggerClientEvent('pvp_spawn:rankedQueueJoined', src)
    TryStartRankedMatches()
end)

RegisterNetEvent('pvp_spawn:rankedLeaveQueue', function()
    local src = source
    RemoveFromQueue(src)
    TriggerClientEvent('pvp_spawn:rankedQueueLeft', src)
end)

function TryStartRankedMatches()
    while #rankedQueue >= 2 do
        local player1, player2 = rankedQueue[1], rankedQueue[2]
        if not player1 or not player2 then break end
        if player1 == player2 then
            table.remove(rankedQueue, 1); break
        end

        table.remove(rankedQueue, 1)
        table.remove(rankedQueue, 1)

        local matchId = ('ranked_%s_%s'):format(player1, player2)
        rankedMatches[matchId] = {
            mode = '1v1',
            players = {
                [player1] = { spawnIndex = 1, side = 'A', alive = true },
                [player2] = { spawnIndex = 2, side = 'B', alive = true }
            },
            teamScores = { A = 0, B = 0 },
            roundGuard = false,
            finished = false,
            mapIndex = 1 -- à randomiser selon config !
        }
        playerToMatch[player1] = matchId
        playerToMatch[player2] = matchId
        -- Envoi à chaque joueur une seule fois !
        TriggerClientEvent('pvp_spawn:rankedStartMatch', player1, {
            mapIndex = 1,
            spawnIndex = 1,
            mode = '1v1',
            teamLabel = 'MOI',
            enemyLabel = 'ENNEMI'
        })
        TriggerClientEvent('pvp_spawn:rankedStartMatch', player2, {
            mapIndex = 1,
            spawnIndex = 2,
            mode = '1v1',
            teamLabel = 'MOI',
            enemyLabel = 'ENNEMI'
        })
    end
end

RegisterNetEvent('pvp_spawn:rankedPlayerDied', function()
    local src = source
    local matchId = playerToMatch[src]
    if not matchId then return end

    local match = rankedMatches[matchId]
    if not match or match.finished then return end

    local playerData = match.players[src]
    if not playerData then return end
    if playerData.alive == false then return end

    playerData.alive = false
    if match.roundGuard then return end
    match.roundGuard = true

    -- 1v1 seulement
    if match.mode == '1v1' then
        local winnerSide = (playerData.side == 'A') and 'B' or 'A'
        match.teamScores[winnerSide] = (match.teamScores[winnerSide] or 0) + 1

        -- PATCH anti-doublon
        local antiDoublon, cleanedPlayers = {}, {}
        for pid, data in pairs(match.players) do
            if not antiDoublon[pid] then
                cleanedPlayers[pid] = data
                antiDoublon[pid] = true
            end
        end
        match.players = cleanedPlayers

        -- Envoi une seule fois à chaque joueur
        for playerId, data in pairs(match.players) do
            data.alive = true
            local myScore = data.side == 'A' and (match.teamScores.A or 0) or (match.teamScores.B or 0)
            local enemyScore = data.side == 'A' and (match.teamScores.B or 0) or (match.teamScores.A or 0)
            TriggerClientEvent('pvp_spawn:rankedResetRound', playerId, {
                mapIndex = match.mapIndex,
                spawnIndex = data.spawnIndex,
                myScore = myScore,
                enemyScore = enemyScore,
                mode = match.mode
            })
        end

        SetTimeout(3000, function()
            if rankedMatches[matchId] and not rankedMatches[matchId].finished then
                rankedMatches[matchId].roundGuard = false
            end
        end)
        return
    end
end)

RegisterNetEvent('playerDropped', function()
    local src = source
    RemoveFromQueue(src)
    if playerToMatch[src] then playerToMatch[src] = nil end
end)
