--[[
╔══════════════════════════════════════════════════════════════╗
║                    JEFFZIN HUB v2.0                          ║
║              Multi-Game Professional Script Hub              ║
║                                                              ║
║  Detecta o jogo automaticamente e carrega opções específicas ║
║  Steal a Brainrot • Brookhaven • Natural Disaster • Universal║
╚══════════════════════════════════════════════════════════════╝
]]

repeat task.wait() until game:IsLoaded() and game.Players.LocalPlayer

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local TweenService      = game:GetService("TweenService")
local StarterGui        = game:GetService("StarterGui")
local CoreGui           = game:GetService("CoreGui")
local TeleportService   = game:GetService("TeleportService")
local Lighting          = game:GetService("Lighting")
local Workspace         = game:GetService("Workspace")
local VirtualUser       = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
local Camera      = Workspace.CurrentCamera
local Mouse       = LocalPlayer:GetMouse()

----------------------------------------------------------------
-- CONFIGURAÇÃO DE JOGOS (PlaceIds atualizados Dezembro 2026)
----------------------------------------------------------------
local GAMES = {
    StealABrainrot     = 109983668079237,
    NaturalDisaster    = 189707,
    Brookhaven         = 4924922222,
    BloxFruits         = 2753915549,
    -- Adicione mais PlaceIds aqui se quiser
}

local LOGO_URL = "https://i.supaimg.com/ee0fe13b-adb6-4c89-8fc5-a445a09c5f07/2c9c4a6e-7e96-4887-8021-d39d18279ade.png"

local Theme = {
    Background  = Color3.fromRGB(10, 8, 18),
    Secondary   = Color3.fromRGB(18, 14, 30),
    Accent      = Color3.fromRGB(145, 45, 255),
    Accent2     = Color3.fromRGB(190, 80, 255),
    Text        = Color3.fromRGB(245, 245, 255),
    TextDark    = Color3.fromRGB(155, 145, 175),
    Success     = Color3.fromRGB(70, 255, 140),
    Danger      = Color3.fromRGB(255, 65, 90),
    Warning     = Color3.fromRGB(255, 190, 50),
}

----------------------------------------------------------------
-- STATE
----------------------------------------------------------------
local State = {
    Flying          = false,
    Noclip          = false,
    Speed           = 16,
    JumpPower       = 50,
    InfiniteJump    = false,
    AntiAFK         = true,
    Fullbright      = false,
    ESP             = false,
    Minimized       = false,
    CurrentTab      = "Home",
    -- Steal a Brainrot
    ESPBase         = false,
    ESPBrainrot     = false,
    AutoSteal       = false,
    -- Brookhaven
    TrollVoid       = false,
    -- Natural Disaster
    AntiFall        = false,
}

local Connections = {}
local ESPFolder   = Instance.new("Folder")
ESPFolder.Name    = "JeffzinESP"
ESPFolder.Parent  = CoreGui

----------------------------------------------------------------
-- UTILIDADES
----------------------------------------------------------------
local function Notify(title, text, duration)
    duration = duration or 3.5
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = title,
            Text = text,
            Duration = duration,
        })
    end)
end

local function GetCharacter()
    return LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
end

local function GetHumanoid()
    local c = GetCharacter()
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function GetRoot()
    local c = GetCharacter()
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function DetectGame()
    local id = game.PlaceId
    if id == GAMES.StealABrainrot then return "StealABrainrot"
    elseif id == GAMES.NaturalDisaster then return "NaturalDisaster"
    elseif id == GAMES.Brookhaven then return "Brookhaven"
    elseif id == GAMES.BloxFruits then return "BloxFruits"
    else return "Universal" end
end

local CurrentGame = DetectGame()

----------------------------------------------------------------
-- FEATURES UNIVERSAIS
----------------------------------------------------------------
local function SetSpeed(v)
    State.Speed = v
    local h = GetHumanoid()
    if h then h.WalkSpeed = v end
end

local function SetJump(v)
    State.JumpPower = v
    local h = GetHumanoid()
    if h then
        h.UseJumpPower = true
        h.JumpPower = v
    end
end

-- Fly
local FlyBV, FlyBG
local function ToggleFly(on)
    State.Flying = on
    local root = GetRoot()
    local hum  = GetHumanoid()
    if not root or not hum then return end

    if Connections.Fly then Connections.Fly:Disconnect() Connections.Fly = nil end
    if FlyBV then FlyBV:Destroy() FlyBV = nil end
    if FlyBG then FlyBG:Destroy() FlyBG = nil end

    if on then
        hum.PlatformStand = true
        FlyBV = Instance.new("BodyVelocity")
        FlyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        FlyBV.Velocity = Vector3.zero
        FlyBV.Parent = root

        FlyBG = Instance.new("BodyGyro")
        FlyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        FlyBG.P = 9e4
        FlyBG.Parent = root

        Connections.Fly = RunService.RenderStepped:Connect(function()
            if not State.Flying or not root.Parent then return end
            local cam = Camera.CFrame
            local dir = Vector3.zero
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir -= Vector3.yAxis end

            local spd = State.Speed * 2.2
            FlyBV.Velocity = dir.Magnitude > 0 and dir.Unit * spd or Vector3.zero
            FlyBG.CFrame = cam
        end)
        Notify("Jeffzin Hub", "Fly Ativado ✓", 2)
    else
        if hum then hum.PlatformStand = false end
        Notify("Jeffzin Hub", "Fly Desativado", 2)
    end
end

-- Noclip
local function ToggleNoclip(on)
    State.Noclip = on
    if Connections.Noclip then Connections.Noclip:Disconnect() Connections.Noclip = nil end
    if on then
        Connections.Noclip = RunService.Stepped:Connect(function()
            local char = LocalPlayer.Character
            if char then
                for _, p in ipairs(char:GetDescendants()) do
                    if p:IsA("BasePart") then p.CanCollide = false end
                end
            end
        end)
        Notify("Jeffzin Hub", "Noclip Ativado ✓", 2)
    else
        Notify("Jeffzin Hub", "Noclip Desativado", 2)
    end
end

-- Infinite Jump
local function ToggleInfJump(on)
    State.InfiniteJump = on
    if Connections.InfJump then Connections.InfJump:Disconnect() Connections.InfJump = nil end
    if on then
        Connections.InfJump = UserInputService.JumpRequest:Connect(function()
            local h = GetHumanoid()
            if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
        Notify("Jeffzin Hub", "Infinite Jump Ativado ✓", 2)
    else
        Notify("Jeffzin Hub", "Infinite Jump Desativado", 2)
    end
end

-- Anti AFK
local function ToggleAntiAFK(on)
    State.AntiAFK = on
    if Connections.AntiAFK then Connections.AntiAFK:Disconnect() Connections.AntiAFK = nil end
    if on then
        Connections.AntiAFK = LocalPlayer.Idled:Connect(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end
end

-- Fullbright
local function ToggleFullbright(on)
    State.Fullbright = on
    if on then
        Lighting.Brightness = 2.5
        Lighting.ClockTime = 14
        Lighting.FogEnd = 1e6
        Lighting.GlobalShadows = false
        Lighting.OutdoorAmbient = Color3.fromRGB(140, 140, 140)
        Notify("Jeffzin Hub", "Fullbright Ativado ✓", 2)
    else
        Lighting.Brightness = 1
        Lighting.FogEnd = 1000
        Lighting.GlobalShadows = true
        Notify("Jeffzin Hub", "Fullbright Desativado", 2)
    end
end

-- Player ESP genérico
local function ClearESP()
    for _, v in ipairs(ESPFolder:GetChildren()) do v:Destroy() end
end

local function TogglePlayerESP(on)
    State.ESP = on
    ClearESP()
    if Connections.ESP then Connections.ESP:Disconnect() Connections.ESP = nil end

    if on then
        Connections.ESP = RunService.RenderStepped:Connect(function()
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                    local root = plr.Character.HumanoidRootPart
                    if not ESPFolder:FindFirstChild(plr.Name) then
                        local bb = Instance.new("BillboardGui")
                        bb.Name = plr.Name
                        bb.Adornee = root
                        bb.Size = UDim2.fromOffset(120, 40)
                        bb.StudsOffset = Vector3.new(0, 3.2, 0)
                        bb.AlwaysOnTop = true
                        bb.Parent = ESPFolder

                        local lbl = Instance.new("TextLabel")
                        lbl.Size = UDim2.fromScale(1, 1)
                        lbl.BackgroundTransparency = 1
                        lbl.Text = plr.Name
                        lbl.TextColor3 = Theme.Accent2
                        lbl.TextStrokeTransparency = 0.4
                        lbl.Font = Enum.Font.GothamBold
                        lbl.TextSize = 13
                        lbl.Parent = bb
                    end
                end
            end
        end)
        Notify("Jeffzin Hub", "Player ESP Ativado ✓", 2)
    else
        Notify("Jeffzin Hub", "Player ESP Desativado", 2)
    end
end

----------------------------------------------------------------
-- FEATURES ESPECÍFICAS POR JOGO
----------------------------------------------------------------

-- ========== STEAL A BRAINROT ==========
local function ToggleESPBase(on)
    State.ESPBase = on
    Notify("Jeffzin Hub", "ESP Base " .. (on and "Ativado ✓" or "Desativado"), 2)
    -- Estrutura pronta: procura por bases/plots e cria highlight
    -- (precisa de update dos nomes dos objetos do jogo)
end

local function ToggleESPBrainrot(on)
    State.ESPBrainrot = on
    Notify("Jeffzin Hub", "ESP Brainrot " .. (on and "Ativado ✓" or "Desativado"), 2)
    -- Estrutura pronta para highlight de brainrots de alto valor
end

local function ToggleAutoSteal(on)
    State.AutoSteal = on
    if Connections.AutoSteal then Connections.AutoSteal:Disconnect() Connections.AutoSteal = nil end
    if on then
        Notify("Jeffzin Hub", "Auto Steal Ativado (estrutura pronta)", 3)
        -- Aqui entraria o loop de detecção de ProximityPrompt + fire
    else
        Notify("Jeffzin Hub", "Auto Steal Desativado", 2)
    end
end

-- ========== NATURAL DISASTER ==========
local function ToggleAntiFall(on)
    State.AntiFall = on
    if Connections.AntiFall then Connections.AntiFall:Disconnect() Connections.AntiFall = nil end
    if on then
        Connections.AntiFall = RunService.Heartbeat:Connect(function()
            local root = GetRoot()
            if root and root.Position.Y < -50 then
                root.CFrame = CFrame.new(0, 80, 0)
            end
        end)
        Notify("Jeffzin Hub", "Anti Fall / Anti Void Ativado ✓", 2)
    else
        Notify("Jeffzin Hub", "Anti Fall Desativado", 2)
    end
end

-- ========== BROOKHAVEN ==========
local function VoidPlayer(target)
    if not target or not target.Character then return end
    local root = target.Character:FindFirstChild("HumanoidRootPart")
    if root then
        -- Método clássico de void (pode precisar de update)
        root.CFrame = CFrame.new(0, -500, 0)
        Notify("Jeffzin Hub", "Void enviado em " .. target.Name, 2)
    end
end

----------------------------------------------------------------
-- UI
----------------------------------------------------------------
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "JeffzinHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() ScreenGui.Parent = CoreGui end)
if not ScreenGui.Parent then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

-- Main Window
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(620, 400)
Main.Position = UDim2.new(0.5, -310, 0.5, -200)
Main.BackgroundColor3 = Theme.Background
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Parent = ScreenGui

Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 14)
local stroke = Instance.new("UIStroke", Main)
stroke.Color = Theme.Accent
stroke.Thickness = 1.4
stroke.Transparency = 0.35

-- Sidebar
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 155, 1, 0)
Sidebar.BackgroundColor3 = Theme.Secondary
Sidebar.BorderSizePixel = 0
Sidebar.Parent = Main
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 14)

local Logo = Instance.new("TextLabel")
Logo.Size = UDim2.new(1, 0, 0, 48)
Logo.BackgroundTransparency = 1
Logo.Text = "JEFFZIN"
Logo.Font = Enum.Font.GothamBlack
Logo.TextSize = 22
Logo.TextColor3 = Theme.Accent2
Logo.Parent = Sidebar

local Sub = Instance.new("TextLabel")
Sub.Size = UDim2.new(1, 0, 0, 18)
Sub.Position = UDim2.new(0, 0, 0, 40)
Sub.BackgroundTransparency = 1
Sub.Text = "HUB  •  v2.0"
Sub.Font = Enum.Font.Gotham
Sub.TextSize = 11
Sub.TextColor3 = Theme.TextDark
Sub.Parent = Sidebar

-- Tabs
local TabList = {
    {Name = "Home",     Icon = "🏠"},
    {Name = "Main",     Icon = "⚡"},
    {Name = "Visuals",  Icon = "👁"},
    {Name = "Game",     Icon = "🎮"},
    {Name = "Settings", Icon = "⚙️"},
}

local TabButtons = {}
local ContentFrames = {}

for i, t in ipairs(TabList) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -18, 0, 36)
    btn.Position = UDim2.new(0, 9, 0, 70 + (i-1)*44)
    btn.BackgroundColor3 = Theme.Secondary
    btn.BackgroundTransparency = 1
    btn.Text = "  " .. t.Icon .. "  " .. t.Name
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 13
    btn.TextColor3 = Theme.TextDark
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.BorderSizePixel = 0
    btn.Parent = Sidebar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    TabButtons[t.Name] = btn

    local sc = Instance.new("ScrollingFrame")
    sc.Name = t.Name
    sc.Size = UDim2.new(1, -175, 1, -55)
    sc.Position = UDim2.new(0, 165, 0, 50)
    sc.BackgroundTransparency = 1
    sc.BorderSizePixel = 0
    sc.ScrollBarThickness = 3
    sc.ScrollBarImageColor3 = Theme.Accent
    sc.CanvasSize = UDim2.new(0, 0, 0, 700)
    sc.Visible = false
    sc.Parent = Main

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 7)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = sc

    ContentFrames[t.Name] = sc
end

-- Top bar
local Top = Instance.new("Frame")
Top.Size = UDim2.new(1, -155, 0, 45)
Top.Position = UDim2.new(0, 155, 0, 0)
Top.BackgroundTransparency = 1
Top.Parent = Main

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(0, 220, 1, 0)
TitleLbl.Position = UDim2.new(0, 12, 0, 0)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Text = "Home"
TitleLbl.Font = Enum.Font.GothamBold
TitleLbl.TextSize = 17
TitleLbl.TextColor3 = Theme.Text
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.Parent = Top

local StatusDot = Instance.new("Frame")
StatusDot.Size = UDim2.fromOffset(8, 8)
StatusDot.Position = UDim2.new(1, -95, 0.5, -4)
StatusDot.BackgroundColor3 = Theme.Success
StatusDot.BorderSizePixel = 0
StatusDot.Parent = Top
Instance.new("UICorner", StatusDot).CornerRadius = UDim.new(1, 0)

local StatusTxt = Instance.new("TextLabel")
StatusTxt.Size = UDim2.fromOffset(70, 45)
StatusTxt.Position = UDim2.new(1, -85, 0, 0)
StatusTxt.BackgroundTransparency = 1
StatusTxt.Text = "Active"
StatusTxt.Font = Enum.Font.Gotham
StatusTxt.TextSize = 12
StatusTxt.TextColor3 = Theme.TextDark
StatusTxt.Parent = Top

-- Minimize
local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.fromOffset(30, 30)
MinBtn.Position = UDim2.new(1, -40, 0.5, -15)
MinBtn.BackgroundColor3 = Theme.Secondary
MinBtn.Text = "—"
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 15
MinBtn.TextColor3 = Theme.Text
MinBtn.Parent = Top
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 7)

-- Floating logo (minimizado)
local FloatLogo = Instance.new("ImageButton")
FloatLogo.Name = "JeffzinFloat"
FloatLogo.Size = UDim2.fromOffset(100, 55)
FloatLogo.Position = UDim2.new(0, 25, 0.5, -27)
FloatLogo.BackgroundTransparency = 1
FloatLogo.Image = LOGO_URL
FloatLogo.ScaleType = Enum.ScaleType.Fit
FloatLogo.Visible = false
FloatLogo.Parent = ScreenGui

----------------------------------------------------------------
-- UI HELPERS
----------------------------------------------------------------
local function Section(parent, text)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -8, 0, 26)
    f.BackgroundTransparency = 1
    f.Parent = parent

    local l = Instance.new("TextLabel")
    l.Size = UDim2.fromScale(1, 1)
    l.BackgroundTransparency = 1
    l.Text = text
    l.Font = Enum.Font.GothamBold
    l.TextSize = 13
    l.TextColor3 = Theme.Accent2
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = f
    return f
end

local function Toggle(parent, text, default, cb)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -8, 0, 34)
    f.BackgroundColor3 = Theme.Secondary
    f.BorderSizePixel = 0
    f.Parent = parent
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)

    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -55, 1, 0)
    l.Position = UDim2.new(0, 12, 0, 0)
    l.BackgroundTransparency = 1
    l.Text = text
    l.Font = Enum.Font.Gotham
    l.TextSize = 12
    l.TextColor3 = Theme.Text
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = f

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.fromOffset(40, 20)
    btn.Position = UDim2.new(1, -48, 0.5, -10)
    btn.BackgroundColor3 = default and Theme.Accent or Color3.fromRGB(45, 40, 65)
    btn.Text = ""
    btn.Parent = f
    Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)

    local circle = Instance.new("Frame")
    circle.Size = UDim2.fromOffset(14, 14)
    circle.Position = default and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
    circle.BackgroundColor3 = Color3.new(1, 1, 1)
    circle.Parent = btn
    Instance.new("UICorner", circle).CornerRadius = UDim.new(1, 0)

    local on = default
    btn.MouseButton1Click:Connect(function()
        on = not on
        TweenService:Create(btn, TweenInfo.new(0.18), {
            BackgroundColor3 = on and Theme.Accent or Color3.fromRGB(45, 40, 65)
        }):Play()
        TweenService:Create(circle, TweenInfo.new(0.18), {
            Position = on and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
        }):Play()
        cb(on)
    end)
end

local function Slider(parent, text, min, max, default, cb)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -8, 0, 48)
    f.BackgroundColor3 = Theme.Secondary
    f.BorderSizePixel = 0
    f.Parent = parent
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)

    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -16, 0, 18)
    l.Position = UDim2.new(0, 10, 0, 4)
    l.BackgroundTransparency = 1
    l.Text = text .. ": " .. default
    l.Font = Enum.Font.Gotham
    l.TextSize = 12
    l.TextColor3 = Theme.Text
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = f

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -20, 0, 6)
    bar.Position = UDim2.new(0, 10, 0, 30)
    bar.BackgroundColor3 = Color3.fromRGB(35, 30, 55)
    bar.BorderSizePixel = 0
    bar.Parent = f
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default-min)/(max-min), 0, 1, 0)
    fill.BackgroundColor3 = Theme.Accent
    fill.BorderSizePixel = 0
    fill.Parent = bar
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local dragging = false
    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local rel = math.clamp((i.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
            fill.Size = UDim2.new(rel, 0, 1, 0)
            local val = math.floor(min + (max-min)*rel)
            l.Text = text .. ": " .. val
            cb(val)
        end
    end)
end

local function Button(parent, text, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -8, 0, 34)
    b.BackgroundColor3 = Theme.Accent
    b.Text = text
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 12
    b.TextColor3 = Theme.Text
    b.BorderSizePixel = 0
    b.Parent = parent
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    b.MouseButton1Click:Connect(cb)
end

local function Label(parent, text, color)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -8, 0, 40)
    l.BackgroundTransparency = 1
    l.Text = text
    l.Font = Enum.Font.Gotham
    l.TextSize = 12
    l.TextColor3 = color or Theme.TextDark
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextYAlignment = Enum.TextYAlignment.Top
    l.TextWrapped = true
    l.Parent = parent
end

----------------------------------------------------------------
-- CONSTRUIR ABAS
----------------------------------------------------------------

-- HOME
local home = ContentFrames.Home
Section(home, "Bem-vindo ao Jeffzin Hub")
Label(home, "Jogo detectado: " .. CurrentGame .. "\nPlaceId: " .. game.PlaceId .. "\n\nCada jogo tem suas próprias opções na aba Game.")
Section(home, "Proteção")
Toggle(home, "Anti-AFK", true, ToggleAntiAFK)

-- MAIN (Universal)
local main = ContentFrames.Main
Section(main, "Movimento Universal")
Toggle(main, "Fly", false, ToggleFly)
Toggle(main, "Noclip", false, ToggleNoclip)
Toggle(main, "Infinite Jump", false, ToggleInfJump)
Slider(main, "WalkSpeed", 16, 250, 16, SetSpeed)
Slider(main, "JumpPower", 50, 350, 50, SetJump)

-- VISUALS
local vis = ContentFrames.Visuals
Section(vis, "Visuals")
Toggle(vis, "Fullbright", false, ToggleFullbright)
Toggle(vis, "Player ESP", false, TogglePlayerESP)

-- GAME (específico por jogo)
local gameTab = ContentFrames.Game

if CurrentGame == "StealABrainrot" then
    Section(gameTab, "🧠 Steal a Brainrot")
    Label(gameTab, "Opções exclusivas para este jogo.")
    Section(gameTab, "ESP")
    Toggle(gameTab, "ESP Base", false, ToggleESPBase)
    Toggle(gameTab, "ESP Brainrot (valor)", false, ToggleESPBrainrot)
    Toggle(gameTab, "Player ESP", false, TogglePlayerESP)
    Section(gameTab, "Automação")
    Toggle(gameTab, "Auto Steal", false, ToggleAutoSteal)
    Toggle(gameTab, "Speed Boost (Steal)", false, function(v) SetSpeed(v and 90 or 16) end)
    Section(gameTab, "Movimento")
    Toggle(gameTab, "Fly", false, ToggleFly)
    Toggle(gameTab, "Noclip", false, ToggleNoclip)
    Toggle(gameTab, "Infinite Jump", false, ToggleInfJump)
    Section(gameTab, "Proteção")
    Toggle(gameTab, "Anti Ragdoll (placeholder)", false, function(v)
        Notify("Jeffzin Hub", "Anti Ragdoll " .. (v and "On" or "Off"), 2)
    end)

elseif CurrentGame == "NaturalDisaster" then
    Section(gameTab, "🌪️ Natural Disaster Survival")
    Label(gameTab, "Sobreviva a qualquer desastre.")
    Section(gameTab, "Sobrevivência")
    Toggle(gameTab, "Fly", false, ToggleFly)
    Toggle(gameTab, "Noclip", false, ToggleNoclip)
    Toggle(gameTab, "Anti Fall / Anti Void", false, ToggleAntiFall)
    Toggle(gameTab, "Infinite Jump", false, ToggleInfJump)
    Section(gameTab, "Teleporte")
    Button(gameTab, "Teleport para Ilha (centro)", function()
        local r = GetRoot()
        if r then r.CFrame = CFrame.new(0, 60, 0) end
    end)
    Button(gameTab, "Teleport Alto (seguro)", function()
        local r = GetRoot()
        if r then r.CFrame = CFrame.new(0, 200, 0) end
    end)
    Section(gameTab, "Visual")
    Toggle(gameTab, "Fullbright", false, ToggleFullbright)
    Toggle(gameTab, "Player ESP", false, TogglePlayerESP)

elseif CurrentGame == "Brookhaven" then
    Section(gameTab, "🏠 Brookhaven RP")
    Label(gameTab, "Troll e utilidades (sem visual troll).")
    Section(gameTab, "Movimento")
    Toggle(gameTab, "Fly", false, ToggleFly)
    Toggle(gameTab, "Noclip", false, ToggleNoclip)
    Toggle(gameTab, "Infinite Jump", false, ToggleInfJump)
    Slider(gameTab, "WalkSpeed", 16, 200, 16, SetSpeed)
    Section(gameTab, "Troll")
    Button(gameTab, "Void Player mais próximo", function()
        local closest, dist = nil, math.huge
        local myRoot = GetRoot()
        if not myRoot then return end
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                local d = (p.Character.HumanoidRootPart.Position - myRoot.Position).Magnitude
                if d < dist then dist = d; closest = p end
            end
        end
        if closest then VoidPlayer(closest) else Notify("Jeffzin Hub", "Nenhum player perto", 2) end
    end)
    Button(gameTab, "Fling mais próximo (placeholder)", function()
        Notify("Jeffzin Hub", "Fling precisa de update do método do jogo", 3)
    end)
    Section(gameTab, "Visual")
    Toggle(gameTab, "Player ESP", false, TogglePlayerESP)
    Toggle(gameTab, "Fullbright", false, ToggleFullbright)

elseif CurrentGame == "BloxFruits" then
    Section(gameTab, "⚔️ Blox Fruits")
    Label(gameTab, "Estrutura pronta para auto farm (precisa update constante).")
    Section(gameTab, "Movimento")
    Toggle(gameTab, "Fly", false, ToggleFly)
    Toggle(gameTab, "Noclip", false, ToggleNoclip)
    Toggle(gameTab, "Infinite Jump", false, ToggleInfJump)
    Section(gameTab, "Farm (placeholders)")
    Toggle(gameTab, "Auto Farm Level (estrutura)", false, function(v)
        Notify("Jeffzin Hub", "Auto Farm " .. (v and "ativado (precisa update)" or "desativado"), 3)
    end)
    Toggle(gameTab, "Fast Attack (estrutura)", false, function(v)
        Notify("Jeffzin Hub", "Fast Attack " .. (v and "On" or "Off"), 2)
    end)
    Section(gameTab, "Visual")
    Toggle(gameTab, "Player ESP", false, TogglePlayerESP)
    Toggle(gameTab, "Fullbright", false, ToggleFullbright)

else
    Section(gameTab, "🌐 Universal Mode")
    Label(gameTab, "Este jogo ainda não tem script específico.\nUse as abas Main e Visuals.\n\nAlguns jogos bloqueiam scripts (anti-cheat forte).")
    Section(gameTab, "Movimento")
    Toggle(gameTab, "Fly", false, ToggleFly)
    Toggle(gameTab, "Noclip", false, ToggleNoclip)
    Toggle(gameTab, "Infinite Jump", false, ToggleInfJump)
end

-- SETTINGS
local set = ContentFrames.Settings
Section(set, "Servidor")
Button(set, "Rejoin Server", function()
    TeleportService:Teleport(game.PlaceId, LocalPlayer)
end)
Button(set, "Server Hop (placeholder)", function()
    Notify("Jeffzin Hub", "Server Hop em breve", 2)
end)
Section(set, "Hub")
Button(set, "Destruir Hub", function()
    ScreenGui:Destroy()
end)
Label(set, "Jeffzin Hub v2.0\nFeito com carinho • Multi-Game")

----------------------------------------------------------------
-- SISTEMA DE ABAS
----------------------------------------------------------------
local function SwitchTab(name)
    for n, fr in pairs(ContentFrames) do
        fr.Visible = (n == name)
    end
    for n, btn in pairs(TabButtons) do
        if n == name then
            btn.BackgroundTransparency = 0
            btn.BackgroundColor3 = Theme.Accent
            btn.TextColor3 = Theme.Text
        else
            btn.BackgroundTransparency = 1
            btn.TextColor3 = Theme.TextDark
        end
    end
    TitleLbl.Text = name
    State.CurrentTab = name
end

for name, btn in pairs(TabButtons) do
    btn.MouseButton1Click:Connect(function() SwitchTab(name) end)
end
SwitchTab("Home")

----------------------------------------------------------------
-- MINIMIZE
----------------------------------------------------------------
MinBtn.MouseButton1Click:Connect(function()
    State.Minimized = true
    Main.Visible = false
    FloatLogo.Visible = true
end)

FloatLogo.MouseButton1Click:Connect(function()
    State.Minimized = false
    FloatLogo.Visible = false
    Main.Visible = true
end)

----------------------------------------------------------------
-- DRAG
----------------------------------------------------------------
local function MakeDraggable(frame)
    local dragging, dragStart, startPos
    frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

MakeDraggable(Main)
MakeDraggable(FloatLogo)

----------------------------------------------------------------
-- RESPAWN FIX
----------------------------------------------------------------
LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1.2)
    if State.Speed ~= 16 then SetSpeed(State.Speed) end
    if State.JumpPower ~= 50 then SetJump(State.JumpPower) end
    if State.Flying then ToggleFly(true) end
    if State.Noclip then ToggleNoclip(true) end
end)

----------------------------------------------------------------
-- INIT
----------------------------------------------------------------
ToggleAntiAFK(true)
Notify("Jeffzin Hub", "Carregado! Jogo: " .. CurrentGame, 5)

print("══════════════════════════════════════")
print("  JEFFZIN HUB v2.0 LOADED SUCCESSFULLY")
print("  Game Detected : " .. CurrentGame)
print("  PlaceId       : " .. game.PlaceId)
print("══════════════════════════════════════")
