-- Blox Fruits | SHack All-In-One | Made by Iris
if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then return end

local ok, isBF = pcall(function()
    return ReplicatedStorage:FindFirstChild("Remotes") ~= nil
end)
if not (ok and isBF) then
    warn("[SHack] Not in Blox Fruits - aborting.")
    return
end

if getgenv().SHack and getgenv().SHack.destroy then
    pcall(function() getgenv().SHack.destroy() end)
end

local CONFIG = {
    autoFarm = false, autoClick = false, autoHaki = false, autoBuso = false,
    autoKen = false, autoObserve = false, fastAttack = false,
    autoAbility = false, autoStats = false,
    walkSpeed = 16, jumpPower = 50, clickDelay = 0.1, hakiInterval = 1.0,
    farmRange = 300, farmHeight = 3,
}

local function getRemotes() return ReplicatedStorage:FindFirstChild("Remotes") end
local function fireRemote(name, ...)
    local remotes = getRemotes()
    if not remotes then return false end
    local remote = remotes:FindFirstChild(name)
    if not remote or not remote:IsA("RemoteEvent") then return false end
    return (pcall(function() remote:FireServer(...) end))
end
local function getCharacter() return LocalPlayer.Character end
local function getHumanoid()
    local c = getCharacter(); if not c then return nil end
    return c:FindFirstChildOfClass("Humanoid")
end
local function getRoot()
    local c = getCharacter(); if not c then return nil end
    return c:FindFirstChild("HumanoidRootPart")
end
local function setWalkSpeed(s) local h = getHumanoid(); if h then h.WalkSpeed = s end end
local function setJumpPower(p) local h = getHumanoid(); if h then h.JumpPower = p end end

local conns = {}
local threads = {}
local function track(c) table.insert(conns, c) end

track(RunService.Heartbeat:Connect(function()
    if not CONFIG.autoClick then return end
    pcall(function()
        VirtualUser:Button1Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
        VirtualUser:Button1Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
    end)
    task.wait(CONFIG.clickDelay)
end))

track(RunService.Heartbeat:Connect(function()
    if not CONFIG.fastAttack then return end
    local char = getCharacter()
    local tool = char and char:FindFirstChildOfClass("Tool")
    if tool then pcall(function() tool:Activate() end) end
end))

table.insert(threads, task.spawn(function()
    while CONFIG.autoHaki or CONFIG.autoBuso or CONFIG.autoKen or CONFIG.autoObserve do
        if CONFIG.autoHaki then fireRemote("CommEmit") end
        if CONFIG.autoBuso then fireRemote("Busoshoku") end
        if CONFIG.autoKen then fireRemote("Ken") end
        if CONFIG.autoObserve then fireRemote("Observation") end
        task.wait(CONFIG.hakiInterval)
    end
end))

table.insert(threads, task.spawn(function()
    while CONFIG.autoAbility do
        local char = getCharacter()
        if char then
            for _, v in ipairs(char:GetChildren()) do
                if v:IsA("Tool") then pcall(function() v:Activate() end) end
            end
        end
        task.wait(0.25)
    end
end))

table.insert(threads, task.spawn(function()
    while CONFIG.autoStats do
        fireRemote("StatEvent", "Melee"); fireRemote("StatEvent", "Defense")
        fireRemote("StatEvent", "Sword"); fireRemote("StatEvent", "Gun")
        fireRemote("StatEvent", "Blox Fruit")
        task.wait(1.0)
    end
end))

local function getNearestEnemy()
    local root = getRoot(); if not root then return nil end
    local best = nil
    local bestDist = CONFIG.farmRange
    local container = workspace:FindFirstChild("Enemies") or workspace
    for _, obj in ipairs(container:GetDescendants()) do
        if obj:IsA("Model") and obj ~= getCharacter() then
            local hum = obj:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                local part = obj:FindFirstChild("HumanoidRootPart")
                if part then
                    local d = (part.Position - root.Position).Magnitude
                    if d < bestDist then bestDist = d; best = obj end
                end
            end
        end
    end
    return best
end

track(RunService.Heartbeat:Connect(function()
    if not CONFIG.autoFarm then return end
    local root = getRoot()
    local target = getNearestEnemy()
    if root and target then
        local tPart = target:FindFirstChild("HumanoidRootPart")
        if tPart then
            root.CFrame = CFrame.new(tPart.Position + Vector3.new(0, CONFIG.farmHeight, 0))
        end
    end
end))

track(LocalPlayer.Idled:Connect(function()
    pcall(function()
        VirtualUser:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
        task.wait(1)
        VirtualUser:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
    end)
end))

-- Splash
local sg = Instance.new("ScreenGui")
sg.Name = "SHackSplash"; sg.ResetOnSpawn = false; sg.IgnoreGuiInset = true
sg.DisplayOrder = 999; sg.Parent = CoreGui

local sf = Instance.new("Frame")
sf.Size = UDim2.fromOffset(320, 120)
sf.Position = UDim2.new(0.5, -160, 0.5, -60)
sf.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
sf.BorderSizePixel = 0; sf.BackgroundTransparency = 1; sf.Parent = sg
Instance.new("UICorner", sf).CornerRadius = UDim.new(0, 10)
local ss = Instance.new("UIStroke", sf)
ss.Color = Color3.fromRGB(90, 160, 220); ss.Thickness = 1.5

local st = Instance.new("TextLabel", sf)
st.Size = UDim2.new(1, 0, 0, 40); st.Position = UDim2.new(0, 0, 0, 16)
st.BackgroundTransparency = 1; st.Text = "SHack | Blox Fruits"
st.TextColor3 = Color3.fromRGB(235, 235, 245)
st.Font = Enum.Font.GothamBold; st.TextSize = 20; st.TextTransparency = 1

local sb = Instance.new("TextLabel", sf)
sb.Size = UDim2.new(1, 0, 0, 24); sb.Position = UDim2.new(0, 0, 0, 56)
sb.BackgroundTransparency = 1; sb.Text = "Made by Iris"
sb.TextColor3 = Color3.fromRGB(120, 180, 230)
sb.Font = Enum.Font.Gotham; sb.TextSize = 14; sb.TextTransparency = 1

local sbar = Instance.new("Frame", sf)
sbar.Size = UDim2.new(0.8, 0, 0, 4); sbar.Position = UDim2.new(0.1, 0, 1, -18)
sbar.BackgroundColor3 = Color3.fromRGB(40, 40, 48); sbar.BorderSizePixel = 0
Instance.new("UICorner", sbar).CornerRadius = UDim.new(0, 2)
local sfill = Instance.new("Frame", sbar)
sfill.Size = UDim2.new(0, 0, 1, 0)
sfill.BackgroundColor3 = Color3.fromRGB(90, 160, 220); sfill.BorderSizePixel = 0
Instance.new("UICorner", sfill).CornerRadius = UDim.new(0, 2)

TweenService:Create(sf, TweenInfo.new(0.35), {BackgroundTransparency = 0}):Play()
TweenService:Create(st, TweenInfo.new(0.4), {TextTransparency = 0}):Play()
TweenService:Create(sb, TweenInfo.new(0.6), {TextTransparency = 0}):Play()
TweenService:Create(sfill, TweenInfo.new(1.6), {Size = UDim2.new(1, 0, 1, 0)}):Play()

task.delay(2.0, function()
    local o = TweenService:Create(sf, TweenInfo.new(0.4), {BackgroundTransparency = 1})
    local ot = TweenService:Create(st, TweenInfo.new(0.4), {TextTransparency = 1})
    local os = TweenService:Create(sb, TweenInfo.new(0.4), {TextTransparency = 1})
    o:Play(); ot:Play(); os:Play(); o.Completed:Wait(); sg:Destroy()
end)

-- Main UI
local gui = Instance.new("ScreenGui")
gui.Name = "SHackUI"; gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.IgnoreGuiInset = true; gui.Parent = CoreGui

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.fromOffset(240, 400)
frame.Position = UDim2.new(0, 20, 0.5, -200)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
frame.BorderSizePixel = 0; frame.Active = true; frame.Draggable = true
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)
local fstroke = Instance.new("UIStroke", frame)
fstroke.Color = Color3.fromRGB(90, 90, 110); fstroke.Thickness = 1

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1, -32, 0, 32)
title.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
title.Text = "SHack | Blox Fruits"
title.TextColor3 = Color3.fromRGB(230, 230, 240)
title.Font = Enum.Font.GothamBold; title.TextSize = 14
Instance.new("UICorner", title).CornerRadius = UDim.new(0, 8)

local minBtn = Instance.new("TextButton", frame)
minBtn.Size = UDim2.fromOffset(24, 24)
minBtn.Position = UDim2.new(1, -28, 0, 4)
minBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
minBtn.Text = "-"; minBtn.TextColor3 = Color3.fromRGB(220, 220, 230)
minBtn.Font = Enum.Font.GothamBold; minBtn.TextSize = 16
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

local scroll = Instance.new("ScrollingFrame", frame)
scroll.Size = UDim2.new(1, -8, 1, -64)
scroll.Position = UDim2.new(0, 4, 0, 36)
scroll.BackgroundTransparency = 1; scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 4; scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
local layout = Instance.new("UIListLayout", scroll)
layout.Padding = UDim.new(0, 4); layout.SortOrder = Enum.SortOrder.LayoutOrder

local footer = Instance.new("TextLabel", frame)
footer.Size = UDim2.new(1, -8, 0, 18)
footer.Position = UDim2.new(0, 4, 1, -22)
footer.BackgroundTransparency = 1; footer.Text = "Made by Iris"
footer.TextColor3 = Color3.fromRGB(120, 180, 230)
footer.Font = Enum.Font.Gotham; footer.TextSize = 11

local collapsed = false
local fullSize = UDim2.fromOffset(240, 400)
local miniSize = UDim2.fromOffset(240, 32)
minBtn.MouseButton1Click:Connect(function()
    collapsed = not collapsed
    scroll.Visible = not collapsed; footer.Visible = not collapsed
    TweenService:Create(frame, TweenInfo.new(0.2), {Size = collapsed and miniSize or fullSize}):Play()
    minBtn.Text = collapsed and "+" or "-"
end)

local function makeToggle(name, default, callback)
    local btn = Instance.new("TextButton", scroll)
    btn.Size = UDim2.new(1, 0, 0, 28)
    btn.BackgroundColor3 = default and Color3.fromRGB(60, 130, 90) or Color3.fromRGB(40, 40, 48)
    btn.Text = "  " .. name; btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.TextColor3 = Color3.fromRGB(220, 220, 230)
    btn.Font = Enum.Font.Gotham; btn.TextSize = 12; btn.AutoButtonColor = false
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    local state = default
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.BackgroundColor3 = state and Color3.fromRGB(60, 130, 90) or Color3.fromRGB(40, 40, 48)
        pcall(callback, state)
    end)
end

local function makeSlider(name, min, max, default, callback)
    local holder = Instance.new("Frame", scroll)
    holder.Size = UDim2.new(1, 0, 0, 44)
    holder.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
    Instance.new("UICorner", holder).CornerRadius = UDim.new(0, 6)
    local label = Instance.new("TextLabel", holder)
    label.Size = UDim2.new(1, -12, 0, 20)
    label.Position = UDim2.new(0, 6, 0, 2)
    label.BackgroundTransparency = 1
    label.Text = name .. ": " .. tostring(default)
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextColor3 = Color3.fromRGB(220, 220, 230)
    label.Font = Enum.Font.Gotham; label.TextSize = 12
    local bar = Instance.new("TextButton", holder)
    bar.Size = UDim2.new(1, -12, 0, 10)
    bar.Position = UDim2.new(0, 6, 0, 26)
    bar.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
    bar.Text = ""; bar.AutoButtonColor = false
    Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 5)
    local fill = Instance.new("Frame", bar)
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(90, 160, 220)
    fill.BorderSizePixel = 0
    Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 5)
    local dragging = false
    local function update(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local val = math.floor(min + (max - min) * rel + 0.5)
        fill.Size = UDim2.new(rel, 0, 1, 0)
        label.Text = name .. ": " .. tostring(val)
        pcall(callback, val)
    end
    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; update(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            update(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

local function header(text)
    local l = Instance.new("TextLabel", scroll)
    l.Size = UDim2.new(1, 0, 0, 20)
    l.BackgroundTransparency = 1; l.Text = text
    l.TextColor3 = Color3.fromRGB(140, 140, 160)
    l.Font = Enum.Font.GothamBold; l.TextSize = 11
    l.TextXAlignment = Enum.TextXAlignment.Left
end

header("COMBAT")
makeToggle("Auto Click", CONFIG.autoClick, function(s) CONFIG.autoClick = s end)
makeToggle("Fast Attack", CONFIG.fastAttack, function(s) CONFIG.fastAttack = s end)
makeToggle("Auto Ability", CONFIG.autoAbility, function(s) CONFIG.autoAbility = s end)
header("FARM")
makeToggle("Auto Farm", CONFIG.autoFarm, function(s) CONFIG.autoFarm = s end)
makeSlider("Farm Range", 50, 1000, CONFIG.farmRange, function(v) CONFIG.farmRange = v end)
makeSlider("Farm Height", 0, 20, CONFIG.farmHeight, function(v) CONFIG.farmHeight = v end)
header("HAKI")
makeToggle("Auto Haki", CONFIG.autoHaki, function(s) CONFIG.autoHaki = s end)
makeToggle("Auto Buso", CONFIG.autoBuso, function(s) CONFIG.autoBuso = s end)
makeToggle("Auto Ken", CONFIG.autoKen, function(s) CONFIG.autoKen = s end)
makeToggle("Auto Observe", CONFIG.autoObserve, function(s) CONFIG.autoObserve = s end)
header("STATS")
makeToggle("Auto Stats", CONFIG.autoStats, function(s) CONFIG.autoStats = s end)
header("MOVEMENT")
makeSlider("WalkSpeed", 16, 200, CONFIG.walkSpeed, function(v)
    CONFIG.walkSpeed = v; setWalkSpeed(v)
end)
makeSlider("JumpPower", 50, 300, CONFIG.jumpPower, function(v)
    CONFIG.jumpPower = v; setJumpPower(v)
end)
header("UTILITY")
local stopBtn = Instance.new("TextButton", scroll)
stopBtn.Size = UDim2.new(1, 0, 0, 28)
stopBtn.BackgroundColor3 = Color3.fromRGB(150, 50, 60)
stopBtn.Text = "  Stop All"; stopBtn.TextXAlignment = Enum.TextXAlignment.Left
stopBtn.TextColor3 = Color3.fromRGB(240, 240, 240)
stopBtn.Font = Enum.Font.GothamBold; stopBtn.TextSize = 12
Instance.new("UICorner", stopBtn).CornerRadius = UDim.new(0, 6)
stopBtn.MouseButton1Click:Connect(function()
    CONFIG.autoFarm = false; CONFIG.autoClick = false; CONFIG.fastAttack = false
    CONFIG.autoAbility = false; CONFIG.autoStats = false; CONFIG.autoHaki = false
    CONFIG.autoBuso = false; CONFIG.autoKen = false; CONFIG.autoObserve = false
end)

local mobileBtn = Instance.new("TextButton", gui)
mobileBtn.Size = UDim2.fromOffset(48, 48)
mobileBtn.Position = UDim2.new(0, 12, 0.5, 220)
mobileBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
mobileBtn.Text = "S"; mobileBtn.TextColor3 = Color3.fromRGB(120, 180, 230)
mobileBtn.Font = Enum.Font.GothamBold; mobileBtn.TextSize = 20
Instance.new("UICorner", mobileBtn).CornerRadius = UDim.new(1, 0)
local mbstroke = Instance.new("UIStroke", mobileBtn)
mbstroke.Color = Color3.fromRGB(90, 160, 220); mbstroke.Thickness = 1.5
mobileBtn.Active = true; mobileBtn.Draggable = true
mobileBtn.MouseButton1Click:Connect(function()
    frame.Visible = not frame.Visible
end)

UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        frame.Visible = not frame.Visible
    end
end)

getgenv().SHack = {
    config = CONFIG,
    ui = gui,
    setWalkSpeed = function(v) CONFIG.walkSpeed = v; setWalkSpeed(v) end,
    setJumpPower = function(v) CONFIG.jumpPower = v; setJumpPower(v) end,
    toggleUI = function() frame.Visible = not frame.Visible end,
    stopAll = function()
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
        for _, t in ipairs(threads) do pcall(function() task.cancel(t) end) end
    end,
    destroy = function()
        for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
        for _, t in ipairs(threads) do pcall(function() task.cancel(t) end) end
        if gui then gui:Destroy() end
    end,
}

print("[SHack] All-In-One loaded | Made by Iris")