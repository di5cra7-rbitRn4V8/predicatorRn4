-- Limpieza previa
pcall(function()
	if game.CoreGui:FindFirstChild("AllfatherCustomGUI") then
		game.CoreGui.AllfatherCustomGUI:Destroy()
	end
end)

local Players = game:GetService("Players")
local plr = Players.LocalPlayer
local camera = workspace.CurrentCamera
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local HttpService = game:GetService("HttpService")

-- Enlace de tus scripts en GitHub
local jsonUrl = "https://raw.githubusercontent.com/di5cra7-rbitRn4V8/mis-scripts-2/refs/heads/main/scripts_2000.json"

-- Variables generales
local FlySpeedValue = 50
local flying = false
local flyConnection = nil
local savedCheckpointCF = nil

local antiFlingActive = false
local antiFlingStepped = nil

local antiAfkActive = false
local antiAfkConnection = nil
local antiAfkIndicator = nil
local antiFlingIndicator = nil

local viewingTarget = nil
local viewConnection = nil
local selectedTargetPlayer = nil

local currentAnimName = nil
local currentAnimLoop = nil
local autoSelectActive = false
local autoSelectConnection = nil

local targetIndicators = {}
local scriptsTable = {}
local pinnedScripts = {} 
local currentScriptCategory = "Universal Lua"

local function SendNotify(title, message, duration)
	game:GetService("StarterGui"):SetCore("SendNotification", {Title = title, Text = message, Duration = duration})
end

local function SendCustomNotify(text, isEnabled)
	pcall(function()
		local coreGui = game:GetService("CoreGui")
		local old = coreGui:FindFirstChild("AllfatherCustomNotify")
		if old then old:Destroy() end
		
		local notifGui = Instance.new("ScreenGui")
		notifGui.Name = "AllfatherCustomNotify"
		notifGui.Parent = coreGui
		notifGui.ResetOnSpawn = false
		
		local frame = Instance.new("Frame", notifGui)
		frame.Size = UDim2.new(0, 240, 0, 50)
		frame.Position = UDim2.new(1, -260, 1, -70)
		frame.BackgroundColor3 = isEnabled and Color3.fromRGB(15, 15, 15) or Color3.fromRGB(150, 20, 20)
		frame.BorderSizePixel = 0
		Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)
		
		local stroke = Instance.new("UIStroke", frame)
		stroke.Color = isEnabled and Color3.fromRGB(40, 40, 40) or Color3.fromRGB(220, 50, 50)
		stroke.Thickness = 1.5
		
		local lbl = Instance.new("TextLabel", frame)
		lbl.Size = UDim2.new(1, -12, 1, 0)
		lbl.Position = UDim2.new(0, 6, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamBold
		lbl.Text = text
		lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		lbl.TextSize = 12
		lbl.TextWrapped = true
		
		task.delay(3, function()
			if notifGui and notifGui.Parent then
				notifGui:Destroy()
			end
		end)
	end)
end

local function GetRoot(Player)
	if Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then
		return Player.Character.HumanoidRootPart
	end
end

local function GetAccountAgeDate(player)
	local success, result = pcall(function()
		local days = player.AccountAge
		local joinTimestamp = os.time() - (days * 86400)
		return os.date("%d-%m-%Y", joinTimestamp)
	end)
	if success then
		return result
	else
		return "17-07-2022"
	end
end

-- GUI PRINCIPAL
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AllfatherCustomGUI"
ScreenGui.Parent = game.CoreGui
ScreenGui.ResetOnSpawn = false

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Name = "MainFrame"
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
MainFrame.Size = UDim2.new(0, 500, 0, 350)
MainFrame.Active = true
MainFrame.Draggable = true
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)

-- BARRA SUPERIOR
local TopBar = Instance.new("Frame", MainFrame)
TopBar.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
TopBar.Size = UDim2.new(1, 0, 0, 40)
TopBar.BorderSizePixel = 0
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 8)

local LogoLabel = Instance.new("TextLabel", TopBar)
LogoLabel.Size = UDim2.new(0, 35, 0, 40)
LogoLabel.Position = UDim2.new(0, 8, 0, 0)
LogoLabel.BackgroundTransparency = 1
LogoLabel.Text = "❖"
LogoLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
LogoLabel.Font = Enum.Font.GothamBold
LogoLabel.TextSize = 16

local TitleLabel = Instance.new("TextLabel", TopBar)
TitleLabel.Size = UDim2.new(0, 250, 0, 40)
TitleLabel.Position = UDim2.new(0, 40, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "PREDICATOR"
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 14
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left

local CloseButton = Instance.new("TextButton", TopBar)
CloseButton.Size = UDim2.new(0, 24, 0, 24)
CloseButton.Position = UDim2.new(1, -32, 0, 8)
CloseButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
CloseButton.Text = "✕"
CloseButton.TextColor3 = Color3.fromRGB(200, 200, 200)
CloseButton.Font = Enum.Font.GothamBold
CloseButton.TextSize = 12
Instance.new("UICorner", CloseButton).CornerRadius = UDim.new(0, 6)
CloseButton.MouseButton1Click:Connect(function() ScreenGui.Enabled = false end)

-- MENÚ LATERAL
local Sidebar = Instance.new("ScrollingFrame", MainFrame)
Sidebar.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Sidebar.Position = UDim2.new(0, 0, 0, 45)
Sidebar.Size = UDim2.new(0, 120, 0, 295)
Sidebar.BackgroundTransparency = 0
Sidebar.BorderSizePixel = 0
Sidebar.CanvasSize = UDim2.new(0, 0, 0, 300)
Sidebar.ScrollBarThickness = 2
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 6)

-- ÁREA DE CONTENIDO
local ContentArea = Instance.new("Frame", MainFrame)
ContentArea.Position = UDim2.new(0, 125, 0, 45)
ContentArea.Size = UDim2.new(0, 365, 0, 295)
ContentArea.BackgroundTransparency = 1

local function CreateScrollingSection(canvasHeight)
	local s = Instance.new("ScrollingFrame", ContentArea)
	s.Size = UDim2.new(1, 0, 1, 0)
	s.BackgroundTransparency = 1
	s.BorderSizePixel = 0
	s.Visible = false
	s.CanvasSize = UDim2.new(0, 0, 0, canvasHeight or 640)
	s.ScrollBarThickness = 4
	return s
end

local Home_Section = CreateScrollingSection(400)
Home_Section.ScrollBarThickness = 0

local Character_Section = CreateScrollingSection(440)
local Target_Section = CreateScrollingSection(640)

local Scripts_Section = Instance.new("Frame", ContentArea)
Scripts_Section.Size = UDim2.new(1, 0, 1, 0)
Scripts_Section.BackgroundTransparency = 1
Scripts_Section.Visible = false

Home_Section.Visible = true

local function AddTab(name, posY, targetSection)
	local btn = Instance.new("TextButton", Sidebar)
	btn.Size = UDim2.new(0, 104, 0, 32)
	btn.Position = UDim2.new(0, 8, 0, posY)
	btn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
	btn.Text = name
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 13
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	
	btn.MouseButton1Click:Connect(function()
		Home_Section.Visible = false
		Character_Section.Visible = false
		Target_Section.Visible = false
		Scripts_Section.Visible = false
		targetSection.Visible = true
	end)
end

AddTab("Home", 10, Home_Section)
AddTab("Character", 50, Character_Section)
AddTab("Target", 90, Target_Section)
AddTab("Scripts", 130, Scripts_Section)

-- HOME SECTION
local AvatarFrame = Instance.new("Frame", Home_Section)
AvatarFrame.Position = UDim2.new(0, 15, 0, 15)
AvatarFrame.Size = UDim2.new(0, 110, 0, 110)
AvatarFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
AvatarFrame.BorderSizePixel = 0
Instance.new("UICorner", AvatarFrame).CornerRadius = UDim.new(0, 6)

local AvatarStroke = Instance.new("UIStroke", AvatarFrame)
AvatarStroke.Color = Color3.fromRGB(255, 255, 255)
AvatarStroke.Thickness = 2

local UserAvatarImage = Instance.new("ImageLabel", AvatarFrame)
UserAvatarImage.Size = UDim2.new(1, 0, 1, 0)
UserAvatarImage.BackgroundTransparency = 1
UserAvatarImage.Image = "rbxassetid://0"
Instance.new("UICorner", UserAvatarImage).CornerRadius = UDim.new(0, 6)

pcall(function()
	UserAvatarImage.Image = Players:GetUserThumbnailAsync(plr.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
end)

local card1 = Instance.new("Frame", Home_Section)
card1.Position = UDim2.new(0, 135, 0, 15)
card1.Size = UDim2.new(0, 215, 0, 110)
card1.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
card1.BorderSizePixel = 0
Instance.new("UICorner", card1).CornerRadius = UDim.new(0, 6)

local lblWelcome = Instance.new("TextLabel", card1)
lblWelcome.Position = UDim2.new(0, 8, 0, 4)
lblWelcome.Size = UDim2.new(1, -16, 0, 22)
lblWelcome.BackgroundTransparency = 1
lblWelcome.Font = Enum.Font.GothamBold
lblWelcome.Text = "!!Welcome!!"
lblWelcome.TextColor3 = Color3.fromRGB(255, 255, 255)
lblWelcome.TextSize = 16
lblWelcome.TextXAlignment = Enum.TextXAlignment.Left

local lblDetails = Instance.new("TextLabel", card1)
lblDetails.Position = UDim2.new(0, 8, 0, 26)
lblDetails.Size = UDim2.new(1, -16, 0, 80)
lblDetails.BackgroundTransparency = 1
lblDetails.Font = Enum.Font.GothamBold
lblDetails.Text = "Display: " .. plr.DisplayName .. "\nUser: " .. plr.Name .. "\nID: " .. plr.UserId .. "\nJoined: " .. GetAccountAgeDate(plr)
lblDetails.TextColor3 = Color3.fromRGB(255, 255, 255)
lblDetails.TextSize = 10.5
lblDetails.TextXAlignment = Enum.TextXAlignment.Left
lblDetails.TextYAlignment = Enum.TextYAlignment.Top
lblDetails.TextWrapped = true

local card2 = Instance.new("Frame", Home_Section)
card2.Position = UDim2.new(0, 15, 0, 135)
card2.Size = UDim2.new(0, 335, 0, 55)
card2.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
card2.BorderSizePixel = 0
Instance.new("UICorner", card2).CornerRadius = UDim.new(0, 6)

local lblCard2 = Instance.new("TextLabel", card2)
lblCard2.Position = UDim2.new(0, 8, 0, 4)
lblCard2.Size = UDim2.new(1, -16, 1, -8)
lblCard2.BackgroundTransparency = 1
lblCard2.Font = Enum.Font.GothamBold
lblCard2.Text = "!!SYSTEM RUNE ACTIVO!!\nPresiona [B] para abrir y cerrar el menú."
lblCard2.TextColor3 = Color3.fromRGB(255, 255, 255)
lblCard2.TextSize = 12
lblCard2.TextXAlignment = Enum.TextXAlignment.Left
lblCard2.TextYAlignment = Enum.TextYAlignment.Center
lblCard2.TextWrapped = true

local card3 = Instance.new("Frame", Home_Section)
card3.Position = UDim2.new(0, 15, 0, 200)
card3.Size = UDim2.new(0, 335, 0, 80)
card3.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
card3.BorderSizePixel = 0
Instance.new("UICorner", card3).CornerRadius = UDim.new(0, 6)

local lblCard3 = Instance.new("TextLabel", card3)
lblCard3.Position = UDim2.new(0, 8, 0, 4)
lblCard3.Size = UDim2.new(1, -16, 1, -8)
lblCard3.BackgroundTransparency = 1
lblCard3.Font = Enum.Font.GothamBold
lblCard3.Text = "!!ACTIVASTE EL SCRIPT PREDICADOR DE LA GUI PREDICATOR USALO CON DIVINIDAD Y QUE LOS SCRIPTERS DE ROBLOX ESTEN DE TU LADO!!"
lblCard3.TextColor3 = Color3.fromRGB(255, 255, 255)
lblCard3.TextSize = 10.5
lblCard3.TextXAlignment = Enum.TextXAlignment.Left
lblCard3.TextYAlignment = Enum.TextYAlignment.Center
lblCard3.TextWrapped = true

-- CHARACTER SECTION
local charY = 15
local function CreateCharRow(btnText, boxText, btnCallback, boxCallback)
	local b = Instance.new("TextButton", Character_Section)
	b.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
	b.Position = UDim2.new(0, 10, 0, charY)
	b.Size = UDim2.new(0, 165, 0, 32)
	b.Text = btnText
	b.TextColor3 = Color3.fromRGB(220, 220, 220)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
	if btnCallback then b.MouseButton1Click:Connect(btnCallback) end
	
	local box = Instance.new("TextBox", Character_Section)
	box.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
	box.Position = UDim2.new(0, 183, 0, charY)
	box.Size = UDim2.new(0, 172, 0, 32)
	box.Text = boxText
	box.TextColor3 = Color3.fromRGB(220, 220, 220)
	box.Font = Enum.Font.GothamBold
	box.TextSize = 13
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
	if boxCallback then box.FocusLost:Connect(function(enter) boxCallback(box, enter) end) end
	
	charY = charY + 40
	return b, box
end

CreateCharRow("Fly speed", "50", nil, function(box)
	local num = tonumber(box.Text)
	if num then
		FlySpeedValue = num
		SendNotify("PREDICATOR", "Fly speed cambiado a " .. num, 2)
	end
end)

local flyBtn = Instance.new("TextButton", Character_Section)
flyBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
flyBtn.Position = UDim2.new(0, 10, 0, charY)
flyBtn.Size = UDim2.new(0, 165, 0, 32)
flyBtn.Text = "Fly"
flyBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
flyBtn.Font = Enum.Font.GothamBold
flyBtn.TextSize = 13
Instance.new("UICorner", flyBtn).CornerRadius = UDim.new(0, 6)

local flyIndicator = Instance.new("Frame", flyBtn)
flyIndicator.Size = UDim2.new(0, 8, 0, 8)
flyIndicator.Position = UDim2.new(1, -12, 0, 6)
flyIndicator.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
flyIndicator.BorderSizePixel = 0
Instance.new("UICorner", flyIndicator).CornerRadius = UDim.new(1, 0)

local function ToggleFly()
	flying = not flying
	local char = plr.Character
	if not char or not char:FindFirstChild("HumanoidRootPart") then flying = false return end
	local root = char.HumanoidRootPart
	local humanoid = char:FindFirstChildOfClass("Humanoid")
	
	if flying then
		flyIndicator.BackgroundColor3 = Color3.fromRGB(50, 220, 50)
		SendNotify("PREDICATOR", "Fly activado", 2)
		local bv = Instance.new("BodyVelocity", root)
		bv.Name = "FlyVelocity"
		bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
		bv.Velocity = Vector3.new(0, 0, 0)
		
		local bg = Instance.new("BodyGyro", root)
		bg.Name = "FlyGyro"
		bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
		bg.CFrame = root.CFrame
		
		if humanoid then humanoid.PlatformStand = true end
		
		flyConnection = RunService.RenderStepped:Connect(function()
			if not flying or not root.Parent then
				if bv then bv:Destroy() end
				if bg then bg:Destroy() end
				if humanoid then humanoid.PlatformStand = false end
				if flyConnection then flyConnection:Disconnect() end
				return
			end
			
			local camCF = camera.CFrame
			local moveDir = Vector3.new(0,0,0)
			
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + camCF.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - camCF.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - camCF.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + camCF.RightVector end
			
			bv.Velocity = moveDir * FlySpeedValue
			bg.CFrame = camCF
		end)
	else
		flyIndicator.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
		SendNotify("PREDICATOR", "Fly desactivado", 2)
		if root:FindFirstChild("FlyVelocity") then root.FlyVelocity:Destroy() end
		if root:FindFirstChild("FlyGyro") then root.FlyGyro:Destroy() end
		if humanoid then humanoid.PlatformStand = false end
		if flyConnection then flyConnection:Disconnect() end
	end
end

flyBtn.MouseButton1Click:Connect(ToggleFly)

local bSaveCP = Instance.new("TextButton", Character_Section)
bSaveCP.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
bSaveCP.Position = UDim2.new(0, 183, 0, charY)
bSaveCP.Size = UDim2.new(0, 172, 0, 32)
bSaveCP.Text = "Save CheckPoint"
bSaveCP.TextColor3 = Color3.fromRGB(220, 220, 220)
bSaveCP.Font = Enum.Font.GothamBold
bSaveCP.TextSize = 13
Instance.new("UICorner", bSaveCP).CornerRadius = UDim.new(0, 6)
bSaveCP.MouseButton1Click:Connect(function()
	if GetRoot(plr) then
		savedCheckpointCF = GetRoot(plr).CFrame
		SendNotify("PREDICATOR", "CheckPoint Guardado", 2)
	end
end)

charY = charY + 40

local bRespawn = Instance.new("TextButton", Character_Section)
bRespawn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
bRespawn.Position = UDim2.new(0, 10, 0, charY)
bRespawn.Size = UDim2.new(0, 165, 0, 32)
bRespawn.Text = "Respawn"
bRespawn.TextColor3 = Color3.fromRGB(220, 220, 220)
bRespawn.Font = Enum.Font.GothamBold
bRespawn.TextSize = 13
Instance.new("UICorner", bRespawn).CornerRadius = UDim.new(0, 6)
bRespawn.MouseButton1Click:Connect(function()
	pcall(function() plr.Character:BreakJoints() end)
end)

local bClearCP = Instance.new("TextButton", Character_Section)
bClearCP.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
bClearCP.Position = UDim2.new(0, 183, 0, charY)
bClearCP.Size = UDim2.new(0, 172, 0, 32)
bClearCP.Text = "Clear CheckPoint"
bClearCP.TextColor3 = Color3.fromRGB(220, 220, 220)
bClearCP.Font = Enum.Font.GothamBold
bClearCP.TextSize = 13
Instance.new("UICorner", bClearCP).CornerRadius = UDim.new(0, 6)
bClearCP.MouseButton1Click:Connect(function()
	savedCheckpointCF = nil
	SendNotify("PREDICATOR", "CheckPoint Borrado", 2)
end)

charY = charY + 40

local rejoinBtn = Instance.new("TextButton", Character_Section)
rejoinBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
rejoinBtn.Position = UDim2.new(0, 10, 0, charY)
rejoinBtn.Size = UDim2.new(0, 165, 0, 32)
rejoinBtn.Text = "Rejoin Server"
rejoinBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
rejoinBtn.Font = Enum.Font.GothamBold
rejoinBtn.TextSize = 13
Instance.new("UICorner", rejoinBtn).CornerRadius = UDim.new(0, 6)
rejoinBtn.MouseButton1Click:Connect(function()
	game:GetService("TeleportService"):Teleport(game.PlaceId, plr)
end)

local iyBtn = Instance.new("TextButton", Character_Section)
iyBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
iyBtn.Position = UDim2.new(0, 183, 0, charY)
iyBtn.Size = UDim2.new(0, 172, 0, 32)
iyBtn.Text = "Infinite Yield"
iyBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
iyBtn.Font = Enum.Font.GothamBold
iyBtn.TextSize = 13
Instance.new("UICorner", iyBtn).CornerRadius = UDim.new(0, 6)
iyBtn.MouseButton1Click:Connect(function()
	pcall(function()
		loadstring(game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"))()
		SendNotify("PREDICATOR", "Infinite Yield ejecutado con éxito", 2)
	end)
end)

charY = charY + 40

local function ToggleAntiFling()
	antiFlingActive = not antiFlingActive
	if antiFlingActive then
		antiFlingIndicator.BackgroundColor3 = Color3.fromRGB(50, 220, 50)
		SendCustomNotify("ANTIFLING RUNE: ACTIVADO", true)
		antiFlingStepped = RunService.RenderStepped:Connect(function()
			if not antiFlingActive then return end
			pcall(function()
				local char = plr.Character
				if char then
					local root = char:FindFirstChild("HumanoidRootPart")
					if root and (root.AssemblyLinearVelocity.Magnitude > 300 or root.AssemblyAngularVelocity.Magnitude > 300) then
						root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
						root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
					end
				end
			end)
		end)
	else
		antiFlingIndicator.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
		SendCustomNotify("ANTIFLING RUNE: DESACTIVADO", false)
		if antiFlingStepped then antiFlingStepped:Disconnect() end
	end
end

local antiFlingBtn = Instance.new("TextButton", Character_Section)
antiFlingBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
antiFlingBtn.Position = UDim2.new(0, 10, 0, charY)
antiFlingBtn.Size = UDim2.new(0, 165, 0, 32)
antiFlingBtn.Text = "ANTIFLING RUNE"
antiFlingBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
antiFlingBtn.Font = Enum.Font.GothamBold
antiFlingBtn.TextSize = 12
Instance.new("UICorner", antiFlingBtn).CornerRadius = UDim.new(0, 6)

antiFlingIndicator = Instance.new("Frame", antiFlingBtn)
antiFlingIndicator.Size = UDim2.new(0, 8, 0, 8)
antiFlingIndicator.Position = UDim2.new(1, -12, 0, 6)
antiFlingIndicator.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
antiFlingIndicator.BorderSizePixel = 0
Instance.new("UICorner", antiFlingIndicator).CornerRadius = UDim.new(1, 0)

antiFlingBtn.MouseButton1Click:Connect(ToggleAntiFling)

local function ToggleAntiAfk()
	antiAfkActive = not antiAfkActive
	if antiAfkActive then
		antiAfkIndicator.BackgroundColor3 = Color3.fromRGB(50, 220, 50)
		SendCustomNotify("ANTI AFK: ACTIVADO", true)
		antiAfkConnection = plr.Idled:Connect(function()
			pcall(function()
				VirtualUser:CaptureController()
				VirtualUser:ClickButton2(Vector2.new(0,0))
			end)
		end)
	else
		antiAfkIndicator.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
		SendCustomNotify("ANTI AFK: DESACTIVADO", false)
		if antiAfkConnection then
			antiAfkConnection:Disconnect()
			antiAfkConnection = nil
		end
	end
end

local antiAfkBtn = Instance.new("TextButton", Character_Section)
antiAfkBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
antiAfkBtn.Position = UDim2.new(0, 183, 0, charY)
antiAfkBtn.Size = UDim2.new(0, 172, 0, 32)
antiAfkBtn.Text = "ANTI AFK"
antiAfkBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
antiAfkBtn.Font = Enum.Font.GothamBold
antiAfkBtn.TextSize = 13
Instance.new("UICorner", antiAfkBtn).CornerRadius = UDim.new(0, 6)

antiAfkIndicator = Instance.new("Frame", antiAfkBtn)
antiAfkIndicator.Size = UDim2.new(0, 8, 0, 8)
antiAfkIndicator.Position = UDim2.new(1, -12, 0, 6)
antiAfkIndicator.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
antiAfkIndicator.BorderSizePixel = 0
Instance.new("UICorner", antiAfkIndicator).CornerRadius = UDim.new(1, 0)

antiAfkBtn.MouseButton1Click:Connect(ToggleAntiAfk)

-- TARGET SECTION
local targetY = 15

local targetBox = Instance.new("TextBox", Target_Section)
targetBox.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
targetBox.Position = UDim2.new(0, 10, 0, targetY)
targetBox.Size = UDim2.new(0, 305, 0, 32)
targetBox.Text = ""
targetBox.PlaceholderText = "Escribe el nombre del jugador..."
targetBox.TextColor3 = Color3.fromRGB(255, 255, 255)
targetBox.PlaceholderColor3 = Color3.fromRGB(120, 120, 120)
targetBox.Font = Enum.Font.GothamBold
targetBox.TextSize = 13
Instance.new("UICorner", targetBox).CornerRadius = UDim.new(0, 6)

local autoSelectBtn = Instance.new("TextButton", Target_Section)
autoSelectBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
autoSelectBtn.Position = UDim2.new(0, 323, 0, targetY)
autoSelectBtn.Size = UDim2.new(0, 32, 0, 32)
autoSelectBtn.Text = ""
Instance.new("UICorner", autoSelectBtn).CornerRadius = UDim.new(0, 6)

local autoSelectLogo = Instance.new("TextLabel", autoSelectBtn)
autoSelectLogo.Size = UDim2.new(1, 0, 1, 0)
autoSelectLogo.BackgroundTransparency = 1
autoSelectLogo.Text = "❖"
autoSelectLogo.TextColor3 = Color3.fromRGB(255, 255, 255)
autoSelectLogo.Font = Enum.Font.GothamBold
autoSelectLogo.TextSize = 14
autoSelectLogo.TextXAlignment = Enum.TextXAlignment.Center
autoSelectLogo.TextYAlignment = Enum.TextYAlignment.Center

local autoSelectIndicator = Instance.new("Frame", autoSelectBtn)
autoSelectIndicator.Size = UDim2.new(0, 6, 0, 6)
autoSelectIndicator.Position = UDim2.new(1, -8, 0, 4)
autoSelectIndicator.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
autoSelectIndicator.BorderSizePixel = 0
Instance.new("UICorner", autoSelectIndicator).CornerRadius = UDim.new(1, 0)

targetY = targetY + 42

local targetAvatarFrame = Instance.new("Frame", Target_Section)
targetAvatarFrame.Position = UDim2.new(0, 10, 0, targetY)
targetAvatarFrame.Size = UDim2.new(0, 110, 0, 110)
targetAvatarFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
targetAvatarFrame.BorderSizePixel = 0
Instance.new("UICorner", targetAvatarFrame).CornerRadius = UDim.new(0, 6)

local targetAvatarStroke = Instance.new("UIStroke", targetAvatarFrame)
targetAvatarStroke.Color = Color3.fromRGB(255, 255, 255)
targetAvatarStroke.Thickness = 2

local targetAvatarImage = Instance.new("ImageLabel", targetAvatarFrame)
targetAvatarImage.Size = UDim2.new(1, 0, 1, 0)
targetAvatarImage.BackgroundTransparency = 1
targetAvatarImage.Image = "rbxassetid://0"
Instance.new("UICorner", targetAvatarImage).CornerRadius = UDim.new(0, 6)

local targetCardDetails = Instance.new("Frame", Target_Section)
targetCardDetails.Position = UDim2.new(0, 130, 0, targetY)
targetCardDetails.Size = UDim2.new(0, 225, 0, 110)
targetCardDetails.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
targetCardDetails.BorderSizePixel = 0
Instance.new("UICorner", targetCardDetails).CornerRadius = UDim.new(0, 6)

local targetDetailsLabel = Instance.new("TextLabel", targetCardDetails)
targetDetailsLabel.Position = UDim2.new(0, 10, 0, 8)
targetDetailsLabel.Size = UDim2.new(1, -20, 1, -16)
targetDetailsLabel.BackgroundTransparency = 1
targetDetailsLabel.Font = Enum.Font.GothamBold
targetDetailsLabel.Text = "Display: N/A\nUser: N/A\nID: N/A\nJoined: N/A"
targetDetailsLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
targetDetailsLabel.TextSize = 11
targetDetailsLabel.TextXAlignment = Enum.TextXAlignment.Left
targetDetailsLabel.TextYAlignment = Enum.TextYAlignment.Top
targetDetailsLabel.TextWrapped = true

targetY = targetY + 120

local function FindPlayer(nameInput)
	nameInput = string.lower(nameInput)
	for _, p in ipairs(Players:GetPlayers()) do
		if string.sub(string.lower(p.Name), 1, #nameInput) == nameInput or string.sub(string.lower(p.DisplayName), 1, #nameInput) == nameInput then
			return p
		end
	end
	return nil
end

local function UpdateTargetDisplay(p)
	if p then
		selectedTargetPlayer = p
		targetBox.Text = p.Name
		pcall(function()
			targetAvatarImage.Image = Players:GetUserThumbnailAsync(p.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
		end)
		targetDetailsLabel.Text = "Display: " .. p.DisplayName .. "\nUser: " .. p.Name .. "\nID: " .. p.UserId .. "\nJoined: " .. GetAccountAgeDate(p)
	else
		selectedTargetPlayer = nil
		targetAvatarImage.Image = "rbxassetid://0"
		targetDetailsLabel.Text = "Display: N/A\nUser: N/A\nID: N/A\nJoined: N/A"
	end
end

targetBox.FocusLost:Connect(function()
	local p = FindPlayer(targetBox.Text)
	UpdateTargetDisplay(p)
end)

local function ToggleAutoSelect()
	autoSelectActive = not autoSelectActive
	if autoSelectActive then
		autoSelectIndicator.BackgroundColor3 = Color3.fromRGB(50, 220, 50)
		autoSelectConnection = UserInputService.InputBegan:Connect(function(input, gpe)
			if not gpe and input.UserInputType == Enum.UserInputType.MouseButton1 then
				local mouse = plr:GetMouse()
				local targetPart = mouse.Target
				if targetPart and targetPart.Parent then
					local character = targetPart.Parent
					local targetPlayer = Players:GetPlayerFromCharacter(character)
					if not targetPlayer and character.Parent and character.Parent:IsA("Model") then
						targetPlayer = Players:GetPlayerFromCharacter(character.Parent)
					end
					if targetPlayer and targetPlayer ~= plr then
						UpdateTargetDisplay(targetPlayer)
					end
				end
			end
		end)
	else
		autoSelectIndicator.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
		if autoSelectConnection then
			autoSelectConnection:Disconnect()
			autoSelectConnection = nil
		end
	end
end

autoSelectBtn.MouseButton1Click:Connect(ToggleAutoSelect)

local function StopCurrentAnim()
	if currentAnimLoop then
		pcall(function() currentAnimLoop:Disconnect() end)
		currentAnimLoop = nil
	end
	currentAnimName = nil
end

local viewBtn = Instance.new("TextButton", Target_Section)
viewBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
viewBtn.Position = UDim2.new(0, 10, 0, targetY)
viewBtn.Size = UDim2.new(0, 165, 0, 32)
viewBtn.Text = "VIEW: OFF"
viewBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
viewBtn.Font = Enum.Font.GothamBold
viewBtn.TextSize = 13
Instance.new("UICorner", viewBtn).CornerRadius = UDim.new(0, 6)

local viewIndicator = Instance.new("Frame", viewBtn)
viewIndicator.Size = UDim2.new(0, 8, 0, 8)
viewIndicator.Position = UDim2.new(1, -12, 0, 12)
viewIndicator.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
viewIndicator.BorderSizePixel = 0
Instance.new("UICorner", viewIndicator).CornerRadius = UDim.new(1, 0)

viewBtn.MouseButton1Click:Connect(function()
	if not selectedTargetPlayer then selectedTargetPlayer = FindPlayer(targetBox.Text) end
	if not selectedTargetPlayer then
		SendNotify("PREDICATOR", "Selecciona un objetivo válido", 2)
		return
	end
	if viewingTarget then
		viewingTarget = nil
		viewIndicator.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
		viewBtn.Text = "VIEW: OFF"
		if viewConnection then
			viewConnection:Disconnect()
			viewConnection = nil
		end
		camera.CameraSubject = plr.Character and plr.Character:FindFirstChildOfClass("Humanoid")
	else
		viewingTarget = selectedTargetPlayer
		viewIndicator.BackgroundColor3 = Color3.fromRGB(50, 220, 50)
		viewBtn.Text = "VIEW: ON"
		viewConnection = RunService.RenderStepped:Connect(function()
			if viewingTarget and viewingTarget.Character then
				local hum = viewingTarget.Character:FindFirstChildOfClass("Humanoid")
				if hum then camera.CameraSubject = hum end
			end
		end)
	end
end)

local teleportBtn = Instance.new("TextButton", Target_Section)
teleportBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
teleportBtn.Position = UDim2.new(0, 183, 0, targetY)
teleportBtn.Size = UDim2.new(0, 172, 0, 32)
teleportBtn.Text = "Teleport"
teleportBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
teleportBtn.Font = Enum.Font.GothamBold
teleportBtn.TextSize = 13
Instance.new("UICorner", teleportBtn).CornerRadius = UDim.new(0, 6)

teleportBtn.MouseButton1Click:Connect(function()
	if not selectedTargetPlayer then selectedTargetPlayer = FindPlayer(targetBox.Text) end
	if not selectedTargetPlayer or not selectedTargetPlayer.Character then return end
	pcall(function()
		local myRoot = GetRoot(plr)
		local targetRoot = GetRoot(selectedTargetPlayer)
		if myRoot and targetRoot then
			myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 3, 0)
		end
	end)
end)

targetY = targetY + 40

local function CreateToggleCommandRow(name1, mathFunc1, name2, mathFunc2)
	if name1 then
		local b1 = Instance.new("TextButton", Target_Section)
		b1.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
		b1.Position = UDim2.new(0, 10, 0, targetY)
		b1.Size = UDim2.new(0, 165, 0, 32)
		b1.Text = name1
		b1.TextColor3 = Color3.fromRGB(220, 220, 220)
		b1.Font = Enum.Font.GothamBold
		b1.TextSize = 13
		Instance.new("UICorner", b1).CornerRadius = UDim.new(0, 6)
		
		local ind1 = Instance.new("Frame", b1)
		ind1.Size = UDim2.new(0, 8, 0, 8)
		ind1.Position = UDim2.new(1, -12, 0, 12)
		ind1.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
		ind1.BorderSizePixel = 0
		Instance.new("UICorner", ind1).CornerRadius = UDim.new(1, 0)
		
		b1.MouseButton1Click:Connect(function()
			if not selectedTargetPlayer then selectedTargetPlayer = FindPlayer(targetBox.Text) end
			if not selectedTargetPlayer or not selectedTargetPlayer.Character then
				SendNotify("PREDICATOR", "Selecciona un objetivo válido", 2)
				return
			end
			if currentAnimName == name1 then
				StopCurrentAnim()
				ind1.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
			else
				StopCurrentAnim()
				for _, otherInd in pairs(targetIndicators) do
					otherInd.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
				end
				currentAnimName = name1
				ind1.BackgroundColor3 = Color3.fromRGB(50, 220, 50)
				currentAnimLoop = RunService.Stepped:Connect(function()
					pcall(function()
						local myRoot = GetRoot(plr)
						local targetRoot = GetRoot(selectedTargetPlayer)
						if myRoot and targetRoot then mathFunc1(myRoot, targetRoot) end
					end)
				end)
			end
		end)
		targetIndicators[name1] = ind1
	end
	
	if name2 then
		local b2 = Instance.new("TextButton", Target_Section)
		b2.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
		b2.Position = UDim2.new(0, 183, 0, targetY)
		b2.Size = UDim2.new(0, 172, 0, 32)
		b2.Text = name2
		b2.TextColor3 = Color3.fromRGB(220, 220, 220)
		b2.Font = Enum.Font.GothamBold
		b2.TextSize = 13
		Instance.new("UICorner", b2).CornerRadius = UDim.new(0, 6)
		
		local ind2 = Instance.new("Frame", b2)
		ind2.Size = UDim2.new(0, 8, 0, 8)
		ind2.Position = UDim2.new(1, -12, 0, 12)
		ind2.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
		ind2.BorderSizePixel = 0
		Instance.new("UICorner", ind2).CornerRadius = UDim.new(1, 0)
		
		b2.MouseButton1Click:Connect(function()
			if not selectedTargetPlayer then selectedTargetPlayer = FindPlayer(targetBox.Text) end
			if not selectedTargetPlayer or not selectedTargetPlayer.Character then
				SendNotify("PREDICATOR", "Selecciona un objetivo válido", 2)
				return
			end
			if currentAnimName == name2 then
				StopCurrentAnim()
				ind2.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
			else
				StopCurrentAnim()
				for _, otherInd in pairs(targetIndicators) do
					otherInd.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
				end
				currentAnimName = name2
				ind2.BackgroundColor3 = Color3.fromRGB(50, 220, 50)
				currentAnimLoop = RunService.Stepped:Connect(function()
					pcall(function()
						local myRoot = GetRoot(plr)
						local targetRoot = GetRoot(selectedTargetPlayer)
						if myRoot and targetRoot then mathFunc2(myRoot, targetRoot) end
					end)
				end)
			end
		end)
		targetIndicators[name2] = ind2
	end
	targetY = targetY + 40
end

CreateToggleCommandRow("Bang", function(myRoot, targetRoot) myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 1.2) * CFrame.Angles(0, math.pi, 0) end, "Stand", function(myRoot, targetRoot) myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 3.5, 0) end)
CreateToggleCommandRow("Headsit", function(myRoot, targetRoot) myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 2.2, 0) end, "Doggy", function(myRoot, targetRoot) myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 0, -1.5) end)
CreateToggleCommandRow("Backpack", function(myRoot, targetRoot) myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 1.5) * CFrame.Angles(0, 0, 0) end, "Drag", function(myRoot, targetRoot) myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, -1, 2) end)

local ViewportContainer = Instance.new("ViewportFrame", Target_Section)
ViewportContainer.Size = UDim2.new(0, 345, 0, 130)
ViewportContainer.Position = UDim2.new(0, 10, 0, targetY)
ViewportContainer.BackgroundColor3 = Color3.fromRGB(8, 8, 8)
ViewportContainer.BorderSizePixel = 0
Instance.new("UICorner", ViewportContainer).CornerRadius = UDim.new(0, 6)

local ViewportCamera = Instance.new("Camera")
ViewportContainer.CurrentCamera = ViewportCamera

targetY = targetY + 136

local LeftInfoFrame = Instance.new("Frame", Target_Section)
LeftInfoFrame.Size = UDim2.new(0, 215, 0, 150)
LeftInfoFrame.Position = UDim2.new(0, 10, 0, targetY)
LeftInfoFrame.BackgroundTransparency = 1

local function CreateLeftLabel(posY, textColor)
	local lbl = Instance.new("TextLabel", LeftInfoFrame)
	lbl.Size = UDim2.new(1, 0, 0, 22)
	lbl.Position = UDim2.new(0, 0, 0, posY)
	lbl.BackgroundTransparency = 1
	lbl.TextColor3 = textColor
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	return lbl
end

local CoordsLabel = CreateLeftLabel(0, Color3.fromRGB(0, 255, 120))
local SpeedLabel = CreateLeftLabel(22, Color3.fromRGB(255, 220, 50))
local ToolLabel = CreateLeftLabel(44, Color3.fromRGB(255, 100, 100))
local HealthLabel = CreateLeftLabel(66, Color3.fromRGB(50, 200, 255))
local InventoryLabel = CreateLeftLabel(88, Color3.fromRGB(200, 150, 255))
local LookLabel = CreateLeftLabel(110, Color3.fromRGB(255, 255, 255))

local RightStatusFrame = Instance.new("Frame", Target_Section)
RightStatusFrame.Size = UDim2.new(0, 120, 0, 150)
RightStatusFrame.Position = UDim2.new(0, 235, 0, targetY)
RightStatusFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
RightStatusFrame.BorderSizePixel = 0
Instance.new("UICorner", RightStatusFrame).CornerRadius = UDim.new(0, 6)

local StatusTitle = Instance.new("TextLabel", RightStatusFrame)
StatusTitle.Size = UDim2.new(1, 0, 0, 20)
StatusTitle.Position = UDim2.new(0, 0, 0, 10)
StatusTitle.BackgroundTransparency = 1
StatusTitle.Text = "ESTADO"
StatusTitle.TextColor3 = Color3.fromRGB(150, 150, 150)
StatusTitle.Font = Enum.Font.GothamBold
StatusTitle.TextSize = 11
StatusTitle.TextXAlignment = Enum.TextXAlignment.Center

local StatusIndicatorLabel = Instance.new("TextLabel", RightStatusFrame)
StatusIndicatorLabel.Size = UDim2.new(1, 0, 0, 60)
StatusIndicatorLabel.Position = UDim2.new(0, 0, 0, 45)
StatusIndicatorLabel.BackgroundTransparency = 1
StatusIndicatorLabel.Text = "N/A"
StatusIndicatorLabel.Font = Enum.Font.GothamBold
StatusIndicatorLabel.TextSize = 20
StatusIndicatorLabel.TextXAlignment = Enum.TextXAlignment.Center
StatusIndicatorLabel.TextYAlignment = Enum.TextYAlignment.Center

-- SCRIPTS SECTION
local scriptTextBox = Instance.new("TextBox", Scripts_Section)
scriptTextBox.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
scriptTextBox.Position = UDim2.new(0, 10, 0, 15)
scriptTextBox.Size = UDim2.new(0, 345, 0, 32)
scriptTextBox.Text = ""
scriptTextBox.PlaceholderText = "Busca entre 2,000 scripts..."
scriptTextBox.TextColor3 = Color3.fromRGB(255, 255, 255)
scriptTextBox.PlaceholderColor3 = Color3.fromRGB(120, 120, 120)
scriptTextBox.Font = Enum.Font.GothamBold
scriptTextBox.TextSize = 13
Instance.new("UICorner", scriptTextBox).CornerRadius = UDim.new(0, 6)

local CategoriesBar = Instance.new("TextButton", Scripts_Section)
CategoriesBar.Position = UDim2.new(0, 10, 0, 53)
CategoriesBar.Size = UDim2.new(0, 345, 0, 22)
CategoriesBar.BackgroundTransparency = 1
CategoriesBar.Font = Enum.Font.GothamBold
CategoriesBar.Text = "Universal Lua  /  Anclados"
CategoriesBar.TextColor3 = Color3.fromRGB(180, 180, 180)
CategoriesBar.TextSize = 12

CategoriesBar.MouseButton1Click:Connect(function()
	local mousePos = UserInputService:GetMouseLocation()
	local absPos = CategoriesBar.AbsolutePosition
	local relativeX = mousePos.X - absPos.X
	if relativeX < (CategoriesBar.AbsoluteSize.X / 2) then
		currentScriptCategory = "Universal Lua"
		SendNotify("PREDICATOR", "Sección: Universal Lua", 1)
	else
		currentScriptCategory = "Anclados"
		SendNotify("PREDICATOR", "Sección: Anclados", 1)
	end
	actualizarListaScripts(scriptTextBox.Text)
end)

local scriptScrollFrame = Instance.new("ScrollingFrame", Scripts_Section)
scriptScrollFrame.Position = UDim2.new(0, 10, 0, 80)
scriptScrollFrame.Size = UDim2.new(0, 345, 0, 205)
scriptScrollFrame.BackgroundTransparency = 1
scriptScrollFrame.BorderSizePixel = 0
scriptScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
scriptScrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
scriptScrollFrame.ScrollBarThickness = 4

local scriptGridLayout = Instance.new("UIGridLayout", scriptScrollFrame)
scriptGridLayout.CellSize = UDim2.new(0, 168, 0, 32)
scriptGridLayout.CellPadding = UDim2.new(0, 9, 0, 8)
scriptGridLayout.SortOrder = Enum.SortOrder.LayoutOrder

local ScriptProfileModal = Instance.new("Frame", MainFrame)
ScriptProfileModal.Size = UDim2.new(0, 365, 0, 150)
ScriptProfileModal.Position = UDim2.new(0, 125, 0, 120)
ScriptProfileModal.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
ScriptProfileModal.BorderSizePixel = 0
ScriptProfileModal.Visible = false
ScriptProfileModal.ZIndex = 10
Instance.new("UICorner", ScriptProfileModal).CornerRadius = UDim.new(0, 8)

local ModalStroke = Instance.new("UIStroke", ScriptProfileModal)
ModalStroke.Color = Color3.fromRGB(40, 40, 40)
ModalStroke.Thickness = 1.5

local ModalAvatarFrame = Instance.new("Frame", ScriptProfileModal)
ModalAvatarFrame.Position = UDim2.new(0, 15, 0, 15)
ModalAvatarFrame.Size = UDim2.new(0, 110, 0, 110)
ModalAvatarFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
ModalAvatarFrame.BorderSizePixel = 0
ModalAvatarFrame.ZIndex = 11
Instance.new("UICorner", ModalAvatarFrame).CornerRadius = UDim.new(0, 6)

local ModalAvatarStroke = Instance.new("UIStroke", ModalAvatarFrame)
ModalAvatarStroke.Color = Color3.fromRGB(255, 255, 255)
ModalAvatarStroke.Thickness = 2

local ModalAvatarImage = Instance.new("ImageLabel", ModalAvatarFrame)
ModalAvatarImage.Size = UDim2.new(1, 0, 1, 0)
ModalAvatarImage.BackgroundTransparency = 1
ModalAvatarImage.Image = "rbxassetid://0"
ModalAvatarImage.ZIndex = 11
Instance.new("UICorner", ModalAvatarImage).CornerRadius = UDim.new(0, 6)

local ModalCardDetails = Instance.new("Frame", ScriptProfileModal)
ModalCardDetails.Position = UDim2.new(0, 135, 0, 15)
ModalCardDetails.Size = UDim2.new(0, 215, 0, 75)
ModalCardDetails.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
ModalCardDetails.BorderSizePixel = 0
ModalCardDetails.ZIndex = 11
Instance.new("UICorner", ModalCardDetails).CornerRadius = UDim.new(0, 6)

local ModalDetailsText = Instance.new("TextLabel", ModalCardDetails)
ModalDetailsText.Position = UDim2.new(0, 8, 0, 6)
ModalDetailsText.Size = UDim2.new(1, -16, 1, -12)
ModalDetailsText.BackgroundTransparency = 1
ModalDetailsText.Font = Enum.Font.GothamBold
ModalDetailsText.Text = "Display: Ghost Hub\nUser: script_creator\nID: 189234812\nJoined: 15-04-2021"
ModalDetailsText.TextColor3 = Color3.fromRGB(255, 255, 255)
ModalDetailsText.TextSize = 10.5
ModalDetailsText.TextXAlignment = Enum.TextXAlignment.Left
ModalDetailsText.TextYAlignment = Enum.TextYAlignment.Top
ModalDetailsText.TextWrapped = true
ModalDetailsText.ZIndex = 12

local ModalExecBtn = Instance.new("TextButton", ScriptProfileModal)
ModalExecBtn.Position = UDim2.new(0, 135, 0, 98)
ModalExecBtn.Size = UDim2.new(0, 102, 0, 27)
ModalExecBtn.BackgroundColor3 = Color3.fromRGB(35, 120, 50)
ModalExecBtn.Text = "Ejecutar"
ModalExecBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ModalExecBtn.Font = Enum.Font.GothamBold
ModalExecBtn.TextSize = 12
ModalExecBtn.ZIndex = 11
Instance.new("UICorner", ModalExecBtn).CornerRadius = UDim.new(0, 6)

local ModalPinBtn = Instance.new("TextButton", ScriptProfileModal)
ModalPinBtn.Position = UDim2.new(0, 243, 0, 98)
ModalPinBtn.Size = UDim2.new(0, 107, 0, 27)
ModalPinBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
ModalPinBtn.Text = "Anclar Script"
ModalPinBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
ModalPinBtn.Font = Enum.Font.GothamBold
ModalPinBtn.TextSize = 11
ModalPinBtn.ZIndex = 11
Instance.new("UICorner", ModalPinBtn).CornerRadius = UDim.new(0, 6)

local ModalCloseBtn = Instance.new("TextButton", ScriptProfileModal)
ModalCloseBtn.Size = UDim2.new(0, 20, 0, 20)
ModalCloseBtn.Position = UDim2.new(1, -25, 0, 125)
ModalCloseBtn.BackgroundTransparency = 1
ModalCloseBtn.Text = "✕ Cierra"
ModalCloseBtn.TextColor3 = Color3.fromRGB(150, 150, 150)
ModalCloseBtn.Font = Enum.Font.GothamBold
ModalCloseBtn.TextSize = 10
ModalCloseBtn.ZIndex = 12
ModalCloseBtn.MouseButton1Click:Connect(function()
	ScriptProfileModal.Visible = false
end)

local activeSelectedScriptData = nil

ModalExecBtn.MouseButton1Click:Connect(function()
	if activeSelectedScriptData then
		pcall(function()
			loadstring(activeSelectedScriptData.Code)()
			SendNotify("PREDICATOR", "Script ejecutado con éxito", 2)
		end)
		ScriptProfileModal.Visible = false
	end
end)

ModalPinBtn.MouseButton1Click:Connect(function()
	if activeSelectedScriptData then
		local alreadyPinned = false
		local pinIndex = nil
		for i, p in ipairs(pinnedScripts) do
			if p.Name == activeSelectedScriptData.Name then
				alreadyPinned = true
				pinIndex = i
				break
			end
		end
		if not alreadyPinned then
			table.insert(pinnedScripts, activeSelectedScriptData)
			SendNotify("PREDICATOR", "Script anclado correctamente", 2)
			ModalPinBtn.Text = "Desanclar"
			ModalPinBtn.BackgroundColor3 = Color3.fromRGB(150, 50, 50)
		else
			table.remove(pinnedScripts, pinIndex)
			SendNotify("PREDICATOR", "Script desanclado", 2)
			ModalPinBtn.Text = "Anclar Script"
			ModalPinBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
		end
		actualizarListaScripts(scriptTextBox.Text)
	end
end)

function actualizarListaScripts(filtro)
	for _, child in pairs(scriptScrollFrame:GetChildren()) do
		if child:IsA("TextButton") then 
			child:Destroy() 
		end
	end
	
	filtro = string.lower(filtro or "")
	
	local sourceList = (currentScriptCategory == "Anclados") and pinnedScripts or scriptsTable
	
	for _, data in ipairs(sourceList) do
		if string.find(string.lower(data.Name), filtro) or string.find(string.lower(data.Category or ""), filtro) then
			local btn = Instance.new("TextButton")
			btn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
			btn.TextColor3 = Color3.fromRGB(220, 220, 220)
			btn.Text = data.Name
			btn.Font = Enum.Font.GothamBold
			btn.TextSize = 11
			btn.TextWrapped = true
			btn.Parent = scriptScrollFrame
			
			Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
			
			local isPinned = false
			for _, p in ipairs(pinnedScripts) do
				if p.Name == data.Name then
					isPinned = true
					break
				end
			end
			
			if isPinned then
				local dot = Instance.new("Frame", btn)
				dot.Size = UDim2.new(0, 6, 0, 6)
				dot.Position = UDim2.new(1, -8, 0, 4)
				dot.BackgroundColor3 = Color3.fromRGB(255, 220, 50)
				dot.BorderSizePixel = 0
				Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
			end
			
			btn.MouseButton1Click:Connect(function()
				activeSelectedScriptData = data
				local isCurrentlyPinned = false
				for _, p in ipairs(pinnedScripts) do
					if p.Name == data.Name then isCurrentlyPinned = true break end
				end
				
				if isCurrentlyPinned then
					ModalPinBtn.Text = "Desanclar"
					ModalPinBtn.BackgroundColor3 = Color3.fromRGB(150, 50, 50)
				else
					ModalPinBtn.Text = "Anclar Script"
					ModalPinBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
				end
				
				pcall(function()
					ModalAvatarImage.Image = Players:GetUserThumbnailAsync(1, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
				end)
				ModalDetailsText.Text = "Display: " .. data.Name .. "\nUser: script_creator\nID: 3718428932\nJoined: 17-07-2022"
				ScriptProfileModal.Visible = true
			end)
		end
	end
end

local function cargarScriptsRemotos()
	local success, response = pcall(function() 
		return game:HttpGet(jsonUrl) 
	end)
	if success then
		local decodeSuccess, decodedData = pcall(function() 
			return HttpService:JSONDecode(response) 
		end)
		if decodeSuccess then
			scriptsTable = decodedData
			actualizarListaScripts("")
		end
	end
end

scriptTextBox:GetPropertyChangedSignal("Text"):Connect(function()
	actualizarListaScripts(scriptTextBox.Text)
end)

task.spawn(cargarScriptsRemotos)

local renderedModel = nil
RunService.RenderStepped:Connect(function()
	pcall(function()
		if not Target_Section.Visible then return end
		ViewportContainer:ClearAllChildren()
		ViewportContainer.CurrentCamera = ViewportCamera
		
		if not selectedTargetPlayer then
			selectedTargetPlayer = FindPlayer(targetBox.Text)
		end
		
		if selectedTargetPlayer and selectedTargetPlayer.Character then
			local targetChar = selectedTargetPlayer.Character
			targetChar.Archivable = true
			renderedModel = targetChar:Clone()
			renderedModel.Parent = ViewportContainer
			
			local head = renderedModel:FindFirstChild("Head")
			local rootPart = renderedModel:FindFirstChild("HumanoidRootPart")
			local humanoid = targetChar:FindFirstChildOfClass("Humanoid")
			
			if head and rootPart then
				ViewportCamera.CFrame = CFrame.new(head.Position + (rootPart.CFrame.LookVector * 5) + Vector3.new(0, 2, 0), head.Position)
				
				local pos = rootPart.Position
				CoordsLabel.Text = string.format("Pos: X: %.0f, Y: %.0f, Z: %.0f", pos.X, pos.Y, pos.Z)
				
				local vel = rootPart.AssemblyLinearVelocity
				local speed = math.floor(Vector3.new(vel.X, 0, vel.Z).Magnitude)
				SpeedLabel.Text = string.format("Velocidad: %d studs/s", speed)
				
				local equippedTool = "Ninguno"
				for _, item in ipairs(targetChar:GetChildren()) do
					if item:IsA("Tool") then
						equippedTool = item.Name
						break
					end
				end
				ToolLabel.Text = "Arma: " .. equippedTool
				
				if humanoid then
					local hp = math.floor(humanoid.Health)
					local maxHp = math.floor(humanoid.MaxHealth)
					local pct = maxHp > 0 and math.floor((hp / maxHp) * 100) or 0
					HealthLabel.Text = string.format("Salud: %d / %d (%d%%)", hp, maxHp, pct)
					
					if hp > 0 then
						StatusIndicatorLabel.Text = "VIVO"
						StatusIndicatorLabel.TextColor3 = Color3.fromRGB(50, 255, 120)
					else
						StatusIndicatorLabel.Text = "MUERTO"
						StatusIndicatorLabel.TextColor3 = Color3.fromRGB(220, 50, 50)
					end
				else
					HealthLabel.Text = "Salud: N/A"
					StatusIndicatorLabel.Text = "MUERTO"
					StatusIndicatorLabel.TextColor3 = Color3.fromRGB(220, 50, 50)
				end
				
				local backpack = selectedTargetPlayer:FindFirstChildOfClass("Backpack")
				local itemsList = {}
				if backpack then
					for _, item in ipairs(backpack:GetChildren()) do
						if item:IsA("Tool") then
							table.insert(itemsList, item.Name)
						end
					end
				end
				if #itemsList > 0 then
					InventoryLabel.Text = "Inv: " .. table.concat(itemsList, ", ")
				else
					InventoryLabel.Text = "Inv: Vacío"
				end
				
				local look = rootPart.CFrame.LookVector
				LookLabel.Text = string.format("Mira: X: %.1f, Y: %.1f, Z: %.1f", look.X, look.Y, look.Z)
			end
		else
			CoordsLabel.Text = "Pos: N/A"
			SpeedLabel.Text = "Velocidad: 0 studs/s"
			ToolLabel.Text = "Arma: Ninguno"
			HealthLabel.Text = "Salud: 0 / 0 (0%)"
			InventoryLabel.Text = "Inv: Vacío"
			LookLabel.Text = "Mira: X: 0, Y: 0, Z: 0"
			StatusIndicatorLabel.Text = "INACTIVO"
			StatusIndicatorLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
		end
	end)
end)

plr.CharacterAdded:Connect(function(newChar)
	if savedCheckpointCF then
		task.wait(0.6)
		pcall(function()
			if newChar:FindFirstChild("HumanoidRootPart") then
				newChar.HumanoidRootPart.CFrame = savedCheckpointCF
			end
		end)
	end
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not gameProcessed and input.KeyCode == Enum.KeyCode.B then
		ScreenGui.Enabled = not ScreenGui.Enabled
	end
end)

SendNotify("PREDICATOR", "¡Interfaz cargada correctamente!", 3)
