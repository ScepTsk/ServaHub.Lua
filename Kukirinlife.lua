-- > Serva Hub | Game: Kukirin life <
    -- > Serva Hub | Status: Keyless ( No Key ) <
         -- > Serva Hub | Developed By @ScepTsk <
              -- > Serva Hub | Telegram Channel: https://t.me/ServaHub <
                   -- > Serva Hub | Discord Channel: https://discord.gg/CPKSKcddbP <
                        -- > Serva Hub | Version Script: v1.3 [ Still Beta ] ( There might be Bugs, but they shouldn’t be there ) <
WindUI = assert(loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua")))()
WindUI:AddTheme({
   Name = "Serva Hub",
   Accent = Color3.fromHex("#C4C7CC"),
   Background = Color3.fromHex("#0B0B0D"),
   Outline = Color3.fromHex("#8C9097"),
   Text = Color3.fromHex("#F1F3F6"),
   Placeholder = Color3.fromHex("#9A9EA6"),
   Button = Color3.fromHex("#A9ADB4"),
   Icon = Color3.fromHex("#D6D9DE"),
})
WindUI:Notify({
   Title = "Serva Hub",
   Content = "Script loaded successfully",
   Icon = "check",
   Duration = 2.5,
})
local cloneref = cloneref or clonereference or clone_reference or clone_ref or function(...: any): any
   return (...)
end
local ReplicatedStorage = cloneref(game:GetService("ReplicatedStorage"))
local UserInputService = cloneref(game:GetService("UserInputService"))
local HttpService = cloneref(game:GetService("HttpService"))
local VirtualUser = cloneref(game:GetService("VirtualUser"))
local RunService = cloneref(game:GetService("RunService"))
local Lighting = cloneref(game:GetService("Lighting"))
local Players = cloneref(game:GetService("Players"))
local Stats = cloneref(game:GetService("Stats"))
local Player = cloneref(Players.LocalPlayer)
local Workspace = cloneref(workspace)
  
local function Gradient(Text: string, StartColor: Color3, EndColor: Color3): string
   local Res = ""
   local Length = #Text
   for i = 1, Length do
      local T = (i - 1) / math.max(Length - 1, 1)
      local R = math.floor(StartColor.R * 255 + (EndColor.R * 255 - StartColor.R * 255) * T)
      local G = math.floor(StartColor.G * 255 + (EndColor.G * 255 - StartColor.G * 255) * T)
      local B = math.floor(StartColor.B * 255 + (EndColor.B * 255 - StartColor.B * 255) * T)
      local Char = Text:sub(i, i)
      Res = Res .. string.format('<font color="rgb(%d,%d,%d)">%s</font>', R, G, B, Char)
   end
   return Res
end
local WindowTitle = Gradient("Serva Hub", Color3.fromRGB(245, 247, 250), Color3.fromRGB(145, 150, 160))
local Window = WindUI:CreateWindow({
   Title = WindowTitle,
   Icon = "rbxassetid://108351258826772",
   IconSize = 35,
   Author = '<font color="rgb(255,255,255)">Kukirin Life</font>',
   Background = "rbxassetid://134163642059081",
   Transparent = true,
   User = { Enabled = true, Anonymous = false },
})
WindUI:SetTheme("Serva Hub")
pcall(function()
   Window:SetBackgroundImageTransparency(0)
end)
pcall(function()
   Window:EditOpenButton({
      Title = "Serva Hub",
      Icon = "rbxassetid://96742078632183",
      CornerRadius = UDim.new(0, 16),
      StrokeThickness = 2,
      Color = ColorSequence.new(Color3.fromHex("#B4B4B4"),
      Color3.fromHex("#FFFFFF")),
      Enabled = true, Draggable = true,
    })
end)
      
local Hub = { Connections = {}, UnLoaded = false }
getgenv().ServaHub = Hub
local function Bind(Connection: RBXScriptConnection): RBXScriptConnection
   table.insert(Hub.Connections, Connection)
   return Connection
end
local function GetHum(): Humanoid?
   local Character: Model? = Player.Character
   return Character and Character:FindFirstChildOfClass("Humanoid") :: Humanoid?
end
local function GetRoot(): BasePart?
   local Character: Model? = Player.Character
   return Character and Character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

if not Player.Character then
   Player.CharacterAdded:Wait()
end
local Hum0 = GetHum()
local Cam0 = Workspace.CurrentCamera or workspace:FindFirstChildOfClass("Camera")
local Defaults = {
   JumpPower = Hum0 and Hum0.JumpPower or 50,
   JumpMode  = Hum0 and Hum0.UseJumpPower or true,
   HipHeight = Hum0 and Hum0.HipHeight or 2,
   WalkSpeed = Hum0 and Hum0.WalkSpeed or 16,
}
local Settings = {
   AutoQuests = false, AutoAchievements = false, AutoDelivery = false,
   AutoBuyRide = false, AutoBuySticker = false, AutoBuyCharm = false, AutoBuyBasic = false,
   MoneyRain = false, AutoWheelie = false, AutoBackflip = false, AntiCrash = false,
   QuestHelpers = true, WheelieAngle = 35, BalanceAngle = 60, SpeedMultiplier = 1, AccelMultiplier = 1,
   RideSpeedBoost = 0, AntiPolice = false, LimitValue = 80,
   PlayerESP = false, RideESP = false, PoliceESP = false, CustomerESP = false, QuestESP = false,
   ESPNames = false, ESPDistance = false, ESPMaxDistance = 0,
   ESPPlayerColor = Color3.fromRGB(40, 255, 40), ESPRideColor = Color3.fromRGB(160, 255, 160),
   Fullbright = false, WalkSpeed = Defaults.WalkSpeed, JumpPower = Defaults.JumpPower, HipHeight = Defaults.HipHeight,
   InfJump = false, Noclip = false, Fly = false, FlySpeed = 60,
   UITransparency = 0, AntiAFK = true, HidePlayers = false, FpsCap = 60, AntiLag = false,
   QuickInteract = false, ScreenStretch = false, FlipCount = 6,
   SpinBotEnabled = false, SpinBotSpeed = 1, SpeedGlitchEnabled = false, SpeedGlitchPower = 2,
}
local Touched, Appliers = {}, {}
local Touch_Keys = {
   HipHeight = true,
   FpsCap = true,
}
   
local function SetSetting(Key: string, Value: any): ()
   Settings[Key] = Value
   if Touch_Keys[Key] then
      Touched[Key] = true
   end
   local Apply = Appliers[Key]
   if Apply then
      pcall(Apply, Value)
   end
end
local Remotes = ReplicatedStorage:FindFirstChild("Remotes")
local function Remote(name: string): (RemoteEvent | RemoteFunction)?
   if not Remotes then
      return
   end
   for _, v in ipairs(Remotes:GetDescendants()) do
      if v.Name == name and (v:IsA("RemoteEvent") or v:IsA("RemoteFunction")) then
         return v
      end
   end
end
   
local GetQuests = Remote("GetQuests")
local ClaimQuest = Remote("ClaimQuest")
local ClaimAchievement = Remote("ClaimAchievement")
local ClaimAchievementReward = Remote("ClaimAchievementReward")
local GetRides = Remote("GetRides")
local BuyRide = Remote("BuyRide")
local RiderArmEvent = Remote("RiderArmEvent")
local PoliceMode = Remote("PoliceMode")
local RidesFolder = Remotes and Remotes:FindFirstChild("Rides")
local SpawnRide = RidesFolder and RidesFolder:FindFirstChild("SpawnRide")
local FoodDelivery = Remotes and Remotes:FindFirstChild("FoodDelivery")
local RainFolder = Remotes and Remotes:FindFirstChild("MoneyRain")
local OpenCase = Remotes and Remotes.Cases and Remotes.Cases:FindFirstChild("OpenCase")
local DeliverRemote = nil
local StartDeliveryRemote = nil
if FoodDelivery then
   DeliverRemote = FoodDelivery:FindFirstChild("Deliver")
   StartDeliveryRemote = FoodDelivery:FindFirstChild("Start")
end
local function Data(Name: string): {[any]: any}?
   if not ReplicatedStorage:FindFirstChild("Datas") or not ReplicatedStorage.Datas:FindFirstChild(Name) then
      return
   end
   local Sus, Mod = pcall(function()
      return require(ReplicatedStorage.Datas[Name])
   end)
   return Sus and type(Mod) == "table" and Mod or nil
end
local AchievementConfig: {[any]: any}? = Data("AchievementConfig")
local RideSpecs: {[any]: any}? = Data("RideSpecs")
    local function myRide() local r = Workspace:FindFirstChild("Rides") return r and r:FindFirstChild("Ride_" .. Player.Name) end
    local function myDriveSeat() local r = myRide() return r and r:FindFirstChild("DriveSeat", true) end
    local function seated(seat) local h = GetHum() return h and seat and h.SeatPart == seat end
    local function streamAround(pos)
        local done = false
        task.spawn(function() pcall(function() Player:RequestStreamAroundAsync(pos, 5) end) done = true end)
        local started = os.clock()
        while not done and os.clock() - started < 3 do task.wait(0.1) end
    end
    local groundParams = RaycastParams.new()
    groundParams.FilterType = Enum.RaycastFilterType.Exclude
    local function groundBelow(pos, depth)
        local rides = Workspace:FindFirstChild("Rides")
        local pois = Workspace:FindFirstChild("POIs")
        groundParams.FilterDescendantsInstances = { rides, Player.Character, pois }
        return Workspace:Raycast(pos, Vector3.new(0, -(depth or 12), 0), groundParams)
    end
    local function seatHeight(seat)
        local g = groundBelow(seat.Position, 20)
        return g and seat.Position.Y - g.Position.Y or 3
    end
    local function placeRide(seatPos)
        local ride, seat = myRide(), myDriveSeat()
        if not (ride and seat) then return end
        local look = seat.CFrame.LookVector
        local target = CFrame.new(seatPos) * CFrame.Angles(0, math.atan2(-look.X, -look.Z), 0)
        ride:PivotTo(target * (seat.CFrame:Inverse() * ride:GetPivot()))
        for _, d in ipairs(ride:GetDescendants()) do
            if d:IsA("BasePart") then
                d.AssemblyLinearVelocity = Vector3.zero
                d.AssemblyAngularVelocity = Vector3.zero
            end
        end
    end
    local function tpToPosition(pos)
        streamAround(pos)
        local seat = myDriveSeat()
        if seat and seated(seat) then
            placeRide(pos + Vector3.new(0, seatHeight(seat), 0))
            return
        end
        local root = GetRoot()
        if root then
            root.CFrame = CFrame.new(pos + Vector3.new(0, 4, 0))
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end
    end
    local Session = { startedAt = os.clock(), startCash = tonumber(Player:GetAttribute("Cash")) or 0, quests = 0, achievements = 0, deliveries = 0, deliveryCash = 0, ridesBought = 0, backflips = 0, flipCash = 0, cratesOpened = 0 }
    local FARM_SPOT = Vector3.new(1100, 56.4, -1500)
    local farmAnchor, farmRadius = FARM_SPOT, 260
    local function chassis()
        local aci = Player:FindFirstChild("PlayerGui") and Player.PlayerGui:FindFirstChild("A-Chassis Interface")
        local values = aci and aci:FindFirstChild("Values")
        local drive = aci and aci:FindFirstChild("Drive")
        local input = drive and drive:FindFirstChild("VirtualInput")
        if values and input then return values, input end
    end
    local sent, sentTo = {}, nil
    local function pad(input, keyCode, value, force)
        if sentTo ~= input then sent, sentTo = {}, input end
        value = math.floor(value * 50 + 0.5) / 50
        if not force and sent[keyCode] == value then return end
        sent[keyCode] = value
       
        local position = Vector3.new(0, 0, value)
        if keyCode == Enum.KeyCode.Thumbstick1 then
            position = Vector3.new(value, 0, 0)
        end
        input:Fire({
            KeyCode = keyCode, UserInputType = Enum.UserInputType.Gamepad1,
            UserInputState = Enum.UserInputState.Change, Position = position,
        })
    end
    local function releaseRide()
        local values, input = chassis()
        if not values then return end
        pad(input, Enum.KeyCode.ButtonR2, 0)
        pad(input, Enum.KeyCode.ButtonL2, 0)
        pad(input, Enum.KeyCode.Thumbstick1, 0)
        pcall(function() if values.Wheelie then values.Wheelie.Value = false end end)
    end
    local bfPhase, bfPhaseAt = "idle", 0
    local bfDebug = "Idle"
    local function setBfPhase(p) bfPhase, bfPhaseAt = p, os.clock() end
    local function phaseTime() return os.clock() - bfPhaseAt end
    local bestScooter = nil
    local flipAccum, flipCashBefore = 0, 0
    local sitTries, recoverCount, noGainCycles = 0, 0, 0
    local forceRespawn = false
    local fly = nil
    local FLIP_GRAVITY, FLIP_VY = 60, 65
    local FLIP_SPIN_CAP, SPIN_START, SPIN_END, FLIP_OVEReplicatedStorageHOOT = 24, 0.12, 0.85, 0.45
    local function getBestOwnedScooter()
        if not GetRides then return "ScooterG2" end
        local ok, rides = pcall(function() return GetRides:InvokeServer() end)
        if ok and type(rides) == "table" then
            local bestName, bestPrice = nil, -1
            for _, r in ipairs(rides) do
                if r.Owned and not r.RobuxOnly and r.Price > bestPrice then
                    bestPrice, bestName = r.Price, r.Name
                end
            end
            return bestName or "ScooterG2"
        end
        return "ScooterG2"
    end
    local function flipTurns() return math.clamp(math.floor((Settings.FlipCount or 6) + 0.5), 1, 6) end
    local function flipTarget() return flipTurns() * 2 * math.pi + FLIP_OVEReplicatedStorageHOOT end
    local function flatDistToFarm()
        local r = GetRoot()
        if not r then return 0 end
        return (Vector3.new(r.Position.X, 0, r.Position.Z) - Vector3.new(farmAnchor.X, 0, farmAnchor.Z)).Magnitude
    end
    local function returnToFarm()
        streamAround(farmAnchor)
        local seat = myDriveSeat()
        if seat and seated(seat) then
            placeRide(farmAnchor + Vector3.new(0, seatHeight(seat), 0))
            return
        end
        local root = GetRoot()
        if root then
            root.CFrame = CFrame.new(farmAnchor + Vector3.new(0, 4, 0))
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end
    end
    local function getUp()
        local hum, root = GetHum(), GetRoot()
        if not (hum and root) then return end
        hum.PlatformStand = false
        hum.Sit = false
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
        local look = root.CFrame.LookVector
        local yaw = math.atan2(-look.X, -look.Z)
        root.CFrame = CFrame.new(root.Position + Vector3.new(0, 2, 0)) * CFrame.Angles(0, yaw, 0)
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end
    local function uprightRide()
        local seat = myDriveSeat()
        if seat then placeRide(seat.Position + Vector3.new(0, 0.5, 0)) end
    end
    local function pullRideToPlayer()
        local ride, seat, root = myRide(), myDriveSeat(), GetRoot()
        if not (ride and seat and root) then return end
        if (seat.Position - root.Position).Magnitude > 12 then
            local look = root.CFrame.LookVector
            local flat = Vector3.new(look.X, 0, look.Z)
            if flat.Magnitude < 0.1 then flat = Vector3.new(0, 0, -1) end
            local g = groundBelow(root.Position + Vector3.new(0, 3, 0), 15)
            local base = g and g.Position or (root.Position - Vector3.new(0, 3, 0))
            placeRide(base + flat.Unit * 4 + Vector3.new(0, seatHeight(seat), 0))
        end
    end
    local function respawnRide()
        bestScooter = bestScooter or getBestOwnedScooter()
        if not (SpawnRide and bestScooter) then return end
        local old = myRide()
        for _ = 1, 2 do
            pcall(function() SpawnRide:InvokeServer(bestScooter) end)
            local t0 = os.clock()
            while os.clock() - t0 < 3 do
                local r = myRide()
                if r and myDriveSeat() and (r ~= old or not old) then return end
                task.wait(0.1)
            end
            if myDriveSeat() then return end
        end
    end
    local function trySit(seat, hum)
        getUp()
        task.wait(0.2)
        seat = myDriveSeat() or seat
        if seat.CFrame.UpVector.Y < 0.7 then uprightRide() end
        pullRideToPlayer()
        seat = myDriveSeat() or seat
        local root = GetRoot()
        if root then
            root.CFrame = seat.CFrame + Vector3.new(0, 1.5, 0)
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end
        task.wait(0.25)
        pcall(function() seat:Sit(hum) end)
        for _ = 1, 10 do
            if seated(seat) then return true end
            task.wait(0.1)
        end
        return false
    end
    Appliers.FlipCount = function()
        if bfPhase ~= "idle" then
            fly = nil
            setBfPhase("recover")
        end
    end
    Bind(RunService.Heartbeat:Connect(function()
        if bfPhase ~= "flip" or not fly or fly.done then return end
        local ride, seat = myRide(), myDriveSeat()
        if not (ride and seat and seated(seat)) then return end
        local root = seat.AssemblyRootPart or seat
        local t = os.clock() - fly.t0
        if t >= fly.T then
            ride:PivotTo(fly.pivot0)
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            flipAccum = flipTurns() * 2 * math.pi
            fly.done = true
            return
        end
        local h = FLIP_VY * t - 0.5 * FLIP_GRAVITY * t * t
        if h < 0 then h = 0 end
        local spinEnd = fly.T * SPIN_END
        local k = math.clamp((t - SPIN_START) / (spinEnd - SPIN_START), 0, 1)
        local ang = fly.target * k
        if t > spinEnd then
            local back = math.clamp((t - spinEnd) / (fly.T - spinEnd), 0, 1)
            ang = fly.target - FLIP_OVEReplicatedStorageHOOT * back
        end
        flipAccum = ang
        local rot = CFrame.fromAxisAngle(fly.axis, ang)
        ride:PivotTo(CFrame.new(fly.base + Vector3.new(0, h, 0)) * rot * CFrame.new(-fly.base) * fly.pivot0)
        root.AssemblyLinearVelocity = Vector3.new(0, FLIP_VY - FLIP_GRAVITY * t, 0)
        root.AssemblyAngularVelocity = fly.axis * (fly.omega * ((t >= SPIN_START and t <= spinEnd) and 1 or 0))
    end))
    task.spawn(function()
        while not Hub.UnLoaded do
            local active = Settings.AutoBackflip and not Settings.AutoWheelie and not Settings.AutoDelivery
            if active then
                local seat, hum = myDriveSeat(), GetHum()
                if not hum then task.wait(1) continue end
                if bfPhase ~= "idle" and bfPhase ~= "recover" and phaseTime() > 10 then
                    fly = nil
                    setBfPhase("recover")
                    continue
                end
                if bfPhase == "idle" then
                    sitTries, recoverCount = 0, 0
                    setBfPhase("equip")
                elseif bfPhase == "equip" then
                    bfDebug = "equip"
                    if flatDistToFarm() > farmRadius then returnToFarm() task.wait(0.5) end
                    if forceRespawn or not myRide() then
                        forceRespawn = false
                        respawnRide()
                    end
                    sitTries = 0
                    setBfPhase("sit")
                elseif bfPhase == "sit" then
                    bfDebug = "sit"
                    local s = myDriveSeat()
                    if s then
                        if trySit(s, hum) then
                            sitTries = 0
                            setBfPhase("prep")
                        else
                            sitTries += 1
                            if sitTries >= 3 then
                                forceRespawn = true
                                setBfPhase("equip")
                            end
                        end
                    else
                        sitTries += 1
                        if sitTries >= 3 then forceRespawn = true setBfPhase("equip") end
                        task.wait(0.5)
                    end
                elseif bfPhase == "recover" then
                    bfDebug = "recover"
                    releaseRide()
                    recoverCount += 1
                    if recoverCount >= 3 or not myDriveSeat() then
                        recoverCount = 0
                        forceRespawn = true
                        setBfPhase("equip")
                    else
                        getUp()
                        if flatDistToFarm() > farmRadius then returnToFarm() else uprightRide() end
                        task.wait(0.3)
                        sitTries = 0
                        setBfPhase("sit")
                    end
                elseif bfPhase == "prep" then
                    if not seated(seat) then setBfPhase("recover") continue end
                    releaseRide()
                    bfDebug = "ready"
                    if flatDistToFarm() > farmRadius then placeRide(farmAnchor + Vector3.new(0, seatHeight(seat), 0)) end
                    local pv = seat.AssemblyLinearVelocity
                    local still = Vector3.new(pv.X, 0, pv.Z).Magnitude < 3
                    if phaseTime() > 0.15 and (still or phaseTime() > 1.2) then
                        uprightRide()
                        task.wait(0.05)
                        setBfPhase("jump")
                    end
                elseif bfPhase == "jump" then
                    if not seated(seat) then setBfPhase("recover") continue end
                    local ride = myRide()
                    local target = flipTarget()
                    local T = 2 * FLIP_VY / FLIP_GRAVITY
                    local Tmin = (target / FLIP_SPIN_CAP + SPIN_START) / SPIN_END
                    if T < Tmin then T = Tmin end
                    local omega = target / (T * SPIN_END - SPIN_START)
                    fly = {
                        t0 = os.clock(), T = T, omega = omega, target = target,
                        pivot0 = ride:GetPivot(), base = seat.Position,
                        axis = seat.CFrame.RightVector, done = false,
                    }
                    flipAccum = 0
                    flipCashBefore = tonumber(Player:GetAttribute("Cash")) or 0
                    setBfPhase("flip")
                elseif bfPhase == "flip" then
                    if not seated(seat) then
                        fly = nil
                        setBfPhase("recover")
                        continue
                    end
                    bfDebug = string.format("flip %.1f/%d  t=%.1fs", flipAccum / (2 * math.pi), flipTurns(), phaseTime())
                    if fly and (fly.done or phaseTime() > fly.T + 1.5) then
                        if not fly.done then
                            local ride = myRide()
                            if ride then ride:PivotTo(fly.pivot0) end
                        end
                        fly = nil
                        uprightRide()
                        setBfPhase("settle")
                    elseif not fly then
                        setBfPhase("recover")
                    end
                elseif bfPhase == "settle" then
                    releaseRide()
                    bfDebug = "landing..."
                    if phaseTime() > 0.6 then
                        local cash = tonumber(Player:GetAttribute("Cash")) or 0
                        local gain = cash - flipCashBefore
                        recoverCount = 0
                        if gain > 0 then
                            noGainCycles = 0
                            Session.flipCash += gain
                            Session.backflips += math.max(1, math.floor(flipAccum / (2 * math.pi) + 0.15))
                        else
                            noGainCycles += 1
                        end
                        if noGainCycles >= 4 then
                            noGainCycles = 0
                            forceRespawn = true
                            setBfPhase("equip")
                        elseif seated(seat) then
                            setBfPhase("prep")
                        else
                            setBfPhase("recover")
                        end
                    end
                end
            elseif bfPhase ~= "idle" then
                fly = nil
                setBfPhase("idle")
                bfDebug = "Idle"
                releaseRide()
            end
            task.wait(0.03)
        end
    end)
    local wPhase, wPhaseAt = "idle", 0
    local function setWPhase(p) wPhase, wPhaseAt = p, os.clock() end
    local oneHandByHelper, policeBefore, armToggledAt = false, nil, 0
    local function setOneHand(on)
        local seat = myDriveSeat()
        if not (seat and RiderArmEvent) or os.clock() - armToggledAt < 1.5 then return end
        if (seat:GetAttribute("OneHanderActive") == true) ~= on then
            armToggledAt = os.clock()
            pcall(function() RiderArmEvent:FireServer() end)
        end
    end
    local questsData = {}
    local function questNeeds(id)
        for _, q in ipairs(questsData) do
            if q.Id == id and (q.NextAt or 0) <= os.time() and (q.Progress or 0) < (q.Target or 0) then return true end
        end
        return false
    end
    local function questHelpers()
        local wheelieing = Settings.AutoWheelie and wPhase == "wheelie"
        if Settings.QuestHelpers and wheelieing and questNeeds("OneHandWheelie") then
            oneHandByHelper = true
            setOneHand(true)
        elseif oneHandByHelper then
            local seat = myDriveSeat()
            if seat and seat:GetAttribute("OneHanderActive") == true then setOneHand(false) else oneHandByHelper = false end
        end
        if not PoliceMode then return end
        local mode = Player:GetAttribute("PoliceMode") or "None"
        if Settings.QuestHelpers and wheelieing and questNeeds("HardPoliceTime") then
            if policeBefore == nil then policeBefore = mode end
            if mode ~= "Hard" then pcall(function() PoliceMode:FireServer("Hard") end) end
            return
        end
        local want = Settings.AntiPolice and "None" or policeBefore
        policeBefore = nil
        if want and mode ~= want then pcall(function() PoliceMode:FireServer(want) end) end
    end
    local stuckSince, lastCheckPos, lastWheelieTime
    local function isStuck(seat)
        local wt = tonumber(Player:GetAttribute("WheelieTime")) or 0
        local still = lastCheckPos and (seat.Position - lastCheckPos).Magnitude < 0.5
        local earning = lastWheelieTime and wt > lastWheelieTime
        lastCheckPos, lastWheelieTime = seat.Position, wt
        if still and not earning then
            stuckSince = stuckSince or os.clock()
            return os.clock() - stuckSince > 8
        end
        stuckSince = nil
        return false
    end
    task.spawn(function()
        while not Hub.UnLoaded do
            local seat, hum = myDriveSeat(), GetHum()
            local farming = Settings.AutoWheelie and not Settings.AutoDelivery and not Settings.AutoBackflip
           
            if farming and hum then
                if not seat then
                    if wPhase ~= "spawning" then
                        setWPhase("spawning")
                        respawnRide()
                        task.wait(1)
                    end
                elseif hum.SeatPart ~= seat then
                    setWPhase("idle")
                    local root = GetRoot()
                    if root then root.CFrame = seat.CFrame + Vector3.new(0, 1.5, 0) end
                    task.wait(0.4)
                    pcall(function() seat:Sit(hum) end)
                elseif wPhase == "idle" or wPhase == "spawning" then
                    streamAround(farmAnchor)
                    placeRide(farmAnchor + Vector3.new(0, seatHeight(seat), 0))
                    setWPhase("place")
                elseif wPhase ~= "place" and isStuck(seat) then
                    stuckSince = nil
                    setWPhase("idle")
                end
            elseif wPhase ~= "idle" then
                setWPhase("idle")
                releaseRide()
            end
            questHelpers()
            task.wait(0.3)
        end
    end)
    local lastPitch, pitchRate = 0, 0
    Bind(RunService.Heartbeat:Connect(function(dt)
        if wPhase == "idle" or wPhase == "spawning" then return end
        local seat = myDriveSeat()
        local values, input = chassis()
        if not (seat and seated(seat) and values) then return end
        local t = os.clock() - wPhaseAt
        if wPhase == "place" then
            pad(input, Enum.KeyCode.ButtonR2, 0)
            if t > 1 then setWPhase("launch") end
            return
        end
        pad(input, Enum.KeyCode.Thumbstick1, 0.25)
        if wPhase == "launch" then
            pcall(function() values.Wheelie.Value = false end)
            pad(input, Enum.KeyCode.ButtonR2, 0.7)
            pad(input, Enum.KeyCode.ButtonL2, 0)
            if t > 1.5 then
                lastPitch, pitchRate = 0, 0
                setWPhase("wheelie")
            end
            return
        end
        pcall(function() if not values.Wheelie.Value then values.Wheelie.Value = true end end)
        local g = groundBelow(seat.Position)
        local pitch = math.deg(math.asin(math.clamp(seat.CFrame.LookVector:Dot(g and g.Normal or Vector3.yAxis), -1, 1)))
        pitchRate = pitchRate * 0.7 + (pitch - lastPitch) / math.max(dt, 1 / 120) * 0.3
        lastPitch = pitch
        local u = math.clamp(0.45 + 0.04 * (Settings.BalanceAngle - pitch) - 0.012 * pitchRate, 0, 1)
        pad(input, Enum.KeyCode.ButtonR2, math.max(u, 0))
        pad(input, Enum.KeyCode.ButtonL2, math.max(-u, 0))
        local centre = Vector3.new(farmAnchor.X, 0, farmAnchor.Z)
        local pos = Vector3.new(seat.Position.X, 0, seat.Position.Z)
        local vel = seat.AssemblyLinearVelocity
        local flatVel = Vector3.new(vel.X, 0, vel.Z)
        if (pos - centre).Magnitude > farmRadius and flatVel.Magnitude > 5 and (pos - centre):Dot(flatVel) > 0 then
            local back = centre - flatVel.Unit * (farmRadius - 20)
            pcall(function() myRide():PivotTo(myRide():GetPivot() + (back - pos)) end)
        end
    end))
    do
        local STUDS_TO_KMH = 1
        local PUSH = 8
        local originals = setmetatable({}, { __mode = "k" })
        local function getTune()
            local ride = myRide()
            local mod = ride and ride:FindFirstChild("A-Chassis Tune")
            if not mod then return nil end
            local ok, t = pcall(require, mod)
            if ok and type(t) == "table" then return t end
            return nil
        end
        local function setField(t, key, value)
            local ok = pcall(function() t[key] = value end)
            if not ok and setreadonly then
                pcall(setreadonly, t, false)
                pcall(function() t[key] = value end)
            end
        end
        local function applyTune()
            local t = getTune()
            if not t then return end
            local o = originals[t]
            if not o then
                o = {
                    SpeedLimit = t.SpeedLimit,
                    BaseSpeedLimit = t.BaseSpeedLimit,
                    PowerScale = t.PowerScale,
                }
                originals[t] = o
            end
            local speedMul, accelMul = Settings.SpeedMultiplier, Settings.AccelMultiplier
            local off = Settings.AutoBackflip or Settings.AutoWheelie or (speedMul <= 1 and accelMul <= 1)
            if off then
                if o.SpeedLimit ~= nil then setField(t, "SpeedLimit", o.SpeedLimit) end
                if o.BaseSpeedLimit ~= nil then setField(t, "BaseSpeedLimit", o.BaseSpeedLimit) end
                if o.PowerScale ~= nil then setField(t, "PowerScale", o.PowerScale) end
                return
            end
            local stock = math.max(o.SpeedLimit or 0, o.BaseSpeedLimit or 0)
            local newLimit = math.max(stock, math.min(stock * speedMul, Settings.LimitValue))
            if o.SpeedLimit ~= nil then setField(t, "SpeedLimit", newLimit) end
            if o.BaseSpeedLimit ~= nil then setField(t, "BaseSpeedLimit", newLimit) end
            if o.PowerScale ~= nil then setField(t, "PowerScale", o.PowerScale * accelMul) end
        end
        local function throttleHeld(seat)
            local gui = Player:FindFirstChild("PlayerGui")
            local aci = gui and gui:FindFirstChild("A-Chassis Interface")
            local values = aci and aci:FindFirstChild("Values")
            if values then
                for _, name in ipairs({ "Throttle", "InputThrottle", "RawInputThrottle" }) do
                    local v = values:FindFirstChild(name)
                    if v and v:IsA("ValueBase") then
                        local num = v.Value
                        if type(num) == "number" and num > 0.1 then return true end
                    end
                end
            end
            if seat:IsA("VehicleSeat") and seat.ThrottleFloat > 0.1 then return true end
            return UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Up)
        end
        local accum = 0
        Bind(RunService.Heartbeat:Connect(function(dt)
            accum += dt
            if accum >= 0.1 then
                accum = 0
                pcall(applyTune)
            end
            local speedMul = Settings.SpeedMultiplier
            if speedMul <= 1 or Settings.AutoBackflip or Settings.AutoWheelie then return end
            local seat = myDriveSeat()
            if not (seat and seated(seat)) then return end
            if not throttleHeld(seat) then return end
            local look = seat.CFrame.LookVector
            local fwd = Vector3.new(look.X, 0, look.Z)
            if fwd.Magnitude < 0.1 then return end
            fwd = fwd.Unit
            local root = seat.AssemblyRootPart or seat
            local vel = root.AssemblyLinearVelocity
            local flat = Vector3.new(vel.X, 0, vel.Z)
            if flat:Dot(fwd) < -1 then return end
            local limitStuds = Settings.LimitValue / STUDS_TO_KMH
            if flat.Magnitude >= limitStuds then return end
            local newFlat = flat + fwd * ((speedMul - 1) * PUSH * dt)
            if newFlat.Magnitude > limitStuds then
                newFlat = newFlat.Unit * limitStuds
            end
            root.AssemblyLinearVelocity = Vector3.new(newFlat.X, vel.Y, newFlat.Z)
        end))
    end
    task.spawn(function()
        while not Hub.UnLoaded do
            if Settings.AntiPolice and PoliceMode then
                local currentMode = Player:GetAttribute("PoliceMode")
                if currentMode and currentMode ~= "None" then
                    pcall(function() PoliceMode:FireServer("None") end)
                end
            end
            task.wait(1)
        end
    end)
    Bind(RunService.Heartbeat:Connect(function()
        if not Settings.AntiCrash then return end
        local root = GetRoot()
        local hum = GetHum()
        if not (root and hum) then return end
        if root.Position.Y < -50 then
            root.CFrame = CFrame.new(farmAnchor + Vector3.new(0, 10, 0))
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end
        if root.AssemblyLinearVelocity.Magnitude > 500 then
            root.AssemblyLinearVelocity = root.AssemblyLinearVelocity.Unit * 100
        end
    end))
    local function BlockDeliveryNotifications()
        local phrases = {
            "customer isn't at the door",
            "next order isn't ready",
        }
        local function shouldHide(text)
            local txt = text:lower()
            for _, p in ipairs(phrases) do
                if txt:find(p) then return true end
            end
            return false
        end
        local function scan(parent)
            if not parent then return end
            for _, gui in ipairs(parent:GetDescendants()) do
                if gui:IsA("TextLabel") or gui:IsA("TextButton") then
                    if shouldHide(gui.Text) then
                        gui.Visible = false
                        gui.TextTransparency = 1
                        gui.BackgroundTransparency = 1
                    end
                end
            end
        end
        scan(Player:FindFirstChild("PlayerGui"))
        if gethui then
            local ok, hui = pcall(gethui)
            if ok then scan(hui) end
        end
        scan(game:GetService("CoreGui"))
        local function watch(parent)
            if not parent then return end
            parent.DescendantAdded:Connect(function(d)
                if d:IsA("TextLabel") or d:IsA("TextButton") then
                    task.wait(0.05)
                    if shouldHide(d.Text) then
                        d.Visible = false
                        d.TextTransparency = 1
                        d.BackgroundTransparency = 1
                    end
                end
            end)
        end
        watch(Player:FindFirstChild("PlayerGui"))
        if gethui then
            local ok, hui = pcall(gethui)
            if ok then watch(hui) end
        end
        watch(game:GetService("CoreGui"))
    end
    BlockDeliveryNotifications()
    local deliveryState = "idle"
    local deliveryStateAt = 0
    local deliveryStats = { done = 0, cash = 0, startedAt = os.clock() }
    local deliveryLastCash = tonumber(Player:GetAttribute("Cash")) or 0
    local lastStartCall = 0
    local function setDeliveryState(s)
        deliveryState, deliveryStateAt = s, os.clock()
    end
    local function deliveryTime()
        return os.clock() - deliveryStateAt
    end
    local function findDeliveryNPC()
        local npcs = Workspace:FindFirstChild("NPCs")
        if not npcs then return nil end
        local test = npcs:FindFirstChild("Test")
        if test then
            local prompt = test:FindFirstChild("FoodDeliveryPrompt", true)
            local hrp = test:FindFirstChild("HumanoidRootPart") or test:FindFirstChildWhichIsA("BasePart", true)
            return hrp, test, prompt
        end
        return nil
    end
    local function findDeliveryCustomer()
        local customer = Workspace:FindFirstChild("DeliveryCustomer")
        if customer then
            local prompt = customer:FindFirstChild("DeliverFoodPrompt", true)
            local hrp = customer:FindFirstChild("HumanoidRootPart") or customer:FindFirstChildWhichIsA("BasePart", true)
            if hrp then return hrp, customer, prompt end
        end
       
        local ok, doorPart = pcall(function()
            local buildings = Workspace:FindFirstChild("Buildings")
            if buildings then
                local doorModel = buildings:GetChildren()[25]
                if doorModel then
                    return doorModel:GetChildren()[8]
                end
            end
            return nil
        end)
       
        if ok and doorPart then
            local prompt = doorPart:FindFirstChild("DeliverFoodPrompt", true)
            local part = doorPart:FindFirstChild("HumanoidRootPart") or doorPart:FindFirstChildWhichIsA("BasePart", true)
            if part then return part, doorPart, prompt end
        end
       
        return nil
    end
    local function posOf(partOrModel)
        if not partOrModel then return nil end
        if partOrModel:IsA("BasePart") then return partOrModel.Position end
        if partOrModel:IsA("Model") then
            local p = partOrModel:FindFirstChild("HumanoidRootPart") or partOrModel:FindFirstChildWhichIsA("BasePart", true)
            return p and p.Position
        end
        return nil
    end
    local function clickYesButton()
        local function findYesButton(parent)
            if not parent then return nil end
            for _, guiName in ipairs({"MainUi", "MainGui"}) do
                local mainGui = parent:FindFirstChild(guiName)
                if mainGui then
                    local frame = mainGui:FindFirstChild("FoodDeliveryFrame")
                    local canvas = frame and frame:FindFirstChild("Frame") and frame.Frame:FindFirstChild("CanvasGroup")
                    local yesBtn = canvas and canvas:FindFirstChild("Yes")
                    if yesBtn then return yesBtn end
                end
            end
            return nil
        end
        local yesBtn = findYesButton(Player:FindFirstChild("PlayerGui"))
        if not yesBtn and gethui then
            local ok, hui = pcall(gethui)
            if ok then yesBtn = findYesButton(hui) end
        end
        if not yesBtn then yesBtn = findYesButton(game:GetService("CoreGui")) end
        if yesBtn then
            pcall(function() firesignal(yesBtn.Activated) end)
            pcall(function() firesignal(yesBtn.MouseButton1Click) end)
        end
    end
    task.spawn(function()
        while not Hub.UnLoaded do
            if not Settings.AutoDelivery then
                if deliveryState ~= "idle" then
                    setDeliveryState("idle")
                    releaseRide()
                end
                task.wait(0.5)
                continue
            end
            if Settings.AutoWheelie or Settings.AutoBackflip then
                task.wait(0.5)
                continue
            end
            local root = GetRoot()
            local hum = GetHum()
            if not (root and hum) then task.wait(0.5) continue end
            if deliveryState == "idle" then
                setDeliveryState("toNPC")
            elseif deliveryState == "toNPC" then
                local npcPart = findDeliveryNPC()
                if not npcPart then
                    setDeliveryState("toCustomer")
                    task.wait(0.3)
                    continue
                end
                local npcPos = posOf(npcPart)
                if npcPos and (root.Position - npcPos).Magnitude > 7 then
                    tpToPosition(npcPos + Vector3.new(0, 0, 2))
                    task.wait(0.4)
                else
                    setDeliveryState("takeOrder")
                end
            elseif deliveryState == "takeOrder" then
                local npcPart, npcModel, prompt = findDeliveryNPC()
               
                if prompt and prompt:IsA("ProximityPrompt") and prompt.Enabled then
                    pcall(function() fireproximityprompt(prompt) end)
                end
                task.wait(0.8)
               
                for i = 1, 3 do
                    clickYesButton()
                    task.wait(0.4)
                    if findDeliveryCustomer() then break end
                end
               
                task.wait(1)
               
                if findDeliveryCustomer() then
                    setDeliveryState("toCustomer")
                else
                    if deliveryTime() > 3 then
                        setDeliveryState("toNPC")
                    end
                end
            elseif deliveryState == "toCustomer" then
                local custPart = findDeliveryCustomer()
                if not custPart then
                    if deliveryTime() > 8 then setDeliveryState("giveOrder") end
                    task.wait(0.3)
                    continue
                end
               
                local custPos = posOf(custPart)
                if custPos and (root.Position - custPos).Magnitude > 7 then
                    tpToPosition(custPos + Vector3.new(0, 0, 2))
                    task.wait(0.4)
                else
                    setDeliveryState("giveOrder")
                end
            elseif deliveryState == "giveOrder" then
                if deliveryTime() < 2 then
                    task.wait(0.2)
                    continue
                end
                local custPart, custModel, prompt = findDeliveryCustomer()
               
                if prompt and prompt:IsA("ProximityPrompt") and prompt.Enabled then
                    pcall(function() fireproximityprompt(prompt) end)
                end
                task.wait(1.5)
               
                local cashNow = tonumber(Player:GetAttribute("Cash")) or 0
                if cashNow > deliveryLastCash then
                    deliveryStats.cash += cashNow - deliveryLastCash
                    deliveryLastCash = cashNow
                    deliveryStats.done += 1
                    Session.deliveries += 1
                    Session.deliveryCash += math.max(0, cashNow - deliveryLastCash)
                    setDeliveryState("wait")
                else
                    if deliveryTime() > 6 then
                        setDeliveryState("toCustomer")
                    end
                end
            elseif deliveryState == "wait" then
                if deliveryTime() > 2 then
                    setDeliveryState("toNPC")
                end
            end
            task.wait(0.25)
        end
    end)

    local guiParent = game:GetService("CoreGui")
    if gethui then
        local ok, hui = pcall(gethui)
        if ok and typeof(hui) == "Instance" then guiParent = hui end
    end
    local espFolder = Instance.new("Folder")
    espFolder.Name = "ServaHubESP"
    espFolder.Parent = guiParent
    local espTags = {}
    local function espTag(target, adornee)
        local tag = espTags[target]
        if not tag then
            local gui = Instance.new("BillboardGui", espFolder)
            gui.Adornee = adornee
            gui.AlwaysOnTop = true
            gui.Size = UDim2.fromOffset(200, 34)
            gui.StudsOffset = Vector3.new(0, 3, 0)
           
            local label = Instance.new("TextLabel", gui)
            label.Size = UDim2.fromScale(1, 1)
            label.BackgroundTransparency = 1
            label.Font = Enum.Font.GothamBold
            label.TextSize = 13
            label.TextStrokeTransparency = 0.4
           
            local highlight = Instance.new("Highlight", espFolder)
            highlight.Adornee = target
            highlight.FillTransparency = 0.75
            highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
           
            tag = { gui = gui, label = label, highlight = highlight }
            espTags[target] = tag
        end
        tag.seen = true
        return tag
    end
    local function clearEsp(keep)
        for target, tag in pairs(espTags) do
            if not (keep and tag.seen and target.Parent) then
                tag.gui:Destroy()
                tag.highlight:Destroy()
                espTags[target] = nil
            end
            tag.seen = false
        end
    end
    local function paintTag(tag, color, name, dist)
        local text = Settings.ESPNames and name or ""
        if Settings.ESPDistance then text = (text == "" and "" or text .. " ") .. string.format("[%dm]", dist // 1) end
        tag.label.Text = text
        tag.label.TextColor3 = color
        tag.highlight.FillColor = color
        tag.highlight.OutlineColor = color
        tag.highlight.Enabled = true
    end
    task.spawn(function()
        while not Hub.UnLoaded do
            local root = GetRoot()
            if root then
                local maxD = Settings.ESPMaxDistance
               
                if Settings.CustomerESP then
                    local customer = Workspace:FindFirstChild("DeliveryCustomer")
                    if customer then
                        local hrp = customer:FindFirstChild("HumanoidRootPart")
                        if hrp then
                            local dist = (hrp.Position - root.Position).Magnitude
                            if maxD == 0 or dist <= maxD then
                                paintTag(espTag(customer, hrp), Color3.fromRGB(255, 165, 0), "Customer", dist)
                            end
                        end
                    end
                end
                if Settings.QuestESP then
                    local npcs = Workspace:FindFirstChild("NPCs")
                    if npcs then
                        local test = npcs:FindFirstChild("Test")
                        if test then
                            local hrp = test:FindFirstChild("HumanoidRootPart") or test:FindFirstChildWhichIsA("BasePart", true)
                            if hrp then
                                local dist = (hrp.Position - root.Position).Magnitude
                                if maxD == 0 or dist <= maxD then
                                    paintTag(espTag(test, hrp), Color3.fromRGB(255, 255, 0), "Delivery NPC", dist)
                                end
                            end
                        end
                    end
                   
                    local pois = Workspace:FindFirstChild("POIs")
                    if pois then
                        for _, poi in ipairs(pois:GetChildren()) do
                            if poi:IsA("Model") and poi.Name:lower():find("shop") then
                                local hrp = poi:FindFirstChild("HumanoidRootPart") or poi:FindFirstChildWhichIsA("BasePart", true)
                                if hrp then
                                    local dist = (hrp.Position - root.Position).Magnitude
                                    if maxD == 0 or dist <= maxD then
                                        paintTag(espTag(poi, hrp), Color3.fromRGB(70, 140, 255), "Shop", dist)
                                    end
                                end
                            end
                        end
                    end
                end
                clearEsp(true)
            else
                clearEsp(false)
            end
            task.wait(0.1)
        end
    end)
    local noclipSaved = {}
    Appliers.Noclip = function(on)
        if on then return end
        for part in pairs(noclipSaved) do
            if part.Parent then part.CanCollide = true end
        end
        noclipSaved = {}
    end
   
    Appliers.Fly = function(on)
        if not on then
            local h = GetHum()
            if h then h.PlatformStand = false end
        end
    end
   
    Appliers.FOV = function(v)
        if Workspace.CurrentCamera then Workspace.CurrentCamera.FieldOfView = v end
    end
    Bind(RunService.Stepped:Connect(function()
        if not Settings.Noclip then return end
        local c = Player.Character
        if not c then return end
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then
                noclipSaved[p] = true
                p.CanCollide = false
            end
        end
    end))
    Bind(UserInputService.JumpRequest:Connect(function()
        if not Settings.InfJump then return end
        local h = GetHum()
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end))
    local function flyDirection(h)
        local cf = Workspace.CurrentCamera.CFrame
        local dir = Vector3.zero
        local K = Enum.KeyCode
        if UserInputService:IsKeyDown(K.W) then dir += cf.LookVector end
        if UserInputService:IsKeyDown(K.S) then dir -= cf.LookVector end
        if UserInputService:IsKeyDown(K.D) then dir += cf.RightVector end
        if UserInputService:IsKeyDown(K.A) then dir -= cf.RightVector end
        if dir.Magnitude == 0 then dir = h.MoveDirection end
        if UserInputService:IsKeyDown(K.Space) then dir += Vector3.yAxis end
        if UserInputService:IsKeyDown(K.LeftControl) then dir -= Vector3.yAxis end
        return dir.Magnitude > 0 and dir.Unit or Vector3.zero
    end
    Bind(RunService.Heartbeat:Connect(function()
        local h, root = GetHum(), GetRoot()
        if not (h and root) then return end
       
        if Touched.HipHeight then h.HipHeight = Settings.HipHeight end
        if Settings.Fly then
            h.PlatformStand = true
            root.AssemblyLinearVelocity = flyDirection(h) * Settings.FlySpeed
        end
    end))
    Bind(RunService.RenderStepped:Connect(function()
        if Touched.FOV and Workspace.CurrentCamera then Workspace.CurrentCamera.FieldOfView = Settings.FOV end
    end))
    Bind(Player.Idled:Connect(function()
        if not Settings.AntiAFK then return end
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end)
    end))
    local hiddenParts = {}
    Appliers.HidePlayers = function(on)
        if on then return end
        for part in pairs(hiddenParts) do
            if part.Parent then part.LocalTransparencyModifier = 0 end
        end
        hiddenParts = {}
    end
   
    task.spawn(function()
        while not Hub.UnLoaded do
            if Settings.HidePlayers then
                for _, p in ipairs(Players:GetPlayers()) do
                    if p ~= Player and p.Character then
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
    Appliers.FpsCap = function(v)
        if setfpscap then
            pcall(setfpscap, v)
        end
        if setfflag then
            pcall(setfflag, "TaskSchedulerTargetFps", tostring(v))
        end
    end
    local LAG_FX = { ParticleEmitter = true, Trail = true, Smoke = true, Fire = true, Sparkles = true, Beam = true }
    local lagFx, lagShadows = {}, nil
    local function killFx(d)
        if LAG_FX[d.ClassName] and d.Enabled then
            lagFx[d] = true
            d.Enabled = false
        end
    end
   
    Appliers.AntiLag = function(on)
        if on then
            if lagShadows == nil then lagShadows = Lighting.GlobalShadows end
            Lighting.GlobalShadows = false
            for _, d in ipairs(Workspace:GetDescendants()) do killFx(d) end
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
   
    Bind(Workspace.DescendantAdded:Connect(function(d)
        if Settings.AntiLag then killFx(d) end
    end))
    local fbSaved
    Appliers.Fullbright = function(on)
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
   
    Bind(RunService.Heartbeat:Connect(function()
        if not Settings.Fullbright then return end
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.FogEnd = 1e9
        Lighting.GlobalShadows = false
        Lighting.Ambient = Color3.new(1, 1, 1)
        Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
    end))
    local function topSpeed(name)
        local s = RideSpecs and RideSpecs[name]
        return s and s.TopSpeed or 0
    end
   
    task.spawn(function()
        while not Hub.UnLoaded do
            if Settings.AutoBuyRide and GetRides and BuyRide then
                local ok, rides = pcall(function() return GetRides:InvokeServer() end)
                if ok and type(rides) == "table" then
                    local best, cash, pick = 0, tonumber(Player:GetAttribute("Cash")) or 0, nil
                    for _, r in ipairs(rides) do
                        if r.Owned then
                            best = math.max(best, topSpeed(r.Name))
                        end
                    end
                    for _, r in ipairs(rides) do
                        local price = tonumber(r.Price) or 0
                        if not r.Owned and not r.RobuxOnly and not r.Event and price > 0 and price <= cash then
                            local speed = topSpeed(r.Name)
                            if speed > best then
                                best = speed
                                pick = r
                            end
                        end
                    end
                    if pick then
                        local okb, bought = pcall(function() return BuyRide:InvokeServer(pick.Name) end)
                        if okb and bought then
                            Session.ridesBought += 1
                            WindUI:Notify({ Title = "Auto Buy", Content = "Bought " .. pick.Name, Icon = "check", Duration = 3 })
                        end
                    end
                end
            end
            task.wait(20)
        end
    end)
    task.spawn(function()
        while not Hub.UnLoaded do
            local cash = tonumber(Player:GetAttribute("Cash")) or 0
           
            if Settings.AutoBuyBasic and OpenCase then
                if cash >= 100 then
                    pcall(function() OpenCase:InvokeServer("Street", 1) end)
                end
            end
           
            if Settings.AutoBuySticker and OpenCase then
                if cash >= 100 then
                    pcall(function() OpenCase:InvokeServer("Stickers", 1) end)
                end
            end
           
            if Settings.AutoBuyCharm and OpenCase then
                if cash >= 100 then
                    pcall(function() OpenCase:InvokeServer("Charms", 1) end)
                end
            end
            task.wait(1)
        end
    end)
    task.spawn(function()
        while not Hub.UnLoaded do
            if GetQuests and (Settings.AutoQuests or (Settings.AutoWheelie and Settings.QuestHelpers)) then
                local ok, list = pcall(function() return GetQuests:InvokeServer() end)
                if ok and type(list) == "table" then
                    questsData = list
                    for i, q in ipairs(Settings.AutoQuests and ClaimQuest and list or {}) do
                        local ready = (q.NextAt or 0) <= os.time() and (q.Progress or 0) >= (q.Target or math.huge)
                        if ready then
                            local okc, claimed = pcall(function() return ClaimQuest:InvokeServer(i) end)
                            if okc and claimed then
                                Session.quests += 1
                                task.wait(0.4)
                            end
                        end
                    end
                end
            end
            task.wait(5)
        end
    end)
    local function claimAll(claim)
        for _ = 1, 20 do
            local ok, claimed = pcall(claim)
            if not (ok and claimed) then return end
            Session.achievements += 1
            task.wait(0.3)
        end
    end
    task.spawn(function()
        while not Hub.UnLoaded do
            if Settings.AutoAchievements and ClaimAchievement and AchievementConfig then
                for _, a in ipairs(AchievementConfig.Achievements or {}) do
                    claimAll(function() return ClaimAchievement:InvokeServer(a.Id) end)
                end
                if ClaimAchievementReward then claimAll(function() return ClaimAchievementReward:InvokeServer() end) end
            end
            task.wait(30)
        end
    end)
    local Spinbot = { enabled = false, speed = 1, connection = nil, humanoid = nil, originalAutoRotate = nil }
   
    local function UpdateSpinbot()
        if Spinbot.connection then
            Spinbot.connection:Disconnect()
            Spinbot.connection = nil
        end
        if Spinbot.humanoid and Spinbot.humanoid.Parent and Spinbot.originalAutoRotate ~= nil then
            Spinbot.humanoid.AutoRotate = Spinbot.originalAutoRotate
        end
        Spinbot.humanoid = nil
        Spinbot.originalAutoRotate = nil
        if not Spinbot.enabled then return end
        Spinbot.connection = RunService.Heartbeat:Connect(function(deltaTime)
            if not Spinbot.enabled then return end
            local char = Player.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if not hum or not root or hum.Health <= 0 then return end
            if Spinbot.humanoid ~= hum then
                if Spinbot.humanoid and Spinbot.humanoid.Parent and Spinbot.originalAutoRotate ~= nil then
                    Spinbot.humanoid.AutoRotate = Spinbot.originalAutoRotate
                end
                Spinbot.humanoid = hum
                Spinbot.originalAutoRotate = hum.AutoRotate
                hum.AutoRotate = false
            elseif hum.AutoRotate then
                hum.AutoRotate = false
            end
            root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(Spinbot.speed * 1440 * deltaTime), 0)
        end)
    end
    local SpeedGlitchConn = RunService.Heartbeat:Connect(function(deltaTime)
        if not Settings.SpeedGlitchEnabled then return end
        local char = Player.Character
        if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local root = char:FindFirstChild("HumanoidRootPart")
        if not hum or not root then return end
        if hum.MoveDirection.Magnitude > 0 and hum.FloorMaterial == Enum.Material.Air then
            root.CFrame = root.CFrame + hum.MoveDirection * Settings.SpeedGlitchPower * 15 * deltaTime
            local vel = root.AssemblyLinearVelocity
            if vel.Y < 0 then
                root.AssemblyLinearVelocity = Vector3.new(vel.X, vel.Y * 0.97, vel.Z)
            end
        end
    end)
    local InfoTab = Window:Tab({ Title = "Information", Icon = "info" })
    Window:Divider()
    local MainTab = Window:Tab({ Title = "Main", Icon = "house" })
    local FarmTab = Window:Tab({ Title = "Auto Farm", Icon = "pickaxe" })
    local TeleportTab = Window:Tab({ Title = "Teleports", Icon = "map-pin" })
    local VisualsTab = Window:Tab({ Title = "Visuals", Icon = "eye" })
    local ShopTab = Window:Tab({ Title = "Shop & Rewards", Icon = "shopping-cart" })
    local PlayerTab = Window:Tab({ Title = "Player", Icon = "user" })
    Window:Divider()
    local SettingsTab = Window:Tab({ Title = "Settings", Icon = "settings" })
    local tgSection = InfoTab:Section({ Title = "Telegram Channel", Icon = "link" })
    local tgParagraph = tgSection:Paragraph({
    Title = "Serva Hub",
    Desc = "Official Telegram Channel",
    Image = "rbxassetid://96742078632183",
    ImageSize = 50,
    Thumbnail = "rbxassetid://122571887362570",
    ThumbnailSize = 100,
    Locked = false,
    Buttons = {
        {
            Icon = "send",
            Title = "Copy Link",
            Callback = function()
      if setclipboard then
   setclipboard("https://t.me/ServaHub")
        WindUI:Notify({
                        Title = "Telegram | Serva Hub",
                        Content = "link has been copied successfully",
                        Duration = 1.5,
                        Icon = "check",                  
                    })
          end
     end,
         }
       } 
    })
    local DiscordSection = InfoTab:Section({ Title = "Discord Channel", Icon = "messages-square" })
DiscordSection:Paragraph({
    Title = "Serva Hub",
    Desc = "Official Discord Channel",
    Image = "rbxassetid://96742078632183",
    ImageSize = 50,
    Thumbnail = "rbxassetid://122571887362570",
    ThumbnailSize = 100,
    Locked = false,
    Buttons = {
        {
            Icon = "send",
            Title = "Copy Link",
            Callback = function()
        if setclipboard then
        setclipboard("https://discord.gg/CPKSKcddbP")
       WindUI:Notify({
                        Title = "Discord | Serva Hub",
                        Content = "link has been copied successfully",
                        Duration = 1.5,
                        Icon = "check",
                    })
                 end 
            end, 
           }
         }
    })        
        
    local changelogSection = InfoTab:Section({ Title = "Changelog", Icon = "history" })
   
    changelogSection:Paragraph({
        Title = "Version v1.3 — December 20, 2026",
        Desc = "+ Fixed Bugs and Add New Functions\n+ Removed Key System\n+ new design gui"
    })
     
    local creditsSection = InfoTab:Section({ Title = "Credits", Icon = "user-round-search" })
local Paragraph = creditsSection:Paragraph({
    Title = "Made By @ScepTsk",
    Desc = "I develop and maintain this hub in my free time updates come out regularly Found a bug or have an idea? Write to me on Telegram",
    Thumbnail = "",
    ThumbnailSize = 80,
    Locked = false,
    Buttons = {
        {
            Icon = "send",
            Title = "Copy Telegram Link",
            Callback = function()
    if setclipboard then
               setclipboard("https://t.me/ScepTsk")
               WindUI:Notify({ Title = "Telegram | @ScepTsk", Content = "link has been copied successfully", Icon = "check", Duration = 2 })
            end
      end,
        }
    }
})
  
    local multSection = MainTab:Section({ Title = "Multipliers", Icon = "zap" })
   
    multSection:Slider({
        Title = "Speed Multiplier",
        Value = { Min = 1, Max = 10, Default = 1 },
        Callback = function(v) SetSetting("SpeedMultiplier", v) end
    })
   
    multSection:Slider({
        Title = "Acceleration Rate",
        Value = { Min = 1, Max = 10, Default = 1 },
        Callback = function(v) SetSetting("AccelMultiplier", v) end
    })
    multSection:Slider({
        Title = "Max Speed",
        Value = { Min = 60, Max = 300, Default = 80, Rounding = 1 },
        Callback = function(v) SetSetting("LimitValue", v) end
    })
  
    local protectionSection = MainTab:Section({ Title = "Protection", Icon = "shield" })
    protectionSection:Toggle({ Title = "Anti Police", Value = Settings.AntiPolice, Callback = function(v) SetSetting("AntiPolice", v) end })
   
    Dropdown = protectionSection:Dropdown({
      Title = "Select Police Difficulty",
      Values = { "No Police", "Easy", "Hard" },
      Value = "Hard",
      Callback = function(option)
     
local Event = game:GetService("ReplicatedStorage").Remotes.Character.PoliceMode
  if option == "No Police" then
Event:FireServer("None")

 elseif option == "Easy" then
                      Event:FireServer("Easy")

 elseif option == "Hard" then
                     Event:FireServer("Hard")
           
          end         
    end
})
   
    protectionSection:Toggle({ Title = "Anti Crash", Value = Settings.AntiCrash, Callback = function(v) SetSetting("AntiCrash", v) end })
   
 local radioSection = MainTab:Section({ Title = "Radio", Icon = "audio-lines" })
    radioSection:Paragraph({
        Title = "Radio Options",
        Desc = "Manage your music and audio settings",      
     })
radioSection:Input({
    Title = "Radio Sound ID",
    Desc = "Enter the Roblox audio ID to play",
    Value = "",
    Type = "Input",
    Placeholder = "118019614961474",
    Callback = function(input)
   
        getgenv().CustomRadioID = tonumber(input)
    end
})

Input = radioSection:Input({
    Title = "Music Volume",
    Desc = "Default is 0.5. Values above 10 may be too loud",
    Value = "0.5",
    InputIcon = "volume-2",
    Type = "Input",
    Placeholder = "Enter radio volume",
    Callback = function(input)
         local value = tonumber(input)
if value then
  local player = game.Players.LocalPlayer
  local rides = workspace:FindFirstChild("Rides")
  local myRide = rides and rides:FindFirstChild("Ride_" .. player.Name)

  local seat = myRide and myRide:FindFirstChild("DriveSeat", true)
  local music = seat and seat:FindFirstChild("RideMusic")

if music then
                     music.Volume = value
                end
          end      
    end
})
Input = radioSection:Input({
    Title = "Music Speed",
    Desc = "Default is 1, 0.5 = slow, 2 = fast",
    Value = "1",
    InputIcon = "zap",
    Type = "Input",
    Placeholder = "Enter Music Speed",
    Callback = function(input)
         local speedvalue = tonumber(input)
if speedvalue then
   local player = game.Players.LocalPlayer
   local rides = workspace:FindFirstChild("Rides")
   local myRide = rides and rides:FindFirstChild("Ride_" .. player.Name)
   local seat = myRide and myRide:FindFirstChild("DriveSeat", true)
   local music = seat and seat:FindFirstChild("RideMusic")
  
if music then
        music.PlaybackSpeed = speedvalue
              end
        end
end
  
})   

    radioSection:Toggle({
        Title = "Mute Other Players Radios",
        Value = false,
        Callback = function(state)
local Event = game:GetService("ReplicatedStorage").Remotes.Settings.UpdateSetting
Event:FireServer(
    "MuteRideMusic", state)
                         
    end
}) 
     
       local function playRadio()
end
      local function stopRadio()
end
local Button = radioSection:Button({
    Title = "Play Radio",
    Icon = "play",
    Locked = false,
    Callback = function()
   
    firesignal(game.Players.LocalPlayer.PlayerGui.SpeedometerGui.Speedometer.MusicPanel.Play.Activated)
       
    end
})
local Button = radioSection:Button({
    Title = "Stop Play Radio",
    Icon = "volume-off",
    Locked = false,
    Callback = function()
   
    firesignal(game:GetService("Players").LocalPlayer.PlayerGui.SpeedometerGui.Speedometer.MusicPanel.Stop.Activated)
      
    end
})
 
local WheelieAutoSection = FarmTab:Section({ Title = "Wheelie Farm", Icon = "motorbike" })
local wStatusLabel = WheelieAutoSection:Paragraph({ Title = "Status", Desc = "Idle" })
local wStatsLabel = WheelieAutoSection:Paragraph({ Title = "Stats", Desc = "Money Gained: $0" })
WheelieAutoSection:Toggle({
    Title = "Auto Wheelie Farm",        
    Value = Settings.AutoWheelie,
    Callback = function(v) SetSetting("AutoWheelie", v) end
})
WheelieAutoSection:Slider({
    Title = "Balance Angle",
    Value = { Min = 0, Max = 90, Default = 60 },
    Callback = function(v) SetSetting("BalanceAngle", v) end
})

local backflipSection = FarmTab:Section({ Title = "BackFlip Farm", Icon = "refresh-cw" })
local bfStatusLabel = backflipSection:Paragraph({ Title = "Status", Desc = "Idle" })
local bfStatsLabel = backflipSection:Paragraph({ Title = "Stats", Desc = "Backflip: 0 | Money: $0" })
backflipSection:Slider({
    Title = "Backflip per Jump",
    Value = { Min = 1, Max = 6, Default = 6 },
    Callback = function(v) SetSetting("FlipCount", v) end
})
backflipSection:Toggle({
    Title = "Auto Backflip Farm",
    Value = Settings.AutoBackflip,
    Callback = function(v) SetSetting("AutoBackflip", v) end
})

local deliverySection = FarmTab:Section({ Title = "Delivery Farm", Icon = "map-pin" })
local delStatusLabel = deliverySection:Paragraph({ Title = "Status", Desc = "Idle" })
local delStatsLabel = deliverySection:Paragraph({ Title = "Stats", Desc = "Deliveries: 0 | Cash: $0" })
deliverySection:Toggle({
    Title = "Auto Delivery",
    Value = Settings.AutoDelivery,
    Callback = function(v) SetSetting("AutoDelivery", v) end
})

local locationsSection = TeleportTab:Section({ Title = "Locations", Icon = "map-pin" })
locationsSection:Button({
    Title = "Teleport to Farm Spot",
    Icon = "",
    Callback = function()
        tpToPosition(farmAnchor)
        task.wait(0.5)
    end
})
locationsSection:Button({
    Title = "Teleport to Spawn",
    Icon = "",
    Callback = function()
        game.Players.LocalPlayer.Character.HumanoidRootPart:PivotTo(workspace.SpawnLocation:GetPivot()) 
        task.wait(0.5)
   end
})   

locationsSection:Button({
    Title = "Teleport to Mega Skatepark",
    Icon = "",
    Callback = function()
        local Event = game:GetService("ReplicatedStorage").Remotes.Rides.FastTravel
        Event:InvokeServer("Stuntpark")     
        task.wait(0.5)
    end
})   

locationsSection:Button({
    Title = "Teleport to Small Skatepark",
    Icon = "",
    Callback = function()
        game.Players.LocalPlayer.Character.HumanoidRootPart:PivotTo(workspace.Map.Stuff.SkatePark:GetPivot())         
         task.wait(0.5)
    end
})    

locationsSection:Button({
    Title = "Teleport to Medium Skatepark",
    Icon = "",
    Callback = function()
        game.Players.LocalPlayer.Character.HumanoidRootPart:PivotTo(workspace.Map.Stuff.Skatepark.Street.Rail:GetPivot())   
        task.wait(0.5)
    end
})    

locationsSection:Button({
    Title = "Teleport to Tuning Shop",
    Icon = "",
    Callback = function()
        game.Players.LocalPlayer.Character.HumanoidRootPart:PivotTo(workspace.Dealership.TuningScenery.ring:GetPivot() + Vector3.new(0, 3, 0))  
        task.wait(0.5)
   end
})  

local npcSection = TeleportTab:Section({ Title = "NPCs", Icon = "user-round" })
npcSection:Button({
    Title = "Teleport to Delivery NPC",
    Icon = "",
    Callback = function()
        local npcPart = findDeliveryNPC()
        if npcPart and npcPart.Position then
            tpToPosition(npcPart.Position + Vector3.new(0, 0, 2))
        end   
        task.wait(0.5)
    end
})
npcSection:Button({
    Title = "Teleport to Delivery Customer NPC",
    Icon = "",
    Callback = function()
        local custPart = findDeliveryCustomer()
        if custPart and custPart.Position then
            tpToPosition(custPart.Position + Vector3.new(0, 0, 2))
        end   
        task.wait(0.5)
    end
})
npcSection:Button({
    Title = "Teleport to Rideout NPC",
    Icon = "",
    Callback = function()
        game.Players.LocalPlayer.Character.HumanoidRootPart:PivotTo(workspace.Map.Props.CheesemateRide.Body:GetPivot())         
        task.wait(0.5)
    end
})   

npcSection:Button({
    Title = "Teleport to Dealer NPC",
    Icon = "",
    Callback = function()
        game.Players.LocalPlayer.Character.HumanoidRootPart:PivotTo(workspace.Dealership.Rig["Devil Helmet"].Handle:GetPivot())          
        task.wait(0.5)
    end
})  

local selectedPlayerName = nil
local function getPlayersList()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= Player then table.insert(list, p.Name) end
    end
    return list
end
local playerSection = TeleportTab:Section({ Title = "Players", Icon = "users" })
playerDropdown = playerSection:Dropdown({
    Title = "Select Player",
    Values = getPlayersList(),
    Value = nil,
    AllowNone = true,
    Callback = function(option)
        selectedPlayerName = option
    end
})

playerSection:Button({
    Title = "Teleport to Selected",
    Icon = "",
    Callback = function()
       
    end
})

playerSection:Button({
    Title = "Teleport to Nearest",
    Icon = "",
    Callback = function()
       
    end
})
playerSection:Button({
    Title = "Teleport to Random",
    Icon = "",
    Callback = function()
       
    end
})

    
local espSection = VisualsTab:Section({ Title = "Esp Options", Icon = "eye" })
    

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local espEnabled = false
local connections = {}
   local Toggle = espSection:Toggle({
    Title = "Players ESP",
    Value = false,
    Callback = function(state)
   
    if getgenv().ScepTskESP then
   
    for _, v in ipairs(getgenv().ScepTskESP.connections) do
    v:Disconnect()
       end
 end 

getgenv().ScepTskESP = { connections = {}, enabled = false }
  
    local function addHighlight(character)
    if not character then return end
    if character:FindFirstChild("ESP_Highlight")
   then return end
   
    local Highlight = Instance.new("Highlight")
    Highlight.Name = "ESP_Highlight"
    Highlight.FillColor = Color3.fromRGB(0, 255, 0)
    Highlight.FillTransparency = 0.5
    Highlight.Parent = character
   
 end
local function removeHighlight(character)
   if not character then return end
local h = character:FindFirstChild("ESP_Highlight")
    if h then h:Destroy() end
end   

local function ScepTskPlayer(plr)
if plr == LocalPlayer then return end
if plr.Character then
     addHighlight(plr.Character)
end
table.insert(connections, plr.CharacterAdded:Connect(function(char)
if espEnabled then
     addHighlight(char)
            end
    end))
end
local function enableESP()
    for _, plr in ipairs(Players:GetPlayers()) do
    ScepTskPlayer(plr)
end
   table.insert(connections, Players.PlayerAdded:Connect(ScepTskPlayer))
end  

local function disableESP()
   for _, v in ipairs(connections) do 
v:Disconnect()
end
table.clear(connections)
for _, v in ipairs(Players:GetPlayers()) do
    removeHighlight(v.Character )
      end
end
if state then
  enableESP()
else
  disableESP()
      end 
end

})
 
local Connections = {}
espSection:Toggle({
   Title = "Scooters ESP",
   Value = false,
   Callback = function(state)
      local Rides = workspace.Rides
      local function Add(Model)
         if not Model:IsA("Model") then
            return
         end
         if Model:FindFirstChild("Esp") then
            return
         end
         local Highlight = Instance.new("Highlight")
         Highlight.Name = "Esp"
         Highlight.FillColor = Color3.fromRGB(255, 0, 0)
         Highlight.FillTransparency = 0.5
         Highlight.Parent = Model
     end
     local function Remove(Model)
         local Highlight = Model:FindFirstChild("Esp")
         if Highlight then
            Highlight:Destroy()
        end
     end
     if state then
        for _, v in ipairs(Rides:GetChildren()) do
           Add(v)
        end
        table.insert(Connections, Rides.ChildAdded:Connect(Add))
     else
         for _, v in ipairs(Connections) do
            v:Disconnect()
         end
         table.clear(Connections)
         for _, v in ipairs(Rides:GetChildren()) do
            Remove(v)
         end
      end
   end
})

 local Connections = {}

   espSection:Toggle({
   Title = "Police ESP",
   Value = false,
   Callback = function(state)
  
   end
})
     
    espSection:Toggle({ Title = "Customer ESP", Value = Settings.CustomerESP, Callback = function(v) SetSetting("CustomerESP", v) end })
    espSection:Toggle({ Title = "Quest ESP", Value = Settings.QuestESP, Callback = function(v) SetSetting("QuestESP", v) end })
   
  local CameraSection = VisualsTab:Section({ Title = "Camera & Lights", Icon = "camera" })
  
  
   CameraSection:Toggle({
   Title = "Camera Screen Stretch",
   Value = false,
   Callback = function(state)
      
       if not getgenv().StretchConn then
           getgenv().StretchConn = nil
           getgenv().StretchValue = 0.80
       end
      
       if getgenv().StretchConn then
           getgenv().StretchConn:Disconnect()
           getgenv().StretchConn = nil
       end
      
     
       if state then
           getgenv().StretchConn = game:GetService("RunService").RenderStepped:Connect(function()
               local cam = workspace.CurrentCamera
               if cam then
                   local cf = cam.CFrame
                   cam.CFrame = CFrame.fromMatrix(cf.Position, cf.RightVector, cf.UpVector * getgenv().StretchValue, -cf.LookVector)
               end
           end)
       end
   end
})
CameraSection:Input({
    Title = "Screen Stretch",
    Value = "0.80",
    Type = "Input",
    Placeholder = "0.80",
    Callback = function(input)
       
        getgenv().StretchValue = tonumber(input) or 0.80
    end
})
local Slider = CameraSection:Slider({
    Title = "Camera Fov", 
    Step = 1,
    Value = {
        Min = 70,
        Max = 110,
        Default = 70,
    },
    Callback = function(value)

local Event = game:GetService("ReplicatedStorage").Remotes.Settings.UpdateSetting
Event:FireServer(
    "CameraFov",
    value
)
    end
})
CameraSection:Dropdown({
    Title = "Time of Day",
    Values = { "Day", "Night" },
    Value = "Day",
    Callback = function(option)
   
local Event = game:GetService("ReplicatedStorage").Remotes.Settings.UpdateSetting
 if option == "Day" then
   Event:FireServer("DayCycle", false)

elseif option == "Night" then
   Event:FireServer("DayCycle", true)
       end
 end
})
local Toggle = CameraSection:Toggle({
    Title = "Weather Effects",
    Icon = "cloud-rain",
    Type = "Toggle",
    Value = false,
    Callback = function(state)
   
local Event = game:GetService("ReplicatedStorage").Remotes.Settings.UpdateSetting
 if state then
Event:FireServer("WeatherEffects", true)
 else
  
Event:FireServer("WeatherEffects", false)
      
          end
    end
})

local GamepassSection = VisualsTab:Section({ Title = "Gamepasses", Icon = "gem" })
local Button = GamepassSection:Button({
    Title = "Unlock Gamepass Skip Crate Animation",
    Icon = "play",
    Locked = false,
    Callback = function()
                           
       
    end
})
   
local shopSection = ShopTab:Section({ Title = "Auto Buy Selected Crates", Icon = "shopping-bag" })
shopSection:Toggle({
    Title = "Auto Open Sticker Pack",
    Icon = "play",
    Type = "Toggle",
    Value = false,
    Callback = function(state)
    getgenv().OpenSticker = state
while getgenv().OpenSticker and task.wait(1) do
local Event = game:GetService("ReplicatedStorage").Remotes.Cases.OpenCase
Event:InvokeServer(
    "Stickers",
    3
                        )                          
        end                            
    end
})
shopSection:Toggle({
    Title = "Auto Open Charms Crate",
    Icon = "play",
    Type = "Toggle",
    Value = false,
    Callback = function(state)
    getgenv().OpenCharms = state
while getgenv().OpenCharms and task.wait(1) do
local Event = game:GetService("ReplicatedStorage").Remotes.Cases.OpenCase
Event:InvokeServer(
    "Charms",
    3
                        )           
        end                                      
     end
})

shopSection:Toggle({
    Title = "Auto Open Basic Crate",
    Icon = "play",
    Type = "Toggle",
    Value = false,
    Callback = function(state)
    getgenv().OpenBasic = state
while getgenv().OpenBasic and task.wait(1) do
local Event = game:GetService("ReplicatedStorage").Remotes.Cases.OpenCase
Event:InvokeServer(
    "Street",
    3
                        )                                              
       end                                
    end
})
                                          
shopSection:Toggle({
    Title = "Auto Open Christmas Crate",
    Icon = "play",
    Type = "Toggle",
    Value = false,
    Callback = function(state)
    getgenv().OpenChristmas = state
while getgenv().OpenChristmas and task.wait(1) do
local Event = game:GetService("ReplicatedStorage").Remotes.Cases.OpenCase
Event:InvokeServer(
    "Christmas",
    3
                        )                             
        end                                                                                                
    end
})
   
    local claimSection = ShopTab:Section({ Title = "Auto Rewards", Icon = "award" })
    claimSection:Toggle({ Title = "Auto Claim Achievements", Value = Settings.AutoAchievements, Callback = function(v) SetSetting("AutoAchievements", v) end })
    claimSection:Toggle({ Title = "Auto Claim Quests", Value = Settings.AutoQuests, Callback = function(v) SetSetting("AutoQuests", v) end })
    claimSection:Toggle({ Title = "Auto Claim Daily Rewards", Value = Settings.AutoDaily, Callback = function(v) SetSetting("AutoDaily", v) end })
   
    claimSection:Toggle({
    Title = "Auto Claim Advent Calendar",
    Value = false,
    Callback = function(state)
    getgenv().AutoClaimAdvent = state
    task.spawn(function()
  while getgenv().AutoClaimAdvent do
local ClaimAdvent = game:GetService("ReplicatedStorage").Events.Christmas.Remotes.ClaimAdvent
for day = 1, 24 do
if not getgenv().AutoClaimAdvent then break end
pcall(function()
    ClaimAdvent:InvokeServer(day)
end)
    task.wait(0.3)
                 end
           task.wait(300)
        end
    end)
end
})    
                                     
    local moveSection = PlayerTab:Section({ Title = "Movement", Icon = "move" })
  
moveSection:Slider({
    Title = "WalkSpeed",
    Step = 1,
    Value = {
        Min = 16,
        Max = 500,
        Default = 16,
    },
    Callback = function(value)
    local player = game.Players.LocalPlayer player.Character.Humanoid.WalkSpeed = value
    end
})
moveSection:Slider({
    Title = "JumpPower",
    Step = 1,
    Value = {
        Min = 50,
        Max = 500,
        Default = 50,
    },
    Callback = function(value)
    local Hum = game.Players.LocalPlayer.Character.Humanoid
local Power = value
if Hum and Hum.UseJumpPower then
   Hum.JumpPower = Power
else
   Hum.JumpHeight = (Power ^ 2) / (2 * workspace.Gravity)
               end
    end
})
   
    moveSection:Slider({ Title = "Float Height", Value = { Min = 0, Max = 20, Default = Defaults.HipHeight, Rounding = 0.1 }, Callback = function(v) SetSetting("HipHeight", v) end })
    moveSection:Toggle({ Title = "Infinite Jump", Value = Settings.InfJump, Callback = function(v) SetSetting("InfJump", v) end })
    moveSection:Toggle({ Title = "Noclip", Value = Settings.Noclip, Callback = function(v) SetSetting("Noclip", v) end })
    moveSection:Toggle({ Title = "Fly", Value = Settings.Fly, Callback = function(v) SetSetting("Fly", v) end })
 
    moveSection:Toggle({
        Title = "Spinbot",
        Value = Settings.SpinBotEnabled,
        Callback = function(v)
            Settings.SpinBotEnabled = v
            Spinbot.enabled = v
            UpdateSpinbot()
        end
    })
    moveSection:Slider({
        Title = "Spinbot Speed",
        Value = { Min = 1, Max = 3, Default = 1, Rounding = 1 },
        Callback = function(v)
            Settings.SpinBotSpeed = v
            Spinbot.speed = v
        end
    })
    moveSection:Toggle({
        Title = "Speed Glitch Jump",
        Value = Settings.SpeedGlitchEnabled,
        Callback = function(v)
            SetSetting("SpeedGlitchEnabled", v)
        end
    })
    moveSection:Slider({
        Title = "Speed Glitch Power",
        Value = { Min = 1, Max = 5, Default = 2, Rounding = 1 },
        Callback = function(v)
            SetSetting("SpeedGlitchPower", v)
        end
    })
  
moveSection:Button({
    Title = "Teleport Tool",
    Locked = false,
    Callback = function()
   
local Tool = Instance.new("Tool")
Tool.Name = "Teleport Tool"
Tool.RequiresHandle = false
Tool.Parent = game.Players.LocalPlayer.Backpack
 Tool.Activated:Connect(function()

local mouse = game.Players.LocalPlayer:GetMouse()
local char = game.Players.LocalPlayer.Character
local root = game.Players.LocalPlayer.Character.HumanoidRootPart
 if root and mouse then
local targetPos = mouse.Hit.Position + Vector3.new(0, 3, 0)
root.CFrame = CFrame.new(targetPos)
root.AssemblyLinearVelocity = Vector3.zero
               end      
        end)
  end
})
moveSection:Button({
    Title = "Jerk Off",
    Locked = false,
    Callback = function()
        local player = game.Players.LocalPlayer
        local backpack = player:FindFirstChildOfClass("Backpack")
        if not backpack then return end
       
        local oldTool = backpack:FindFirstChild("Jerk Off")
        if oldTool then oldTool:Destroy() end
        local tool = Instance.new("Tool")
        tool.Name = "Jerk Off R15"
        tool.RequiresHandle = false
        tool.Parent = backpack
        local currentTrack = nil
        local animId = "rbxassetid://698251653"
        tool.Equipped:Connect(function()
            local char = player.Character
            local humanoid = char and char:FindFirstChildOfClass("Humanoid")
           
            if humanoid then
                local anim = Instance.new("Animation")
                anim.AnimationId = animId
               
                currentTrack = humanoid:LoadAnimation(anim)
                currentTrack.Priority = Enum.AnimationPriority.Action4
                currentTrack.Looped = false
                currentTrack:Play()
                currentTrack.TimePosition = 0.58
                currentTrack:AdjustSpeed(0.4)
                           
                task.spawn(function()
                    while currentTrack do
                        if not currentTrack.IsPlaying then
                            break
                        end
                        if currentTrack.TimePosition >= 0.63 then
                            currentTrack.TimePosition = 0.58
                        end
                        task.wait(0.05)
                    end
                end)
            end
        end)
        tool.Unequipped:Connect(function()
            if currentTrack then
                currentTrack:Stop()
                currentTrack = nil
            end
        end)
    end
})

local miscSection = SettingsTab:Section({ Title = "Misc", Icon = "shield" })
 
local VirtualUser = cloneref(game:GetService("VirtualUser"))
    miscSection:Toggle({
    Title = "Anti AFK V1 (detection risk)",
    Value = false,
    Callback = function(v)
        SetSetting("AntiAFK", v)
        if v then
            if not getgenv().AntiAFKConn then
                getgenv().AntiAFKConn = Bind(Player.Idled:Connect(function()
                    pcall(function()
                        VirtualUser:CaptureController()
                        VirtualUser:ClickButton2(Vector2.new())
                    end)
                end))
            end
        elseif getgenv().AntiAFKConn then
            getgenv().AntiAFKConn:Disconnect()
            getgenv().AntiAFKConn = nil
        end
    end
})


local VirtualInputManager = cloneref(game:GetService("VirtualInputManager"))

miscSection:Toggle({
    Title = "Anti AFK V2 (Undetected Beta)",
    Value = false,
    Callback = function(state)
        if getgenv().Wevorn_AntiAfkVerV2 then
            getgenv().Wevorn_AntiAfkVerV2:Disconnect()
            getgenv().Wevorn_AntiAfkVerV2 = nil
        end

        if state then
            getgenv().Wevorn_AntiAfkVerV2 = Player.Idled:Connect(function()
                pcall(function()
                    VirtualInputManager:SendMouseButtonEvent(0, 10000, 0, true, game, 0)
                    VirtualInputManager:SendMouseButtonEvent(0, 10000, 0, false, game, 0)
                end)
            end)
        end
    end
})

    miscSection:Toggle({ Title = "Quick Interact", Value = Settings.QuickInteract, Callback = function(v) SetSetting("QuickInteract", v) end })
    local perfSection = SettingsTab:Section({ Title = "Optimization", Icon = "activity" })
    perfSection:Toggle({ Title = "Hide Players", Value = Settings.HidePlayers, Callback = function(v) SetSetting("HidePlayers", v) end })
perfSection:Slider({
    Title = "FPS Unlock",
    Value = { Min = 15, Max = 240, Default = 120, Rounding = 5 },
    Callback = function(v)
   if setfpscap then
 pcall(setfpscap, v)
end 

 if setfflag then
pcall(setfflag, "TaskSchedulerTargetFps", tostring(v))
      end
end
})
perfSection:Toggle({ Title = "Anti Lag", Value = Settings.AntiLag, Callback = function(v) SetSetting("AntiLag", v) end })
  
    local FpsTag, PingTag, ExecTag
    local uiSection = SettingsTab:Section({ Title = "UI Settings", Icon = "monitor" })
   
    uiSection:Slider({ Title = "Transparency", Value = { Min = 0, Max = 0.6, Default = 0, Rounding = 0.05 }, Callback = function(v) pcall(function() Window:SetBackgroundImageTransparency(v) end) end })
   
    uiSection:Button({ Title = "Toggle UI (Hide/Show)", Icon = "eye-off", Callback = function()
        pcall(function() Window:Close() end)
    end })
       
    uiSection:Keybind({
        Title = "Toggle UI KeyBind",
        Value = "H",
        Callback = function()
            pcall(function() Window:Toggle() end)
        end
    })
           
Toggle = uiSection:Toggle({
    Title = "Show/Hide | Fps counter Tag",
    Value = false,
    Callback = function(state)    

if state then
   if not FpsTag then
      FpsTag = Window:Tag({ Title = "FPS: --", Icon = "gauge", Color = Color3.fromHex("#B4B4B4"), Radius = 8, TextSize = 11 })
   end
else
if FpsTag then
   pcall(function() FpsTag:Destroy() 
end) 
      FpsTag = nil
          end
    end
end 
}) 

Toggle = uiSection:Toggle({
    Title = "Show/Hide | Ping counter Tag",
    Value = false,
    Callback = function(state)
   
if state then
 if not PingTag then
    PingTag = Window:Tag({ Title = "Ping: --", Icon = "wifi", Color = Color3.fromHex("#B4B4B4"), Radius = 8, TextSize = 11 })
end
 else
    if PingTag then
   pcall(function() PingTag:Destroy()
end)
 PingTag = nil
            end
      end
end

})   

Toggle = uiSection:Toggle({
    Title = "Show/Hide | Executor info Tag",
    Value = false,
    Callback = function(state)
   
if state then
 if not ExecTag then
 ExecTag = Window:Tag({
        Title = (identifyexecutor and identifyexecutor() or "Unknown"),
        Icon = "cpu",
        Color = Color3.fromHex("#B4B4B4"),
        Radius = 8,
        TextSize = 11
    })
 end 
else
      if ExecTag then
 pcall(function() ExecTag:Destroy()
end) 
  ExecTag = nil
             end
       end
end  
})   
             
    local uiVisible = true
    local function toggleUI()
        uiVisible = not uiVisible
        pcall(function()
            Window:SetVisibility(uiVisible)
        end)
    end
    task.spawn(function()
        while not Hub.UnLoaded do
            task.wait(1)
            pcall(function()
                if Settings.AutoBackflip then
                    bfStatusLabel:SetDesc(bfDebug or "Idle")
                    bfStatsLabel:SetDesc(string.format("Flips: %d | Money: $%d", Session.backflips, Session.flipCash))
                else
                    bfStatusLabel:SetDesc("Idle")
                end
                if Settings.AutoDelivery then
                    local labels = { idle = "Idle", toNPC = "-> NPC", takeOrder = "Taking order...",
                        toCustomer = "-> Customer", giveOrder = "Delivering...", wait = "Waiting..." }
                    delStatusLabel:SetDesc(labels[deliveryState] or deliveryState)
                    local rate = deliveryStats.done > 0
                        and math.floor(deliveryStats.cash / math.max((os.clock() - deliveryStats.startedAt) / 3600, 0.001))
                        or 0
                    delStatsLabel:SetDesc(string.format("Deliveries: %d | Cash: $%d | Rate: $%d/h",
                        deliveryStats.done, deliveryStats.cash, rate))
                else
                    delStatusLabel:SetDesc("Idle")
                end
               
                if Settings.AutoWheelie then
                    if wPhase == "wheelie" then
                        wStatusLabel:SetDesc("Farming (Circling)")
                    else
                        wStatusLabel:SetDesc(wPhase:sub(1,1):upper() .. wPhase:sub(2) .. "...")
                    end
                   
                    local currentCash = tonumber(Player:GetAttribute("Cash")) or 0
                    local gained = math.max(0, currentCash - Session.startCash)
                    wStatsLabel:SetDesc(string.format("Money Gained: $%d", gained))
                else
                    wStatusLabel:SetDesc("Idle")
                    wStatsLabel:SetDesc("Money Gained: $0")
                end
            end)
        end
    end)
    pcall(function()
    FpsTag = Window:Tag({ Title = "FPS: --", Icon = "gauge", Color = Color3.fromHex("#B4B4B4"), Radius = 8, TextSize = 11 })
    PingTag = Window:Tag({ Title = "Ping: --", Icon = "wifi", Color = Color3.fromHex("#B4B4B4"), Radius = 8, TextSize = 11 })
    ExecTag = Window:Tag({
        Title = (identifyexecutor and identifyexecutor() or "Unknown"),
        Icon = "cpu",
        Color = Color3.fromHex("#B4B4B4"),
        Radius = 8,
        TextSize = 11
    })
end)
    local frames, lastTick = 0, os.clock()
    local fallbackFps = 0
    Bind(RunService.RenderStepped:Connect(function()
        frames += 1
        local now = os.clock()
        if now - lastTick >= 1 then
            fallbackFps = frames
            frames = 0
            lastTick = now
        end
    end))
    task.spawn(function()
        while not Hub.UnLoaded do
            task.wait(0.5)
            if FpsTag then
                local fps = fallbackFps
                local manager = Stats:FindFirstChild("FrameRateManager")
                local RenderAverage = manager and manager:FindFirstChild("RenderAverage")
                if RenderAverage then
                    local ok, ms = pcall(function() return RenderAverage:GetValue() end)
                    if ok and type(ms) == "number" and ms > 0 then fps = math.floor(1000 / ms) end
                end
                pcall(function()
                    FpsTag:SetTitle("FPS: " .. fps)
                end)
            end
            if PingTag then
                local ping = Player:GetNetworkPing() * 1000
                pcall(function()
                    PingTag:SetTitle("Ping: " .. math.floor(ping + 0.5))
                end)
            end
        end
    end)
