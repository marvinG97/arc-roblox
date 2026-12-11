-- Boucle de base du tycoon : tout est calculé par le serveur.
-- Un seul tycoon : il appartient au premier joueur arrivé, et se libère à son départ.

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")
local Workspace = game:GetService("Workspace")

local Config = require(ServerScriptService:WaitForChild("Config"))
local Sauvegarde = require(ServerScriptService:WaitForChild("Sauvegarde"))

local tycoon = Workspace:WaitForChild("Tycoon")
local dropper = tycoon:WaitForChild("Dropper")
local convoyeur = tycoon:WaitForChild("Convoyeur")
local collecteur = tycoon:WaitForChild("Collecteur")
local boutonAchat = tycoon:WaitForChild("BoutonAchat")
local texteBouton = boutonAchat:WaitForChild("Etiquette"):WaitForChild("Texte")
local dossierBlocs = tycoon:WaitForChild("Blocs")

local COULEUR_A_VENDRE = Color3.fromRGB(217, 64, 64)
local COULEUR_ACHETE = Color3.fromRGB(90, 90, 90)
local DELAI_REFUS = 1 -- secondes entre deux messages « pas assez d'argent »
local DELAI_FERMETURE = 25 -- Roblox coupe le serveur 30 s après la demande d'arrêt

local proprietaire = nil -- nil est l'équivalent de None
local dernierRefus = 0

-- Un dictionnaire joueur -> { argent, niveau, pret, sauvegardable, ecriture }.
local progressions = {}
local sauvegardesEnCours = 0

-- Le tapis est ancré : il ne bouge pas, mais sa vitesse entraîne ce qui est posé dessus.
convoyeur.AssemblyLinearVelocity = Vector3.new(0, 0, -Config.VITESSE_CONVOYEUR)

-- Améliorations

local function cadenceActuelle(progression)
	local niveau = Config.NIVEAUX[progression.niveau] -- nil au niveau 0
	return if niveau then niveau.cadence else Config.CADENCE_DEPART
end

local function afficherBouton(progression)
	local suivant = Config.NIVEAUX[progression.niveau + 1]
	if suivant then
		boutonAchat.Color = COULEUR_A_VENDRE
		texteBouton.Text = "Cadence niveau " .. progression.niveau + 1 .. " : " .. suivant.prix .. " $"
	else
		boutonAchat.Color = COULEUR_ACHETE
		texteBouton.Text = "Cadence au maximum"
	end
	if not progression.sauvegardable then
		texteBouton.Text ..= "\n(sauvegarde indisponible)"
	end
end

local function attribuerTycoon(joueur)
	proprietaire = joueur
	afficherBouton(progressions[joueur])
	print("[Tycoon] Attribué à " .. joueur.Name)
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
	local progression = { niveau = 0, pret = false, sauvegardable = false, ecriture = false }
	progressions[joueur] = progression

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

	if not proprietaire then
		attribuerTycoon(joueur)
	end
end

local function libererTycoon(joueur)
	if joueur ~= proprietaire then
		return
	end
	proprietaire = nil
	dossierBlocs:ClearAllChildren()
	for autre, progression in progressions do
		if progression.pret then
			attribuerTycoon(autre)
			break
		end
	end
end

local function quitter(joueur)
	local progression = progressions[joueur]
	if not progression then
		return -- déjà traité : départ et fermeture du serveur peuvent se suivre
	end
	progressions[joueur] = nil
	libererTycoon(joueur)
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

-- Achat

local function acheterAmelioration(partieTouchante)
	local joueur = Players:GetPlayerFromCharacter(partieTouchante.Parent)
	if not joueur or joueur ~= proprietaire then
		return
	end

	local progression = progressions[joueur]
	local suivant = Config.NIVEAUX[progression.niveau + 1]
	if not suivant then
		return
	end

	local argent = progression.argent
	if argent.Value < suivant.prix then
		if os.clock() - dernierRefus >= DELAI_REFUS then
			dernierRefus = os.clock()
			print("[Achat] Refusé : " .. argent.Value .. " $ sur " .. suivant.prix .. " $")
		end
		return
	end

	argent.Value -= suivant.prix
	progression.niveau += 1
	afficherBouton(progression)
	print("[Achat] Cadence niveau " .. progression.niveau .. " achetée, reste " .. argent.Value .. " $")
end

-- Touched ne se déclenche qu'au mouvement : un joueur qui attend, immobile sur le bouton,
-- ne serait pas vu. On regarde donc aussi qui se trouve juste au-dessus.
local function verifierBouton()
	local zone = boutonAchat.Size + Vector3.new(0, 4, 0)
	for _, partie in Workspace:GetPartBoundsInBox(boutonAchat.CFrame, zone) do
		acheterAmelioration(partie)
	end
end

-- Dropper et collecteur

local function creerBloc()
	local bloc = Instance.new("Part")
	bloc.Name = "Bloc"
	bloc.Size = Vector3.new(2, 2, 2)
	bloc.Color = Color3.fromRGB(255, 170, 0)
	bloc.Position = dropper.Position - Vector3.new(0, 3, 0)
	bloc.Parent = dossierBlocs
	-- Le serveur garde la main sur la physique : un joueur ne peut pas déplacer le bloc à sa guise.
	bloc:SetNetworkOwner(nil)
	Debris:AddItem(bloc, Config.DUREE_VIE_BLOC)
	print("[Dropper] Bloc créé")
end

local function encaisserBloc(bloc)
	-- Un bloc détruit n'a plus de parent : ce test évite aussi de le payer deux fois.
	if bloc.Parent ~= dossierBlocs then
		return
	end
	bloc:Destroy()
	if proprietaire then
		local argent = progressions[proprietaire].argent
		argent.Value += Config.GAIN_PAR_BLOC
		print("[Collecteur] +" .. Config.GAIN_PAR_BLOC .. " $, total " .. argent.Value .. " $")
		verifierBouton()
	end
end

collecteur.Touched:Connect(encaisserBloc)
boutonAchat.Touched:Connect(acheterAmelioration)

Players.PlayerAdded:Connect(accueillirJoueur)
Players.PlayerRemoving:Connect(quitter)
game:BindToClose(fermerServeur)
-- Un joueur peut être arrivé avant que ce script démarre.
for _, joueur in Players:GetPlayers() do
	task.spawn(accueillirJoueur, joueur)
end

task.spawn(function()
	while true do
		task.wait(Config.INTERVALLE_SAUVEGARDE)
		for _, joueur in Players:GetPlayers() do
			local progression = progressions[joueur]
			if progression then
				task.spawn(enregistrer, joueur, progression)
			end
		end
	end
end)

while true do
	task.wait(if proprietaire then cadenceActuelle(progressions[proprietaire]) else Config.CADENCE_DEPART)
	if proprietaire then
		creerBloc()
	end
end
