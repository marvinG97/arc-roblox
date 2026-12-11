-- Premier script : le bloc change de couleur quand un joueur le touche.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local DELAI = 0.5 -- secondes entre deux changements

local bloc = Workspace:WaitForChild("BlocCouleur")
local enPause = false

local function changerCouleur(partieTouchante)
	-- Touched se déclenche pour tout objet : on ne garde que les joueurs.
	local joueur = Players:GetPlayerFromCharacter(partieTouchante.Parent)
	if not joueur or enPause then
		return
	end

	enPause = true
	bloc.Color = Color3.fromHSV(math.random(), 0.8, 1)
	print("Bloc touché par " .. joueur.Name)
	task.wait(DELAI)
	enPause = false
end

bloc.Touched:Connect(changerCouleur)
