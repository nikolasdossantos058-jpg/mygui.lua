--[[ 
    WARNING: Heads up! This script has not been verified by ScriptBlox. Use at your own risk!
]]

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local Debris = game:GetService("Debris")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

-- GUI Móvel
local ScreenGui = Instance.new("ScreenGui", LocalPlayer:WaitForChild("PlayerGui"))
ScreenGui.Name = "AdminGUI"

local Frame = Instance.new("Frame", ScreenGui)
Frame.Size = UDim2.new(0,420,0,600)
Frame.Position = UDim2.new(0.05,0,0.05,0)
Frame.BackgroundColor3 = Color3.fromRGB(40,40,40)
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.Draggable = true

Frame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        local tween = TweenService:Create(Frame,TweenInfo.new(0.2, Enum.EasingStyle.Quad),{BackgroundColor3 = Color3.fromRGB(50,50,50)})
        tween:Play()
        tween.Completed:Wait()
        TweenService:Create(Frame,TweenInfo.new(0.2, Enum.EasingStyle.Quad),{BackgroundColor3 = Color3.fromRGB(40,40,40)}):Play()
    end
end)

local Title = Instance.new("TextLabel", Frame)
Title.Size = UDim2.new(1,0,0,30)
Title.Text = "Admin GUI (Arraste para mover)"
Title.TextColor3 = Color3.fromRGB(255,255,255)
Title.BackgroundColor3 = Color3.fromRGB(30,30,30)
Title.BorderSizePixel = 0

-- Console
local Console = Instance.new("TextBox", Frame)
Console.Size = UDim2.new(0.9,0,0,120)
Console.Position = UDim2.new(0.05,0,0,460)
Console.BackgroundColor3 = Color3.fromRGB(30,30,30)
Console.TextColor3 = Color3.fromRGB(255,255,255)
Console.Text = "Console:\n"
Console.MultiLine = true
Console.ClearTextOnFocus = false
Console.TextWrapped = true

-- Player Label
local PlayerLabel = Instance.new("TextLabel", Frame)
PlayerLabel.Size = UDim2.new(0.45,0,0,30)
PlayerLabel.Position = UDim2.new(0.05,0,0,40)
PlayerLabel.BackgroundColor3 = Color3.fromRGB(50,50,50)
PlayerLabel.TextColor3 = Color3.fromRGB(255,255,255)
PlayerLabel.Text = "Jogador selecionado: Nenhum"

-- Variáveis
local originalPosition = nil
local originalWalkSpeed = 16
local originalJumpPower = 50
local currentIndex = 1
local selectedPlayer = nil
local NoclipLoop = false
local NoclipConnection = nil
local KillLoop = false
local KillConnection = nil

local function UpdateSelectedPlayer()
    local plrs = Players:GetPlayers()
    if #plrs == 0 then
        selectedPlayer = nil
        PlayerLabel.Text = "Jogador selecionado: Nenhum"
        return
    end
    currentIndex = currentIndex > #plrs and 1 or currentIndex
    selectedPlayer = plrs[currentIndex]
    PlayerLabel.Text = "Jogador selecionado: "..selectedPlayer.Name
end

UpdateSelectedPlayer()

-- Funções principais (Noclip, Kill, Teleport, etc)
local function EnableNoclip()
    if NoclipLoop then return end
    NoclipLoop = true
    NoclipConnection = RunService.Stepped:Connect(function()
        local character = LocalPlayer.Character
        if not character then return end
        for _, part in pairs(character:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end)
    Console.Text = Console.Text.."\n[Info] Noclip ativado"
end

local function DisableNoclip()
    if not NoclipLoop then return end
    NoclipLoop = false
    if NoclipConnection then
        NoclipConnection:Disconnect()
        NoclipConnection = nil
    end
    Console.Text = Console.Text.."\n[Info] Noclip desativado"
end

local function AutoKillPlayer()
    if not selectedPlayer or not selectedPlayer.Character then return end
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if hrp then originalPosition = hrp.CFrame end
    local tool = LocalPlayer.Backpack:FindFirstChildOfClass("Tool") or LocalPlayer.Character:FindFirstChildOfClass("Tool")
    if not tool then
        Console.Text = Console.Text.."\n[Erro] Nenhuma ferramenta encontrada"
        return
    end
    tool.Parent = LocalPlayer.Character
    KillLoop = true
    KillConnection = RunService.Heartbeat:Connect(function()
        if not KillLoop or not selectedPlayer.Character or not selectedPlayer.Character:FindFirstChild("HumanoidRootPart") then
            if KillConnection then KillConnection:Disconnect() KillConnection=nil end
            ReturnToOriginalPosition()
            return
        end
        local targetHRP = selectedPlayer.Character.HumanoidRootPart
        local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not myHRP then return end
        myHRP.CFrame = targetHRP.CFrame + Vector3.new(0,3,0)
        pcall(function() tool:Activate() end)
    end)
    Console.Text = Console.Text.."\n[Info] Kill automático ativado em "..selectedPlayer.Name
end

local function StopAutoKill()
    KillLoop = false
    if KillConnection then KillConnection:Disconnect() KillConnection=nil end
    Console.Text = Console.Text.."\n[Info] Kill automático desativado"
    ReturnToOriginalPosition()
end

local function SetWalkSpeed(speed)
    local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if h then 
        h.WalkSpeed = speed
        Console.Text = Console.Text.."\n[Info] WalkSpeed definido para "..speed
    end
end

local function SetJumpPower(power)
    local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if h then 
        h.JumpPower = power
        Console.Text = Console.Text.."\n[Info] JumpPower definido para "..power
    end
end

local function TeleportToPlayer()
    if selectedPlayer and selectedPlayer.Character and selectedPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            originalPosition = hrp.CFrame
            hrp.CFrame = selectedPlayer.Character.HumanoidRootPart.CFrame + Vector3.new(0,3,0)
            Console.Text = Console.Text.."\n[Info] Teleport para "..selectedPlayer.Name
        end
    else
        Console.Text = Console.Text.."\n[Erro] Jogador inválido"
    end
end

local function ReturnToOriginalPosition()
    if originalPosition then
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.CFrame = originalPosition
            Console.Text = Console.Text.."\n[Info] Voltou para posição original"
        end
    else
        Console.Text = Console.Text.."\n[Info] Nenhuma posição original guardada"
    end
end

-- Scripts externos
local function LoadExternalFlingScript()
    Console.Text = Console.Text.."\n[Info] Carregando script externo..."
    local success, err = pcall(function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/K1LAS1K/Ultimate-Fling-GUI/main/flingscript.lua"))()
    end)
    if success then
        Console.Text = Console.Text.."\n[Sucesso] Script externo carregado!"
    else
        Console.Text = Console.Text.."\n[Erro] Falha ao carregar: "..tostring(err)
    end
end

local function LoadTigerAdmin()
    Console.Text = Console.Text.."\n[Info] Carregando Tiger Admin..."
    local success, err = pcall(function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/Kohls-Admin-House/dump/main/Tiger%20Admin%20Source.lua"))()
    end)
    if success then
        Console.Text = Console.Text.."\n[Sucesso] Tiger Admin carregado!"
    else
        Console.Text = Console.Text.."\n[Erro] Falha ao carregar Tiger Admin: "..tostring(err)
    end
end

local function LoadPrizzLifeAdmin()
    Console.Text = Console.Text.."\n[Info] Carregando PrizzLife Admin..."
    local success, err = pcall(function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/devguy100/PrizzLife/main/pladmin.lua"))()
    end)
    if success then
        Console.Text = Console.Text.."\n[Sucesso] PrizzLife Admin carregado!"
    else
        Console.Text = Console.Text.."\n[Erro] Falha ao carregar PrizzLife Admin: "..tostring(err)
    end
end

local function LoadNamelessAdmin()
    Console.Text = Console.Text.."\n[Info] Carregando Nameless Admin..."
    local success, err = pcall(function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/FilteringEnabled/NamelessAdmin/main/Source"))()
    end)
    if success then
        Console.Text = Console.Text.."\n[Sucesso] Nameless Admin carregado!"
    else
        Console.Text = Console.Text.."\n[Erro] Falha ao carregar Nameless Admin: "..tostring(err)
    end
end

-- FE Kill All (Bypass) estilo Tiger Admin, genérico
local function FEKillAllBypass()
    Console.Text = Console.Text.."\n[Info] Executando FE Kill All (bypass genérico)..."
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local humanoid = plr.Character:FindFirstChildOfClass("Humanoid")
            if humanoid then
                pcall(function()
                    humanoid.Health = 0
                end)
            end
        end
    end
    Console.Text = Console.Text.."\n[Sucesso] FE Kill All finalizado!"
end

-- Botões
local function createButton(text, posY, callback, color, col)
    color = color or Color3.fromRGB(0,150,0)
    local btn = Instance.new("TextButton", Frame)
    btn.Size = UDim2.new(0.4,0,0,30)
    btn.Position = UDim2.new(0.05 + (col-1)*0.45,0,0,posY)
    btn.Text = text
    btn.BackgroundColor3 = color
    btn.TextColor3 = Color3.fromRGB(255,255,255)
    btn.MouseButton1Click:Connect(callback)
end

local pos = 80
createButton("Próximo Jogador", pos, function() currentIndex = currentIndex + 1 UpdateSelectedPlayer() end, nil, 1)
createButton("Teleport", pos, TeleportToPlayer, nil, 2)
pos = pos + 40
createButton("Kill Automático", pos, AutoKillPlayer, Color3.fromRGB(150,0,0), 1)
createButton("Parar Kill", pos, StopAutoKill, Color3.fromRGB(150,0,0), 2)
pos = pos + 40
createButton("Noclip ON", pos, EnableNoclip, nil, 1)
createButton("Noclip OFF", pos, DisableNoclip, nil, 2)
pos = pos + 40
createButton("WalkSpeed 100", pos, function() SetWalkSpeed(100) end, nil, 1)
createButton("JumpPower 100", pos, function() SetJumpPower(100) end, nil, 2)
pos = pos + 40
createButton("Voltar Posição", pos, ReturnToOriginalPosition, nil, 1)
createButton("Carregar Fling Externo", pos, LoadExternalFlingScript, Color3.fromRGB(0,100,150), 2)
pos = pos + 40
createButton("Carregar Tiger Admin", pos, LoadTigerAdmin, Color3.fromRGB(200,150,0), 1)
createButton("Carregar PrizzLife Admin", pos, LoadPrizzLifeAdmin, Color3.fromRGB(0,150,200), 2)
pos = pos + 40
createButton("Carregar Nameless Admin", pos, LoadNamelessAdmin, Color3.fromRGB(150,0,200), 1)
pos = pos + 40
createButton("FE Kill All", pos, FEKillAllBypass, Color3.fromRGB(255,0,0), 2)

-- Limpar console
UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.Clear or input.KeyCode == Enum.KeyCode.ScrollLock then
        Console.Text = "Console:\n"
    end
end)
