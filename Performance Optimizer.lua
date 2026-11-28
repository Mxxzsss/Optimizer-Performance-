
-- PRO V11.1 | ULTRA POTATO
-- LocalScript en StarterPlayerScripts

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")
local Stats = game:GetService("Stats")
local UIS = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("PRO_V11")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "PRO_V11"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
gui.IgnoreGuiInset = true
gui.Parent = playerGui

local PURPLE = Color3.fromRGB(130, 65, 255)
local DARK = Color3.fromRGB(18, 15, 27)
local PANEL = Color3.fromRGB(30, 25, 43)
local WHITE = Color3.fromRGB(245, 245, 255)
local GREEN = Color3.fromRGB(70, 230, 130)
local RED = Color3.fromRGB(255, 65, 75)

local settings = {
    potato = false,
    shadows = false,
    effects = false,
    lowQuality = false
}

-- Guardar propiedades originales
local saved = {}

local function saveAndSet(obj, property, value)
    local success, current = pcall(function()
        return obj[property]
    end)

    if not success then return end

    saved[obj] = saved[obj] or {}

    if saved[obj][property] == nil then
        saved[obj][property] = current
    end

    pcall(function()
        obj[property] = value
    end)
end

local function restoreAll()
    for obj, properties in pairs(saved) do
        if obj and obj.Parent then
            for property, value in pairs(properties) do
                pcall(function()
                    obj[property] = value
                end)
            end
        end
    end

    table.clear(saved)
end

local function applyObject(obj)
    local potato = settings.potato
    local shadows = settings.shadows or potato
    local effects = settings.effects or potato
    local low = settings.lowQuality or potato

    if obj:IsA("BasePart") then
        if shadows then
            saveAndSet(obj, "CastShadow", false)
        end

        if low then
            saveAndSet(obj, "Material", Enum.Material.SmoothPlastic)
            saveAndSet(obj, "Reflectance", 0)
        end

    elseif obj:IsA("Decal") or obj:IsA("Texture") then
        if potato then
            saveAndSet(obj, "Transparency", 1)
        end

    elseif obj:IsA("ParticleEmitter")
        or obj:IsA("Trail")
        or obj:IsA("Beam")
        or obj:IsA("Fire")
        or obj:IsA("Smoke")
        or obj:IsA("Sparkles") then

        if effects then
            saveAndSet(obj, "Enabled", false)
        end

    elseif obj:IsA("PointLight")
        or obj:IsA("SpotLight")
        or obj:IsA("SurfaceLight")
        or obj:IsA("PostEffect") then

        if effects then
            saveAndSet(obj, "Enabled", false)
        end
    end
end

local originalGlobalShadows = Lighting.GlobalShadows
local originalTerrainDecoration = Workspace.Terrain.Decoration

local function applyOptimization()
    restoreAll()

    local shadows = settings.shadows or settings.potato

    Lighting.GlobalShadows = shadows and false or originalGlobalShadows

    Workspace.Terrain.Decoration =
        settings.potato and false or originalTerrainDecoration

    for _, obj in ipairs(Workspace:GetDescendants()) do
        applyObject(obj)
    end

    for _, obj in ipairs(Lighting:GetDescendants()) do
        applyObject(obj)
    end
end

Workspace.DescendantAdded:Connect(function(obj)
    task.defer(function()
        if obj.Parent then applyObject(obj) end
    end)
end)

Lighting.DescendantAdded:Connect(function(obj)
    task.defer(function()
        if obj.Parent then applyObject(obj) end
    end)
end)

-- Crear elementos
local function createFrame(parent, name, size, position, color, transparency)
    local frame = Instance.new("Frame")
    frame.Name = name
    frame.Size = size
    frame.Position = position
    frame.BackgroundColor3 = color
    frame.BackgroundTransparency = transparency or 0
    frame.BorderSizePixel = 0
    frame.Parent = parent

    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)

    return frame
end

local function createLabel(parent, text, size, position, textSize)
    local label = Instance.new("TextLabel")
    label.Size = size
    label.Position = position
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = WHITE
    label.Font = Enum.Font.GothamBold
    label.TextSize = textSize
    label.Parent = parent
    return label
end

-- Mini botón
local mini = Instance.new("TextButton")
mini.Size = UDim2.fromOffset(48, 42)
mini.Position = UDim2.new(0, 12, 0.55, 0)
mini.BackgroundColor3 = PURPLE
mini.Text = "PRO"
mini.TextColor3 = WHITE
mini.Font = Enum.Font.GothamBold
mini.TextSize = 15
mini.Parent = gui
Instance.new("UICorner", mini).CornerRadius = UDim.new(0, 10)

-- Menú
local main = createFrame(
    gui, "Main",
    UDim2.fromOffset(245, 365),
    UDim2.new(0, 15, 0.2, 0),
    DARK, 0.08
)
main.Visible = false

local stroke = Instance.new("UIStroke")
stroke.Color = PURPLE
stroke.Thickness = 1.5
stroke.Parent = main

createLabel(
    main, "PRO V11.1 | ULTRA",
    UDim2.new(1, -15, 0, 35),
    UDim2.fromOffset(10, 3), 15
).TextXAlignment = Enum.TextXAlignment.Left

mini.Activated:Connect(function()
    main.Visible = not main.Visible
end)

local function makeButton(text, y, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -20, 0, 34)
    button.Position = UDim2.fromOffset(10, y)
    button.BackgroundColor3 = PANEL
    button.BackgroundTransparency = 0.15
    button.BorderSizePixel = 0
    button.Text = text
    button.TextColor3 = WHITE
    button.Font = Enum.Font.GothamSemibold
    button.TextSize = 12
    button.Parent = main

    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 7)

    button.Activated:Connect(function()
        callback(button)
    end)

    return button
end

local function updateButton(button, label, enabled)
    button.Text = label .. (enabled and " [ON]" or " [OFF]")
    button.BackgroundColor3 = enabled
        and Color3.fromRGB(65, 45, 105)
        or PANEL
end

local potatoButton = makeButton("MODO PATATA [OFF]", 43, function(b)
    settings.potato = not settings.potato
    updateButton(b, "MODO PATATA", settings.potato)
    applyOptimization()
end)

local shadowButton = makeButton("SIN SOMBRAS [OFF]", 82, function(b)
    settings.shadows = not settings.shadows
    updateButton(b, "SIN SOMBRAS", settings.shadows)
    applyOptimization()
end)

local effectsButton = makeButton("SIN EFECTOS [OFF]", 121, function(b)
    settings.effects = not settings.effects
    updateButton(b, "SIN EFECTOS", settings.effects)
    applyOptimization()
end)

local qualityButton = makeButton("BAJA CALIDAD [OFF]", 160, function(b)
    settings.lowQuality = not settings.lowQuality
    updateButton(b, "BAJA CALIDAD", settings.lowQuality)
    applyOptimization()
end)

makeButton("RESTAURAR GRAFICOS", 199, function()
    settings.potato = false
    settings.shadows = false
    settings.effects = false
    settings.lowQuality = false

    applyOptimization()

    updateButton(potatoButton, "MODO PATATA", false)
    updateButton(shadowButton, "SIN SOMBRAS", false)
    updateButton(effectsButton, "SIN EFECTOS", false)
    updateButton(qualityButton, "BAJA CALIDAD", false)
end)

-- Ventana flotante FPS / Ping
local monitor = createFrame(
    gui, "Monitor",
    UDim2.fromOffset(145, 35),
    UDim2.new(1, -155, 0, 65),
    DARK, 0.35
)

local monitorText = createLabel(
    monitor, "FPS: -- | PING: --",
    UDim2.fromScale(1, 1),
    UDim2.fromOffset(0, 0), 10
)
monitorText.TextColor3 = GREEN

-- Ventana flotante de vida
local healthWindow = createFrame(
    gui, "HealthWindow",
    UDim2.fromOffset(145, 42),
    UDim2.new(1, -155, 0, 108),
    DARK, 0.35
)

local healthText = createLabel(
    healthWindow, "VIDA: --",
    UDim2.new(1, 0, 0, 17),
    UDim2.fromOffset(0, 0), 10
)

local healthBack = createFrame(
    healthWindow, "HealthBack",
    UDim2.new(1, -12, 0, 9),
    UDim2.fromOffset(6, 25),
    Color3.fromRGB(75, 40, 50), 0.2
)

local healthFill = createFrame(
    healthBack, "HealthFill",
    UDim2.fromScale(1, 1),
    UDim2.fromScale(0, 0),
    GREEN, 0.1
)

-- Visibilidad individual
local showFPS = true
local showHealth = true

makeButton("OCULTAR FPS", 240, function(b)
    showFPS = not showFPS
    monitor.Visible = showFPS
    b.Text = showFPS and "OCULTAR FPS" or "MOSTRAR FPS"
end)

makeButton("OCULTAR VIDA", 279, function(b)
    showHealth = not showHealth
    healthWindow.Visible = showHealth
    b.Text = showHealth and "OCULTAR VIDA" or "MOSTRAR VIDA"
end)

-- Arrastrar ventanas en móvil y PC
local function makeDraggable(frame)
    local dragging = false
    local dragStart
    local startPosition
    local dragInput

    frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then

            dragging = true
            dragStart = input.Position
            startPosition = frame.Position
            dragInput = input
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input == dragInput
        ) then
            local delta = input.Position - dragStart

            frame.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

makeDraggable(main)
makeDraggable(mini)
makeDraggable(monitor)
makeDraggable(healthWindow)

-- Vida del jugador
local function hideRobloxHealth()
    pcall(function()
        StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
    end)
end

local function connectCharacter(character)
    hideRobloxHealth()

    local humanoid = character:WaitForChild("Humanoid", 10)
    if not humanoid then return end

    local function updateHealth()
        local percent = math.clamp(
            humanoid.Health / math.max(humanoid.MaxHealth, 1),
            0, 1
        )

        healthFill.Size = UDim2.fromScale(percent, 1)
        healthFill.BackgroundColor3 = percent < 0.3 and RED or GREEN

        healthText.Text = "VIDA: " ..
            math.floor(humanoid.Health) .. " / " ..
            math.floor(humanoid.MaxHealth)
    end

    humanoid.HealthChanged:Connect(updateHealth)
    updateHealth()
end

player.CharacterAdded:Connect(function(character)
    task.wait(0.5)
    hideRobloxHealth()
    connectCharacter(character)
end)

if player.Character then
    task.spawn(connectCharacter, player.Character)
end

-- FPS
local frames = 0
local lastFPS = os.clock()
local currentFPS = 0

RunService.RenderStepped:Connect(function()
    frames += 1

    local now = os.clock()

    if now - lastFPS >= 0.5 then
        currentFPS = math.floor(frames / (now - lastFPS))
        frames = 0
        lastFPS = now
    end
end)

-- Ping
task.spawn(function()
    while gui.Parent do
        local ping = "--"

        pcall(function()
            local item = Stats.Network.ServerStatsItem:FindFirstChild("Data Ping")
            if item then
                ping = tostring(math.floor(item:GetValue()))
            end
        end)

        monitorText.Text = "FPS: " .. currentFPS .. " | PING: " .. ping .. " ms"
        task.wait(2)
    end
end)

print("PRO V11.1 ULTRA POTATO cargado")
