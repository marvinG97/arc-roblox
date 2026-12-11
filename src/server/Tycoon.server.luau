-- Boucle de base du tycoon : tout est calculé par le serveur.

local Debris = game:GetService("Debris")
local ServerScriptService = game:GetService("ServerScriptService")
local Workspace = game:GetService("Workspace")

local Config = require(ServerScriptService:WaitForChild("Config"))

local tycoon = Workspace:WaitForChild("Tycoon")
local dropper = tycoon:WaitForChild("Dropper")
local convoyeur = tycoon:WaitForChild("Convoyeur")
local dossierBlocs = tycoon:WaitForChild("Blocs")

local cadence = Config.CADENCE_DEPART

-- Le tapis est ancré : il ne bouge pas, mais sa vitesse entraîne ce qui est posé dessus.
convoyeur.AssemblyLinearVelocity = Vector3.new(0, 0, -Config.VITESSE_CONVOYEUR)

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

while true do
	task.wait(cadence)
	creerBloc()
end
