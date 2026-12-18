-- VioletUI + Flight Menu (Clean Rebuild)
-- Use as a LocalScript in your own Roblox experience (StarterPlayerScripts).

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then return end

-- Replace with your uploaded Roblox image asset ID.
local LOGO_ASSET_ID = "rbxassetid://0"

local Theme = {
    Bg = Color3.fromRGB(22, 11, 38),
    BgTop = Color3.fromRGB(36, 16, 66),
    Card = Color3.fromRGB(40, 20, 68),
    CardHover = Color3.fromRGB(54, 27, 92),
    Stroke = Color3.fromRGB(110, 62, 180),
    Accent = Color3.fromRGB(168, 92, 255),
    AccentSoft = Color3.fromRGB(210, 170, 255),
    Text = Color3.fromRGB(246, 238, 255),
    SubText = Color3.fromRGB(190, 166, 226),
    TrackOff = Color3.fromRGB(62, 38, 96),
    TrackOn = Color3.fromRGB(150, 74, 246),
    Danger = Color3.fromRGB(255, 102, 168),
}

local Connections = {}
local function connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(Connections, connection)
    return connection
end

local function create(className, props)
    local instance = Instance.new(className)
    local parent = props.Parent
    props.Parent = nil
    for key, value in pairs(props) do
        instance[key] = value
    end
    instance.Parent = parent
    return instance
end

local function tween(instance, duration, props, style, direction)
    local animation = TweenService:Create(instance,
        TweenInfo.new(duration, style or Enum.EasingStyle.Quint,
            direction or Enum.EasingDirection.Out), props)
    animation:Play()
    return animation
end

local function round(parent, radius)
    return create("UICorner", {
        Parent = parent,
        CornerRadius = radius == "full" and UDim.new(1, 0) or UDim.new(0, radius),
    })
end

local function border(parent, color, thickness, transparency)
    return create("UIStroke", {
        Parent = parent,
        Color = color,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })
end

local playerGui = LocalPlayer:WaitForChild("PlayerGui")
local oldGui = playerGui:FindFirstChild("VioletUI_Flight")
if oldGui then oldGui:Destroy() end

local screenGui = create("ScreenGui", {
    Name = "VioletUI_Flight",
    Parent = playerGui,
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

local BASE_W, BASE_H = 540, 360
local userScale = 1
local window = create("Frame", {
    Name = "Window",
    Parent = screenGui,
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(BASE_W, BASE_H),
    BackgroundColor3 = Theme.Bg,
    BorderSizePixel = 0,
    ClipsDescendants = true,
})
round(window, 14)
border(window, Theme.Stroke, 1.5, 0.15)
local winScale = create("UIScale", { Parent = window, Scale = 1 })

local function updateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    local fit = math.clamp(math.min((viewport.X - 24) / BASE_W,
        (viewport.Y - 24) / BASE_H), 0.45, 1)
    winScale.Scale = fit * userScale
end
updateScale()
connect(workspace:GetPropertyChangedSignal("CurrentCamera"), updateScale)
if workspace.CurrentCamera then
    connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), updateScale)
end

local topbar = create("Frame", {
    Parent = window, Size = UDim2.new(1, 0, 0, 52),
    BackgroundColor3 = Theme.BgTop, BorderSizePixel = 0,
})
round(topbar, 14)
create("Frame", {
    Parent = topbar, Position = UDim2.new(0, 0, 1, -14),
    Size = UDim2.new(1, 0, 0, 14), BackgroundColor3 = Theme.BgTop,
    BorderSizePixel = 0,
})

local logoFrame = create("Frame", {
    Parent = topbar, AnchorPoint = Vector2.new(0, 0.5),
    Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(34, 34),
    BackgroundColor3 = Theme.Card, BorderSizePixel = 0, ClipsDescendants = true,
})
round(logoFrame, 8)
border(logoFrame, Theme.Accent, 1.2, 0.2)
local hasLogo = LOGO_ASSET_ID ~= "rbxassetid://0" and LOGO_ASSET_ID ~= ""
create("ImageLabel", {
    Parent = logoFrame, Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1, Image = LOGO_ASSET_ID,
    ScaleType = Enum.ScaleType.Crop, Visible = hasLogo,
})
create("TextLabel", {
    Parent = logoFrame, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
    Text = "NV", TextColor3 = Theme.AccentSoft, TextSize = 13,
    Font = Enum.Font.GothamBlack, Visible = not hasLogo,
})
create("TextLabel", {
    Parent = topbar, BackgroundTransparency = 1,
    Position = UDim2.new(0, 54, 0, 0), Size = UDim2.new(1, -160, 1, 0),
    Text = "Violet UI  •  Flight", TextColor3 = Theme.Text,
    TextSize = 15, Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
})

local function headerButton(label, rightOffset, hoverColor)
    local button = create("TextButton", {
        Parent = topbar, AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -rightOffset, 0.5, 0),
        Size = UDim2.fromOffset(28, 28), BackgroundColor3 = Theme.Card,
        Text = label, TextColor3 = Theme.Text, TextSize = 15,
        Font = Enum.Font.GothamBold, AutoButtonColor = false,
        BorderSizePixel = 0,
    })
    round(button, 8)
    connect(button.MouseEnter, function()
        tween(button, 0.15, { BackgroundColor3 = hoverColor or Theme.Accent })
    end)
    connect(button.MouseLeave, function()
        tween(button, 0.15, { BackgroundColor3 = Theme.Card })
    end)
    return button
end

local closeBtn = headerButton("×", 12, Theme.Danger)
local minBtn = headerButton("−", 46, Theme.Accent)

local body = create("ScrollingFrame", {
    Parent = window, Position = UDim2.fromOffset(16, 64),
    Size = UDim2.new(1, -32, 1, -80), BackgroundTransparency = 1,
    BorderSizePixel = 0, ScrollBarThickness = 3,
    ScrollBarImageColor3 = Theme.Accent, CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
})
create("UIListLayout", {
    Parent = body, Padding = UDim.new(0, 10),
    SortOrder = Enum.SortOrder.LayoutOrder,
})

local toast = create("Frame", {
    Parent = screenGui, AnchorPoint = Vector2.new(0.5, 1),
    Position = UDim2.new(0.5, 0, 1, 50), Size = UDim2.fromOffset(0, 34),
    AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Theme.CardHover,
    BorderSizePixel = 0, ZIndex = 20,
})
round(toast, 10)
border(toast, Theme.Accent, 1, 0.2)
create("UIPadding", {
    Parent = toast, PaddingLeft = UDim.new(0, 16),
    PaddingRight = UDim.new(0, 16),
})
local toastLabel = create("TextLabel", {
    Parent = toast, BackgroundTransparency = 1,
    Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X,
    Text = "", TextColor3 = Theme.Text, TextSize = 13,
    Font = Enum.Font.GothamMedium, ZIndex = 21,
})
local toastCounter = 0
local function notify(message)
    toastCounter += 1
    local id = toastCounter
    toastLabel.Text = tostring(message)
    tween(toast, 0.3, { Position = UDim2.new(0.5, 0, 1, -24) }, Enum.EasingStyle.Back)
    task.delay(2, function()
        if id == toastCounter and toast.Parent then
            tween(toast, 0.25, { Position = UDim2.new(0.5, 0, 1, 50) })
        end
    end)
end

local layoutIndex = 0
local function nextOrder()
    layoutIndex += 1
    return layoutIndex
end

local function addSection(title)
    create("TextLabel", {
        Parent = body, BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 20), Text = title,
        TextColor3 = Theme.AccentSoft, TextSize = 13,
        Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = nextOrder(),
    })
end

local function createCard(height)
    local card = create("Frame", {
        Parent = body, Size = UDim2.new(1, 0, 0, height),
        BackgroundColor3 = Theme.Card, BorderSizePixel = 0,
        LayoutOrder = nextOrder(),
    })
    round(card, 10)
    border(card, Theme.Stroke, 1, 0.45)
    return card
end

local function addToggle(title, description, default, callback)
    local card = createCard(58)
    create("TextLabel", {
        Parent = card, BackgroundTransparency = 1,
        Position = UDim2.fromOffset(14, 10), Size = UDim2.new(1, -86, 0, 20),
        Text = title, TextColor3 = Theme.Text, TextSize = 14,
        Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left,
    })
    create("TextLabel", {
        Parent = card, BackgroundTransparency = 1,
        Position = UDim2.fromOffset(14, 30), Size = UDim2.new(1, -86, 0, 18),
        Text = description, TextColor3 = Theme.SubText, TextSize = 12,
        Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left,
    })
    local track = create("Frame", {
        Parent = card, AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(48, 26),
        BackgroundColor3 = default and Theme.TrackOn or Theme.TrackOff,
        BorderSizePixel = 0,
    })
    round(track, "full")
    local knob = create("Frame", {
        Parent = track, AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, default and 35 or 13, 0.5, 0),
        Size = UDim2.fromOffset(18, 18), BackgroundColor3 = Theme.Text,
        BorderSizePixel = 0,
    })
    round(knob, "full")
    local hitbox = create("TextButton", {
        Parent = card, Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1, Text = "",
    })
    local state = default == true
    local function setState(value, silent)
        state = value == true
        tween(track, 0.2, { BackgroundColor3 = state and Theme.TrackOn or Theme.TrackOff })
        tween(knob, 0.25, { Position = UDim2.new(0, state and 35 or 13, 0.5, 0) }, Enum.EasingStyle.Back)
        if not silent and callback then task.spawn(callback, state) end
    end
    connect(hitbox.MouseButton1Click, function() setState(not state, false) end)
    return setState
end

local function addSlider(title, minValue, maxValue, defaultValue, suffix, callback)
    local card = createCard(64)
    create("TextLabel", {
        Parent = card, BackgroundTransparency = 1,
        Position = UDim2.fromOffset(14, 10), Size = UDim2.new(1, -100, 0, 20),
        Text = title, TextColor3 = Theme.Text, TextSize = 14,
        Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left,
    })
    local valueLabel = create("TextLabel", {
        Parent = card, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -14, 0, 10), Size = UDim2.fromOffset(80, 20),
        Text = tostring(defaultValue) .. (suffix or ""),
        TextColor3 = Theme.AccentSoft, TextSize = 13,
        Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Right,
    })
    local bar = create("Frame", {
        Parent = card, Position = UDim2.fromOffset(14, 42),
        Size = UDim2.new(1, -28, 0, 6), BackgroundColor3 = Theme.TrackOff,
        BorderSizePixel = 0,
    })
    round(bar, "full")
    local alpha = math.clamp((defaultValue - minValue) / (maxValue - minValue), 0, 1)
    local fill = create("Frame", {
        Parent = bar, Size = UDim2.fromScale(alpha, 1),
        BackgroundColor3 = Theme.Accent, BorderSizePixel = 0,
    })
    round(fill, "full")
    local dragging = false
    local function setFromX(x)
        local width = math.max(bar.AbsoluteSize.X, 1)
        local ratio = math.clamp((x - bar.AbsolutePosition.X) / width, 0, 1)
        local value = math.floor(minValue + ratio * (maxValue - minValue) + 0.5)
        fill.Size = UDim2.fromScale(ratio, 1)
        valueLabel.Text = tostring(value) .. (suffix or "")
        if callback then callback(value) end
    end
    connect(bar.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            body.ScrollingEnabled = false
            setFromX(input.Position.X)
        end
    end)
    connect(UserInputService.InputChanged, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            setFromX(input.Position.X)
        end
    end)
    connect(UserInputService.InputEnded, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
            body.ScrollingEnabled = true
        end
    end)
end

local function addButton(title, description, callback)
    local card = createCard(56)
    create("TextLabel", {
        Parent = card, BackgroundTransparency = 1,
        Position = UDim2.fromOffset(14, 9), Size = UDim2.new(1, -28, 0, 20),
        Text = title, TextColor3 = Theme.Text, TextSize = 14,
        Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left,
    })
    create("TextLabel", {
        Parent = card, BackgroundTransparency = 1,
        Position = UDim2.fromOffset(14, 29), Size = UDim2.new(1, -28, 0, 18),
        Text = description, TextColor3 = Theme.SubText, TextSize = 12,
        Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left,
    })
    local button = create("TextButton", {
        Parent = card, Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1, Text = "",
    })
    connect(button.MouseEnter, function() tween(card, 0.15, { BackgroundColor3 = Theme.CardHover }) end)
    connect(button.MouseLeave, function() tween(card, 0.15, { BackgroundColor3 = Theme.Card }) end)
    connect(button.MouseButton1Click, function()
        if callback then task.spawn(callback) end
    end)
end

-- Flight controller: intended for testing in your own experience.
local Flight = {
    Enabled = false,
    Speed = 60,
    NoClip = true,
    Velocity = nil,
    Gyro = nil,
    SavedCollide = {},
}

local function getCharacterParts()
    local character = LocalPlayer.Character
    if not character then return nil, nil, nil end
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root then return nil, nil, nil end
    return character, humanoid, root
end

local function clearFlightForces()
    if Flight.Velocity then Flight.Velocity:Destroy(); Flight.Velocity = nil end
    if Flight.Gyro then Flight.Gyro:Destroy(); Flight.Gyro = nil end
    for part, canCollide in pairs(Flight.SavedCollide) do
        if part and part.Parent then part.CanCollide = canCollide end
    end
    table.clear(Flight.SavedCollide)
end

local setFlightToggle
local function setFlight(active)
    Flight.Enabled = active
    local character, humanoid, root = getCharacterParts()
    if active then
        if not character or not humanoid or not root then
            Flight.Enabled = false
            if setFlightToggle then setFlightToggle(false, true) end
            notify("Character not ready")
            return
        end
        clearFlightForces()
        humanoid.PlatformStand = true
        local velocity = Instance.new("BodyVelocity")
        velocity.Name = "VioletFlightVelocity"
        velocity.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        velocity.Velocity = Vector3.zero
        velocity.Parent = root
        Flight.Velocity = velocity
        local gyro = Instance.new("BodyGyro")
        gyro.Name = "VioletFlightGyro"
        gyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
        gyro.P = 1e4
        gyro.CFrame = root.CFrame
        gyro.Parent = root
        Flight.Gyro = gyro
        notify("Flight Enabled")
    else
        clearFlightForces()
        if humanoid then humanoid.PlatformStand = false end
        notify("Flight Disabled")
    end
end

local floatBtn = create("TextButton", {
    Name = "FloatingToggle", Parent = screenGui,
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 48, 0.5, 0),
    Size = UDim2.fromOffset(52, 52), BackgroundColor3 = Theme.BgTop,
    Text = "", AutoButtonColor = false, BorderSizePixel = 0,
    ClipsDescendants = true,
})
round(floatBtn, "full")
border(floatBtn, Theme.Accent, 2, 0.15)
create("ImageLabel", {
    Parent = floatBtn, Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1, Image = LOGO_ASSET_ID,
    ScaleType = Enum.ScaleType.Crop, Visible = hasLogo,
})
create("TextLabel", {
    Parent = floatBtn, Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1, Text = "NV", TextColor3 = Theme.AccentSoft,
    TextSize = 16, Font = Enum.Font.GothamBlack, Visible = not hasLogo,
})

addSection("Flight Menu")
setFlightToggle = addToggle("Enable Flight", "Fly using movement controls + camera direction", false, setFlight)
addSlider("Flight Speed", 16, 200, Flight.Speed, " spd", function(value)
    Flight.Speed = value
end)
addToggle("Flight NoClip", "Pass through parts while flying", true, function(value)
    Flight.NoClip = value
    if not value then
        for part, canCollide in pairs(Flight.SavedCollide) do
            if part and part.Parent then part.CanCollide = canCollide end
        end
        table.clear(Flight.SavedCollide)
    end
end)

addSection("UI Controls")
addToggle("Floating Button", "Show or hide the NV floating button", true, function(value)
    floatBtn.Visible = value
end)
addSlider("UI Scale", 60, 130, 100, "%", function(value)
    userScale = value / 100
    updateScale()
end)
addButton("Keybind Info", "RightControl: UI  |  F: Flight", function()
    notify("UI: RightControl  |  Flight: F")
end)

local unloaded = false
local function unload()
    if unloaded then return end
    unloaded = true
    setFlight(false)
    for _, connection in ipairs(Connections) do
        connection:Disconnect()
    end
    table.clear(Connections)
    if screenGui.Parent then screenGui:Destroy() end
end
addButton("Unload UI", "Disable flight and remove UI cleanly", unload)

connect(RunService.RenderStepped, function()
    if not Flight.Enabled then return end
    local character, humanoid, root = getCharacterParts()
    local camera = workspace.CurrentCamera
    if not character or not humanoid or not root or not camera then return end
    if not Flight.Velocity or not Flight.Gyro then
        setFlight(true)
        return
    end
    local moveDirection = humanoid.MoveDirection
    local vertical = 0
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.E) then vertical += 1 end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then vertical -= 1 end
    local cameraLook = camera.CFrame.LookVector
    local cameraRight = camera.CFrame.RightVector
    local horizontal = Vector3.new(cameraLook.X, 0, cameraLook.Z)
    if horizontal.Magnitude > 0.001 then horizontal = horizontal.Unit end
    local forwardInput = moveDirection:Dot(horizontal)
    local rightInput = moveDirection:Dot(cameraRight)
    local direction = (cameraLook * forwardInput) + (cameraRight * rightInput) + Vector3.new(0, vertical, 0)
    if direction.Magnitude > 1 then direction = direction.Unit end
    Flight.Velocity.Velocity = direction * Flight.Speed
    Flight.Gyro.CFrame = CFrame.lookAt(root.Position, root.Position + cameraLook)
    if Flight.NoClip then
        for _, descendant in ipairs(character:GetDescendants()) do
            if descendant:IsA("BasePart") then
                if Flight.SavedCollide[descendant] == nil then
                    Flight.SavedCollide[descendant] = descendant.CanCollide
                end
                descendant.CanCollide = false
            end
        end
    end
end)

connect(LocalPlayer.CharacterAdded, function()
    if Flight.Enabled then
        task.wait(0.25)
        if Flight.Enabled then setFlight(true) end
    end
end)

local isOpen = true
local isCollapsed = false
local function setOpen(state)
    isOpen = state
    window.Visible = state
end
connect(closeBtn.MouseButton1Click, function() setOpen(false) end)
connect(minBtn.MouseButton1Click, function()
    isCollapsed = not isCollapsed
    local targetSize = isCollapsed and UDim2.fromOffset(BASE_W, 52) or UDim2.fromOffset(BASE_W, BASE_H)
    tween(window, 0.3, { Size = targetSize })
end)
connect(floatBtn.Activated, function()
    if not unloaded then setOpen(not isOpen) end
end)

local dragWindow, windowStart, windowPosition = false, nil, nil
connect(topbar.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragWindow = true
        windowStart = input.Position
        windowPosition = window.Position
    end
end)

local dragFloat, floatStart, floatPosition, floatMoved = false, nil, nil, false
connect(floatBtn.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragFloat = true
        floatMoved = false
        floatStart = input.Position
        floatPosition = floatBtn.Position
    end
end)

connect(UserInputService.InputChanged, function(input)
    if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
    if dragWindow then
        local delta = input.Position - windowStart
        window.Position = UDim2.new(windowPosition.X.Scale, windowPosition.X.Offset + delta.X,
            windowPosition.Y.Scale, windowPosition.Y.Offset + delta.Y)
    end
    if dragFloat then
        local delta = input.Position - floatStart
        if delta.Magnitude > 6 then floatMoved = true end
        if floatMoved then
            floatBtn.Position = UDim2.new(floatPosition.X.Scale, floatPosition.X.Offset + delta.X,
                floatPosition.Y.Scale, floatPosition.Y.Offset + delta.Y)
        end
    end
end)

connect(UserInputService.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragWindow = false
        if dragFloat then
            dragFloat = false
            if not floatMoved and not unloaded then setOpen(not isOpen) end
        end
    end
end)

connect(UserInputService.InputBegan, function(input, processed)
    if processed or unloaded then return end
    if input.KeyCode == Enum.KeyCode.RightControl then
        setOpen(not isOpen)
    elseif input.KeyCode == Enum.KeyCode.F then
        setFlightToggle(not Flight.Enabled, false)
    end
end)

notify("Violet UI loaded")
