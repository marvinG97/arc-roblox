-- Tirage au hasard de la rareté d'un bloc.

local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local Config = require(ServerScriptService:WaitForChild("Config"))

local Tirage = {}

-- Chance d'une rareté, entre 0 et 1. Exemple : chance("Rare") vaut 0.005, soit 0,5 %.
-- Le réglage de test ne s'applique que dans Studio, jamais dans le jeu en ligne.
local function chance(rarete)
	local base = Config.RARETES[rarete].chance
	if Config.TEST_RARETES and RunService:IsStudio() then
		return base * Config.MULTIPLICATEURS_TEST[rarete]
	end
	return base
end

-- Renvoie "Legendaire", "Epique", "Rare" ou "Commune" (sans accent).
-- prospection : bonus du joueur, qui multiplie chaque chance (1 sans achat).
function Tirage.tirerRarete(prospection)
	-- Un seul nombre par bloc. Chaque rareté occupe une tranche entre 0 et 1, d'où les additions.
	local nombre = math.random()
	local seuilLegendaire = chance("Legendaire") * prospection
	local seuilEpique = seuilLegendaire + chance("Epique") * prospection
	local seuilRare = seuilEpique + chance("Rare") * prospection

	if nombre < seuilLegendaire then
		return "Legendaire"
	elseif nombre < seuilEpique then
		return "Epique"
	elseif nombre < seuilRare then
		return "Rare"
	end
	return "Commune"
end

return Tirage
