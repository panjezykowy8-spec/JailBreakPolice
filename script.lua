-- ==========================================
-- SCRIPT 7: FLY SYSTEM (Twoje ustawienia)
-- ==========================================
local SPEED = 90 -- Twoja prędkość z obrazka
local TOGGLE_KEY = Enum.KeyCode.T -- Twój klawisz T

local lp = game:GetService("Players").LocalPlayer
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local flying = false
local bv = nil
local bg = nil

local function toggleFly()
    if not lp.Character or not lp.Character:FindFirstChild("HumanoidRootPart") then return end
    local root = lp.Character.HumanoidRootPart
    flying = not flying
    if flying then
        bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(1e8, 1e8, 1e8)
        bv.Velocity = Vector3.new(0, 0, 0)
        bv.Parent = root
        bg = Instance.new("BodyGyro")
        bg.MaxTorque = Vector3.new(1e8, 1e8, 1e8)
        bg.P = 10000
        bg.CFrame = root.CFrame
        bg.Parent = root
        lp.Character.Humanoid.PlatformStand = true
    else
        if bv then bv:Destroy() end
        if bg then bg:Destroy() end
        lp.Character.Humanoid.PlatformStand = false
    end
end

UIS.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == TOGGLE_KEY then toggleFly() end
end)

RunService.RenderStepped:Connect(function()
    if flying and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") and bv and bg then
        local cam = workspace.CurrentCamera
        local dir = Vector3.new(0, 0, 0)
        if UIS:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then dir = dir - Vector3.new(0, 1, 0) end
        bg.CFrame = cam.CFrame
        if dir.Magnitude > 0 then
            bv.Velocity = dir.Unit * SPEED
        else
            bv.Velocity = Vector3.new(0, 0, 0)
        end
    end
end)

-- ==========================================
-- SCRIPT 6: WALKSPEED (Twoje ustawienia)
-- ==========================================
local WalkSpeedValue = 32 -- Twoja wartość

local function HookSpeed(character)
    local humanoid = character:WaitForChild("Humanoid")
    humanoid.WalkSpeed = WalkSpeedValue
    humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
        if humanoid.WalkSpeed ~= WalkSpeedValue then
            humanoid.WalkSpeed = WalkSpeedValue
        end
    end)
end

if lp.Character then HookSpeed(lp.Character) end
lp.CharacterAdded:Connect(HookSpeed)

-- ==========================================
-- SCRIPT 4: VEHICLE BOOST (Twoja logika Heli/Bike)
-- ==========================================
local gs = game.GetService
local dir_boost = 0
gs(game,"RunService").Heartbeat:connect(function()
    for i,v in next,workspace.Vehicles:children() do
        if v.Name ~= "Heli" then -- Twoja logika z wykluczeniem Heli
            if v:FindFirstChild("Engine") then
                local bf,cf = v.Engine:FindFirstChild("NewForce"),v:GetPrimaryPartCFrame().lookVector
                if not bf then
                    bf = v.Engine:FindFirstChild("BodyForce") or v.Engine:FindFirstChild("VectorForce")
                    if bf then
