-- [[ SFA2 Ultimate Script | Global Edition ]] --
-- [[ Created By T_V_T_M ]] --

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer

-- [[ Config & Variables ]] --
local Config = {
    AutoFarm = false,
    Equipped = false,
    SelectedFarmChar = "Frisk",
    ESP_Toggles = {}
}

local LegoData = {} 
local Cooldowns = { Frisk = { Skill3 = 0 }, Chara = { Skill1 = 0, Skill2 = 0 } }
local Spots = {
    AFKCenter = CFrame.new(5568.16, 6.91, 8758.33),
    AFKStand = CFrame.new(5568.16, 9.5, 8758.33),
    FriskSpawn = CFrame.new(4980.53, 5.5, 8612.35),
    CharaSpawn = CFrame.new(7563.96, 6375.34, -6578.52)
}

local TargetFolders = {"Badge", "Exclusive", "Secret", "Extra", "Row 1", "Row 2", "Row 3", "Timeplayedchar"}

-- [[ 1. Anti-AFK (Stay connected > 20 mins) ]] --
task.spawn(function()
    local VirtualUser = game:GetService("VirtualUser")
    LocalPlayer.Idled:Connect(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end)

-- [[ 2. Helper Functions ]] --
local function getRoot() return LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") end

local function SetupAFKZone(state)
    local pName = "AFK_SAVE_PART"
    if state then
        if not workspace:FindFirstChild(pName) then
            local p = Instance.new("Part", workspace)
            p.Name = pName; p.Size = Vector3.new(30, 1, 30); p.Position = Spots.AFKCenter.Position
            p.Anchored = true; p.Material = Enum.Material.ForceField; p.Color = Color3.fromRGB(0, 255, 0)
        end
    else
        if workspace:FindFirstChild(pName) then workspace[pName]:Destroy() end
    end
end

LocalPlayer.CharacterAdded:Connect(function() Config.Equipped = false end)

-- [[ 3. ESP System ]] --
local function CreateLegoESP(object, folderName)
    if object:FindFirstChild("ESP_Core") then return end
    local sphere = Instance.new("SphereHandleAdornment", object)
    sphere.Name = "ESP_Core"; sphere.Adornee = object; sphere.Radius = 1.8; sphere.AlwaysOnTop = true; sphere.ZIndex = 10; sphere.Transparency = 0.3
    
    local bg = Instance.new("BillboardGui", object)
    bg.Name = "ESP_Text"; bg.AlwaysOnTop = true; bg.Size = UDim2.new(0, 150, 0, 40); bg.StudsOffset = Vector3.new(0, 5, 0)
    local tl = Instance.new("TextLabel", bg)
    tl.Size = UDim2.new(1, 0, 1, 0); tl.BackgroundTransparency = 1; tl.Text = object.Name; tl.Font = Enum.Font.GothamBold; tl.TextSize = 16; tl.TextColor3 = Color3.new(1, 1, 1); tl.TextStrokeTransparency = 0

    if not LegoData[folderName] then LegoData[folderName] = {} end
    LegoData[folderName][object] = { Sphere = sphere, Label = tl }
end

local function ClearESP(folderName)
    if LegoData[folderName] then
        for obj, visuals in pairs(LegoData[folderName]) do
            if obj:FindFirstChild("ESP_Core") then obj.ESP_Core:Destroy() end
            if obj:FindFirstChild("ESP_Text") then obj.ESP_Text:Destroy() end
        end
        LegoData[folderName] = {}
    end
end

-- [[ 4. UI Setup ]] --
local Window = Rayfield:CreateWindow({ 
    Name = "SFA2 Ultimate Hub ⚡ | By T_V_T_M", 
    LoadingTitle = "Loading Global Script..." 
})

local FarmTab = Window:CreateTab("🚀 Auto Farm")
local ESPTab = Window:CreateTab("👁️ ESP Master")

FarmTab:CreateDropdown({
    Name = "Select Character", Options = {"Frisk", "Chara"}, CurrentOption = "Frisk",
    Callback = function(v) Config.SelectedFarmChar = v Config.Equipped = false end
})

FarmTab:CreateToggle({ 
    Name = "Enable Auto Farm", 
    CurrentValue = false, 
    Callback = function(v) Config.AutoFarm = v SetupAFKZone(v) end 
})

local CharPath = workspace:WaitForChild("MAIN_GAME"):WaitForChild("Char")
for _, fName in ipairs(TargetFolders) do
    ESPTab:CreateToggle({
        Name = "Enable ESP: " .. fName, 
        CurrentValue = false,
        Callback = function(v) Config.ESP_Toggles[fName] = v if not v then ClearESP(fName) end end
    })
end

-- [[ 5. Loops ]] --
task.spawn(function()
    while task.wait(3) do
        for _, fName in ipairs(TargetFolders) do
            local folder = CharPath:FindFirstChild(fName)
            if folder then 
                for _, item in pairs(folder:GetChildren()) do 
                    if Config.ESP_Toggles[fName] then CreateLegoESP(item, fName) end 
                end 
            end
        end
    end
end)

RunService.Heartbeat:Connect(function()
    local bwPulse = (math.sin(tick() * 8) > 0) and Color3.new(1,1,1) or Color3.new(0,0,0)
    for fName, list in pairs(LegoData) do
        for obj, visuals in pairs(list) do
            if obj and obj.Parent then
                if fName == "Badge" then visuals.Sphere.Color3 = bwPulse visuals.Label.TextColor3 = bwPulse
                elseif fName == "Secret" then visuals.Sphere.Color3 = Color3.new(1,0,0) visuals.Label.TextColor3 = Color3.new(1,0,0)
                elseif fName == "Exclusive" then visuals.Sphere.Color3 = Color3.new(1,1,1) visuals.Label.TextColor3 = Color3.new(1,1,1)
                else visuals.Sphere.Color3 = Color3.fromRGB(150, 150, 150) visuals.Label.TextColor3 = Color3.fromRGB(150, 150, 150) end
            end
        end
    end
end)

-- [[ 6. Skill & Farm Logic ]] --
local function UseSkillWithDeselect(keycode)
    VirtualInputManager:SendKeyEvent(true, keycode, false, game)
    task.wait(0.1)
    VirtualInputManager:SendKeyEvent(false, keycode, false, game)
    task.wait(0.1)
    local endTime = tick() + 0.4
    while tick() < endTime do
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 1)
        task.wait(0.02)
        VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 1)
    end
    task.wait(0.1)
    VirtualInputManager:SendKeyEvent(true, keycode, false, game) -- Deselect Skill
    task.wait(0.05)
    VirtualInputManager:SendKeyEvent(false, keycode, false, game)
end

task.spawn(function()
    while task.wait(0.1) do
        if not Config.AutoFarm then continue end
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChild("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root or not hum or hum.Health <= 0 then Config.Equipped = false continue end

        -- Auto-Equip System
        if not Config.Equipped then
            local spot = (Config.SelectedFarmChar == "Frisk") and Spots.FriskSpawn or Spots.CharaSpawn
            root.CFrame = spot; task.wait(0.5)
            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game); task.wait(2.2); VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
            task.wait(1.5)
            if (root.Position - spot.Position).Magnitude > 50 then Config.Equipped = true end
            continue
        end

        -- Find Alive Dummy
        local dummy = nil
        local pFolder = workspace:FindFirstChild("Players")
        if pFolder then
            for _, v in pairs(pFolder:GetChildren()) do
                if v.Name == "The Funniest Dummy" then
                    local dHum = v:FindFirstChild("Humanoid")
                    if dHum and dHum.Health > 1 and dHum:GetState() ~= Enum.HumanoidStateType.Dead then
                        dummy = v break
                    end
                end
            end
        end

        local now = os.clock()
        if dummy and dummy:FindFirstChild("HumanoidRootPart") then
            local dHrp = dummy.HumanoidRootPart
            if Config.SelectedFarmChar == "Frisk" and now - Cooldowns.Frisk.Skill3 >= 8 then
                root.CFrame = dHrp.CFrame; task.wait(0.2); UseSkillWithDeselect(Enum.KeyCode.Three); root.CFrame = Spots.AFKStand; Cooldowns.Frisk.Skill3 = os.clock()
            elseif Config.SelectedFarmChar == "Chara" then
                local s1Ready = (now - Cooldowns.Chara.Skill1 >= 16)
                local s2Ready = (now - Cooldowns.Chara.Skill2 >= 6)
                if s1Ready or s2Ready then
                    root.CFrame = dHrp.CFrame; task.wait(0.2)
                    if s1Ready then UseSkillWithDeselect(Enum.KeyCode.One); Cooldowns.Chara.Skill1 = os.clock()
                    elseif s2Ready then UseSkillWithDeselect(Enum.KeyCode.Two); Cooldowns.Chara.Skill2 = os.clock() end
                    root.CFrame = Spots.AFKStand
                else root.CFrame = Spots.AFKStand end
            end
        else root.CFrame = Spots.AFKStand end
    end
end)
