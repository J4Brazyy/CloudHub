-- main.lua inside your GitHub
print("CloudHub Loaded ✅")

-- your key system / GUI goes here
-- Place this script in StarterPlayerScripts as a LocalScript

local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local function getChar()
    return LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
end
local Character = getChar()
LocalPlayer.CharacterAdded:Connect(function() Character = getChar() end)
local function getHRP() return Character and Character:FindFirstChild("HumanoidRootPart") end

--== Notification ==
pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "Mag Script Ready",
        Text = "Get near a tool to mag (any tool with a Handle)",
        Duration = 5,
        Icon = ""
    })
end)

--== Hitbox Setup ==
local HITBOX_MIN, HITBOX_MAX = 3, 25
local hitboxSize, hitbox = 5, nil
local function createHitbox()
    local box = Instance.new("Part")
    box.Name = "LocalMagHitbox"
    box.Shape = Enum.PartType.Ball
    box.Size = Vector3.new(hitboxSize, hitboxSize, hitboxSize)
    box.Transparency = 0.5
    box.Color = Color3.fromRGB(0,145,255)
    box.Material = Enum.Material.ForceField
    box.Anchored = true
    box.CanCollide = false
    box.CanTouch = false
    box.CanQuery = false
    box.CastShadow = false
    box.Parent = workspace
    box.LocalTransparencyModifier = 0.5
    return box
end
local function updateHitboxSize() if hitbox then hitbox.Size = Vector3.new(hitboxSize, hitboxSize, hitboxSize) end end
local function showHitbox() if not hitbox then hitbox = createHitbox() end hitbox.Transparency = 0.5 updateHitboxSize() end
local function hideHitbox() if hitbox then hitbox.Transparency = 1 end end

--== GUI Setup ==
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MagHitboxGui"
ScreenGui.Parent = PlayerGui
ScreenGui.ResetOnSpawn = false

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 260, 0, 170)
Frame.Position = UDim2.new(1, -280, 1, -270)
Frame.BackgroundTransparency = 0.2
Frame.BackgroundColor3 = Color3.fromRGB(20,20,20)
Frame.BorderSizePixel = 0
Frame.Parent = ScreenGui

local UIStroke = Instance.new("UIStroke", Frame)
UIStroke.Color = Color3.fromRGB(0,145,255)
UIStroke.Thickness = 2
UIStroke.Transparency = 0.15

local UICorner = Instance.new("UICorner", Frame)
UICorner.CornerRadius = UDim.new(0,12)

-- Top bar (draggable)
local TopBar = Instance.new("TextLabel")
TopBar.Text = "Mag/Hitbox Controls"
TopBar.Font = Enum.Font.GothamBold
TopBar.TextSize = 16
TopBar.Size = UDim2.new(1, 0, 0, 28)
TopBar.Position = UDim2.new(0,0,0,0)
TopBar.BackgroundTransparency = 0.3
TopBar.BackgroundColor3 = Color3.fromRGB(25, 42, 65)
TopBar.TextColor3 = Color3.fromRGB(180, 220, 255)
TopBar.Parent = Frame
TopBar.Active = true

-- Minimize Button
local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 22, 0, 22)
MinBtn.Position = UDim2.new(1, -28, 0, 3)
MinBtn.Text = "-"
MinBtn.TextScaled = true
MinBtn.TextColor3 = Color3.fromRGB(180,220,255)
MinBtn.BackgroundColor3 = Color3.fromRGB(0, 145, 255)
MinBtn.BorderSizePixel = 0
MinBtn.Parent = TopBar
local MinBtnCorner = Instance.new("UICorner", MinBtn)
MinBtnCorner.CornerRadius = UDim.new(1,0)

-- Minimized Button (circle)
local MiniBtn = Instance.new("ImageButton")
MiniBtn.Size = UDim2.new(0, 36, 0, 36)
MiniBtn.Position = UDim2.new(1, -90, 1, -90)
MiniBtn.Image = ""
MiniBtn.BackgroundColor3 = Color3.fromRGB(0,145,255)
MiniBtn.Visible = false
MiniBtn.Parent = ScreenGui
MiniBtn.AutoButtonColor = true
local MiniBtnCorner = Instance.new("UICorner", MiniBtn)
MiniBtnCorner.CornerRadius = UDim.new(1,0)
local MiniBtnLbl = Instance.new("TextLabel")
MiniBtnLbl.Parent = MiniBtn
MiniBtnLbl.Size = UDim2.new(1,0,1,0)
MiniBtnLbl.BackgroundTransparency = 1
MiniBtnLbl.TextColor3 = Color3.fromRGB(255,255,255)
MiniBtnLbl.TextScaled = true
MiniBtnLbl.Font = Enum.Font.GothamBold
MiniBtnLbl.Text = "+"
MiniBtnLbl.ZIndex = 2

-- Dragging for MiniBtn (circle)
local draggingMini = false
local dragMiniOffset
MiniBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingMini = true
        dragMiniOffset = Vector2.new(input.Position.X - MiniBtn.AbsolutePosition.X, input.Position.Y - MiniBtn.AbsolutePosition.Y)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if draggingMini and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local newPos = input.Position - dragMiniOffset
        MiniBtn.Position = UDim2.new(0, newPos.X, 0, newPos.Y)
    end
end)
MiniBtn.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingMini = false
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingMini = false
    end
end)

-- Only the bar is draggable for Frame
local draggingMenu = false
local dragOffset = Vector2.new()
TopBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingMenu = true
        dragOffset = Vector2.new(input.Position.X - Frame.AbsolutePosition.X, input.Position.Y - Frame.AbsolutePosition.Y)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if draggingMenu and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local newPos = input.Position - dragOffset
        Frame.Position = UDim2.new(0, newPos.X, 0, newPos.Y)
    end
end)
TopBar.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingMenu = false
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
        draggingMenu = false
    end
end)

-- Mags Switch
local MagsSwitch = Instance.new("TextButton")
MagsSwitch.Size = UDim2.new(0.8, 0, 0, 30)
MagsSwitch.Position = UDim2.new(0.1, 0, 0, 36)
MagsSwitch.BackgroundColor3 = Color3.fromRGB(40,60,40)
MagsSwitch.TextColor3 = Color3.fromRGB(180,255,180)
MagsSwitch.Font = Enum.Font.Gotham
MagsSwitch.TextSize = 14
MagsSwitch.Text = "Mags: OFF"
MagsSwitch.AutoButtonColor = true
MagsSwitch.Parent = Frame
local MagsSwitchState = false

-- Hitbox Switch
local HitboxSwitch = Instance.new("TextButton")
HitboxSwitch.Size = UDim2.new(0.8, 0, 0, 30)
HitboxSwitch.Position = UDim2.new(0.1, 0, 0, 70)
HitboxSwitch.BackgroundColor3 = Color3.fromRGB(40,40,60)
HitboxSwitch.TextColor3 = Color3.fromRGB(180,220,255)
HitboxSwitch.Font = Enum.Font.Gotham
HitboxSwitch.TextSize = 14
HitboxSwitch.Text = "Show Hitbox: OFF"
HitboxSwitch.AutoButtonColor = true
HitboxSwitch.Parent = Frame
local HitboxSwitchState = false

-- Size Slider
local SliderLabel = Instance.new("TextLabel")
SliderLabel.Text = "Hitbox Size: " .. hitboxSize
SliderLabel.Font = Enum.Font.GothamBold
SliderLabel.TextSize = 14
SliderLabel.Size = UDim2.new(0.8,0,0,20)
SliderLabel.Position = UDim2.new(0.1,0,0,108)
SliderLabel.BackgroundTransparency = 1
SliderLabel.TextColor3 = Color3.fromRGB(180,220,255)
SliderLabel.Parent = Frame

local SliderBar = Instance.new("Frame")
SliderBar.Size = UDim2.new(0.8, 0, 0, 6)
SliderBar.Position = UDim2.new(0.1, 0, 0, 132)
SliderBar.BackgroundColor3 = Color3.fromRGB(60,60,80)
SliderBar.BorderSizePixel = 0
SliderBar.Parent = Frame

local SliderKnob = Instance.new("Frame")
SliderKnob.Size = UDim2.new(0, 14, 0, 18)
SliderKnob.Position = UDim2.new((hitboxSize-HITBOX_MIN)/(HITBOX_MAX-HITBOX_MIN), -7, 0, -6)
SliderKnob.BackgroundColor3 = Color3.fromRGB(0, 145, 255)
SliderKnob.BorderSizePixel = 0
SliderKnob.Parent = SliderBar
SliderKnob.ZIndex = 2
local UICornerKnob = Instance.new("UICorner", SliderKnob)
UICornerKnob.CornerRadius = UDim.new(1,0)

-- Slider Functionality (Knob Only Draggable)
local draggingSlider, dragInputConn = false, nil
SliderKnob.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingSlider = true
        dragInputConn = UserInputService.InputChanged:Connect(function(input2)
            if draggingSlider and (input2.UserInputType == Enum.UserInputType.MouseMovement or input2.UserInputType == Enum.UserInputType.Touch) then
                local absPos = input2.Position.X
                local barAbsPos = SliderBar.AbsolutePosition.X
                local barAbsSize = SliderBar.AbsoluteSize.X
                local rel = math.clamp((absPos - barAbsPos) / barAbsSize, 0, 1)
                local newSize = math.floor(HITBOX_MIN + rel * (HITBOX_MAX-HITBOX_MIN) + 0.5)
                hitboxSize = newSize
                SliderKnob.Position = UDim2.new(rel, -7, 0, -6)
                SliderLabel.Text = "Hitbox Size: " .. hitboxSize
                updateHitboxSize()
            end
        end)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        draggingSlider = false
        if dragInputConn then dragInputConn:Disconnect() dragInputConn = nil end
    end
end)

-- Minimize/maximize logic
MinBtn.MouseButton1Click:Connect(function()
    Frame.Visible = false
    MiniBtn.Visible = true
    MiniBtn.Position = UDim2.new(0, Frame.AbsolutePosition.X, 0, Frame.AbsolutePosition.Y)
end)
MiniBtn.MouseButton1Click:Connect(function()
    Frame.Visible = true
    MiniBtn.Visible = false
    Frame.Position = UDim2.new(0, MiniBtn.AbsolutePosition.X, 0, MiniBtn.AbsolutePosition.Y)
end)

--== Switch Logic ==
MagsSwitch.MouseButton1Click:Connect(function()
    MagsSwitchState = not MagsSwitchState
    if MagsSwitchState then
        MagsSwitch.Text = "Mags: ON"
        HitboxSwitch.BackgroundColor3 = Color3.fromRGB(40,40,60)
        HitboxSwitch.TextColor3 = Color3.fromRGB(180,220,255)
        HitboxSwitch.Active = true
        if HitboxSwitchState then showHitbox() end
    else
        MagsSwitch.Text = "Mags: OFF"
        hideHitbox()
        HitboxSwitch.Text = "Show Hitbox: OFF"
        HitboxSwitchState = false
        HitboxSwitch.BackgroundColor3 = Color3.fromRGB(100,100,100)
        HitboxSwitch.TextColor3 = Color3.fromRGB(130,130,130)
        HitboxSwitch.Active = false
    end
end)
HitboxSwitch.MouseButton1Click:Connect(function()
    if not MagsSwitchState then return end
    HitboxSwitchState = not HitboxSwitchState
    if HitboxSwitchState then
        HitboxSwitch.Text = "Show Hitbox: ON"
        showHitbox()
    else
        HitboxSwitch.Text = "Show Hitbox: OFF"
        hideHitbox()
    end
end)

--== Hitbox follows player ==
RunService.RenderStepped:Connect(function()
    if hitbox and hitbox.Transparency < 1 and getHRP() and getHRP().Parent then
        hitbox.CFrame = getHRP().CFrame
    end
end)

--== Hide/Show GUI with RightShift (ignores if minimized) ==
local guiVisible = true
UserInputService.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == Enum.KeyCode.RightShift then
        if not MiniBtn.Visible then
            guiVisible = not guiVisible
            Frame.Visible = guiVisible
        end
    end
end)

--== MAG FUNCTIONALITY (NO TRIP, SMOOTH PULL, WORKS FOR ANY TOOL WITH HANDLE) ==
local function magTools()
    if not (MagsSwitchState and hitbox and getHRP()) then return end
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Tool") and obj:FindFirstChild("Handle") and obj.Parent ~= LocalPlayer.Character then
            local handle = obj.Handle
            if handle:IsA("BasePart") then
                local dist = (handle.Position - hitbox.Position).Magnitude
                if dist <= (hitbox.Size.X / 2) then
                    local bp = handle:FindFirstChild("MagBodyPosition") or Instance.new("BodyPosition")
                    bp.Name = "MagBodyPosition"
                    bp.MaxForce = Vector3.new(1e5,1e5,1e5)
                    bp.P = 12000
                    bp.D = 900
                    bp.Position = getHRP().Position
                    bp.Parent = handle
                    handle.CanCollide = false
                    delay(0.08, function()
                        if bp and bp.Parent == handle then bp:Destroy() end
                    end)
                end
            end
        end
    end
end
RunService.RenderStepped:Connect(function()
    if hitbox and getHRP() and getHRP().Parent then
        hitbox.CFrame = getHRP().CFrame
    end
    magTools()
end)

--== Initialization: Mags off, hitbox hidden, hitbox switch disabled ==
hideHitbox()
HitboxSwitch.Text = "Show Hitbox: OFF"
HitboxSwitch.BackgroundColor3 = Color3.fromRGB(100,100,100)
HitboxSwitch.TextColor3 = Color3.fromRGB(130,130,130)
HitboxSwitch.Active = false
