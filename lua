-- Script FIXED: Clones Múltiples de CHANCE (@SoyEstrellaJsjs) + GUI MOVIBLE CORREGIDA
-- 🎉 DRAGGING ARREGLADO: Ahora arrastra SOLO la barra superior, botones/texto NO DESAPARECEN.
-- Usa Players:GetUserIdFromUserNameAsync("SoyEstrellaJsjs") → Avatar EXACTO sin hardcode.
-- Verde: ➕ Añadir, Rojo: ➖ Quitar. Perfecto en Delta Mobile.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local clones = {}

local TARGET_USERNAME = "SoyEstrellaJsjs"  -- Username de tu amigo (de la @)

-- Destruir clon
local function destroyClone(cloneChar)
    if cloneChar and cloneChar.Parent then
        cloneChar:Destroy()
    end
    if cloneChar._connections then
        for _, conn in pairs(cloneChar._connections) do
            if conn then conn:Disconnect() end
        end
    end
end

-- Setup seguidor
local function setupFollower(playerChar, cloneChar)
    local playerHRP = playerChar:WaitForChild("HumanoidRootPart")
    local cloneHRP = cloneChar:WaitForChild("HumanoidRootPart", 5)
    local playerHum = playerChar:WaitForChild("Humanoid")
    local cloneHum = cloneChar:WaitForChild("Humanoid")

    if not cloneHRP or not cloneHum then return end

    cloneHum.MaxHealth = math.huge
    cloneHum.Health = math.huge
    cloneHum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None

    local index = #clones
    local offset = CFrame.new((index % 2 == 0 and 6 or -6), 0, -8 - (index * 2))

    local playerAttach = Instance.new("Attachment")
    playerAttach.CFrame = offset
    playerAttach.Parent = playerHRP

    local cloneAttach = Instance.new("Attachment")
    cloneAttach.Parent = cloneHRP

    local alignPos = Instance.new("AlignPosition")
    alignPos.Attachment0 = cloneAttach
    alignPos.Attachment1 = playerAttach
    alignPos.MaxForce = 50000
    alignPos.MaxVelocity = math.huge
    alignPos.Responsiveness = 80
    alignPos.Parent = cloneHRP

    local alignOri = Instance.new("AlignOrientation")
    alignOri.Attachment0 = cloneAttach
    alignOri.Attachment1 = playerAttach
    alignOri.MaxTorque = 50000
    alignOri.Responsiveness = 80
    alignOri.Parent = cloneHRP

    local jumpConn = playerHum.JumpRequest:Connect(function()
        cloneHum.Jump = true
    end)

    local moveConn = RunService.Heartbeat:Connect(function()
        if playerChar.Parent and cloneChar.Parent then
            local pHum = playerChar.Humanoid
            local cHum = cloneChar.Humanoid
            cHum.WalkSpeed = pHum.WalkSpeed
            cHum.JumpHeight = pHum.JumpHeight
            cHum:Move(pHum.MoveDirection, false)
            cHum.PlatformStand = pHum.PlatformStand
        end
    end)

    cloneChar._connections = {jumpConn, moveConn}
end

-- Añadir clon
local function addClone()
    if not player.Character then 
        print("🛑 Espera a cargar tu personaje.")
        return 
    end
    local playerChar = player.Character

    local success, targetUserId = pcall(function()
        return Players:GetUserIdFromUserNameAsync(TARGET_USERNAME)
    end)

    if not success or not targetUserId then
        print("❌ Error: No se encontró '" .. TARGET_USERNAME .. "'. Verifica el username.")
        return
    end

    local rigType = playerChar.Humanoid.RigType

    local cloneChar = Players:CreateHumanoidModelFromUserId(targetUserId, rigType)
    cloneChar.Name = "ChanceClone_" .. (#clones + 1)
    cloneChar.Parent = workspace

    for _, obj in pairs(cloneChar:GetDescendants()) do
        if obj:IsA("Script") or obj:IsA("LocalScript") or obj:IsA("ModuleScript") then
            obj:Destroy()
        end
    end

    table.insert(clones, cloneChar)
    setupFollower(playerChar, cloneChar)

    print("🧬 Clon de CHANCE añadido! Total: " .. #clones)
end

-- Quitar último
local function removeClone()
    if #clones == 0 then 
        print("No hay clones.")
        return 
    end
    local lastClone = table.remove(clones)
    destroyClone(lastClone)
    print("❌ Clon quitado. Total: " .. #clones)
end

-- GUI con DRAGGING CORREGIDO (solo en título)
local function createGUI()
    local sg = Instance.new("ScreenGui")
    sg.Name = "ChanceCloneGUI"
    sg.ResetOnSpawn = false
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    sg.Parent = player:WaitForChild("PlayerGui")

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 260, 0, 130)
    frame.Position = UDim2.new(0.5, -130, 0.1, 0)
    frame.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
    frame.BorderSizePixel = 0
    frame.ZIndex = 10
    frame.Parent = sg

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = frame

    -- TÍTULO (ARRASTRABLE)
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 40)
    title.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
    title.Text = "🧬 Clones de CHANCE (0)"
    title.TextColor3 = Color3.new(1,1,1)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 18
    title.ZIndex = 11
    title.Parent = frame

    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 12)
    titleCorner.Parent = title

    title.Active = true  -- Solo título arrastrable

    local function updateTitle()
        title.Text = "🧬 Clones de CHANCE (" .. #clones .. ")"
    end

    -- DRAGGING PROPER (solo título, sin conflictos)
    local dragging = false
    local dragInput = nil
    local dragStart = nil
    local startPos = nil

    title.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    title.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    -- Botón VERDE
    local addBtn = Instance.new("TextButton")
    addBtn.Size = UDim2.new(0.45, -5, 0, 60)
    addBtn.Position = UDim2.new(0.05, 0, 0.4, 0)
    addBtn.BackgroundColor3 = Color3.fromRGB(0, 220, 0)
    addBtn.Text = "➕ Añadir"
    addBtn.TextColor3 = Color3.new(1,1,1)
    addBtn.Font = Enum.Font.Gotham
    addBtn.TextSize = 20
    addBtn.ZIndex = 12
    addBtn.Parent = frame

    local addCorner = Instance.new("UICorner")
    addCorner.CornerRadius = UDim.new(0, 10)
    addCorner.Parent = addBtn

    addBtn.MouseButton1Click:Connect(function()
        addClone()
        updateTitle()
    end)

    -- Botón ROJO
    local removeBtn = Instance.new("TextButton")
    removeBtn.Size = UDim2.new(0.45, -5, 0, 60)
    removeBtn.Position = UDim2.new(0.5, 0, 0.4, 0)
    removeBtn.BackgroundColor3 = Color3.fromRGB(220, 0, 0)
    removeBtn.Text = "➖ Quitar"
    removeBtn.TextColor3 = Color3.new(1,1,1)
    removeBtn.Font = Enum.Font.Gotham
    removeBtn.TextSize = 20
    removeBtn.ZIndex = 12
    removeBtn.Parent = frame

    local removeCorner = Instance.new("UICorner")
    removeCorner.CornerRadius = UDim.new(0, 10)
    removeCorner.Parent = removeBtn

    removeBtn.MouseButton1Click:Connect(function()
        removeClone()
        updateTitle()
    end)

    updateTitle()
    print("🎮 GUI de CHANCE FIXED! Arrastra SOLO la barra superior. ✅")
end

player.CharacterAdded:Connect(function()
    wait(2)
    if not player.PlayerGui:FindFirstChild("ChanceCloneGUI") then
        createGUI()
    end
end)

createGUI()
