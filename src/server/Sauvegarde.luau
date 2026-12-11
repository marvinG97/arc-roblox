-- Lecture et écriture des progressions dans le DataStore, la base clé-valeur de Roblox.
-- Ces appels passent par le réseau et peuvent échouer : pcall est l'équivalent de try/except.

local DataStoreService = game:GetService("DataStoreService")

local NOM_MAGASIN = "Progression_v1"
local ESSAIS = 3
local ATTENTE_ENTRE_ESSAIS = 2 -- secondes

local Sauvegarde = {}

-- L'ouverture échoue elle aussi si le jeu n'est pas enregistré sur Roblox.
local ouvert, magasin = pcall(function()
	return DataStoreService:GetDataStore(NOM_MAGASIN)
end)
if not ouvert then
	warn("[Sauvegarde] Magasin indisponible : " .. tostring(magasin))
end

local function cle(joueur)
	-- L'identifiant ne change jamais, contrairement au pseudo.
	return "Joueur_" .. joueur.UserId
end

local function essayer(nom, action)
	if not ouvert then
		return false
	end
	for essai = 1, ESSAIS do
		local reussi, resultat = pcall(action)
		if reussi then
			return true, resultat
		end
		warn("[Sauvegarde] " .. nom .. ", essai " .. essai .. " raté : " .. tostring(resultat))
		if essai < ESSAIS then
			task.wait(ATTENTE_ENTRE_ESSAIS)
		end
	end
	return false
end

local function estEntierPositif(valeur)
	return type(valeur) == "number" and valeur >= 0 and valeur % 1 == 0
end

-- Argent et niveau existent depuis la phase 2. Les autres champs, ajoutés ensuite, peuvent manquer.
local function estLisible(donnees)
	if type(donnees) ~= "table" or donnees.argent == nil or donnees.niveau == nil then
		return false
	end
	for _, valeur in donnees do
		if not estEntierPositif(valeur) then
			return false
		end
	end
	return true
end

-- Renvoie true et les données (nil pour un nouveau joueur), ou false si la lecture a échoué.
function Sauvegarde.charger(joueur)
	local reussi, donnees = essayer("Chargement", function()
		return magasin:GetAsync(cle(joueur))
	end)
	if not reussi then
		return false
	end
	-- Une sauvegarde illisible compte comme un échec : mieux vaut la garder que l'écraser.
	if donnees ~= nil and not estLisible(donnees) then
		warn("[Sauvegarde] Données illisibles pour " .. joueur.Name)
		return false
	end
	return true, donnees
end

function Sauvegarde.enregistrer(joueur, donnees)
	return (essayer("Enregistrement", function()
		magasin:SetAsync(cle(joueur), donnees, { joueur.UserId })
	end))
end

return Sauvegarde
