-- Réglages de l'économie, réunis ici pour équilibrer le jeu sans toucher à la logique.
-- Un ModuleScript se charge avec require(), comme un import en Python.

return {
	DUREE_VIE_BLOC = 30, -- secondes avant suppression d'un bloc perdu
	INTERVALLE_SAUVEGARDE = 60, -- secondes entre deux sauvegardes automatiques

	-- Raretés, communes à toutes les ressources (docs/ressources.md).
	-- chance : entre 0 et 1 ; valeur et taille : multiplicateurs. La commune prend le reste des chances.
	RARETES = {
		Commune = { valeur = 1, taille = 1 },
		Rare = { chance = 0.005, valeur = 10, taille = 1.1 },
		Epique = { chance = 0.00005, valeur = 200, taille = 1.25 },
		Legendaire = { chance = 0.000005, valeur = 2000, taille = 1.5 },
	},

	-- Réglage de test : dans Studio seulement, multiplie les chances pour voir toutes les raretés.
	-- Avec ces valeurs : 30 % de rares, 20 % d'épiques, 10 % de légendaires.
	TEST_RARETES = false,
	MULTIPLICATEURS_TEST = { Rare = 60, Epique = 4000, Legendaire = 20000 },

	-- Ressources, dans l'ordre de déblocage (une liste de dictionnaires, en Python).
	-- cle : champ de la sauvegarde, à ne jamais renommer. « argent » est déjà la monnaie du joueur.
	-- chaine : 1 à droite, 2 à gauche. extracteur et bouton : noms des pièces du décor.
	-- valeur : valeur théorique d'un bloc commun, en $.
	-- cadence : secondes entre deux blocs. Sans cadenceDepart, le premier achat débloque la ressource.
	RESSOURCES = {
		{
			nom = "Fer",
			cle = "niveau",
			chaine = 1,
			extracteur = "Dropper",
			bouton = "BoutonAchat",
			valeur = 10,
			cadenceDepart = 1.5,
			-- Les prix du fer viennent du tableur docs/economie.xlsx.
			achats = {
				{ prix = 50, cadence = 1.2 },
				{ prix = 190, cadence = 1.0 },
				{ prix = 450, cadence = 0.75 },
				{ prix = 1200, cadence = 0.5 },
				{ prix = 2700, cadence = 0.35 },
			},
			variantes = {
				Commune = { nom = "Fer brut", couleur = Color3.fromHex("#8A6A5C") },
				Rare = { nom = "Fer poli", couleur = Color3.fromHex("#D0B0A2") },
				Epique = { nom = "Acier bleui", couleur = Color3.fromHex("#2450A8") },
				Legendaire = { nom = "Fer météorique", couleur = Color3.fromHex("#D8501C") },
			},
		},
		{
			nom = "Cuivre",
			cle = "cuivre",
			chaine = 2,
			extracteur = "Dropper2",
			bouton = "BoutonCuivre",
			valeur = 40,
			achats = {
				{ prix = 300, cadence = 2.5 },
				{ prix = 90, cadence = 2.1 },
				{ prix = 150, cadence = 1.8 },
				{ prix = 240, cadence = 1.5 },
				{ prix = 360, cadence = 1.2 },
			},
			variantes = {
				Commune = { nom = "Cuivre brut", couleur = Color3.fromHex("#B8683A") },
				Rare = { nom = "Cuivre poli", couleur = Color3.fromHex("#EDB08A") },
				Epique = { nom = "Cuivre vert-de-gris", couleur = Color3.fromHex("#148A62") },
				Legendaire = { nom = "Cuivre solaire", couleur = Color3.fromHex("#D89A10") },
			},
		},
		{
			nom = "Argent",
			cle = "argentMetal",
			chaine = 1,
			extracteur = "DropperArgent",
			bouton = "BoutonArgent",
			valeur = 120,
			achats = {
				{ prix = 1500, cadence = 2.5 },
				{ prix = 450, cadence = 2.1 },
				{ prix = 750, cadence = 1.8 },
				{ prix = 1200, cadence = 1.5 },
				{ prix = 1800, cadence = 1.2 },
			},
			variantes = {
				Commune = { nom = "Argent brut", couleur = Color3.fromHex("#A9ADB3") },
				Rare = { nom = "Argent poli", couleur = Color3.fromHex("#E6EBF0") },
				Epique = { nom = "Argent lunaire", couleur = Color3.fromHex("#7088B0") },
				Legendaire = { nom = "Argent stellaire", couleur = Color3.fromHex("#B8B8C8") },
			},
		},
		{
			nom = "Améthyste",
			cle = "amethyste",
			chaine = 2,
			extracteur = "DropperAmethyste",
			bouton = "BoutonAmethyste",
			valeur = 400,
			achats = {
				{ prix = 8000, cadence = 2.5 },
				{ prix = 2400, cadence = 2.1 },
				{ prix = 4000, cadence = 1.8 },
				{ prix = 6400, cadence = 1.5 },
				{ prix = 9600, cadence = 1.2 },
			},
			variantes = {
				Commune = { nom = "Améthyste brute", couleur = Color3.fromHex("#8E6BB0") },
				Rare = { nom = "Améthyste taillée", couleur = Color3.fromHex("#CDB0E8") },
				Epique = { nom = "Améthyste royale", couleur = Color3.fromHex("#6A1FB0") },
				Legendaire = { nom = "Améthyste du vide", couleur = Color3.fromHex("#3A0A60") },
			},
		},
		{
			nom = "Or",
			cle = "orMetal",
			chaine = 1,
			extracteur = "DropperOr",
			bouton = "BoutonOr",
			valeur = 1200,
			achats = {
				{ prix = 40000, cadence = 2.5 },
				{ prix = 12000, cadence = 2.1 },
				{ prix = 20000, cadence = 1.8 },
				{ prix = 32000, cadence = 1.5 },
				{ prix = 48000, cadence = 1.2 },
			},
			variantes = {
				Commune = { nom = "Pépite d'or", couleur = Color3.fromHex("#C9A227") },
				Rare = { nom = "Or poli", couleur = Color3.fromHex("#F2D675") },
				Epique = { nom = "Or rose", couleur = Color3.fromHex("#C85A70") },
				Legendaire = { nom = "Or impérial", couleur = Color3.fromHex("#D8A000") },
			},
		},
		{
			nom = "Saphir",
			cle = "saphir",
			chaine = 2,
			extracteur = "DropperSaphir",
			bouton = "BoutonSaphir",
			valeur = 4000,
			achats = {
				{ prix = 200000, cadence = 2.5 },
				{ prix = 60000, cadence = 2.1 },
				{ prix = 100000, cadence = 1.8 },
				{ prix = 160000, cadence = 1.5 },
				{ prix = 240000, cadence = 1.2 },
			},
			variantes = {
				Commune = { nom = "Saphir brut", couleur = Color3.fromHex("#2F4FA3") },
				Rare = { nom = "Saphir taillé", couleur = Color3.fromHex("#7FA0F0") },
				Epique = { nom = "Saphir étoilé", couleur = Color3.fromHex("#1038C0") },
				Legendaire = { nom = "Saphir abyssal", couleur = Color3.fromHex("#061A60") },
			},
		},
		{
			nom = "Platine",
			cle = "platine",
			chaine = 1,
			extracteur = "DropperPlatine",
			bouton = "BoutonPlatine",
			valeur = 12000,
			achats = {
				{ prix = 900000, cadence = 2.5 },
				{ prix = 270000, cadence = 2.1 },
				{ prix = 450000, cadence = 1.8 },
				{ prix = 720000, cadence = 1.5 },
				{ prix = 1100000, cadence = 1.2 },
			},
			variantes = {
				Commune = { nom = "Platine brut", couleur = Color3.fromHex("#D5D8DC") },
				Rare = { nom = "Platine poli", couleur = Color3.fromHex("#F6F8FA") },
				Epique = { nom = "Platine glacé", couleur = Color3.fromHex("#5AA8CC") },
				Legendaire = { nom = "Platine polaire", couleur = Color3.fromHex("#90A8C0") },
			},
		},
		{
			nom = "Diamant",
			cle = "diamant",
			chaine = 2,
			extracteur = "DropperDiamant",
			bouton = "BoutonDiamant",
			valeur = 40000,
			achats = {
				{ prix = 4000000, cadence = 2.5 },
				{ prix = 1200000, cadence = 2.1 },
				{ prix = 2000000, cadence = 1.8 },
				{ prix = 3200000, cadence = 1.5 },
				{ prix = 4800000, cadence = 1.2 },
			},
			variantes = {
				Commune = { nom = "Diamant brut", couleur = Color3.fromHex("#BFE6F2") },
				Rare = { nom = "Diamant taillé", couleur = Color3.fromHex("#E4F8FF") },
				Epique = { nom = "Diamant bleu", couleur = Color3.fromHex("#1E70D0") },
				Legendaire = { nom = "Diamant noir", couleur = Color3.fromHex("#0C0C14") },
			},
		},
		{
			nom = "Iridium",
			cle = "iridium",
			chaine = 1,
			extracteur = "DropperIridium",
			bouton = "BoutonIridium",
			valeur = 120000,
			achats = {
				{ prix = 18000000, cadence = 2.5 },
				{ prix = 5400000, cadence = 2.1 },
				{ prix = 9000000, cadence = 1.8 },
				{ prix = 14000000, cadence = 1.5 },
				{ prix = 22000000, cadence = 1.2 },
			},
			variantes = {
				Commune = { nom = "Iridium brut", couleur = Color3.fromHex("#4A4F5A") },
				Rare = { nom = "Iridium poli", couleur = Color3.fromHex("#8C94A4") },
				Epique = { nom = "Iridium irisé", couleur = Color3.fromHex("#8A30A8") },
				Legendaire = { nom = "Iridium cosmique", couleur = Color3.fromHex("#30208A") },
			},
		},
		{
			nom = "Arcite",
			cle = "arcite",
			chaine = 2,
			extracteur = "DropperArcite",
			bouton = "BoutonArcite",
			valeur = 400000,
			achats = {
				{ prix = 80000000, cadence = 2.5 },
				{ prix = 24000000, cadence = 2.1 },
				{ prix = 40000000, cadence = 1.8 },
				{ prix = 64000000, cadence = 1.5 },
				{ prix = 96000000, cadence = 1.2 },
			},
			variantes = {
				Commune = { nom = "Arcite brute", couleur = Color3.fromHex("#19C3D9") },
				Rare = { nom = "Arcite chargée", couleur = Color3.fromHex("#8AF0FF") },
				Epique = { nom = "Arcite foudroyante", couleur = Color3.fromHex("#C0B810") },
				Legendaire = { nom = "Cœur d'arc", couleur = Color3.fromHex("#30C8E8") },
			},
		},
	},

	-- Bonus pour toute l'usine (docs/ressources.md). depart : valeur sans achat.
	-- cle : champ de la sauvegarde, à ne jamais renommer.
	BONUS = {
		{
			cle = "prospection",
			nom = "Prospection",
			bouton = "BoutonProspection",
			depart = 1, -- multiplie les chances de rareté
			achats = {
				{ prix = 1000, valeur = 1.5, texte = "raretés ×1,5" },
				{ prix = 15000, valeur = 2, texte = "raretés ×2" },
				{ prix = 300000, valeur = 3, texte = "raretés ×3" },
				{ prix = 5000000, valeur = 4, texte = "raretés ×4" },
				{ prix = 60000000, valeur = 5, texte = "raretés ×5" },
			},
		},
		{
			cle = "filon",
			nom = "Filon double",
			bouton = "BoutonFilon",
			depart = 0, -- chance qu'un bloc soit payé deux fois
			achats = {
				{ prix = 800, valeur = 0.05, texte = "5 %" },
				{ prix = 12000, valeur = 0.10, texte = "10 %" },
				{ prix = 200000, valeur = 0.15, texte = "15 %" },
				{ prix = 4000000, valeur = 0.20, texte = "20 %" },
				{ prix = 50000000, valeur = 0.25, texte = "25 %" },
			},
		},
		{
			cle = "tapis",
			nom = "Tapis rapide",
			bouton = "BoutonTapis",
			depart = 8, -- studs par seconde (1 stud = environ 28 cm)
			achats = {
				{ prix = 400, valeur = 10, texte = "+25 %" },
				{ prix = 20000, valeur = 12, texte = "+50 %" },
				{ prix = 600000, valeur = 16, texte = "+100 %" },
			},
		},
		{
			cle = "bottes",
			nom = "Bottes de chantier",
			bouton = "BoutonBottes",
			depart = 16, -- studs par seconde ; 16 est la marche normale de Roblox
			achats = {
				{ prix = 150, valeur = 18, texte = "+12 %" },
				{ prix = 5000, valeur = 20, texte = "+25 %" },
				{ prix = 100000, valeur = 22, texte = "+37 %" },
			},
		},
	},

	-- Rebirth : recommencer de zéro contre des gains augmentés pour toujours.
	REBIRTH = {
		requiert = "arcite", -- cle de la ressource à débloquer d'abord
		garde = { bottes = true }, -- cles des améliorations conservées
		gain = 1, -- ajouté au multiplicateur à chaque fois : ×2, ×3, ×4...
		dureeAppui = 3, -- secondes d'appui, pour ne pas tout effacer par erreur
	},

	-- Emplacements des tycoons autour du point de départ : position au sol et rotation en degrés.
	-- Leur nombre doit être égal au nombre maximal de joueurs par serveur, réglé sur Roblox.
	EMPLACEMENTS = {
		{ x = 0, rotation = 0 },
		{ x = 0, rotation = 180 },
		{ x = 56, rotation = 0 },
		{ x = -56, rotation = 180 },
		{ x = -56, rotation = 0 },
		{ x = 56, rotation = 180 },
	},

	-- Machines de traitement, dans l'ordre d'achat (docs/ressources.md).
	-- prix : pour la chaîne 1, puis pour la chaîne 2.
	-- rendement : part de la valeur théorique réellement payée, entre 0 et 1.
	MACHINE_DEPART = { nom = "Broyeur usé", rendement = 0.5, couleur = Color3.fromHex("#6B5B4E") },
	MACHINES = {
		{ prix = { 250, 500 }, nom = "Broyeur réglé", rendement = 0.6, couleur = Color3.fromHex("#4F7A5A") },
		{ prix = { 2500, 10000 }, nom = "Four classique", rendement = 0.7, couleur = Color3.fromHex("#A65A3A") },
		{ prix = { 50000, 250000 }, nom = "Four à arc", rendement = 0.8, couleur = Color3.fromHex("#3F6FB5") },
		{ prix = { 1200000, 5000000 }, nom = "Four à arc sous vide", rendement = 0.88, couleur = Color3.fromHex("#6A4FB0") },
		{ prix = { 24000000, 100000000 }, nom = "Raffinerie à plasma", rendement = 0.95, couleur = Color3.fromHex("#B04F9A") },
	},
}
