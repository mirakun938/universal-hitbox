local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

--------------------------------------------------------------------------------
-- ตั้งค่าระบบ (CONFIG)
--------------------------------------------------------------------------------
local isHitboxEnabled = true
local hitboxSize = 6                     -- ขนาดเริ่มต้น (Studs)
local hitboxTransparency = 0.75           -- ความโปร่งใส (0 = ทึบ, 1 = ล่องหน)
local targetPartName = "Head"             -- "Head" หรือ "HumanoidRootPart"

local SIZE_OPTIONS = {8, 12, 15, 20, 30}
local currentSizeIndex = 3

--------------------------------------------------------------------------------
-- ฟังก์ชันขยาย Hitbox แบบตรงจุด
--------------------------------------------------------------------------------
local function expandZombieHitbox(model)
    if not isHitboxEnabled or not model or not model:IsA("Model") then return end

    -- ค้นหาชิ้นส่วนเป้าหมาย (รองรับทั้ง Head, HumanoidRootPart, Torso, UpperTorso)
    local part = model:FindFirstChild(targetPartName)
        or model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChild("Head")
        or model:FindFirstChild("UpperTorso")
        or model:FindFirstChild("Torso")
        or model.PrimaryPart

    if part and part:IsA("BasePart") then
        part.Size = Vector3.new(hitboxSize, hitboxSize, hitboxSize)
        part.Transparency = hitboxTransparency
        part.CanCollide = false
        part.Massless = true
        part.Material = Enum.Material.Neon
        part.Color = (targetPartName == "Head") and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(255, 170, 0)
    end
end

--------------------------------------------------------------------------------
-- จัดการ UI
--------------------------------------------------------------------------------
pcall(function()
    local oldGui = (gethui and gethui():FindFirstChild("EnemiesHitboxGui")) or CoreGui:FindFirstChild("EnemiesHitboxGui")
    if oldGui then oldGui:Destroy() end
end)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "EnemiesHitboxGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = (gethui and gethui()) or CoreGui or LocalPlayer:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
local MainCorner = Instance.new("UICorner")
local TitleLabel = Instance.new("TextLabel")
local ToggleBtn = Instance.new("TextButton")
local ToggleCorner = Instance.new("UICorner")
local SizeBtn = Instance.new("TextButton")
local SizeCorner = Instance.new("UICorner")
local PartBtn = Instance.new("TextButton")
local PartCorner = Instance.new("UICorner")

MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.Position = UDim2.new(0.05, 0, 0.35, 0)
MainFrame.Size = UDim2.new(0, 195, 0, 150)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MainFrame.BackgroundTransparency = 0.15
MainFrame.Active = true
MainFrame.Draggable = true

MainCorner.CornerRadius = UDim.new(0, 8)
MainCorner.Parent = MainFrame

TitleLabel.Name = "TitleLabel"
TitleLabel.Parent = MainFrame
TitleLabel.Size = UDim2.new(1, 0, 0, 28)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "🧟 ENEMIES HITBOX"
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.TextSize = 13
TitleLabel.Font = Enum.Font.SourceSansBold

ToggleBtn.Name = "ToggleBtn"
ToggleBtn.Parent = MainFrame
ToggleBtn.Position = UDim2.new(0.08, 0, 0.21, 0)
ToggleBtn.Size = UDim2.new(0.84, 0, 0, 30)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 100)
ToggleBtn.Text = "✅ STATUS: ON"
ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleBtn.TextSize = 12
ToggleBtn.Font = Enum.Font.SourceSansBold

ToggleCorner.CornerRadius = UDim.new(0, 6)
ToggleCorner.Parent = ToggleBtn

SizeBtn.Name = "SizeBtn"
SizeBtn.Parent = MainFrame
SizeBtn.Position = UDim2.new(0.08, 0, 0.46, 0)
SizeBtn.Size = UDim2.new(0.84, 0, 0, 30)
SizeBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
SizeBtn.Text = "📏 SIZE: " .. hitboxSize .. " STUDS"
SizeBtn.TextColor3 = Color3.fromRGB(255, 220, 100)
SizeBtn.TextSize = 12
SizeBtn.Font = Enum.Font.SourceSansBold

SizeCorner.CornerRadius = UDim.new(0, 6)
SizeCorner.Parent = SizeBtn

PartBtn.Name = "PartBtn"
PartBtn.Parent = MainFrame
PartBtn.Position = UDim2.new(0.08, 0, 0.71, 0)
PartBtn.Size = UDim2.new(0.84, 0, 0, 30)
PartBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
PartBtn.Text = "🎯 TARGET: HEAD"
PartBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
PartBtn.TextSize = 12
PartBtn.Font = Enum.Font.SourceSansBold

PartCorner.CornerRadius = UDim.new(0, 6)
PartCorner.Parent = PartBtn

ToggleBtn.MouseButton1Click:Connect(function()
    isHitboxEnabled = not isHitboxEnabled
    if isHitboxEnabled then
        ToggleBtn.Text = "✅ STATUS: ON"
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 100)
    else
        ToggleBtn.Text = "❌ STATUS: OFF"
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
    end
end)

SizeBtn.MouseButton1Click:Connect(function()
    currentSizeIndex = (currentSizeIndex % #SIZE_OPTIONS) + 1
    hitboxSize = SIZE_OPTIONS[currentSizeIndex]
    SizeBtn.Text = "📏 SIZE: " .. hitboxSize .. " STUDS"
end)

PartBtn.MouseButton1Click:Connect(function()
    if targetPartName == "Head" then
        targetPartName = "HumanoidRootPart"
        PartBtn.Text = "🎯 TARGET: BODY"
        PartBtn.BackgroundColor3 = Color3.fromRGB(200, 120, 0)
    else
        targetPartName = "Head"
        PartBtn.Text = "🎯 TARGET: HEAD"
        PartBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
    end
end)

--------------------------------------------------------------------------------
-- ลูปสแกนทั้งหมดในโฟลเดอร์ Enemies (รองรับโฟลเดอร์ย่อยและโมเดลทุกรูปแบบ)
--------------------------------------------------------------------------------
local lastUpdate = 0
RunService.Heartbeat:Connect(function()
    if not isHitboxEnabled then return end

    local now = tick()
    if now - lastUpdate < 0.2 then return end
    lastUpdate = now

    local enemiesFolder = Workspace:FindFirstChild("Enemies")
    if enemiesFolder then
        -- ใช้ GetDescendants เพื่อค้นหาโมเดลซอมบี้แม้จะอยู่ในโฟลเดอร์ย่อย
        for _, obj in ipairs(enemiesFolder:GetDescendants()) do
            if obj:IsA("Model") then
                expandZombieHitbox(obj)
            end
        end
    end
end)
