--==[ WORKING ADMIN PANEL ]==--

local player = game.Players.LocalPlayer
local Players = game:GetService("Players")
local char = player.Character or player.CharacterAdded:Wait()
local hrp = char:WaitForChild("HumanoidRootPart")
local humanoid = char:WaitForChild("Humanoid")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")

-- GUI
local gui = Instance.new("ScreenGui", game.CoreGui)
gui.Name = "AdminMenu"

-- Open button (rounded & draggable)
local openBtn = Instance.new("TextButton", gui)
openBtn.Size = UDim2.new(0, 120, 0, 40)
openBtn.Position = UDim2.new(0, 20, 0, 20)
openBtn.BackgroundColor3 = Color3.fromRGB(0,0,0)
openBtn.Text = "Open"
openBtn.TextScaled = true
openBtn.Font = Enum.Font.GothamBold
openBtn.TextColor3 = Color3.new(1,1,1)
openBtn.BorderSizePixel = 0
Instance.new("UICorner", openBtn).CornerRadius = UDim.new(0,12)
openBtn.Active = true
openBtn.Draggable = true

-- Panel
local panel = Instance.new("Frame", gui)
panel.Size = UDim2.new(0, 260, 0, 380)
panel.Position = UDim2.new(0.5, -130, 0.4, -190)
panel.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
panel.Visible = false
panel.Active = true
panel.Draggable = true
panel.BorderSizePixel = 0
Instance.new("UICorner", panel).CornerRadius = UDim.new(0,12)

-- Title
local title = Instance.new("TextLabel", panel)
title.Size = UDim2.new(1, 0, 0, 45)
title.Text = "Admin Panel"
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(255,255,255)
title.TextScaled = true
title.Font = Enum.Font.GothamBold

-- Function to create buttons
local function createButton(parent, text, y, color)
    local btn = Instance.new("TextButton", parent)
    btn.Size = UDim2.new(1, -20, 0, 35)
    btn.Position = UDim2.new(0,10,0,y)
    btn.Text = text
    btn.BackgroundColor3 = color
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Font = Enum.Font.GothamBold
    btn.TextScaled = true
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0,6)
    return btn
end

-- Speed input
local speedBox = Instance.new("TextBox", panel)
speedBox.Size = UDim2.new(1, -20, 0, 35)
speedBox.Position = UDim2.new(0, 10, 0, 60)
speedBox.PlaceholderText = "WalkSpeed (16)"
speedBox.BackgroundColor3 = Color3.fromRGB(25,25,25)
speedBox.TextColor3 = Color3.new(1,1,1)
speedBox.TextScaled = true
Instance.new("UICorner", speedBox).CornerRadius = UDim.new(0,6)

-- Buttons
local setSpeed = createButton(panel,"Set Speed",105,Color3.fromRGB(0,170,255))
local infBtn = createButton(panel,"Infinity Jump: OFF",150,Color3.fromRGB(255,80,80))
local flyBtn = createButton(panel,"Fly: OFF",195,Color3.fromRGB(255,140,0))
local noclipBtn = createButton(panel,"Noclip: OFF",240,Color3.fromRGB(150,0,255))
local espBtn = createButton(panel,"ESP: OFF",285,Color3.fromRGB(0,255,0))
local nameESPBtn = createButton(panel,"Name ESP: OFF",330,Color3.fromRGB(0,200,255))

---------------------------------------------------------
-- LOGIC
---------------------------------------------------------

-- Show / hide panel
openBtn.MouseButton1Click:Connect(function()
    panel.Visible = not panel.Visible
    openBtn.Text = panel.Visible and "Close" or "Open"
end)

-- SPEED
setSpeed.MouseButton1Click:Connect(function()
    local s = tonumber(speedBox.Text)
    if s then
        humanoid.WalkSpeed = s
    else
        speedBox.Text = "???"
    end
end)

-- INFINITY JUMP
local inf = false
infBtn.MouseButton1Click:Connect(function()
    inf = not inf
    infBtn.Text = "Infinity Jump: "..(inf and "ON" or "OFF")
end)

UIS.JumpRequest:Connect(function()
    if inf then
        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- FLY (PC + Mobile)
local flying = false
local bv, bg

local function getMoveVector()
    local move = Vector3.new()
    move = Vector3.new(
        (UIS:IsKeyDown(Enum.KeyCode.D) and 1 or 0) - (UIS:IsKeyDown(Enum.KeyCode.A) and 1 or 0),
        (UIS:IsKeyDown(Enum.KeyCode.Space) and 1 or 0) - (UIS:IsKeyDown(Enum.KeyCode.LeftControl) and 1 or 0),
        (UIS:IsKeyDown(Enum.KeyCode.S) and 1 or 0) - (UIS:IsKeyDown(Enum.KeyCode.W) and 1 or 0)
    )
    return move
end

flyBtn.MouseButton1Click:Connect(function()
    flying = not flying
    flyBtn.Text = "Fly: "..(flying and "ON" or "OFF")
    if flying then
        bv = Instance.new("BodyVelocity", hrp)
        bg = Instance.new("BodyGyro", hrp)
        bv.MaxForce = Vector3.new(9e9,9e9,9e9)
        bg.MaxTorque = Vector3.new(9e9,9e9,9e9)
        RS.RenderStepped:Connect(function()
            if flying and bv and bg then
                local move = getMoveVector()
                bv.Velocity = workspace.CurrentCamera.CFrame:VectorToWorldSpace(move*50)
                bg.CFrame = workspace.CurrentCamera.CFrame
            end
        end)
    else
        if bv then bv:Destroy() end
        if bg then bg:Destroy() end
    end
end)

-- NOCLIP
local noclip = false
noclipBtn.MouseButton1Click:Connect(function()
    noclip = not noclip
    noclipBtn.Text = "Noclip: "..(noclip and "ON" or "OFF")
end)

RS.Stepped:Connect(function()
    if noclip then
        for _,v in pairs(char:GetDescendants()) do
            if v:IsA("BasePart") then
                v.CanCollide = false
            end
        end
    end
end)

---------------------------------------------------------
-- ESP
---------------------------------------------------------

local ESPEnabled = false
local NameESPEnabled = false
local ESPFolder = Instance.new("Folder", gui)
ESPFolder.Name = "ESP"

local function createESP(playerTarget)
    if playerTarget == player then return end
    local function addESPToCharacter(char)
        if not char then return end
        local hrpTarget = char:FindFirstChild("HumanoidRootPart")
        if not hrpTarget then return end

        -- Name ESP
        local nameBill = Instance.new("BillboardGui")
        nameBill.Adornee = hrpTarget
        nameBill.Size = UDim2.new(0,100,0,50)
        nameBill.AlwaysOnTop = true

        local nameLabel = Instance.new("TextLabel", nameBill)
        nameLabel.Size = UDim2.new(1,0,1,0)
        nameLabel.BackgroundTransparency = 1
        nameLabel.TextColor3 = Color3.new(0,1,0)
        nameLabel.TextScaled = true
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.Text = playerTarget.Name
        nameLabel.Visible = false

        nameBill.Parent = ESPFolder

        -- Box ESP
        local boxBill = Instance.new("BillboardGui")
        boxBill.Adornee = hrpTarget
        boxBill.Size = UDim2.new(0,30,0,30)
        boxBill.AlwaysOnTop = true
        boxBill.LightInfluence = 0

        local boxFrame = Instance.new("Frame", boxBill)
        boxFrame.Size = UDim2.new(1,0,1,0)
        boxFrame.BackgroundTransparency = 0.5
        boxFrame.BackgroundColor3 = Color3.fromRGB(255,0,0)
        boxFrame.BorderSizePixel = 0

        boxBill.Parent = ESPFolder

        return {Name=nameBill, Box=boxBill, NameLabel=nameLabel}
    end

    local data = addESPToCharacter(playerTarget.Character)
    playerTarget.CharacterAdded:Connect(function(char)
        data = addESPToCharacter(char)
    end)
    return data
end

local ESPPlayers = {}
for _, plr in pairs(Players:GetPlayers()) do
    ESPPlayers[plr] = createESP(plr)
end

Players.PlayerAdded:Connect(function(plr)
    ESPPlayers[plr] = createESP(plr)
end)

-- ESP button
espBtn.MouseButton1Click:Connect(function()
    ESPEnabled = not ESPEnabled
    espBtn.Text = "ESP: "..(ESPEnabled and "ON" or "OFF")
    for _, data in pairs(ESPPlayers) do
        if data and data.Box then
            data.Box.Enabled = ESPEnabled
        end
    end
end)

-- Name ESP button
nameESPBtn.MouseButton1Click:Connect(function()
    NameESPEnabled = not NameESPEnabled
    nameESPBtn.Text = "Name ESP: "..(NameESPEnabled and "ON" or "OFF")
    for _, data in pairs(ESPPlayers) do
        if data and data.NameLabel then
            data.NameLabel.Visible = NameESPEnabled
        end
    end
end)
