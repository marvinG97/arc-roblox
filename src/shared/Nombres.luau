-- Écriture des montants, commune au serveur (boutons) et à l'écran du joueur.

local Nombres = {}

local UNITES = {
	{ seuil = 1e12, nom = " T $" },
	{ seuil = 1e9, nom = " Md $" },
	{ seuil = 1e6, nom = " M $" },
}

-- 1200 devient « 1 200 $ », 1250000 « 1,2 M $ » et 3000000000 « 3 Md $ ».
function Nombres.formater(montant)
	for _, unite in UNITES do
		if montant >= unite.seuil then
			-- Arrondi vers le bas : ne jamais afficher plus que ce que le joueur possède.
			local dixiemes = math.floor(montant * 10 / unite.seuil)
			local texte = string.format("%.1f", dixiemes / 10):gsub("%.0$", ""):gsub("%.", ",")
			return texte .. unite.nom
		end
	end
	local groupes = tostring(montant):reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")
	return groupes .. " $"
end

return Nombres
