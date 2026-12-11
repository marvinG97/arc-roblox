-- Boucle de base du tycoon : tout est calculé par le serveur.
-- Chaque joueur reçoit son propre tycoon, copié depuis un modèle et retiré à son départ.

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ServerScriptService:WaitForChild("Config"))
local Sauvegarde = require(ServerScriptService:WaitForChild("Sauvegarde"))

local modeleTycoon = ServerStorage:WaitForChild("ModeleTycoon")

local COULEUR_A_VENDRE = Color3.fromRGB(217, 64, 64)
local COULEUR_ACHETE = Color3.fromRGB(90, 90, 90)
local CENTRE_MODELE = CFrame.new(10, 0, 0) -- point du modèle posé sur l'emplacement
local ENTREE = CFrame.new(-10, 4, -30) -- arrivée du joueur, par rapport à l'emplacement
local DELAI_REFUS = 1 -- secondes entre deux messages « pas assez d'argent »
local DELAI_FERMETURE = 25 -- Roblox coupe le serveur 30 s après la demande d'arrêt

-- Un dictionnaire joueur -> { argent, niveau, pret, sauvegardable, ecriture, tycoon, emplacement }.
local progressions = {}
-- Un dictionnaire numéro d'emplacement -> joueur. Une clé absente vaut nil, l'équivalent de None.
local occupants = {}
local sauvegardesEnCours = 0

-- Les messages détaillés ne servent qu'aux tests dans Studio.
local function tracer(message)
	if RunService:IsStudio() then
		print(message)
	end
end

-- Améliorations

local function cadenceActuelle(progression)
	local niveau = Config.NIVEAUX[progression.niveau] -- nil au niveau 0
	return if niveau then niveau.cadence else Config.CADENCE_DEPART
end

local function afficherBouton(progression)
	local bouton = progression.tycoon.BoutonAchat
	local texte = bouton.Etiquette.Texte
	local suivant = Config.NIVEAUX[progression.niveau + 1]
	if suivant then
		bouton.Color = COULEUR_A_VENDRE
		texte.Text = "Cadence niveau " .. progression.niveau + 1 .. " : " .. suivant.prix .. " $"
	else
		bouton.Color = COULEUR_ACHETE
		texte.Text = "Cadence au maximum"
	end
	if not progression.sauvegardable then
		texte.Text ..= "\n(sauvegarde indisponible)"
	end
end

local function acheterAmelioration(proprietaire, progression, partieTouchante)
	-- Seul le propriétaire achète : un visiteur sur le bouton ne dépense rien.
	if Players:GetPlayerFromCharacter(partieTouchante.Parent) ~= proprietaire then
		return
	end
	local suivant = Config.NIVEAUX[progression.niveau + 1]
	if not suivant then
		return
	end

	local argent = progression.argent
	if argent.Value < suivant.prix then
		if os.clock() - progression.dernierRefus >= DELAI_REFUS then
			progression.dernierRefus = os.clock()
			tracer("[Achat] " .. proprietaire.Name .. " refusé : " .. argent.Value .. " $ sur " .. suivant.prix .. " $")
		end
		return
	end

	argent.Value -= suivant.prix
	progression.niveau += 1
	afficherBouton(progression)
	tracer("[Achat] " .. proprietaire.Name .. " : niveau " .. progression.niveau .. ", reste " .. argent.Value .. " $")
end

-- Touched ne se déclenche qu'au mouvement : un joueur qui attend, immobile sur le bouton,
-- ne serait pas vu. On regarde donc aussi qui se trouve juste au-dessus.
local function verifierBouton(proprietaire, progression)
	local bouton = progression.tycoon.BoutonAchat
	local zone = bouton.Size + Vector3.new(0, 4, 0)
	for _, partie in Workspace:GetPartBoundsInBox(bouton.CFrame, zone) do
		acheterAmelioration(proprietaire, progression, partie)
	end
end

-- Dropper et collecteur

local function creerBloc(tycoon)
	local bloc = Instance.new("Part")
	bloc.Name = "Bloc"
	bloc.Size = Vector3.new(2, 2, 2)
	bloc.Color = Color3.fromRGB(255, 170, 0)
	bloc.CFrame = tycoon.Dropper.CFrame * CFrame.new(0, -3, 0)
	bloc.Parent = tycoon.Blocs
	-- Le serveur garde la main sur la physique : un joueur ne peut pas déplacer le bloc à sa guise.
	bloc:SetNetworkOwner(nil)
	Debris:AddItem(bloc, Config.DUREE_VIE_BLOC)
end

local function encaisserBloc(proprietaire, progression, bloc)
	-- Un bloc détruit n'a plus de parent : ce test évite aussi de le payer deux fois.
	if bloc.Parent ~= progression.tycoon.Blocs then
		return
	end
	bloc:Destroy()
	progression.argent.Value += Config.GAIN_PAR_BLOC
	tracer("[Collecteur] " .. proprietaire.Name .. " : " .. progression.argent.Value .. " $")
	verifierBouton(proprietaire, progression)
end

local function produire(progression, tycoon)
	while true do
		task.wait(cadenceActuelle(progression))
		if progression.tycoon ~= tycoon then
			return -- le joueur est parti
		end
		creerBloc(tycoon)
	end
end

-- Attribution des emplacements

local function repere(numero)
	local emplacement = Config.EMPLACEMENTS[numero]
	return CFrame.new(emplacement.x, 0, 0) * CFrame.Angles(0, math.rad(emplacement.rotation), 0)
end

local function placerPersonnage(joueur, personnage)
	task.wait() -- Roblox place d'abord le personnage au point de départ commun
	local progression = progressions[joueur]
	if progression and progression.emplacement and personnage.Parent then
		personnage:PivotTo(repere(progression.emplacement) * ENTREE)
	end
end

local function emplacementLibre()
	for numero = 1, #Config.EMPLACEMENTS do
		if not occupants[numero] then
			return numero
		end
	end
	return nil
end

local function attribuerTycoon(joueur, progression)
	local numero = emplacementLibre()
	if not numero then
		warn("[Tycoon] Aucun emplacement libre pour " .. joueur.Name)
		return
	end
	occupants[numero] = joueur
	progression.emplacement = numero

	local tycoon = modeleTycoon:Clone()
	tycoon.Name = "Tycoon_" .. joueur.Name
	tycoon.WorldPivot = CENTRE_MODELE
	tycoon:PivotTo(repere(numero))
	-- Le tapis est ancré : il ne bouge pas, mais sa vitesse entraîne ce qui est posé dessus.
	local tapis = tycoon.Convoyeur
	tapis.AssemblyLinearVelocity = tapis.CFrame.LookVector * Config.VITESSE_CONVOYEUR
	tycoon.Enseigne.Etiquette.Texte.Text = "Tycoon de " .. joueur.DisplayName
	progression.tycoon = tycoon
	afficherBouton(progression)

	-- Ces connexions disparaissent avec le tycoon, au départ du joueur.
	tycoon.Collecteur.Touched:Connect(function(bloc)
		encaisserBloc(joueur, progression, bloc)
	end)
	tycoon.BoutonAchat.Touched:Connect(function(partie)
		acheterAmelioration(joueur, progression, partie)
	end)
	tycoon.Parent = Workspace

	print("[Tycoon] Emplacement " .. numero .. " attribué à " .. joueur.Name)
	task.spawn(produire, progression, tycoon)
	if joueur.Character then
		task.spawn(placerPersonnage, joueur, joueur.Character)
	end
end

local function libererTycoon(joueur, progression)
	local numero = progression.emplacement
	if not numero then
		return
	end
	occupants[numero] = nil
	progression.tycoon:Destroy()
	progression.tycoon = nil
	progression.emplacement = nil
	print("[Tycoon] Emplacement " .. numero .. " libéré par " .. joueur.Name)

	-- Un joueur arrivé quand tout était pris attend peut-être une place.
	for autre, enAttente in progressions do
		if enAttente.pret and not enAttente.tycoon then
			attribuerTycoon(autre, enAttente)
			break
		end
	end
end

-- Sauvegarde

local function enregistrer(joueur, progression)
	-- Après un chargement raté, on n'écrit rien : la vraie sauvegarde serait écrasée.
	if not progression.pret or not progression.sauvegardable then
		return
	end

	sauvegardesEnCours += 1
	-- Une seule écriture à la fois par joueur, pour que la plus récente gagne.
	while progression.ecriture do
		task.wait()
	end
	progression.ecriture = true
	local donnees = { argent = progression.argent.Value, niveau = progression.niveau }
	if Sauvegarde.enregistrer(joueur, donnees) then
		print("[Sauvegarde] " .. joueur.Name .. " : " .. donnees.argent .. " $, niveau " .. donnees.niveau)
	end
	progression.ecriture = false
	sauvegardesEnCours -= 1
end

-- Arrivée et départ

local function accueillirJoueur(joueur)
	if progressions[joueur] then
		return
	end
	local progression = { niveau = 0, pret = false, sauvegardable = false, ecriture = false, dernierRefus = 0 }
	progressions[joueur] = progression
	joueur.CharacterAdded:Connect(function(personnage)
		placerPersonnage(joueur, personnage)
	end)

	local charge, donnees = Sauvegarde.charger(joueur)
	-- Le chargement prend du temps : le joueur a pu partir entre-temps.
	if progressions[joueur] ~= progression then
		return
	end

	-- Un dossier nommé « leaderstats » s'affiche tout seul dans le tableau des scores.
	local scores = Instance.new("Folder")
	scores.Name = "leaderstats"
	local argent = Instance.new("IntValue")
	argent.Name = "Argent"
	argent.Parent = scores
	if donnees then
		argent.Value = donnees.argent
		progression.niveau = math.min(donnees.niveau, #Config.NIVEAUX)
	end
	scores.Parent = joueur

	progression.argent = argent
	progression.sauvegardable = charge
	progression.pret = true
	if charge then
		print("[Chargement] " .. joueur.Name .. " : " .. argent.Value .. " $, niveau " .. progression.niveau)
	else
		warn("[Chargement] Raté pour " .. joueur.Name .. " : sa partie ne sera pas sauvegardée")
	end

	attribuerTycoon(joueur, progression)
end

local function quitter(joueur)
	local progression = progressions[joueur]
	if not progression then
		return -- déjà traité : départ et fermeture du serveur peuvent se suivre
	end
	progressions[joueur] = nil
	libererTycoon(joueur, progression)
	enregistrer(joueur, progression)
end

local function fermerServeur()
	for _, joueur in Players:GetPlayers() do
		task.spawn(quitter, joueur) -- en parallèle, comme asyncio.create_task
	end
	local limite = os.clock() + DELAI_FERMETURE
	while sauvegardesEnCours > 0 and os.clock() < limite do
		task.wait()
	end
end

Players.PlayerAdded:Connect(accueillirJoueur)
Players.PlayerRemoving:Connect(quitter)
game:BindToClose(fermerServeur)
-- Un joueur peut être arrivé avant que ce script démarre.
for _, joueur in Players:GetPlayers() do
	task.spawn(accueillirJoueur, joueur)
end

while true do
	task.wait(Config.INTERVALLE_SAUVEGARDE)
	for joueur, progression in progressions do
		task.spawn(enregistrer, joueur, progression)
	end
end
