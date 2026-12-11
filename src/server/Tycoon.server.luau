-- Boucle de base du tycoon : tout est calculé par le serveur.
-- Un seul tycoon : il appartient au premier joueur arrivé, et se libère à son départ.

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")
local Workspace = game:GetService("Workspace")

local Config = require(ServerScriptService:WaitForChild("Config"))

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

local cadence = Config.CADENCE_DEPART
local proprietaire = nil -- nil est l'équivalent de None
local ameliorationAchetee = false
local dernierRefus = 0

-- Le tapis est ancré : il ne bouge pas, mais sa vitesse entraîne ce qui est posé dessus.
convoyeur.AssemblyLinearVelocity = Vector3.new(0, 0, -Config.VITESSE_CONVOYEUR)

-- Joueurs et argent

local function attribuerTycoon(joueur)
	proprietaire = joueur
	cadence = Config.CADENCE_DEPART
	ameliorationAchetee = false
	boutonAchat.Color = COULEUR_A_VENDRE
	texteBouton.Text = "Cadence x2 : " .. Config.PRIX_AMELIORATION .. " $"
	print("[Tycoon] Attribué à " .. joueur.Name)
end

local function accueillirJoueur(joueur)
	-- Un dossier nommé « leaderstats » s'affiche tout seul dans le tableau des scores.
	local scores = Instance.new("Folder")
	scores.Name = "leaderstats"
	local argent = Instance.new("IntValue")
	argent.Name = "Argent"
	argent.Parent = scores
	scores.Parent = joueur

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
	for _, autre in Players:GetPlayers() do
		if autre ~= joueur then
			attribuerTycoon(autre)
			break
		end
	end
end

-- Achat

local function acheterAmelioration(partieTouchante)
	local joueur = Players:GetPlayerFromCharacter(partieTouchante.Parent)
	if not joueur or joueur ~= proprietaire or ameliorationAchetee then
		return
	end

	local argent = joueur.leaderstats.Argent
	if argent.Value < Config.PRIX_AMELIORATION then
		if os.clock() - dernierRefus >= DELAI_REFUS then
			dernierRefus = os.clock()
			print("[Achat] Refusé : " .. argent.Value .. " $ sur " .. Config.PRIX_AMELIORATION .. " $")
		end
		return
	end

	ameliorationAchetee = true
	argent.Value -= Config.PRIX_AMELIORATION
	cadence = Config.CADENCE_AMELIOREE
	boutonAchat.Color = COULEUR_ACHETE
	texteBouton.Text = "Cadence x2 : achetée"
	print("[Achat] Cadence x2 achetée, reste " .. argent.Value .. " $")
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
		local argent = proprietaire.leaderstats.Argent
		argent.Value += Config.GAIN_PAR_BLOC
		print("[Collecteur] +" .. Config.GAIN_PAR_BLOC .. " $, total " .. argent.Value .. " $")
		verifierBouton()
	end
end

collecteur.Touched:Connect(encaisserBloc)
boutonAchat.Touched:Connect(acheterAmelioration)

Players.PlayerAdded:Connect(accueillirJoueur)
Players.PlayerRemoving:Connect(libererTycoon)
-- Un joueur peut être arrivé avant que ce script démarre.
for _, joueur in Players:GetPlayers() do
	accueillirJoueur(joueur)
end

while true do
	task.wait(cadence)
	if proprietaire then
		creerBloc()
	end
end
