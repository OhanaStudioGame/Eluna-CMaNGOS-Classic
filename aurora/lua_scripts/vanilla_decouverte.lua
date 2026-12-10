--[[
    vanilla_decouverte.lua - Script de teleportation Eluna sur CMaNGOS Classic (Vanilla)

    1) A la connexion : message de bienvenue avec les infos du core.
    2) Commande .vanilla         : liste des destinations d'Azeroth.
       Commande .vanilla <numero>: teleportation vers la destination choisie.
       Commande .vanilla menu    : meme liste en menu gossip ouvert sur le joueur.

    Coordonnees reprises de la table game_tele de classic-db.
]]

local DESTINATIONS = {
    { nom = "Hurlevent",              map = 0, x = -8833.38, y = 628.628,  z = 94.0066, o = 1.06535  },
    { nom = "Forgefer",               map = 0, x = -4918.88, y = -940.406, z = 501.564, o = 5.42347  },
    { nom = "Darnassus",              map = 1, x = 9949.56,  y = 2284.21,  z = 1341.4,  o = 1.59587  },
    { nom = "Orgrimmar",              map = 1, x = 1629.36,  y = -4373.39, z = 31.2564, o = 3.54839  },
    { nom = "Les Pitons-du-Tonnerre", map = 1, x = -1277.37, y = 124.804,  z = 131.287, o = 5.22274  },
    { nom = "Fossoyeuse",             map = 0, x = 1584.07,  y = 241.987,  z = -52.1534, o = 0.049647 },
    { nom = "Gadgetzan",              map = 1, x = -7177.15, y = -3785.34, z = 8.36981, o = 6.10237  },
    { nom = "Baie-du-Butin",          map = 0, x = -14297.2, y = 530.993,  z = 8.77916, o = 3.98863  },
    { nom = "Mont Rochenoire",        map = 0, x = -7494.94, y = -1123.49, z = 265.547, o = 3.3092   },
    { nom = "Long-guet",              map = 1, x = 6725.69,  y = -4619.44, z = 720.909, o = 4.66802  },
}

local PREFIX   = "|cff00ccff[Eluna Vanilla]|r "
local MENU_ID  = 90002  -- identifiant libre pour notre menu gossip joueur
local NPC_TEXT = 1      -- texte par defaut du core ("Bonjour $N")

local function OnLogin(event, player)
    player:SendBroadcastMessage(PREFIX .. "Bienvenue |cffffff00" .. player:GetName() .. "|r !")
    player:SendBroadcastMessage(PREFIX .. "Core : " .. GetCoreName() .. " " .. GetCoreVersion()
        .. " (extension " .. GetCoreExpansion() .. ")")
    player:SendBroadcastMessage(PREFIX .. "Tape |cffffff00.vanilla|r pour voyager en Azeroth.")
end

local function ListDestinations(player)
    player:SendBroadcastMessage(PREFIX .. "Destinations disponibles :")
    for i, d in ipairs(DESTINATIONS) do
        player:SendBroadcastMessage("   |cffffff00" .. i .. "|r - " .. d.nom)
    end
    player:SendBroadcastMessage(PREFIX .. "Exemple : |cffffff00.vanilla 1|r pour Hurlevent, ou |cffffff00.vanilla menu|r pour le menu.")
end

local function TeleportTo(player, d)
    if player:IsInCombat() then
        player:SendBroadcastMessage(PREFIX .. "|cffff4040Impossible en combat.|r")
        return
    end
    player:SendBroadcastMessage(PREFIX .. "Direction |cffffff00" .. d.nom .. "|r !")
    player:Teleport(d.map, d.x, d.y, d.z, d.o)
end

local function ShowMenu(player)
    player:GossipClearMenu()
    for i, d in ipairs(DESTINATIONS) do
        player:GossipMenuAddItem(2, d.nom, 0, i)   -- icone 2 = taxi, intid = index de la destination
    end
    player:GossipMenuAddItem(0, "Fermer", 0, 0)
    player:GossipSendMenu(NPC_TEXT, player, MENU_ID) -- sender = le joueur lui-meme
end

local function OnGossipSelect(event, player, object, sender, intid, code)
    player:GossipComplete()
    local d = DESTINATIONS[intid]
    if d then TeleportTo(player, d) end
end

local function OnCommand(event, player, command)
    if not player then return end                 -- commande tapee dans la console : on ignore

    local cmd, arg = command:lower():match("^(%S+)%s*(.-)%s*$")
    if cmd ~= "vanilla" then return end               -- pas notre commande : on laisse le core la gerer

    if arg == "" then
        ListDestinations(player)
        return false                              -- false = commande traitee, le core ne l'affiche pas comme inconnue
    end

    if arg == "menu" then
        ShowMenu(player)
        return false
    end

    local d = DESTINATIONS[tonumber(arg)]
    if not d then
        player:SendBroadcastMessage(PREFIX .. "|cffff4040Numéro invalide.|r Tape .vanilla pour la liste.")
        return false
    end

    TeleportTo(player, d)
    return false
end

RegisterPlayerEvent(3,  OnLogin)    -- PLAYER_EVENT_ON_LOGIN
RegisterPlayerEvent(42, OnCommand)  -- PLAYER_EVENT_ON_COMMAND
RegisterPlayerGossipEvent(MENU_ID, 2, OnGossipSelect)  -- GOSSIP_EVENT_ON_SELECT
