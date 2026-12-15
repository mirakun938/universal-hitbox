local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

--------------------------------------------------------------------------------
-- ตั้งค่าระบบ (CONFIG)
--------------------------------------------------------------------------------
local isAimlockEnabled = true
local targetPartName = "Head"             -- "Head" (ยิงหัว) หรือ "HumanoidRootPart" (ยิงตัว)
local fovRadius = 250                     -- รัศมีวงกลมตรวจจับเป้าหมายรอบเป้าเล็ง (พิกเซล)
local showFovCircle = true                -- แสดงวงกลมขอบเขตการล็อกเป้า

local SMOOTH_OPTIONS = {
    {Name = "⚡ SNAP (ล็อกทันที)", Value = 1.0},
    {Name = "🎯 FAST (ล็อกไว)", Value = 0.45},
    {Name = "🌊 SMOOTH (ล็อกเนียน)", Value = 0.2}
}
local currentSmoothIndex = 2
local aimSmoothness = SMOOTH_OPTIONS[currentSmoothIndex].Value

--------------------------------------------------------------------------------
-- สร้างวงกลม FOV (Drawing API)
--------------------------------------------------------------------------------
local fovCircle = nil
pcall(function()
    if Drawing then
        fovCircle = Drawing.new("Circle")
        fovCircle.Thickness = 1.5
        fovCircle.NumSides = 64
        fovCircle.Radius = fovRadius
        fovCircle.Filled = false
        fovCircle.Color = Color3.fromRGB(0, 255, 150)
        fovCircle.Transparency = 0.7
        fovCircle.Visible = showFovCircle and isAimlockEnabled
    end
end)

--------------------------------------------------------------------------------
-- ฟังก์ชันค้นหาซอมบี้ในโฟลเดอร์ Enemies ที่ใกล้เป้าเล็งที่สุด
--------------------------------------------------------------------------------
local function getClosestZombieTarget()
    local enemiesFolder = Workspace:FindFirstChild("Enemies")
    if not enemiesFolder then return nil end

    local currentCam = Workspace.CurrentCamera or Camera
    if not currentCam then return nil end

    local screenCenter = Vector2.new(currentCam.ViewportSize.X / 2, currentCam.ViewportSize.Y / 2)
    local closestPart = nil
    local shortestDistance = fovRadius

    for _, obj in ipairs(enemiesFolder:GetDescendants()) do
        if obj:IsA("Model") then
            local hum = obj:FindFirstChildOfClass("Humanoid")
            local targetPart = obj:FindFirstChild(targetPartName)
                or obj:FindFirstChild("Head")
                or obj:FindFirstChild("HumanoidRootPart")

            -- ตรวจสอบว่าซอมบี้ยังมีชีวิตอยู่ (ถ้าไม่มี Humanoid ให้ข้ามการเช็กเลือด)
            local isAlive = (not hum) or (hum.Health > 0)

            if isAlive and targetPart and targetPart:IsA("BasePart") then
                local screenPos, onScreen = currentCam:WorldToViewportPoint(targetPart.Position)
                if onScreen then
                    local distFromCenter = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
                    if distFromCenter < shortestDistance then
                        shortestDistance = distFromCenter
                        closestPart = targetPart
                    end
                end
            end
        end
    end

    return closestPart
end

--------------------------------------------------------------------------------
-- จัดการ UI
--------------------------------------------------------------------------------
pcall(function()
    local oldGui = (gethui and gethui():FindFirstChild("EnemiesAimlockGui")) or CoreGui:FindFirstChild("EnemiesAimlockGui")
    if oldGui then oldGui:Destroy() end
end)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "EnemiesAimlockGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = (gethui and gethui()) or CoreGui or LocalPlayer:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
local MainCorner = Instance.new("UICorner")
local TitleLabel = Instance.new("TextLabel")
local ToggleBtn = Instance.new("TextButton")
local ToggleCorner = Instance.new("UICorner")
local PartBtn = Instance.new("TextButton")
local PartCorner = Instance.new("UICorner")
local SmoothBtn = Instance.new("TextButton")
local SmoothCorner = Instance.new("UICorner")

MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.Position = UDim2.new(0.05, 0, 0.35, 0)
MainFrame.Size = UDim2.new(0, 200, 0, 155)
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
TitleLabel.Text = "🎯 ZOMBIE AIMLOCK"
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.TextSize = 13
TitleLabel.Font = Enum.Font.SourceSansBold

ToggleBtn.Name = "ToggleBtn"
ToggleBtn.Parent = MainFrame
ToggleBtn.Position = UDim2.new(0.08, 0, 0.21, 0)
ToggleBtn.Size = UDim2.new(0.84, 0, 0, 30)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 100)
ToggleBtn.Text = "✅ AIMLOCK: ON"
ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleBtn.TextSize = 12
ToggleBtn.Font = Enum.Font.SourceSansBold

ToggleCorner.CornerRadius = UDim.new(0, 6)
ToggleCorner.Parent = ToggleBtn

PartBtn.Name = "PartBtn"
PartBtn.Parent = MainFrame
PartBtn.Position = UDim2.new(0.08, 0, 0.45, 0)
PartBtn.Size = UDim2.new(0.84, 0, 0, 30)
PartBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
PartBtn.Text = "🎯 TARGET: HEAD"
PartBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
PartBtn.TextSize = 12
PartBtn.Font = Enum.Font.SourceSansBold

PartCorner.CornerRadius = UDim.new(0, 6)
PartCorner.Parent = PartBtn

SmoothBtn.Name = "SmoothBtn"
SmoothBtn.Parent = MainFrame
SmoothBtn.Position = UDim2.new(0.08, 0, 0.69, 0)
SmoothBtn.Size = UDim2.new(0.84, 0, 0, 30)
SmoothBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
SmoothBtn.Text = SMOOTH_OPTIONS[currentSmoothIndex].Name
SmoothBtn.TextColor3 = Color3.fromRGB(100, 220, 255)
SmoothBtn.TextSize = 11
SmoothBtn.Font = Enum.Font.SourceSansBold

SmoothCorner.CornerRadius = UDim.new(0, 6)
SmoothCorner.Parent = SmoothBtn

ToggleBtn.MouseButton1Click:Connect(function()
    isAimlockEnabled = not isAimlockEnabled
    if isAimlockEnabled then
        ToggleBtn.Text = "✅ AIMLOCK: ON"
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 100)
    else
        ToggleBtn.Text = "❌ AIMLOCK: OFF"
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
    end
    if fovCircle then
        fovCircle.Visible = showFovCircle and isAimlockEnabled
    end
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

SmoothBtn.MouseButton1Click:Connect(function()
    currentSmoothIndex = (currentSmoothIndex % #SMOOTH_OPTIONS) + 1
    aimSmoothness = SMOOTH_OPTIONS[currentSmoothIndex].Value
    SmoothBtn.Text = SMOOTH_OPTIONS[currentSmoothIndex].Name
end)

--------------------------------------------------------------------------------
-- ลูปควบคุมกล้องล็อกเป้า (RenderStepped เพื่อความลื่นไหลตามเฟรมเรต)
--------------------------------------------------------------------------------
RunService.RenderStepped:Connect(function()
    local currentCam = Workspace.CurrentCamera or Camera
    if not currentCam then return end

    -- อัปเดตตำแหน่งวงกลม FOV ให้อยู่กึ่งกลางหน้าจอเสมอ
    if fovCircle then
        fovCircle.Position = Vector2.new(currentCam.ViewportSize.X / 2, currentCam.ViewportSize.Y / 2)
    end

    if not isAimlockEnabled then return end

    local targetPart = getClosestZombieTarget()
    if targetPart then
        local targetCFrame = CFrame.lookAt(currentCam.CFrame.Position, targetPart.Position)
        if aimSmoothness >= 1.0 then
            currentCam.CFrame = targetCFrame
        else
            currentCam.CFrame = currentCam.CFrame:Lerp(targetCFrame, aimSmoothness)
        end
    end
end)
