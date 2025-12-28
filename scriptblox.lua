-- Blox Fruits Assistant v3.0
-- Advanced Game Enhancement System

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

-- Blox Fruits Specific Data
local FruitDatabase = {
    Common = {"Ice", "Flame", "Sand", "Dark", "Diamond", "Rubber", "Barrier", "Revive", "Love", "Spike"},
    Uncommon = {"Quake", "Human: Buddha", "String", "Bird: Falcon", "Rumble", "Ghost", "Dough", "Shadow", "Control", "Venom"},
    Rare = {"Gravity", "Phoenix", "Blizzard", "Sound", "Pain", "Portal", "Spider", "Chop", "Spring", "Bomb"},
    Legendary = {"Leopard", "Dragon", "Soul", "Mammoth", "T-Rex", "Kitsune", "Spirit", "Gas", "Light", "Magma"},
    Mythical = {"Buddha", "Portal", "Rumble", "Blizzard", "Dough", "Shadow", "Venom", "Control", "Dragon", "Leopard"}
}

-- Player Stats Enhancement
local PlayerEnhancer = {
    MaxHealth = 999999,
    MaxEnergy = 999999,
    WalkSpeed = 200,
    JumpPower = 150
}

-- Fruit ESP System
local FruitESP = {
    Active = false,
    Fruits = {},
    ESPFrames = {}
}

function FruitESP:Toggle()
    self.Active = not self.Active
    
    if self.Active then
        self:StartScanning()
    else
        self:ClearESP()
    end
    
    return self.Active
end

function FruitESP:StartScanning()
    spawn(function()
        while self.Active do
            self:ScanForFruits()
            wait(2)
        end
    end)
end

function FruitESP:ScanForFruits()
    -- Clear old ESP
    for _, frame in pairs(self.ESPFrames) do
        if frame then
            frame:Destroy()
        end
    end
    self.ESPFrames = {}
    
    -- Find fruits in workspace
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj.Name == "Fruit" or obj.Name:find("Fruit") then
            self:CreateESP(obj)
        end
    end
end

function FruitESP:CreateESP(fruit)
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "FruitESP_" .. fruit.Name
    billboard.Adornee = fruit
    billboard.Size = UDim2.new(0, 100, 0, 50)
    billboard.AlwaysOnTop = true
    billboard.MaxDistance = 500
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 1, 0)
    frame.BackgroundTransparency = 0.5
    frame.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
    frame.BorderSizePixel = 2
    frame.BorderColor3 = Color3.new(1, 1, 1)
    frame.Parent = billboard
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = "🍎 " .. fruit.Name
    label.TextColor3 = Color3.new(1, 1, 1)
    label.TextScaled = true
    label.Font = Enum.Font.GothamBold
    label.Parent = frame
    
    billboard.Parent = fruit
    
    table.insert(self.ESPFrames, billboard)
end

function FruitESP:ClearESP()
    for _, frame in pairs(self.ESPFrames) do
        if frame then
            frame:Destroy()
        end
    end
    self.ESPFrames = {}
end

-- Auto Farm System
local AutoFarm = {
    Active = false,
    Target = nil,
    FarmRange = 50
}

function AutoFarm:Toggle()
    self.Active = not self.Active
    
    if self.Active then
        self:StartFarming()
    end
    
    return self.Active
end

function AutoFarm:StartFarming()
    spawn(function()
        local player = Players.LocalPlayer
        local character = player.Character or player.CharacterAdded:Wait()
        local humanoid = character:WaitForChild("Humanoid")
        
        while self.Active do
            -- Find nearest NPC
            local nearestNPC = self:FindNearestNPC()
            
            if nearestNPC then
                -- Teleport to NPC
                character:PivotTo(nearestNPC:GetPivot())
                
                -- Attack NPC
                self:AttackNPC(nearestNPC)
            end
            
            wait(0.5)
        end
    end)
end

function AutoFarm:FindNearestNPC()
    local player = Players.LocalPlayer
    local character = player.Character
    if not character then return nil end
    
    local nearest = nil
    local nearestDistance = math.huge
    
    for _, npc in pairs(Workspace:GetChildren()) do
        if npc:FindFirstChild("Humanoid") and npc.Humanoid.Health > 0 then
            local distance = (character.PrimaryPart.Position - npc.PrimaryPart.Position).Magnitude
            
            if distance < self.FarmRange and distance < nearestDistance then
                nearest = npc
                nearestDistance = distance
            end
        end
    end
    
    return nearest
end

function AutoFarm:AttackNPC(npc)
    -- Simulate attack (actual attack would depend on game mechanics)
    local args = {
        [1] = npc,
        [2] = "Normal"
    }
    
    pcall(function()
        local combatEvent = ReplicatedStorage:FindFirstChild("CombatEvent")
        if combatEvent then
            combatEvent:FireServer(unpack(args))
        end
    end)
end

-- Player Stats Booster
function BoostPlayerStats()
    local player = Players.LocalPlayer
    local character = player.Character
    
    if character then
        local humanoid = character:FindFirstChild("Humanoid")
        if humanoid then
            -- Set max stats
            humanoid.MaxHealth = PlayerEnhancer.MaxHealth
            humanoid.Health = PlayerEnhancer.MaxHealth
            
            -- Movement
            humanoid.WalkSpeed = PlayerEnhancer.WalkSpeed
            humanoid.JumpPower = PlayerEnhancer.JumpPower
            
            -- Add forcefield for protection
            local forcefield = Instance.new("ForceField")
            forcefield.Parent = character
            
            -- Add glow effect
            local glow = Instance.new("PointLight")
            glow.Name = "PlayerGlow"
            glow.Brightness = 5
            glow.Range = 20
            glow.Color = Color3.new(0, 1, 1)
            glow.Parent = character.PrimaryPart
        end
    end
end

-- Fruit Spoofer (Get any fruit)
function SpoofFruit(fruitName)
    local fruitData = {
        Name = fruitName,
        Rarity = "Mythical",
        Value = 1000000,
        Obtained = os.time()
    }
    
    -- Try to add to inventory
    pcall(function()
        local remote = ReplicatedStorage:FindFirstChild("FruitRemote")
        if remote then
            remote:FireServer("AddFruit", fruitData)
        end
    end)
    
    return fruitData
end

-- Teleport System
local TeleportSystem = {
    Locations = {
        ["Starter Island"] = Vector3.new(100, 50, 100),
        ["Marine Fortress"] = Vector3.new(500, 100, 500),
        ["Sky Island"] = Vector3.new(0, 1000, 0),
        ["Underwater City"] = Vector3.new(300, -500, 300),
        ["Final Island"] = Vector3.new(1000, 200, 1000)
    }
}

function TeleportSystem:TeleportTo(locationName)
    local location = self.Locations[locationName]
    if not location then return false end
    
    local player = Players.LocalPlayer
    local character = player.Character
    if not character then return false end
    
    character:PivotTo(CFrame.new(location))
    return true
end

-- Create User Interface
function CreateBloxFruitsUI()
    local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
    
    -- Remove old UI
    local oldUI = PlayerGui:FindFirstChild("BloxFruitsUI")
    if oldUI then oldUI:Destroy() end
    
    -- Main GUI
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "BloxFruitsUI"
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    
    -- Main Frame
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0.25, 0, 0.6, 0)
    mainFrame.Position = UDim2.new(0.02, 0, 0.2, 0)
    mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    mainFrame.BorderSizePixel = 2
    mainFrame.BorderColor3 = Color3.fromRGB(0, 150, 255)
    mainFrame.Parent = screenGui
    
    -- Title
    local title = Instance.new("TextLabel")
    title.Text = "⚔️ Blox Fruits Assistant"
    title.Size = UDim2.new(1, 0, 0.08, 0)
    title.Position = UDim2.new(0, 0, 0, 0)
    title.BackgroundColor3 = Color3.fromRGB(0, 100, 200)
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextScaled = true
    title.Font = Enum.Font.GothamBold
    title.Parent = mainFrame
    
    -- Buttons Configuration
    local buttons = {
        {Name = "FruitESP", Text = "👁️ Fruit ESP", Color = Color3.fromRGB(0, 200, 0), YPos = 0.1},
        {Name = "AutoFarm", Text = "🤖 Auto Farm", Color = Color3.fromRGB(200, 100, 0), YPos = 0.2},
        {Name = "BoostStats", Text = "💪 Boost Stats", Color = Color3.fromRGB(200, 0, 0), YPos = 0.3},
        {Name = "Teleport", Text = "📍 Teleports", Color = Color3.fromRGB(150, 0, 200), YPos = 0.4},
        {Name = "GetFruit", Text = "🍎 Get Fruit", Color = Color3.fromRGB(255, 215, 0), YPos = 0.5},
        {Name = "Close", Text = "✕ Close", Color = Color3.fromRGB(200, 0, 0), YPos = 0.9}
    }
    
    -- Create Buttons
    for _, btnConfig in ipairs(buttons) do
        local button = Instance.new("TextButton")
        button.Name = btnConfig.Name
        button.Text = btnConfig.Text
        button.Size = UDim2.new(0.9, 0, 0.08, 0)
        button.Position = UDim2.new(0.05, 0, btnConfig.YPos, 0)
        button.BackgroundColor3 = btnConfig.Color
        button.TextColor3 = Color3.new(1, 1, 1)
        button.TextScaled = true
        button.Font = Enum.Font.GothamBold
        button.Parent = mainFrame
        
        -- Button functionality
        if btnConfig.Name == "FruitESP" then
            button.MouseButton1Click:Connect(function()
                local status = FruitESP:Toggle()
                button.Text = status and "👁️ ESP: ON" or "👁️ Fruit ESP"
            end)
        elseif btnConfig.Name == "AutoFarm" then
            button.MouseButton1Click:Connect(function()
                local status = AutoFarm:Toggle()
                button.Text = status and "🤖 Farming: ON" or "🤖 Auto Farm"
            end)
        elseif btnConfig.Name == "BoostStats" then
            button.MouseButton1Click:Connect(BoostPlayerStats)
        elseif btnConfig.Name == "Teleport" then
            button.MouseButton1Click:Connect(function()
                CreateTeleportMenu(mainFrame)
            end)
        elseif btnConfig.Name == "GetFruit" then
            button.MouseButton1Click:Connect(function()
                CreateFruitMenu(mainFrame)
            end)
        elseif btnConfig.Name == "Close" then
            button.MouseButton1Click:Connect(function()
                screenGui:Destroy()
            end)
        end
    end
    
    -- Status Label
    local statusLabel = Instance.new("TextLabel")
    statusLabel.Name = "Status"
    statusLabel.Text = "Ready to enhance your Blox Fruits experience!"
    statusLabel.Size = UDim2.new(1, 0, 0.06, 0)
    statusLabel.Position = UDim2.new(0, 0, 0.85, 0)
    statusLabel.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    statusLabel.TextColor3 = Color3.new(0, 1, 0)
    statusLabel.TextScaled = true
    statusLabel.Parent = mainFrame
    
    -- Make draggable
    local dragging = false
    local dragStart, startPos
    
    title.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = mainFrame.Position
        end
    end)
    
    title.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            dragging = input
        end
    end)
    
    game:GetService("UserInputService").InputChanged:Connect(function(input)
        if dragging and input == dragging then
            local delta = input.Position - dragStart
            mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                                           startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    
    game:GetService("UserInputService").InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    
    screenGui.Parent = PlayerGui
    return screenGui
end

-- Teleport Menu
function CreateTeleportMenu(parentFrame)
    local teleportFrame = Instance.new("Frame")
    teleportFrame.Name = "TeleportMenu"
    teleportFrame.Size = UDim2.new(0.8, 0, 0.6, 0)
    teleportFrame.Position = UDim2.new(0.1, 0, 0.2, 0)
    teleportFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
    teleportFrame.BorderSizePixel = 2
    teleportFrame.Visible = true
    teleportFrame.Parent = parentFrame
    
    local title = Instance.new("TextLabel")
    title.Text = "📍 Teleport Locations"
    title.Size = UDim2.new(1, 0, 0.1, 0)
    title.BackgroundColor3 = Color3.fromRGB(0, 100, 200)
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextScaled = true
    title.Parent = teleportFrame
    
    local locations = {"Starter Island", "Marine Fortress", "Sky Island", "Underwater City", "Final Island"}
    
    for i, location in ipairs(locations) do
        local btn = Instance.new("TextButton")
        btn.Text = location
        btn.Size = UDim2.new(0.9, 0, 0.12, 0)
        btn.Position = UDim2.new(0.05, 0, 0.1 + (i * 0.15), 0)
        btn.BackgroundColor3 = Color3.fromRGB(50, 100, 200)
        btn.TextColor3 = Color3.new(1, 1, 1)
        btn.TextScaled = true
        btn.Parent = teleportFrame
        
        btn.MouseButton1Click:Connect(function()
            TeleportSystem:TeleportTo(location)
            teleportFrame:Destroy()
        end)
    end
    
    local closeBtn = Instance.new("TextButton")
    closeBtn.Text = "✕ Close"
    closeBtn.Size = UDim2.new(0.9, 0, 0.12, 0)
    closeBtn.Position = UDim2.new(0.05, 0, 0.9, 0)
    closeBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
    closeBtn.TextColor3 = Color3.new(1, 1, 1)
    closeBtn.Parent = teleportFrame
    
    closeBtn.MouseButton1Click:Connect(function()
        teleportFrame:Destroy()
    end)
end

-- Fruit Menu
function CreateFruitMenu(parentFrame)
    local fruitFrame = Instance.new("Frame")
    fruitFrame.Name = "FruitMenu"
    fruitFrame.Size = UDim2.new(0.8, 0, 0.6, 0)
    fruitFrame.Position = UDim2.new(0.1, 0, 0.2, 0)
    fruitFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
    fruitFrame.BorderSizePixel = 2
    fruitFrame.Visible = true
    fruitFrame.Parent = parentFrame
    
    local title = Instance.new("TextLabel")
    title.Text = "🍎 Get Any Fruit"
    title.Size = UDim2.new(1, 0, 0.1, 0)
    title.BackgroundColor3 = Color3.fromRGB(200, 100, 0)
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextScaled = true
    title.Parent = fruitFrame
    
    local scrollFrame = Instance.new("ScrollingFrame")
    scrollFrame.Size = UDim2.new(0.95, 0, 0.7, 0)
    scrollFrame.Position = UDim2.new(0.025, 0, 0.15, 0)
    scrollFrame.BackgroundTransparency = 1
    scrollFrame.ScrollBarThickness = 8
    scrollFrame.Parent = fruitFrame
    
    local fruits = {"Leopard", "Dragon", "Kitsune", "T-Rex", "Mammoth", "Spirit", "Venom", "Control", "Dough", "Shadow"}
    
    for i, fruit in ipairs(fruits) do
        local btn = Instance.new("TextButton")
        btn.Text = "🍎 " .. fruit
        btn.Size = UDim2.new(0.9, 0, 0, 40)
        btn.Position = UDim2.new(0.05, 0, 0, (i-1) * 45)
        btn.BackgroundColor3 = Color3.fromRGB(60, 60, 100)
        btn.TextColor3 = Color3.new(1, 1, 1)
        btn.TextScaled = true
        btn.Parent = scrollFrame
        
        btn.MouseButton1Click:Connect(function()
            SpoofFruit(fruit)
            fruitFrame:Destroy()
        end)
    end
    
    scrollFrame.CanvasSize = UDim2.new(0, 0, 0, #fruits * 45)
    
    local closeBtn = Instance.new("TextButton")
    closeBtn.Text = "✕ Close"
    closeBtn.Size = UDim2.new(0.9, 0, 0.12, 0)
    closeBtn.Position = UDim2.new(0.05, 0, 0.9, 0)
    closeBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
    closeBtn.TextColor3 = Color3.new(1, 1, 1)
    closeBtn.Parent = fruitFrame
    
    closeBtn.MouseButton1Click:Connect(function()
        fruitFrame:Destroy()
    end)
end

-- Initialize System
function InitializeBloxFruitsSystem()
    print("=" .. string.rep("=", 50))
    print("⚔️ Blox Fruits Assistant v3.0")
    print("🔥 Ultimate Enhancement System")
    print("=" .. string.rep("=", 50))
    
    -- Wait for game load
    if not game:IsLoaded() then
        game.Loaded:Wait()
    end
    
    Players.LocalPlayer:WaitForChild("PlayerGui")
    
    -- Create UI
    CreateBloxFruitsUI()
    
    -- Auto stats boost after 5 seconds
    spawn(function()
        wait(5)
        BoostPlayerStats()
        print("✅ Player stats boosted!")
    end)
end

-- Start the system
InitializeBloxFruitsSystem()

return {
    ToggleESP = function() return FruitESP:Toggle() end,
    ToggleAutoFarm = function() return AutoFarm:Toggle() end,
    BoostStats = BoostPlayerStats,
    GetFruit = SpoofFruit,
    Teleport = TeleportSystem.TeleportTo
}
