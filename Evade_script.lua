-- > Serva Hub | Game: Evade [ Farm Event ] <
    -- > Serva Hub | Status: Keyless ( No Key ) <
        -- > Serva Hub | Developed By @ScepTsk <
            -- > Serva Hub | Telegram: https://t.me/ServaHub <
                 -- > Serva Hub | Discord: https://discord.gg/CPKSKcddbP <

local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()

WindUI:Notify({
    Title = "Serva Hub",
    Content = "Script loaded successfully",
    Icon = "check",
    Duration = 3,
})

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local Stats = game:GetService("Stats")
local VirtualUser = game:GetService("VirtualUser")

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

local function Gradient(text, startColor, endColor)
    local result = ""
    local length = #text
    for i = 1, length do
        local t = (i - 1) / math.max(length - 1, 1)
        local r = math.floor(startColor.R * 255 + (endColor.R * 255 - startColor.R * 255) * t)
        local g = math.floor(startColor.G * 255 + (endColor.G * 255 - startColor.G * 255) * t)
        local b = math.floor(startColor.B * 255 + (endColor.B * 255 - startColor.B * 255) * t)
        local char = text:sub(i, i)
        result = result .. string.format('<font color="rgb(%d,%d,%d)">%s</font>', r, g, b, char)
    end
    return result
end

local windowTitle = Gradient("Serva Hub", Color3.fromRGB(245, 247, 250), Color3.fromRGB(145, 150, 160))

local Window = WindUI:CreateWindow({
    Title = windowTitle,
    Icon = "rbxassetid://108351258826772",
    IconSize = 35,
    Author = '<font color="rgb(255,255,255)">Evade</font>',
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
        Color = ColorSequence.new(Color3.fromHex("#B4B4B4"), Color3.fromHex("#FFFFFF")),
        Enabled = true,
        Draggable = true,
    })
end)

Window:Tag({
    Title = "Keyless",
    Icon = "lock-open",
    Color = Color3.fromHex("#B4B4B4"),
    Radius = 8,
})

local FpsTag

pcall(function()
    FpsTag = Window:Tag({
        Title = "FPS: --",
        Icon = "gauge",
        Color = Color3.fromHex("#B4B4B4"),
        Radius = 8,
        TextSize = 11,
    })
end)

local frames, lastTick = 0, os.clock()
local fallbackFps = 0

RunService.RenderStepped:Connect(function()
    frames += 1
    local now = os.clock()
    if now - lastTick >= 1 then
        fallbackFps = frames
        frames = 0
        lastTick = now
    end
end)

task.spawn(function()
    while true do
        task.wait(0.5)
        if not FpsTag then continue end
        local fps = fallbackFps
        local manager = Stats:FindFirstChild("FrameRateManager")
        local RenderAverage = manager and manager:FindFirstChild("RenderAverage")
        if RenderAverage then
            local ok, ms = pcall(function() return RenderAverage:GetValue() end)
            if ok and type(ms) == "number" and ms > 0 then
                fps = math.floor(1000 / ms)
            end
        end
        pcall(function()
            FpsTag:SetTitle("FPS: " .. fps)
        end)
    end
end)

local PingTag

pcall(function()
    PingTag = Window:Tag({
        Title = "Ping: --",
        Icon = "wifi",
        Color = Color3.fromHex("#B4B4B4"),
        Radius = 8,
        TextSize = 11,
    })
end)

task.spawn(function()
    while true do
        task.wait(0.5)
        if not PingTag then continue end
        local ping = LP:GetNetworkPing() * 1000
        pcall(function()
            PingTag:SetTitle("Ping: " .. math.floor(ping + 0.5))
        end)
    end
end)

local Tab = Window:Tab({
    Title = "Information",
    Icon = "info",
    Locked = false,
})

local Tab2 = Window:Tab({
    Title = "Main",
    Icon = "house",
    Locked = false,
})

local Tab3 = Window:Tab({
    Title = "Visuals",
    Icon = "eye",
    Locked = false,
})

local Tab4 = Window:Tab({
    Title = "Settings",
    Icon = "settings",
    Locked = false,
})

local telegramSection = Tab:Section({ Title = "Telegram Channel", Icon = "send" })

local telegramParagraph = telegramSection:Paragraph({
    Title = "Serva Hub",
    Desc = "Official channel of Serva Hub",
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

local discordSection = Tab:Section({ Title = "Discord Channel", Icon = "messages-square" })

local discordParagraph = discordSection:Paragraph({
    Title = "Serva Hub",
    Desc = "Discord Channel of Serva Hub",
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

local creditsSection = Tab:Section({ Title = "Credits", Icon = "user-round-search" })

local creditsParagraph = creditsSection:Paragraph({
    Title = "Credits:",
    Desc = "This Script Fully Made By @ScepTsk",
    Thumbnail = "",
    ThumbnailSize = 80,
    Locked = false,
})

local MainSection = Tab2:Section({ Title = "Main", Icon = "house" })

MainSection:Toggle({
    Title = "Auto Farm Event",
    Icon = "play",
    Type = "Toggle",
    Value = false,
    Callback = function(state)
        _G.AutoFarmEvent = state

        task.spawn(function()
            while _G.AutoFarmEvent do
                local player = game:GetService("Players").LocalPlayer
                local character = player.Character
                local root = character and character:FindFirstChild("HumanoidRootPart")

                if root then
                    pcall(function()
                        local tickets = workspace.Effects.Tickets:GetChildren()
                        if #tickets > 0 then
                            root.CFrame = CFrame.new(tickets[1].HumanoidRootPart.Position)
                        end
                    end)

                    pcall(function()
                        local closest, dist = nil, 30
                        for _, entity in pairs(workspace.Players:GetChildren()) do
                            if entity:GetAttribute("AI") == true and entity:FindFirstChild("HumanoidRootPart") then
                                local mag = (root.Position - entity.HumanoidRootPart.Position).Magnitude
                                if mag < dist then
                                    dist = mag
                                    closest = entity
                                end
                            end
                        end

                        if closest then
                            local spawns = {}
                            for _, spot in pairs(workspace.Map.ItemSpawns:GetChildren()) do
                                if spot.Name == "ItemSpawn" then
                                    table.insert(spawns, spot)
                                end
                            end
                            if #spawns > 0 then
                                root.CFrame = spawns[math.random(1, #spawns)].CFrame
                            end
                        end
                    end)
                end

                task.wait(0.2)
            end
        end)
    end
})



local toggleNextBots = MainSection:Toggle({
    Title = "Anti NextBots",
    Icon = "play",
    Type = "Toggle",
    Value = false,
    Callback = function(state)
        getgenv().AntiNextBots = state

        if state then
            task.spawn(function()
                while getgenv().AntiNextBots do
                    local char = Players.LocalPlayer.Character
                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local nearest, nearestDist = nil, 30
                        local playersFolder = workspace:FindFirstChild("Players")
                        if playersFolder then
                            for _, bot in ipairs(playersFolder:GetChildren()) do
                                if bot:GetAttribute("AI") == true and bot:FindFirstChild("HumanoidRootPart") then
                                    local d = (hrp.Position - bot.HumanoidRootPart.Position).Magnitude
                                    if d < nearestDist then
                                        nearest, nearestDist = bot, d
                                    end
                                end
                            end
                        end

                        if nearest then
                            local map = workspace:FindFirstChild("Map")
                            local itemSpawns = map and map:FindFirstChild("ItemSpawns")
                            if itemSpawns then
                                local list = {}
                                for _, obj in ipairs(itemSpawns:GetChildren()) do
                                    if obj.Name == "ItemSpawn" and obj:IsA("BasePart") then
                                        table.insert(list, obj)
                                    end
                                end
                                if #list > 0 then
                                    local pick = list[math.random(1, #list)]
                                    hrp.CFrame = pick.CFrame
                                end
                            end
                        end
                    end
                    task.wait(0.2)
                end
            end)
        end
    end
})

local antiAFKConn = nil

local ToggleAntiAFK = MainSection:Toggle({
    Title = "Anti AFK",
    Icon = "play",
    Type = "Toggle",
    Value = false,
    Callback = function(state)
        if state then
            if not antiAFKConn then
                antiAFKConn = Players.LocalPlayer.Idled:Connect(function()
                    VirtualUser:CaptureController()
                    VirtualUser:ClickButton2(Vector2.new(0, 0))
                end)
            end
        else
            if antiAFKConn then
                antiAFKConn:Disconnect()
                antiAFKConn = nil
            end
        end
    end
})

local uiVisible = true
local function toggleUI()
    uiVisible = not uiVisible
    pcall(function()
        Window:Toggle()
    end)
end

MainSection:Keybind({
    Title = "Toggle UI Keybind",
    Value = "H",
    Callback = function()
        toggleUI()
    end,
})


local VisualsSection = Tab3:Section({ Title = "Camera & Lights", Icon = "eye" })

local Lighting = game:GetService("Lighting")
local FullBrightSaved = nil

local toggleFullBright = VisualsSection:Toggle({
    Title = "FullBright",
    Icon = "play",
    Type = "Toggle",
    Value = false,
    Callback = function(state)
        if state then
            if not FullBrightSaved then
                FullBrightSaved = {
                    Brightness = Lighting.Brightness,
                    ClockTime = Lighting.ClockTime,
                    FogEnd = Lighting.FogEnd,
                    GlobalShadows = Lighting.GlobalShadows,
                    Ambient = Lighting.Ambient,
                    OutdoorAmbient = Lighting.OutdoorAmbient,
                }
            end
            Lighting.Brightness = 3
            Lighting.ClockTime = 14
            Lighting.FogEnd = 1e9
            Lighting.GlobalShadows = false
            Lighting.Ambient = Color3.new(1, 1, 1)
            Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
        else
            if FullBrightSaved then
                Lighting.Brightness = FullBrightSaved.Brightness
                Lighting.ClockTime = FullBrightSaved.ClockTime
                Lighting.FogEnd = FullBrightSaved.FogEnd
                Lighting.GlobalShadows = FullBrightSaved.GlobalShadows
                Lighting.Ambient = FullBrightSaved.Ambient
                Lighting.OutdoorAmbient = FullBrightSaved.OutdoorAmbient
                FullBrightSaved = nil
            end
        end
    end
})

local Slider = VisualsSection:Slider({
    Title = "Custom FOV",   
    Step = 1,
    Value = {
        Min = 70,
        Max = 100,
        Default = 70,
    },
    Callback = function(value)
   
local Event = game:GetService("ReplicatedStorage").Shared.UserData.Remotes.SetSetting
Event:FireServer(
    "FOV",
    value
)
    end
})

local RunService = game:GetService("RunService")

getgenv().StretchConn = getgenv().StretchConn or nil
getgenv().StretchValue = getgenv().StretchValue or 0.80

local toggleStretch = VisualsSection:Toggle({
    Title = "Camera Screen Stretch",
    Value = false,
    Callback = function(state)
        if getgenv().StretchConn then
            getgenv().StretchConn:Disconnect()
            getgenv().StretchConn = nil
        end

        if state then
            getgenv().StretchConn = RunService.RenderStepped:Connect(function()
                local cam = workspace.CurrentCamera
                if cam then
                    local cf = cam.CFrame
                    cam.CFrame = CFrame.fromMatrix(cf.Position, cf.RightVector, cf.UpVector * getgenv().StretchValue, -cf.LookVector)
                end
            end)
        end
    end
})

local inputStretch = VisualsSection:Input({
    Title = "Screen Stretch",
    Value = "0.80",
    Type = "Input",
    Placeholder = "0.80",
    Callback = function(input)
        getgenv().StretchValue = tonumber(input) or 0.80
    end
})


local SettingsSection = Tab4:Section({ Title = "Optimization", Icon = "settings-2" })

SettingsSection:Slider({
    Title = "FPS Unlock",
    Step = 5,
    Value = {
        Min = 15,
        Max = 240,
        Default = 60,
    },
    Callback = function(value)
        if setfpscap then
            pcall(setfpscap, value)
        end
        if setfflag then
            pcall(setfflag, "TaskSchedulerTargetFps", tostring(value))
        end
    end,
})

local SetSetting = game:GetService("ReplicatedStorage").Shared.UserData.Remotes.SetSetting

local Toggle = SettingsSection:Toggle({
    Title = "Anti Lag",
    Icon = "play",
    Type = "Toggle",
    Value = false,
    Callback = function(state)
        pcall(function()
            SetSetting:FireServer("LowGraphics", state)
        end)
    end
})
