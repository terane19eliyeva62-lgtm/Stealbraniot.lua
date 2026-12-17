--==================================================================
-- NOCLIP + FLY FIX PATCH
--==================================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LP = Players.LocalPlayer

-- Noclip: qapıların içindən keçir
local noclipOn = true
local noclipConn = RunService.Stepped:Connect(function()
    if noclipOn and LP.Character then
        for _, part in ipairs(LP.Character:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end
end)

-- Fly fix: PlatformStand + BodyVelocity stabil
local flyOn = false
local flySpeed = 60
local flyBV = nil
local flyConn = nil
local flyGyro = nil

local function startFly()
    local char = LP.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end

    hum.PlatformStand = true

    flyBV = hrp:FindFirstChild("FixFlyBV") or Instance.new("BodyVelocity")
    flyBV.Name = "FixFlyBV"
    flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    flyBV.Velocity = Vector3.zero
    flyBV.Parent = hrp

    flyGyro = hrp:FindFirstChild("FixFlyGyro") or Instance.new("BodyGyro")
    flyGyro.Name = "FixFlyGyro"
    flyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
    flyGyro.P = 1e4
    flyGyro.Parent = hrp

    local cam = workspace.CurrentCamera
    if flyConn then flyConn:Disconnect() end

    flyConn = RunService.RenderStepped:Connect(function()
        if not flyOn or not hrp or not hrp.Parent then return end

        local dir = Vector3.zero
        -- Klaviatura
        local f = (UserInputService:IsKeyDown(Enum.KeyCode.W) and 1 or 0) - (UserInputService:IsKeyDown(Enum.KeyCode.S) and 1 or 0)
        local r = (UserInputService:IsKeyDown(Enum.KeyCode.D) and 1 or 0) - (UserInputService:IsKeyDown(Enum.KeyCode.A) and 1 or 0)
        local u = (UserInputService:IsKeyDown(Enum.KeyCode.Space) and 1 or 0) - (UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) and 1 or 0)

        local camCF = cam.CFrame
        dir = dir + camCF.LookVector * f + camCF.RightVector * r + Vector3.new(0, u, 0)

        if dir.Magnitude > 0 then
            dir = dir.Unit * flySpeed
        end

        flyBV.Velocity = dir
        flyGyro.CFrame = CFrame.new(hrp.Position, hrp.Position + camCF.LookVector)
    end)
end

local function stopFly()
    flyOn = false
    if flyConn then flyConn:Disconnect(); flyConn = nil end
    if flyBV then flyBV:Destroy(); flyBV = nil end
    if flyGyro then flyGyro:Destroy(); flyGyro = nil end
    local char = LP.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.PlatformStand = false end
    end
end

-- Toggle düyməsi (K)
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.F then
        flyOn = not flyOn
        if flyOn then startFly() else stopFly() end
    end
end)

-- Respawn zamanı fly davam etsin
LP.CharacterAdded:Connect(function()
    task.wait(0.5)
    if flyOn then startFly() end
end)

-- Fly sürəti
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.Equals then flySpeed = math.min(200, flySpeed + 10)
    elseif input.KeyCode == Enum.KeyCode.Minus then flySpeed = math.max(20, flySpeed - 10) end
end)

-- Noclip toggle (N)
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.N then
        noclipOn = not noclipOn
    end
end)
