-- Affiche l'argent en haut de l'écran. Sur téléphone, Roblox cache le tableau des scores.
-- Ce script tourne chez le joueur : il ne fait que lire, le serveur décide de tout.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Nombres = require(ReplicatedStorage:WaitForChild("Partage"):WaitForChild("Nombres"))

local joueur = Players.LocalPlayer

local ecran = Instance.new("ScreenGui")
ecran.Name = "Compteur"
ecran.ResetOnSpawn = false
ecran.ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets -- à côté des boutons de Roblox, hors de l'encoche

local texte = Instance.new("TextLabel")
texte.AnchorPoint = Vector2.new(0.5, 0)
texte.Position = UDim2.fromScale(0.5, 0)
texte.AutomaticSize = Enum.AutomaticSize.X
texte.Size = UDim2.new(0, 0, 1, 0)
texte.BackgroundColor3 = Color3.new(0, 0, 0)
texte.BackgroundTransparency = 0.3
texte.TextColor3 = Color3.fromRGB(255, 214, 80)
texte.Font = Enum.Font.GothamBold
texte.TextSize = 22
texte.Parent = ecran

local marge = Instance.new("UIPadding")
marge.PaddingLeft = UDim.new(0, 12)
marge.PaddingRight = UDim.new(0, 12)
marge.Parent = texte

local coins = Instance.new("UICorner")
coins.CornerRadius = UDim.new(0, 8)
coins.Parent = texte

-- Créés par le serveur une fois la sauvegarde chargée.
local scores = joueur:WaitForChild("leaderstats", math.huge)
local argent = scores:WaitForChild("Argent")

local function afficher()
	texte.Text = Nombres.formater(argent.Value)
end

argent.Changed:Connect(afficher)
afficher()
ecran.Parent = joueur:WaitForChild("PlayerGui")
