-- Boucle de base du tycoon : tout est calculé par le serveur.
-- Chaque joueur reçoit son propre tycoon, copié depuis un modèle et retiré à son départ.

local Debris = game:GetService("Debris")
local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ServerScriptService:WaitForChild("Config"))
local Nombres = require(ReplicatedStorage:WaitForChild("Partage"):WaitForChild("Nombres"))
local Sauvegarde = require(ServerScriptService:WaitForChild("Sauvegarde"))
local Tirage = require(ServerScriptService:WaitForChild("Tirage"))
local Variantes = require(ServerScriptService:WaitForChild("Variantes"))

local trouvaille = ReplicatedStorage:WaitForChild("Trouvaille") -- prévient les écrans des joueurs
local modeleTycoon = ServerStorage:WaitForChild("ModeleTycoon")

local COULEUR_A_VENDRE = Color3.fromRGB(217, 64, 64)
local COULEUR_ACHETE = Color3.fromRGB(90, 90, 90)
local CENTRE_MODELE = CFrame.new(0, 0, 0) -- point du modèle posé sur l'emplacement
local ENTREE = CFrame.new(0, 4, -14) -- arrivée du joueur, par rapport à l'emplacement
local DELAI_REFUS = 1 -- secondes entre deux messages « pas assez d'argent »
local ATTENTE_DEBLOCAGE = 0.5 -- secondes entre deux vérifications d'une ressource verrouillée
local PORTEE_A_VENDRE = 40 -- distance en studs où l'étiquette d'un bouton reste visible
local PORTEE_ACHETE = 18
local GROUPE_BLOCS = "Blocs"
local DELAI_FERMETURE = 25 -- Roblox coupe le serveur 30 s après la demande d'arrêt

-- Les blocs se traversent : à la cadence maximale, les plus gros s'empileraient et tomberaient du tapis.
PhysicsService:RegisterCollisionGroup(GROUPE_BLOCS)
PhysicsService:CollisionGroupSetCollidable(GROUPE_BLOCS, GROUPE_BLOCS, false)

-- Un dictionnaire joueur -> { argent, rebirths, un niveau par amélioration, pret, sauvegardable, ecriture, tycoon, emplacement }.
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

-- Les prix des machines dépendent de la chaîne ; le reste est commun.
local function machinesDeLaChaine(numero)
	local achats = {}
	for rang, machine in Config.MACHINES do
		achats[rang] = {
			prix = machine.prix[numero],
			nom = machine.nom,
			rendement = machine.rendement,
			couleur = machine.couleur,
		}
	end
	return achats
end

local function decrireMachine(achat)
	return achat.nom .. "\nrendement " .. math.round(achat.rendement * 100) .. " %"
end

-- Deux chaînes, chacune avec son tapis et sa machine (noms des pièces du modèle).
local CHAINES = {
	{ tapis = "Convoyeur", corps = "Collecteur" },
	{ tapis = "Convoyeur2", corps = "Collecteur2" },
}

-- Une entrée par bouton. cle est le champ de la progression qui compte les achats, et le nom
-- du champ sauvegardé : ne jamais le renommer. progression[cle] se lit comme
-- progression["niveau"] dans un dictionnaire Python.
-- requiert : ressource à débloquer avant que le bouton apparaisse.
local AMELIORATIONS = {}

for rang, ressource in Config.RESSOURCES do
	table.insert(AMELIORATIONS, {
		cle = ressource.cle,
		bouton = ressource.bouton,
		achats = ressource.achats,
		requiert = Config.RESSOURCES[rang - 1], -- nil pour la première
		texteMaximum = ressource.nom .. "\nau maximum",
		decrire = function(_, numero)
			if ressource.cadenceDepart then
				return ressource.nom .. ", cadence " .. numero
			end
			return if numero == 1
				then "Débloquer : " .. ressource.nom
				else ressource.nom .. ", cadence " .. numero - 1
		end,
	})
end

for numero, chaine in CHAINES do
	chaine.machine = {
		cle = if numero == 1 then "machine" else "machine" .. numero,
		bouton = if numero == 1 then "BoutonMachine" else "BoutonMachine" .. numero,
		achats = machinesDeLaChaine(numero),
		texteMaximum = "Machine\nau maximum",
		decrire = decrireMachine,
	}
	-- La machine est livrée avec la première ressource de sa chaîne.
	for _, ressource in Config.RESSOURCES do
		if ressource.chaine == numero then
			chaine.machine.requiert = ressource
			break
		end
	end
	table.insert(AMELIORATIONS, chaine.machine)
end

local BONUS = {} -- un dictionnaire cle -> bonus
for _, bonus in Config.BONUS do
	BONUS[bonus.cle] = bonus
	table.insert(AMELIORATIONS, {
		cle = bonus.cle,
		bouton = bonus.bouton,
		achats = bonus.achats,
		texteMaximum = bonus.nom .. "\nau maximum",
		decrire = function(achat)
			return bonus.nom .. "\n" .. achat.texte
		end,
	})
end

local function valeurBonus(progression, cle)
	local achat = BONUS[cle].achats[progression[cle]]
	return if achat then achat.valeur else BONUS[cle].depart
end

-- Renvoie nil tant que la ressource n'est pas débloquée.
local function cadenceActuelle(progression, ressource)
	local achat = ressource.achats[progression[ressource.cle]]
	return if achat then achat.cadence else ressource.cadenceDepart
end

local function estAccessible(progression, amelioration)
	return amelioration.requiert == nil or cadenceActuelle(progression, amelioration.requiert) ~= nil
end

local function rebirthAccessible(progression)
	return progression[Config.REBIRTH.requiert] > 0
end

local function multiplicateurRebirth(rebirths)
	return 1 + rebirths * Config.REBIRTH.gain
end

local function machineActuelle(progression, chaine)
	return chaine.machine.achats[progression[chaine.machine.cle]] or Config.MACHINE_DEPART
end

local function montrer(piece, visible)
	piece.Transparency = if visible then 0 else 1
	piece.CanCollide = visible
end

local function afficherBouton(progression, amelioration)
	local bouton = progression.tycoon[amelioration.bouton]
	local texte = bouton.Etiquette.Texte
	local numero = progression[amelioration.cle] + 1
	local suivant = amelioration.achats[numero]
	-- Un bouton inaccessible est caché : l'usine grandit au fil des achats.
	montrer(bouton, estAccessible(progression, amelioration))
	bouton.Etiquette.Enabled = estAccessible(progression, amelioration)
	bouton.Etiquette.MaxDistance = if suivant then PORTEE_A_VENDRE else PORTEE_ACHETE
	if suivant then
		bouton.Color = COULEUR_A_VENDRE
		texte.Text = amelioration.decrire(suivant, numero) .. "\n" .. Nombres.formater(suivant.prix)
	else
		bouton.Color = COULEUR_ACHETE
		texte.Text = amelioration.texteMaximum
	end
	if not progression.sauvegardable then
		texte.Text ..= "\n(sauvegarde indisponible)"
	end
end

local function afficherMachine(progression, chaine)
	local machine = machineActuelle(progression, chaine)
	local corps = progression.tycoon[chaine.corps]
	corps.Color = machine.couleur
	corps.Etiquette.Texte.Text = machine.nom .. "\nrendement " .. math.round(machine.rendement * 100) .. " %"
end

local function afficherRebirth(progression)
	local socle = progression.tycoon.SocleRebirth
	local accessible = rebirthAccessible(progression)
	montrer(socle, accessible)
	socle.Etiquette.Enabled = accessible
	socle.Invite.Enabled = accessible
	socle.Etiquette.Texte.Text = "Rebirth : gains ×"
		.. multiplicateurRebirth(progression.rebirths.Value + 1)
		.. "\nl'usine repart de zéro,\nsauf les bottes"
end

local function afficherAmeliorations(progression)
	for _, amelioration in AMELIORATIONS do
		afficherBouton(progression, amelioration)
	end
	for _, chaine in CHAINES do
		afficherMachine(progression, chaine)
	end
	for _, ressource in Config.RESSOURCES do
		montrer(progression.tycoon[ressource.extracteur], cadenceActuelle(progression, ressource) ~= nil)
	end
	afficherRebirth(progression)
end

-- Prospection et filon sont lus à chaque bloc ; tapis et bottes doivent être appliqués.
local function appliquerBonus(joueur, progression)
	-- Le tapis est ancré : il ne bouge pas, mais sa vitesse entraîne ce qui est posé dessus.
	for _, chaine in CHAINES do
		local tapis = progression.tycoon[chaine.tapis]
		tapis.AssemblyLinearVelocity = tapis.CFrame.LookVector * valeurBonus(progression, "tapis")
	end
	local humanoide = joueur.Character and joueur.Character:FindFirstChildOfClass("Humanoid")
	if humanoide then
		humanoide.WalkSpeed = valeurBonus(progression, "bottes")
	end
end

local function acheterAmelioration(proprietaire, progression, amelioration, partieTouchante)
	-- Seul le propriétaire achète : un visiteur sur le bouton ne dépense rien.
	if Players:GetPlayerFromCharacter(partieTouchante.Parent) ~= proprietaire then
		return
	end
	if not estAccessible(progression, amelioration) then
		return
	end
	local cle = amelioration.cle
	local suivant = amelioration.achats[progression[cle] + 1]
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
	progression[cle] += 1
	afficherAmeliorations(progression)
	appliquerBonus(proprietaire, progression)
	tracer("[Achat] " .. proprietaire.Name .. " : " .. cle .. " " .. progression[cle] .. ", reste " .. argent.Value .. " $")
end

-- Touched ne se déclenche qu'au mouvement : un joueur qui attend, immobile sur un bouton,
-- ne serait pas vu. On regarde donc aussi qui se trouve juste au-dessus.
local function verifierBoutons(proprietaire, progression)
	for _, amelioration in AMELIORATIONS do
		local bouton = progression.tycoon[amelioration.bouton]
		local zone = bouton.Size + Vector3.new(0, 4, 0)
		for _, partie in Workspace:GetPartBoundsInBox(bouton.CFrame, zone) do
			acheterAmelioration(proprietaire, progression, amelioration, partie)
		end
	end
end

-- Extracteurs (pièces « Dropper ») et machines (pièces « Collecteur »)

-- Un épique prévient son propriétaire, un légendaire prévient tout le serveur.
local function annoncer(proprietaire, rarete, nomBloc)
	if rarete == "Epique" then
		trouvaille:FireClient(proprietaire, rarete, nomBloc)
	elseif rarete == "Legendaire" then
		trouvaille:FireAllClients(rarete, nomBloc, proprietaire.DisplayName)
	end
end

local function creerBloc(proprietaire, progression, tycoon, ressource)
	local rarete = Tirage.tirerRarete(valeurBonus(progression, "prospection"))
	assert(ressource.variantes[rarete], "[Tirage] Rareté inconnue : " .. tostring(rarete))

	local bloc = Instance.new("Part")
	bloc.Name = "Bloc"
	-- Relus par la machine pour calculer le prix.
	bloc:SetAttribute("Ressource", table.find(Config.RESSOURCES, ressource))
	bloc:SetAttribute("Rarete", rarete)
	bloc.CollisionGroup = GROUPE_BLOCS
	Variantes.habiller(bloc, ressource, rarete)
	bloc.CFrame = tycoon[ressource.extracteur].CFrame * CFrame.new(0, -3, 0)
	bloc.Parent = tycoon.Blocs
	-- Le serveur garde la main sur la physique : un joueur ne peut pas déplacer le bloc à sa guise.
	bloc:SetNetworkOwner(nil)
	Debris:AddItem(bloc, Config.DUREE_VIE_BLOC)
	annoncer(proprietaire, rarete, ressource.variantes[rarete].nom)
end

local function encaisserBloc(proprietaire, progression, chaine, bloc)
	-- Un bloc détruit n'a plus de parent : ce test évite aussi de le payer deux fois.
	if bloc.Parent ~= progression.tycoon.Blocs then
		return
	end
	local ressource = Config.RESSOURCES[bloc:GetAttribute("Ressource")]
	local rarete = bloc:GetAttribute("Rarete")
	local doublement = if math.random() < valeurBonus(progression, "filon") then 2 else 1
	local rebirth = multiplicateurRebirth(progression.rebirths.Value)
	local prix = Variantes.prix(ressource, rarete, machineActuelle(progression, chaine).rendement, doublement, rebirth)
	bloc:Destroy()
	progression.argent.Value += prix
	local nom = ressource.variantes[rarete].nom .. if doublement == 2 then " (doublé)" else ""
	tracer("[Collecteur] " .. proprietaire.Name .. " : " .. nom .. ", +" .. prix .. " $, total " .. progression.argent.Value .. " $")
	verifierBoutons(proprietaire, progression)
end

local function produire(proprietaire, progression, tycoon, ressource)
	while true do
		local cadence = cadenceActuelle(progression, ressource)
		task.wait(cadence or ATTENTE_DEBLOCAGE)
		if progression.tycoon ~= tycoon then
			return -- le joueur est parti
		end
		-- Relue après l'attente : un rebirth a pu reverrouiller la ressource entre-temps.
		if cadenceActuelle(progression, ressource) then
			creerBloc(proprietaire, progression, tycoon, ressource)
		end
	end
end

-- Sauvegarde

local function decrireProgression(progression)
	local texte = progression.argent.Value .. " $, rebirths " .. progression.rebirths.Value
	for _, amelioration in AMELIORATIONS do
		texte ..= ", " .. amelioration.cle .. " " .. progression[amelioration.cle]
	end
	return texte
end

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
	local donnees = { argent = progression.argent.Value, rebirths = progression.rebirths.Value }
	for _, amelioration in AMELIORATIONS do
		donnees[amelioration.cle] = progression[amelioration.cle]
	end
	if Sauvegarde.enregistrer(joueur, donnees) then
		print("[Sauvegarde] " .. joueur.Name .. " : " .. decrireProgression(progression))
	end
	progression.ecriture = false
	sauvegardesEnCours -= 1
end

-- Rebirth

local function faireRebirth(joueur, progression)
	if not progression.tycoon or not rebirthAccessible(progression) then
		return
	end
	progression.rebirths.Value += 1
	progression.argent.Value = 0
	for _, amelioration in AMELIORATIONS do
		if not Config.REBIRTH.garde[amelioration.cle] then
			progression[amelioration.cle] = 0
		end
	end
	-- Un seul bloc d'arcite resté sur le tapis rachèterait le début de la partie.
	progression.tycoon.Blocs:ClearAllChildren()
	afficherAmeliorations(progression)
	appliquerBonus(joueur, progression)
	print("[Rebirth] " .. joueur.Name .. " : " .. decrireProgression(progression))
	enregistrer(joueur, progression)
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
		appliquerBonus(joueur, progression) -- un nouveau personnage repart à la vitesse normale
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
	tycoon.Enseigne.Etiquette.Texte.Text = "Tycoon de " .. joueur.DisplayName
	progression.tycoon = tycoon
	afficherAmeliorations(progression)
	appliquerBonus(joueur, progression)

	-- Ces connexions disparaissent avec le tycoon, au départ du joueur.
	for _, chaine in CHAINES do
		tycoon[chaine.corps].Touched:Connect(function(bloc)
			encaisserBloc(joueur, progression, chaine, bloc)
		end)
	end
	for _, amelioration in AMELIORATIONS do
		tycoon[amelioration.bouton].Touched:Connect(function(partie)
			acheterAmelioration(joueur, progression, amelioration, partie)
		end)
	end
	tycoon.SocleRebirth.Invite.ObjectText = "Rebirth de " .. joueur.DisplayName -- un visiteur voit que ce n'est pas le sien
	tycoon.SocleRebirth.Invite.HoldDuration = Config.REBIRTH.dureeAppui
	tycoon.SocleRebirth.Invite.Triggered:Connect(function(demandeur)
		if demandeur == joueur then
			faireRebirth(joueur, progression)
		end
	end)
	tycoon.Parent = Workspace

	print("[Tycoon] Emplacement " .. numero .. " attribué à " .. joueur.Name)
	for _, ressource in Config.RESSOURCES do
		task.spawn(produire, joueur, progression, tycoon, ressource)
	end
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

-- Arrivée et départ

local function accueillirJoueur(joueur)
	if progressions[joueur] then
		return
	end
	local progression = {
		pret = false,
		sauvegardable = false,
		ecriture = false,
		dernierRefus = 0,
	}
	for _, amelioration in AMELIORATIONS do
		progression[amelioration.cle] = 0
	end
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
	local rebirths = Instance.new("IntValue")
	rebirths.Name = "Rebirths"
	rebirths.Parent = scores
	if donnees then
		argent.Value = donnees.argent
		rebirths.Value = donnees.rebirths or 0
		for _, amelioration in AMELIORATIONS do
			local niveau = donnees[amelioration.cle] or 0 -- champ absent des anciennes sauvegardes
			progression[amelioration.cle] = math.min(niveau, #amelioration.achats)
		end
	end
	scores.Parent = joueur

	progression.argent = argent
	progression.rebirths = rebirths
	progression.sauvegardable = charge
	progression.pret = true
	if charge then
		print("[Chargement] " .. joueur.Name .. " : " .. decrireProgression(progression))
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
