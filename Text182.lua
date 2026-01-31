--// PLAYER ESP (NOMBRE + DISTANCIA FIJA) + TOGGLE
--// LocalScript

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local billboards = {}

-- TOGGLE GLOBAL
_G.PlayerESP = not _G.PlayerESP

-- CONFIG
local TEXT_COLOR = Color3.fromRGB(0,255,0)
local TEXT_SIZE = 14
local MAX_DISTANCE = 99999

local function createESP(player)
	if player == LocalPlayer then return end

	local function onCharacter(char)
		local hrp = char:WaitForChild("HumanoidRootPart", 5)
		if not hrp then return end

		if billboards[player] then billboards[player].gui:Destroy() end

		local billboard = Instance.new("BillboardGui")
		billboard.Parent = char
		billboard.Adornee = hrp
		billboard.Name = "ESP_NAME"
		billboard.Size = UDim2.new(0, 200, 0, 40)
		billboard.StudsOffset = Vector3.new(0, 3, 0)
		billboard.AlwaysOnTop = true

		local text = Instance.new("TextLabel")
		text.Parent = billboard
		text.Size = UDim2.new(1,0,1,0)
		text.BackgroundTransparency = 1
		text.TextColor3 = TEXT_COLOR
		text.TextStrokeTransparency = 0
		text.Font = Enum.Font.GothamBold
		text.TextScaled = false
		text.TextSize = TEXT_SIZE
		text.Text = ""

		billboards[player] = {gui = billboard, label = text}
	end

	if player.Character then
		onCharacter(player.Character)
	end

	player.CharacterAdded:Connect(onCharacter)
end

local function removeESP(player)
	if billboards[player] then
		billboards[player].gui:Destroy()
		billboards[player] = nil
	end
end

-- Inicial jugadores
for _, plr in pairs(Players:GetPlayers()) do
	createESP(plr)
end

Players.PlayerAdded:Connect(createESP)
Players.PlayerRemoving:Connect(removeESP)

-- Función para actualizar visibilidad según toggle
local function actualizarESP()
	for _, data in pairs(billboards) do
		data.gui.Enabled = _G.PlayerESP
	end
end

-- Actualizar distancia y visibilidad
RunService.RenderStepped:Connect(function()
	local myChar = LocalPlayer.Character
	local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if not myHRP then return end

	for player, data in pairs(billboards) do
		local char = player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if hrp then
			local dist = (myHRP.Position - hrp.Position).Magnitude
			data.label.Text = (player.DisplayName or player.Name).."("..math.floor(dist)..")"
			data.gui.Enabled = _G.PlayerESP
		end
	end
end)

-- Función opcional para togglear manualmente
function TogglePlayerESP()
	_G.PlayerESP = not _G.PlayerESP
	actualizarESP()
end

-- EJEMPLO:
-- TogglePlayerESP()
