local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

--------------------------------------------------------------------------------
-- ตั้งค่าระบบ (CONFIG)
--------------------------------------------------------------------------------
local isHitboxEnabled = true
local hitboxSize = 15                     -- ขนาดเริ่มต้น (Studs)
local hitboxTransparency = 0.75           -- ความโปร่งใส (0 = ทึบ, 1 = ล่องหน)
local targetPartName = "Head"             -- ค่าเริ่มต้น: "Head" (เน้นยิงหัว) หรือ "HumanoidRootPart" (ลำตัว)

local SIZE_OPTIONS = {8, 12, 15, 20, 30}
local currentSizeIndex = 3

local originalProperties = {}             -- เก็บค่าดั้งเดิมของซอมบี้แต่ละตัว

--------------------------------------------------------------------------------
-- ฟังก์ชันขยายและคืนค่า Hitbox สำหรับซอมบี้
--------------------------------------------------------------------------------
local function applyHitbox(zombie)
    if not zombie or not zombie:IsA("Model") then return end

    local hum = zombie:FindFirstChildOfClass("Humanoid")
    -- ค้นหาส่วนเป้าหมาย (Head หรือ HumanoidRootPart)
    local part = zombie:FindFirstChild(targetPartName) or zombie:FindFirstChild("HumanoidRootPart")

    if hum and part and part:IsA("BasePart") then
        -- หากซอมบี้ตายแล้ว ให้คืนค่าเดิมทันทีเพื่อไม่ให้กล่องแดงบังซอมบี้ตัวอื่น
        if hum.Health <= 0 then
            if originalProperties[part] then
                part.Size = originalProperties[part].Size
                part.Transparency = originalProperties[part].Transparency
                part.CanCollide = originalProperties[part].CanCollide
                part.Material = originalProperties[part].Material
                part.Color = originalProperties[part].Color
                originalProperties[part] = nil
            end
            return
        end

        -- บันทึกค่าดั้งเดิมไว้ครั้งแรกที่เจอ
        if not originalProperties[part] then
            originalProperties[part] = {
                Size = part.Size,
                Transparency = part.Transparency,
                CanCollide = part.CanCollide,
                Material = part.Material,
                Color = part.Color
            }
        end

        if isHitboxEnabled then
            part.Size = Vector3.new(hitboxSize, hitboxSize, hitboxSize)
            part.Transparency = hitboxTransparency
            part.CanCollide = false
            part.Massless = true
            part.Material = Enum.Material.Neon
            part.Color = (targetPartName == "Head") and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(255, 170, 0)
        else
            -- คืนค่าเดิมเมื่อกดปิดระบบ
            local orig = originalProperties[part]
            if orig then
                part.Size = orig.Size
                part.Transparency = orig.Transparency
                part.CanCollide = orig.CanCollide
                part.Material = orig.Material
                part.Color = orig.Color
            end
        end
    end
end

-- ฟังก์ชันคืนค่าทุกชิ้นส่วนเมื่อมีการเปลี่ยนเป้าหมายระหว่าง Head <-> Body
local function resetAllSavedParts()
    for part, orig in pairs(originalProperties) do
        if part and part.Parent then
            part.Size = orig.Size
            part.Transparency = orig.Transparency
            part.CanCollide = orig.CanCollide
            part.Material = orig.Material
            part.Color = orig.Color
        end
    end
    originalProperties = {}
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
    resetAllSavedParts() -- คืนค่าชิ้นส่วนเดิมก่อนสลับเป้าหมาย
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
-- ระบบตรวจจับซอมบี้เกิดใหม่ในโฟลเดอร์ Enemies ทันที (Respawn Listener)
--------------------------------------------------------------------------------
local function bindEnemiesFolder(enemiesFolder)
    if not enemiesFolder then return end

    -- ขยายซอมบี้ที่มีอยู่แล้วในโฟลเดอร์
    for _, zombie in ipairs(enemiesFolder:GetChildren()) do
        applyHitbox(zombie)
    end

    -- ดักจับซอมบี้ตัวใหม่ที่เพิ่ง Respawn เข้ามาทันที
    enemiesFolder.ChildAdded:Connect(function(newZombie)
        task.wait(0.1) -- รอให้ชิ้นส่วน (Head/HumanoidRootPart) โหลดครบเล็กน้อย
        applyHitbox(newZombie)
    end)
end

local existingEnemies = Workspace:FindFirstChild("Enemies")
if existingEnemies then
    bindEnemiesFolder(existingEnemies)
else
    -- กรณีโฟลเดอร์ Enemies ถูกสร้างขึ้นทีหลังตอนเริ่มรอบ
    Workspace.ChildAdded:Connect(function(child)
        if child.Name == "Enemies" then
            bindEnemiesFolder(child)
        end
    end)
end

--------------------------------------------------------------------------------
-- ลูปตรวจสอบความต่อเนื่องและล้างค่าเมื่อซอมบี้ตาย
--------------------------------------------------------------------------------
local lastUpdate = 0
RunService.Heartbeat:Connect(function()
    local now = tick()
    if now - lastUpdate < 0.25 then return end
    lastUpdate = now

    local enemiesFolder = Workspace:FindFirstChild("Enemies")
    if enemiesFolder then
        for _, zombie in ipairs(enemiesFolder:GetChildren()) do
            applyHitbox(zombie)
        end
    end

    -- ล้างข้อมูลของชิ้นส่วนที่ถูกลบออกจากเกมไปแล้วเพื่อประหยัด RAM
    for part, _ in pairs(originalProperties) do
        if not part or not part.Parent then
            originalProperties[part] = nil
        end
    end
end)
