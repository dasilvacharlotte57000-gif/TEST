local ESX = exports['es_extended']:getSharedObject()

-- Créateur de personnage simple (sexe, skin de base), pour ESX/skinloader

-- Commande pour ouvrir le créateur
RegisterCommand('createur', function()
    OpenCreator()
end, false)

function OpenCreator()
    ESX.UI.Menu.Open('default', GetCurrentResourceName(), 'creator_menu', {
        title    = "Création de personnage",
        align    = 'top-left',
        elements = {
            { label = "Homme", value = "male" },
            { label = "Femme", value = "female" }
        }
    }, function(data, menu)
        menu.close()
        local sex = data.current.value
        -- Applique le skin ESX de base (avec skinchanger)
        if sex == "male" then
            TriggerEvent('skinchanger:loadDefaultModel', true)
            Wait(300)
            TriggerEvent('esx_skin:setLastSkin', {
                sex = 0,
                model = "mp_m_freemode_01"
            })
            TriggerServerEvent('esx_skin:save', {
                sex = 0,
                model = "mp_m_freemode_01"
            })
        else
            TriggerEvent('skinchanger:loadDefaultModel', false)
            Wait(300)
            TriggerEvent('esx_skin:setLastSkin', {
                sex = 1,
                model = "mp_f_freemode_01"
            })
            TriggerServerEvent('esx_skin:save', {
                sex = 1,
                model = "mp_f_freemode_01"
            })
        end
        ESX.ShowNotification("Skin de base appliqué ! Utilise la boutique ou le coiffeur pour la customisation complète.")
    end, function(data, menu)
        menu.close()
    end)
end

-- Ouvre le menu au premier spawn si aucun skin n'est enregistré (optionnel/ recommandé)
AddEventHandler('playerSpawned', function()
    ESX.TriggerServerCallback('esx_skin:getPlayerSkin', function(skin)
        if not skin or not skin.sex then
            OpenCreator()
            ESX.ShowNotification("Bienvenue ! Commence par créer ton personnage.")
        end
    end)
end)
