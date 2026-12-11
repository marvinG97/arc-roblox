-- Aspect et prix des variantes d'une ressource.

local ServerScriptService = game:GetService("ServerScriptService")

local Config = require(ServerScriptService:WaitForChild("Config"))

local TAILLE_BLOC = 2 -- studs, pour un bloc commun
local DUREE_REFLET = 0.5 -- secondes
local DORE = Color3.fromRGB(255, 200, 60)
-- Densité, frottement et rebond du plastique : sans cela, chaque matière glisserait différemment sur le tapis.
local PHYSIQUE = PhysicalProperties.new(0.7, 0.3, 0.5)

local Variantes = {}

-- Quelques éclats pendant une demi-seconde, à la sortie de l'extracteur.
local function ajouterReflet(bloc)
	local reflet = Instance.new("ParticleEmitter")
	reflet.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	reflet.LightEmission = 1
	reflet.Size = NumberSequence.new(1.2, 0)
	reflet.Lifetime = NumberRange.new(0.4, 0.7)
	reflet.Rate = 30
	reflet.Speed = NumberRange.new(2, 4)
	reflet.SpreadAngle = Vector2.new(180, 180)
	reflet.Parent = bloc
	task.delay(DUREE_REFLET, function()
		reflet.Enabled = false
	end)
end

local function ajouterHalo(bloc)
	local halo = Instance.new("PointLight")
	halo.Color = bloc.Color
	halo.Range = 12
	halo.Brightness = 4
	halo.Parent = bloc
end

local function ajouterEtincelles(bloc)
	local etincelles = Instance.new("ParticleEmitter")
	etincelles.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	etincelles.Color = ColorSequence.new(DORE)
	etincelles.LightEmission = 1
	etincelles.Size = NumberSequence.new(0.6, 0)
	etincelles.Lifetime = NumberRange.new(0.5, 1)
	etincelles.Rate = 25
	etincelles.Speed = NumberRange.new(3, 6)
	etincelles.SpreadAngle = Vector2.new(180, 180)
	etincelles.Parent = bloc
end

local function ajouterTrainee(bloc)
	-- Une traînée est un ruban tendu entre deux points d'attache.
	local gauche = Instance.new("Attachment")
	gauche.Position = Vector3.new(-bloc.Size.X / 2, 0, 0)
	gauche.Parent = bloc
	local droite = Instance.new("Attachment")
	droite.Position = Vector3.new(bloc.Size.X / 2, 0, 0)
	droite.Parent = bloc

	local trainee = Instance.new("Trail")
	trainee.Attachment0 = gauche
	trainee.Attachment1 = droite
	trainee.Color = ColorSequence.new(DORE)
	trainee.Transparency = NumberSequence.new(0.2, 1)
	trainee.LightEmission = 1
	trainee.Lifetime = 0.8
	trainee.Parent = bloc
end

function Variantes.habiller(bloc, ressource, rarete)
	bloc.Size = Vector3.one * TAILLE_BLOC * Config.RARETES[rarete].taille
	bloc.Color = ressource.variantes[rarete].couleur
	bloc.CustomPhysicalProperties = PHYSIQUE

	if rarete == "Commune" then
		bloc.Material = Enum.Material.Concrete
	elseif rarete == "Rare" then
		bloc.Material = Enum.Material.SmoothPlastic
		bloc.Reflectance = 0.3
		ajouterReflet(bloc)
	elseif rarete == "Epique" then
		bloc.Material = Enum.Material.Neon
		ajouterHalo(bloc)
	else
		bloc.Material = Enum.Material.Neon
		ajouterEtincelles(bloc)
		ajouterTrainee(bloc)
	end
end

-- doublement : 2 si le filon double a joué, sinon 1. rebirth : 1, puis 2, 3...
function Variantes.prix(ressource, rarete, rendement, doublement, rebirth)
	return math.round(ressource.valeur * Config.RARETES[rarete].valeur * rendement * doublement * rebirth)
end

return Variantes
