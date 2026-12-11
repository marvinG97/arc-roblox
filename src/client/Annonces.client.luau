-- Message et son à la sortie d'un bloc épique ou légendaire.
-- Le serveur choisit qui est prévenu ; ce script ne fait qu'afficher et jouer le son.

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local MESSAGES_MAXIMUM = 2 -- au-delà, le plus ancien disparaît
local DUREE_FONDU = 0.5 -- secondes
local ECART_NOTES = 0.12 -- secondes entre deux notes
local DUREE_NOTE = 3 -- secondes, plus long que le son lui-même

-- notes : vitesses de lecture d'un même son court. Plus c'est rapide, plus c'est aigu.
local STYLES = {
	Epique = { couleur = Color3.fromRGB(214, 160, 255), duree = 4, notes = { 1, 1.5 } },
	Legendaire = { couleur = Color3.fromRGB(255, 200, 60), duree = 7, notes = { 1, 1.25, 1.5, 2, 2.5 } },
}

local ecran = Instance.new("ScreenGui")
ecran.Name = "Annonces"
ecran.ResetOnSpawn = false

local liste = Instance.new("Frame")
liste.AnchorPoint = Vector2.new(0.5, 0)
liste.Position = UDim2.new(0.5, 0, 0, 6)
liste.Size = UDim2.fromScale(0.7, 0)
liste.AutomaticSize = Enum.AutomaticSize.Y
liste.BackgroundTransparency = 1
liste.Parent = ecran

local empilement = Instance.new("UIListLayout")
empilement.HorizontalAlignment = Enum.HorizontalAlignment.Center
empilement.SortOrder = Enum.SortOrder.LayoutOrder
empilement.Padding = UDim.new(0, 4)
empilement.Parent = liste

ecran.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local messages = {} -- du plus ancien au plus récent
local compteur = 0

local function retirer(message)
	local rang = table.find(messages, message)
	if rang then
		table.remove(messages, rang)
		message:Destroy()
	end
end

local function afficher(texte, style)
	compteur += 1
	local message = Instance.new("TextLabel")
	message.LayoutOrder = compteur
	message.AutomaticSize = Enum.AutomaticSize.XY
	message.BackgroundColor3 = Color3.new(0, 0, 0)
	message.BackgroundTransparency = 0.3
	message.TextColor3 = style.couleur
	message.Font = Enum.Font.GothamBold
	message.TextSize = 18
	message.TextWrapped = true
	message.Text = texte

	local marge = Instance.new("UIPadding")
	marge.PaddingLeft = UDim.new(0, 10)
	marge.PaddingRight = UDim.new(0, 10)
	marge.PaddingTop = UDim.new(0, 4)
	marge.PaddingBottom = UDim.new(0, 4)
	marge.Parent = message

	table.insert(messages, message)
	if #messages > MESSAGES_MAXIMUM then
		retirer(messages[1])
	end
	message.Parent = liste

	task.delay(style.duree, function()
		local fondu = TweenInfo.new(DUREE_FONDU)
		TweenService:Create(message, fondu, { TextTransparency = 1, BackgroundTransparency = 1 }):Play()
		task.wait(DUREE_FONDU)
		retirer(message)
	end)
end

local function jouer(notes)
	for _, vitesse in notes do
		local note = Instance.new("Sound")
		note.SoundId = "rbxasset://sounds/volume_slider.ogg" -- fourni avec Roblox, rien à téléverser
		note.PlaybackSpeed = vitesse
		note.Volume = 0.6
		note.Parent = SoundService
		note:Play()
		Debris:AddItem(note, DUREE_NOTE) -- retirée même si le son n'a pas pu se charger
		task.wait(ECART_NOTES)
	end
end

ReplicatedStorage:WaitForChild("Trouvaille").OnClientEvent:Connect(function(rarete, nomBloc, nomJoueur)
	local style = STYLES[rarete]
	local texte = if rarete == "Legendaire"
		then nomJoueur .. " a sorti un bloc légendaire : " .. nomBloc .. " !"
		else "Bloc épique : " .. nomBloc
	afficher(texte, style)
	jouer(style.notes)
end)
