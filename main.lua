-- ================= LOAD UI =================
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
local Window = Rayfield:CreateWindow({
    Name = "Player OP Script | สคริปต์ ผู้เล่น OP  > V2",
    LoadingTitle = "Loading Script",
    LoadingSubtitle = "Mobile / PC",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "Rayfield UI",
        FileName = "By Thai script 101"
    }
})

-- ================= SERVICES =================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- =========================================================
-- 🏃 MOVEMENT
-- =========================================================
local MoveTab = Window:CreateTab("🏃 Movement | ความเคลื่อนไหว", 4483362458)

local WalkSpeedEnabled = false
local JumpPowerEnabled = false
local WalkSpeedValue = 16
local JumpPowerValue = 50
local InfJump = false

-- ===== APPLY MOVEMENT (FIX JUMPPOWER) =====
local function ApplyMovement()
    local char = LocalPlayer.Character
    if not char then return end

    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    -- WalkSpeed
    hum.WalkSpeed = WalkSpeedEnabled and WalkSpeedValue or 16

    -- JumpPower (สำคัญ)
    hum.UseJumpPower = true
    hum.JumpPower = JumpPowerEnabled and JumpPowerValue or 50
end

RunService.Heartbeat:Connect(ApplyMovement)

-- ===== ANTI RESET JUMPPOWER =====
local function HookHumanoid(char)
    local hum = char:WaitForChild("Humanoid",5)
    if not hum then return end

    hum.UseJumpPower = true

    hum:GetPropertyChangedSignal("UseJumpPower"):Connect(function()
        if JumpPowerEnabled then
            hum.UseJumpPower = true
        end
    end)

    hum:GetPropertyChangedSignal("JumpPower"):Connect(function()
        if JumpPowerEnabled then
            hum.JumpPower = JumpPowerValue
        end
    end)
end

if LocalPlayer.Character then
    HookHumanoid(LocalPlayer.Character)
end

LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(0.3)
    HookHumanoid(char)
    ApplyMovement()
end)

-- ===== INFINITE JUMP (มือถือ/จอย/คีย์บอร์ด) =====
UserInputService.JumpRequest:Connect(function()
    if not InfJump then return end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health > 0 then
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- ===== UI =====
MoveTab:CreateToggle({
    Name = "Enable WalkSpeed | เปิดใช้งาน วิ่งเร็ว",
    Callback = function(v) WalkSpeedEnabled = v end
})

MoveTab:CreateSlider({
    Name = "WalkSpeed | ความวิ่งเร็ว",
    Range = {0,500},
    Increment = 1,
    CurrentValue = WalkSpeedValue,
    Callback = function(v) WalkSpeedValue = v end
})

MoveTab:CreateToggle({
    Name = "Enable JumpPower | เปิดใช้งาน กระโดดสูง",
    Callback = function(v) JumpPowerEnabled = v end
})

MoveTab:CreateSlider({
    Name = "JumpPower | พลังกระโดด",
    Range = {0,500},
    Increment = 1,
    CurrentValue = JumpPowerValue,
    Callback = function(v) JumpPowerValue = v end
})

MoveTab:CreateToggle({
    Name = "🪂 Infinite Jump | กระโดดไม่จำกัด",
    Callback = function(v) InfJump = v end
})

-- =========================================================
-- ✈️ FLY (INFINITY / CAMERA ONLY)
-- =========================================================
local FlyTab = Window:CreateTab("✈️ Fly | บิน", 4483362458)

local FlyEnabled = false
local FlySpeed = 60
local BV, BG
local FlyConn, ProtectConn

local function StopFly()
    if FlyConn then FlyConn:Disconnect() FlyConn = nil end
    if ProtectConn then ProtectConn:Disconnect() ProtectConn = nil end
    if BV then BV:Destroy() BV = nil end
    if BG then BG:Destroy() BG = nil end
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
    if hum then hum.PlatformStand = false end
end

local function StartFly()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:WaitForChild("Humanoid")
    local hrp = char:WaitForChild("HumanoidRootPart")

    hum.PlatformStand = true

    BV = Instance.new("BodyVelocity")
    BV.MaxForce = Vector3.new(1e5,1e5,1e5)
    BV.Parent = hrp

    BG = Instance.new("BodyGyro")
    BG.MaxTorque = Vector3.new(1e5,1e5,1e5)
    BG.P = 9e4
    BG.Parent = hrp

    FlyConn = RunService.RenderStepped:Connect(function()
        if not FlyEnabled then return end

        local look = Camera.CFrame.LookVector
        local move = hum.MoveDirection

        BG.CFrame = CFrame.new(hrp.Position, hrp.Position + look)

        if move.Magnitude > 0 then
            BV.Velocity = look * FlySpeed
        else
            BV.Velocity = Vector3.zero
        end
    end)

    ProtectConn = RunService.Heartbeat:Connect(function()
        if FlyEnabled and hum.PlatformStand ~= true then
            hum.PlatformStand = true
        end
    end)
end

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.5)
    if FlyEnabled then
        StopFly()
        StartFly()
    end
end)

FlyTab:CreateToggle({
    Name = "Enable Fly | เปิดใช้งาน การบิน",
    Callback = function(v)
        FlyEnabled = v
        if v then StartFly() else StopFly() end
    end
})

FlyTab:CreateSlider({
    Name = "Fly Speed | ความเร็วบิน",
    Range = {10,500},
    Increment = 5,
    CurrentValue = FlySpeed,
    Callback = function(v) FlySpeed = v end
})

-- =========================================================
-- 🧱 NOCLIP
-- =========================================================
local NoClipTab = Window:CreateTab("🧱 NoClip | การทะลุ", 4483362458)
local NoClipEnabled = false

RunService.Stepped:Connect(function()
    if not NoClipEnabled then return end
    local char = LocalPlayer.Character
    if not char then return end
    for _,v in pairs(char:GetDescendants()) do
        if v:IsA("BasePart") then
            v.CanCollide = false
        end
    end
end)

NoClipTab:CreateToggle({
    Name = "Enable NoClip | เปิดใช้งาน การทะลุสิ่งของ",
    Callback = function(v) NoClipEnabled = v end
})

-- ================= SERVICES =================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local LP = Players.LocalPlayer

-- ================= ESP CONFIG =================
local ESPTab = Window:CreateTab("👁️ ESP | การมองทะลุ", 4483362458)

local ESP = {
    Enabled = false,

    -- Highlight
    EnemyColor = Color3.fromRGB(255,60,60),
    FriendColor = Color3.fromRGB(60,255,120),
    FillTransparency = 0.5,
    OutlineTransparency = 0,

    -- Text ESP
    Names = false,
    Health = false,
    Distance = false,

    NameSize = 14,
    HealthSize = 12,
    DistanceSize = 12
}

-- ================= STORAGE =================
local Highlights = {}
local TextESP = {}

-- ================= DRAWING TEXT =================
local function NewText()
    local t = Drawing.new("Text")
    t.Center = true
    t.Outline = true
    t.Font = 2
    t.Visible = false
    return t
end

-- ================= REMOVE ESP =================
local function RemoveESP(player)
    if Highlights[player] then
        Highlights[player]:Destroy()
        Highlights[player] = nil
    end
    if TextESP[player] then
        for _,v in pairs(TextESP[player]) do
            v:Remove()
        end
        TextESP[player] = nil
    end
end

-- ================= CREATE ESP =================
local function CreateESP(player)
    if player == LP then return end

    -- Highlight
    if not Highlights[player] then
        local h = Instance.new("Highlight")
        h.Name = "ESP_Highlight"
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        h.Enabled = false
        h.Parent = game:GetService("CoreGui")
        Highlights[player] = h

        local function SetChar(char)
            task.wait(0.1)
            if Highlights[player] then
                Highlights[player].Adornee = char
            end
        end

        if player.Character then
            SetChar(player.Character)
        end
        player.CharacterAdded:Connect(SetChar)
    end

    -- Text
    if not TextESP[player] then
        TextESP[player] = {
            Name = NewText(),
            HP = NewText(),
            Dist = NewText()
        }
    end
end

-- ================= PLAYER EVENTS =================
for _,p in pairs(Players:GetPlayers()) do
    CreateESP(p)
end

Players.PlayerAdded:Connect(CreateESP)
Players.PlayerRemoving:Connect(RemoveESP)

-- ================= RENDER LOOP (ANTI REMOVE + UPDATE) =================
RunService.RenderStepped:Connect(function()
    for _,player in pairs(Players:GetPlayers()) do
        if player == LP then continue end

        local char = player.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local hrp = char and char:FindFirstChild("HumanoidRootPart")

        -- ===== กันเกมลบ Highlight =====
        if ESP.Enabled then
            if not Highlights[player] or not Highlights[player].Parent then
                RemoveESP(player)
                CreateESP(player)
            end
        end

        local h = Highlights[player]
        local txt = TextESP[player]
        if not h or not txt then continue end

        -- ===== ปิดเมื่อไม่พร้อม =====
        if not ESP.Enabled or not char or not hum or hum.Health <= 0 or not hrp then
            h.Enabled = false
            txt.Name.Visible = false
            txt.HP.Visible = false
            txt.Dist.Visible = false
            continue
        end

        -- ===== สี ศัตรู / เพื่อน =====
        local color = (LP.Team and player.Team == LP.Team)
            and ESP.FriendColor or ESP.EnemyColor

        -- ===== Highlight =====
        h.FillColor = color
        h.OutlineColor = color
        h.FillTransparency = ESP.FillTransparency
        h.OutlineTransparency = ESP.OutlineTransparency
        h.Adornee = char
        h.Enabled = true

        -- ===== Position =====
        local pos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
        if not onScreen then
            txt.Name.Visible = false
            txt.HP.Visible = false
            txt.Dist.Visible = false
            continue
        end

        local dist = (Camera.CFrame.Position - hrp.Position).Magnitude

        -- ===== NAME =====
        if ESP.Names then
            txt.Name.Text = player.Name
            txt.Name.Size = ESP.NameSize
            txt.Name.Color = color
            txt.Name.Position = Vector2.new(pos.X, pos.Y - 40)
            txt.Name.Visible = true
        else
            txt.Name.Visible = false
        end

        -- ===== HP =====
        if ESP.Health then
            txt.HP.Text = "HP: "..math.floor(hum.Health)
            txt.HP.Size = ESP.HealthSize
            txt.HP.Color = Color3.fromRGB(0,255,0)
            txt.HP.Position = Vector2.new(pos.X, pos.Y + 30)
            txt.HP.Visible = true
        else
            txt.HP.Visible = false
        end

        -- ===== DISTANCE =====
        if ESP.Distance then
            txt.Dist.Text = math.floor(dist).."m"
            txt.Dist.Size = ESP.DistanceSize
            txt.Dist.Color = color
            txt.Dist.Position = Vector2.new(pos.X, pos.Y + 44)
            txt.Dist.Visible = true
        else
            txt.Dist.Visible = false
        end
    end
end)

ESPTab:CreateToggle({Name="👁️ ESP | มองทะลุผู้เล่น", Callback=function(v) ESP.Enabled=v end})
ESPTab:CreateToggle({Name="🧠 Name | มองชื่อ", Callback=function(v) ESP.Names=v end})
ESPTab:CreateToggle({Name="❤️ HP | มองเลือด", Callback=function(v) ESP.Health=v end})
ESPTab:CreateToggle({Name="📏 Distance | มองระยะห่าง", Callback=function(v) ESP.Distance=v end})

ESPTab:CreateColorPicker({Name="🔴 Enemy Color | สีศัตรู", Color=ESP.EnemyColor, Callback=function(c) ESP.EnemyColor=c end})
ESPTab:CreateColorPicker({Name="🟢 Friend | สีเพือน Color", Color=ESP.FriendColor, Callback=function(c) ESP.FriendColor=c end})

ESPTab:CreateSlider({Name="✨ Fill Transparency | ตัวความโปร่งใสของสี",Range={0,1},Increment=0.05,CurrentValue=ESP.FillTransparency,Callback=function(v)ESP.FillTransparency=v end})
ESPTab:CreateSlider({Name="🖊️ Outline Transparency |  ขอบความโปร่งใสของสี",Range={0,1},Increment=0.05,CurrentValue=ESP.OutlineTransparency,Callback=function(v)ESP.OutlineTransparency=v end})

ESPTab:CreateSlider({Name="🧠 Name Size | ขนาด ชื่อ",Range={8,24},Increment=1,CurrentValue=ESP.NameSize,Callback=function(v)ESP.NameSize=v end})
ESPTab:CreateSlider({Name="❤️ HP Size | ขนาดเลือด",Range={8,24},Increment=1,CurrentValue=ESP.HealthSize,Callback=function(v)ESP.HealthSize=v end})
ESPTab:CreateSlider({Name="📏 Dist Size | ขนาดระยะห่าง",Range={8,24},Increment=1,CurrentValue=ESP.DistanceSize,Callback=function(v)ESP.DistanceSize=v end})

-- =========================================================
-- 🧲 GRAVITY
-- =========================================================
local GravityTab = Window:CreateTab("🧲 Gravity | แรงโน้มถ่วง", 4483362458)

local GravityEnabled = false
local GravityValue = workspace.Gravity
local DefaultGravity = 196.2

-- ===== APPLY GRAVITY =====
local function ApplyGravity()
    if GravityEnabled then
        workspace.Gravity = GravityValue
    else
        workspace.Gravity = DefaultGravity
    end
end

-- ===== กันเกมรี Gravity =====
RunService.Heartbeat:Connect(function()
    if GravityEnabled and workspace.Gravity ~= GravityValue then
        workspace.Gravity = GravityValue
    end
end)

-- ===== ตาย / เกิดใหม่ =====
LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.3)
    ApplyGravity()
end)

-- UI
GravityTab:CreateToggle({
    Name = "Enable Gravity Control | เปิดใช้งานการปรับแรงโน้มถ่วง",
    Callback = function(v)
        GravityEnabled = v
        ApplyGravity()
    end
})

GravityTab:CreateSlider({
    Name = "Gravity Strength | ปรับแรงโน้มถ่วง",
    Range = {0,500},
    Increment = 1,
    CurrentValue = DefaultGravity,
    Callback = function(v)
        GravityValue = v
        if GravityEnabled then
            workspace.Gravity = GravityValue
        end
    end
})

-- =========================================================
-- 🌕 FB (ORIGINAL) + PERSONAL EDIT (SMART SWITCH)
-- =========================================================
local FBTab = Window:CreateTab("🌕 Light Game | แสงเกม", 4483362458)
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

-- ===== STATES =====
local FB_Auto = false
local PersonalEdit = false

-- ===== PERSONAL VALUES =====
local FB = {
    Brightness = 3,
    ClockTime = 14,
    FogEnd = 100000,
    GlobalShadows = false
}

-- ===== ORIGINAL GAME LIGHTING =====
local Original = {
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    FogEnd = Lighting.FogEnd,
    GlobalShadows = Lighting.GlobalShadows,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient
}

-- ===== APPLY AUTO FB (ORIGINAL STYLE) =====
local function ApplyAutoFB()
    Lighting.Brightness = Original.Brightness + 1.5
    Lighting.Ambient = Color3.fromRGB(255,255,255)
    Lighting.OutdoorAmbient = Color3.fromRGB(255,255,255)
end

-- ===== APPLY PERSONAL =====
local function ApplyPersonal()
    Lighting.Brightness = FB.Brightness
    Lighting.ClockTime = FB.ClockTime
    Lighting.FogEnd = FB.FogEnd
    Lighting.GlobalShadows = FB.GlobalShadows
    Lighting.Ambient = Color3.fromRGB(255,255,255)
    Lighting.OutdoorAmbient = Color3.fromRGB(255,255,255)
end

-- ===== RESTORE =====
local function RestoreLighting()
    for k,v in pairs(Original) do
        Lighting[k] = v
    end
end

-- ===== ANTI RESET LOOP =====
RunService.RenderStepped:Connect(function()
    if PersonalEdit then
        ApplyPersonal()
    elseif FB_Auto then
        ApplyAutoFB()
    end
end)

-- =========================================================
-- UI
-- =========================================================

FBTab:CreateToggle({
    Name = "🌕 Full Bright | แสงสว่างเต็มที่",
    Callback = function(v)
        if PersonalEdit then
            FB_Auto = false
            return
        end
        FB_Auto = v
        if not v then
            RestoreLighting()
        end
    end
})

FBTab:CreateToggle({
    Name = "🔧 Enable Personal Edit | เปิดใช้งานการแก้ไขส่วนบุคคล",
    Callback = function(v)
        PersonalEdit = v
        if v then
            FB_Auto = false -- 🔥 ปิด Auto ทันที
        else
            RestoreLighting()
        end
    end
})

FBTab:CreateSlider({
    Name = "☀️ Brightness | ความสว่าง",
    Range = {0,10},
    Increment = 0.1,
    CurrentValue = FB.Brightness,
    Callback = function(v)
        FB.Brightness = v
    end
})

FBTab:CreateSlider({
    Name = "⏰ Time Game | เวลาเกม",
    Range = {0,24},
    Increment = 0.1,
    CurrentValue = FB.ClockTime,
    Callback = function(v)
        FB.ClockTime = v
    end
})

FBTab:CreateSlider({
    Name = "🌫️ Fog Distance |  ระยะห่างของหมอก",
    Range = {0,100000},
    Increment = 500,
    CurrentValue = FB.FogEnd,
    Callback = function(v)
        FB.FogEnd = v
    end
})

FBTab:CreateToggle({
    Name = "🌗 Global Shadows | เงาทั่วโลก",
    Callback = function(v)
        FB.GlobalShadows = v
    end
})

-- ===== RESPAWN =====
LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.3)
    if PersonalEdit then
        ApplyPersonal()
    elseif FB_Auto then
        ApplyAutoFB()
    end
end)
