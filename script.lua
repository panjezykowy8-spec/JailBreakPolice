-- USTAWIENIA (Podrasowane pod Twoje screeny)
local FLY_SPEED = 90  -- Prędkość z Twojego Script 7
local WALK_SPEED = 32 -- Prędkość z Twojego Script 6
local FLY_KEY = Enum.KeyCode.C -- Zmienione na C zgodnie z prośbą
local TIRE_RADIUS = 300

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local lp = Players.LocalPlayer

local flying = false
local bv, bg

-- FUNKCJA CZYSZCZĄCA (Zapobiega lagom)
local function clearPhysics()
    if bv then bv:Destroy(); bv = nil end
    if bg then bg:Destroy(); bg = nil end
    if lp.Character and lp.Character:FindFirstChildOfClass("Humanoid") then
        lp.Character.Humanoid.PlatformStand = false
    end
end

-- PRZEŁĄCZNIK LATANIA (Klawisz C)
UIS.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == FLY_KEY then
        flying = not flying
        if flying then
            local root = lp.Character:WaitForChild("HumanoidRootPart")
            clearPhysics()
            bv = Instance.new("BodyVelocity", root)
            bv.MaxForce = Vector3.new(1e8, 1e8, 1e8)
            bg = Instance.new("BodyGyro", root)
            bg.MaxTorque = Vector3.new(1e8, 1e8, 1e8)
            lp.Character.Humanoid.PlatformStand = true
        else
            clearPhysics()
        end
    end
end)

-- GŁÓWNA PĘTLA (Wszystko w jednym, żeby nie lagowało)
RunService.Heartbeat:Connect(function()
    if not lp.Character or not lp.Character:FindFirstChild("HumanoidRootPart") then return end
    local root = lp.Character.HumanoidRootPart
    local hum = lp.Character:FindFirstChildOfClass("Humanoid")

    -- 1. Obsługa chodzenia (WalkSpeed z Twojego screena)
    if hum and not flying then
        hum.WalkSpeed = WALK_SPEED
    end

    -- 2. Obsługa Latania (Zoptymalizowane sterowanie)
    if flying and bv and bg then
        local cam = workspace.CurrentCamera
        local moveDir = Vector3.new(0,0,0)
        
        if UIS:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then moveDir = moveDir + Vector3.new(0, 1, 0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then moveDir = moveDir - Vector3.new(0, 1, 0) end
        
        bg.CFrame = cam.CFrame
        bv.Velocity = moveDir * FLY_SPEED
    end

    -- 3. Automatyczne przebijanie opon (Tire Popper)
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= lp and p.Team ~= lp.Team and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local dist = (root.Position - p.Character.HumanoidRootPart.Position).Magnitude
            if dist < TIRE_RADIUS then
                local targetHum = p.Character:FindFirstChildOfClass("Humanoid")
                if targetHum and targetHum.SeatPart and targetHum.SeatPart.Parent then
                    local veh = targetHum.SeatPart.Parent
                    if veh:FindFirstChild("Wheels") then
                        for _, w in pairs(veh.Wheels:GetChildren()) do
                            if w:FindFirstChild("Tire") then
                                game:GetService("ReplicatedStorage").Events.BulletImpact:FireServer({[1] = w.Tire, [2] = w.Tire.Position})
                            end
                        end
                    end
                end
            end
        end
    end
end)

print("POLICE ALL-IN-ONE LOADED. FLY: C | SPEED: 32")
