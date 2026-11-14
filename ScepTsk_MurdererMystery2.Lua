local function LoadServaHub()
    local RunService = game:GetService("RunService")
    local Players = game:GetService("Players")
    local LP = Players.LocalPlayer
    local WS = workspace
    local UIS = game:GetService("UserInputService")
    local VirtualUser = game:GetService("VirtualUser")
    local Stats = game:GetService("Stats")
    local RS = game:GetService("ReplicatedStorage")
    local Lighting = game:GetService("Lighting")
    local HttpService = game:GetService("HttpService")

    
    local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
    pcall(function() WindUI.Notify = function() end end)

    pcall(function()
        game.StarterGui:SetCore('SendNotification', {
            Title = 'Serva Hub',
            Text = 'Please wait a few seconds, the script is loading...',
            Icon = 'rbxassetid://136463464698564',
            Duration = 5,
        })
    end)

    local Window = WindUI:CreateWindow({
        Title = "Serva Hub", 
        Icon = "rbxassetid://125575526383459", 
        IconSize = 35,
        Author = '<font color="rgb(124, 145, 181)">Murder Mystery 2</font>',
        Background = "rbxassetid://107389565688225",
        Transparent = true, 
        User = { Enabled = true, Anonymous = false },
        Theme = "Dark"
    })

    pcall(function()
        WindUI:AddTheme({
            Name = "ServaHub",
            Accent = Color3.fromHex("#89CFF0"),
            Background = Color3.fromHex("#0B132B"),
            Outline = Color3.fromHex("#1C315E"),
            Text = Color3.fromHex("#F4F8FF"),
            Placeholder = Color3.fromHex("#7C91B5"),
            Button = Color3.fromHex("#2A4B8D"),
            Icon = Color3.fromHex("#B3D9FF"),
        })
        WindUI:SetTheme("ServaHub")
    end)

    pcall(function() Window:SetBackgroundImageTransparency(0.6) end)

    pcall(function()
        Window:EditOpenButton({
            Title = "Serva Hub", Icon = "rbxassetid://136463464698564", CornerRadius = UDim.new(0, 16), StrokeThickness = 2,
            Color = Color3.fromHex("#89CFF0"), Color = ColorSequence.new(Color3.fromHex("#89CFF0"), Color3.fromHex("#2A4B8D")),
            Enabled = true, Draggable = true,
        })
    end)

    local Hub = { conns = {}, unloaded = false }
    _G.CookiesHubKL = Hub

    local function bind(c) table.insert(Hub.conns, c) return c end
    local function getHum() local c = LP.Character return c and c:FindFirstChildOfClass("Humanoid") end
    local function getRoot() local c = LP.Character return c and c:FindFirstChild("HumanoidRootPart") end

    if not LP.Character then pcall(function() LP.CharacterAdded:Wait() end) end
    local h0 = getHum()
    local cam0 = WS.CurrentCamera or workspace:FindFirstChildOfClass("Camera")
    local Defaults = {
        WalkSpeed = h0 and h0.WalkSpeed or 16,
        JumpPower = h0 and h0.JumpPower or 50,
        JumpMode  = h0 and h0.UseJumpPower or true,
        HipHeight = h0 and h0.HipHeight or 2,
        FOV       = cam0 and cam0.FieldOfView or 70,
    }

    local Settings = {
        Fullbright = false,
        UITransparency = 0, AntiAFK = true, HidePlayers = false, FPSCap = 60, AntiLag = false,
        ScreenStretch = false,
    }

    local touched, appliers = {}, {}
    local TOUCH_KEYS = { WalkSpeed = true, JumpPower = true, HipHeight = true, FOV = true, FPSCap = true }

    local function setSetting(key, value)
        Settings[key] = value
        if TOUCH_KEYS[key] then touched[key] = true end
        local apply = appliers[key]
        if apply then pcall(apply, value) end
    end

    local PlayerState = {
        FlyEnabled = false,
        FlySpeed = 50,
        FlyBodyVelocity = nil,
        FlyBodyGyro = nil,
        InfiniteJumpEnabled = false,
        NoclipEnabled = false,
        SpinbotEnabled = false,
        SpinbotSpeed = 3,
        InvisibilityEnabled = false,
        AntiFlingEnabled = false,
        XrayEnabled = false,
        XrayStrength = 0.7,
        WallHopEnabled = false,
        WallHopMode = "Press",
        WallHopAngle = 90,
        WallHopCamFlick = false,
        GravityEnabled = false,
        GravityValue = 196,
        HipHeightEnabled = false,
        HipHeightValue = 2,
        NoclipCamEnabled = false,
        BombJumpEnabled = false,
        AntiCoinEnabled = false,
        AntiAimEnabled = false,
    }

    
    local noclipConn
    local originalCollisions = {} 

    local function toggleNoclip(state)
        PlayerState.NoclipEnabled = state
        local char = LP.Character
        if not char then return end

        if state then
            table.clear(originalCollisions)
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    originalCollisions[part] = part.CanCollide
                    part.CanCollide = false
                end
            end
            if noclipConn then noclipConn:Disconnect() end
            noclipConn = RunService.Stepped:Connect(function()
                if not PlayerState.NoclipEnabled then return end
                local c = LP.Character
                if c then
                    for _, part in pairs(c:GetDescendants()) do
                        if part:IsA("BasePart") then
                            if originalCollisions[part] == nil then
                                originalCollisions[part] = part.CanCollide 
                            end
                            if part.CanCollide then
                                part.CanCollide = false
                            end
                        end
                    end
                end
            end)
        else
            if noclipConn then
                noclipConn:Disconnect()
                noclipConn = nil
            end
            for part, canCollide in pairs(originalCollisions) do
                if part and part.Parent then
                    part.CanCollide = canCollide
                end
            end
            table.clear(originalCollisions)
        end
    end

    
    local antiFlingConns = {}
    local safeCFrame = nil

    local function toggleAntiFling(state)
        PlayerState.AntiFlingEnabled = state

        for _, c in ipairs(antiFlingConns) do c:Disconnect() end
        table.clear(antiFlingConns)
        safeCFrame = nil

        if not state then return end

        table.insert(antiFlingConns, RunService.Stepped:Connect(function()
            if not PlayerState.AntiFlingEnabled then return end
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LP and plr.Character then
                    for _, part in ipairs(plr.Character:GetDescendants()) do
                        if part:IsA("BasePart") and part.CanCollide then
                            part.CanCollide = false
                        end
                    end
                end
            end
        end))

        table.insert(antiFlingConns, RunService.Stepped:Connect(function()
            if not PlayerState.AntiFlingEnabled then return end
            local char = LP.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if not (hum and root) or hum.Health <= 0 then return end

            if PlayerState.FlyEnabled then
                safeCFrame = root.CFrame
                return
            end

            local vel = root.AssemblyLinearVelocity
            local horizontal = Vector3.new(vel.X, 0, vel.Z).Magnitude
            local vertical = math.abs(vel.Y)
            local angular = root.AssemblyAngularVelocity.Magnitude

            local hLimit = math.max(120, hum.WalkSpeed * 2 + 50)
            local flung = horizontal > hLimit or vertical > 500 or angular > 45

            if flung then
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero

                if safeCFrame then
                    root.CFrame = safeCFrame + Vector3.new(0, 2, 0)
                end

                pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
                hum.PlatformStand = false

                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BodyAngularVelocity") or part:IsA("BodyVelocity")
                        or part:IsA("BodyGyro") or part:IsA("BodyThrust")
                        or part:IsA("AngularVelocity") or part:IsA("LinearVelocity") then
                        if part.Name ~= "FlyBV" and part.Name ~= "FlyBG" then
                            part:Destroy()
                        end
                    end
                end
            elseif hum.FloorMaterial ~= Enum.Material.Air and horizontal < 60 and angular < 15 then
                safeCFrame = root.CFrame
            end
        end))
    end

    
    local invis = {
        active = false, pending = false,
        humanoid = nil, root = nil, parts = {},
        lastReal = nil, renderReal = nil, ghostPos = nil,
        groundedFlip = false, hbConn = nil,
        rayParams = nil, rayChar = nil,
    }

    local function invisRefreshChar()
        local char = LP.Character
        invis.parts = {}
        if not char then invis.humanoid, invis.root = nil, nil return end
        invis.humanoid = char:FindFirstChildOfClass("Humanoid")
        invis.root = char:FindFirstChild("HumanoidRootPart")
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") and p.Transparency == 0 then
                local near = p.Name == "Head" or (p.Parent and p.Parent:IsA("Accessory")) or false
                table.insert(invis.parts, { part = p, near = near })
            end
        end
    end

    local function invisSetLocalTransparency(on)
        for _, item in ipairs(invis.parts) do
            if item.part and item.part.Parent then
                item.part.LocalTransparencyModifier = on and 0.5 or 0
            end
        end
    end

    local function invisFirstPerson()
        local cam = WS.CurrentCamera
        if not cam then return false, nil end
        local camPos = cam.CFrame.Position
        if LP.CameraMode == Enum.CameraMode.LockFirstPerson then return true, camPos end
        local head = LP.Character and LP.Character:FindFirstChild("Head")
        return head ~= nil and (head.Position - camPos).Magnitude < 1.5, camPos
    end

    local function invisUnbind()
        pcall(function() RunService:UnbindFromRenderStep("ServaInvisRestore") end)
        pcall(function() RunService:UnbindFromRenderStep("ServaInvisGhost") end)
    end

    local function stopInvisibility()
        if not invis.active then return end
        invis.active, invis.pending = false, false
        if invis.hbConn then invis.hbConn:Disconnect() invis.hbConn = nil end
        invisUnbind()
        invisSetLocalTransparency(false)

        local root = invis.root
        if root and root.Parent then
            pcall(function() root.CFrame = invis.lastReal or root.CFrame end)
            pcall(function()
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
            end)
        end
    end

    local function startInvisibility()
        if invis.active then return end
        invisRefreshChar()
        if not invis.humanoid or not invis.root then return false end

        invis.active, invis.pending = true, false
        invisSetLocalTransparency(true)

        invis.hbConn = RunService.Heartbeat:Connect(function()
            if not invis.active then return end
            local hum, root = invis.humanoid, invis.root
            if not (hum and root and root.Parent) or root.Parent ~= LP.Character or hum.Health <= 0 then
                return
            end

            pcall(function()
                local moving = hum.MoveDirection.Magnitude > 0.01

                if not invis.rayParams then
                    invis.rayParams = RaycastParams.new()
                    invis.rayParams.FilterType = Enum.RaycastFilterType.Exclude
                end
                if invis.rayChar ~= LP.Character then
                    invis.rayChar = LP.Character
                    invis.rayParams.FilterDescendantsInstances = { LP.Character }
                end

                local grounded = WS:Raycast(root.Position, Vector3.new(0, -5, 0), invis.rayParams) ~= nil

                local real, offset = root.CFrame, -200000
                if grounded and not moving then
                    invis.groundedFlip = not invis.groundedFlip
                    if invis.groundedFlip then offset = -199999.5 end
                end

                invis.renderReal, invis.lastReal = real, real
                root.CFrame = real * CFrame.new(0, offset, 0)
                invis.ghostPos, invis.pending = root.Position, true
            end)
        end)

        pcall(function()
            RunService:BindToRenderStep("ServaInvisRestore", Enum.RenderPriority.Camera.Value - 1, function()
                local root = invis.root
                if invis.pending and root and root.Parent and invis.renderReal then
                    if not invis.ghostPos or (root.Position - invis.ghostPos).Magnitude < 2 then
                        pcall(function() root.CFrame = invis.renderReal end)
                    end
                    invis.pending = false
                end
            end)
        end)

        pcall(function()
            RunService:BindToRenderStep("ServaInvisGhost", Enum.RenderPriority.Camera.Value + 1, function()
                if not invis.active then return end
                local first, camPos = invisFirstPerson()
                for _, item in ipairs(invis.parts) do
                    local part = item.part
                    if part and part.Parent then
                        local alpha = 0.5
                        if first then
                            if item.near then
                                alpha = 1
                            else
                                local dist = camPos and (part.Position - camPos).Magnitude or 99
                                if dist < 1.2 then alpha = 1
                                elseif dist < 2.4 then alpha = math.max(0.5, 1 - (dist - 1.2) / 1.2) end
                            end
                        end
                        part.LocalTransparencyModifier = alpha
                    end
                end
            end)
        end)
        return true
    end

    local function toggleInvisibility(state)
        PlayerState.InvisibilityEnabled = state
        stopInvisibility()
        if state then
            if not startInvisibility() then
                PlayerState.InvisibilityEnabled = false
            end
        end
    end

    -- Infinite Jump
    local infJumpConn
    local function toggleInfJump(state)
        PlayerState.InfiniteJumpEnabled = state
        if state then
            if not infJumpConn then
                infJumpConn = UIS.JumpRequest:Connect(function()
                    if PlayerState.InfiniteJumpEnabled then
                        local hum = getHum()
                        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
                    end
                end)
            end
        else
            if infJumpConn then
                infJumpConn:Disconnect()
                infJumpConn = nil
            end
        end
    end

    -- Fly
    local flyConn
    local function stopFly()
        PlayerState.FlyEnabled = false
        if flyConn then flyConn:Disconnect() flyConn = nil end
        if PlayerState.FlyBodyVelocity then PlayerState.FlyBodyVelocity:Destroy() PlayerState.FlyBodyVelocity = nil end
        if PlayerState.FlyBodyGyro then PlayerState.FlyBodyGyro:Destroy() PlayerState.FlyBodyGyro = nil end
        local hum = getHum()
        if hum then hum.PlatformStand = false end
    end

    local function startFly()
        local char = LP.Character
        local root = getRoot()
        if not char or not root then return end
        local hum = getHum()
        if hum then hum.PlatformStand = true end

        local bv = Instance.new("BodyVelocity")
        bv.Name = "FlyBV"
        bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
        bv.Velocity = Vector3.zero
        bv.Parent = root
        PlayerState.FlyBodyVelocity = bv

        local bg = Instance.new("BodyGyro")
        bg.Name = "FlyBG"
        bg.P = 9000
        bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
        bg.CFrame = root.CFrame
        bg.Parent = root
        PlayerState.FlyBodyGyro = bg

        flyConn = RunService.RenderStepped:Connect(function()
            if not PlayerState.FlyEnabled or not char or not root or not root.Parent then
                stopFly()
                return
            end
            local cam = WS.CurrentCamera
            local moveVector = hum and hum.MoveDirection or Vector3.zero
            local look = cam.CFrame.LookVector
            
            local speed = PlayerState.FlySpeed
            local moveDir = Vector3.zero
            
            if moveVector.Magnitude > 0 then
                moveDir = (look * moveVector.Z + cam.CFrame.RightVector * moveVector.X).Unit * speed
            elseif UIS:IsKeyDown(Enum.KeyCode.W) then
                moveDir = look * speed
            elseif UIS:IsKeyDown(Enum.KeyCode.S) then
                moveDir = -look * speed
            elseif UIS:IsKeyDown(Enum.KeyCode.A) then
                moveDir = -cam.CFrame.RightVector * speed
            elseif UIS:IsKeyDown(Enum.KeyCode.D) then
                moveDir = cam.CFrame.RightVector * speed
            end
            
            if UIS:IsKeyDown(Enum.KeyCode.Space) then
                moveDir = moveDir + Vector3.new(0, speed, 0)
            end
            
            bv.Velocity = moveDir
            bg.CFrame = cam.CFrame
        end)
    end

    local function toggleFly(state)
        PlayerState.FlyEnabled = state
        if state then startFly() else stopFly() end
    end

    
    local spinConn
    local function toggleSpinbot(state)
        PlayerState.SpinbotEnabled = state
        if state then
            if not spinConn then
                spinConn = RunService.Heartbeat:Connect(function(dt)
                    local root = getRoot()
                    local hum = getHum()
                    if root and hum and PlayerState.SpinbotEnabled then
                        hum.AutoRotate = false
                        root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(PlayerState.SpinbotSpeed * 360 * dt), 0)
                    end
                end)
            end
        else
            if spinConn then spinConn:Disconnect() spinConn = nil end
            local hum = getHum()
            if hum then hum.AutoRotate = true end
        end
    end

    local xray = {
        original = {},
        queue = {},
        index = 1,
        lastRefresh = 0,
    }
    getgenv().__servaXrayOrig = xray.original

    local function xrayEligible(part)
        if not part:IsA("BasePart") or part:IsA("Terrain") or part.Transparency >= 1 then
            return false
        end
        local model = part:FindFirstAncestorWhichIsA("Model")
        while model do
            if Players:GetPlayerFromCharacter(model) then return false end
            model = model.Parent and model.Parent:FindFirstAncestorWhichIsA("Model") or nil
        end
        return true
    end

    local function xrayOpacity(value)
        return value + (1 - value) * PlayerState.XrayStrength
    end

    local function xrayRefresh()
        for part, transparency in pairs(xray.original) do
            if part.Parent then
                part.Transparency = xrayOpacity(transparency)
            else
                xray.original[part] = nil
            end
        end
    end

    local function xrayRestore()
        for part, transparency in pairs(xray.original) do
            if part.Parent then part.Transparency = transparency end
            xray.original[part] = nil
        end
        xray.queue, xray.index = {}, 1
    end

    local function xrayStart()
        local prev = getgenv().__servaXrayOrig
        if type(prev) == "table" and prev ~= xray.original then
            for part, transparency in pairs(prev) do
                pcall(function() if part.Parent then part.Transparency = transparency end end)
            end
        end
        xray.queue = WS:GetDescendants()
        xray.index = 1
    end

    local function toggleXray(state)
        PlayerState.XrayEnabled = state
        if state then
            xrayStart()
        else
            xrayRestore()
        end
    end
    getgenv().__servaToggleXray = toggleXray

    bind(RunService.Heartbeat:Connect(function()
        if xray.index > #xray.queue then return end
        if not PlayerState.XrayEnabled then
            xray.queue, xray.index = {}, 1
            return
        end

        local processed = 0
        while xray.index <= #xray.queue and processed < 180 do
            local part = xray.queue[xray.index]
            xray.index += 1
            processed += 1
            if part and part.Parent and xray.original[part] == nil and xrayEligible(part) then
                xray.original[part] = part.Transparency
                part.Transparency = xrayOpacity(part.Transparency)
            end
        end
        if xray.index > #xray.queue then
            xray.queue, xray.index = {}, 1
        end
    end))

    bind(WS.DescendantAdded:Connect(function(part)
        if PlayerState.XrayEnabled and part:IsA("BasePart") then
            table.insert(xray.queue, part)
        end
    end))

    local wallhop = {
        on = false, mode = "Press", angle = 90, camFlick = false,
        last = 0, press = 0, edgeAt = -1, edgeAir = false,
        used = -2, held = false, filterT = 0, back = nil, hops = 0,
    }
    getgenv().__servaWallHop = wallhop

    local whRays = RaycastParams.new()
    whRays.FilterType = Enum.RaycastFilterType.Exclude
    pcall(function() whRays.RespectCanCollide = true end)

    local whOverlaps = OverlapParams.new()
    whOverlaps.FilterType = Enum.RaycastFilterType.Exclude
    pcall(function() whOverlaps.RespectCanCollide = true end)
    pcall(function() whOverlaps.MaxParts = 1 end)

    local whDirections = {}
    for i = 0, 7 do
        local ang = i * math.pi / 4
        table.insert(whDirections, Vector3.new(math.sin(ang), 0, -math.cos(ang)))
    end

    local function whFilter(character)
        local now = os.clock()
        if wallhop.fchar == character and now - wallhop.filterT < 1 then return end
        wallhop.fchar, wallhop.filterT = character, now
        local ignored = { character }
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr.Character and plr.Character ~= character then
                table.insert(ignored, plr.Character)
            end
        end
        local platform = WS:FindFirstChild("PulseAirWalk")
        if platform then table.insert(ignored, platform) end
        whRays.FilterDescendantsInstances = ignored
        whOverlaps.FilterDescendantsInstances = ignored
    end

    local function whJumpPower(hum)
        if hum.UseJumpPower then return math.max(hum.JumpPower, 20) end
        return math.sqrt(2 * WS.Gravity * math.max(hum.JumpHeight, 2))
    end

    local function whFindWall(character, hum, root)
        whFilter(character)
        local look = root.CFrame.LookVector
        local horizontal = Vector3.new(look.X, 0, look.Z)
        local rot = CFrame.Angles(0, horizontal.Magnitude > 0.01 and math.atan2(-horizontal.X, -horizontal.Z) or 0, 0)
        local distance = root.Size.X / 2 + 0.85
        local height = hum.RigType == Enum.HumanoidRigType.R6
            and root.Size.Y / 2 + 2
            or hum.HipHeight + root.Size.Y / 2
        local pos, now = root.Position, os.clock()
        if not wallhop.terrAt or now - wallhop.terrAt > 15 then
            wallhop.terrAt = now
            local ok, cells = pcall(function() return WS.Terrain:CountCells() end)
            wallhop.noTerrain = ok and cells == 0
        end
        if wallhop.noTerrain then
            local vertical = math.max(height * 0.6, root.Size.Y * 0.5)
            local ok, nearby = pcall(function()
                return WS:GetPartBoundsInRadius(pos, math.sqrt(distance * distance + vertical * vertical) + 0.25, whOverlaps)
            end)
            if ok and type(nearby) == "table" and #nearby == 0 then return nil end
        end
        local nearest, nearestDir, nearestDist
        local function cast(dir)
            for _, y in ipairs({ -height * 0.6, 0, root.Size.Y * 0.5 }) do
                local hit = WS:Raycast(pos + Vector3.new(0, y, 0), dir * distance, whRays)
                if hit and math.abs(hit.Normal.Y) < 0.4 and (not nearestDist or hit.Distance < nearestDist) then
                    nearest, nearestDir, nearestDist = hit, dir, hit.Distance
                end
            end
        end
        local movement = hum.MoveDirection
        movement = Vector3.new(movement.X, 0, movement.Z)
        if movement.Magnitude > 0.1 then cast(movement.Unit) end
        for _, dir in ipairs(whDirections) do cast(rot:VectorToWorldSpace(dir)) end
        return nearest, nearestDir
    end

    local function whRotateCamera(angle, position)
        local cam = WS.CurrentCamera
        if cam then
            pcall(function()
                cam.CFrame = CFrame.new(position) * CFrame.Angles(0, angle, 0) * CFrame.new(-position) * cam.CFrame
            end)
        end
    end

    local whJumpConn, whSteppedConn

    local function startWallHop()
        if whJumpConn then whJumpConn:Disconnect() whJumpConn = nil end
        if whSteppedConn then whSteppedConn:Disconnect() whSteppedConn = nil end

        whJumpConn = UIS.JumpRequest:Connect(function()
            wallhop.press = os.clock()
        end)

        whSteppedConn = RunService.Stepped:Connect(function()
            local character = LP.Character
            local hum = character and character:FindFirstChildOfClass("Humanoid")
            local root = character and character:FindFirstChild("HumanoidRootPart")
            if not hum or not root or hum.Health <= 0 then return end

            local now, back = os.clock(), wallhop.back
            if back and now >= back.t then
                wallhop.back = nil
                if back.hrp == root and root.Parent then
                    pcall(function() root.CFrame = CFrame.new(root.Position) * back.rot end)
                end
                if back.cam then whRotateCamera(-back.cam, root.Position) end
                if back.ar then pcall(function() if back.ar.AutoRotate == false then back.ar.AutoRotate = true end end) end
            end

            local airborne = hum.FloorMaterial == Enum.Material.Air
            local pressed = hum.Jump or UIS:IsKeyDown(Enum.KeyCode.Space) or now - wallhop.press < 0.12
            if pressed and not wallhop.held then
                wallhop.edgeAt, wallhop.edgeAir = now, airborne
            end
            wallhop.held = pressed

            if not wallhop.on or wallhop.back or PlayerState.FlyEnabled or not airborne
                or now - wallhop.last < 0.25 then
                return
            end
            local current = hum:GetState()
            if current ~= Enum.HumanoidStateType.Freefall
                and current ~= Enum.HumanoidStateType.Jumping then
                return
            end

            local vertical, power = root.AssemblyLinearVelocity.Y, whJumpPower(hum)
            if wallhop.mode == "Hold" then
                if not pressed or vertical > power * 0.1 then return end
            else
                if not wallhop.edgeAir or wallhop.used == wallhop.edgeAt
                    or now - wallhop.edgeAt > 0.15 or vertical > power * 0.7 then
                    return
                end
            end

            local hit, dir = whFindWall(character, hum, root)
            if not hit then return end

            wallhop.last, wallhop.used = now, wallhop.edgeAt
            local normal = Vector3.new(hit.Normal.X, 0, hit.Normal.Z)
            normal = normal.Magnitude > 0.01 and normal.Unit or -dir
            local look = root.CFrame.LookVector
            look = Vector3.new(look.X, 0, look.Z)
            local sign = look.Magnitude > 0.01 and look:Cross(-normal).Y < 0 and -1 or 1
            local angle = math.rad(wallhop.angle) * sign
            local rot = root.CFrame - root.CFrame.Position
            local autoRotate = hum.AutoRotate and hum or nil
            if autoRotate then pcall(function() hum.AutoRotate = false end) end
            pcall(function()
                root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, angle, 0) * rot
            end)
            wallhop.back = {
                t = now + 0.05, rot = rot, hrp = root,
                cam = wallhop.camFlick and angle or nil, ar = autoRotate,
            }
            if wallhop.camFlick then whRotateCamera(angle, root.Position) end
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
            wallhop.hops = (wallhop.hops or 0) + 1
        end)
    end

    local function stopWallHop()
        wallhop.on = false
        if whJumpConn then whJumpConn:Disconnect() whJumpConn = nil end
        if whSteppedConn then whSteppedConn:Disconnect() whSteppedConn = nil end
        if wallhop.back and wallhop.back.ar then
            pcall(function() wallhop.back.ar.AutoRotate = true end)
        end
        wallhop.back = nil
        local hum = getHum()
        if hum then hum.AutoRotate = true end
    end

    local function toggleWallHop(state)
        PlayerState.WallHopEnabled = state
        wallhop.on = state
        if state then startWallHop() else stopWallHop() end
    end
    getgenv().__servaToggleWallHop = toggleWallHop

    local grav = { on = false, value = 196, applied = false, baseGravity = WS.Gravity }
    getgenv().__servaGravity = grav

    local function applyGravity()
        if grav.on then
            if math.abs(WS.Gravity - grav.value) > 0.01 then
                WS.Gravity = grav.value
            end
            grav.applied = true
            return
        end
        if grav.applied then
            grav.applied = false
            WS.Gravity = grav.baseGravity
        end
    end

    local function toggleGravity(state)
        grav.on = state
        PlayerState.GravityEnabled = state
        if state then
            grav.baseGravity = grav.baseGravity or WS.Gravity
            WS.Gravity = grav.value
            grav.applied = true
        else
            WS.Gravity = grav.baseGravity
            grav.applied = false
        end
    end
    getgenv().__servaToggleGravity = toggleGravity

    local hip = { on = false, value = 2, humanoid = nil, base = nil }
    getgenv().__servaHip = hip

    local function applyHipHeight()
        local character = LP.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid then return end
        if hip.on then
            if hip.humanoid ~= humanoid then
                hip.humanoid, hip.base = humanoid, humanoid.HipHeight
            end
            if math.abs(humanoid.HipHeight - hip.value) > 0.01 then
                humanoid.HipHeight = hip.value
            end
            return
        end
        if hip.humanoid and hip.humanoid == humanoid and hip.base then
            humanoid.HipHeight = hip.base
        end
        hip.humanoid, hip.base = nil, nil
    end

    local function toggleHipHeight(state)
        hip.on = state
        PlayerState.HipHeightEnabled = state
        applyHipHeight()
    end
    getgenv().__servaToggleHip = toggleHipHeight

    local noclipCamState = { on = false, hooked = false, mode = nil }
    local camPreviousMode = nil

    local function findPopper()
        local scripts = LP:FindFirstChild("PlayerScripts")
        local playerModule = scripts and scripts:FindFirstChild("PlayerModule")
        local cameraModule = playerModule and playerModule:FindFirstChild("CameraModule")
        local zoomController = cameraModule and cameraModule:FindFirstChild("ZoomController")
        local popper = zoomController and zoomController:FindFirstChild("Popper")
        if not popper then return nil end
        if type(getgc) == "function" then
            local source = popper:GetFullName()
            for _, callback in ipairs(getgc(false)) do
                if type(callback) ~= "function" or (type(islclosure) == "function" and not islclosure(callback)) then continue end
                local ok, path, arguments = pcall(debug.info, callback, "sa")
                if ok and type(path) == "string" and (path == source or path:sub(-#popper.Name - 1) == "." .. popper.Name) and arguments == 3 then
                    local name = debug.info(callback, "n")
                    if not name or name == "" or string.lower(name) == "popper" then return callback end
                end
            end
        end
        local ok, callback = pcall(require, popper)
        if ok and type(callback) == "function" then return callback end
        return nil
    end

    local function installNoclipCamHook()
        if noclipCamState.hooked then return true end
        if type(hookfunction) ~= "function" then return false end
        local popper = findPopper()
        if not popper then return false end
        local original
        local ok = pcall(function()
            original = hookfunction(popper, function(origin, distance, focus)
                if noclipCamState.on and noclipCamState.mode == "hook" and type(distance) == "number" then
                    return distance
                end
                return original(origin, distance, focus)
            end)
        end)
        if not ok or not original then return false end
        noclipCamState.hooked = true
        return true
    end

    local function setNoclipCamEnabled(enabled)
        noclipCamState.on = not not enabled
        if noclipCamState.on then
            if installNoclipCamHook() then
                noclipCamState.mode = "hook"
                return
            end
            noclipCamState.mode = "invisicam"
            pcall(function()
                if camPreviousMode == nil then camPreviousMode = LP.DevCameraOcclusionMode end
                LP.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Invisicam
            end)
            return
        end
        if noclipCamState.mode == "invisicam" and camPreviousMode ~= nil then
            pcall(function() LP.DevCameraOcclusionMode = camPreviousMode end)
            camPreviousMode = nil
        end
        noclipCamState.mode = nil
    end

    local function toggleNoclipCamera(state)
        PlayerState.NoclipCamEnabled = state
        setNoclipCamEnabled(state)
    end

   
    local bombJumpBusy = false
    local bombJumpKey = nil

    local function bombJumpFindBomb()
        local character = LP.Character
        local bomb = character and character:FindFirstChild("FakeBomb")
        if bomb then return bomb end
        local backpack = LP:FindFirstChild("Backpack")
        if not backpack then return nil end
        local toys = backpack:FindFirstChild("Toys")
        return toys and toys:FindFirstChild("FakeBomb") or backpack:FindFirstChild("FakeBomb")
    end

    local function bombJumpEquip()
        local character = LP.Character
        if not character or not character:FindFirstChildOfClass("Humanoid") then return nil end
        local bomb = character:FindFirstChild("FakeBomb") or bombJumpFindBomb()
        if not bomb then return nil end
        pcall(function() bomb.Parent = character end)
        task.wait(0.08)
        bomb = character:FindFirstChild("FakeBomb") or bomb
        pcall(function()
            local handle = bomb:FindFirstChild("Handle")
            local hand = character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
            if not handle or not hand or hand:FindFirstChild("RightGrip") then return end
            handle.Anchored = false
            local weld = Instance.new("Weld")
            weld.Name, weld.Part0, weld.Part1 = "RightGrip", hand, handle
            weld.C0 = hand.Name == "RightHand" and CFrame.new(0, -0.1, 0) or CFrame.new(0, -1, 0) * CFrame.Angles(-math.pi / 2, 0, 0)
            weld.C1, weld.Parent = bomb.Grip, hand
        end)
        return bomb.Parent == character and bomb or nil
    end

    local function bombJumpJump()
        local character = LP.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not humanoid or not root or humanoid.Health <= 0 then return end
        local power = humanoid.UseJumpPower == false
            and math.sqrt(2 * (workspace.Gravity or 196.2) * math.max(humanoid.JumpHeight or 7.2, 1))
            or math.max(humanoid.JumpPower or 50, 50)
        local velocity = root.AssemblyLinearVelocity
        root.AssemblyLinearVelocity = Vector3.new(velocity.X, power, velocity.Z)
        pcall(function() humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end)
    end

    local function bombJumpThrow(position)
        local bomb = bombJumpEquip()
        local remote = bomb and bomb:FindFirstChild("Remote")
        if not remote then return false end
        pcall(function() remote:FireServer(CFrame.new(position), 50) end)
        return true
    end

    local function bombJumpWatch(character)
        local function watchTool(tool)
            if tool.Name == "FakeBomb" and tool:IsA("Tool") then
                bind(tool.Activated:Connect(function()
                    if PlayerState.BombJumpEnabled then bombJumpJump() end
                end))
            end
        end
        for _, child in ipairs(character:GetChildren()) do watchTool(child) end
        bind(character.ChildAdded:Connect(watchTool))
    end

    local function bombJumpAuto()
        if bombJumpBusy then return end
        bombJumpBusy = true
        task.spawn(function()
            local character = LP.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            if root then
                bombJumpEquip()
                task.wait(0.1)
                bombJumpJump()
                task.wait(0.12)
                bombJumpThrow(root.Position - Vector3.new(0, 2.5, 0))
                task.wait(0.22)
                bombJumpJump()
            end
            bombJumpBusy = false
        end)
    end

    local function startBombJump()
        if LP.Character then bombJumpWatch(LP.Character) end
        bind(LP.CharacterAdded:Connect(function(character)
            task.wait(0.3)
            bombJumpWatch(character)
        end))
        local key = getgenv().__pulseBindFromName(bombJumpKey or "")
        if key then
            bind(UIS.InputBegan:Connect(function(input)
                if not getgenv().__pulseBindReady() or not getgenv().__pulseBindHit(input, key) then return end
                bombJumpAuto()
            end))
        end
    end

    local function toggleBombJump(state)
        PlayerState.BombJumpEnabled = state
    end

    
    local aaState = {
        on = false, mode = "Desync", dir = "Random",
        applied = false, real = nil,
        threat = nil, threatAt = 0,
        lockAt = 0,
    }
    -- общий источник ролей (Murderer / Sheriff / Hero видны даже когда оружие в Backpack)
    Hub.getRoles = (function()
        local cache, at, source = {}, 0, nil
        local function findSource()
            local function load(m)
                if not (m and m:IsA("ModuleScript")) then return nil end
                local ok, s = pcall(require, m)
                if ok and type(s) == "table" and type(s.GetLatestPlayerData) == "function" then return s end
            end
            local mods = RS:FindFirstChild("Modules")
            return load(mods and mods:FindFirstChild("CurrentRoundClient")) or load(RS:FindFirstChild("CurrentRoundClient"))
        end
        local function infer()
            local r = {}
            for _, plr in ipairs(Players:GetPlayers()) do
                local c = plr.Character
                local bp = plr:FindFirstChildOfClass("Backpack")
                local role
                if (c and c:FindFirstChild("Knife")) or (bp and bp:FindFirstChild("Knife")) then role = "Murderer"
                elseif (c and c:FindFirstChild("Gun")) or (bp and bp:FindFirstChild("Gun")) then role = "Sheriff" end
                if role then
                    local hum = c and c:FindFirstChildOfClass("Humanoid")
                    r[plr.Name] = { Role = role, Dead = hum and hum.Health <= 0 or false, Killed = false }
                end
            end
            return r
        end
        return function()
            if os.clock() - at < 0.2 then return cache end
            at = os.clock()
            source = source or findSource()
            if source then
                local ok, r = pcall(source.GetLatestPlayerData)
                if ok and type(r) == "table" then cache = r return r end
            end
            cache = infer()
            return cache
        end
    end)()

    local shootState = {
        wallbang = false, autoShoot = false,
        flingSheriff = false, timing = "Instant", part = "Head",
        lastShot = 0, lastFling = 0,
    }

    local function aaGetToolOwner(plr, toolName)
        local c = plr.Character
        return c and c:FindFirstChild(toolName)
    end

    local function aaFindRoles()
        local murderer, sheriff
        local roles = Hub.getRoles()
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LP then
                local r = roles[plr.Name]
                local role = r and r.Role and tostring(r.Role):lower()
                if role and r.Dead ~= true and r.Killed ~= true then
                    if role:find("murder") then murderer = plr end
                    if role == "sheriff" or role == "hero" then sheriff = plr end
                end
                if aaGetToolOwner(plr, "Knife") then murderer = plr end
                if aaGetToolOwner(plr, "Gun") then sheriff = plr end
            end
        end
        return murderer, sheriff
    end

    local function aaFindThreat(position)
        local _, sheriff = aaFindRoles()
        if sheriff and sheriff.Character then
            local root = sheriff.Character:FindFirstChild("HumanoidRootPart")
            if root then return root end
        end
        local nearest, dist = nil, math.huge
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LP and aaGetToolOwner(plr, "Gun") then
                local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
                if root then
                    local d = (root.Position - position).Magnitude
                    if d < dist then nearest, dist = root, d end
                end
            end
        end
        return nearest
    end

    local function aaRestoreFake()
        if not aaState.applied then return end
        local root = getRoot()
        if root and root.Parent and aaState.real then
            pcall(function() root.CFrame = aaState.real end)
        end
        aaState.applied = false
    end

    pcall(function() RunService:UnbindFromRenderStep("ServaFakePos") end)
    pcall(function()
        RunService:BindToRenderStep("ServaFakePos", Enum.RenderPriority.First.Value, aaRestoreFake)
    end)

    bind(RunService.Heartbeat:Connect(function()
        if not aaState.on then
            aaRestoreFake()
            return
        end
        local char, hum, root = LP.Character, getHum(), getRoot()
        if not (hum and root and root.Parent) or hum.Health <= 0 then
            aaRestoreFake()
            return
        end
        if PlayerState.FlyEnabled then aaRestoreFake() return end

        local now = os.clock()

        if aaState.mode == "Prediction" then
            aaRestoreFake()
            if now >= aaState.threatAt then
                aaState.threatAt = now + 0.25
                aaState.threat = aaFindThreat(root.Position)
            end
            if not aaState.threat or not aaState.threat.Parent then return end
            local delta = root.Position - aaState.threat.Position
            delta = Vector3.new(delta.X, 0, delta.Z)
            if delta.Magnitude < 0.5 then return end
            local dir = delta.Unit
            local side = Vector3.new(-dir.Z, 0, dir.X)
            local flip = (math.floor(now * 2) % 2 == 0) and 1 or -1
            if aaState.dir == "Sides" then
                hum:Move(side * flip, false)
            else
                hum:Move((dir + side * flip * 0.6).Unit, false)
            end
            return
        end

        if aaState.applied then return end
        aaState.real = root.CFrame
        local offset
        if aaState.dir == "Back" then
            offset = CFrame.new(0, 0, -14)
        elseif aaState.dir == "Sides" then
            offset = (math.floor(now * 4) % 2 == 0) and CFrame.new(12, 0, 0) or CFrame.new(-12, 0, 0)
        else
            local ang = math.random() * math.pi * 2
            offset = CFrame.new(math.sin(ang) * 12, 0, math.cos(ang) * 12)
        end
        pcall(function() root.CFrame = aaState.real * offset end)
        aaState.applied = true
    end))

    local function aaMuzzleCF(char, root)
        local hand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
        if hand and hand:IsA("BasePart") then return hand.CFrame end
        local att = root:FindFirstChild("GunRaycastAttachment") or root:FindFirstChild("GunRaycastAttachment", true)
        if att and att:IsA("Attachment") then return att.WorldCFrame end
        return CFrame.new(root.Position + Vector3.new(0, 0.5, 0))
    end

    local function aaFireShootAt(targetRoot)
        local char = LP.Character
        local gun = char and char:FindFirstChild("Gun")
        if not gun then return false end
        local remote = gun:FindFirstChild("Shoot") or gun:FindFirstChild("Shoot", true)
        if not remote or not remote:IsA("RemoteEvent") then return false end
        local root = getRoot()
        if not root then return false end
        local aimPart = targetRoot
        if shootState.part ~= "Body" and targetRoot.Parent then
            aimPart = targetRoot.Parent:FindFirstChild("Head") or targetRoot
        end
        local target = aimPart.Position + targetRoot.AssemblyLinearVelocity * 0.08
        local originCF
        if shootState.wallbang then
            originCF = CFrame.new(target + Vector3.new(0, 1.2, 0))
        else
            originCF = aaMuzzleCF(char, root)
        end
        local ok = pcall(function()
            remote:FireServer(originCF, CFrame.new(target))
        end)
        return ok
    end

    bind(RunService.Heartbeat:Connect(function()
        local char, hum, root = LP.Character, getHum(), getRoot()
        if not (hum and root and char) or hum.Health <= 0 then return end
        if not (shootState.autoShoot or shootState.flingSheriff) then return end

        local now = os.clock()
        local murderer, sheriff = aaFindRoles()

        if shootState.flingSheriff and sheriff and sheriff.Character then
            local sRoot = sheriff.Character:FindFirstChild("HumanoidRootPart")
            if sRoot and (sRoot.Position - root.Position).Magnitude < 40 and now - (shootState.lastFling or 0) > 0.12 then
                shootState.lastFling = now
                pcall(function()
                    root.CFrame = sRoot.CFrame * CFrame.new(math.random() * 2 - 1, 0.5, math.random() * 2 - 1)
                    root.AssemblyLinearVelocity = Vector3.new(math.random() * 120 - 60, 90, math.random() * 120 - 60)
                    root.AssemblyAngularVelocity = Vector3.new(60, 60, 60)
                end)
            end
        end

        if shootState.autoShoot and murderer and not aaGetToolOwner(LP, "Gun") then
            local g = LP:FindFirstChildOfClass("Backpack") and LP.Backpack:FindFirstChild("Gun")
            if g then pcall(function() hum:EquipTool(g) end) end
        end

        if shootState.autoShoot and murderer and murderer.Character
            and aaGetToolOwner(LP, "Gun") then
            local mRoot = murderer.Character:FindFirstChild("HumanoidRootPart")
            if mRoot then
                local dist = (mRoot.Position - root.Position).Magnitude
                if dist < 250 and now - (shootState.lastShot or 0) > 0.3 then
                    local clear = shootState.wallbang
                    if not clear then
                        local params = RaycastParams.new()
                        params.FilterType = Enum.RaycastFilterType.Exclude
                        params.FilterDescendantsInstances = { LP.Character, murderer.Character }
                        clear = WS:Raycast(root.Position, mRoot.Position - root.Position, params) == nil
                    end
                    if clear then
                        local allowed = true
                        if shootState.timing == "Accurate" then
                            local cam = WS.CurrentCamera
                            local look = cam and cam.CFrame.LookVector or root.CFrame.LookVector
                            local toTarget = (mRoot.Position - cam.CFrame.Position).Unit
                            if (look:Dot(toTarget)) > 0.965 then
                                aaState.lockAt = aaState.lockAt == 0 and now or aaState.lockAt
                                allowed = now - aaState.lockAt > 0.25
                            else
                                aaState.lockAt = 0
                                allowed = false
                            end
                        else
                            aaState.lockAt = 0
                        end
                        if allowed then
                            shootState.lastShot = now
                            aaFireShootAt(mRoot)
                        end
                    end
                end
            end
        end
    end))
    
    local murder = {
        killAura = false, auraRadius = 20,
        killAll = false, killGunPlayers = false,
        aimbot = false, targetMode = "Smart", maxDistance = 250, aimFOV = 360,
        autoThrow = false, minChance = 55, autoRange = 70,
        wallCheck = true, predict = true, lead = 100,
        sticky = true, targetMarker = true,
        tracers = false,
        lastKill = 0, lastThrow = 0,
        showFov = true, fovRgb = false, fovColor = Color3.fromRGB(255, 122, 26),
        target = nil, marker = nil,
    }
    murder.dbg = function(msg)
        if msg ~= murder.lastMsg then
            murder.lastMsg = msg
            print("[Serva Murderer] " .. msg)
        end
    end

    local function murGetKnife()
        local char = LP.Character
        return (char and char:FindFirstChild("Knife")) or (LP.Backpack and LP.Backpack:FindFirstChild("Knife"))
    end

    local function murAlive(plr)
        local c = plr.Character
        local hum = c and c:FindFirstChildOfClass("Humanoid")
        return c and hum and hum.Health > 0 and c:FindFirstChild("HumanoidRootPart")
    end

    local function murHasGun(plr)
        local c = plr.Character
        if c and c:FindFirstChild("Gun") then return true end
        local r = Hub.getRoles()[plr.Name]
        local role = r and r.Role and tostring(r.Role):lower()
        return role == "sheriff" or role == "hero"
    end

    -- нож лежит в Backpack, пока его не возьмёшь в руку -> берём сами, без нажатия на экран
    local function murEquipKnife()
        local char, hum = LP.Character, getHum()
        if not char or not hum or hum.Health <= 0 then return nil end
        local k = char:FindFirstChild("Knife")
        if k then return k end
        local bp = LP:FindFirstChildOfClass("Backpack")
        local stored = bp and bp:FindFirstChild("Knife")
        if stored then
            pcall(function() hum:EquipTool(stored) end)
            task.wait()
        end
        return char:FindFirstChild("Knife")
    end

    local function murTouchKill(victimChar)
        local knife = LP.Character and LP.Character:FindFirstChild("Knife")
        local handle = knife and (knife:FindFirstChild("Handle") or knife:FindFirstChildWhichIsA("BasePart"))
        if not handle or type(firetouchinterest) ~= "function" then return false end
        local touched = false
        for _, n in ipairs({ "HumanoidRootPart", "UpperTorso", "Torso", "LowerTorso", "Head" }) do
            local part = victimChar:FindFirstChild(n)
            if part then
                touched = true
                pcall(function()
                    firetouchinterest(handle, part, 0) firetouchinterest(handle, part, 1)
                    firetouchinterest(part, handle, 0) firetouchinterest(part, handle, 1)
                end)
            end
        end
        if touched then pcall(function() knife:Activate() end) end
        return touched
    end

    local function murKillTargets(radius, onlyGun)
        local root = getRoot()
        if not root or not murEquipKnife() then return 0 end
        local killed = 0
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LP and murAlive(plr) then
                if not onlyGun or murHasGun(plr) then
                    local vRoot = plr.Character:FindFirstChild("HumanoidRootPart")
                    if vRoot and (radius >= math.huge or (vRoot.Position - root.Position).Magnitude <= radius) then
                        if murTouchKill(plr.Character) then killed += 1 end
                    end
                end
            end
        end
        return killed
    end

    -- Kill Aura (радиус) / Kill All (все) / Kill Gun Players (только с пистолетом) работают независимо
    local murKillPass = function()
        local root = getRoot()
        if not root or not murEquipKnife() then return end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LP and murAlive(plr) then
                local vRoot = plr.Character:FindFirstChild("HumanoidRootPart")
                if vRoot then
                    local hit = murder.killAll
                        or (murder.killGunPlayers and murHasGun(plr))
                        or (murder.killAura and (vRoot.Position - root.Position).Magnitude <= murder.auraRadius)
                    if hit then murTouchKill(plr.Character) end
                end
            end
        end
    end

    bind(RunService.Heartbeat:Connect(function()
        if not (murder.killAura or murder.killAll or murder.killGunPlayers) then return end
        local now = os.clock()
        if now - murder.lastKill < 0.25 then return end
        if not murGetKnife() then return end
        murder.lastKill = now
        pcall(murKillPass)
    end))

    local MUR_KNIFE_SPEED = 96

    do
        local gui, frame, stroke
        local function ensureKnifeFov()
            if gui and gui.Parent then return end
            gui = Instance.new("ScreenGui")
            gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder = "ServaKnifeFov", true, false, 31
            frame = Instance.new("Frame")
            frame.AnchorPoint, frame.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
            frame.BackgroundTransparency, frame.BorderSizePixel = 1, 0
            local c = Instance.new("UICorner") c.CornerRadius = UDim.new(1, 0) c.Parent = frame
            stroke = Instance.new("UIStroke") stroke.Thickness = 1.8 stroke.Parent = frame
            frame.Parent = gui
            gui.Parent = LP:WaitForChild("PlayerGui")
            Hub.KnifeFovGui = gui
        end
        bind(RunService.RenderStepped:Connect(function()
            local cam = WS.CurrentCamera
            if murder.aimbot and murder.showFov and cam then
                ensureKnifeFov()
                local vp = cam.ViewportSize
                local half = math.clamp(murder.aimFOV, 1, 360) / 2
                local radius
                if half >= 80 then
                    radius = vp.Y * 0.75
                else
                    radius = math.min(math.tan(math.rad(half)) / math.tan(math.rad(cam.FieldOfView / 2)) * vp.Y / 2, vp.Y * 0.75)
                end
                frame.Size = UDim2.fromOffset(radius * 2, radius * 2)
                stroke.Color = murder.fovRgb and Color3.fromHSV((os.clock() * 0.25) % 1, 1, 1) or murder.fovColor
                gui.Enabled = true
            elseif gui then
                gui.Enabled = false
            end
        end))
    end

    local function murPickTarget(root)
        local best, bestScore = nil, math.huge
        local cam = WS.CurrentCamera
        local camPos = cam and cam.CFrame.Position
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LP and murAlive(plr) then
                local vRoot = plr.Character:FindFirstChild("HumanoidRootPart")
                if vRoot then
                    local dist = (vRoot.Position - root.Position).Magnitude
                    if dist <= murder.maxDistance then
                        local ang = 0
                        if camPos then
                            local d = vRoot.Position - camPos
                            if d.Magnitude > 0.01 then
                                ang = math.deg(math.acos(math.clamp(cam.CFrame.LookVector:Dot(d.Unit), -1, 1)))
                            end
                        end
                        if murder.aimFOV < 360 and ang > murder.aimFOV / 2 then continue end
                        local score = dist
                        local isSheriff = murHasGun(plr)
                        if murder.targetMode == "Sheriff First" and not isSheriff then score += 500 end
                        if murder.targetMode == "Crosshair" then score = ang * 10 + dist * 0.1 end
                        if isSheriff and murder.targetMode ~= "Nearest" then score *= 0.6 end
                        if score < bestScore then best, bestScore = plr, score end
                    end
                end
            end
        end
        return best
    end

    local function murWallClear(from, to, victimChar)
        local ignore = { LP.Character, victimChar }
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Character then table.insert(ignore, p.Character) end
        end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        pcall(function() params.RespectCanCollide = true end)
        local dir = to - from
        for _ = 1, 8 do
            params.FilterDescendantsInstances = ignore
            local hit = WS:Raycast(from, dir, params)
            if not hit then return true end
            local inst = hit.Instance
            -- прозрачные / несолидные / аксессуары стеной не считаем
            if inst.CanCollide == false or inst.Transparency >= 0.95 or inst:FindFirstAncestorWhichIsA("Accessory") then
                table.insert(ignore, inst)
            else
                return false
            end
        end
        return false
    end

    local function murSetMarker(targetChar)
        if not murder.targetMarker or not targetChar then
            if murder.marker then
                pcall(function() murder.marker:Destroy() end)
                murder.marker = nil
            end
            return
        end
        if murder.marker and murder.marker.Parent and murder.marker.Adornee == targetChar then return end
        if murder.marker then pcall(function() murder.marker:Destroy() end) murder.marker = nil end
        pcall(function()
            local hl = Instance.new("Highlight")
            hl.Name = "ServaMurderMarker"
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            hl.FillColor = Color3.fromRGB(255, 122, 26)
            hl.OutlineColor = Color3.fromRGB(255, 220, 120)
            hl.FillTransparency = 0.55
            hl.Adornee = targetChar
            hl.Parent = targetChar
            murder.marker = hl
        end)
    end

    local function murThrowTracer(origin, targetPos)
        if not murder.tracers then return end
        pcall(function()
            local dist = (targetPos - origin).Magnitude
            local part = Instance.new("Part")
            part.Anchored = true
            part.CanCollide = false
            part.CanQuery = false
            part.Material = Enum.Material.Neon
            part.Color = Color3.fromRGB(255, 122, 26)
            part.Size = Vector3.new(0.1, 0.1, dist)
            part.CFrame = CFrame.lookAt(origin, targetPos) * CFrame.new(0, 0, -dist / 2)
            part.Parent = WS
            game:GetService("Debris"):AddItem(part, 0.35)
        end)
    end

    -- настоящий remote ножа: Knife.Events.KnifeThrown (аргументы: CFrame руки, CFrame цели)
    local murK = {}
    function murK.remote(knife)
        local ev = knife:FindFirstChild("Events") or knife:WaitForChild("Events", 1)
        local r = ev and (ev:FindFirstChild("KnifeThrown") or ev:WaitForChild("KnifeThrown", 1))
        if r and r:IsA("RemoteEvent") then return r end
        r = knife:FindFirstChild("KnifeThrown", true) or knife:FindFirstChild("Throw", true) or knife:FindFirstChild("ThrowKnife", true)
        if r and r:IsA("RemoteEvent") then return r end
        return nil
    end
    function murK.handPos()
        local c = LP.Character
        local hand = c and (c:FindFirstChild("RightHand") or c:FindFirstChild("Right Arm"))
        if hand and hand:IsA("BasePart") then return hand.Position end
        local r = getRoot()
        return r and r.Position
    end
    -- бросок "через стену": точка вылета рядом с целью, луч стену не пересекает
    function murK.bypass(aim, vRoot)
        local mv = vRoot.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
        local unit = mv.Magnitude > 0.001 and mv.Unit or vRoot.CFrame.LookVector
        return aim + unit * 1.35 + Vector3.new(0, 0.8, 0)
    end

    local function murThrowAt(targetRoot)
        local knife = murEquipKnife()
        if not knife then return false end
        local remote = murK.remote(knife)
        if not remote then return false end
        local origin = murK.handPos()
        if not origin then return false end

        local dist = (targetRoot.Position - origin).Magnitude
        local flightTime = dist / MUR_KNIFE_SPEED
        local aimPos = targetRoot.Position
        if murder.predict then
            aimPos = aimPos + targetRoot.AssemblyLinearVelocity * flightTime * (murder.lead / 100)
        end

        if not murWallClear(origin, aimPos, targetRoot.Parent) then
            if murder.wallCheck then return false end
            origin = murK.bypass(aimPos, targetRoot)
        end

        local ok = pcall(function()
            remote:FireServer(CFrame.new(origin), CFrame.new(aimPos))
        end)
        if ok then murThrowTracer(origin, aimPos) end
        return ok
    end

    local function murThrowChance(dist, wallClear)
        
        local chance = 100 - dist * 0.28
        if not wallClear then chance -= 35 end
        return math.clamp(chance, 0, 100)
    end

    bind(RunService.Heartbeat:Connect(function()
        if not (murder.aimbot or murder.autoThrow) then
            if murder.marker then
                pcall(function() murder.marker:Destroy() end)
                murder.marker = nil
            end
            return
        end
        local char, hum, root = LP.Character, getHum(), getRoot()
        if not (char and hum and root) or hum.Health <= 0 then return end
        if not murGetKnife() then murder.dbg("no Knife in inventory (you are not the Murderer yet)") return end

        local now = os.clock()

        
        local targetPlr = murder.target
        if murder.sticky and targetPlr and murAlive(targetPlr) then
            local vRoot = targetPlr.Character:FindFirstChild("HumanoidRootPart")
            if not vRoot or (vRoot.Position - root.Position).Magnitude > murder.maxDistance * 1.5 then
                targetPlr = nil
            end
        else
            targetPlr = nil
        end
        if not targetPlr then
            targetPlr = murPickTarget(root)
        end
        murder.target = targetPlr
        if not targetPlr then murder.dbg("no target (distance / FOV / alive)") end

        if targetPlr and targetPlr.Character then
            murSetMarker(targetPlr.Character)
        else
            murSetMarker(nil)
        end

        if murder.autoThrow and targetPlr and targetPlr.Character and now - murder.lastThrow > 0.6 then
            local vRoot = targetPlr.Character:FindFirstChild("HumanoidRootPart")
            if vRoot then
                local dist = (vRoot.Position - root.Position).Magnitude
                if dist <= murder.autoRange then
                    local clear = murWallClear(root.Position, vRoot.Position, targetPlr.Character)
                    local chance = murThrowChance(dist, clear)
                    if chance >= murder.minChance then
                        murder.lastThrow = now
                        local ok, res = pcall(murThrowAt, vRoot)
                        murder.dbg(ok and (res and "knife thrown" or "throw skipped (wall check / knife remote)") or ("throw error: " .. tostring(res)))
                    else
                        murder.dbg("chance too low: " .. math.floor(chance) .. "% < " .. murder.minChance .. "%")
                    end
                end
            end
        end
    end))

    
    bind(RunService.Heartbeat:Connect(function()
        if grav.on then applyGravity() end
        if hip.on then applyHipHeight() end
    end))

    bind(LP.CharacterAdded:Connect(function(newChar)
        task.wait(1)
        
        table.clear(originalCollisions)
        if noclipConn then noclipConn:Disconnect() noclipConn = nil end
        safeCFrame = nil

        if PlayerState.NoclipEnabled then toggleNoclip(true) end
        if PlayerState.InvisibilityEnabled then toggleInvisibility(true) end
        if PlayerState.SpinbotEnabled then toggleSpinbot(true) end
        if PlayerState.FlyEnabled then startFly() end
        if PlayerState.AntiFlingEnabled then toggleAntiFling(true) end
        if PlayerState.HipHeightEnabled then applyHipHeight() end
        aaState.applied = false
        aaState.real = nil
        murder.target = nil
        if murder.marker then pcall(function() murder.marker:Destroy() end) murder.marker = nil end
    end))

    local hiddenParts = {}
    appliers.HidePlayers = function(on)
        if on then return end
        for part in pairs(hiddenParts) do
            if part.Parent then part.LocalTransparencyModifier = 0 end
        end
        hiddenParts = {}
    end

    task.spawn(function()
        while not Hub.unloaded do
            if Settings.HidePlayers then
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= LP and p.Character then
                        for _, d in ipairs(p.Character:GetDescendants()) do
                            if d:IsA("BasePart") or d:IsA("Decal") then
                                hiddenParts[d] = true
                                d.LocalTransparencyModifier = 1
                            end
                        end
                    end
                end
                task.wait(0.5)
            else
                task.wait(1)
            end
        end
    end)

    appliers.FPSCap = function(v)
        if setfpscap then pcall(setfpscap, v) end
        if setfflag then pcall(setfflag, "TaskSchedulerTargetFps", tostring(v)) end
    end

    local LAG_FX = { ParticleEmitter = true, Trail = true, Smoke = true, Fire = true, Sparkles = true, Beam = true }
    local lagFx, lagShadows = {}, nil
    local function killFx(d)
        if LAG_FX[d.ClassName] and d.Enabled then
            lagFx[d] = true
            d.Enabled = false
        end
    end

    appliers.AntiLag = function(on)
        if on then
            if lagShadows == nil then lagShadows = Lighting.GlobalShadows end
            Lighting.GlobalShadows = false
            for _, d in ipairs(WS:GetDescendants()) do killFx(d) end
        else
            if lagShadows ~= nil then
                Lighting.GlobalShadows = lagShadows
                lagShadows = nil
            end
            for d in pairs(lagFx) do
                if d.Parent then d.Enabled = true end
            end
            lagFx = {}
        end
    end

    bind(WS.DescendantAdded:Connect(function(d)
        if Settings.AntiLag then killFx(d) end
    end))

    local fbSaved
    appliers.Fullbright = function(on)
        if on then
            fbSaved = fbSaved or { Brightness = Lighting.Brightness, ClockTime = Lighting.ClockTime, FogEnd = Lighting.FogEnd, GlobalShadows = Lighting.GlobalShadows, Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient }
        elseif fbSaved then
            Lighting.Brightness = fbSaved.Brightness
            Lighting.ClockTime = fbSaved.ClockTime
            Lighting.FogEnd = fbSaved.FogEnd
            Lighting.GlobalShadows = fbSaved.GlobalShadows
            Lighting.Ambient = fbSaved.Ambient
            Lighting.OutdoorAmbient = fbSaved.OutdoorAmbient
            fbSaved = nil
        end
    end

    bind(RunService.Heartbeat:Connect(function()
        if not Settings.Fullbright then return end
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.FogEnd = 1e9
        Lighting.GlobalShadows = false
        Lighting.Ambient = Color3.new(1, 1, 1)
        Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
    end))

    Hub.Port = { cfg = {}, objs = {}, stops = {} }
    do
        local Port = Hub.Port
        local Lighting_ = Lighting
        local TeleportService = game:GetService("TeleportService")
        local SoundService = game:GetService("SoundService")
        local Debris = game:GetService("Debris")
        local HAS_DRAWING = pcall(function() local d = Drawing.new("Line") d:Remove() end)

        local function notify(t, c, i)
            pcall(function() WindUI:Notify({ Title = t, Content = c, Icon = i or "check", Duration = 2.5 }) end)
        end
        local function cleanName(s) return tostring(s or "") end
        local function alive(plr)
            local c = plr and plr.Character
            local hum = c and c:FindFirstChildOfClass("Humanoid")
            return c and hum and hum.Health > 0 and c:FindFirstChild("HumanoidRootPart")
        end
        local function roleOf(plr)
            local r = Hub.getRoles()[plr.Name]
            local x = r and r.Role and tostring(r.Role):lower()
            if x then
                if x:find("murder") then return "Murderer" end
                if x == "sheriff" or x == "hero" then return "Sheriff" end
            end
            local c = plr.Character
            local bp = plr:FindFirstChildOfClass("Backpack")
            if (c and c:FindFirstChild("Knife")) or (bp and bp:FindFirstChild("Knife")) then return "Murderer" end
            if (c and c:FindFirstChild("Gun")) or (bp and bp:FindFirstChild("Gun")) then return "Sheriff" end
            return "Innocent"
        end
        local ROLE_COLOR = {
            Murderer = Color3.fromRGB(255, 60, 60),
            Sheriff = Color3.fromRGB(70, 140, 255),
            Innocent = Color3.fromRGB(80, 230, 120),
        }
        local function bodyPart(char, mode)
            if mode == "Head" then return char:FindFirstChild("Head") end
            return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart")
        end
        local function wallClear(fromPos, toPart)
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances = { LP.Character, toPart.Parent }
            return WS:Raycast(fromPos, toPart.Position - fromPos, params) == nil
        end
        local function drawNew(kind, props)
            if not HAS_DRAWING then return nil end
            local ok, d = pcall(function() return Drawing.new(kind) end)
            if not ok then return nil end
            for k, v in pairs(props or {}) do pcall(function() d[k] = v end) end
            return d
        end

        
        local A = Port.cfg
        A.aimlock, A.aimActive, A.aimPart = false, true, "Head"
        A.predict, A.silent, A.ignoreWalls = 5, false, false
        A.showFov, A.fov, A.fovColor = true, 150, Color3.fromRGB(137, 207, 240)

        local function predictedPos(part, root)
            root = root or (part.Parent and part.Parent:FindFirstChild("HumanoidRootPart"))
            local vel = root and root.AssemblyLinearVelocity or Vector3.zero
            if vel.Magnitude > 65 then vel = vel.Unit * 65 end
            local ping = A.ping or 0.1
            return part.Position + vel * (ping * 0.9 + A.predict * 10 / 1000)
        end

        function Port.pickAimPart()
            local cam = WS.CurrentCamera
            if not cam then return nil end
            local viewport = cam.ViewportSize
            local center = Vector2.new(viewport.X / 2, viewport.Y / 2)
            local iHaveGun = roleOf(LP) == "Sheriff"
            local best, bestScore
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LP and alive(plr) then
                    local part = bodyPart(plr.Character, A.aimPart)
                    if part then
                        local role = roleOf(plr)
                        local sp, on = cam:WorldToViewportPoint(part.Position)
                        local d2 = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                        if on and d2 <= A.fov and (A.ignoreWalls or shootState.wallbang or wallClear(cam.CFrame.Position, part)) then
                            local score = d2
                            if iHaveGun and role == "Murderer" then score = score - 10000 end
                            if not bestScore or score < bestScore then best, bestScore = part, score end
                        end
                    end
                end
            end
            return best
        end

        local fovGui, fovFrame, fovStroke
        local function ensureFov()
            if fovGui and fovGui.Parent then return end
            fovGui = Instance.new("ScreenGui")
            fovGui.Name, fovGui.IgnoreGuiInset, fovGui.ResetOnSpawn, fovGui.DisplayOrder = "ServaFov", true, false, 30
            fovFrame = Instance.new("Frame")
            fovFrame.AnchorPoint, fovFrame.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
            fovFrame.BackgroundTransparency, fovFrame.BorderSizePixel = 1, 0
            local c = Instance.new("UICorner") c.CornerRadius = UDim.new(1, 0) c.Parent = fovFrame
            fovStroke = Instance.new("UIStroke") fovStroke.Thickness = 1.5 fovStroke.Parent = fovFrame
            fovFrame.Parent = fovGui
            fovGui.Parent = LP:WaitForChild("PlayerGui")
        end
        bind(RunService.RenderStepped:Connect(function()
            local cam = WS.CurrentCamera
            if not cam then return end
            if A.showFov and (A.aimlock or A.silent) then
                ensureFov()
                fovGui.Enabled = true
                fovFrame.Size = UDim2.fromOffset(A.fov * 2, A.fov * 2)
                fovStroke.Color = A.fovColor
            elseif fovGui then
                fovGui.Enabled = false
            end
            if os.clock() - (A.pingAt or 0) > 0.5 then
                A.pingAt = os.clock()
                A.ping = math.clamp(LP:GetNetworkPing(), 0.02, 0.22)
            end
            if A.silent or A.aimlock then
                local part = Port.pickAimPart()
                A.cPart = part
                A.cRoot = part and part.Parent and part.Parent:FindFirstChild("HumanoidRootPart") or nil
                if A.aimlock and A.aimActive and part then
                    cam.CFrame = CFrame.new(cam.CFrame.Position, predictedPos(part, A.cRoot))
                end
            else
                A.cPart, A.cRoot = nil, nil
            end
        end))

        
        A.antiKick, A.bulletTracer, A.tracerColor, A.tracerDur = false, false, Color3.fromRGB(255, 55, 75), 0.5
        local function spawnTracer(a, b)
            local part = Instance.new("Part")
            part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
            part.Material = Enum.Material.Neon
            part.Color = A.tracerColor
            local len = (b - a).Magnitude
            part.Size = Vector3.new(0.12, 0.12, math.max(len, 0.1))
            part.CFrame = CFrame.lookAt((a + b) / 2, b)
            part.Parent = WS
            Debris:AddItem(part, A.tracerDur)
        end
        Port.spawnTracer = spawnTracer

        if type(hookmetamethod) == "function" and type(getnamecallmethod) == "function"
            and type(checkcaller) == "function" and type(newcclosure) == "function" then
            local setMethod = type(setnamecallmethod) == "function" and setnamecallmethod or function() end
            local old
            old = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
                local method = getnamecallmethod()
                if method == "FireServer" and typeof(self) == "Instance" then
                    local name = self.Name
                    if name == "Shoot" then
                        local args = table.pack(...)
                        if A.silent and not checkcaller() then
                            local part, root = A.cPart, A.cRoot
                            if part and part.Parent then
                                local aim = predictedPos(part, root)
                                args[2] = CFrame.new(aim)
                                if shootState.wallbang or A.ignoreWalls then
                                    args[1] = CFrame.new(aim + Vector3.new(0, 1.2, 0))
                                end
                            end
                        end
                        if A.bulletTracer and typeof(args[1]) == "CFrame" and typeof(args[2]) == "CFrame" then
                            task.defer(spawnTracer, args[1].Position, args[2].Position)
                        end
                        setMethod(method)
                        return old(self, table.unpack(args, 1, args.n))
                    elseif (name == "KnifeThrown" or name == "Throw") and not checkcaller() then
                        local args = table.pack(...)
                        if murder.aimbot then
                            local tp = murder.target
                            local vRoot = tp and murAlive(tp)
                            local origin = murK.handPos()
                            if vRoot and origin then
                                local flight = (vRoot.Position - origin).Magnitude / MUR_KNIFE_SPEED
                                local aim = vRoot.Position
                                if murder.predict then aim = aim + vRoot.AssemblyLinearVelocity * flight * (murder.lead / 100) end
                                local clear = murWallClear(origin, aim, vRoot.Parent)
                                if clear or not murder.wallCheck then
                                    args[2] = CFrame.new(aim)
                                    if not clear then args[1] = CFrame.new(murK.bypass(aim, vRoot)) end
                                end
                            end
                        end
                        if murder.tracers and typeof(args[1]) == "CFrame" and typeof(args[2]) == "CFrame" then
                            task.defer(murThrowTracer, args[1].Position, args[2].Position)
                        end
                        setMethod(method)
                        return old(self, table.unpack(args, 1, args.n))
                    end
                elseif A.antiKick and method == "Kick" and self == LP and not checkcaller() then
                    return nil
                end
                setMethod(method)
                return old(self, ...)
            end))
            Port.hookOk = true
        else
            Port.hookOk = false
        end

        function Port.setAutoShoot(on) shootState.autoShoot = not not on end
        function Port.setAutoShootMode(mode) shootState.wallbang = (mode == "Behind Walls") end

        
        do
        local E = { on = false, style = "Filled", color = Color3.fromRGB(255, 0, 0), line = false, name = false, gun = false,
            coin = false, around = false, sheriff = false, murderer = false, box = false }
        Port.esp = E
        local espObjs = {}   -- [plr] = { hl, rhl, bb, lbl, box, beam, att, arrow }
        local gunBB, gunHL, coinBBs = nil, nil, {}

        local function guiRoot() return LP:FindFirstChildOfClass("PlayerGui") or game:GetService("CoreGui") end

        -- точка-источник для лучей (Tracers) — немного перед камерой, ниже центра
        local tracerPart, tracerAtt
        local function ensureTracerOrigin()
            if tracerPart and tracerPart.Parent then return end
            tracerPart = Instance.new("Part")
            tracerPart.Name = "ServaTracerOrigin"
            tracerPart.Anchored, tracerPart.CanCollide, tracerPart.CanQuery, tracerPart.CanTouch = true, false, false, false
            tracerPart.Transparency = 1
            tracerPart.Size = Vector3.new(0.1, 0.1, 0.1)
            tracerAtt = Instance.new("Attachment")
            tracerAtt.Parent = tracerPart
            tracerPart.Parent = WS
        end

        -- GUI для стрелок 360 ESP
        local arrowGui
        local function ensureArrowGui()
            if arrowGui and arrowGui.Parent then return arrowGui end
            arrowGui = Instance.new("ScreenGui")
            arrowGui.Name, arrowGui.IgnoreGuiInset, arrowGui.ResetOnSpawn, arrowGui.DisplayOrder = "ServaArrows", true, false, 35
            arrowGui.Parent = guiRoot()
            return arrowGui
        end

        local function clearPlayerEsp(plr)
            local o = espObjs[plr]
            if not o then return end
            for _, k in ipairs({ "hl", "rhl", "bb", "box", "beam", "att", "arrow" }) do
                if o[k] then pcall(function() o[k]:Destroy() end) end
            end
            espObjs[plr] = nil
        end
        local function clearAllEsp()
            for plr in pairs(espObjs) do clearPlayerEsp(plr) end
            if gunBB then gunBB:Destroy() gunBB = nil end
            if gunHL then gunHL:Destroy() gunHL = nil end
            for part, bb in pairs(coinBBs) do bb:Destroy() coinBBs[part] = nil end
            if tracerPart then tracerPart:Destroy() tracerPart, tracerAtt = nil, nil end
            if arrowGui then arrowGui:Destroy() arrowGui = nil end
        end
        local function makeBB(adornee, text, color)
            local bb = Instance.new("BillboardGui")
            bb.Size = UDim2.fromOffset(140, 28)
            bb.AlwaysOnTop = true
            bb.StudsOffset = Vector3.new(0, 3, 0)
            bb.Adornee = adornee
            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.fromScale(1, 1)
            lbl.BackgroundTransparency = 1
            lbl.Text = text
            lbl.TextColor3 = color
            lbl.TextStrokeTransparency = 0.3
            lbl.Font = Enum.Font.GothamBold
            lbl.TextSize = 14
            lbl.Parent = bb
            bb.Parent = guiRoot()
            return bb, lbl
        end
        local function newHighlight(adornee, parent)
            local hl = Instance.new("Highlight")
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            hl.Adornee = adornee
            hl.Parent = parent
            return hl
        end

        local function updateEsp()
            local cam = WS.CurrentCamera
            if not cam then return end
            if E.line then ensureTracerOrigin() elseif tracerPart then tracerPart:Destroy() tracerPart, tracerAtt = nil, nil end
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LP then
                    local root = alive(plr)
                    if root then
                        local o = espObjs[plr]
                        if not o then o = {} espObjs[plr] = o end
                        local char = plr.Character
                        local role = roleOf(plr)
                        local roleCol = ROLE_COLOR[role]

                        -- Player ESP (подсветка всех)
                        if E.on then
                            if not o.hl or o.hl.Adornee ~= char then
                                if o.hl then o.hl:Destroy() end
                                o.hl = newHighlight(char, char)
                            end
                            o.hl.FillColor = roleCol
                            o.hl.OutlineColor = E.color
                            o.hl.FillTransparency = (E.style == "Filled") and 0.5 or 1
                        elseif o.hl then
                            o.hl:Destroy() o.hl = nil
                        end

                        -- Sheriff ESP / Murderer ESP (подсветка только нужной роли)
                        local wantRole = (E.sheriff and role == "Sheriff") or (E.murderer and role == "Murderer")
                        if wantRole and not E.on then
                            if not o.rhl or o.rhl.Adornee ~= char then
                                if o.rhl then o.rhl:Destroy() end
                                o.rhl = newHighlight(char, char)
                            end
                            o.rhl.FillColor, o.rhl.OutlineColor = roleCol, Color3.new(1, 1, 1)
                            o.rhl.FillTransparency = 0.45
                        elseif o.rhl then
                            o.rhl:Destroy() o.rhl = nil
                        end

                        -- Box ESP: 12 рёбер (BoxHandleAdornment + AlwaysOnTop) — видно сквозь стены
                        if E.box then
                            if not o.box or not o.box.Parent or o.boxRoot ~= root then
                                if o.box then o.box:Destroy() end
                                local folder = Instance.new("Folder")
                                folder.Name = "ServaBoxESP"
                                local W, H, D, T, CY = 4, 5.8, 2.2, 0.09, -0.15
                                local edges = {}
                                for _, sy in ipairs({ -1, 1 }) do
                                    for _, sz in ipairs({ -1, 1 }) do
                                        table.insert(edges, { CFrame.new(0, CY + sy * H / 2, sz * D / 2), Vector3.new(W, T, T) })
                                    end
                                end
                                for _, sx in ipairs({ -1, 1 }) do
                                    for _, sz in ipairs({ -1, 1 }) do
                                        table.insert(edges, { CFrame.new(sx * W / 2, CY, sz * D / 2), Vector3.new(T, H, T) })
                                    end
                                end
                                for _, sx in ipairs({ -1, 1 }) do
                                    for _, sy in ipairs({ -1, 1 }) do
                                        table.insert(edges, { CFrame.new(sx * W / 2, CY + sy * H / 2, 0), Vector3.new(T, T, D) })
                                    end
                                end
                                for _, e in ipairs(edges) do
                                    local a = Instance.new("BoxHandleAdornment")
                                    a.Adornee = root
                                    a.AlwaysOnTop = true
                                    a.ZIndex = 5
                                    a.Transparency = 0
                                    a.Size = e[2]
                                    a.CFrame = e[1]
                                    a.Parent = folder
                                end
                                folder.Parent = cam
                                o.box, o.boxRoot = folder, root
                            end
                            for _, a in ipairs(o.box:GetChildren()) do a.Color3 = roleCol end
                        elseif o.box then
                            o.box:Destroy() o.box, o.boxRoot = nil, nil
                        end

                        -- Nametag
                        if E.name then
                            local head = char:FindFirstChild("Head") or root
                            if not o.bb or o.bb.Adornee ~= head then
                                if o.bb then o.bb:Destroy() end
                                o.bb, o.lbl = makeBB(head, "", roleCol)
                            end
                            o.lbl.Text = plr.DisplayName .. " [" .. role .. "]"
                            o.lbl.TextColor3 = roleCol
                        elseif o.bb then
                            o.bb:Destroy() o.bb, o.lbl = nil, nil
                        end

                        -- Tracers (Beam от точки перед камерой до игрока, работает без Drawing)
                        if E.line and tracerAtt then
                            if not o.att or o.att.Parent ~= root then
                                if o.att then o.att:Destroy() end
                                if o.beam then o.beam:Destroy() end
                                o.att = Instance.new("Attachment")
                                o.att.Name = "ServaTracerAtt"
                                o.att.Parent = root
                                o.beam = Instance.new("Beam")
                                o.beam.Attachment0 = tracerAtt
                                o.beam.Attachment1 = o.att
                                o.beam.FaceCamera = true
                                o.beam.LightEmission = 1
                                o.beam.Segments = 1
                                o.beam.Width0, o.beam.Width1 = 0.07, 0.07
                                o.beam.Parent = tracerPart
                            end
                            o.beam.Color = ColorSequence.new(roleCol)
                        elseif o.beam then
                            o.beam:Destroy() o.beam = nil
                            if o.att then o.att:Destroy() o.att = nil end
                        end

                        -- 360 ESP (стрелки на краю экрана)
                        if E.around then
                            if not o.arrow then
                                local t = Instance.new("TextLabel")
                                t.BackgroundTransparency = 1
                                t.AnchorPoint = Vector2.new(0.5, 0.5)
                                t.Size = UDim2.fromOffset(120, 22)
                                t.Font = Enum.Font.GothamBold
                                t.TextSize = 14
                                t.TextStrokeTransparency = 0.3
                                t.Visible = false
                                t.Parent = ensureArrowGui()
                                o.arrow = t
                            end
                            o.arrow.TextColor3 = roleCol
                            o.arrow.Text = "▲ " .. plr.DisplayName
                        elseif o.arrow then
                            o.arrow:Destroy() o.arrow = nil
                        end
                    else
                        clearPlayerEsp(plr)
                    end
                end
            end
            for plr in pairs(espObjs) do
                if not plr.Parent then clearPlayerEsp(plr) end
            end
        end

        bind(RunService.RenderStepped:Connect(function()
            local cam = WS.CurrentCamera
            if not cam then return end
            if tracerPart and tracerPart.Parent then
                tracerPart.CFrame = cam.CFrame * CFrame.new(0, -2.2, -3)
            end
            if not E.around then return end
            local vp = cam.ViewportSize
            for plr, o in pairs(espObjs) do
                if o.arrow then
                    local root = alive(plr)
                    if root then
                        local sp, on = cam:WorldToViewportPoint(root.Position)
                        local offscreen = (not on) or sp.Z <= 0 or sp.X < 0 or sp.X > vp.X or sp.Y < 0 or sp.Y > vp.Y
                        if offscreen then
                            local rel = cam.CFrame:PointToObjectSpace(root.Position)
                            local dir = Vector2.new(rel.X, -rel.Z)
                            if dir.Magnitude < 1e-3 then dir = Vector2.new(0, 1) end
                            dir = dir.Unit
                            local p = Vector2.new(vp.X / 2, vp.Y / 2) + Vector2.new(dir.X, -dir.Y) * math.min(vp.X, vp.Y) * 0.42
                            o.arrow.Position = UDim2.fromOffset(p.X, p.Y)
                            o.arrow.Visible = true
                        else
                            o.arrow.Visible = false
                        end
                    else
                        o.arrow.Visible = false
                    end
                end
            end
        end))

        -- Gun ESP (пистолет может лежать внутри карты — ищем рекурсивно)
        local function updateGunEsp()
            local drop = E.gun and WS:FindFirstChild("GunDrop", true) or nil
            if drop and drop:IsA("BasePart") then
                if not gunBB or gunBB.Adornee ~= drop then
                    if gunBB then gunBB:Destroy() end
                    if gunHL then gunHL:Destroy() end
                    gunBB = makeBB(drop, "🔫 GUN", Color3.fromRGB(255, 215, 0))
                    gunBB.StudsOffset = Vector3.new(0, 2, 0)
                    gunHL = newHighlight(drop, drop)
                    gunHL.FillColor, gunHL.OutlineColor, gunHL.FillTransparency = Color3.fromRGB(255, 215, 0), Color3.new(1, 1, 1), 0.3
                end
            else
                if gunBB then gunBB:Destroy() gunBB = nil end
                if gunHL then gunHL:Destroy() gunHL = nil end
            end
        end

        local function updateCoinEsp()
            if not E.coin then
                for part, bb in pairs(coinBBs) do bb:Destroy() coinBBs[part] = nil end
                return
            end
            for part, bb in pairs(coinBBs) do
                if not part.Parent then bb:Destroy() coinBBs[part] = nil end
            end
            for _, map in ipairs(WS:GetChildren()) do
                local cont = map:FindFirstChild("CoinContainer") or map:FindFirstChild("CandyContainer")
                if cont then
                    for _, part in ipairs(cont:GetChildren()) do
                        if part:IsA("BasePart") and not coinBBs[part] then
                            local bb = Instance.new("BillboardGui")
                            bb.Size = UDim2.fromOffset(10, 10)
                            bb.AlwaysOnTop = true
                            bb.Adornee = part
                            local f = Instance.new("Frame")
                            f.Size = UDim2.fromScale(1, 1)
                            f.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
                            f.BorderSizePixel = 0
                            local corner = Instance.new("UICorner")
                            corner.CornerRadius = UDim.new(1, 0)
                            corner.Parent = f
                            f.Parent = bb
                            bb.Parent = guiRoot()
                            coinBBs[part] = bb
                        end
                    end
                end
            end
        end

        task.spawn(function()
            while not Hub.unloaded do
                local anyPlayer = E.on or E.line or E.name or E.around or E.sheriff or E.murderer or E.box
                if anyPlayer then
                    pcall(updateEsp)
                elseif next(espObjs) or tracerPart or arrowGui then
                    for plr in pairs(espObjs) do clearPlayerEsp(plr) end
                    if tracerPart then tracerPart:Destroy() tracerPart, tracerAtt = nil, nil end
                    if arrowGui then arrowGui:Destroy() arrowGui = nil end
                end
                pcall(updateGunEsp)
                pcall(updateCoinEsp)
                task.wait(0.1)
            end
        end)
        Port.stops.esp = clearAllEsp

        end

        do
        local FX = {}
        local origLighting = {
            Brightness = Lighting_.Brightness, ExposureCompensation = Lighting_.ExposureCompensation,
            EnvironmentDiffuseScale = Lighting_.EnvironmentDiffuseScale,
            EnvironmentSpecularScale = Lighting_.EnvironmentSpecularScale,
            GlobalShadows = Lighting_.GlobalShadows, ShadowSoftness = Lighting_.ShadowSoftness,
            FogEnd = Lighting_.FogEnd, FogStart = Lighting_.FogStart, FogColor = Lighting_.FogColor,
        }
        local function fxObj(class, name)
            local o = Lighting_:FindFirstChild(name)
            if not o then o = Instance.new(class) o.Name = name o.Parent = Lighting_ end
            return o
        end
        local PRESETS = {
            ["RTX Reflection"] = { c = 0.12, s = 0.1, tint = Color3.fromRGB(255, 255, 255), bloom = { 0.18, 28, 1.05 }, rays = { 0.045, 0.8 },
                dof = { 0.02, 55, 42, 0.02 }, shadows = 0.12, expo = 0.1, atm = { 0.3, 0.25, 0.15 } },
            ["Realistic"] = { c = 0.09, s = 0.06, tint = Color3.fromRGB(248, 251, 255), bloom = { 0.12, 24, 1.15 }, rays = { 0.035, 0.76 },
                dof = { 0.018, 60, 46, 0.025 }, shadows = 0.18, expo = 0, atm = { 0.25, 0.1, 0.1 } },
            ["Deep"] = { c = 0.2, s = -0.05, tint = Color3.fromRGB(200, 215, 255), bloom = { 0.1, 24, 1.2 }, rays = { 0.02, 0.7 },
                dof = { 0.02, 50, 40, 0.03 }, shadows = 0.1, expo = -0.15, atm = { 0.35, 0.15, 0.2 } },
            ["Cinematic"] = { c = 0.18, s = -0.1, tint = Color3.fromRGB(255, 238, 220), bloom = { 0.2, 30, 1.0 }, rays = { 0.05, 0.8 },
                dof = { 0.04, 45, 35, 0.04 }, shadows = 0.15, expo = 0.05, atm = { 0.3, 0.2, 0.15 } },
            ["Soft"] = { c = -0.05, s = 0.05, tint = Color3.fromRGB(255, 245, 250), bloom = { 0.25, 30, 0.95 }, rays = { 0.03, 0.75 },
                dof = { 0.0, 60, 60, 0.0 }, shadows = 0.4, expo = 0.1, atm = { 0.2, 0.05, 0.05 } },
        }
        function Port.setShader(name)
            for _, n in ipairs({ "ServaCC", "ServaBloom", "ServaRays", "ServaDOF", "ServaAtm" }) do
                local o = Lighting_:FindFirstChild(n)
                if o then o:Destroy() end
            end
            for k, v in pairs(origLighting) do pcall(function() Lighting_[k] = v end) end
            local p = PRESETS[name]
            if not p then return end
            local cc = fxObj("ColorCorrectionEffect", "ServaCC")
            cc.Contrast, cc.Saturation, cc.TintColor = p.c, p.s, p.tint
            local bl = fxObj("BloomEffect", "ServaBloom")
            bl.Intensity, bl.Size, bl.Threshold = p.bloom[1], p.bloom[2], p.bloom[3]
            local sr = fxObj("SunRaysEffect", "ServaRays")
            sr.Intensity, sr.Spread = p.rays[1], p.rays[2]
            local dof = fxObj("DepthOfFieldEffect", "ServaDOF")
            dof.FarIntensity, dof.FocusDistance, dof.InFocusRadius, dof.NearIntensity = p.dof[1], p.dof[2], p.dof[3], p.dof[4]
            local atm = fxObj("Atmosphere", "ServaAtm")
            atm.Density, atm.Offset, atm.Haze = p.atm[1], p.atm[2], p.atm[3]
            Lighting_.EnvironmentDiffuseScale = 1
            Lighting_.EnvironmentSpecularScale = 1
            Lighting_.GlobalShadows = true
            Lighting_.ShadowSoftness = p.shadows
            Lighting_.ExposureCompensation = p.expo
        end

        local W = { snow = false, density = "Medium", fog = false, fogColor = Color3.fromRGB(188, 194, 204), fogDensity = "Medium" }
        Port.weather = W
        local snowPart, snowEmitter
        local SNOW_RATE = { Low = 40, Medium = 110, High = 240 }
        local FOG_END = { Low = 700, Medium = 320, High = 130 }
        function Port.updateWeather()
            if W.snow then
                if not snowPart or not snowPart.Parent then
                    snowPart = Instance.new("Part")
                    snowPart.Anchored, snowPart.CanCollide, snowPart.CanQuery, snowPart.CanTouch = true, false, false, false
                    snowPart.Transparency = 1
                    snowPart.Size = Vector3.new(80, 1, 80)
                    snowPart.Name = "ServaSnow"
                    snowEmitter = Instance.new("ParticleEmitter")
                    snowEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
                    snowEmitter.Lifetime = NumberRange.new(6, 8)
                    snowEmitter.Speed = NumberRange.new(10, 16)
                    snowEmitter.EmissionDirection = Enum.NormalId.Bottom
                    snowEmitter.SpreadAngle = Vector2.new(25, 25)
                    snowEmitter.Size = NumberSequence.new(0.25)
                    snowEmitter.Color = ColorSequence.new(Color3.new(1, 1, 1))
                    snowEmitter.LightEmission = 0.4
                    snowEmitter.Parent = snowPart
                    snowPart.Parent = WS
                end
                snowEmitter.Rate = SNOW_RATE[W.density] or 110
            elseif snowPart then
                snowPart:Destroy() snowPart, snowEmitter = nil, nil
            end
            if W.fog then
                Lighting_.FogColor = W.fogColor
                Lighting_.FogStart = 0
                Lighting_.FogEnd = FOG_END[W.fogDensity] or 320
            else
                Lighting_.FogColor, Lighting_.FogStart, Lighting_.FogEnd = origLighting.FogColor, origLighting.FogStart, origLighting.FogEnd
            end
        end
        bind(RunService.RenderStepped:Connect(function()
            local cam = WS.CurrentCamera
            if snowPart and snowPart.Parent and cam then
                snowPart.CFrame = CFrame.new(cam.CFrame.Position + Vector3.new(0, 35, 0))
            end
        end))

        
        end

        local function tpTo(cf)
            local root = getRoot()
            if root and cf then
                root.AssemblyLinearVelocity = Vector3.zero
                root.CFrame = cf
                return true
            end
            return false
        end
        local function playerRoot(plr)
            return plr and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
        end
        function Port.tpRole(role)
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LP and roleOf(plr) == role and alive(plr) then
                    tpTo(playerRoot(plr).CFrame * CFrame.new(0, 0, 3))
                    return notify("Teleport", "To " .. role .. ": " .. plr.DisplayName)
                end
            end
            notify("Teleport", role .. " not found", "x")
        end
        function Port.tpPlayer(name)
            local plr = Players:FindFirstChild(cleanName(name))
            if plr and alive(plr) then tpTo(playerRoot(plr).CFrame * CFrame.new(0, 0, 3)) else notify("Teleport", "Player unavailable", "x") end
        end
        function Port.playerNames()
            local list = {}
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LP then table.insert(list, plr.Name) end
            end
            if #list == 0 then list = { "(No other players)" } end
            return list
        end
        function Port.refreshPlayerDrops()
            local list = Port.playerNames()
            for _, d in ipairs({ Port.objs.tpDrop, Port.objs.flingDrop }) do
                if d then pcall(function() d:Refresh(list) end) end
            end
            if Port.objs.flingDrop then pcall(function() Port.objs.flingDrop:Select(list[1]) end) end
            Port.flingTarget = list[1]
        end
        function Port.tpGun()
            local drop = WS:FindFirstChild("GunDrop")
            if drop and drop:IsA("BasePart") then tpTo(drop.CFrame + Vector3.new(0, 3, 0)) else notify("Teleport", "No dropped gun", "x") end
        end
        function Port.tpLobby()
            local lobby = WS:FindFirstChild("Lobby") or WS:FindFirstChild("NormalLobby")
            local spawns = lobby and lobby:FindFirstChild("Spawns")
            local sp = spawns and spawns:GetChildren()[1]
            if sp and sp:IsA("BasePart") then return tpTo(sp.CFrame + Vector3.new(0, 4, 0)) end
            local any = lobby and lobby:FindFirstChildWhichIsA("SpawnLocation", true)
            if any then return tpTo(any.CFrame + Vector3.new(0, 4, 0)) end
            notify("Teleport", "Lobby not found", "x")
        end
        function Port.tpArena()
            local lobby = WS:FindFirstChild("Lobby")
            for _, m in ipairs(WS:GetChildren()) do
                if m ~= lobby and (m:IsA("Model") or m:IsA("Folder")) and (m:FindFirstChild("CoinContainer") or m:FindFirstChild("Spawns")) then
                    local sp = m:FindFirstChild("Spawns")
                    local part = sp and sp:GetChildren()[1] or m:FindFirstChildWhichIsA("BasePart", true)
                    if part then return tpTo(part.CFrame + Vector3.new(0, 4, 0)) end
                end
            end
            notify("Teleport", "No active map", "x")
        end
        function Port.tpSafe()
            if not Port.safePart or not Port.safePart.Parent then
                local p = Instance.new("Part")
                p.Anchored, p.Size, p.Name = true, Vector3.new(60, 2, 60), "ServaSafezone"
                p.Position = Vector3.new(0, 2500, 0)
                p.Parent = WS
                Port.safePart = p
            end
            tpTo(Port.safePart.CFrame + Vector3.new(0, 4, 0))
        end

        
        do
        local F = { on = false, mode = "Teleport (Instant)", pos = "Normal", speed = 28, endRound = false,
            black = false, no3d = false, bag = 0, max = 40, full = false, hop = false, hopThreshold = 4, hopMinutes = 15 }
        Port.farm = F
        local visited = {}

        local function nearestCoin(root)
            local best, bd = nil, math.huge
            for _, map in ipairs(WS:GetChildren()) do
                local cont = map:FindFirstChild("CoinContainer") or map:FindFirstChild("CandyContainer")
                if cont then
                    for _, part in ipairs(cont:GetChildren()) do
                        if part:IsA("BasePart") and part.Parent and not (visited[part] and os.clock() - visited[part] < 2.5) then
                            local d = (part.Position - root.Position).Magnitude
                            if d < bd then best, bd = part, d end
                        end
                    end
                end
            end
            return best
        end

        
        local farmCollide = {}
        local function farmNoclipStep()
            local c = LP.Character
            if not c then return end
            for _, part in ipairs(c:GetDescendants()) do
                if part:IsA("BasePart") then
                    if farmCollide[part] == nil then farmCollide[part] = part.CanCollide end
                    if part.CanCollide then part.CanCollide = false end
                end
            end
            
            local r = c:FindFirstChild("HumanoidRootPart")
            if r then
                r.Anchored = true
                r.AssemblyLinearVelocity = Vector3.zero
            end
        end
        local farmNoclipConn
        function Port.setFarm(on)
            F.on = not not on
            if F.on then
                if not farmNoclipConn then
                    farmNoclipConn = RunService.Stepped:Connect(function()
                        if F.on then pcall(farmNoclipStep) end
                    end)
                    bind(farmNoclipConn)
                end
            else
                if farmNoclipConn then farmNoclipConn:Disconnect() farmNoclipConn = nil end
                local rr = getRoot()
                if rr then rr.Anchored = false end
                if not PlayerState.NoclipEnabled then
                    for part, was in pairs(farmCollide) do
                        if part and part.Parent then part.CanCollide = was end
                    end
                end
                table.clear(farmCollide)
            end
        end

        
        local function moveTo(targetPos, coin)
            local t0 = os.clock()
            local tele = F.mode:find("Teleport") ~= nil
            while F.on and coin.Parent and os.clock() - t0 < 12 do
                local r = getRoot()
                if not r then return false end
                local d = targetPos - r.Position
                local dist = d.Magnitude
                if dist < 2 then return true end
                if tele then
                    local hop = math.clamp(F.speed * 0.5, 6, 14)
                    r.AssemblyLinearVelocity = Vector3.zero
                    r.CFrame = CFrame.new(r.Position + d.Unit * math.min(dist, hop))
                    task.wait(0.12)
                else
                    local dt = RunService.Heartbeat:Wait()
                    r.CFrame = CFrame.new(r.Position + d.Unit * math.min(dist, F.speed * dt))
                    r.AssemblyLinearVelocity = Vector3.zero
                end
            end
            return false
        end

        local function collect(coin)
            local root = getRoot()
            if not root then return end
            local under = F.pos == "Under"
            local targetPos = (coin.CFrame * CFrame.new(0, under and -3.2 or 0, 0)).Position
            if moveTo(targetPos, coin) and type(firetouchinterest) == "function" then
                local r = getRoot()
                if r then
                    pcall(function()
                        firetouchinterest(r, coin, 0)
                        firetouchinterest(r, coin, 1)
                    end)
                end
            end
            visited[coin] = os.clock()
            task.wait(0.25 + math.random() * 0.25) -- пауза между монетами
        end

        task.spawn(function()
            local gameplay
            while not Hub.unloaded and not gameplay do
                local remotes = RS:FindFirstChild("Remotes")
                gameplay = remotes and remotes:FindFirstChild("Gameplay")
                if not gameplay then task.wait(1) end
            end
            local ev = gameplay and gameplay:FindFirstChild("CoinCollected")
            if not ev then return end
            bind(ev.OnClientEvent:Connect(function(currency, a, b)
                if tostring(currency) ~= "Coin" and tostring(currency) ~= "Candy" then return end
                local cur, max = tonumber(a), tonumber(b)
                if cur and max and cur > max then cur, max = max, cur end
                F.bag, F.max = cur or F.bag + 1, max or F.max
                if F.bag >= F.max then
                    F.full = true
                    if F.on then
                        if F.endRound then
                            local hum = getHum()
                            if hum then pcall(function() hum.Health = 0 end) end
                        end
                    end
                end
            end))
        end)
        bind(LP.CharacterAdded:Connect(function()
            F.full, F.bag = false, 0
            table.clear(visited)
        end)) 

        task.spawn(function()
            while not Hub.unloaded do
                task.wait(0.05)
                if F.on and not F.full then
                    local hum, root = getHum(), getRoot()
                    if hum and root and hum.Health > 0 then
                        local coin = nearestCoin(root)
                        if coin then pcall(collect, coin) else task.wait(0.4) end
                    end
                end
            end
        end)

        local blackGui
        function Port.setBlackScreen(on)
            F.black = on
            if on then
                if not blackGui then
                    blackGui = Instance.new("ScreenGui")
                    blackGui.Name, blackGui.IgnoreGuiInset, blackGui.DisplayOrder, blackGui.ResetOnSpawn = "ServaBlack", true, -5, false
                    local f = Instance.new("Frame")
                    f.Size, f.BackgroundColor3, f.BorderSizePixel = UDim2.fromScale(1, 1), Color3.new(0, 0, 0), 0
                    f.Parent = blackGui
                    blackGui.Parent = LP:WaitForChild("PlayerGui")
                end
            elseif blackGui then
                blackGui:Destroy() blackGui = nil
            end
        end
        function Port.set3D(off)
            F.no3d = off
            pcall(function() RunService:Set3dRenderingEnabled(not off) end)
        end

        
        local function hopServer()
            local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&excludeFullGames=true&limit=100"):format(game.PlaceId)
            local ok, body = pcall(function() return game:HttpGet(url) end)
            if not ok then return notify("Server Hop", "HTTP failed", "x") end
            local ok2, data = pcall(function() return HttpService:JSONDecode(body) end)
            if not ok2 or type(data) ~= "table" or not data.data then return end
            local pick
            for _, s in ipairs(data.data) do
                if s.id ~= game.JobId and s.playing and s.playing >= 1 and s.playing <= F.hopThreshold then pick = s break end
            end
            pick = pick or (function()
                for _, s in ipairs(data.data) do if s.id ~= game.JobId then return s end end
            end)()
            if pick then
                notify("Server Hop", "Joining " .. tostring(pick.playing) .. " players", "server")
                pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, pick.id, LP) end)
            end
        end
        Port.hopServer = hopServer
        task.spawn(function()
            local last = os.clock()
            while not Hub.unloaded do
                task.wait(5)
                if F.hop and os.clock() - last >= F.hopMinutes * 60 then
                    last = os.clock()
                    pcall(hopServer)
                end
                if not F.hop then last = os.clock() end
            end
        end)

        
        end

        do
        local function findDrop()
            local d = WS:FindFirstChild("GunDrop", true)
            return d and d:IsA("BasePart") and d or nil
        end
        local function haveGun()
            local c = LP.Character
            local bp = LP:FindFirstChildOfClass("Backpack")
            return (c and c:FindFirstChild("Gun")) or (bp and bp:FindFirstChild("Gun")) or nil
        end
        local function touchDrop(drop)
            if type(firetouchinterest) ~= "function" then return end
            local c = LP.Character
            if not c then return end
            for _, n in ipairs({ "HumanoidRootPart", "UpperTorso", "Torso", "LowerTorso", "Head", "RightHand", "LeftHand" }) do
                local p = c:FindFirstChild(n)
                if p then pcall(function() firetouchinterest(p, drop, 0) firetouchinterest(p, drop, 1) end) end
            end
        end
        function Port.getGun()
            local drop, root = findDrop(), getRoot()
            if not (drop and root) then return false end
            if haveGun() then return true end
            local hum = getHum()
            if not hum or hum.Health <= 0 then return false end
            local back = root.CFrame
            local t0 = os.clock()
            while os.clock() - t0 < 0.5 and drop.Parent and not haveGun() do
                touchDrop(drop)
                RunService.Heartbeat:Wait()
            end
            if not haveGun() and drop.Parent then
                t0 = os.clock()
                while os.clock() - t0 < 1.5 and drop.Parent and not haveGun() do
                    local r = getRoot()
                    if not r then break end
                    r.AssemblyLinearVelocity = Vector3.zero
                    r.CFrame = CFrame.new(drop.Position + Vector3.new(0, 2.5, 0))
                    touchDrop(drop)
                    RunService.Heartbeat:Wait()
                end
                local r = getRoot()
                if r then r.CFrame = back end
            end
            return haveGun() ~= nil
        end
        Port.instantGun = false
        task.spawn(function()
            while not Hub.unloaded do
                task.wait(0.25)
                if Port.instantGun and findDrop() and not haveGun() and roleOf(LP) ~= "Murderer" then
                    pcall(Port.getGun)
                    task.wait(0.5)
                end
            end
        end)

        function Port.fling(plr)
            local root, tr = getRoot(), playerRoot(plr)
            if not (root and tr) then return end
            local saved = root.CFrame
            local t0 = os.clock()
            local conn = RunService.Heartbeat:Connect(function()
                local r, t = getRoot(), playerRoot(plr)
                if not (r and t) then return end
                r.CFrame = t.CFrame
                r.AssemblyLinearVelocity = Vector3.new(9e5, 9e5, 9e5)
                r.AssemblyAngularVelocity = Vector3.new(9e5, 9e5, 9e5)
            end)
            while os.clock() - t0 < 1.4 and alive(plr) do task.wait() end
            conn:Disconnect()
            local r = getRoot()
            if r then
                r.AssemblyLinearVelocity, r.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
                r.CFrame = saved
            end
        end
        function Port.flingByName(name)
            local plr = Players:FindFirstChild(cleanName(name))
            if plr then task.spawn(Port.fling, plr) else notify("Fling", "Select a player", "x") end
        end
        function Port.flingAll()
            task.spawn(function()
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr ~= LP and alive(plr) then Port.fling(plr) task.wait(0.2) end
                end
            end)
        end

        
        end

        do
        local CH = { on = false, glyph = "plus", visibility = "Shiftlock / First Person", size = 30, rgb = false, color = Color3.new(1, 1, 1) }
        Port.crosshair = CH
        local chGui, chLabel
        local GLYPHS = { 
    ["plus"] = "+",        
    ["square"] = "▣",
    ["circle"] = "○",         
    ["dot"] = "•",            
    ["dots"] = "⸬"
}
        function Port.setCrosshair()
            if not CH.on then
                if chGui then chGui:Destroy() chGui, chLabel = nil, nil end
                return
            end
            if not chGui then
                chGui = Instance.new("ScreenGui")
                chGui.Name, chGui.IgnoreGuiInset, chGui.ResetOnSpawn, chGui.DisplayOrder = "ServaCrosshair", true, false, 50
                chLabel = Instance.new("TextLabel")
                chLabel.AnchorPoint, chLabel.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
                chLabel.BackgroundTransparency, chLabel.Font = 1, Enum.Font.GothamBold
                chLabel.TextStrokeTransparency = 0.4
                chLabel.Parent = chGui
                chGui.Parent = LP:WaitForChild("PlayerGui")
            end
            chLabel.Text = GLYPHS[CH.glyph] or (CH.glyph == "custom" and CH.customText) or "⌖"
            chLabel.Size = UDim2.fromOffset(CH.size * 2, CH.size * 2)
            chLabel.TextSize = CH.size
        end
        function Port.setCrosshairStyle(s) CH.glyph = s Port.setCrosshair() end
        bind(RunService.RenderStepped:Connect(function()
            if not (CH.on and chLabel) then return end
            local cam = WS.CurrentCamera
            local firstPerson = cam and (cam.CFrame.Position - cam.Focus.Position).Magnitude < 1.2
            local shiftlock = UIS.MouseBehavior == Enum.MouseBehavior.LockCenter
            chLabel.Visible = CH.visibility == "Always" or firstPerson or shiftlock
            chLabel.TextColor3 = CH.rgb and Color3.fromHSV((os.clock() * 0.25) % 1, 1, 1) or CH.color
        end))

        
        local btnGui
        local buttons = {}
        Port.buttonsTbl = buttons
        local function ensureBtnGui()
            if btnGui and btnGui.Parent then return btnGui end
            btnGui = Instance.new("ScreenGui")
            btnGui.Name, btnGui.ResetOnSpawn, btnGui.DisplayOrder = "ServaButtons", false, 40
            btnGui.Parent = LP:WaitForChild("PlayerGui")
            return btnGui
        end
        local BTN_POS = { GetGun = 0, BombJump = 1, XRay = 2, Aimlock = 3, Fly = 4, Noclip = 5, Throw = 6, Effect = 7, WallGlitch = 8 }
        function Port.setButton(key, text, on, action)
            if buttons[key] then buttons[key]:Destroy() buttons[key] = nil end
            if not on then return end
            local b = Instance.new("TextButton")
            b.Size = UDim2.fromOffset(74, 44)
            b.Position = UDim2.new(1, -90, 0.2, (BTN_POS[key] or 0) * 52)
            b.BackgroundColor3 = Color3.fromRGB(11, 19, 43)
            b.TextColor3 = Color3.fromRGB(244, 248, 255)
            b.Font, b.TextSize, b.Text = Enum.Font.GothamBold, 13, text
            local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 10) c.Parent = b
            local s = Instance.new("UIStroke") s.Color = Color3.fromRGB(137, 207, 240) s.Thickness = 1.5 s.Parent = b
            
            local dragging, moved, startPos, startInput
            b.InputBegan:Connect(function(i)
                if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
                    dragging, moved, startPos, startInput = true, false, b.Position, i.Position
                end
            end)
            UIS.InputChanged:Connect(function(i)
                if dragging and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
                    local d = i.Position - startInput
                    if d.Magnitude > 6 then moved = true end
                    if moved then
                        b.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
                    end
                end
            end)
            UIS.InputEnded:Connect(function(i)
                if dragging and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1) then
                    dragging = false
                    if not moved then pcall(action) end
                end
            end)
            b.Parent = ensureBtnGui()
            buttons[key] = b
        end

       
        local qmGui
        function Port.setQuickMenu(on)
            if qmGui then qmGui:Destroy() qmGui = nil end
            if not on then return end
            qmGui = Instance.new("ScreenGui")
            qmGui.Name, qmGui.ResetOnSpawn, qmGui.DisplayOrder = "ServaQuickMenu", false, 45
            local main = Instance.new("TextButton")
            main.Size = UDim2.fromOffset(64, 40)
            main.Position = UDim2.new(1, -84, 0.5, 0)
            main.BackgroundColor3 = Color3.fromRGB(11, 19, 43)
            main.TextColor3 = Color3.fromRGB(244, 248, 255)
            main.Font, main.TextSize, main.Text = Enum.Font.GothamBold, 13, "Menu"
            local mc = Instance.new("UICorner") mc.CornerRadius = UDim.new(0, 10) mc.Parent = main
            local ms = Instance.new("UIStroke") ms.Color = Color3.fromRGB(137, 207, 240) ms.Thickness = 1.5 ms.Parent = main
            main.Parent = qmGui

            local list = Instance.new("Frame")
            list.BackgroundTransparency = 1
            list.Size = UDim2.fromOffset(110, 8 * 38)
            list.Position = UDim2.new(0, -23, 1, 6)
            list.Visible = false
            local layout = Instance.new("UIListLayout") layout.Padding = UDim.new(0, 4) layout.Parent = list
            list.Parent = main

            local function equipGun()
                local c, hum = LP.Character, getHum()
                if c and not c:FindFirstChild("Gun") and hum then
                    local g = LP:FindFirstChildOfClass("Backpack") and LP.Backpack:FindFirstChild("Gun")
                    if g then pcall(function() hum:EquipTool(g) end) task.wait() end
                end
            end
            local actions = {
                { "Shoot", function()
                    local mur = aaFindRoles()
                    local r = mur and mur.Character and mur.Character:FindFirstChild("HumanoidRootPart")
                    if r then equipGun() aaFireShootAt(r) end
                end },
                { "Throw Knife", function()
                    local root = getRoot()
                    local t = root and murPickTarget(root)
                    local r = t and t.Character and t.Character:FindFirstChild("HumanoidRootPart")
                    if r then murThrowAt(r) end
                end },
                { "Get Gun", function() Port.getGun() end },
                { "Bomb Jump", function() bombJumpAuto() end },
                { "X-Ray", function() toggleXray(not PlayerState.XrayEnabled) end },
                { "Aimlock", function() Port.cfg.aimActive = not Port.cfg.aimActive end },
                { "Wall Glitch", function() Port.wallGlitch() end },
            }
            for _, a in ipairs(actions) do
                local b = Instance.new("TextButton")
                b.Size = UDim2.fromOffset(110, 34)
                b.BackgroundColor3 = Color3.fromRGB(11, 19, 43)
                b.TextColor3 = Color3.fromRGB(244, 248, 255)
                b.Font, b.TextSize, b.Text = Enum.Font.GothamBold, 13, a[1]
                local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, 8) c.Parent = b
                local st = Instance.new("UIStroke") st.Color = Color3.fromRGB(137, 207, 240) st.Thickness = 1 st.Parent = b
                b.Activated:Connect(function() task.spawn(function() pcall(a[2]) end) end)
                b.Parent = list
            end

            -- перетаскивание кнопки Menu, короткое нажатие раскрывает список
            local dragging, moved, startPos, startInput = false, false, nil, nil
            main.InputBegan:Connect(function(i)
                if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
                    dragging, moved, startPos, startInput = true, false, main.Position, i.Position
                end
            end)
            UIS.InputChanged:Connect(function(i)
                if dragging and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
                    local d = i.Position - startInput
                    if d.Magnitude > 6 then moved = true end
                    if moved then
                        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
                    end
                end
            end)
            UIS.InputEnded:Connect(function(i)
                if dragging and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1) then
                    dragging = false
                    if not moved then list.Visible = not list.Visible end
                end
            end)
            qmGui.Parent = LP:WaitForChild("PlayerGui")
        end

        -- ---------------- ANIMATIONS: эмоции / предметы / Glitch Effects / Wall Glitch ----------------
        end

        do
        local emoteList = {}          -- [name] = animationId (number)
        local currentTrack = nil
        Port.emoteSpeed = 1
        Port.selectedEmote = "None"

        local function emoteNames()
            local names = { "None" }
            local extra = {}
            for n in pairs(emoteList) do table.insert(extra, n) end
            table.sort(extra)
            for _, n in ipairs(extra) do table.insert(names, n) end
            return names
        end
        local function stopEmote()
            if currentTrack then
                pcall(function() currentTrack:Stop(0.15) end)
                currentTrack = nil
            end
        end
        Port.stopEmote = stopEmote

        -- как в Foxname: сначала PlayEmoteAndGetAnimTrackById, потом обычный LoadAnimation
        local function playById(id, looped)
            stopEmote()
            local hum = getHum()
            if not hum or hum.Health <= 0 or not id then return nil end
            local track
            local ok, r1, r2 = pcall(function() return hum:PlayEmoteAndGetAnimTrackById(id) end)
            if ok then
                if typeof(r1) == "Instance" and r1:IsA("AnimationTrack") then track = r1
                elseif r1 == true and typeof(r2) == "Instance" and r2:IsA("AnimationTrack") then track = r2 end
            end
            if not track then
                local animator = hum:FindFirstChildOfClass("Animator")
                if not animator then
                    animator = Instance.new("Animator")
                    animator.Parent = hum
                end
                local anim = Instance.new("Animation")
                anim.AnimationId = "rbxassetid://" .. tostring(id)
                local ok2, t = pcall(function() return animator:LoadAnimation(anim) end)
                anim:Destroy()
                if ok2 and t then
                    track = t
                    pcall(function()
                        t.Priority = Enum.AnimationPriority.Action4
                        t:Play(0.15)
                    end)
                end
            end
            if track then
                if looped then pcall(function() track.Looped = true end) end
                currentTrack = track
                pcall(function() track:AdjustSpeed(Port.emoteSpeed) end)
            end
            return track
        end

        function Port.addEmote(text)
            text = tostring(text or "")
            local obj = Port.objs.emoteInput
            if (text == "" or not text:match("%d+")) and obj then
                pcall(function() text = tostring(obj.Value or "") end)
            end
            local digits = text:match("%d+")
            local id = digits and tonumber(digits)
            if not id then return end
            local name = "Emote " .. digits
            emoteList[name] = id
            if Port.objs.emoteDrop then
                local names = emoteNames()
                pcall(function() Port.objs.emoteDrop:Refresh(names) end)
                pcall(function() Port.objs.emoteDrop:Select(name) end)
            end
            Port.selectedEmote = name
        end
        function Port.selectEmote(name) Port.selectedEmote = tostring(name or "None") end
        function Port.playEmote(name)
            name = name or Port.selectedEmote
            local id = emoteList[tostring(name)]
            if not id then return stopEmote() end
            playById(id, true)
        end
        function Port.setEmoteSpeed(v)
            Port.emoteSpeed = v
            if currentTrack then pcall(function() currentTrack:AdjustSpeed(v) end) end
        end
        bind(LP.CharacterAdded:Connect(function() currentTrack = nil end))

        -- предметы из рюкзака
        function Port.syncItems()
            local names, seen = {}, {}
            local function scan(container)
                if not container then return end
                for _, t in ipairs(container:GetChildren()) do
                    if t:IsA("Tool") and not seen[t.Name] then seen[t.Name] = true table.insert(names, t.Name) end
                end
            end
            scan(LP:FindFirstChildOfClass("Backpack"))
            scan(LP.Character)
            table.sort(names)
            if #names == 0 then names = { "(No items found)" } end
            local d = Port.objs.itemDrop
            if d then
                pcall(function() d:Refresh(names) end)
                local keep = false
                for _, n in ipairs(names) do if n == Port.itemSel then keep = true end end
                if not keep then
                    Port.itemSel = names[1]
                    pcall(function() d:Select(names[1]) end)
                end
            end
        end
        function Port.equipItem(name)
            name = name or Port.itemSel
            if not name or name == "(No items found)" then return Port.syncItems() end
            local hum = getHum()
            if not hum or hum.Health <= 0 then return end
            local c = LP.Character
            if c and c:FindFirstChild(name) then return end
            local bp = LP:FindFirstChildOfClass("Backpack")
            local tool = bp and bp:FindFirstChild(name)
            if tool then pcall(function() hum:EquipTool(tool) end) else Port.syncItems() end
        end
        local itemSyncQueued = false
        local function queueSync()
            if itemSyncQueued then return end
            itemSyncQueued = true
            task.delay(0.3, function()
                itemSyncQueued = false
                pcall(Port.syncItems)
            end)
        end
        local function bindBackpack()
            local bp = LP:FindFirstChildOfClass("Backpack")
            if bp then
                bind(bp.ChildAdded:Connect(queueSync))
                bind(bp.ChildRemoved:Connect(queueSync))
            end
        end
        bindBackpack()
        bind(LP.CharacterAdded:Connect(function()
            task.wait(0.6)
            bindBackpack()
            queueSync()
        end))
        task.delay(3, queueSync)

        -- Wall Glitch (порт логики Foxname: эмоция 79017619155911 + выравнивание через Shift Lock)
        local wgBusy = false
        local WALL_EMOTE = 79017619155911
        local function wallGlitchRun()
            local char = LP.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local cam = WS.CurrentCamera
            if not (char and hum and hum.Health > 0 and root and cam) then return false end

            local flat = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
            if flat.Magnitude < 0.01 then flat = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z) end
            local unit = flat.Unit
            local rf = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
            local unit2 = rf.Magnitude > 0.01 and rf.Unit or unit
            local side = unit:Cross(Vector3.new(0, 1, 0))
            local dirs = { -unit, -unit2, unit, unit2, side, -side }
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances = { char }
            params.IgnoreWater = true
            local hit
            for _, d in ipairs(dirs) do
                local r = WS:Raycast(root.Position, d.Unit * 3, params)
                if r and r.Instance and r.Instance:IsA("BasePart") and r.Instance.CanCollide and math.abs(r.Normal.Y) < 0.45 then
                    hit = r
                    break
                end
            end
            if not hit then return false end -- нужна стена в пределах 3 студов

            local eye = root.Position + Vector3.new(0, 1.5, 0)
            local off = cam.CFrame.Position - eye
            if Vector3.new(off.X, 0, off.Z).Magnitude < 0.5 then off = Vector3.new(0, 2, 8) end
            local camType = cam.CameraType
            cam.CameraType = Enum.CameraType.Scriptable
            cam.CFrame = CFrame.lookAt(eye + Vector3.new(-off.X, off.Y, -off.Z), eye, Vector3.new(0, 1, 0))
            RunService.RenderStepped:Wait()

            local track = playById(WALL_EMOTE, false)
            if not track then
                cam.CameraType = camType
                return false
            end
            task.wait(0.5)
            cam.CameraType = camType
            RunService.RenderStepped:Wait()

            -- Shift Lock: кнопка на телефоне или Shift на ПК
            local okVim, vim = pcall(game.GetService, game, "VirtualInputManager")
            if not okVim then vim = nil end
            local done = false
            if UIS.TouchEnabled and not UIS.KeyboardEnabled then
                local pg = LP:FindFirstChildOfClass("PlayerGui")
                local btn
                if pg then
                    for _, d in ipairs(pg:GetDescendants()) do
                        if d:IsA("GuiButton") then
                            local s = string.lower(d.Name .. " " .. (d:IsA("TextButton") and d.Text or "") .. " " .. tostring(d:GetAttribute("Action") or ""))
                            if s:find("shiftlock", 1, true) or s:find("shift lock", 1, true) or s:find("mouselock", 1, true) or s:find("mouse lock", 1, true) then
                                btn = d
                                break
                            end
                        end
                    end
                end
                if btn and type(firesignal) == "function" then
                    done = pcall(function() firesignal(btn.Activated) end)
                elseif btn and vim then
                    local p = btn.AbsolutePosition + btn.AbsoluteSize / 2
                    done = pcall(function()
                        vim:SendMouseButtonEvent(p.X, p.Y, 0, true, game, 0)
                        RunService.RenderStepped:Wait()
                        vim:SendMouseButtonEvent(p.X, p.Y, 0, false, game, 0)
                    end)
                end
            elseif vim then
                done = pcall(function()
                    vim:SendKeyEvent(true, Enum.KeyCode.LeftShift, false, game)
                    RunService.RenderStepped:Wait()
                    vim:SendKeyEvent(false, Enum.KeyCode.LeftShift, false, game)
                end)
            end
            if done then
                RunService.RenderStepped:Wait()
                pcall(function() UserSettings():GetService("UserGameSettings").RotationType = Enum.RotationType.CameraRelative end)
                pcall(function() UIS.MouseBehavior = Enum.MouseBehavior.LockCenter end)
            else
                local look = cam.CFrame.LookVector
                local flat2 = Vector3.new(look.X, 0, look.Z)
                local r2 = getRoot()
                if r2 and flat2.Magnitude > 0.01 then
                    r2.AssemblyAngularVelocity = Vector3.zero
                    r2.CFrame = CFrame.lookAt(r2.Position, r2.Position + flat2.Unit, Vector3.new(0, 1, 0))
                end
            end
            return true
        end
        function Port.wallGlitch()
            if wgBusy then return end
            wgBusy = true
            task.spawn(function()
                pcall(wallGlitchRun)
                wgBusy = false
            end)
        end

        -- Glitch Effects: Fake Dead (вкл/выкл) и Wall Phase
        Port.effect = "Fake Dead"
        local FAKE_DEAD = 132384701706046
        local fakeDeadTrack
        function Port.setEffect(v) Port.effect = tostring(v or "Fake Dead") end
        function Port.activateEffect()
            if Port.effect == "Wall Phase" then
                return Port.wallGlitch()
            end
            if fakeDeadTrack and currentTrack == fakeDeadTrack then
                stopEmote()
                fakeDeadTrack = nil
                return
            end
            fakeDeadTrack = playById(FAKE_DEAD, true)
        end

        end

        do
        local R = { id = "", mode = "Server (FE)", volume = 50, loop = false }
        Port.radio = R
        local radioSound
        function Port.destroyRadio()
            if radioSound then radioSound:Destroy() radioSound = nil end
        end
        local function playSongRemote()
            local rem = RS:FindFirstChild("Remotes")
            local inv = rem and rem:FindFirstChild("Inventory")
            return inv and inv:FindFirstChild("PlaySong")
        end
        function Port.playRadio()
            local id = tostring(R.id):match("%d+")
            if not id then return notify("Radio", "Enter a valid audio ID", "x") end
            local remote = playSongRemote()
            if R.mode == "Server (FE)" and LP:GetAttribute("Radio") and remote and remote:IsA("RemoteEvent") then
                remote:FireServer("https://www.roblox.com/asset/?id=" .. id)
                return notify("FE Radio", "Playing via server radio", "radio")
            end
            if R.mode == "Server (FE)" then notify("Radio", "No Radio access — playing locally", "headphones") end
            if not radioSound then
                radioSound = Instance.new("Sound")
                radioSound.Name = "ServaRadio"
                radioSound.Parent = SoundService
            end
            radioSound.SoundId = "rbxassetid://" .. id
            radioSound.Volume = R.volume / 100 * 2
            radioSound.Looped = R.loop
            radioSound:Play()
        end
        function Port.stopRadio()
            if radioSound then radioSound:Stop() radioSound.SoundId = "" end
            local remote = playSongRemote()
            if R.mode == "Server (FE)" and LP:GetAttribute("Radio") and remote and remote:IsA("RemoteEvent") then
                remote:FireServer("")
            end
        end
        function Port.setRadioVolume(v)
            R.volume = v
            if radioSound then radioSound.Volume = v / 100 * 2 end
        end
        function Port.setRadioLoop(v)
            R.loop = v
            if radioSound then radioSound.Looped = v end
        end

        
        local muted, muteOn = {}, false
        function Port.muteOthers(on)
            muteOn = not not on
            if not muteOn then
                for snd, vol in pairs(muted) do
                    if snd.Parent then pcall(function() snd.Volume = vol end) end
                end
                table.clear(muted)
            end
        end
        task.spawn(function()
            while not Hub.unloaded do
                task.wait(0.5)
                if muteOn then
                    for _, p in ipairs(Players:GetPlayers()) do
                        if p ~= LP and p.Character then
                            for _, d in ipairs(p.Character:GetDescendants()) do
                                if d:IsA("Sound") and muted[d] == nil and d.Volume > 0 and d:FindFirstAncestorWhichIsA("Tool") then
                                    muted[d] = d.Volume
                                    pcall(function() d.Volume = 0 end)
                                end
                            end
                        end
                    end
                end
            end
        end)

        end

        function Port.unload()
            pcall(Port.stops.esp)
            pcall(Port.setShader, "Default")
            Port.weather.snow, Port.weather.fog = false, false
            pcall(Port.updateWeather)
            pcall(Port.setBlackScreen, false)
            pcall(Port.set3D, false)
            Port.setFarm(false)
            Port.farm.hop = false
            Port.crosshair.on = false
            pcall(Port.setCrosshair)
            for k in pairs(Port.buttonsTbl or {}) do pcall(Port.setButton, k, "", false) end
            if fovGui then pcall(function() fovGui:Destroy() end) end
            pcall(Port.destroyRadio)
            pcall(Port.muteOthers, false)
            pcall(Port.setQuickMenu, false)
            if Port.safePart then Port.safePart:Destroy() end
            A.silent, A.aimlock, A.antiKick, A.bulletTracer = false, false, false, false
            shootState.autoShoot = false
        end
    end

    
    -- ==========================================
    -- PULSE FARM PORT: Coin (Under / Teleport / Fast), Role Farm, Boxes, Prestige
    -- ==========================================
    Hub.PF = { objs = {} }
    do
        local PF = Hub.PF
        local CollectionService = game:GetService("CollectionService")
        local GuiService = game:GetService("GuiService")
        local TeleportService = game:GetService("TeleportService")
        local V3, CF = Vector3, CFrame
        local ZERO = Vector3.zero

        PF.cfg = { method = "Under", speed = 21, tpSpeed = 25, fastSpeed = 24, rejoin = true,
            pickGun = true, shootOnFull = true, respawnOnFull = false, avoidMurder = false, killOnFull = false }
        local S = { enabled = false, round = false, active = false, session = 0, total = 0, collected = {}, full = {},
            skipped = {}, containers = {}, containersAt = 0, coinsStarted = 0, bagItems = {}, bagAt = 0, forcedFull = false,
            firstJump = true }
        PF.state = S
        local M = { phase = "idle", learn = {}, tries = 0, got = 0, fails = 0, info = {}, skip = {}, pending = {},
            att = {}, gapT = 4.5, tp = {}, containerAt = 0, containers = {}, filterAt = 0 }
        PF.motion = M
        local runtime = { roundAt = 0, gunAt = 0, lastCoins = 0 }
        local holdRole = false

        -- ---------- роли ----------
        local function getRoles() return Hub.getRoles() end
        local FARM_ROLES = { Zombie = true, Survivor = true, Vampire = true, Hunter = true, Villager = true, Freezer = true, Runner = true }
        local function canFarm(roles)
            if holdRole or type(roles) ~= "table" then return false end
            local role = roles[LP.Name]
            if not role or not role.Role then return false end
            if role.Dead ~= true and role.Killed ~= true then return true end
            local c = LP.Character
            local h = c and c:FindFirstChildOfClass("Humanoid")
            return FARM_ROLES[tostring(role.Role)] == true and h ~= nil and h.Health > 0
        end
        local function murdererInfo(roles)
            for name, role in pairs(roles) do
                if type(role) == "table" and role.Role and tostring(role.Role):lower():find("murder") and role.Dead ~= true and role.Killed ~= true then
                    local plr = Players:FindFirstChild(name)
                    if plr and plr ~= LP and plr.Character then
                        local r = plr.Character:FindFirstChild("HumanoidRootPart")
                        local h = plr.Character:FindFirstChildOfClass("Humanoid")
                        if r and h and h.Health > 0 then return plr, plr.Character, r end
                    end
                end
            end
        end
        local function myGun()
            local c = LP.Character
            return c and c:FindFirstChild("Gun") or (LP:FindFirstChildOfClass("Backpack") and LP.Backpack:FindFirstChild("Gun")) or nil
        end
        local function findDrop()
            local d = WS:FindFirstChild("GunDrop", true)
            return d and d:IsA("BasePart") and d or nil
        end

        -- ---------- монеты ----------
        local function coinContainers(now)
            if now - S.containersAt < 0.5 then return S.containers end
            S.containersAt = now
            local list, seen = {}, {}
            for _, o in ipairs(WS:GetChildren()) do
                local c = o:FindFirstChild("CoinContainer") or o:FindFirstChild("CandyContainer")
                if c and not seen[c] then seen[c] = true table.insert(list, c) end
            end
            for _, coin in ipairs(CollectionService:GetTagged("ServerCoinPart")) do
                local c = coin.Parent
                if c and not seen[c] and c ~= WS and c:IsDescendantOf(WS) then seen[c] = true table.insert(list, c) end
            end
            S.containers = list
            return list
        end
        local function validCoin(coin)
            if not coin or not coin.Parent or not coin:IsA("BasePart") then return false end
            if not coin:FindFirstChild("TouchInterest") or coin:GetAttribute("Collected") or S.skipped[coin] then return false end
            local id = coin:GetAttribute("CoinID")
            if id ~= nil and S.full[id] then return false end
            return true
        end
        local function refreshBag()
            local gui = LP:FindFirstChild("PlayerGui")
            local main = gui and gui:FindFirstChild("MainGUI")
            local g = main and main:FindFirstChild("Game")
            S.bag, S.bagItems = g and g:FindFirstChild("CoinBags") or nil, {}
            if not S.bag then return end
            for _, item in ipairs(S.bag:GetDescendants()) do
                if item.Name == "Full" and item:IsA("GuiObject") and not item:FindFirstAncestorWhichIsA("LuaSourceContainer") then
                    table.insert(S.bagItems, item)
                end
            end
        end
        local function isFull(tickTime)
            if S.forcedFull then return true end
            if S.coinsStarted == 0 then return false end
            local any, all = false, true
            for _, f in pairs(S.full) do any = true if not f then all = false end end
            if any and all then return true end
            if tickTime - S.coinsStarted < 2 then return false end
            if not S.bag or not S.bag.Parent or tickTime - S.bagAt > 2 then S.bagAt = tickTime refreshBag() end
            if not S.bag or not S.bag.Visible then return false end
            for _, item in ipairs(S.bagItems) do if item.Parent and item.Visible then return true end end
            return false
        end

        -- ---------- движение ----------
        local function charParts(char)
            local parts = {}
            if not char then return parts end
            local head = char:FindFirstChild("Head")
            if head then table.insert(parts, head) end
            for _, child in ipairs(char:GetChildren()) do
                if child:IsA("Accessory") then
                    local h = child:FindFirstChild("Handle")
                    if h then table.insert(parts, h) end
                end
            end
            for _, n in ipairs({ "UpperTorso", "Torso", "HumanoidRootPart", "LowerTorso" }) do
                local p = char:FindFirstChild(n)
                if p then table.insert(parts, p) end
            end
            return parts
        end
        local function touch(char, coin)
            if type(firetouchinterest) ~= "function" or not char or not coin or not coin.Parent then return end
            for _, part in ipairs(charParts(char)) do
                pcall(function() firetouchinterest(part, coin, 0) firetouchinterest(part, coin, 1) end)
            end
        end
        local rayParams
        local function getRay(now)
            if not rayParams then
                rayParams = RaycastParams.new()
                rayParams.FilterType = Enum.RaycastFilterType.Exclude
                pcall(function() rayParams.RespectCanCollide = true end)
            end
            if now - M.filterAt > 1 then
                M.filterAt = now
                local ignored = {}
                for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(ignored, p.Character) end end
                for _, c in ipairs(coinContainers(now)) do table.insert(ignored, c) end
                rayParams.FilterDescendantsInstances = ignored
            end
            return rayParams
        end
        local function floorY(position, offset, depth, now)
            local hit = WS:Raycast(position + V3.new(0, offset or 0.5, 0), V3.new(0, -(depth or 50), 0), getRay(now))
            return hit and hit.Position.Y or nil
        end
        local function coinInfo(coin, now)
            if M.info[coin] then return M.info[coin] end
            local pos = coin.Position
            local surface = floorY(pos, 0.5, 40, now) or pos.Y - 3
            local hide = V3.new(pos.X, surface - 3.8, pos.Z)
            local info = { surf = surface, hide = hide, exposed = floorY(hide, 0, 7, now) ~= nil }
            M.info[coin] = info
            return info
        end
        local function murderPenalty(position, murderer)
            if not murderer then return 0 end
            local d = (position - murderer).Magnitude
            if d < 24 then return PF.cfg.avoidMurder and 1000000 or 300 end
            if d < 48 then return (48 - d) * 2 end
            return 0
        end
        local function choose(position, murderer, now)
            local chosen, lowest
            for _, container in ipairs(coinContainers(now)) do
                if container.Parent then
                    for _, coin in ipairs(container:GetChildren()) do
                        if validCoin(coin) and (M.skip[coin] or 0) < now and not M.pending[coin] then
                            local info = coinInfo(coin, now)
                            local score = (info.hide - position).Magnitude + math.max(0, coin.Position.Y - info.hide.Y) * 1.2
                            if info.exposed then score += 25 end
                            score += murderPenalty(coin.Position, murderer)
                            if not lowest or score < lowest then chosen, lowest = coin, score end
                        end
                    end
                end
            end
            if chosen and PF.cfg.avoidMurder and lowest >= 1000000 then return nil end
            return chosen, lowest
        end
        local function jump(root, destination, forced, now)
            if not forced and (destination - root.Position).Magnitude <= 1000 then return false end
            root.CFrame = CF.new(destination)
            root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = ZERO, ZERO
            M.goT, M.jumps = now, (M.jumps or 0) + 1
            return true
        end
        local function hideAt(root, now)
            local fl = floorY(root.Position, 9, 30, now)
            if not fl then return root.Position end
            local p = root.Position
            return V3.new(p.X, math.min(p.Y, fl - 3.8), p.Z)
        end
        local function skipCoin(coin)
            S.skipped[coin] = true
            task.delay(30, function() S.skipped[coin] = nil end)
        end

        local function ensureMover(root, humanoid)
            local bv = root:FindFirstChild("ServaFarmBV")
            if not bv then
                bv = Instance.new("BodyVelocity")
                bv.Name, bv.MaxForce, bv.P = "ServaFarmBV", V3.new(9e9, 9e9, 9e9), 30000
                bv.Velocity = ZERO
                bv.Parent = root
            end
            local gyro = root:FindFirstChild("ServaFarmBG")
            if not gyro then
                gyro = Instance.new("BodyGyro")
                gyro.Name, gyro.MaxTorque, gyro.P = "ServaFarmBG", V3.new(9e9, 9e9, 9e9), 30000
                gyro.CFrame = CF.lookAt(root.Position, root.Position + V3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z + 1e-4))
                gyro.Parent = root
            end
            if humanoid and not humanoid.PlatformStand then pcall(function() humanoid.PlatformStand = true end) end
            return bv, gyro
        end
        local function move(root, bv, gyro, destination, delta, speed)
            local dir = destination - root.Position
            local dist = dir.Magnitude
            bv.Velocity = dist < 0.05 and ZERO or dir.Unit * math.min(speed, dist / math.max(delta, 1 / 60))
            local h = V3.new(dir.X, 0, dir.Z)
            if gyro and h.Magnitude > 0.4 then gyro.CFrame = CF.lookAt(root.Position, root.Position + h.Unit) end
            return dist
        end

        local function restoreTouch()
            local tp = M.tp
            if not tp or not tp.ct then return end
            for coin in pairs(tp.ct) do
                if coin.Parent and not coin:GetAttribute("Collected") then pcall(function() coin.CanTouch = true end) end
            end
            tp.ct = nil
        end
        local function setTouch(target, now)
            local tp = M.tp
            tp.ct = tp.ct or {}
            for coin in pairs(tp.ct) do
                if coin == target or not coin.Parent then
                    if coin.Parent then pcall(function() coin.CanTouch = true end) end
                    tp.ct[coin] = nil
                end
            end
            for _, container in ipairs(coinContainers(now)) do
                if container.Parent then
                    for _, coin in ipairs(container:GetChildren()) do
                        if coin ~= target and not tp.ct[coin] and coin:IsA("BasePart") and coin.CanTouch and coin:FindFirstChild("TouchInterest") then
                            tp.ct[coin] = true
                            pcall(function() coin.CanTouch = false end)
                        end
                    end
                end
            end
        end

        local function resetMotion(char)
            pcall(function()
                local root = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if root then
                    for _, n in ipairs({ "ServaFarmBV", "ServaFarmBG" }) do
                        local o = root:FindFirstChild(n)
                        if o then o:Destroy() end
                    end
                end
                if hum and hum.PlatformStand then
                    hum.PlatformStand = false
                    if hum.Health > 0 then hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
                end
            end)
            restoreTouch()
            M.phase, M.coin, M.hold = "idle", nil, nil
        end
        local function updatePending(now)
            for coin, entry in pairs(M.pending) do
                if type(entry) == "table" then
                    if validCoin(coin) then
                        if now > entry.t then
                            M.pending[coin] = nil
                            M.gapT, M.miss = math.max(1, M.gapT - 0.25), (M.miss or 0) + 1
                        end
                    else
                        M.pending[coin] = nil
                        M.gapT, M.ok = math.min(6, M.gapT + 0.08), (M.ok or 0) + 1
                    end
                end
            end
        end

        -- метод Under (под картой)
        local function underMap(o)
            local now, root, bv, gyro, char = o.time, o.root, o.bv, o.gyro, o.char
            local murderer, gun = o.murderer, o.gun
            local speed = math.clamp(tonumber(PF.cfg.speed) or 21, 8, 22)
            local coin = M.coin
            if gun then coin = gun end
            if not gun then
                if coin and not validCoin(coin) then
                    if M.phase == "rise" and M.riseFrom then
                        table.insert(M.learn, coin.Position.Y - root.Position.Y)
                        if #M.learn > 60 then table.remove(M.learn, 1) end
                    end
                    M.got, M.coin, M.phase, coin = M.got + 1, nil, "go", nil
                end
                if not coin or (M.phase == "go" and now - (M.pickT or 0) > 0.3) then
                    M.pickT = now
                    local cand, score = choose(root.Position, murderer, now)
                    if cand and cand ~= coin then
                        local current
                        if coin and validCoin(coin) then
                            local info = coinInfo(coin, now)
                            current = (info.hide - root.Position).Magnitude + math.max(0, coin.Position.Y - info.hide.Y) * 1.2
                                + (info.exposed and 25 or 0) + murderPenalty(coin.Position, murderer)
                        end
                        if not current or score + 6 < current then
                            M.coin, M.phase, M.goT, M.tries, coin = cand, "go", now, M.tries + 1, cand
                        end
                    end
                end
            end
            if not coin then
                move(root, bv, gyro, hideAt(root, now), o.delta, speed)
                M.phase = "wait"
                return
            end
            local info = coinInfo(coin, now)
            if M.phase ~= "rise" then
                if M.phase ~= "go" then M.phase, M.goT = "go", now end
                local force = S.firstJump and coin ~= gun
                if force then S.firstJump = false end
                jump(root, info.hide, force, now)
                local distance = move(root, bv, gyro, info.hide, o.delta, speed)
                if distance < 0.7 then M.phase, M.riseFrom, M.dwellFrom = "rise", now, nil return end
                if now - (M.goT or now) > distance / math.max(speed, 1) + 4 then
                    skipCoin(coin)
                    M.coin, M.gunTarget, M.fails, M.phase = nil, nil, M.fails + 1, "go"
                end
                return
            end
            if murderer and coin ~= gun then
                local d = V3.new(coin.Position.X - murderer.X, 0, coin.Position.Z - murderer.Z).Magnitude
                if d < 12 then M.skip[coin], M.coin, M.phase = now + 3, nil, "go" return end
            end
            local attempts = M.att[coin] or 0
            local gap = math.max(0.6, M.gapT - 0.45 * attempts)
            local dest = V3.new(info.hide.X, math.max(coin.Position.Y - gap, info.hide.Y), info.hide.Z)
            local distance = move(root, bv, gyro, dest, o.delta, speed)
            if now - (M.touchAt or 0) >= 1 / 30 then M.touchAt = now touch(char, coin) end
            if distance < 0.3 then
                M.dwellFrom = M.dwellFrom or now
                if now - M.dwellFrom >= 0.1 + (coin == gun and 0.25 or 0) then
                    M.att[coin] = attempts + 1
                    if attempts + 1 >= 4 then skipCoin(coin) M.fails += 1 end
                    if attempts + 1 < 4 then M.pending[coin] = { t = now + 0.9, gap = gap } end
                    if coin == gun then M.gunTarget = nil end
                    M.coin, M.dwellFrom, M.phase = nil, nil, "go"
                    return
                end
            end
            if now - (M.riseFrom or now) > 1.4 then
                skipCoin(coin)
                if coin == gun then M.gunTarget = nil end
                M.coin, M.fails, M.phase = nil, M.fails + 1, "go"
            end
        end

        -- метод Fast (прямой полёт)
        local function fast(o)
            local now, root, bv, gyro, char = o.time, o.root, o.bv, o.gyro, o.char
            local gun, murderer = o.gun, o.murderer
            local speed = math.clamp(tonumber(PF.cfg.fastSpeed) or 24, 8, 24)
            local coin = M.coin
            if coin and coin ~= gun and (not validCoin(coin) or M.pending[coin]) then
                if not validCoin(coin) then M.got += 1 end
                M.coin, coin = nil, nil
            end
            local target = gun
            if not target then
                if not coin or now - (M.pickT or 0) > 0.3 then
                    M.pickT = now
                    local best, lowest
                    for _, container in ipairs(coinContainers(now)) do
                        if container.Parent then
                            for _, cand in ipairs(container:GetChildren()) do
                                if validCoin(cand) and (M.skip[cand] or 0) < now and not M.pending[cand] then
                                    local score = (cand.Position - root.Position).Magnitude + murderPenalty(cand.Position, murderer)
                                    if not lowest or score < lowest then best, lowest = cand, score end
                                end
                            end
                        end
                    end
                    if best and PF.cfg.avoidMurder and lowest >= 1000000 then best = nil end
                    if best and best ~= coin and (not coin or lowest + 6 < (coin.Position - root.Position).Magnitude + murderPenalty(coin.Position, murderer)) then
                        M.coin, M.goT, M.tries, coin = best, now, M.tries + 1, best
                    end
                end
                target = coin
            end
            if not target then bv.Velocity, M.phase = ZERO, "wait" return end
            M.phase = "go"
            local force = S.firstJump and target ~= gun
            if force then S.firstJump = false end
            jump(root, target.Position, force, now)
            local distance = move(root, bv, gyro, target.Position, o.delta, speed)
            if distance < 4 then touch(char, target) end
            if distance < 1 then
                M.dwellFrom = M.dwellFrom or now
                if now - M.dwellFrom >= (target == gun and 0.25 or 0.05) then
                    if target == gun then M.gunTarget = nil end
                    if target ~= gun then M.pending[target] = { t = now + 0.9 } end
                    M.coin, M.dwellFrom = nil, nil
                end
                return
            end
            M.dwellFrom = nil
            if now - (M.goT or now) > distance / speed + 4 then
                skipCoin(target)
                if target == gun then M.gunTarget = nil end
                M.coin, M.fails = nil, M.fails + 1
            end
        end

        -- метод Teleport (сидим в лобби, короткие заходы к монете с реальной задержкой по скорости)
        local function homeCF(now)
            if M.homeCF and now - (M.homeAt or 0) < 5 then return M.homeCF end
            M.homeAt, M.homeCF = now, nil
            local lobby = WS:FindFirstChild("Lobby")
            local spawns = lobby and lobby:FindFirstChild("Spawns")
            if not spawns then return nil end
            local total, count = ZERO, 0
            for _, p in ipairs(spawns:GetDescendants()) do
                if p:IsA("BasePart") then total, count = total + p.Position, count + 1 end
            end
            if count > 0 then M.homeCF = CF.new(total / count + V3.new(0, 4, 0)) end
            return M.homeCF
        end
        local function tpPick(now, murderer, previous, current)
            local coins, tp = {}, M.tp
            for _, container in ipairs(coinContainers(now)) do
                if container.Parent then
                    for _, coin in ipairs(container:GetChildren()) do
                        if validCoin(coin) and (M.skip[coin] or 0) < now then
                            table.insert(coins, coin)
                            tp.valid = tp.valid or setmetatable({}, { __mode = "k" })
                            tp.valid[coin] = true
                        end
                    end
                end
            end
            if #coins == 0 then return nil end
            if previous and (coins[1].Position - previous).Magnitude > 1000 then previous = nil end
            local best, lowest, currentScore
            for _, coin in ipairs(coins) do
                local nearest, second, third = math.huge, math.huge, math.huge
                for _, other in ipairs(coins) do
                    if other ~= coin then
                        local d = (other.Position - coin.Position).Magnitude
                        if d < nearest then nearest, second, third = d, nearest, second
                        elseif d < second then second, third = d, second
                        elseif d < third then third = d end
                    end
                end
                local score = previous and ((coin.Position - previous).Magnitude + 0.25 * (math.min(nearest, 120) + math.min(second, 120)))
                    or math.min(nearest, 300) + math.min(second, 300) + math.min(third, 300)
                score += murderPenalty(coin.Position, murderer)
                if coin == current then currentScore = score end
                if not lowest or score < lowest then best, lowest = coin, score end
            end
            if best and PF.cfg.avoidMurder and lowest >= 1000000 then return nil end
            return best, lowest, currentScore
        end
        local function tpReference(root, now, tickTime)
            local tp = M.tp
            if tp.lastAt == nil then
                tp.lastAt = M.evAt or 0
                if M.evAt and now - M.evAt < 20 then tp.lastPos = M.evPos end
                tp.seenEv = M.evAt or 0
                if not M.evAt and S.coinsStarted > 0 and tickTime - S.coinsStarted > 5 then tp.cold = now + 2.5 end
            end
            local ev = M.evAt
            if not ev or ev <= (tp.seenEv or 0) then return end
            tp.seenEv = ev
            if ev <= tp.lastAt then return end
            tp.lastAt = ev
            if tp.touchC and ev - (tp.touchT or 0) < 1.5 then tp.lastPos = tp.touchC.Position return end
            local position, nearest, selected = root and root.Position, nil, nil
            for coin in pairs(tp.valid or {}) do
                if coin.Parent and coin:GetAttribute("Collected") and position then
                    local d = (coin.Position - position).Magnitude
                    if d < 14 and (not nearest or d < nearest) then nearest, selected = d, coin end
                end
            end
            if selected then tp.lastPos = selected.Position return end
            tp.lastPos, tp.cold = nil, ev + 3
        end
        local function teleportMode(o)
            local now, root, bv, char, gun = o.time, o.root, o.bv, o.char, o.gun
            local tp = M.tp
            local home = homeCF(now) or tp.start
            tp.start = tp.start or root.CFrame
            bv.Velocity = ZERO
            tpReference(root, now, o.tickTime)
            local function returnHome(phase, force)
                M.phase = phase
                if home and (force or (root.Position - home.Position).Magnitude > 6) then root.CFrame = home end
                root.AssemblyLinearVelocity = ZERO
            end
            if tp.cold and not gun and now < tp.cold then returnHome("wait") return end
            local coin = tp.coin
            if coin then
                local isGun = coin == gun
                local collected = isGun and (coin.Parent == nil or o.hasGun) or (not isGun and not validCoin(coin))
                local done = false
                if collected then
                    if isGun then M.gunTarget = nil end
                    if not isGun and coin:GetAttribute("Collected") then M.got += 1 end
                    if not isGun and tp.touching then
                        if now > tp.lastAt then tp.lastAt = now end
                        tp.lastPos = coin.Position
                        local latency = now - (tp.at or now)
                        if latency > 0 and latency < 0.6 then M.tpLat = math.clamp((M.tpLat or 0.1) * 0.8 + latency * 0.2, 0.03, 0.3) end
                    end
                    done = true
                end
                if not collected then
                    if tp.touching and now - tp.at > 0.9 then
                        skipCoin(coin)
                        M.fails += 1
                        if isGun then M.gunTarget = nil end
                        done = true
                    end
                    if gun and not isGun then done = true end
                end
                if done then tp.coin, tp.touching = nil, false returnHome("home", true) return end
            end
            if o.full and not gun then returnHome("full") return end
            if not tp.coin then
                local target = gun or tpPick(now, o.murderer, tp.lastPos)
                if not target then returnHome("home") return end
                tp.coin, tp.touching, tp.at = target, false, now
                tp.hide = target == gun and target.Position or coinInfo(target, now).hide
                M.tries += 1
                setTouch(target, now)
                tp.ctAt = now
            end
            coin = tp.coin
            if now - (tp.ctAt or 0) > 0.1 then
                tp.ctAt = now
                setTouch(coin, now)
            end
            local isGun = coin == gun
            if not isGun and not tp.touching and now - (tp.rpAt or 0) > 0.2 then
                tp.rpAt = now
                local target, score, currentScore = tpPick(now, o.murderer, tp.lastPos, coin)
                if target and target ~= coin and (not currentScore or score + 2 < currentScore) then
                    coin, tp.coin, tp.at = target, target, now
                    tp.hide = coinInfo(target, now).hide
                    setTouch(target, now)
                    tp.ctAt = now
                end
            end
            local arrival = now
            if not isGun and tp.lastPos and (coin.Position - tp.lastPos).Magnitude < 1000 then
                local speed = math.clamp(tonumber(PF.cfg.tpSpeed) or 25, 10, 26)
                arrival = math.max(tp.lastAt, tp.lastAt + (coin.Position - tp.lastPos).Magnitude / speed - 0.4 * (M.tpLat or 0.1))
            end
            if not tp.touching and now < arrival - 0.35 then returnHome("wait") return end
            root.CFrame = CF.new(tp.hide)
            root.AssemblyLinearVelocity = ZERO
            if tp.touching or now >= arrival then
                if not tp.touching then tp.touching, tp.at = true, now end
                tp.touchC, tp.touchT = coin, now
                touch(char, coin)
                M.phase = "tp"
                return
            end
            M.phase = "wait"
        end

        -- ноуклип на время фарма
        local farmCollide = {}
        bind(RunService.Stepped:Connect(function()
            if not (S.enabled and S.active) then
                if next(farmCollide) and not PlayerState.NoclipEnabled then
                    for part, was in pairs(farmCollide) do if part and part.Parent then part.CanCollide = was end end
                end
                if next(farmCollide) then table.clear(farmCollide) end
                return
            end
            local c = LP.Character
            if not c then return end
            for _, part in ipairs(c:GetDescendants()) do
                if part:IsA("BasePart") then
                    if farmCollide[part] == nil then farmCollide[part] = part.CanCollide end
                    if part.CanCollide then part.CanCollide = false end
                end
            end
        end))

        -- ---------- вспомогательные действия ----------
        local function shootMurderer(target)
            local c = LP.Character
            local hum = c and c:FindFirstChildOfClass("Humanoid")
            if not (c and hum and hum.Health > 0 and target) then return false end
            if not c:FindFirstChild("Gun") then
                local g = LP:FindFirstChildOfClass("Backpack") and LP.Backpack:FindFirstChild("Gun")
                if g then pcall(function() hum:EquipTool(g) end) end
                return true
            end
            return aaFireShootAt(target)
        end

        function PF.roundEnd()
            S.round, S.coinsStarted, S.forcedFull, S.firstJump = false, 0, false, true
            table.clear(S.full) table.clear(S.collected) table.clear(S.skipped)
            M.coin, M.hold, M.gunTarget, M.tp = nil, nil, nil, {}
            M.info, M.skip, M.pending, M.att = {}, {}, {}, {}
        end

        function PF.onCollected(kind, count, maximum)
            if S.coinsStarted == 0 then S.coinsStarted = tick() end
            if type(kind) == "string" and type(count) == "number" and type(maximum) == "number" then
                if count > maximum then count, maximum = maximum, count end
                S.full[kind] = count >= maximum
            end
            local name = type(kind) == "string" and kind or "Coin"
            local previous = S.collected[name] or 0
            local added = 1
            if type(count) == "number" then
                added = count >= previous and count - previous or count
                S.collected[name] = count
            end
            if added > 0 then S.session, S.total = S.session + added, S.total + added end
            M.evAt = os.clock()
            M.evPos = M.tp and M.tp.touchC and M.tp.touchC.Position or nil
        end

        -- ---------- главный тик ----------
        local function tick_(delta)
            local now, tickTime = os.clock(), tick()
            local char = LP.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local alive = hum and hum.Health > 0
            if now - runtime.roundAt >= 0.5 then
                runtime.roundAt = now
                local any = false
                for _, c in ipairs(coinContainers(now)) do
                    if c.Parent and #c:GetChildren() > 0 then
                        any = true
                        if S.coinsStarted == 0 then S.coinsStarted = tickTime end
                        if not S.round then S.round, S.firstJump = true, true end
                        break
                    end
                end
                if any then runtime.lastCoins = now
                elseif S.round and now - runtime.lastCoins > 4 then PF.roundEnd() end
                S.active = S.enabled and alive and canFarm(getRoles()) or false
            end
            if not S.enabled or not S.round or not alive or not S.active or not root then
                if M.phase ~= "idle" then resetMotion(char) end
                return
            end
            updatePending(now)
            local roles = getRoles()
            local _, _, mRoot = murdererInfo(roles)
            local murderer = mRoot and mRoot.Position
            local full = isFull(tickTime)
            local hasGun = myGun() ~= nil
            local myRole = roles[LP.Name] and tostring(roles[LP.Name].Role) or ""
            local isMurderer = myRole:lower():find("murder") ~= nil

            if full then
                local handled = false
                if isMurderer and PF.cfg.killOnFull then
                    if now - (M.killT or 0) > 0.5 then M.killT = now pcall(murKillTargets, math.huge, false) end
                    handled = true
                end
                if not handled and PF.cfg.shootOnFull and hasGun and mRoot then
                    if now - (M.shootT or 0) >= 0.2 then M.shootT = now pcall(shootMurderer, mRoot) end
                    handled = true
                end
                if not handled and PF.cfg.respawnOnFull and not S.forcedFull and not S.respawnPending and tickTime - (S.lastRespawn or 0) > 3 then
                    S.respawnPending = true
                    task.delay(0.4, function()
                        S.respawnPending = false
                        if not isFull(tick()) or S.forcedFull then return end
                        local c = LP.Character
                        local h = c and c:FindFirstChildOfClass("Humanoid")
                        if not h or h.Health <= 0 then return end
                        S.active, S.lastRespawn, S.forcedFull = false, tick(), true
                        h.Health = 0
                        table.clear(S.full)
                    end)
                end
            end

            -- подбор пистолета (если мы невинный и пистолет лежит)
            if now - runtime.gunAt >= 0.15 then
                runtime.gunAt = now
                local drop = PF.cfg.pickGun and findDrop() or nil
                local r = roles[LP.Name]
                local innocent = r and tostring(r.Role) == "Innocent" and r.Dead ~= true and r.Killed ~= true
                if not drop or hasGun or not innocent then
                    M.gunTarget, M.gunSince = nil, nil
                else
                    if M.gunSeen ~= drop then M.gunSeen, M.gunSince = drop, now end
                    touch(char, drop)
                    if now - M.gunSince > 0.8 and M.gunTarget ~= drop then
                        M.gunTarget, M.info[drop], M.phase, M.goT = drop, nil, "go", now
                    end
                end
            end
            local gun = M.gunTarget
            if gun and (not gun.Parent or not PF.cfg.pickGun) then M.gunTarget, gun = nil, nil end

            local method = PF.cfg.method
            if method ~= "Teleport" and method ~= "Fast" then method = "Under" end
            local bv, gyro = ensureMover(root, hum)
            if method ~= M.lastMethod then
                M.lastMethod, M.coin, M.hold, M.dwellFrom = method, nil, nil, nil
                restoreTouch()
                M.tp = {}
            end
            if full and not gun and method ~= "Teleport" then
                M.phase, M.coin = "full", nil
                if not M.hold or (M.hold - root.Position).Magnitude > 60 then M.hold = hideAt(root, now) end
                move(root, bv, gyro, M.hold, delta, math.clamp(tonumber(PF.cfg.speed) or 21, 8, 22))
                return
            end
            M.hold = nil
            local o = { time = now, tickTime = tickTime, root = root, bv = bv, gyro = gyro, char = char, delta = delta,
                gun = gun, murderer = murderer, full = full, hasGun = hasGun }
            if method == "Teleport" then S.firstJump = false teleportMode(o) return end
            if method == "Fast" then fast(o) return end
            underMap(o)
        end
        bind(RunService.Heartbeat:Connect(function(dt)
            local ok, err = pcall(tick_, dt)
            if not ok then M.lastErr = tostring(err) end
        end))

        function PF.setEnabled(on)
            S.enabled = not not on
            if S.enabled then
                S.firstJump = true
            else
                S.active = false
                resetMotion(LP.Character)
            end
        end
        function PF.status()
            if not S.enabled then return "Off" end
            if not S.round then return "Waiting" end
            if not S.active then return "Spectating" end
            if isFull(tick()) then return "Bag full" end
            return ({ go = "Moving", rise = "Collecting", wait = "Waiting", tp = "Teleporting", home = "Home", full = "Bag full" })[M.phase] or "Farming"
        end

        -- CoinCollected
        task.spawn(function()
            local remotes = RS:WaitForChild("Remotes", 30)
            local gp = remotes and remotes:WaitForChild("Gameplay", 30)
            local ev = gp and gp:WaitForChild("CoinCollected", 30)
            if ev then bind(ev.OnClientEvent:Connect(function(a, b, c) pcall(PF.onCollected, a, b, c) end)) end
            local rs = gp and gp:FindFirstChild("RoundStart")
            if rs then bind(rs.OnClientEvent:Connect(function() PF.roundEnd() end)) end
        end)
        bind(LP.CharacterAdded:Connect(function() M.phase = "idle" M.coin = nil M.tp = {} end))

        -- Auto Rejoin on Kick
        local rejoining = false
        local function rejoin(msg)
            if not PF.cfg.rejoin or rejoining or not msg or msg == "" then return end
            rejoining = true
            task.wait(1.5)
            pcall(function() TeleportService:Teleport(game.PlaceId, LP) end)
            task.wait(8)
            rejoining = false
        end
        bind(GuiService.ErrorMessageChanged:Connect(function(msg) task.spawn(rejoin, msg) end))
        pcall(function()
            local overlay = game:GetService("CoreGui").RobloxPromptGui.promptOverlay
            bind(overlay.ChildAdded:Connect(function(child)
                if child.Name == "ErrorPrompt" then task.spawn(rejoin, "prompt") end
            end))
        end)

        -- ================= ROLE FARM =================
        local R = { on = { inno = false, sheriff = false, murder = false, exp = false }, state = "Off", role = nil,
            wins = 0, kills = 0, seen = {}, flung = {}, flingWait = 0, acted = false, target = nil }
        PF.role = R
        local function roleHold(v)
            v = not not v
            if v then R.acted = true end
            holdRole = v
        end
        local function whoIs(roles, name)
            for pname, role in pairs(roles) do
                if type(role) == "table" and role.Role and role.Dead ~= true and role.Killed ~= true
                    and tostring(role.Role):lower():find(name) then
                    local plr = Players:FindFirstChild(pname)
                    local c = plr and plr ~= LP and plr.Character
                    local h = c and c:FindFirstChildOfClass("Humanoid")
                    if h and h.Health > 0 then return plr, c end
                end
            end
        end
        local function lobbyCF()
            local lobby = WS:FindFirstChild("RegularLobby") or WS:FindFirstChild("Lobby")
            if not lobby then return nil end
            local spawns = lobby:FindFirstChild("Spawns")
            local sp = spawns and spawns:FindFirstChildWhichIsA("BasePart") or lobby:FindFirstChildWhichIsA("SpawnLocation", true)
            return sp and sp.CFrame + V3.new(0, 4, 0) or nil
        end
        local function toLobby()
            local root = getRoot()
            local dest = lobbyCF()
            if not root or not dest then return false end
            if (root.Position - dest.Position).Magnitude < 300 then return true end
            pcall(function()
                root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = ZERO, ZERO
                root.CFrame = dest
            end)
            return true
        end
        local function stabAll(roles)
            local c = LP.Character
            local knife = c and c:FindFirstChild("Knife")
            if not knife then
                local stored = LP:FindFirstChildOfClass("Backpack") and LP.Backpack:FindFirstChild("Knife")
                local h = c and c:FindFirstChildOfClass("Humanoid")
                if stored and stored:IsA("Tool") and h then pcall(function() h:EquipTool(stored) end) end
                knife = c and c:FindFirstChild("Knife")
            end
            if not knife or type(firetouchinterest) ~= "function" then return 0 end
            local handle = knife:FindFirstChild("Handle") or knife:FindFirstChildWhichIsA("BasePart")
            if not handle then return 0 end
            local count = 0
            for _, plr in ipairs(Players:GetPlayers()) do
                local role = plr ~= LP and roles[plr.Name]
                if type(role) == "table" and role.Dead ~= true and role.Killed ~= true then
                    local t = plr.Character
                    local h = t and t:FindFirstChildOfClass("Humanoid")
                    if h and h.Health > 0 then
                        count += 1
                        for _, n in ipairs({ "HumanoidRootPart", "UpperTorso", "Torso", "LowerTorso", "Head" }) do
                            local part = t:FindFirstChild(n)
                            if part then
                                pcall(function()
                                    firetouchinterest(handle, part, 0) firetouchinterest(handle, part, 1)
                                    firetouchinterest(part, handle, 0) firetouchinterest(part, handle, 1)
                                end)
                            end
                        end
                    end
                end
            end
            if count > 0 then pcall(function() knife:Activate() end) end
            return count
        end
        local function roleShoot(roles)
            local plr, target = whoIs(roles, "murder")
            if not target then return false end
            local gun = myGun()
            if not gun then return false end
            local c = LP.Character
            if not (c and c:FindFirstChild("Gun")) then
                local h = c and c:FindFirstChildOfClass("Humanoid")
                if h then pcall(function() h:EquipTool(gun) end) end
                return true
            end
            R.target = plr.Name
            local r = target:FindFirstChild("HumanoidRootPart")
            if r then aaFireShootAt(r) end
            return true
        end
        local function grabGun()
            local drop = findDrop()
            if not drop then return false end
            local function aliveNow()
                local h = getHum()
                return h and h.Health > 0
            end
            local t0 = os.clock()
            while os.clock() - t0 < 0.6 and drop.Parent and not myGun() and aliveNow() do
                touch(LP.Character, drop)
                RunService.Heartbeat:Wait()
            end
            if myGun() then return true end
            if not drop.Parent then return false end
            local root = getRoot()
            if not root then return false end
            t0 = os.clock()
            while os.clock() - t0 < 1.2 and drop.Parent and not myGun() and aliveNow() do
                pcall(function()
                    root.AssemblyLinearVelocity = ZERO
                    root.CFrame = CF.new(drop.Position + V3.new(0, 2.5, 0))
                end)
                touch(LP.Character, drop)
                RunService.Heartbeat:Wait()
            end
            local picked = myGun() ~= nil
            toLobby()
            return picked
        end
        local function countKills(roles)
            for name, role in pairs(roles) do
                if name ~= LP.Name and type(role) == "table" then
                    if role.Dead ~= true and role.Killed ~= true then
                        R.seen[name] = true
                    elseif R.seen[name] then
                        R.seen[name] = nil
                        if R.state == "Killing" or (R.state == "Shooting" and R.target == name) then R.kills += 1 end
                    end
                end
            end
        end
        local function expInnocent(roles)
            if myGun() then
                toLobby()
                R.state = "Shooting"
                roleShoot(roles)
                return
            end
            local sPlr = whoIs(roles, "sheriff")
            if not sPlr then sPlr = whoIs(roles, "hero") end
            local now = os.clock()
            if sPlr and now >= R.flingWait and (R.flung[sPlr] or 0) < 4 then
                R.flung[sPlr] = (R.flung[sPlr] or 0) + 1
                R.state = "Flinging"
                pcall(Hub.Port.fling, sPlr)
                R.flingWait = os.clock() + 2.5
                toLobby()
                return
            end
            if findDrop() then R.state = "Picking Gun" grabGun() return end
            toLobby()
            R.state = "Surviving"
        end
        local function roleStep()
            local en = R.on
            if not (en.inno or en.sheriff or en.murder or en.exp) then
                R.state, R.role = "Off", nil
                roleHold(false)
                return
            end
            local roles = getRoles()
            local mine = roles[LP.Name]
            local role = mine and mine.Role and mine.Dead ~= true and mine.Killed ~= true and tostring(mine.Role) or nil
            R.role = role
            local hum = getHum()
            if not role or not hum or hum.Health <= 0 then
                R.state = "Waiting"
                roleHold(false)
                if not role then table.clear(R.seen) end
                return
            end
            countKills(roles)
            local name = role:lower()
            if name:find("murder") and (en.murder or en.exp) then
                roleHold(true) R.state = "Killing" stabAll(roles) return
            end
            if (name == "sheriff" and (en.sheriff or en.exp)) or (name == "hero" and en.exp) then
                roleHold(true) toLobby() R.state = "Shooting" roleShoot(roles) return
            end
            if name == "hero" and en.inno then roleHold(true) toLobby() R.state = "Surviving" return end
            local plain = name ~= "hero" and not name:find("murder") and name ~= "sheriff"
            if plain and en.exp then roleHold(true) expInnocent(roles) return end
            if plain and en.inno then roleHold(true) toLobby() R.state = "Surviving" return end
            roleHold(false)
            R.state = "Waiting"
        end
        task.spawn(function()
            while not Hub.unloaded do
                task.wait(0.1)
                local ok = pcall(roleStep)
                if not ok then task.wait(1) end
            end
            holdRole = false
        end)
        task.spawn(function()
            local remotes = RS:WaitForChild("Remotes", 30)
            local gp = remotes and remotes:WaitForChild("Gameplay", 30)
            local victory = gp and gp:WaitForChild("VictoryScreen", 30)
            if not victory then return end
            bind(victory.OnClientEvent:Connect(function()
                local h = getHum()
                if R.acted and h and h.Health > 0 then R.wins += 1 end
                R.acted = false
            end))
        end)

        -- Auto Prestige
        local P = { on = false, last = 0, done = 0 }
        PF.prestige = P
        task.spawn(function()
            while not Hub.unloaded do
                task.wait(2)
                pcall(function()
                    if P.pd == nil then
                        P.pd = false
                        local mods = RS:WaitForChild("Modules", 5)
                        P.lm = require(mods:WaitForChild("LevelModule", 5))
                        P.pd = require(mods:WaitForChild("ProfileData", 5))
                    end
                    if not P.pd or not P.lm then return end
                    local ok, lvl = pcall(P.lm.GetLevel, P.pd.NewXP)
                    P.level, P.pres = ok and tonumber(lvl) or nil, tonumber(P.pd.Prestige) or 0
                    if not P.on or not P.level or P.level < 100 or P.pres >= 10 or os.clock() - P.last <= 15 then return end
                    local rem = RS:FindFirstChild("Remotes")
                    local inv = rem and rem:FindFirstChild("Inventory")
                    local r = inv and inv:FindFirstChild("Prestige")
                    if r and r:IsA("RemoteEvent") then
                        P.last = os.clock()
                        r:FireServer()
                        P.done += 1
                    end
                end)
            end
        end)

        -- ================= BOXES =================
        local B = { id = "", cur = "Auto", delay = 1, anim = false, on = false, opened = 0, state = "Off", busy = false, lastName = "-" }
        PF.boxes = B
        local CURRENCIES = { "HalloweenKey2026", "Key", "Candies2026", "Coins" }
        local LABEL = { Candies2026 = "Candies", HalloweenKey2026 = "Halloween Key", Coins = "Coins", Key = "Key", Gems = "Gems" }
        PF.boxLabel = LABEL
        local function boxData()
            if not B.database then
                pcall(function() B.database = require(RS:FindFirstChild("Database"):FindFirstChild("Sync")) end)
            end
            if not B.profile then
                pcall(function() B.profile = require(RS:FindFirstChild("Modules"):FindFirstChild("ProfileData")) end)
            end
            return B.database, B.profile
        end
        function PF.boxCatalog()
            local db = boxData()
            local boxes = {}
            if not db then return boxes end
            for id, item in pairs(db.NewShop or {}) do
                if type(item) == "table" and item.Type == "MysteryBox" and type(item.Price) == "table" and item.Price.Robux == nil and next(item.Price) ~= nil then
                    local d = db.MysteryBox and db.MysteryBox[id]
                    table.insert(boxes, { id = id, name = tostring(d and (d.ItemName or d.Name) or id), price = item.Price, order = tonumber(item.LayoutOrder) or 999 })
                end
            end
            if #boxes == 0 then
                for id, item in pairs(db.Shop and db.Shop.Weapons or {}) do
                    local d = db.MysteryBox and db.MysteryBox[id]
                    if d and type(item) == "table" and type(item.Price) == "table" and item.Price.Robux == nil then
                        table.insert(boxes, { id = id, name = tostring(d.ItemName or d.Name or id), price = item.Price, order = 999 })
                    end
                end
            end
            table.sort(boxes, function(a, b) if a.order ~= b.order then return a.order < b.order end return a.name < b.name end)
            return boxes
        end
        local function balance(cur)
            local _, prof = boxData()
            if not prof then return 0 end
            local v
            pcall(function() v = prof[cur] end)
            if type(v) ~= "number" then pcall(function() v = prof.Materials.Owned[cur] end) end
            if type(v) ~= "number" then pcall(function() v = prof.Weapons.Owned[cur] end) end
            return tonumber(v) or 0
        end
        PF.boxBalance = balance
        local function pickCurrency(box)
            if not box then return nil end
            if B.cur ~= "Auto" then
                local price = box.price[B.cur]
                if price and balance(B.cur) >= price then return B.cur, price end
                return nil
            end
            for _, c in ipairs(CURRENCIES) do
                local price = box.price[c]
                if price and balance(c) >= price then return c, price end
            end
        end
        function PF.openBox()
            local box
            for _, b in ipairs(PF.boxCatalog()) do if b.id == B.id then box = b break end end
            if not box then B.state = "Off" return false end
            local cur = pickCurrency(box)
            if not cur then B.state = "Not enough" return false end
            B.state = "Opening"
            local rem = RS:FindFirstChild("Remotes")
            local shop = rem and rem:FindFirstChild("Shop")
            local open = shop and shop:FindFirstChild("OpenCrate")
            if not open then B.state = "Off" return false end
            local ok, reward = pcall(function() return open:InvokeServer(box.id, "MysteryBox", cur) end)
            if not ok or not reward then B.state = "Not enough" return false end
            B.opened += 1
            local db = boxData()
            local w = db and db.Weapons and db.Weapons[reward]
            B.lastName = tostring(w and (w.ItemName or w.Name) or reward)
            if B.anim then
                pcall(function()
                    local ctl = shop:FindFirstChild("BoxController")
                    if ctl then ctl:Fire({ { MysteryBoxId = box.id, RewardedItemId = reward } }) end
                end)
            end
            return true
        end
        task.spawn(function()
            while not Hub.unloaded do
                if B.on and not B.busy then
                    B.busy = true
                    local ok, opened = pcall(PF.openBox)
                    B.busy = false
                    task.wait(ok and opened and math.clamp(tonumber(B.delay) or 1, 0.5, 10) or 2.5)
                else
                    if not B.on and not B.busy then B.state = "Off" end
                    task.wait(0.3)
                end
            end
        end)

        function PF.unload()
            S.enabled, S.active = false, false
            R.on.inno, R.on.sheriff, R.on.murder, R.on.exp = false, false, false, false
            B.on, P.on = false, false
            holdRole = false
            resetMotion(LP.Character)
        end
    end


    -- ==========================================
    -- SKIN CHANGER (VISUAL) — логика из message-18, грузится по кнопке
    -- ==========================================
    Hub.Skin = { loaded = false, loading = false, status = function() end }
    function Hub.Skin.init()
        local CONFIG = {
            Debug = false,
            RefreshData = false,
            Blocked = {
                {"nik", "scythe"}, {"bronze"}, {"gold"}, {"silver"},
                {"red hallow"}, {"red raygun"}, {"red traveler"}, {"red seer"},
                {"blue elite"}, {"blue seer"}, {"yellow seer"},
            },
            GripOverrides = {
                Harvester = CFrame.fromMatrix(Vector3.new(0, -0.35, 0.55), Vector3.new(0, 0, -1), Vector3.new(0, 1, 0), Vector3.new(1, 0, 0)),
                Gingerscope = CFrame.fromMatrix(Vector3.new(0, -0.55, 0.80), Vector3.new(1, 0, 0), Vector3.new(0, 1, 0), Vector3.new(0, 0, 1)),
                Icepiercer = CFrame.fromMatrix(Vector3.new(0, -0.50, 0.70), Vector3.new(1, 0, 0), Vector3.new(0, 1, 0), Vector3.new(0, 0, 1)),
                Evergun = CFrame.fromMatrix(Vector3.new(0, -0.45, 0.65), Vector3.new(1, 0, 0), Vector3.new(0, 1, 0), Vector3.new(0, 0, 1)),
                ["Chroma Evergun"] = CFrame.fromMatrix(Vector3.new(0, -0.45, 0.65), Vector3.new(1, 0, 0), Vector3.new(0, 1, 0), Vector3.new(0, 0, 1)),
                ["Traveler's Gun"] = CFrame.fromMatrix(Vector3.new(0, -0.50, 0.70), Vector3.new(1, 0, 0), Vector3.new(0, 1, 0), Vector3.new(0, 0, 1)),
                ["Chroma Traveler's Gun"] = CFrame.fromMatrix(Vector3.new(0, -0.50, 0.70), Vector3.new(1, 0, 0), Vector3.new(0, 1, 0), Vector3.new(0, 0, 1)),
                Raygun = CFrame.fromMatrix(Vector3.new(0, -0.40, 0.60), Vector3.new(1, 0, 0), Vector3.new(0, 1, 0), Vector3.new(0, 0, 1)),
                ["Chroma Raygun"] = CFrame.fromMatrix(Vector3.new(0, -0.40, 0.60), Vector3.new(1, 0, 0), Vector3.new(0, 1, 0), Vector3.new(0, 0, 1)),
                ["Chroma Evergreen"] = CFrame.fromMatrix(Vector3.new(0, -0.8, 0.1), Vector3.new(1, 0, 0), Vector3.new(0, 0, 1), Vector3.new(0, -1, 0)),
                Evergreen = CFrame.fromMatrix(Vector3.new(0, -0.8, 0.1), Vector3.new(1, 0, 0), Vector3.new(0, 0, 1), Vector3.new(0, -1, 0)),
                Gingerscythe = CFrame.fromMatrix(Vector3.new(0, -0.7, 0.2), Vector3.new(1, 0, 0), Vector3.new(0, 0, 1), Vector3.new(0, -1, 0)),
            },
            UseDataGrip = false,
            ChromaSpeed = 0.18,
        }

        -- данные моделей: файл mm2data.lua (скачивается один раз)
        local DATA_URL = "https://raw.githubusercontent.com/Lutosys/opensrc/refs/heads/main/mm2meshes.lua"
        local body
        if type(isfile) == "function" and type(readfile) == "function" and not CONFIG.RefreshData and isfile("mm2data.lua") then
            pcall(function() body = readfile("mm2data.lua") end)
        end
        if not body then
            local req = (type(request) == "function" and request) or (type(http_request) == "function" and http_request) or (syn and syn.request)
            if req then
                pcall(function()
                    local r = req({ Url = DATA_URL, Method = "GET" })
                    if r and r.Success then body = r.Body end
                end)
            end
            if not body then pcall(function() body = game:HttpGet(DATA_URL) end) end
            if body and type(writefile) == "function" then pcall(writefile, "mm2data.lua", body) end
        end
        local chunk = body and loadstring(body)
        local data = chunk and chunk()
        if type(data) ~= "table" then return nil, "failed to load skin data" end

        local genv = (getgenv and getgenv()) or _G
        local AssetService = game:GetService("AssetService")
        local RunService = game:GetService("RunService")
        local Players = game:GetService("Players")
        local LocalPlayer = Players.LocalPlayer

        local function log(...)
            if CONFIG.Debug then
                print("[skin]", ...)
            end
        end

        local function trim(s)
            return (tostring(s):gsub("^%s+", ""):gsub("%s+$", ""))
        end

        local function assetId(s)
            if type(s) ~= "string" then return nil end
            return s:match("%d+")
        end

        local function sameAsset(a, b)
            return assetId(a) == assetId(b)
        end

        local function isBlocked(name, w)
            local itemName = (type(w) == "table" and type(w.Meta) == "table" and w.Meta.ItemName) or ""
            local hay = (tostring(name) .. " " .. tostring(itemName)):lower()
            for _, group in ipairs(CONFIG.Blocked) do
                local all = true
                for _, word in ipairs(group) do
                    if not hay:find(word, 1, true) then
                        all = false
                        break
                    end
                end
                if all then return true end
            end
            return false
        end

        local nameToKey = {}
        for key, w in pairs(data) do
            nameToKey[key] = key
            if type(w) == "table" and type(w.Meta) == "table" and w.Meta.ItemName then
                nameToKey[w.Meta.ItemName] = key
                nameToKey[w.Meta.ItemName:lower()] = key
            end
        end

        local templates, pending = {}, {}

        local function fetchTemplate(url)
            for attempt = 1, 3 do
                local ok, mp = pcall(function()
                    return AssetService:CreateMeshPartAsync(url)
                end)
                if ok and mp then
                    templates[url] = mp
                    return
                end
                task.wait(0.35 * attempt)
            end
            templates[url] = false
        end

        local function startFetch(url)
            if templates[url] == nil and not pending[url] then
                pending[url] = true
                task.delay(8, function()
                    if templates[url] == nil then
                        templates[url] = false
                    end
                end)
                task.spawn(fetchTemplate, url)
            end
        end

        local function peekTemplate(url)
            local c = templates[url]
            if c ~= nil then return c or nil end
            startFetch(url)
            return nil
        end

        local function getMeshTemplate(url)
            startFetch(url)
            local t0 = os.clock()
            while templates[url] == nil and os.clock() - t0 < 8 do
                task.wait(0.05)
            end
            return templates[url] or nil
        end

        local function nativeSize(meshId)
            local id = assetId(meshId)
            if not id then return nil end
            local tpl = peekTemplate("rbxassetid://" .. id)
            return tpl and tpl.Size or nil
        end

        local BASEPART = {
            Part = true, MeshPart = true, UnionOperation = true, WedgePart = true,
            CornerWedgePart = true, TrussPart = true, Seat = true, SpawnLocation = true,
        }

        local SKIP = {
            Script = true, LocalScript = true, ModuleScript = true,
            RigidConstraint = true, Weld = true, WeldConstraint = true,
            Motor6D = true, ManualWeld = true, Snap = true,
        }

        local EFFECT = {
            Sound = true, ParticleEmitter = true, Beam = true, Trail = true,
            Fire = true, Smoke = true, Sparkles = true,
            PointLight = true, SpotLight = true, SurfaceLight = true,
            Attachment = true,
        }

        local function treeFromDisplay(display)
            local root, cur
            for _, item in ipairs(display) do
                local n = {Class = item.Class, Name = item.Name, Props = item.Props or {}, Children = {}}
                if BASEPART[item.Class] then
                    if not root then
                        root = n
                    else
                        table.insert(root.Children, n)
                    end
                    cur = n
                elseif cur then
                    table.insert(cur.Children, n)
                end
            end
            return root
        end

        local function addChildren(d, list)
            for _, c in ipairs(list or {}) do
                local cls, p = c.Class, c.Props or {}
                if cls == "SpecialMesh" then
                    if not d.meshid and p.MeshId and trim(p.MeshId) ~= "" then
                        d.kind = "special"
                        d.meshid = trim(p.MeshId)
                        d.textureid = trim(p.TextureId or "")
                        d.scale = p.Scale or Vector3.one
                        d.offset = p.Offset or Vector3.zero
                    end
                elseif cls == "Decal" and (c.Name == "Chroma" or (p.Texture and tostring(p.Texture):lower():find("chroma"))) then
                    table.insert(d.decals, {
                        Texture = trim(p.Texture or ""),
                        Face = p.Face or Enum.NormalId.Front,
                        Color = p.Color3,
                        Transparency = p.Transparency or 0,
                    })
                elseif BASEPART[cls] then
                    table.insert(d.extras, c)
                elseif cls == "Attachment" then
                    if p.RelCF and (c.Name == "CustomAttachment" or not d.attachCF) then
                        d.attachCF = p.RelCF
                    end
                    table.insert(d.rootItems, c)
                elseif EFFECT[cls] or (not SKIP[cls] and not BASEPART[cls]) then
                    table.insert(d.rootItems, c)
                end
            end
        end

        local function analyze(name, w)
            local tree = w.Model
            if type(tree) ~= "table" then
                tree = type(w.Display) == "table" and treeFromDisplay(w.Display) or nil
            end
            if not tree then return nil end

            local d = {name = name, decals = {}, extras = {}, rootItems = {}}
            d.chroma = (type(w.Meta) == "table" and w.Meta.Chroma) or false

            local root = tree
            local rest = tree.Children
            local containerKids
            if not BASEPART[tree.Class] then
                root = nil
                containerKids = {}
                for _, c in ipairs(tree.Children or {}) do
                    if not root and BASEPART[c.Class] then
                        root = c
                    else
                        table.insert(containerKids, c)
                    end
                end
                if not root then return nil end
                rest = root.Children
            end

            local rp = root.Props or {}
            d.partSize = rp.Size
            if root.Class == "MeshPart" and rp.MeshId and trim(rp.MeshId) ~= "" then
                d.kind = "meshpart"
                d.meshid = trim(rp.MeshId)
                d.textureid = trim(rp.TextureID or rp.TextureId or "")
            end

            addChildren(d, rest)
            if containerKids then
                addChildren(d, containerKids)
            end

            if not d.meshid and #d.extras == 0 and #d.rootItems == 0 then
                return nil
            end
            d.hideRoot = not d.meshid
            return d
        end

        local dataCache = {}
        local function getWeaponData(name)
            if not name then return nil end
            local key = nameToKey[name] or nameToKey[tostring(name):lower()] or name
            local c = dataCache[key]
            if c ~= nil then return c or nil end

            local w = data[key]
            local d
            if type(w) == "table" and not isBlocked(key, w) then
                local ok, res = pcall(analyze, key, w)
                if ok then d = res end
            end
            dataCache[key] = d or false
            return d
        end

        local function getScale(d)
            if d.kind == "special" then return d.scale end
            local native = nativeSize(d.meshid)
            if native and d.partSize then
                return d.partSize / native
            end
            return Vector3.one
        end

        local chromaState = setmetatable({}, {__mode = "k"})
        local liveDecals = setmetatable({}, {__mode = "k"})
        local enforceSize = setmetatable({}, {__mode = "k"})
        local liveSounds = setmetatable({}, {__mode = "k"})

        local function clearChroma(part)
            local st = chromaState[part]
            if st then
                for _, dec in ipairs(st.decals) do
                    liveDecals[dec] = nil
                    pcall(function() dec:Destroy() end)
                end
                chromaState[part] = nil
            end
        end

        local function syncChroma(part, d)
            if not d then return end
            if #d.decals == 0 and not d.chroma then
                clearChroma(part)
                return
            end

            local st = chromaState[part]
            if st and st.key == d.name then
                local good = true
                for _, dec in ipairs(st.decals) do
                    if not dec.Parent or not dec.Parent:IsDescendantOf(part) then
                        good = false
                        break
                    end
                end
                if good then return end
            end

            clearChroma(part)
            for _, child in ipairs(part:GetDescendants()) do
                if child:IsA("Decal") and (child.Name == "Chroma" or child.Name:lower():find("chroma")) then
                    child:Destroy()
                end
            end

            local list = {}
            for _, dd in ipairs(d.decals) do
                local dec = Instance.new("Decal")
                dec.Name = "Chroma"
                dec.Texture = dd.Texture
                dec.Face = dd.Face or Enum.NormalId.Front
                dec.Color3 = dd.Color or Color3.new(1, 0, 0)
                dec.Transparency = dd.Transparency or 0
                dec.Parent = part
                liveDecals[dec] = true
                table.insert(list, dec)
            end

            if d.chroma and #list == 0 then
                local dec = Instance.new("Decal")
                dec.Name = "Chroma"
                dec.Texture = "rbxassetid://0"
                dec.Face = Enum.NormalId.Front
                dec.Color3 = Color3.new(1, 0, 0)
                dec.Transparency = 0.99
                dec.Parent = part
                liveDecals[dec] = true
                table.insert(list, dec)
            end

            chromaState[part] = {key = d.name, decals = list}
        end

        bind(RunService.RenderStepped:Connect(function()
            local hue = (os.clock() * CONFIG.ChromaSpeed) % 1
            local c = Color3.fromHSV(hue, 1, 1)
            for dec in pairs(liveDecals) do
                if dec.Parent then
                    dec.Color3 = c
                else
                    liveDecals[dec] = nil
                end
            end
            for part, size in pairs(enforceSize) do
                if part.Parent then
                    if (part.Size - size).Magnitude > 0.01 then
                        part.Size = size
                    end
                else
                    enforceSize[part] = nil
                end
            end
        end))

        local mounts = setmetatable({}, {__mode = "k"})
        local hidden = setmetatable({}, {__mode = "k"})

        local function newMeshPart(meshId)
            local id = assetId(meshId)
            if id then
                local tpl = getMeshTemplate("rbxassetid://" .. id)
                if tpl then return tpl:Clone() end
            end
            local mp = Instance.new("MeshPart")
            pcall(function()
                mp.MeshId = trim(meshId or "")
            end)
            return mp
        end

        local function buildNode(node, parent, ctx)
            local cls = node.Class
            if SKIP[cls] then return nil end
            local props = node.Props or {}
            local inst
            if cls == "MeshPart" then
                inst = newMeshPart(props.MeshId)
            else
                local ok, i = pcall(Instance.new, cls)
                if not ok or not i then
                    ctx.failed[cls] = (ctx.failed[cls] or 0) + 1
                    return nil
                end
                inst = i
            end
            pcall(function()
                inst.Name = node.Name or cls
            end)
            for k, v in pairs(props) do
                if k ~= "RelCF" and not (cls == "MeshPart" and k == "MeshId") then
                    if type(v) == "string" then v = trim(v) end
                    pcall(function()
                        inst[k] = v
                    end)
                end
            end
            if BASEPART[cls] then
                pcall(function()
                    inst.Anchored = false
                    inst.CanCollide = false
                    inst.CanTouch = false
                    inst.CanQuery = false
                    inst.Massless = true
                end)
                if cls == "MeshPart" and props.Size then
                    enforceSize[inst] = props.Size
                end
                table.insert(ctx.parts, {inst = inst, rel = props.RelCF})
            elseif cls == "Decal" and (node.Name == "Chroma" or (node.Name and node.Name:lower():find("chroma"))) then
                liveDecals[inst] = true
            elseif cls == "Sound" then
                pcall(function()
                    if props.SoundId and trim(props.SoundId) ~= "" then
                        inst.SoundId = trim(props.SoundId)
                    end
                    local n = (inst.Name or ""):lower()
                    if inst.Looped or n:find("hold") or n:find("idle") or n:find("equip") or n:find("loop") then
                        inst.Looped = true
                        liveSounds[inst] = true
                    end
                end)
            end
            inst.Parent = parent
            for _, child in ipairs(node.Children or {}) do
                buildNode(child, inst, ctx)
            end
            ctx.count = ctx.count + 1
            return inst
        end

        local function destroyMount(target)
            local m = mounts[target]
            if m then
                m.dead = true
                for _, inst in ipairs(m.items) do
                    pcall(function()
                        inst:Destroy()
                    end)
                end
                mounts[target] = nil
            end
        end

        local function syncExtras(target, d)
            local m = mounts[target]
            if #d.extras == 0 and #d.rootItems == 0 then
                if m then destroyMount(target) end
                return
            end
            if m and m.name == d.name and (m.building or (m.folder and m.folder.Parent == target)) then
                return
            end
            if m then destroyMount(target) end
            m = {name = d.name, building = true, items = {}}
            mounts[target] = m
            task.spawn(function()
                local ctx = {parts = {}, failed = {}, count = 0}
                local folder = Instance.new("Folder")
                folder.Name = "SkinExtras"
                table.insert(m.items, folder)
                for _, node in ipairs(d.extras) do
                    buildNode(node, folder, ctx)
                end
                for _, node in ipairs(d.rootItems) do
                    local inst = buildNode(node, target, ctx)
                    if inst then
                        table.insert(m.items, inst)
                    end
                end
                if m.dead then
                    for _, inst in ipairs(m.items) do
                        pcall(function()
                            inst:Destroy()
                        end)
                    end
                    return
                end
                for _, p in ipairs(ctx.parts) do
                    local w = Instance.new("Weld")
                    w.Part0 = target
                    w.Part1 = p.inst
                    w.C0 = p.rel or CFrame.new()
                    w.Parent = p.inst
                end
                folder.Parent = target
                m.folder = folder
                m.building = false
                for _, inst in ipairs(m.items) do
                    if inst:IsA("Sound") and inst.Looped and not inst.IsPlaying then
                        pcall(function()
                            inst:Play()
                        end)
                    end
                end
            end)
        end

        local function gripFor(d, meshid)
            if CONFIG.GripOverrides[d.name] then
                return CONFIG.GripOverrides[d.name]
            end
            if type(data[d.name]) == "table" and type(data[d.name].Meta) == "table" then
                local iname = data[d.name].Meta.ItemName
                if iname and CONFIG.GripOverrides[iname] then
                    return CONFIG.GripOverrides[iname]
                end
            end
            if CONFIG.UseDataGrip and d.attachCF then
                return d.attachCF
            end
            meshid = meshid or ""
            if meshid:find("79401392") then
                return CFrame.fromMatrix(Vector3.new(0, -0.7, -0.3), Vector3.new(1, 0, 0), Vector3.new(0, 0, 1), Vector3.new(0, -1, 0))
            elseif meshid:find("6600918074") then
                return CFrame.new(1, -0.36, 0, 0, 0, 1, 0, 1, 0, -1, 0, 0)
            end
            return CFrame.fromMatrix(Vector3.new(0, -0.5, 0.7), Vector3.new(1, 0, 0), Vector3.new(0, 1, 0), Vector3.new(0, 0, 1))
        end

        local function applyWeaponMesh(part, d, weaponType)
            if not d or not part or not part:IsA("BasePart") then return end

            if d.meshid then
                if hidden[part] then
                    part.Transparency = 0
                    hidden[part] = nil
                end

                if part:IsA("MeshPart") then
                    local sp = part:FindFirstChildOfClass("SpecialMesh")
                    if sp then sp:Destroy() end

                    local size = (d.kind == "meshpart" and d.partSize) or d.partSize or part.Size
                    local meshChanged = not sameAsset(part.MeshId, d.meshid)
                    local texChanged = not sameAsset(part.TextureID, d.textureid)

                    if meshChanged then part.MeshId = d.meshid end
                    if texChanged then part.TextureID = d.textureid end
                    if meshChanged or (part.Size - size).Magnitude > 0.01 then
                        part.Size = size
                    end
                else
                    local mesh = part:FindFirstChildOfClass("SpecialMesh")
                    if not mesh then
                        mesh = Instance.new("SpecialMesh")
                        mesh.Name = "Mesh"
                        mesh.Parent = part
                    end
                    local meshChanged = not sameAsset(mesh.MeshId, d.meshid)
                    if meshChanged then
                        mesh.MeshType = Enum.MeshType.FileMesh
                        mesh.MeshId = d.meshid
                        mesh.Offset = d.offset or Vector3.zero
                    end
                    if not sameAsset(mesh.TextureId, d.textureid) then
                        mesh.TextureId = d.textureid
                    end
                    local scale = getScale(d)
                    if meshChanged or (mesh.Scale - scale).Magnitude > 0.001 then
                        mesh.Scale = scale
                    end
                    if d.partSize and (meshChanged or (part.Size - d.partSize).Magnitude > 0.01) then
                        part.Size = d.partSize
                    end
                end
            else
                if part.Transparency < 1 then
                    part.Transparency = 1
                    hidden[part] = true
                end
            end

            syncChroma(part, d)
            syncExtras(part, d)

            if weaponType == "Gun" or weaponType == "Knife" then
                local tool = part:FindFirstAncestorOfClass("Tool")
                if tool then
                    local g = gripFor(d, d.meshid)
                    if tool.Grip ~= g then
                        tool.Grip = g
                    end
                end
            end
        end


        local InventoryModule, ProfileData, Sync
        local okMods = pcall(function()
            InventoryModule = require(game.ReplicatedStorage.Modules.InventoryModule)
            ProfileData = require(game.ReplicatedStorage.Modules.ProfileData)
            Sync = require(game.ReplicatedStorage.Database.Sync)
        end)
        if not okMods or not (ProfileData and Sync and Sync.Weapons) then return nil, "game modules not found" end

        local function refreshInventory()
            pcall(function()
                if type(filtergc) ~= "function" or type(getgc) ~= "function" then return end
                local UpdateInventory = filtergc("table", {Keys = {"UpdateInventory"}}, true).UpdateInventory
                for _, func in pairs(getgc()) do
                    if typeof(func) == "function" and islclosure(func) and debug.info(func, "l") == 122 and #debug.getupvalues(func) == 2 then
                        UpdateInventory(debug.getupvalue(func, 2), InventoryModule.MyInventory)
                    end
                end
            end)
        end

        local function weaponType(name, itemData)
            local raw = itemData.ItemType or itemData.Type
            if not raw and type(data[name]) == "table" and type(data[name].Meta) == "table" then
                raw = data[name].Meta.ItemType or data[name].Meta.Type
            end
            local s = tostring(raw or ""):lower()
            if s:find("knife") then return "Knife" end
            if s:find("gun") then return "Gun" end
            return nil
        end

        local function prepare(name, itemData)
            itemData.SortWithinGroup = itemData.SortWithinGroup or 0
            itemData.SortGroup = itemData.SortGroup or nil
            itemData.Name = itemData.Name or itemData.ItemName or name
            itemData.Rarity = itemData.Rarity or "Common"
        end

        -- события игры: именно они заставляют инвентарь/экипировку обновиться (как делает Pulse)
        local invEvent, equipSvc
        pcall(function() invEvent = RS:WaitForChild("Remotes", 5):WaitForChild("Inventory", 5):WaitForChild("InventoryDataChanged", 5) end)
        pcall(function() equipSvc = require(RS:WaitForChild("ClientServices", 5):WaitForChild("EquipService", 5)) end)
        local function fireOwned(key)
            if invEvent and invEvent:IsA("BindableEvent") then
                pcall(function() invEvent:Fire("Weapons", key, ProfileData.Weapons.Owned[key]) end)
            end
        end
        local function fireEquipped(kind, key)
            if equipSvc and equipSvc.EquippedChanged then
                pcall(function() equipSvc.EquippedChanged:Fire(kind, key) end)
            end
        end

        local API = {}

        -- разблокировать ВСЕ скины (только визуально, на вашем клиенте)
        function API.grantAll()
            local granted, blocked, n, keys = 0, 0, 0, {}
            for name, itemData in pairs(Sync.Weapons) do
                if type(itemData) == "table" then
                    prepare(name, itemData)
                    if isBlocked(name, data[name] or {Meta = {ItemName = itemData.ItemName or itemData.Name}}) then
                        blocked = blocked + 1
                    else
                        local d = getWeaponData(name) or getWeaponData(itemData.ItemName) or getWeaponData(itemData.Name)
                        if d then
                            ProfileData.Weapons.Owned[name] = 1
                            granted = granted + 1
                            table.insert(keys, name)
                        end
                    end
                end
                n = n + 1
                if n % 60 == 0 then task.wait() end
            end
            refreshInventory()
            for i, key in ipairs(keys) do
                fireOwned(key)
                if i % 25 == 0 then task.wait() end
            end
            return granted, blocked
        end

        -- разблокировать одно оружие по названию (kind: "Any" | "Knife" | "Gun") и сразу надеть визуально
        function API.grantByName(query, kind)
            local q = trim(query or ""):lower()
            if q == "" then return nil, "Enter a weapon name" end
            kind = kind or "Any"
            local exact, partial = nil, {}
            for name, itemData in pairs(Sync.Weapons) do
                if type(itemData) == "table" then
                    local iname = tostring(itemData.ItemName or itemData.Name or name)
                    local t = weaponType(name, itemData)
                    if kind == "Any" or not t or t == kind then
                        local ln, li = name:lower(), iname:lower()
                        local entry = { name = name, iname = iname, t = t, item = itemData }
                        if ln == q or li == q then
                            if not exact then exact = entry end
                        elseif ln:find(q, 1, true) or li:find(q, 1, true) then
                            table.insert(partial, entry)
                        end
                    end
                end
            end
            local pick = exact
            if not pick and #partial > 0 then
                table.sort(partial, function(a, b)
                    if #a.iname ~= #b.iname then return #a.iname < #b.iname end
                    return a.iname < b.iname
                end)
                pick = partial[1]
            end
            if not pick then return nil, "Weapon not found: " .. trim(query) end
            prepare(pick.name, pick.item)
            local d = getWeaponData(pick.name) or getWeaponData(pick.iname)
            if not d then return nil, pick.iname .. ": blocked or no model data" end
            ProfileData.Weapons.Owned[pick.name] = 1
            fireOwned(pick.name)
            if pick.t then
                pcall(function() ProfileData.Weapons.Equipped[pick.t] = pick.name end)
                fireEquipped(pick.t, pick.name)
            end
            refreshInventory()
            return pick.iname, pick.t
        end

        local function isMurder()
            local ok, result = pcall(function()
                local char = LocalPlayer.Character
                if char then
                    for _, v in pairs(char:GetChildren()) do
                        if v:IsA("Tool") and v:GetAttribute("ItemType") == "Knife" then return true end
                    end
                end
                for _, v in pairs(LocalPlayer.Backpack:GetChildren()) do
                    if v:IsA("Tool") and v:GetAttribute("ItemType") == "Knife" then return true end
                end
                return false
            end)
            return ok and result or false
        end

        bind(game.Workspace.ChildAdded:Connect(function(ch)
            if ch and ch:IsA("BasePart") and ch.Name == "StuckKnife" then
                local mesh = ch:WaitForChild("Mesh", 5)
                if mesh and isMurder() then
                    local knifeName = ProfileData.Weapons.Equipped.Knife
                    local d = getWeaponData(knifeName)
                    if d and d.meshid then
                        mesh.MeshId = d.meshid
                        mesh.TextureId = d.textureid
                        mesh.Scale = getScale(d)
                        syncChroma(ch, d)
                        syncExtras(ch, d)
                    end
                end
            end
        end))

        -- применение мешей к экипированному оружию
        task.spawn(function()
            local seenErr = {}
            while not Hub.unloaded do
                task.wait()
                local ok, err = pcall(function()
                    local char = LocalPlayer.Character
                    if not char then return end
                    local knifeName = ProfileData.Weapons.Equipped.Knife
                    local gunName = ProfileData.Weapons.Equipped.Gun
                    for _, tool in pairs(char:GetChildren()) do
                        if tool:IsA("Tool") then
                            local itemType = tool:GetAttribute("ItemType")
                            local handle = tool:FindFirstChild("Handle")
                            if handle then
                                if itemType == "Knife" and knifeName then
                                    local d = getWeaponData(knifeName)
                                    if d then applyWeaponMesh(handle, d, "Knife") end
                                elseif itemType == "Gun" and gunName then
                                    local d = getWeaponData(gunName)
                                    if d then applyWeaponMesh(handle, d, "Gun") end
                                end
                            end
                        end
                    end
                    local refGun = char:FindFirstChild("DisplayRefGun")
                    if refGun and typeof(refGun.Value) == "Instance" and gunName then
                        local d = getWeaponData(gunName)
                        if d then applyWeaponMesh(refGun.Value, d) end
                    end
                    local refKnife = char:FindFirstChild("DisplayRefKnife")
                    if refKnife and typeof(refKnife.Value) == "Instance" and knifeName then
                        local d = getWeaponData(knifeName)
                        if d then applyWeaponMesh(refKnife.Value, d) end
                    end
                end)
                if not ok then
                    err = tostring(err)
                    if not seenErr[err] then seenErr[err] = true warn("[skin] " .. err) end
                end
            end
        end)

        return API
    end

    -- загрузка при первом нажатии кнопки
    function Hub.Skin.ensure()
        if Hub.Skin.api then return Hub.Skin.api end
        if Hub.Skin.loading then return nil end
        Hub.Skin.loading = true
        Hub.Skin.status("Loading skin data…")
        local ok, api, err = pcall(Hub.Skin.init)
        Hub.Skin.loading = false
        if ok and api then
            Hub.Skin.api = api
            return api
        end
        Hub.Skin.status("Error: " .. tostring(ok and err or api))
        return nil
    end
    function Hub.Skin.unlockAll()
        task.spawn(function()
            local api = Hub.Skin.ensure()
            if not api then return end
            Hub.Skin.status("Unlocking…")
            local g, b = api.grantAll()
            Hub.Skin.status(("Done! Unlocked %d skins Open Inventory to equip"):format(g))
        end)
    end
    function Hub.Skin.unlockByName(query, kind)
        task.spawn(function()
            local api = Hub.Skin.ensure()
            if not api then return end
            local name, t = api.grantByName(query, kind)
            if name then
                Hub.Skin.status(("Unlocked: %s%s — equipped visually"):format(name, t and (" (" .. t .. ")") or ""))
            else
                Hub.Skin.status(tostring(t))
            end
        end)
    end

    local InfoTab = Window:Tab({ Title = "Information", Icon = "info" })

    local tgSection = InfoTab:Section({ Title = "Telegram Channel", Icon = "link" })
    tgSection:Paragraph({
        Title = "Telegram Channel",
        Desc = "Official Channel\nSubscribers: 258",
        Image = "rbxassetid://136463464698564",
        ImageSize = 50
    })
    tgSection:Button({
        Title = "Copy Telegram Link",
        Icon = "copy",
        Callback = function()
            if setclipboard then
                setclipboard("https://t.me/ServaHub")
                WindUI:Notify({ Title = "Telegram", Content = "Link copied!", Icon = "check", Duration = 3 })
            end
        end
    })

    local changelogSection = InfoTab:Section({ Title = "Changelog", Icon = "history" })
    changelogSection:Paragraph({
        Title = "Version v1.1 [ Beta ]  — November 13, 2026",
        Desc = "+ Look at the functions"
    })

    Window:Divider()

    local CombatTab = Window:Tab({ Title = "Sheriff", Icon = "crosshair" })

    local aimSection = CombatTab:Section({ Title = "Aim", Icon = "target", Opened = true })
    aimSection:Toggle({ Title = "Aimlock", Value = false, Callback = function(v) Hub.Port.cfg.aimlock = not not v end })
    aimSection:Dropdown({ Title = "Aim Target Part", Values = { "Head", "Body" }, Value = "Head", Callback = function(v) Hub.Port.cfg.aimPart = (v == "Head") and "Head" or "Body" end })
    aimSection:Keybind({ Title = "Aimlock Keybind", Value = "Q", Callback = function() Hub.Port.cfg.aimActive = not Hub.Port.cfg.aimActive WindUI:Notify({ Title = "Aimlock", Content = Hub.Port.cfg.aimActive and "Active" or "Paused", Icon = "crosshair", Duration = 1.5 }) end })
    aimSection:Slider({ Title = "Prediction Strength", Value = { Min = 1, Max = 15, Default = 5, Rounding = 1 }, Callback = function(v) Hub.Port.cfg.predict = tonumber(v) or 5 end })
    aimSection:Toggle({ Title = "Silent Aim", Value = false, Callback = function(v) Hub.Port.cfg.silent = not not v if v and not Hub.Port.hookOk then WindUI:Notify({ Title = "Silent Aim", Content = "Executor has no hookmetamethod support", Icon = "x", Duration = 3 }) end end })
    aimSection:Toggle({ Title = "Ignore Walls", Value = false, Callback = function(v) Hub.Port.cfg.ignoreWalls = not not v end })
   aimSection:Toggle({ Title = "Show FOV", Value = true, Callback = function(v) Hub.Port.cfg.showFov = not not v end })
   aimSection:Slider({ Title = "FOV Size", Value = { Min = 50, Max = 400, Default = 150, Rounding = 1 }, Callback = function(v) Hub.Port.cfg.fov = tonumber(v) or 150 end })
   aimSection:Colorpicker({ Title = "FOV Color", Default = Color3.fromRGB(137, 207, 240), Callback = function(v) Hub.Port.cfg.fovColor = v end })
   

    local sheriffSection = CombatTab:Section({ Title = "Auto Shoot", Icon = "shield", Opened = true })
    sheriffSection:Toggle({ Title = "Auto Shoot", Value = false, Callback = function(v) Hub.Port.setAutoShoot(v) end })
    sheriffSection:Dropdown({ Title = "Auto Shoot Mode", Values = { "Normal", "Behind Walls" }, Value = "Normal", Callback = function(v) Hub.Port.setAutoShootMode(v) end })
    sheriffSection:Dropdown({ Title = "Auto Shoot Part", Values = { "Head", "Body" }, Value = "Head", Callback = function(v) shootState.part = v end })


local MurdererTab = Window:Tab({ Title = "Murderer", Icon = "swords" })

    local murderSection = MurdererTab:Section({ Title = "Murder", Icon = "crosshair", Opened = true })
    murderSection:Toggle({
        Title = "Kill Aura",
        Value = false,
        Callback = function(v) murder.killAura = not not v end
    })
    murderSection:Slider({
        Title = "Aura Radius",
        Value = { Min = 5, Max = 60, Default = 20, Rounding = 1 },
        Callback = function(v) murder.auraRadius = tonumber(v) or 20 end
    })
    murderSection:Keybind({
        Title = "Kill All Keybind",
        Value = "-",
        Callback = function()
            if murGetKnife() then
                pcall(murKillTargets, math.huge, false)
                WindUI:Notify({ Title = "Kill All", Content = "Attempted kill all players", Icon = "skull", Duration = 2 })
            else
                WindUI:Notify({ Title = "Kill All", Content = "Knife is not equipped", Icon = "x", Duration = 2 })
            end
        end
    })
    murderSection:Toggle({
        Title = "Kill All",
        Value = false,
        Callback = function(v) murder.killAll = not not v end
    })
    murderSection:Toggle({
        Title = "Kill Gun Players",
        Value = false,
        Callback = function(v) murder.killGunPlayers = not not v end
    })

    local knifeThrowSection = MurdererTab:Section({ Title = "Knife Throw", Icon = "zap", Opened = true })
    knifeThrowSection:Toggle({
        Title = "Knife Throw Aimbot",
        Value = false,
        Callback = function(v) murder.aimbot = not not v end
    })
    knifeThrowSection:Dropdown({
        Title = "Target Mode",
        Values = { "Smart", "Crosshair", "Nearest", "Sheriff First" },
        Value = "Smart",
        Callback = function(v) murder.targetMode = v end
    })
    knifeThrowSection:Slider({
        Title = "Max Distance",
        Value = { Min = 20, Max = 500, Default = 250, Rounding = 1 },
        Callback = function(v) murder.maxDistance = tonumber(v) or 250 end
    })
    knifeThrowSection:Slider({
        Title = "Aim FOV",
        Value = { Min = 10, Max = 360, Default = 360, Rounding = 1 },
        Callback = function(v) murder.aimFOV = tonumber(v) or 360 end
    })
    
    knifeThrowSection:Toggle({ 
        Title = "Show FOV Circle", 
        Value = true, 
        Callback = function(v) murder.showFov = not not v end 
    })
    
    knifeThrowSection:Toggle({ 
        Title = "RGB FOV Circle", 
        Value = false, 
        Callback = function(v) murder.fovRgb = not not v end 
    })
    
    knifeThrowSection:Colorpicker({ 
        Title = "FOV Color", 
        Default = Color3.fromRGB(255, 122, 26), 
        Callback = function(v) murder.fovColor = v end 
    })
    
    
    
    
    
    
    knifeThrowSection:Toggle({
        Title = "Auto Throw",
        Value = false,
        Callback = function(v) murder.autoThrow = not not v end
    })
    knifeThrowSection:Slider({
        Title = "Auto Min Chance %",
        Value = { Min = 10, Max = 100, Default = 55, Rounding = 1 },
        Callback = function(v) murder.minChance = tonumber(v) or 55 end
    })
    knifeThrowSection:Slider({
        Title = "Auto Range",
        Value = { Min = 10, Max = 150, Default = 70, Rounding = 1 },
        Callback = function(v) murder.autoRange = tonumber(v) or 70 end
    })
    knifeThrowSection:Toggle({
        Title = "Wall Check",
        Value = true,
        Callback = function(v) murder.wallCheck = not not v end
    })
    knifeThrowSection:Toggle({
        Title = "Predict Movement",
        Value = true,
        Callback = function(v) murder.predict = not not v end
    })
    knifeThrowSection:Slider({
        Title = "Lead %",
        Value = { Min = 0, Max = 100, Default = 100, Rounding = 1 },
        Callback = function(v) murder.lead = tonumber(v) or 100 end
    })
    knifeThrowSection:Toggle({
        Title = "Sticky Target",
        Value = true,
        Callback = function(v) murder.sticky = not not v end
    })
    knifeThrowSection:Toggle({
        Title = "Target Marker",
        Value = true,
        Callback = function(v) murder.targetMarker = not not v end
    })

    local tracersSection = MurdererTab:Section({ Title = "Knife Tracers", Icon = "spline", Opened = true })
    tracersSection:Toggle({
        Title = "Knife Tracers",
        Value = false,
        Callback = function(v) murder.tracers = not not v end
    })

    do
    local FarmTab = Window:Tab({ Title = "Farm", Icon = "coins" })
    local PFx = Hub.PF
    local function setP(p, text) pcall(function() p:SetDesc(tostring(text)) end) end

    -- ---------- Stats / Farm / Server Hop ----------
    local cStats = FarmTab:Section({ Title = "Stats", Icon = "chart-bar", Opened = true })
    local pSession = cStats:Paragraph({ Title = "Session", Desc = "0" })
    local pTotal = cStats:Paragraph({ Title = "Total", Desc = "0" })
    local pStatus = cStats:Paragraph({ Title = "Status", Desc = "Off" })

    local cFarm = FarmTab:Section({ Title = "Farm", Icon = "coins", Opened = true })
    cFarm:Dropdown({ Title = "Farm Method", Values = { "Under", "Teleport", "Fast" }, Value = "Under", Callback = function(v) PFx.cfg.method = v end })
    cFarm:Slider({ Title = "Farm Speed", Value = { Min = 8, Max = 22, Default = 21, Rounding = 1 }, Callback = function(v) PFx.cfg.speed = tonumber(v) or 21 end })
    cFarm:Slider({ Title = "Teleport Speed", Value = { Min = 10, Max = 26, Default = 25, Rounding = 1 }, Callback = function(v) PFx.cfg.tpSpeed = tonumber(v) or 25 end })
    cFarm:Slider({ Title = "Fast Speed", Value = { Min = 8, Max = 24, Default = 24, Rounding = 1 }, Callback = function(v) PFx.cfg.fastSpeed = tonumber(v) or 24 end })
    cFarm:Toggle({ Title = "Auto Farm", Value = false, Callback = function(v) PFx.setEnabled(v) end })
    cFarm:Toggle({ Title = "Auto Rejoin on Kick", Value = true, Callback = function(v) PFx.cfg.rejoin = not not v end })
    cFarm:Toggle({ Title = "Pick Up Gun", Value = true, Callback = function(v) PFx.cfg.pickGun = not not v end })
    cFarm:Toggle({ Title = "Shoot Murderer on full bag", Value = true, Callback = function(v) PFx.cfg.shootOnFull = not not v end })
    cFarm:Toggle({ Title = "Auto-Respawn on full bag", Value = false, Callback = function(v) PFx.cfg.respawnOnFull = not not v end })
    cFarm:Toggle({ Title = "Avoid Murderer", Value = false, Callback = function(v) PFx.cfg.avoidMurder = not not v end })
    cFarm:Toggle({ Title = "Kill all on full bag (murder role)", Value = false, Callback = function(v) PFx.cfg.killOnFull = not not v end })
    cFarm:Toggle({ Title = "Black Screen", Value = false, Callback = function(v) Hub.Port.setBlackScreen(not not v) end })
    cFarm:Toggle({ Title = "Disable 3D Rendering", Value = false, Callback = function(v) Hub.Port.set3D(not not v) end })

    local cHop = FarmTab:Section({ Title = "Server Hop", Icon = "server", Opened = true })
    cHop:Toggle({ Title = "Server Hop Low Players", Value = false, Callback = function(v) Hub.Port.farm.hop = not not v end })
    cHop:Slider({ Title = "Player Threshold", Value = { Min = 1, Max = 12, Default = 4, Rounding = 1 }, Callback = function(v) Hub.Port.farm.hopThreshold = tonumber(v) or 4 end })
    cHop:Slider({ Title = "Server Hop Timer (min)", Value = { Min = 1, Max = 60, Default = 15, Rounding = 1 }, Callback = function(v) Hub.Port.farm.hopMinutes = tonumber(v) or 15 end })
    cHop:Button({ Title = "Hop Now", Icon = "shuffle", Callback = function() Hub.Port.hopServer() end })

    -- ---------- Role ----------
    local rFarm = FarmTab:Section({ Title = "Role Farm", Icon = "users", Opened = true })
    local pRole = rFarm:Paragraph({ Title = "Role", Desc = "-" })
    local pRState = rFarm:Paragraph({ Title = "Status", Desc = "Off" })
    local pWins = rFarm:Paragraph({ Title = "Wins", Desc = "0" })
    local pKills = rFarm:Paragraph({ Title = "Kills", Desc = "0" })
    local pLevel = rFarm:Paragraph({ Title = "Level", Desc = "-" })
    local pPrestige = rFarm:Paragraph({ Title = "Prestige", Desc = "-" })
    rFarm:Toggle({ Title = "Innocent Win Farm", Value = false, Callback = function(v) PFx.role.on.inno = not not v end })
    rFarm:Toggle({ Title = "Sheriff Win Farm", Value = false, Callback = function(v) PFx.role.on.sheriff = not not v end })
    rFarm:Toggle({ Title = "Murderer Kill Farm", Value = false, Callback = function(v) PFx.role.on.murder = not not v end })
    rFarm:Toggle({ Title = "EXP Farm", Value = false, Callback = function(v) PFx.role.on.exp = not not v end })
    rFarm:Toggle({ Title = "Auto Prestige", Value = false, Callback = function(v) PFx.prestige.on = not not v end })

    -- ---------- Boxes ----------
    local bSec = FarmTab:Section({ Title = "Boxes", Icon = "package", Opened = true })
    local pOpened = bSec:Paragraph({ Title = "Opened", Desc = "0" })
    local pBState = bSec:Paragraph({ Title = "Status", Desc = "Off" })
    local pBal = bSec:Paragraph({ Title = "Balance", Desc = "-" })
    local pDrop = bSec:Paragraph({ Title = "Last Drop", Desc = "-" })
    local boxIds = {}
    PFx.objs.boxDrop = bSec:Dropdown({ Title = "Box", Values = { "Loading…" }, Value = "Loading…", Callback = function(v)
        PFx.boxes.id = boxIds[v] or ""
    end })
    local PAY = { ["Auto"] = "Auto", ["Halloween Key"] = "HalloweenKey2026", ["Candies"] = "Candies2026", ["Coins"] = "Coins", ["Key"] = "Key" }
    bSec:Dropdown({ Title = "Pay With", Values = { "Auto", "Halloween Key", "Candies", "Coins", "Key" }, Value = "Auto", Callback = function(v) PFx.boxes.cur = PAY[v] or "Auto" end })
    bSec:Slider({ Title = "Open Delay", Value = { Min = 0.5, Max = 10, Default = 1, Rounding = 1 }, Callback = function(v) PFx.boxes.delay = tonumber(v) or 1 end })
    bSec:Toggle({ Title = "Show Animation", Value = false, Callback = function(v) PFx.boxes.anim = not not v end })
    bSec:Toggle({ Title = "Auto Open", Value = false, Callback = function(v) PFx.boxes.on = not not v end })
    bSec:Button({ Title = "Open Once", Icon = "package-open", Callback = function()
        task.spawn(function() if not PFx.boxes.busy then PFx.boxes.busy = true pcall(PFx.openBox) PFx.boxes.busy = false end end)
    end })

    -- обновление статистики
    task.spawn(function()
        local lastCatalog = 0
        while not Hub.unloaded do
            task.wait(0.5)
            pcall(function()
                setP(pSession, PFx.state.session)
                setP(pTotal, PFx.state.total)
                setP(pStatus, PFx.status())
                local R, P, B = PFx.role, PFx.prestige, PFx.boxes
                setP(pRole, R.role or "-")
                setP(pRState, R.state)
                setP(pWins, R.wins)
                setP(pKills, R.kills)
                setP(pLevel, P.level or "-")
                setP(pPrestige, P.pres or "-")
                setP(pOpened, B.opened)
                setP(pBState, B.state)
                setP(pDrop, B.lastName)
                local bal = {}
                for _, c in ipairs({ "HalloweenKey2026", "Candies2026", "Coins", "Key" }) do
                    local v = PFx.boxBalance(c)
                    if v > 0 then table.insert(bal, (PFx.boxLabel[c] or c) .. ": " .. v) end
                end
                setP(pBal, #bal > 0 and table.concat(bal, " | ") or "0")
                if next(boxIds) == nil and os.clock() - lastCatalog > 3 then
                    lastCatalog = os.clock()
                    local list = PFx.boxCatalog()
                    if #list > 0 then
                        local names = {}
                        for _, b in ipairs(list) do
                            local label = b.name
                            if boxIds[label] then label = label .. " (" .. b.id .. ")" end
                            boxIds[label] = b.id
                            table.insert(names, label)
                        end
                        PFx.objs.boxDrop:Refresh(names)
                        PFx.objs.boxDrop:Select(names[1])
                        PFx.boxes.id = boxIds[names[1]]
                    end
                end
            end)
        end
    end)

    end

    local VisualsTab = Window:Tab({ Title = "Visuals", Icon = "eye" })

    local espSection = VisualsTab:Section({ Title = "ESP Settings", Icon = "scan-eye", Opened = true })
    espSection:Toggle({ Title = "Player ESP", Value = false, Callback = function(v) Hub.Port.esp.on = not not v end })
    espSection:Dropdown({ Title = "Style ESP", Values = { "Filled", "Outline" }, Value = "Filled", Callback = function(v) Hub.Port.esp.style = v end })
    espSection:Colorpicker({ Title = "Player ESP Color", Default = Color3.fromRGB(255, 0, 0), Callback = function(v) Hub.Port.esp.color = v end })
    espSection:Toggle({ Title = "Tracers ESP", Value = false, Callback = function(v) Hub.Port.esp.line = not not v end })
    espSection:Toggle({ Title = "Nametag ESP", Value = false, Callback = function(v) Hub.Port.esp.name = not not v end })
    espSection:Toggle({ Title = "Gun ESP", Value = false, Callback = function(v) Hub.Port.esp.gun = not not v end })
    espSection:Toggle({ Title = "Coin ESP", Value = false, Callback = function(v) Hub.Port.esp.coin = not not v end })
    espSection:Toggle({ Title = "360 ESP", Value = false, Callback = function(v) Hub.Port.esp.around = not not v end })
    espSection:Toggle({ Title = "Sheriff ESP", Value = false, Callback = function(v) Hub.Port.esp.sheriff = not not v end })
    espSection:Toggle({ Title = "Murderer ESP", Value = false, Callback = function(v) Hub.Port.esp.murderer = not not v end })
    espSection:Toggle({ Title = "Box ESP", Value = false, Callback = function(v) Hub.Port.esp.box = not not v end })
    

    local tracerSection = VisualsTab:Section({ Title = "Bullet Tracer", Icon = "zap", Opened = true })
    tracerSection:Toggle({ Title = "Bullet Tracer", Value = false, Callback = function(v) Hub.Port.cfg.bulletTracer = not not v end })
    tracerSection:Colorpicker({ Title = "Tracer Color", Default = Color3.fromRGB(255, 55, 75), Callback = function(v) Hub.Port.cfg.tracerColor = v end })
    tracerSection:Slider({ Title = "Tracer Duration", Value = { Min = 0.1, Max = 3, Default = 0.5, Rounding = 0.1 }, Callback = function(v) Hub.Port.cfg.tracerDur = tonumber(v) or 0.5 end })

    local xraySection = VisualsTab:Section({ Title = "X-Ray", Icon = "scan", Opened = true })
    xraySection:Toggle({ Title = "X-Ray (Wall Transparency)", Value = false, Callback = function(v) toggleXray(not not v) end })
    xraySection:Keybind({ Title = "X-Ray Keybind", Value = "V", Callback = function() toggleXray(not PlayerState.XrayEnabled) end })

    local shaderSection = VisualsTab:Section({ Title = "Shaders & Lighting", Icon = "sun", Opened = true })
    shaderSection:Dropdown({
        Title = "Shader Preset",
        Values = { "Default", "RTX Reflection", "Realistic", "Deep", "Cinematic", "Soft" },
        Value = "Default",
        Callback = function(v) Hub.Port.setShader(v) end
    })


    local weatherSection = VisualsTab:Section({ Title = "Weather", Icon = "cloud-snow", Opened = true })
    weatherSection:Toggle({ Title = "Snow", Value = false, Callback = function(v) Hub.Port.weather.snow = not not v Hub.Port.updateWeather() end })
    weatherSection:Dropdown({ Title = "Snow Density", Values = { "Low", "Medium", "High" }, Value = "Medium", Callback = function(v) Hub.Port.weather.density = v Hub.Port.updateWeather() end })
    weatherSection:Toggle({ Title = "Fog", Value = false, Callback = function(v) Hub.Port.weather.fog = not not v Hub.Port.updateWeather() end })
    weatherSection:Colorpicker({ Title = "Fog Color", Default = Color3.fromRGB(188, 194, 204), Callback = function(v) Hub.Port.weather.fogColor = v Hub.Port.updateWeather() end })
    weatherSection:Dropdown({ Title = "Fog Density", Values = { "Low", "Medium", "High" }, Value = "Medium", Callback = function(v) Hub.Port.weather.fogDensity = v Hub.Port.updateWeather() end })
    
    do
    local skinSection = VisualsTab:Section({ Title = "SkinChanger Visual", Icon = "palette", Opened = true })
    local skinStatus = skinSection:Paragraph({ Title = "Status", Desc = "Visual only other players won't see it" })
    Hub.Skin.status = function(text)
        text = tostring(text)
        print("[Serva SkinChanger] " .. text)
        local ok = pcall(function() skinStatus:SetDesc(text) end)
        if not ok then pcall(function() skinStatus:SetTitle("Status: " .. text) end) end
    end
    skinSection:Button({ Title = "Unlock All Skins (Visual)", Icon = "unlock", Callback = function() Hub.Skin.unlockAll() end })
    local skinInput = skinSection:Input({ Title = "Search Skin", Placeholder = "Enter Name...", Callback = function(v) Hub.Skin.query = tostring(v or "") end })
    skinSection:Dropdown({ Title = "Weapon Type", Values = { "Any", "Knife", "Gun" }, Value = "Any", Callback = function(v) Hub.Skin.kind = v end })
    skinSection:Button({ Title = "Apply Skin", Icon = "sword", Callback = function()
        local q = Hub.Skin.query
        pcall(function() if skinInput and type(skinInput.Value) == "string" and skinInput.Value ~= "" then q = skinInput.Value end end)
        Hub.Skin.unlockByName(q, Hub.Skin.kind or "Any")
    end })

    end
    local PlayerTab = Window:Tab({ Title = "Player", Icon = "user" })

    local moveSection = PlayerTab:Section({ Title = "Movement", Icon = "move", Opened = true })
    
    moveSection:Slider({ Title = "WalkSpeed", Value = { Min = 16, Max = 500, Default = 16, Rounding = 1 }, Callback = function(v) 
        local h = getHum()
        if h then h.WalkSpeed = v end
    end })
    
    moveSection:Slider({ Title = "JumpPower", Value = { Min = 50, Max = 500, Default = 50, Rounding = 1 }, Callback = function(v) 
        local h = getHum()
        if h then h.JumpPower = v end
    end })
    
    moveSection:Toggle({ Title = "Infinite Jump", Value = false, Callback = toggleInfJump })
    
    moveSection:Toggle({ Title = "Speed Glitch", Value = false, Callback = function(v) 
        Hub.SpeedGlitchEnabled = v
    end })
    
    moveSection:Slider({ Title = "Speed Glitch Power", Value = { Min = 1, Max = 5, Default = 2, Rounding = 1 }, Callback = function(v) 
        Hub.SpeedGlitchPower = v
    end })

    moveSection:Toggle({ Title = "Bomb Jump", Value = false, Callback = toggleBombJump })
    moveSection:Keybind({ Title = "Bomb Jump Keybind", Value = "B", Callback = function()
        bombJumpAuto()
    end })
    
    moveSection:Toggle({ Title = "Noclip", Value = false, Callback = toggleNoclip })
    moveSection:Keybind({ Title = "Noclip Keybind", Value = "N", Callback = function() 
        toggleNoclip(not PlayerState.NoclipEnabled)
    end })

    Hub.SpeedGlitchEnabled = false
    Hub.SpeedGlitchPower = 2
    bind(RunService.Heartbeat:Connect(function(dt)
        if not Hub.SpeedGlitchEnabled then return end
        local char = LP.Character
        local hum = getHum()
        local root = getRoot()
        if char and hum and root and hum.MoveDirection.Magnitude > 0 and hum.FloorMaterial == Enum.Material.Air then
            root.CFrame = root.CFrame + hum.MoveDirection * Hub.SpeedGlitchPower * 15 * dt
            local vel = root.AssemblyLinearVelocity
            if vel.Y < 0 then
                root.AssemblyLinearVelocity = Vector3.new(vel.X, vel.Y * 0.97, vel.Z)
            end
        end
    end))

    local flySection = PlayerTab:Section({ Title = "Fly", Icon = "plane", Opened = true })
    flySection:Toggle({ Title = "Fly", Value = false, Callback = toggleFly })
    flySection:Slider({ Title = "Fly Speed", Value = { Min = 10, Max = 200, Default = 50, Rounding = 1 }, Callback = function(v) 
        PlayerState.FlySpeed = v
    end })
    flySection:Keybind({ Title = "Fly Keybind", Value = "F", Callback = function() 
        toggleFly(not PlayerState.FlyEnabled)
    end })

    local noclipCamSection = PlayerTab:Section({ Title = "No Clip Camera", Icon = "camera", Opened = true })
    noclipCamSection:Toggle({
        Title = "No Clip Camera",
        Value = false,
        Callback = toggleNoclipCamera
    })

    local antiAimSection = PlayerTab:Section({ Title = "Dodge Settings", Icon = "shield-off", Opened = true })
    antiAimSection:Toggle({
        Title = "Dodge Settings",
        Value = false,
        Callback = function(v)
            aaState.on = not not v
            PlayerState.AntiAimEnabled = not not v
            if not v then aaRestoreFake() end
        end
    })
    antiAimSection:Dropdown({
        Title = "Desyns Type",
        Values = { "Desync", "Prediction" },
        Value = "Desync",
        Callback = function(v)
            aaState.mode = v
            aaRestoreFake()
        end
    })
    antiAimSection:Dropdown({
        Title = "Direction",
        Values = { "Random", "Back", "Sides" },
        Value = "Random",
        Callback = function(v)
            aaState.dir = v
        end
    })
    antiAimSection:Toggle({
        Title = "Wallbang",
        Value = false,
        Callback = function(v) shootState.wallbang = not not v end
    })
    antiAimSection:Toggle({
        Title = "Auto Shoot Murder",
        Value = false,
        Callback = function(v) shootState.autoShoot = not not v end
    })
    antiAimSection:Toggle({
        Title = "Auto Fling Sheriff",
        Value = false,
        Callback = function(v) shootState.flingSheriff = not not v end
    })
    antiAimSection:Dropdown({
        Title = "Shot Timing",
        Values = { "Accurate", "Instant" },
        Value = "Instant",
        Callback = function(v) shootState.timing = v end
    })
    antiAimSection:Paragraph({
        Title = "Anti-Aim",
        Desc = "Desync moves your server-side body, Prediction strafes away from the Sheriff."
    })

    local antiCoinSection = PlayerTab:Section({ Title = "Anti Coin", Icon = "coins", Opened = true })
    antiCoinSection:Toggle({
        Title = "Anti Coin",
        Value = false,
        Callback = function(v)
            PlayerState.AntiCoinEnabled = not not v
            if not PlayerState.AntiCoinEnabled then
                for part, original in pairs(Hub.AC.state.coins) do
                    if part.Parent then pcall(function() part.CanTouch = original end) end
                end
                table.clear(Hub.AC.state.coins)
                for part, original in pairs(Hub.AC.state.characterParts) do
                    if part.Parent then pcall(function() part.CanTouch = original end) end
                end
                table.clear(Hub.AC.state.characterParts)
                Hub.AC.state.strict = false
            else
                pcall(Hub.AC.scan)
                if Hub.AC.state.strict then pcall(Hub.AC.block) end
            end
        end
    })
    antiCoinSection:Paragraph({
        Title = "Anti Coin",
        Desc = "Prevents coins from being collected."
    })

    local gravitySection = PlayerTab:Section({ Title = "Gravity", Icon = "arrow-down", Opened = true })
    gravitySection:Toggle({
        Title = "Gravity",
        Value = false,
        Callback = function(v) toggleGravity(v) end
    })
    gravitySection:Slider({
        Title = "Gravity Value",
        Value = { Min = 5, Max = 400, Default = 196, Rounding = 1 },
        Callback = function(v)
            grav.value = tonumber(v) or 196
            PlayerState.GravityValue = grav.value
            if grav.on then
                WS.Gravity = grav.value
                grav.applied = true
            end
        end
    })

    local hipSection = PlayerTab:Section({ Title = "Hip Height", Icon = "ruler", Opened = true })
    hipSection:Toggle({
        Title = "Hip Height",
        Value = false,
        Callback = function(v) toggleHipHeight(v) end
    })
    hipSection:Slider({
        Title = "Hip Height Value",
        Value = { Min = 0, Max = 30, Default = 2, Rounding = 0.1 },
        Callback = function(v)
            hip.value = tonumber(v) or 2
            PlayerState.HipHeightValue = hip.value
            if hip.on then applyHipHeight() end
        end
    })

    local xrayPlayerSection = PlayerTab:Section({ Title = "X-Ray", Icon = "scan", Opened = true })
    xrayPlayerSection:Toggle({
        Title = "X-Ray (Wall Transparency)",
        Value = false,
        Callback = toggleXray
    })
    xrayPlayerSection:Slider({
        Title = "X-Ray Strength",
        Value = { Min = 10, Max = 100, Default = 70, Rounding = 1 },
        Callback = function(v)
            PlayerState.XrayStrength = v / 100
            if PlayerState.XrayEnabled then xrayRefresh() end
        end
    })
    xrayPlayerSection:Keybind({
        Title = "X-Ray Keybind",
        Value = "V",
        Callback = function()
            toggleXray(not PlayerState.XrayEnabled)
        end
    })

    local wallHopSection = PlayerTab:Section({ Title = "Wall Hop", Icon = "arrow-up-from-line", Opened = true })
    wallHopSection:Toggle({
        Title = "Wall Hop",
        Value = false,
        Callback = toggleWallHop
    })
    wallHopSection:Dropdown({
        Title = "Hop Mode",
        Values = { "Press", "Hold" },
        Value = "Press",
        Callback = function(v)
            if v ~= "Press" and v ~= "Hold" then return end
            PlayerState.WallHopMode = v
            wallhop.mode = v
        end
    })
    wallHopSection:Slider({
        Title = "Flick Angle",
        Value = { Min = 30, Max = 180, Default = 90, Rounding = 1 },
        Callback = function(v)
            PlayerState.WallHopAngle = v
            wallhop.angle = v
        end
    })
    wallHopSection:Toggle({
        Title = "Camera Flick",
        Value = false,
        Callback = function(v)
            PlayerState.WallHopCamFlick = not not v
            wallhop.camFlick = not not v
        end
    })

    local extrasSection = PlayerTab:Section({ Title = "Extras", Icon = "sparkles", Opened = true })
    
    extrasSection:Toggle({ Title = "Spinbot", Value = false, Callback = toggleSpinbot })
    extrasSection:Slider({ Title = "Spin Speed", Value = { Min = 1, Max = 10, Default = 3, Rounding = 1 }, Callback = function(v) 
        PlayerState.SpinbotSpeed = v
    end })
    
    extrasSection:Toggle({ Title = "Invisibility", Value = false, Callback = toggleInvisibility })
    extrasSection:Toggle({ Title = "Anti-Fling", Value = false, Callback = toggleAntiFling })

    local AnimsTab = Window:Tab({ Title = "Animations", Icon = "play" })
    local emotesSection = AnimsTab:Section({ Title = "Custom Emotes", Icon = "smile", Opened = true })
    
    Hub.Port.objs.emoteInput = emotesSection:Input({ Title = "Paste Emote ID", Placeholder = "rbxassetid://...", Callback = function(v) Hub.Port.emoteInput = tostring(v or "") end })

    emotesSection:Button({ Title = "Save Emote", Icon = "plus", Callback = function() Hub.Port.addEmote(Hub.Port.emoteInput) end })

    Hub.Port.objs.emoteDrop = emotesSection:Dropdown({ Title = "Select Emote", Values = { "None" }, Value = "None", Callback = function(v) Hub.Port.selectEmote(v) end })
    
    emotesSection:Button({ Title = "Play Emote", Icon = "play", Callback = function() 
        Hub.Port.playEmote(Hub.Port.selectedEmote)
    end })
    
    emotesSection:Button({ Title = "Stop Emote", Icon = "square", Callback = function() 
        Hub.Port.stopEmote() 
    end })
    
    emotesSection:Slider({ Title = "Dance Speed", Value = { Min = 0.1, Max = 3, Default = 1, Rounding = 0.1 }, Callback = function(v) Hub.Port.setEmoteSpeed(tonumber(v) or 1) end })
    
    local itemsSection = AnimsTab:Section({ Title = "Inventory Items", Icon = "package", Opened = true })
    
    itemsSection:Button({ Title = "Load My Items", Icon = "download", Callback = function() Hub.Port.syncItems() end })
    Hub.Port.objs.itemDrop = itemsSection:Dropdown({ Title = "Choose Item", Values = { "(No items found)" }, Value = "(No items found)", Callback = function(v) Hub.Port.itemSel = v end })
    itemsSection:Button({ Title = "Equip In Hand", Icon = "hand", Callback = function() Hub.Port.equipItem(Hub.Port.itemSel) end })
    
    local glitchSection = AnimsTab:Section({ Title = "Glitch Effects", Icon = "brick-wall", Opened = true })
    
    glitchSection:Dropdown({ Title = "Select Effect", Values = { "Fake Dead", "Wall Phase" }, Value = "Fake Dead", Callback = function(v) Hub.Port.setEffect(v) end })
    glitchSection:Button({ Title = "Activate Effect", Icon = "check", Callback = function() Hub.Port.activateEffect() end })
    glitchSection:Keybind({ Title = "Effect Hotkey", Value = "G", Callback = function() Hub.Port.activateEffect() end })
    glitchSection:Toggle({ Title = "Show on Screen Button", Value = false, Callback = function(v) Hub.Port.setButton("Effect", "Effect", v, function() Hub.Port.activateEffect() end) end })
    
    local glitchSection = AnimsTab:Section({ Title = "Wall Glitch", Icon = "brick-wall", Opened = true })
    glitchSection:Keybind({ Title = "Wall Glitch Keybind", Value = "H", Callback = function() Hub.Port.wallGlitch() end })
    glitchSection:Toggle({ Title = "Wall Glitch Button", Value = false, Callback = function(v) Hub.Port.setButton("WallGlitch", "Wall Glitch", v, function() Hub.Port.wallGlitch() end) end })

    
    local RadioTab = Window:Tab({ Title = "Radio", Icon = "music" })
    local radioPlaySection = RadioTab:Section({ Title = "Radio Settings", Icon = "audio-lines", Opened = true })
    radioPlaySection:Input({ Title = "Audio ID", Placeholder = "Enter a Roblox audio ID", Callback = function(v) Hub.Port.radio.id = tostring(v or "") end })
    
    radioPlaySection:Button({ Title = "Play Radio", Icon = "play", Callback = function() Hub.Port.playRadio() end })
    radioPlaySection:Button({ Title = "Stop Radio", Icon = "square", Callback = function() Hub.Port.stopRadio() end })
    RadioTab:Paragraph({ Title = "Local Radio", Desc = "You only hear your own music", Image = "radio", ImageSize = 34 })

    local radioSettingsSection = RadioTab:Section({ Title = "Audio Settings", Icon = "sliders-horizontal", Opened = true })
    radioSettingsSection:Slider({ Title = "Local Volume", Value = { Min = 0, Max = 100, Default = 50, Rounding = 1 }, Callback = function(v) Hub.Port.setRadioVolume(tonumber(v) or 50) end })
    radioSettingsSection:Toggle({ Title = "Loop Local Radio", Value = false, Callback = function(v) Hub.Port.setRadioLoop(not not v) end })
    radioSettingsSection:Toggle({ Title = "Mute Other Players' Radios", Value = false, Callback = function(v) Hub.Port.muteOthers(v) end })

   
    local TeleportsTab = Window:Tab({ Title = "Teleports", Icon = "map-pin" })
    local tpPlayersSection = TeleportsTab:Section({ Title = "Players", Icon = "users", Opened = true })
    tpPlayersSection:Button({ Title = "Teleport to Murderer", Icon = "", Callback = function() Hub.Port.tpRole("Murderer") end })
    tpPlayersSection:Button({ Title = "Teleport to Sheriff", Icon = "", Callback = function() Hub.Port.tpRole("Sheriff") end })
    Hub.Port.objs.tpDrop = tpPlayersSection:Dropdown({ Title = "Teleport to Selected Players", Values = { "" }, Value = "Select...", Callback = function(v) Hub.Port.tpPlayer(v) end })
    tpPlayersSection:Button({ Title = "Refresh Player List", Icon = "", Callback = function() Hub.Port.refreshPlayerDrops() end })

    local tpLocationsSection = TeleportsTab:Section({ Title = "Locations", Icon = "map", Opened = true })
    tpLocationsSection:Button({ Title = "Teleport to Gun", Icon = "", Callback = function() Hub.Port.tpGun() end })
    tpLocationsSection:Button({ Title = "Teleport to Safezone", Icon = "", Callback = function() Hub.Port.tpSafe() end })
    tpLocationsSection:Button({ Title = "Teleport to Lobby", Icon = "", Callback = function() Hub.Port.tpLobby() end })
    tpLocationsSection:Button({ Title = "Teleport to Map", Icon = "", Callback = function() Hub.Port.tpArena() end })

    local MiscTab = Window:Tab({ Title = "Misc", Icon = "wrench" })
    local crosshairSection = MiscTab:Section({ Title = "Crosshair Settings", Icon = "crosshair", Opened = true })
    crosshairSection:Toggle({ Title = "Show Crosshair", Value = false, Callback = function(v) Hub.Port.crosshair.on = not not v Hub.Port.setCrosshair() end })
    crosshairSection:Dropdown({ 
    Title = "Crosshair Style", 
    Values = { "plus", "square", "circle", "dot", "dots" },
    Value = "plus", 
    Callback = function(v) Hub.Port.setCrosshairStyle(v) end 
})
    crosshairSection:Dropdown({ Title = "Crosshair Visibility", Values = { "Shiftlock / First Person", "Always" }, Value = "Shiftlock / First Person", Callback = function(v) Hub.Port.crosshair.visibility = v end })
    crosshairSection:Slider({ Title = "Crosshair Size", Value = { Min = 16, Max = 64, Default = 30, Rounding = 1 }, Callback = function(v) Hub.Port.crosshair.size = tonumber(v) or 30 Hub.Port.setCrosshair() end })
    crosshairSection:Toggle({ Title = "RGB Crosshair", Value = false, Callback = function(v) Hub.Port.crosshair.rgb = not not v end })
    crosshairSection:Colorpicker({ Title = "Crosshair Color", Default = Color3.fromRGB(255, 255, 255), Callback = function(v) Hub.Port.crosshair.color = v end })
    crosshairSection:Input({ 
    Title = "Custom Cursor Name",
    Callback = function(v) 
        if v and v ~= "" then
            
            Hub.Port.crosshair.customText = v
            
            Hub.Port.setCrosshairStyle("custom") 
        end
    end 
})

    local miscButtonsSection = MiscTab:Section({ Title = "Mobile Buttons", Icon = "layout-grid", Opened = true })
    miscButtonsSection:Toggle({ Title = "Mobile Quick Menu", Value = false, Callback = function(v) Hub.Port.setQuickMenu(v) end })
    miscButtonsSection:Toggle({ Title = "Get Gun Button", Value = false, Callback = function(v) Hub.Port.setButton("GetGun", "Get Gun", v, Hub.Port.getGun) end })
    miscButtonsSection:Toggle({ Title = "Bomb Jump Button", Value = false, Callback = function(v) Hub.Port.setButton("BombJump", "Bomb", v, function() bombJumpAuto() end) end })
    miscButtonsSection:Toggle({ Title = "XRay Button", Value = false, Callback = function(v) Hub.Port.setButton("XRay", "XRay", v, function() toggleXray(not PlayerState.XrayEnabled) end) end })
    miscButtonsSection:Toggle({ Title = "Aimlock Button", Value = false, Callback = function(v) Hub.Port.setButton("Aimlock", "Aimlock", v, function() Hub.Port.cfg.aimActive = not Hub.Port.cfg.aimActive end) end })
    miscButtonsSection:Toggle({ Title = "Fly Button", Value = false, Callback = function(v) Hub.Port.setButton("Fly", "Fly", v, function() toggleFly(not PlayerState.FlyEnabled) end) end })
    miscButtonsSection:Toggle({ Title = "Noclip Button", Value = false, Callback = function(v) Hub.Port.setButton("Noclip", "Noclip", v, function() toggleNoclip(not PlayerState.NoclipEnabled) end) end })
    miscButtonsSection:Toggle({ Title = "Throw Knife Button", Value = false, Callback = function(v) Hub.Port.setButton("Throw", "Throw", v, function() local t = getRoot() and murPickTarget(getRoot()) local r = t and t.Character and t.Character:FindFirstChild("HumanoidRootPart") if r then murThrowAt(r) end end) end })

    local miscUtilSection = MiscTab:Section({ Title = "Utilities", Icon = "wrench", Opened = true })
    miscUtilSection:Keybind({ Title = "Get Gun Keybind", Value = "J", Callback = function() Hub.Port.getGun() end })
    miscUtilSection:Keybind({ Title = "Bomb Jump Keybind", Value = "B", Callback = function()
        bombJumpAuto()
    end })
    miscUtilSection:Toggle({ Title = "Instant Auto Take Gun", Value = false, Callback = function(v) Hub.Port.instantGun = not not v end })
    miscUtilSection:Toggle({ Title = "Anti Kick", Value = false, Callback = function(v) Hub.Port.cfg.antiKick = not not v end })

    local miscPlayersSection = MiscTab:Section({ Title = "Other Players", Icon = "users", Opened = true })
    Hub.Port.objs.flingDrop = miscPlayersSection:Dropdown({ Title = "Select Player", Values = { "(No other players)" }, Value = "(No other players)", Callback = function(v) Hub.Port.flingTarget = v end })
    miscPlayersSection:Button({ Title = "Fling Selected Player", Icon = "wind", Callback = function() Hub.Port.flingByName(Hub.Port.flingTarget) end })
    miscPlayersSection:Button({ Title = "Fling All Players", Icon = "wind", Callback = function() Hub.Port.flingAll() end })

    Window:Divider()

    local SettingsTab = Window:Tab({ Title = "Settings", Icon = "settings" })
    local miscSection = SettingsTab:Section({ Title = "Misc", Icon = "shield" })
    miscSection:Toggle({ Title = "Anti AFK", Value = Settings.AntiAFK, Callback = function(v) setSetting("AntiAFK", v) end })

    local perfSection = SettingsTab:Section({ Title = "Performance", Icon = "activity" })
    perfSection:Toggle({ Title = "Hide Players", Value = Settings.HidePlayers, Callback = function(v) setSetting("HidePlayers", v) end })
    perfSection:Slider({ Title = "FPS Cap", Value = { Min = 15, Max = 240, Default = 60, Rounding = 5 }, Callback = function(v) setSetting("FPSCap", v) end })
    perfSection:Toggle({ Title = "Anti Lag", Value = Settings.AntiLag, Callback = function(v) setSetting("AntiLag", v) end })

    local uiSection = SettingsTab:Section({ Title = "UI Settings", Icon = "monitor" })
    uiSection:Toggle({
        Title = "Screen Stretch",
        Value = Settings.ScreenStretch,
        Callback = function(v)
            setSetting("ScreenStretch", v)
            if v then
                if getgenv().Resolution then getgenv().Resolution[".gg/scripters"] = 0.65 end
            else
                if getgenv().Resolution then getgenv().Resolution[".gg/scripters"] = 1.0 end
            end
        end
    })
    uiSection:Paragraph({ Title = "Minimum Transparency", Desc = "You can set background image transparency from 0 minimum to 1 maximum" })
    uiSection:Input({
        Title = "Background Transparency",
        Placeholder = "Enter number 0 - 1...",
        Value = "0.6",
        Callback = function(text)
            local num = tonumber(text)
            if num then
                num = math.clamp(num, 0, 1)
                pcall(function() Window:SetBackgroundImageTransparency(num) end)
                pcall(function()
                    for _, v in pairs(Window.Gui:GetDescendants()) do
                        if v:IsA("ImageLabel") and v.Name:lower():find("background") then
                            v.ImageTransparency = num
                        end
                    end
                end)
            end
        end
    })

    local bgDict = {
        ["Default"] = "rbxassetid://107389565688225",
        ["Main"] = "rbxassetid://116737345570479",
        ["Furina"] = "rbxassetid://132218816814577",
    }

    uiSection:Dropdown({
        Title = "Select Background",
        Values = {"Default", "Main", "Furina"},
        Value = "Default",
        Callback = function(opt)
            if bgDict[opt] then
                pcall(function() Window:SetBackgroundImage(bgDict[opt]) end)
            end
        end
    })

    uiSection:Input({
        Title = "Background ID / URL",
        Placeholder = "rbxassetid://1234567890",
        Callback = function(text)
            local val = tostring(text or "")
            if val:match("^rbxassetid://") or val:match("^https?://") or val:match("^%d+$") then
                if val:match("^%d+$") then val = "rbxassetid://" .. val end
                pcall(function() Window:SetBackgroundImage(val) end)
            end
        end
    })

    uiSection:Keybind({
        Title = "Toggle UI Keybind",
        Value = "H",
        Callback = function()
            pcall(function() Window:Toggle() end)
        end
    })

    uiSection:Button({ Title = "Toggle UI (Hide/Show)", Icon = "eye-off", Callback = function()
        pcall(function() Window:Toggle() end)
    end })

    local langSection = SettingsTab:Section({ Title = "Language", Icon = "globe" })
    local CurrentLanguage = "English"
    langSection:Dropdown({
        Title = "Select Language",
        Values = {"English", "Russian"},
        Value = "English",
        Callback = function(option) CurrentLanguage = option end
    })

    langSection:Button({
        Title = "Apply Language",
        Icon = "check",
        Callback = function()
            local t = {
                en = { info = "Information", settings = "Settings", sec_tg = "Telegram Channel", sec_changelog = "Changelog", sec_misc = "Misc", sec_perf = "Performance", sec_ui = "UI Settings", sec_lang = "Language", toast_title = "Success", toast_text = "Language Applied!" },
                ru = { info = "Информация", settings = "Настройки", sec_tg = "Телеграм", sec_changelog = "Обновления", sec_misc = "Разное", sec_perf = "Производительность", sec_ui = "Настройки UI", sec_lang = "Язык / Language", toast_title = "Успешно", toast_text = "Язык применен!" }
            }
            local dict = t[CurrentLanguage == "Russian" and "ru" or "en"]
            pcall(function() InfoTab:SetTitle(dict.info) end)
            pcall(function() SettingsTab:SetTitle(dict.settings) end)
            pcall(function() tgSection:SetTitle(dict.sec_tg) end)
            pcall(function() changelogSection:SetTitle(dict.sec_changelog) end)
            pcall(function() miscSection:SetTitle(dict.sec_misc) end)
            pcall(function() perfSection:SetTitle(dict.sec_perf) end)
            pcall(function() uiSection:SetTitle(dict.sec_ui) end)
            pcall(function() langSection:SetTitle(dict.sec_lang) end)
            WindUI:Notify({ Title = dict.toast_title, Content = dict.toast_text, Icon = "check", Duration = 3 })
        end
    })

    
    local configSection = SettingsTab:Section({ Title = "Configs", Icon = "folder-open" })
    local configManager = Window.ConfigManager
    local configName = "default"
    local selectedConfig = nil
    local autoLoadConfig = false
    local autoLoadName = "None"
    local autoLoadDropdown = nil
    local selectedConfigDropdown = nil

    local function sanitizeName(name)
        local s = tostring(name or ""):match("^%s*(.-)%s*$"):gsub("%.json$", ""):gsub("[^%w_%-]", "_"):gsub("_+", "_"):sub(1, 48)
        if s == "" then s = "default" end
        return s
    end

    local function getConfigList()
        local list = {}
        local seen = {}
        if not configManager or type(configManager.AllConfigs) ~= "function" then return list end
        local ok, res = pcall(function() return configManager:AllConfigs() end)
        if ok and type(res) == "table" then
            for k, v in pairs(res) do
                if type(v) ~= "string" then v = type(k) == "string" and k or nil end
                if v then
                    v = v:match("([^/\\]+)$") or v
                    local clean = sanitizeName(v)
                    if not seen[clean] then seen[clean] = true table.insert(list, clean) end
                end
            end
        end
        table.sort(list)
        return list
    end

    local function saveAutoLoadFile()
        if type(writefile) ~= "function" then return false end
        local path = type(configManager) == "table" and type(configManager.Path) == "string" and configManager.Path or "WindUI/ServaHub/config/"
        if not path:match("[/\\]$") then path = path .. "/" end
        local folder = path:match("^(.*)[/\\][^/\\]+$")
        if folder and type(isfolder) == "function" and not isfolder(folder) and type(makefolder) == "function" then pcall(makefolder, folder) end
        local autoPath = path .. "_autoload.txt"
        return pcall(writefile, autoPath, (autoLoadConfig and "1" or "0") .. "\n" .. (autoLoadConfig and sanitizeName(autoLoadName) or "default"))
    end

    local function loadAutoLoadSetting()
        autoLoadConfig = false
        autoLoadName = "default"
        if type(readfile) ~= "function" or type(isfile) ~= "function" then return end
        local path = type(configManager) == "table" and type(configManager.Path) == "string" and configManager.Path or "WindUI/ServaHub/config/"
        if not path:match("[/\\]$") then path = path .. "/" end
        local autoPath = path .. "_autoload.txt"
        if not isfile(autoPath) then return end
        local ok, txt = pcall(readfile, autoPath)
        if not ok or type(txt) ~= "string" then return end
        local on, name = txt:match("^%s*([01])%s*\r?\n%s*(.-)%s*$")
        if on and name then
            local cleanName = sanitizeName(name)
            if on == "1" and cleanName ~= "None" and cleanName ~= "Disabled" then
                autoLoadConfig = true
                autoLoadName = cleanName
            end
        end
    end

    local function syncAutoLoadDropdown()
        local list = {"None"}
        for _, v in ipairs(getConfigList()) do table.insert(list, v) end
        local currentVal = "None"
        if autoLoadConfig and table.find(list, sanitizeName(autoLoadName)) then currentVal = sanitizeName(autoLoadName)
        elseif autoLoadConfig then autoLoadConfig = false autoLoadName = "default" saveAutoLoadFile() end
        if autoLoadDropdown then
            pcall(function() autoLoadDropdown:Refresh(list) end)
            pcall(function() autoLoadDropdown:Select(currentVal) end)
        end
    end

    local function syncConfigDropdown(selectName)
        local list = getConfigList()
        local target = selectName or selectedConfig
        target = target and sanitizeName(target) or nil
        local isValid = false
        for _, v in ipairs(list) do if v == target then isValid = true break end end
        selectedConfig = isValid and target or list[1]
        if selectedConfigDropdown then
            pcall(function() selectedConfigDropdown:Refresh(list) end)
            pcall(function() selectedConfigDropdown:Select(selectedConfig) end)
        end
    end

    local function getOrCreateConfig(name)
        if not configManager or type(configManager.CreateConfig) ~= "function" then return nil end
        local ok, res = pcall(function() return configManager:CreateConfig(sanitizeName(name)) end)
        return ok and res or nil
    end

    local function saveConfigToDisk(configObj)
        if not configObj then return false, "Config manager is unavailable" end
        local ok, res = pcall(function() return configObj:Save() end)
        if ok and res ~= false then return true end
        if type(writefile) ~= "function" or type(configObj.Path) ~= "string" or type(configManager) ~= "table" or type(configManager.Parser) ~= "table" then
            return false, tostring(res)
        end
        if type(Window.PendingFlags) == "table" and type(configObj.Register) == "function" then
            for k, pendingFlag in pairs(Window.PendingFlags) do pcall(function() configObj:Register(k, pendingFlag) end) end
        end
        local data = { __version = tonumber(configObj.Version) or 1.2, __elements = {}, __autoload = configObj.AutoLoad == true, __custom = type(configObj.CustomData) == "table" and configObj.CustomData or {} }
        for k, element in pairs(configObj.Elements or {}) do
            local parser = type(element) == "table" and configManager.Parser[element.__type] or nil
            if parser and type(parser.Save) == "function" then
                local saveOk, saveRes = pcall(parser.Save, element)
                if saveOk and pcall(HttpService.JSONEncode, HttpService, saveRes) then data.__elements[tostring(k)] = saveRes end
            end
        end
        local encodeOk, encoded = pcall(HttpService.JSONEncode, HttpService, data)
        if not encodeOk then return false, tostring(encoded) end
        local writeOk, writeRes = pcall(writefile, configObj.Path, encoded)
        return writeOk, writeOk and nil or tostring(writeRes)
    end

    local function applyCustomData(configObj)
        if type(configObj) == "table" and type(configObj.CustomData) == "table" then end
    end

    loadAutoLoadSetting()

    configSection:Input({ Title = "Config Name", Value = "default", Placeholder = "default", Callback = function(text) configName = sanitizeName(text) end })

    selectedConfigDropdown = configSection:Dropdown({ Title = "Selected Config", Values = getConfigList(), Value = nil, AllowNone = true, Callback = function(opt) selectedConfig = opt and sanitizeName(opt) or nil end })

    local function refreshAutoLoadUI()
        local list = {"None"}
        for _, v in ipairs(getConfigList()) do table.insert(list, v) end
        local currentVal = autoLoadConfig and sanitizeName(autoLoadName) or "None"
        autoLoadDropdown = configSection:Dropdown({
            Title = "Auto Load Config", Values = list, Value = currentVal, AllowNone = false,
            Callback = function(opt)
                if type(opt) == "table" then opt = opt[1] or next(opt) end
                local s = tostring(opt or "None")
                if s == "None" or s == "Disabled" then autoLoadConfig = false autoLoadName = "default"
                else autoLoadConfig = true autoLoadName = sanitizeName(s) end
                if not saveAutoLoadFile() and autoLoadConfig then autoLoadConfig = false autoLoadName = "default" WindUI:Notify({ Title = "Config Error", Content = "Executor file storage is unavailable", Icon = "x", Duration = 2 }) end
            end
        })
    end

    refreshAutoLoadUI()

    configSection:Button({
        Title = "Save Config", Icon = "save",
        Callback = function()
            local cleanName = sanitizeName(configName)
            local configObj = getOrCreateConfig(cleanName)
            if type(configObj) == "table" then configObj.CustomData = configObj.CustomData or {} end
            local ok, err = saveConfigToDisk(configObj)
            if ok then
                selectedConfig = cleanName
                syncConfigDropdown(cleanName)
                syncAutoLoadDropdown()
                WindUI:Notify({ Title = "Config Saved", Content = cleanName, Icon = "check", Duration = 2 })
            else
                WindUI:Notify({ Title = "Config Error", Content = "Could not save: " .. tostring(err), Icon = "x", Duration = 3 })
            end
        end
    })

    configSection:Button({
        Title = "Load Selected Config", Icon = "upload",
        Callback = function()
            if not selectedConfig then WindUI:Notify({ Title = "Config Error", Content = "No config selected", Icon = "x", Duration = 2 }) return end
            local cleanName = sanitizeName(selectedConfig)
            local configObj = getOrCreateConfig(cleanName)
            local success, result = false, nil
            if configObj then success, result = pcall(function() return configObj:Load() end) end
            if success and result ~= false then applyCustomData(configObj) WindUI:Notify({ Title = "Config Loaded", Content = cleanName, Icon = "check", Duration = 2 })
            else WindUI:Notify({ Title = "Config Error", Content = "Could not load config", Icon = "x", Duration = 2 }) end
        end
    })

    configSection:Button({
        Title = "Delete Selected Config", Icon = "trash-2",
        Callback = function()
            if not selectedConfig then WindUI:Notify({ Title = "Config Error", Content = "No config selected", Icon = "x", Duration = 2 }) return end
            local cleanName = sanitizeName(selectedConfig)
            local configObj = getOrCreateConfig(cleanName)
            local isAutoLoad = autoLoadConfig and sanitizeName(autoLoadName) == cleanName
            local success, result = false, nil
            if configObj then success, result = pcall(function() return configObj:Delete() end) end
            if success and result == true then
                selectedConfig = nil
                syncConfigDropdown(nil)
                if isAutoLoad then autoLoadConfig = false autoLoadName = "default" end
                syncAutoLoadDropdown()
                WindUI:Notify({ Title = "Config Deleted", Content = cleanName, Icon = "trash-2", Duration = 2 })
            else WindUI:Notify({ Title = "Config Error", Content = "Could not delete config", Icon = "x", Duration = 2 }) end
        end
    })

    configSection:Button({
        Title = "Refresh Config List", Icon = "refresh-cw",
        Callback = function() syncConfigDropdown(selectedConfig) syncAutoLoadDropdown() end
    })

    local function applyAutoLoadConfig()
        if not autoLoadConfig then return false end
        local cleanName = sanitizeName(autoLoadName)
        if cleanName == "None" or cleanName == "Disabled" then autoLoadConfig = false autoLoadName = "default" saveAutoLoadFile() syncAutoLoadDropdown() return false end
        local configObj = getOrCreateConfig(cleanName)
        local success, result = false, nil
        if configObj then success, result = pcall(function() return configObj:Load() end) end
        if success and result ~= false then
            applyCustomData(configObj)
            selectedConfig = cleanName
            syncConfigDropdown(cleanName)
            syncAutoLoadDropdown()
            WindUI:Notify({ Title = "Config Auto Loaded", Content = cleanName, Icon = "check", Duration = 2 })
            return true
        end
        autoLoadConfig = false autoLoadName = "default" saveAutoLoadFile() syncAutoLoadDropdown()
        WindUI:Notify({ Title = "Config Error", Content = "Auto-load config not found: " .. cleanName, Icon = "x", Duration = 2 })
        return false
    end

    task.spawn(function()
        RunService.Heartbeat:Wait()
        applyAutoLoadConfig()
    end)

    local Camera = WS.CurrentCamera
    getgenv().Resolution = getgenv().Resolution or {}

    if not Settings.ScreenStretch then getgenv().Resolution[".gg/scripters"] = 1.0
    else getgenv().Resolution[".gg/scripters"] = 0.65 end

    if getgenv().gg_scripters == nil then
        getgenv().gg_scripters = true
        RunService.RenderStepped:Connect(function()
            if Camera and Camera.Parent then
                local current = getgenv().Resolution[".gg/scripters"] or 1.0
                Camera.CFrame = Camera.CFrame * CFrame.new(0, 0, 0, 1, 0, 0, 0, current, 0, 0, 0, 1)
            end
        end)
    end

    local FpsTag, PingTag
    pcall(function()
        FpsTag = Window:Tag({ Title = "FPS: --", Icon = "gauge", Color = Color3.fromHex("#89CFF0"), Radius = 8, TextSize = 11 })
        PingTag = Window:Tag({ Title = "Ping: --", Icon = "wifi", Color = Color3.fromHex("#89CFF0"), Radius = 8, TextSize = 11 })
    end)

    pcall(function()
        Window:Tag({ Title = (identifyexecutor and identifyexecutor() or "Unknown"), Icon = "cpu", Color = Color3.fromHex("#89CFF0"), Radius = 8, TextSize = 11 })
    end)

    local frames, lastTick = 0, os.clock()
    local fallbackFps = 0
    bind(RunService.RenderStepped:Connect(function()
        frames += 1
        local now = os.clock()
        if now - lastTick >= 1 then
            fallbackFps = frames
            frames = 0
            lastTick = now
        end
    end))

    task.spawn(function()
        while not Hub.unloaded do
            task.wait(0.5)
            if FpsTag then
                local fps = fallbackFps
                local manager = Stats:FindFirstChild("FrameRateManager")
                local RenderAverage = manager and manager:FindFirstChild("RenderAverage")
                if RenderAverage then
                    local ok, ms = pcall(function() return RenderAverage:GetValue() end)
                    if ok and type(ms) == "number" and ms > 0 then fps = math.floor(1000 / ms) end
                end
                pcall(function() FpsTag:SetTitle("FPS: " .. fps) end)
            end
            if PingTag then
                local ping = LP:GetNetworkPing() * 1000
                pcall(function() PingTag:SetTitle("Ping: " .. math.floor(ping + 0.5)) end)
            end
        end
    end)

    Hub.unload = function()
        Hub.unloaded = true
        pcall(Hub.Port.unload)
        pcall(Hub.PF.unload)
        pcall(function() if Hub.KnifeFovGui then Hub.KnifeFovGui:Destroy() end end)
        pcall(xrayRestore)
        pcall(stopWallHop)
        pcall(stopInvisibility)
        pcall(stopFly)
        pcall(function() RunService:UnbindFromRenderStep("ServaFakePos") end)
        pcall(function()
            if aaState.applied and aaState.real then
                local root = getRoot()
                if root and root.Parent then root.CFrame = aaState.real end
                aaState.applied = false
            end
        end)
        pcall(function()
            if murder.marker then murder.marker:Destroy() murder.marker = nil end
        end)
        pcall(function()
            if grav.applied then WS.Gravity = grav.baseGravity end
        end)
        pcall(function()
            local hum = getHum()
            if hum and hip.humanoid == hum and hip.base then
                hum.HipHeight = hip.base
            end
        end)
        pcall(function()
            if noclipCamState.on then
                if noclipCamState.mode == "invisicam" and camPreviousMode ~= nil then
                    LP.DevCameraOcclusionMode = camPreviousMode
                end
                noclipCamState.on = false
                noclipCamState.mode = nil
            end
        end)
        for _, c in ipairs(Hub.conns) do pcall(function() c:Disconnect() end) end
        table.clear(Hub.conns)
    end

    
    local antiCoinState = {
        coins = {},
        characterParts = {},
        strict = false,
    }
    local function antiCoinBlockCoin(part)
        if not part:IsA("BasePart") then return end
        if antiCoinState.coins[part] == nil then antiCoinState.coins[part] = part.CanTouch end
        if part.CanTouch then
            part.CanTouch = false
        end
    end
    local function antiCoinScan()
        for _, map in ipairs(WS:GetChildren()) do
            local container = map:FindFirstChild("CoinContainer")
            if container then
                for _, part in ipairs(container:GetChildren()) do
                    pcall(antiCoinBlockCoin, part)
                end
            end
        end
    end
    local function antiCoinBlockCharacter()
        local character = LP.Character
        if not character then return end
        for _, part in ipairs(character:GetChildren()) do
            if part:IsA("BasePart") then
                if antiCoinState.characterParts[part] == nil then antiCoinState.characterParts[part] = part.CanTouch end
                if part.CanTouch then pcall(function() part.CanTouch = false end) end
            end
        end
    end

    Hub.AC = { state = antiCoinState, scan = antiCoinScan, block = antiCoinBlockCharacter }

    bind(WS.DescendantAdded:Connect(function(part)
        if PlayerState.AntiCoinEnabled and part.Parent and part.Parent.Name == "CoinContainer" then
            pcall(antiCoinBlockCoin, part)
        end
    end))
    bind(LP.CharacterAdded:Connect(function()
        if PlayerState.AntiCoinEnabled and antiCoinState.strict then
            task.wait(0.5)
            pcall(antiCoinBlockCharacter)
        end
    end))
    task.spawn(function()
        while not Hub.unloaded do
            task.wait(0.5)
            if PlayerState.AntiCoinEnabled then
                pcall(antiCoinScan)
                if antiCoinState.strict then pcall(antiCoinBlockCharacter) end
            end
        end
    end)
    task.spawn(function()
        local gameplay
        while not Hub.unloaded and not gameplay do
            local remotes = RS:FindFirstChild("Remotes")
            gameplay = remotes and remotes:FindFirstChild("Gameplay")
            if not gameplay then task.wait(1) end
        end
        local collected = gameplay and gameplay:FindFirstChild("CoinCollected")
        if not collected then return end
        bind(collected.OnClientEvent:Connect(function()
            if not PlayerState.AntiCoinEnabled then return end
            antiCoinState.strict = true
            pcall(antiCoinBlockCharacter)
            pcall(function()
                WindUI:Notify({ Title = "Anti Coin", Content = "Coin leaked, strict mode on", Icon = "x", Duration = 3 })
            end)
        end))
    end)

    bind(Players.PlayerAdded:Connect(function() task.wait(0.5) pcall(Hub.Port.refreshPlayerDrops) end))
    bind(Players.PlayerRemoving:Connect(function() task.wait(0.5) pcall(Hub.Port.refreshPlayerDrops) end))
    task.defer(function() pcall(Hub.Port.refreshPlayerDrops) end)

    startBombJump()

end

LoadServaHub()
