local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
local executor = identifyexecutor and identifyexecutor() or "Unknown Executor"

local customTheme = {
    TextColor = Color3.fromRGB(255, 255, 255),
    Background = Color3.fromRGB(15, 15, 15),
    Topbar = Color3.fromRGB(15, 15, 15),
    Shadow = Color3.fromRGB(255, 255, 255),
    NotificationBackground = Color3.fromRGB(15, 15, 15),
    NotificationTextColor = Color3.fromRGB(255, 255, 255),
    NotificationActionsBackground = Color3.fromRGB(45, 10, 10),
    TabBackground = Color3.fromRGB(15, 15, 15),
    TabStroke = Color3.fromRGB(15, 15, 15),
    TabBackgroundSelected = Color3.fromRGB(15, 15, 15),
    TabTextColor = Color3.fromRGB(149, 149, 149),
    SelectedTabTextColor = Color3.fromRGB(255, 255, 255),
    ElementBackground = Color3.fromRGB(15, 15, 15),
    ElementBackgroundHover = Color3.fromRGB(15, 15, 15),
    SecondaryElementBackground = Color3.fromRGB(15, 15, 15),
    ElementStroke = Color3.fromRGB(220, 38, 38),
    SecondaryElementStroke = Color3.fromRGB(220, 38, 38),
    SliderBackground = Color3.fromRGB(255, 255, 255),
    SliderProgress = Color3.fromRGB(220, 38, 38),
    SliderStroke = Color3.fromRGB(220, 38, 38),
    ToggleBackground = Color3.fromRGB(15, 15, 15),
    ToggleEnabled = Color3.fromRGB(220, 38, 38),
    ToggleDisabled = Color3.fromRGB(255, 255, 255),
    ToggleEnabledStroke = Color3.fromRGB(220, 38, 38),
    ToggleDisabledStroke = Color3.fromRGB(15, 15, 15),
    ToggleEnabledOuterStroke = Color3.fromRGB(255, 255, 255),
    ToggleDisabledOuterStroke = Color3.fromRGB(255, 255, 255),
    DropdownSelected = Color3.fromRGB(15, 15, 15),
    DropdownUnselected = Color3.fromRGB(15, 15, 15),
    InputBackground = Color3.fromRGB(15, 15, 15),
    InputStroke = Color3.fromRGB(220, 38, 38),
}

local Window = Rayfield:CreateWindow({
    Name = "SRT | The Bronx | " .. executor,
    Icon = 0,
    LoadingTitle = "SRT",
    LoadingSubtitle = "The Bronx",
    Theme = customTheme,
    DisableRayfieldPrompts = false,
    DisableBuildWarnings = false,
    ConfigurationSaving = {
        Enabled = false,
        FolderName = "RedBlackThemeHub",
        FileName = "SRTHub",
    },
    Discord = {
        Enabled = false,
        Invite = "",
        RememberJoins = false,
    },
    KeySystem = false,
    KeySettings = {
        Title = "SRT",
        Subtitle = "Authentication Required",
        Note = "",
        FileName = "srt_key",
        SaveKey = false,
        GrabKeyFromSite = false,
        Key = { "" },
        Theme = customTheme,
    },
})

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Camera = Workspace.CurrentCamera

local DISCORD_INVITE = "https://discord.gg/srt"
local trollMarketSoundEnabled = false
local trollMarketSoundTask = nil
local stopTrollAndKickAllFn = nil
local cancelPostStopAntiFlingFn = nil

local function fireDiscord()
    pcall(function()
        if setclipboard then
            setclipboard(DISCORD_INVITE)
        elseif toclipboard then
            toclipboard(DISCORD_INVITE)
        end
    end)
    pcall(function()
        Rayfield:Notify({
            Title = "Discord",
            Content = "Discord link copied: " .. DISCORD_INVITE,
            Duration = 5,
        })
    end)
end

local function showTopRightWarning(messageText, duration)
    task.spawn(function()
        local parentGui = (pcall(function() return game.CoreGui end) and game.CoreGui) or PlayerGui
        local oldWarn = parentGui:FindFirstChild("SRTTopRightWarning")
        if oldWarn then
            oldWarn:Destroy()
        end

        local warnGui = Instance.new("ScreenGui")
        warnGui.Name = "SRTTopRightWarning"
        warnGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        warnGui.ResetOnSpawn = false
        warnGui.Parent = parentGui

        local banner = Instance.new("Frame")
        banner.Name = "Banner"
        banner.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
        banner.BorderSizePixel = 0
        banner.Position = UDim2.new(1, -240, 0, 18)
        banner.Size = UDim2.new(0, 220, 0, 42)
        banner.Parent = warnGui

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 8)
        corner.Parent = banner

        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(220, 38, 38)
        stroke.Thickness = 2
        stroke.Parent = banner

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, -16, 1, 0)
        label.Position = UDim2.new(0, 8, 0, 0)
        label.BackgroundTransparency = 1
        label.Font = Enum.Font.GothamBold
        label.Text = messageText
        label.TextColor3 = Color3.fromRGB(255, 255, 255)
        label.TextSize = 14
        label.TextWrapped = true
        label.Parent = banner

        task.wait(duration or 3)
        if warnGui and warnGui.Parent then
            warnGui:Destroy()
        end
    end)
end

do
    local existingGui = game.CoreGui:FindFirstChild("CustomScreenGui")
    if existingGui then
        existingGui:Destroy()
    end

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "CustomScreenGui"
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.Parent = game.CoreGui

    local Frame = Instance.new("Frame")
    Frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    Frame.BorderSizePixel = 0
    Frame.Position = UDim2.new(1, -120, 0, 30)
    Frame.Size = UDim2.new(0, 60, 0, 60)
    Frame.Parent = ScreenGui

    local cornerFrame = Instance.new("UICorner")
    cornerFrame.CornerRadius = UDim.new(0, 8)
    cornerFrame.Parent = Frame

    local srtLabel = Instance.new("TextLabel")
    srtLabel.Size = UDim2.new(1, 0, 1, 0)
    srtLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    srtLabel.BorderSizePixel = 0
    srtLabel.Font = Enum.Font.GothamBold
    srtLabel.Text = "SRT"
    srtLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    srtLabel.TextSize = 18
    srtLabel.Parent = Frame

    local srtCorner = Instance.new("UICorner")
    srtCorner.CornerRadius = UDim.new(0, 8)
    srtCorner.Parent = srtLabel

    local TextButton = Instance.new("TextButton")
    TextButton.BackgroundTransparency = 1
    TextButton.BorderSizePixel = 0
    TextButton.Size = UDim2.new(1, 0, 1, 0)
    TextButton.Font = Enum.Font.SourceSans
    TextButton.Text = ""
    TextButton.Parent = srtLabel

    local glowStroke = Instance.new("UIStroke")
    glowStroke.Thickness = 2
    glowStroke.Transparency = 0.2
    glowStroke.Color = Color3.fromRGB(220, 38, 38)
    glowStroke.Parent = Frame

    TweenService:Create(Frame, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
        Position = UDim2.new(0.5, 0, 0.3, 0)
    }):Play()

    TextButton.MouseButton1Click:Connect(function()
        Rayfield:SetVisibility(not Rayfield:IsVisible())
    end)

    local dragging, dragStart, startPos, moveConn = false, nil, nil, nil
    local function beginDrag(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = Frame.Position
            if moveConn then
                moveConn:Disconnect()
            end
            moveConn = UserInputService.InputChanged:Connect(function(newInput)
                if dragging and (newInput.UserInputType == Enum.UserInputType.MouseMovement or newInput.UserInputType == Enum.UserInputType.Touch) then
                    local delta = newInput.Position - dragStart
                    Frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
                end
            end)
        end
    end
    local function endDrag(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
            if moveConn then
                moveConn:Disconnect()
                moveConn = nil
            end
        end
    end
    Frame.InputBegan:Connect(beginDrag)
    Frame.InputEnded:Connect(endDrag)
    for _, child in ipairs(Frame:GetDescendants()) do
        if child:IsA("GuiObject") then
            child.InputBegan:Connect(beginDrag)
            child.InputEnded:Connect(endDrag)
        end
    end
    UserInputService.InputEnded:Connect(endDrag)
end

local function getCharacterParts()
    local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    local hum = char:WaitForChild("Humanoid")
    local hrp = char:WaitForChild("HumanoidRootPart")
    return char, hum, hrp
end

local function teleportCFrame(targetCFrame)
    local _, humanoid, root = getCharacterParts()
    root.Anchored = false
    humanoid:ChangeState(0)
    if LocalPlayer:GetAttribute("LastACPos") then
        repeat
            RunService.Heartbeat:Wait()
        until not LocalPlayer:GetAttribute("LastACPos")
    end
    root.CFrame = targetCFrame
    humanoid.PlatformStand = false
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
end

local function teleportCoords(x, y, z)
    teleportCFrame(CFrame.new(x, y, z))
end

local function bringClosestEmptyCarToPlayer()
    local character, _, rootPart = getCharacterParts()
    local civCars = Workspace:FindFirstChild("CivCars")
    if not civCars then
        return
    end

    local closestCar, shortestDistance = nil, math.huge
    for _, car in ipairs(civCars:GetChildren()) do
        if car:IsA("Model") then
            local driveSeat = car:FindFirstChild("DriveSeat", true)
            if driveSeat and driveSeat:IsA("VehicleSeat") and driveSeat.Occupant == nil then
                local dist = (driveSeat.Position - rootPart.Position).Magnitude
                if dist < shortestDistance then
                    shortestDistance = dist
                    closestCar = car
                end
            end
        end
    end

    if not closestCar then
        game.StarterGui:SetCore("SendNotification", { Title = "No Car Found", Text = "Could not find any empty car nearby!", Duration = 5 })
        return
    end

    if not closestCar.PrimaryPart then
        closestCar.PrimaryPart = closestCar:FindFirstChild("PrimaryPart") or closestCar:FindFirstChildWhichIsA("BasePart")
        if not closestCar.PrimaryPart then
            return
        end
    end

    local rayParams = RaycastParams.new()
    rayParams.FilterDescendantsInstances = { character, closestCar }
    rayParams.FilterType = Enum.RaycastFilterType.Blacklist
    local rayResult = Workspace:Raycast(rootPart.Position + Vector3.new(0, 5, 0), Vector3.new(0, -50, 0), rayParams)
    local groundY = rayResult and rayResult.Position.Y or rootPart.Position.Y

    local carSize = closestCar:GetExtentsSize()
    local forward = rootPart.CFrame.LookVector
    local targetPos = Vector3.new(
        (rootPart.Position + forward * (carSize.Z / 2 + 3)).X,
        groundY + carSize.Y / 2 + 0.1,
        (rootPart.Position + forward * (carSize.Z / 2 + 3)).Z
    )

    closestCar:PivotTo(CFrame.new(targetPos, targetPos + forward))
    for _, part in ipairs(closestCar:GetDescendants()) do
        if part:IsA("BasePart") then
            part.Anchored = true
        end
    end
    task.wait(0.2)
    for _, part in ipairs(closestCar:GetDescendants()) do
        if part:IsA("BasePart") then
            part.Anchored = false
        end
    end

    local posValue = closestCar:FindFirstChild("Position") or closestCar:FindFirstChild("LastLocation") or closestCar:FindFirstChild("SpawnPoint")
    if posValue and posValue:IsA("Vector3Value") then
        posValue.Value = targetPos
    end

    task.wait(0.2)
    local driveSeat = closestCar:FindFirstChild("DriveSeat", true)
    if driveSeat and driveSeat:IsA("VehicleSeat") then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            task.wait(0.1)
            driveSeat:Sit(humanoid)
        end
    end

    game.StarterGui:SetCore("SendNotification", { Title = "Car Summoned", Text = "Nearest car brought to you and entered!", Duration = 5 })
end

local activeMode, flySpeed, walkSpeed = nil, 120, 90
local anchorCFrame, cloneModel, cloneRoot, cloneHumanoid, cloneCFrame = nil, nil, nil, nil, nil
local cloneFootOffset = 3.0
local savedTransparency = {}
local stopPreview, startPreview

do
    local function setRealCharacterHiddenLocally(hidden)
        local char = LocalPlayer.Character
        if not char then
            return
        end
        if hidden then
            savedTransparency = {}
            for _, obj in ipairs(char:GetDescendants()) do
                if obj:IsA("BasePart") or obj:IsA("Decal") then
                    savedTransparency[obj] = obj.LocalTransparencyModifier
                    obj.LocalTransparencyModifier = 1
                end
            end
        else
            for obj, oldVal in pairs(savedTransparency) do
                if obj and obj.Parent then
                    obj.LocalTransparencyModifier = oldVal
                end
            end
            table.clear(savedTransparency)
        end
    end

    local function destroyClone()
        if cloneModel and cloneModel.Parent then
            cloneModel:Destroy()
        end
        cloneModel, cloneRoot, cloneHumanoid = nil, nil, nil
    end

    stopPreview = function(commitToClone)
        local shouldCommit = commitToClone and (activeMode ~= nil)
        local targetCFrame = cloneCFrame or (cloneModel and cloneModel:GetPivot()) or anchorCFrame
        activeMode, anchorCFrame, cloneCFrame = nil, nil, nil
        destroyClone()
        setRealCharacterHiddenLocally(false)

        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if Camera and char then
            Camera.CameraSubject = hum or hrp
            Camera.CameraType = Enum.CameraType.Custom
        end
        if hrp then
            hrp.Anchored = false
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        end
        if shouldCommit and targetCFrame then
            teleportCFrame(targetCFrame)
        end
    end

    startPreview = function(modeName)
        local char, _, hrp = getCharacterParts()
        anchorCFrame = hrp.CFrame
        cloneCFrame = hrp.CFrame
        activeMode = modeName
        hrp.Anchored = true
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        setRealCharacterHiddenLocally(true)

        destroyClone()
        local wasArchivable = char.Archivable
        char.Archivable = true
        local clone = char:Clone()
        char.Archivable = wasArchivable
        if clone then
            clone.Name = LocalPlayer.Name .. "_Clone"
            for _, d in ipairs(clone:GetDescendants()) do
                if d:IsA("LocalScript") or d:IsA("Script") or d:IsA("ModuleScript") then
                    d:Destroy()
                elseif d:IsA("BasePart") then
                    d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery, d.Massless = true, false, false, false, true
                    if d.Name == "HumanoidRootPart" then
                        d.Transparency = 1
                    end
                end
            end
            cloneHumanoid = clone:FindFirstChildOfClass("Humanoid")
            cloneRoot = clone:FindFirstChild("HumanoidRootPart")
            if cloneHumanoid then
                cloneHumanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                cloneHumanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
                cloneHumanoid.PlatformStand = false
            end
            clone.Parent = Workspace
            clone:PivotTo(anchorCFrame)
            cloneModel = clone
            cloneFootOffset = (cloneHumanoid and cloneHumanoid.HipHeight and cloneHumanoid.HipHeight > 0) and math.clamp(cloneHumanoid.HipHeight + 0.85, 1.8, 5.5) or 3.0
            if Camera then
                Camera.CameraType = Enum.CameraType.Custom
                Camera.CameraSubject = cloneHumanoid or cloneRoot or clone:FindFirstChildWhichIsA("BasePart")
            end
        end
    end

    RunService.RenderStepped:Connect(function(dt)
        if not activeMode or not anchorCFrame or not cloneModel then
            return
        end
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.Anchored = true
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            hrp.CFrame = anchorCFrame
        end

        local isFly = (activeMode == "FLY")
        local speed = math.clamp((isFly and flySpeed or walkSpeed) * ((not UserInputService:GetFocusedTextBox() and (UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift))) and 1.5 or 1.0), 0, 300)
        local dir = Vector3.zero
        if not UserInputService:GetFocusedTextBox() and Camera then
            local look = Camera.CFrame.LookVector
            local right = Camera.CFrame.RightVector
            local flatLook = Vector3.new(look.X, 0, look.Z)
            if flatLook.Magnitude > 0 then flatLook = flatLook.Unit end
            local flatRight = Vector3.new(right.X, 0, right.Z)
            if flatRight.Magnitude > 0 then flatRight = flatRight.Unit end
            local fwd = isFly and look or flatLook
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += fwd end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= fwd end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += flatRight end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= flatRight end
            if isFly then
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.E) then dir += Vector3.new(0, 1, 0) end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then dir -= Vector3.new(0, 1, 0) end
            end
            if dir.Magnitude > 0 then dir = dir.Unit end
        end

        local baseCF = cloneCFrame or cloneModel:GetPivot()
        local nextPos = baseCF.Position + (dir * speed * dt)
        if isFly then
            local lookDir = (Camera and Camera.CFrame.LookVector.Magnitude > 0) and Camera.CFrame.LookVector or baseCF.LookVector
            cloneCFrame = CFrame.lookAt(nextPos, nextPos + lookDir)
        else
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances = { LocalPlayer.Character, cloneModel }
            local hit = Workspace:Raycast(nextPos + Vector3.new(0, 18, 0), Vector3.new(0, -160, 0), params)
            local groundPos = Vector3.new(nextPos.X, hit and (hit.Position.Y + cloneFootOffset + 0.05) or nextPos.Y, nextPos.Z)
            cloneCFrame = (dir.Magnitude > 0) and CFrame.lookAt(groundPos, groundPos + dir) or (CFrame.new(groundPos) * baseCF.Rotation)
        end
        cloneModel:PivotTo(cloneCFrame)
    end)

    LocalPlayer.CharacterAdded:Connect(function()
        stopPreview(false)
    end)
end

local guiMap = {
    ["Megaphone List"] = { gui = "Bronx MessageList", target = "Holder", property = "Visible" },
    ["Crafting"] = { gui = "CraftGUI", target = "Main", property = "Visible" },
    ["Animations"] = { gui = "Animations", target = "Frame", property = "Visible" },
    ["Bronx Market"] = { gui = "Bronx Market 2", target = nil, property = "Enabled" },
    ["Bronx Tattoos"] = { gui = "Bronx TATTOOS", target = nil, property = "Enabled" },
    ["Bronx Clothing"] = { gui = "Bronx CLOTHING", target = nil, property = "Enabled" },
    ["Trunk Storage"] = { gui = "TRUNK STORAGE", target = nil, property = "Enabled" },
    ["Bronx Pawning"] = { gui = "Bronx PAWNING", target = nil, property = "Enabled" },
    ["Phone Contact 6211123599"] = { gui = "Phone", target = "Frame.Phone.Main.Messaging.Contacts.6211123599", property = "Visible" },
    ["ThaShop2"] = { gui = "ThaShop2", target = nil, property = "Enabled" },
    ["5TH SHOP"] = { gui = "5TH SHOP", target = nil, property = "Enabled" },
    ["2CityGun"] = { gui = "2CityGun", target = nil, property = "Enabled" },
    ["BACKPACK UI"] = { gui = "BACKPACK UI", target = "Gui", property = "Visible" },
    ["NewShopGUI"] = { gui = "NewShopGUI", target = nil, property = "Enabled" },
}

local function setMappedUiState(name, state)
    local cfg = guiMap[name]
    if not cfg then
        return
    end
    local rootGui = PlayerGui:FindFirstChild(cfg.gui)
    if not rootGui then
        return
    end
    local target = rootGui
    if cfg.target and cfg.target ~= "" then
        for segment in string.gmatch(cfg.target, "[^%.]+") do
            target = target and target:FindFirstChild(segment)
        end
    end
    if target then
        pcall(function()
            target[cfg.property] = state
        end)
    end
end

-- ==========================================
-- MAIN TAB
-- ==========================================
local MainTab = Window:CreateTab("Main", "box")
MainTab:CreateSection("Open UI")

local uiOptions = { "Megaphone List" }
for name in pairs(guiMap) do
    if name ~= "Megaphone List" then
        table.insert(uiOptions, name)
    end
end
local selectedUIs = { "Megaphone List" }

MainTab:CreateDropdown({
    Name = "Select UI",
    CurrentOption = { "Megaphone List" },
    MultipleOptions = true,
    Options = uiOptions,
    Flag = "hiih",
    Callback = function(Value)
        selectedUIs = Value
    end,
})

MainTab:CreateToggle({
    Name = "UI Enabled",
    CurrentValue = false,
    Flag = "DKhi",
    Callback = function(state)
        for _, name in ipairs(selectedUIs) do
            setMappedUiState(name, state)
        end
    end,
})

MainTab:CreateSection("Exploits")

MainTab:CreateButton({
    Name = "Infinite Illegal Money",
    Callback = function()
        if activeMode ~= nil then
            stopPreview(false)
        end
        teleportCoords(-27, 287, -341)
        task.wait(1)
        local iceFruitSell = Workspace:FindFirstChild("IceFruit Sell")
        local prompt = iceFruitSell and iceFruitSell:FindFirstChild("ProximityPrompt")
        if prompt then
            prompt.HoldDuration = 0
            for _ = 1, 4000 do
                task.spawn(function()
                    fireproximityprompt(prompt)
                end)
            end
        end
    end,
})

MainTab:CreateButton({
    Name = "Buy Ice-Fruitz-Itemz",
    Callback = function()
        local items = { "Ice-Fruit Bag", "Ice-Fruit Cupz", "FijiWater", "FreshWater" }
        for _, item in ipairs(items) do
            local stock = ReplicatedStorage.ExoticStock:FindFirstChild(item)
            if not stock or stock.Value == 0 then
                warn("Item out of stock:", item)
                return
            end
        end
        for _, item in ipairs(items) do
            ReplicatedStorage.ExoticShopRemote:InvokeServer(item)
            task.wait(1.25)
        end
    end,
})

MainTab:CreateButton({
    Name = "Teleport to Pot",
    Callback = function()
        if activeMode ~= nil then
            stopPreview(false)
        end
        teleportCoords(-702, 260, -1253)
    end,
})

MainTab:CreateDivider()

local dupCooldown = false
MainTab:CreateButton({
    Name = "Duplicate Item",
    Callback = function()
        task.spawn(function()
            if dupCooldown then
                Rayfield:Notify({ Title = "SRT", Content = "Please wait!", Duration = 5 })
                return
            end
            dupCooldown = true
            local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
            if not tool then
                Rayfield:Notify({ Title = "Error!", Content = "No tool Equipped!", Duration = 10 })
                dupCooldown = false
                return
            end
            LocalPlayer.Character.Humanoid:UnequipTools()
            local toolName = tool.Name
            local toolId
            local conn = ReplicatedStorage.MarketItems.ChildAdded:Connect(function(item)
                if item.Name == toolName and item:WaitForChild("owner").Value == LocalPlayer.Name then
                    toolId = item:GetAttribute("SpecialId")
                end
            end)
            task.spawn(function() ReplicatedStorage.ListWeaponRemote:FireServer(toolName, 99999) end)
            task.wait(0.26)
            task.spawn(function() ReplicatedStorage.BackpackRemote:InvokeServer("Store", toolName) end)
            task.wait(3)
            task.spawn(function() ReplicatedStorage.BuyItemRemote:FireServer(toolName, "Remove", toolId) end)
            task.spawn(function() ReplicatedStorage.BackpackRemote:InvokeServer("Grab", toolName) end)
            conn:Disconnect()
            task.wait(1)
            Rayfield:Notify({ Title = "Success!", Content = "Duplication Success!", Duration = 5 })
            dupCooldown = false
        end)
    end,
})

MainTab:CreateSection("Clone Movement & Car")
MainTab:CreateToggle({
    Name = "Clone Fly",
    CurrentValue = false,
    Flag = "CloneFlyToggle",
    Callback = function(Value)
        if Value then
            if activeMode == "WALK" then stopPreview(false) end
            if activeMode ~= "FLY" then startPreview("FLY") end
        elseif activeMode == "FLY" then
            stopPreview(true)
        end
    end,
})
MainTab:CreateToggle({
    Name = "Clone Walk",
    CurrentValue = false,
    Flag = "CloneWalkToggle",
    Callback = function(Value)
        if Value then
            if activeMode == "FLY" then stopPreview(false) end
            if activeMode ~= "WALK" then startPreview("WALK") end
        elseif activeMode == "WALK" then
            stopPreview(true)
        end
    end,
})
MainTab:CreateSlider({
    Name = "Clone Walk Speed",
    Range = { 0, 300 },
    Increment = 1,
    Suffix = " sps",
    CurrentValue = walkSpeed,
    Flag = "CloneWalkSpeedSlider",
    Callback = function(Value) walkSpeed = Value end,
})
MainTab:CreateSlider({
    Name = "Clone Fly Speed",
    Range = { 0, 300 },
    Increment = 1,
    Suffix = " sps",
    CurrentValue = flySpeed,
    Flag = "CloneFlySpeedSlider",
    Callback = function(Value) flySpeed = Value end,
})
MainTab:CreateButton({
    Name = "Bring Closest Empty Car",
    Callback = function() task.spawn(bringClosestEmptyCarToPlayer) end,
})

MainTab:CreateSection("Teleportation")
local teleportLocations = {
    { Name = "Dripstore", CFrame = CFrame.new(67459, 10489, 551) },
    { Name = "Bank", CFrame = CFrame.new(-1195.65771, 252.157944, -3650.44531, 0, 0, 1, 0, 1, -0, -1, 0, 0) },
    { Name = "Ice Box", CFrame = CFrame.new(-1210.7489, 259.407898, -3992.5481, 1, 0, 0, 0, 1, 0, 0, 0, 1) },
    { Name = "Bank Tools / Roof", CFrame = CFrame.new(-397.211304, 342.102753, -550.168518, 1, 0, 0, 0, 1, 0, 0, 0, 1) },
    { Name = "Jamaican Food", CFrame = CFrame.new(-670, 254, -810) },
    { Name = "Deli and Grill", CFrame = CFrame.new(-746, 254, -906) },
    { Name = "Chicken and Wings", CFrame = CFrame.new(-956.995544, 250.148972, -809.056519, 1, 0, 0, 0, 1, 0, 0, 0, 1) },
    { Name = "Gunstore [1]", CFrame = CFrame.new(92953.8047, 122098.945, 17229.6562, 1, 0, 0, 0, 1, 0, 0, 0, 1) },
    { Name = "Gunstore [2]", CFrame = CFrame.new(66203.2031, 123614.336, 5750.31836, 1, 0, 0, 0, 1, 0, 0, 0, 1) },
    { Name = "Gunstore [3]", CFrame = CFrame.new(72425, 128856, -1082) },
    { Name = "Gunstore [4]", CFrame = CFrame.new(60822, 87609, -352) },
    { Name = "Gunstore [5]", CFrame = CFrame.new(-1446.25439, 254.495346, 2191.65137, 1, 0, 0, 0, 1, 0, 0, 0, 1) },
    { Name = "City 2 Gunshop", CFrame = CFrame.new(-963.49585, 263.62265, -4261.2207, 1, 0, 0, 0, 1, 0, 0, 0, 1) },
    { Name = "Pawnshop", CFrame = CFrame.new(-1051, 254, -815) },
    { Name = "Laundromat", CFrame = CFrame.new(-990, 254, -686) },
    { Name = "Backpack", CFrame = CFrame.new(-716.340271, 252.354065, -690.273987, 1, 0, 0, 0, 1, 0, 0, 0, 1) },
    { Name = "Tattoo", CFrame = CFrame.new(-637, 254, -591) },
    { Name = "Cook Pot", CFrame = CFrame.new(-705.408081, 260.453583, -919.259705, -4.37113883e-08, 0, -1, 0, 1, -0, 1, 0, -4.37113883e-08) },
    { Name = "Penthouse Cook Pot", CFrame = CFrame.new(-614, 356, -683) },
    { Name = "New Penthouse", CFrame = CFrame.new(-597, 356, -714) },
    { Name = "Old Penthouse", CFrame = CFrame.new(-124, 417, -575) },
    { Name = "Dollar Central", CFrame = CFrame.new(-389, 254, -1082) },
    { Name = "Dealership", CFrame = CFrame.new(-389, 253, -1232) },
    { Name = "McDonald's", CFrame = CFrame.new(-999, 254, -1134) },
}
local selectedTeleport = teleportLocations[1]
local locationNames = {}
for _, loc in ipairs(teleportLocations) do
    table.insert(locationNames, loc.Name)
end

MainTab:CreateDropdown({
    Name = "Select Locations",
    Options = locationNames,
    CurrentOption = { locationNames[1] },
    MultipleOptions = false,
    Flag = "TeleportDropdown",
    Callback = function(option)
        for _, loc in ipairs(teleportLocations) do
            if loc.Name == option[1] then
                selectedTeleport = loc
                break
            end
        end
    end,
})

MainTab:CreateButton({
    Name = "Teleport to Selected Location",
    Callback = function()
        if selectedTeleport then
            if activeMode ~= nil then stopPreview(false) end
            teleportCFrame(selectedTeleport.CFrame)
        end
    end,
})

-- ==========================================
-- TROLL TAB
-- ==========================================
local TrollTab = Window:CreateTab("Troll", "flame")
TrollTab:CreateSection("Troll Controls")

TrollTab:CreateToggle({
    Name = "Megaphone UI",
    CurrentValue = false,
    Flag = "TrollMegaphoneUIToggle",
    Callback = function(Value)
        setMappedUiState("Megaphone List", Value)
    end,
})

TrollTab:CreateToggle({
    Name = "Troll at Market by Sound",
    CurrentValue = false,
    Flag = "TrollMarketSoundToggle",
    Callback = function(Value)
        trollMarketSoundEnabled = Value
        if trollMarketSoundTask then
            task.cancel(trollMarketSoundTask)
            trollMarketSoundTask = nil
        end
        if trollMarketSoundEnabled then
            trollMarketSoundTask = task.spawn(function()
                while trollMarketSoundEnabled do
                    local sellGold = Workspace:FindFirstChild("sellgold")
                    local detector = sellGold and sellGold:FindFirstChildWhichIsA("ClickDetector", true)
                    if detector then
                        for _ = 1, 75 do
                            if not trollMarketSoundEnabled then break end
                            pcall(function() fireclickdetector(detector) end)
                        end
                    end
                    task.wait(0.2)
                end
            end)
        end
    end,
})

do
    local enabled = false
    local startCFrame = nil
    local hopping = false
    local manualTarget = nil
    local popupSeq = 0
    local threads = {}
    local antiFlingConn = nil
    local antiFlingTask = nil
    local antiFlingEndTime = 0
    local antiFlingCFrame = nil

    local function freezeAndSnapTo(cf)
        if not cf then return end
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hum and hum.SeatPart then
            pcall(function()
                hum.Sit = false
                hum.Jump = true
            end)
        end
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    pcall(function()
                        part.AssemblyLinearVelocity = Vector3.zero
                        part.AssemblyAngularVelocity = Vector3.zero
                        part.RotVelocity = Vector3.zero
                    end)
                end
            end
        end
        if hrp then
            pcall(function()
                hrp.Anchored = false
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
                hrp.CFrame = cf
            end)
        elseif char then
            pcall(function()
                char:PivotTo(cf)
            end)
        end
    end

    cancelPostStopAntiFlingFn = function()
        antiFlingEndTime = 0
        antiFlingCFrame = nil
        if antiFlingConn then
            antiFlingConn:Disconnect()
            antiFlingConn = nil
        end
        if antiFlingTask then
            pcall(function() task.cancel(antiFlingTask) end)
            antiFlingTask = nil
        end
    end

    local function startPostStopAntiFling(returnCF)
        cancelPostStopAntiFlingFn()
        if not returnCF then return end
        antiFlingCFrame = returnCF
        antiFlingEndTime = os.clock() + 4.5
        freezeAndSnapTo(antiFlingCFrame)

        antiFlingConn = RunService.Heartbeat:Connect(function()
            if os.clock() >= antiFlingEndTime or not antiFlingCFrame then
                cancelPostStopAntiFlingFn()
                return
            end
            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                local velMag = hrp.AssemblyLinearVelocity.Magnitude
                local angMag = hrp.AssemblyAngularVelocity.Magnitude
                local distMoved = (hrp.Position - antiFlingCFrame.Position).Magnitude
                if velMag > 35 or angMag > 25 or distMoved > 2 then
                    freezeAndSnapTo(antiFlingCFrame)
                else
                    hrp.AssemblyLinearVelocity = Vector3.zero
                    hrp.AssemblyAngularVelocity = Vector3.zero
                end
            end
        end)

        antiFlingTask = task.spawn(function()
            while os.clock() < antiFlingEndTime and antiFlingCFrame do
                freezeAndSnapTo(antiFlingCFrame)
                task.wait(0.08)
            end
            cancelPostStopAntiFlingFn()
        end)
    end

    local function setGhost(obj, on)
        if not obj or not obj.Parent then return end
        for _, p in ipairs(obj:GetDescendants()) do
            if p:IsA("BasePart") then
                pcall(function() p.CanCollide = not on end)
            end
        end
    end

    local function popup(name)
        popupSeq += 1
        local seq = popupSeq
        task.spawn(function()
            local gui = PlayerGui:FindFirstChild("TargetUsernamePopupGui")
            if not gui then
                gui = Instance.new("ScreenGui")
                gui.Name = "TargetUsernamePopupGui"
                gui.ResetOnSpawn = false
                gui.IgnoreGuiInset = true
                gui.Parent = PlayerGui
            end
            local lbl = gui:FindFirstChild("UsernameBanner")
            if not lbl then
                lbl = Instance.new("TextLabel")
                lbl.Name = "UsernameBanner"
                lbl.Size = UDim2.new(0, 420, 0, 56)
                lbl.Position = UDim2.new(0.5, -210, 0.12, 0)
                lbl.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
                lbl.BackgroundTransparency = 0.15
                lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
                lbl.Font = Enum.Font.GothamBold
                lbl.TextSize = 22
                lbl.BorderSizePixel = 0
                lbl.Parent = gui
                Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 10)
            end
            lbl.Text = "Target: " .. tostring(name)
            lbl.Visible = true
            task.wait(1.0)
            if popupSeq == seq and lbl and lbl.Parent then
                lbl.Visible = false
            end
        end)
    end

    local function refreshListUI()
        local gui = PlayerGui:FindFirstChild("PlayerSelectorGui")
        if not gui then
            gui = Instance.new("ScreenGui")
            gui.Name = "PlayerSelectorGui"
            gui.ResetOnSpawn = false
            gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
            gui.Parent = PlayerGui
        end
        local panel = gui:FindFirstChild("SelectorPanel")
        if not panel then
            panel = Instance.new("Frame")
            panel.Name = "SelectorPanel"
            panel.Size = UDim2.new(0, 220, 0, 310)
            panel.Position = UDim2.new(0, 16, 0.5, -155)
            panel.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
            panel.BackgroundTransparency = 0.1
            panel.BorderSizePixel = 0
            panel.Parent = gui
            Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 10)

            local title = Instance.new("TextLabel")
            title.Name = "TitleLabel"
            title.Size = UDim2.new(1, -16, 0, 28)
            title.Position = UDim2.new(0, 8, 0, 6)
            title.BackgroundTransparency = 1
            title.Text = "Target Players"
            title.TextColor3 = Color3.fromRGB(255, 255, 255)
            title.Font = Enum.Font.GothamBold
            title.TextSize = 15
            title.TextXAlignment = Enum.TextXAlignment.Left
            title.Parent = panel

            local autoBtn = Instance.new("TextButton")
            autoBtn.Name = "AutoCycleButton"
            autoBtn.Size = UDim2.new(1, -16, 0, 28)
            autoBtn.Position = UDim2.new(0, 8, 0, 36)
            autoBtn.BackgroundColor3 = Color3.fromRGB(45, 95, 180)
            autoBtn.Text = "Mode: Auto Cycle"
            autoBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            autoBtn.Font = Enum.Font.GothamBold
            autoBtn.TextSize = 13
            autoBtn.BorderSizePixel = 0
            autoBtn.Parent = panel
            Instance.new("UICorner", autoBtn).CornerRadius = UDim.new(0, 6)
            autoBtn.MouseButton1Click:Connect(function() manualTarget = nil end)

            local list = Instance.new("ScrollingFrame")
            list.Name = "PlayerListFrame"
            list.Size = UDim2.new(1, -16, 1, -76)
            list.Position = UDim2.new(0, 8, 0, 70)
            list.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
            list.BackgroundTransparency = 0.25
            list.BorderSizePixel = 0
            list.ScrollBarThickness = 5
            list.CanvasSize = UDim2.new(0, 0, 0, 0)
            list.Parent = panel
            Instance.new("UICorner", list).CornerRadius = UDim.new(0, 6)

            local lay = Instance.new("UIListLayout")
            lay.Padding = UDim.new(0, 4)
            lay.SortOrder = Enum.SortOrder.Name
            lay.Parent = list
        end

        local panelFrame = gui:FindFirstChild("SelectorPanel")
        local autoBtn = panelFrame and panelFrame:FindFirstChild("AutoCycleButton")
        local listFrame = panelFrame and panelFrame:FindFirstChild("PlayerListFrame")
        if not listFrame then return end

        if manualTarget and manualTarget.Parent == Players then
            if autoBtn then
                autoBtn.Text = "Locked: " .. manualTarget.Name .. " (Tap Auto)"
                autoBtn.BackgroundColor3 = Color3.fromRGB(175, 65, 65)
            end
        else
            manualTarget = nil
            if autoBtn then
                autoBtn.Text = "Mode: Auto Cycle"
                autoBtn.BackgroundColor3 = Color3.fromRGB(45, 95, 180)
            end
        end

        for _, child in ipairs(listFrame:GetChildren()) do
            if child:IsA("TextButton") then child:Destroy() end
        end

        local others = {}
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then table.insert(others, plr) end
        end
        table.sort(others, function(a, b) return string.lower(a.Name) < string.lower(b.Name) end)

        for _, plr in ipairs(others) do
            local sel = (manualTarget == plr)
            local btn = Instance.new("TextButton")
            btn.Name = "Player_" .. tostring(plr.UserId)
            btn.Size = UDim2.new(1, -6, 0, 28)
            btn.BackgroundColor3 = sel and Color3.fromRGB(65, 165, 95) or Color3.fromRGB(36, 36, 46)
            btn.Text = plr.Name
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            btn.Font = sel and Enum.Font.GothamBold or Enum.Font.Gotham
            btn.TextSize = 13
            btn.TextTruncate = Enum.TextTruncate.AtEnd
            btn.BorderSizePixel = 0
            btn.Parent = listFrame
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
            btn.MouseButton1Click:Connect(function()
                if plr and plr.Parent == Players then
                    manualTarget = plr
                    popup(plr.Name)
                    refreshListUI()
                end
            end)
        end
        listFrame.CanvasSize = UDim2.new(0, 0, 0, math.max(0, #others * 32))
    end

    local function spotWorld()
        local old = Workspace:FindFirstChild("SpotHighlightsFolder")
        if old then old:Destroy() end
        local folder = Instance.new("Folder")
        folder.Name = "SpotHighlightsFolder"
        folder.Parent = Workspace

        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character and plr.Character.Parent then
                pcall(function()
                    local hl = Instance.new("Highlight")
                    hl.Adornee = plr.Character
                    hl.FillColor = Color3.fromRGB(255, 80, 80)
                    hl.OutlineColor = Color3.fromRGB(255, 220, 220)
                    hl.FillTransparency = 0.45
                    hl.Parent = folder
                end)
            end
        end
        local civCars = Workspace:FindFirstChild("CivCars")
        if civCars then
            for _, car in ipairs(civCars:GetChildren()) do
                if car:IsA("Model") then
                    pcall(function()
                        local hl = Instance.new("Highlight")
                        hl.Adornee = car
                        hl.FillColor = Color3.fromRGB(80, 180, 255)
                        hl.OutlineColor = Color3.fromRGB(210, 240, 255)
                        hl.FillTransparency = 0.55
                        hl.Parent = folder
                    end)
                end
            end
        end
        task.delay(4.0, function()
            if folder and folder.Parent then folder:Destroy() end
        end)
    end

    local function hopServer()
        if hopping or not enabled then return end
        hopping = true
        local best = nil
        local cursor = ""
        for _ = 1, 5 do
            local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Desc&limit=100%s", game.PlaceId, cursor ~= "" and ("&cursor=" .. HttpService:UrlEncode(cursor)) or "")
            local raw = nil
            local reqFn = (typeof(http_request) == "function" and http_request) or (typeof(request) == "function" and request) or (syn and typeof(syn.request) == "function" and syn.request)
            if reqFn then
                pcall(function()
                    local r = reqFn({ Url = url, Method = "GET" })
                    if r and r.Body then raw = r.Body end
                end)
            end
            if not raw and typeof(game.HttpGet) == "function" then
                pcall(function() raw = game:HttpGet(url) end)
            end
            if not raw then break end
            local ok, data = pcall(function() return HttpService:JSONDecode(raw) end)
            if not ok or type(data) ~= "table" or type(data.data) ~= "table" then break end
            for _, srv in ipairs(data.data) do
                local id = srv.id
                local playing = tonumber(srv.playing) or 0
                local maxP = tonumber(srv.maxPlayers) or 0
                if type(id) == "string" and id ~= "" and id ~= game.JobId and playing >= 6 and (maxP == 0 or playing < maxP) then
                    if not best or playing > best.playing then
                        best = { id = id, playing = playing }
                    end
                end
            end
            if best or type(data.nextPageCursor) ~= "string" or data.nextPageCursor == "" then break end
            cursor = data.nextPageCursor
        end
        if best then
            if not pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, best.id, LocalPlayer) end) then
                hopping = false
            end
        else
            hopping = false
        end
    end

    local function grabCar()
        local char, _, root = getCharacterParts()
        local civCars = Workspace:FindFirstChild("CivCars")
        if not char or not root or not civCars or not enabled then return nil, nil, nil end
        local closest, dist = nil, math.huge
        for _, car in ipairs(civCars:GetChildren()) do
            if car:IsA("Model") then
                local seat = car:FindFirstChild("DriveSeat") or car:FindFirstChildWhichIsA("VehicleSeat", true) or car:FindFirstChildWhichIsA("Seat", true)
                if seat and seat.Occupant == nil then
                    local d = (seat.Position - root.Position).Magnitude
                    if d < dist then dist, closest = d, car end
                end
            end
        end
        if not closest then return nil, nil, nil end
        if not closest.PrimaryPart then closest.PrimaryPart = closest:FindFirstChildWhichIsA("BasePart") end
        if not closest.PrimaryPart then return nil, nil, nil end
        local size = closest:GetExtentsSize()
        local fwd = root.CFrame.LookVector
        local pos = root.Position + fwd * (size.Z / 2 + 3)
        closest:PivotTo(CFrame.new(pos, pos + fwd))
        local seat = closest:FindFirstChild("DriveSeat") or closest:FindFirstChildWhichIsA("VehicleSeat", true) or closest:FindFirstChildWhichIsA("Seat", true)
        local hum = char:FindFirstChildOfClass("Humanoid")
        if seat and hum then pcall(function() seat:Sit(hum) end) end
        return closest, closest.PrimaryPart, seat
    end

    stopTrollAndKickAllFn = function(triggerAntiFling)
        local returnCF = startCFrame
        if not returnCF then
            local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if hrp then returnCF = hrp.CFrame end
        end

        enabled = false
        for _, th in ipairs(threads) do pcall(function() task.cancel(th) end) end
        table.clear(threads)
        local folder = Workspace:FindFirstChild("SpotHighlightsFolder")
        if folder then folder:Destroy() end
        for _, n in ipairs({ "PlayerSelectorGui", "TargetUsernamePopupGui" }) do
            local g = PlayerGui:FindFirstChild(n)
            if g then g:Destroy() end
        end
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum and hum.SeatPart then
            pcall(function() hum.Sit = false; hum.Jump = true end)
        end
        setGhost(char, false)
        local civCars = Workspace:FindFirstChild("CivCars")
        if civCars then
            for _, c in ipairs(civCars:GetChildren()) do setGhost(c, false) end
        end
        startCFrame = nil

        if triggerAntiFling and returnCF then
            startPostStopAntiFling(returnCF)
        elseif returnCF then
            cancelPostStopAntiFlingFn()
            pcall(function() teleportCFrame(returnCF) end)
        end
    end

    local function startLoop()
        stopTrollAndKickAllFn(false)
        cancelPostStopAntiFlingFn()
        local _, _, hrp = getCharacterParts()
        if hrp then startCFrame = hrp.CFrame end
        enabled = true
        hopping = false

        table.insert(threads, task.spawn(function()
            task.wait(5.0)
            while enabled do
                if not hopping then pcall(spotWorld) end
                task.wait(5.0)
            end
        end))

        table.insert(threads, task.spawn(function()
            while enabled do
                pcall(refreshListUI)
                task.wait(1.0)
            end
        end))

        table.insert(threads, task.spawn(function()
            while enabled do
                if #Players:GetPlayers() < 5 then hopServer() end
                task.wait(5)
            end
        end))

        table.insert(threads, task.spawn(function()
            local vModel, vRoot, vSeat = grabCar()
            task.wait(0.5)
            local visited = {}
            while enabled do
                if hopping then task.wait(0.5); continue end
                local char = LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if not (char and hum and hum.SeatPart and vModel and vModel.Parent) then
                    setGhost(vModel, false)
                    setGhost(char, false)
                    vModel, vRoot, vSeat = grabCar()
                    task.wait(0.5)
                end
                if not enabled then break end

                local target = (manualTarget and manualTarget.Parent == Players and manualTarget) or nil
                if not target then
                    for _, plr in ipairs(Players:GetPlayers()) do
                        if plr ~= LocalPlayer and not visited[plr.UserId] and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                            target = plr
                            break
                        end
                    end
                    if not target then
                        table.clear(visited)
                        for _, plr in ipairs(Players:GetPlayers()) do
                            if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                                target = plr
                                break
                            end
                        end
                    end
                end

                if target then
                    visited[target.UserId] = true
                    popup(target.Name)
                    local t0 = os.clock()
                    local dir = -1
                    local spin = 0
                    setGhost(vModel, true)
                    setGhost(LocalPlayer.Character, true)
                    while enabled and (os.clock() - t0) < 2 do
                        if hopping or not target.Parent or not target.Character then break end
                        if manualTarget and manualTarget ~= target then break end
                        local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
                        local myChar = LocalPlayer.Character
                        if tRoot and myChar then
                            local fwd = Vector3.new(tRoot.CFrame.LookVector.X, 0, tRoot.CFrame.LookVector.Z)
                            fwd = (fwd.Magnitude < 1e-4) and Vector3.new(0, 0, -1) or fwd.Unit
                            local hitPos = tRoot.Position + (fwd * (dir * 15))
                            dir = -dir
                            spin = (spin + math.rad(45000) * 0.015) % (math.pi * 2)
                            local cf = CFrame.lookAt(hitPos, hitPos + fwd) * CFrame.Angles(0, spin, 0)
                            pcall(function()
                                if vRoot and vRoot.Parent then
                                    if not vRoot.Anchored then
                                        vRoot.AssemblyLinearVelocity = fwd * (dir * 45000)
                                        vRoot.AssemblyAngularVelocity = Vector3.new(0, math.rad(45000), 0)
                                    end
                                    if vModel and vModel.PrimaryPart then vModel:PivotTo(cf) else vRoot.CFrame = cf end
                                else
                                    myChar:PivotTo(cf)
                                end
                            end)
                        end
                        task.wait(0.015)
                    end
                    setGhost(vModel, false)
                    setGhost(LocalPlayer.Character, false)
                else
                    task.wait(0.25)
                end
            end
        end))

        table.insert(threads, task.spawn(function()
            local ev = ReplicatedStorage:WaitForChild("RespawnRE", 10)
            while enabled and ev do
                if not hopping then pcall(function() ev:FireServer() end) end
                task.wait(0.2)
            end
        end))
    end

    TrollTab:CreateToggle({
        Name = "Troll and Kick All",
        CurrentValue = false,
        Flag = "TrollAndKickAllToggle",
        Callback = function(Value)
            if Value then
                fireDiscord()
                startLoop()
            else
                stopTrollAndKickAllFn(true)
            end
        end,
    })
end

TrollTab:CreateButton({
    Name = "Discord",
    Callback = function() fireDiscord() end,
})

-- ==========================================
-- AUTOFARM TAB
-- ==========================================
local AutofarmTab = Window:CreateTab("Autofarm", "clock-4")
AutofarmTab:CreateSection("User Info")

local RunTimeLabel = AutofarmTab:CreateLabel("Run Time: 0s")
local CashEarnedLabel = AutofarmTab:CreateLabel("Cash Earned: $0")
local CashPerHourLabel = AutofarmTab:CreateLabel("Cash Per Hour: $0")

local startTime, startCash, farmingActive = nil, 0, false
local function startTracking()
    local cashValue = LocalPlayer:WaitForChild("Stored"):WaitForChild("Mooney")
    startTime = os.time()
    startCash = cashValue.Value
    farmingActive = true
    task.spawn(function()
        while farmingActive do
            task.wait(1)
            if startTime and cashValue then
                local elapsed = os.time() - startTime
                local earned = cashValue.Value - startCash
                RunTimeLabel:Set(string.format("Run Time: %02d:%02d:%02d", math.floor(elapsed / 3600), math.floor((elapsed % 3600) / 60), math.floor(elapsed % 60)))
                CashEarnedLabel:Set("Cash Earned: $" .. tostring(earned))
                CashPerHourLabel:Set("Cash Per Hour: $" .. tostring(elapsed > 0 and math.floor((earned / elapsed) * 3600) or 0))
            end
        end
    end)
end

local function hookToggle(flag)
    if Rayfield.Flags[flag] then
        Rayfield.Flags[flag]:OnChanged(function(value)
            if value then
                if not farmingActive then startTracking() end
            elseif not (
                (Rayfield.Flags.LootTrashToggle and Rayfield.Flags.LootTrashToggle.CurrentValue)
                or (Rayfield.Flags.ConstructionFarmFlag and Rayfield.Flags.ConstructionFarmFlag.CurrentValue)
                or (Rayfield.Flags.RobHouseToggle and Rayfield.Flags.RobHouseToggle.CurrentValue)
                or (Rayfield.Flags.AutoRobToggle and Rayfield.Flags.AutoRobToggle.CurrentValue)
            ) then
                farmingActive = false
            end
        end)
    end
end
hookToggle("LootTrashToggle")
hookToggle("ConstructionFarmFlag")
hookToggle("RobHouseToggle")
hookToggle("AutoRobToggle")

AutofarmTab:CreateSection("Farming - Utility")
AutofarmTab:CreateToggle({
    Name = "Enable Dumpster Autofarm",
    CurrentValue = false,
    Flag = "LootTrashToggle",
    Callback = function(Value)
        getgenv().loottrash = Value
        if Value then
            for _, v in ipairs(Workspace:GetDescendants()) do
                if v:IsA("ProximityPrompt") and v.Name == "ProximityPrompt" and v.Parent and v.Parent.Name == "DumpsterPromt" then
                    v.HoldDuration = 0
                    v.RequiresLineOfSight = false
                end
            end
            task.spawn(function()
                while getgenv().loottrash do
                    task.wait()
                    for _, v in ipairs(Workspace:GetDescendants()) do
                        if v:IsA("ProximityPrompt") and v.Name == "ProximityPrompt" and v.Parent and v.Parent.Name == "DumpsterPromt" then
                            local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                            if hrp then teleportCoords(v.Parent.Position.X, v.Parent.Position.Y, v.Parent.Position.Z + 3) end
                            Camera.CFrame = CFrame.new(Camera.CFrame.Position, v.Parent.Position)
                            task.wait(0.3)
                            for _ = 1, 10 do fireproximityprompt(v) end
                            task.wait(0.1)
                            if not getgenv().loottrash then break end
                        end
                    end
                end
            end)
        end
    end,
})

local autofarmRunning = false
AutofarmTab:CreateToggle({
    Name = "Enable Construction Autofarm",
    CurrentValue = false,
    Flag = "ConstructionFarmFlag",
    Callback = function(Value)
        autofarmRunning = Value
        local function getChar() return LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait() end
        local function tp(cf)
            local c = getChar()
            c:WaitForChild("Humanoid"):ChangeState(0)
            repeat task.wait() until not LocalPlayer:GetAttribute("LastACPos")
            c:WaitForChild("HumanoidRootPart").CFrame = cf
        end
        local function hasWood()
            local bp = LocalPlayer:FindFirstChild("Backpack")
            local ch = getChar()
            return (bp and bp:FindFirstChild("PlyWood")) or (ch and ch:FindFirstChild("PlyWood"))
        end
        local function grabWood()
            tp(CFrame.new(-1727, 371, -1178))
            task.wait(0.1)
            while autofarmRunning and not hasWood() do
                local p = Workspace.ConstructionStuff["Grab Wood"]:FindFirstChildOfClass("ProximityPrompt")
                if p then fireproximityprompt(p) end
                task.wait(0.1)
                local bp = LocalPlayer:FindFirstChild("Backpack")
                local w = bp and bp:FindFirstChild("PlyWood")
                if w then w.Parent = getChar() end
            end
        end
        local function buildWall(name, pos)
            local p = Workspace.ConstructionStuff[name]:FindFirstChildOfClass("ProximityPrompt")
            while autofarmRunning and p and p.Enabled do
                tp(pos)
                task.wait(0.01)
                fireproximityprompt(p)
                task.wait()
                if not hasWood() then grabWood() end
            end
        end

        if autofarmRunning then
            tp(CFrame.new(-1728, 371, -1172))
            task.wait(0.2)
            local sp = Workspace.ConstructionStuff["Start Job"]:FindFirstChildOfClass("ProximityPrompt")
            if sp then fireproximityprompt(sp) end
            task.wait(0.5)
            task.spawn(function()
                while autofarmRunning do
                    if not hasWood() then grabWood() end
                    buildWall("Wall2 Prompt", CFrame.new(-1705, 368, -1151))
                    buildWall("Wall3 Prompt", CFrame.new(-1732, 368, -1152))
                    buildWall("Wall4 Prompt2", CFrame.new(-1772, 368, -1152))
                    buildWall("Wall1 Prompt3", CFrame.new(-1674, 368, -1166))
                    task.wait(0.1)
                end
            end)
        else
            tp(CFrame.new(-1728, 371, -1172))
            task.wait(0.2)
            local ep = Workspace.ConstructionStuff["End Job"]:FindFirstChildOfClass("ProximityPrompt")
            if ep then fireproximityprompt(ep) end
            task.wait(0.5)
        end
    end,
})

local RobHouse = false
AutofarmTab:CreateToggle({
    Name = "Enable Rob Houses Autofarm",
    CurrentValue = false,
    Flag = "RobHouseToggle",
    Callback = function(Value)
        RobHouse = Value
        local oldCF = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character.HumanoidRootPart.CFrame
        local houseRobb = Workspace:FindFirstChild("HouseRobb")
        if RobHouse and houseRobb then
            for _, v in ipairs(houseRobb:GetDescendants()) do
                if v:IsA("ProximityPrompt") and v.Name == "ProximityPrompt" then
                    v.HoldDuration, v.RequiresLineOfSight, v.Enabled = 0, false, false
                end
            end
        end
        task.spawn(function()
            while RobHouse do
                task.wait()
                if houseRobb then
                    for _, door in ipairs(houseRobb:GetDescendants()) do
                        if (door.Name == "WoodenDoor" or door.Name == "HardDoor") and door:IsA("BasePart") and door.Transparency ~= 1 then
                            for _, v in ipairs(door:GetDescendants()) do
                                if v:IsA("ProximityPrompt") then
                                    v.Enabled = true
                                    teleportCFrame(v.Parent.CFrame * CFrame.new(-1.5, 0, 0))
                                    Camera.CFrame = CFrame.new(Camera.CFrame.Position, v.Parent.Position)
                                    repeat task.wait(); fireproximityprompt(v) until door.Transparency == 1
                                end
                            end
                        end
                    end
                end
                if oldCF then teleportCFrame(oldCF) end
                break
            end
        end)
    end,
})

local autoRobEnabled, robConnection = false, nil
AutofarmTab:CreateToggle({
    Name = "Enable Auto Rob Cars",
    CurrentValue = false,
    Flag = "AutoRobToggle",
    Callback = function(value)
        autoRobEnabled = value
        if robConnection then robConnection:Disconnect(); robConnection = nil end
        local cars = Workspace:FindFirstChild("CAR ROBBERY")
        if autoRobEnabled and cars then
            local function robCar(car)
                for _, obj in ipairs(car:GetDescendants()) do
                    if obj:IsA("ProximityPrompt") and obj.Parent then
                        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                        if hrp then
                            hrp.CFrame = obj.Parent.CFrame + Vector3.new(0, 2, 0)
                            task.wait(0.15)
                            pcall(function() fireproximityprompt(obj) end)
                        end
                        task.wait(2)
                    end
                end
            end
            for _, c in ipairs(cars:GetChildren()) do robCar(c) end
            robConnection = cars.ChildAdded:Connect(function(c)
                task.wait(0.3)
                if autoRobEnabled then robCar(c) end
            end)
        end
    end,
})

AutofarmTab:CreateSection("Farming - Settings")
local autoSell = false
AutofarmTab:CreateToggle({
    Name = "Auto Sell Looted Items",
    CurrentValue = false,
    Flag = "AutoSellPawnedItems",
    Callback = function(Value)
        autoSell = Value
        task.spawn(function()
            while autoSell do
                local pawning = PlayerGui:FindFirstChild("Bronx PAWNING")
                local list = pawning and pawning:FindFirstChild("Frame") and pawning.Frame:FindFirstChild("Holder") and pawning.Frame.Holder:FindFirstChild("List")
                if list then
                    for _, frame in ipairs(list:GetChildren()) do
                        if frame:IsA("Frame") and frame:FindFirstChild("Item") then
                            local itemName = frame.Item.Text
                            while autoSell and LocalPlayer.Backpack:FindFirstChild(itemName) do
                                ReplicatedStorage.PawnRemote:FireServer(itemName)
                                task.wait(0.01)
                            end
                        end
                    end
                end
                task.wait(0.1)
            end
        end)
    end,
})

-- ==========================================
-- PLAYERS TAB
-- ==========================================
local PlayersTab = Window:CreateTab("Players", "wand")
local function getPlayerNames()
    local names = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then table.insert(names, p.Name) end
    end
    return names
end
local selectedPlayer = nil

PlayersTab:CreateSection("Players")
local PlayerDropdown = PlayersTab:CreateDropdown({
    Name = "Select Player",
    Options = getPlayerNames(),
    CurrentOption = { "None" },
    MultipleOptions = false,
    Flag = "Dropdown1",
    Callback = function(Options) selectedPlayer = Players:FindFirstChild(Options[1]) end,
})
Players.PlayerAdded:Connect(function() PlayerDropdown:Refresh(getPlayerNames()) end)
Players.PlayerRemoving:Connect(function() PlayerDropdown:Refresh(getPlayerNames()) end)

PlayersTab:CreateSection("Options")
local loopBring, loopFistKill, loopWeaponKill = false, false, false

PlayersTab:CreateToggle({
    Name = "Bring Player",
    CurrentValue = false,
    Flag = "LoopBringToggle",
    Callback = function(Value)
        loopBring = Value
        if loopBring then
            task.spawn(function()
                while loopBring do
                    if selectedPlayer and selectedPlayer.Character and selectedPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                        selectedPlayer.Character.HumanoidRootPart.CFrame = LocalPlayer.Character.HumanoidRootPart.CFrame
                    end
                    task.wait(0.1)
                end
            end)
        end
    end,
})

PlayersTab:CreateButton({
    Name = "Teleport to player",
    Callback = function()
        if selectedPlayer and selectedPlayer.Character and selectedPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local pos = selectedPlayer.Character.HumanoidRootPart.Position
            teleportCoords(pos.X, pos.Y, pos.Z)
        end
    end,
})

PlayersTab:CreateToggle({
    Name = "Spectate Player",
    CurrentValue = false,
    Flag = "SpectateToggle",
    Callback = function(Value)
        local subj = Value and (selectedPlayer and selectedPlayer.Character and selectedPlayer.Character:FindFirstChildOfClass("Humanoid")) or (LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid"))
        if subj then Camera.CameraSubject = subj end
    end,
})

PlayersTab:CreateDivider()

PlayersTab:CreateToggle({
    Name = "Kill Player w/Fist",
    CurrentValue = false,
    Flag = "KillFistToggle",
    Callback = function(Value)
        loopFistKill = Value
        if loopFistKill then
            task.spawn(function()
                while loopFistKill do
                    if selectedPlayer and selectedPlayer.Character and selectedPlayer.Character:FindFirstChild("HumanoidRootPart") then
                        local pos = selectedPlayer.Character.HumanoidRootPart.Position
                        teleportCoords(pos.X, pos.Y, pos.Z)
                        local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
                        local bp = LocalPlayer:FindFirstChild("Backpack")
                        local fist = char:FindFirstChild("Fist") or (bp and bp:FindFirstChild("Fist"))
                        if fist then
                            if bp and bp:FindFirstChild("Fist") then fist.Parent = char end
                            local atk = fist:FindFirstChild("MeleeSystem") and fist.MeleeSystem:FindFirstChild("AttackEvent")
                            if atk then
                                for _ = 1, 40 do atk:FireServer(); task.wait() end
                            end
                        end
                    end
                    task.wait(0.2)
                end
            end)
        end
    end,
})

PlayersTab:CreateToggle({
    Name = "Kill Player w/Weapon",
    CurrentValue = false,
    Flag = "KillWeaponToggle",
    Callback = function(Value)
        loopWeaponKill = Value
        if loopWeaponKill then
            showTopRightWarning("Must hold weapon", 3)
            task.spawn(function()
                while loopWeaponKill do
                    if selectedPlayer and selectedPlayer.Character and selectedPlayer.Character:FindFirstChild("HumanoidRootPart") then
                        local pos = selectedPlayer.Character.HumanoidRootPart.Position
                        teleportCoords(pos.X, pos.Y, pos.Z)
                        local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
                        if tool then tool:Activate() end
                    end
                    task.wait(0.2)
                end
            end)
        end
    end,
})

-- ==========================================
-- LOCAL PLAYER TAB
-- ==========================================
local LocalPlayerTab = Window:CreateTab("Local Player", nil)
LocalPlayerTab:CreateSection("Local Player Modifications")

LocalPlayerTab:CreateToggle({
    Name = "Infinite Sleep",
    CurrentValue = false,
    Callback = function(Value)
        task.spawn(function()
            while Value do
                task.wait(1)
                local s = PlayerGui:FindFirstChild("SleepGui") and PlayerGui.SleepGui:FindFirstChild("Frame") and PlayerGui.SleepGui.Frame:FindFirstChild("sleep") and PlayerGui.SleepGui.Frame.sleep:FindFirstChild("SleepBar") and PlayerGui.SleepGui.Frame.sleep.SleepBar:FindFirstChild("sleepScript")
                if s then s.Disabled = true end
            end
        end)
    end,
})

LocalPlayerTab:CreateToggle({
    Name = "Infinite Hunger",
    CurrentValue = false,
    Callback = function(Value)
        task.spawn(function()
            while Value do
                task.wait(1)
                local s = PlayerGui:FindFirstChild("Hunger") and PlayerGui.Hunger:FindFirstChild("Frame") and PlayerGui.Hunger.Frame:FindFirstChild("Frame") and PlayerGui.Hunger.Frame.Frame:FindFirstChild("HungerBarScript")
                if s then s.Disabled = true end
            end
        end)
    end,
})

LocalPlayerTab:CreateToggle({
    Name = "Infinite Stamina",
    CurrentValue = false,
    Callback = function(Value)
        task.spawn(function()
            while Value do
                task.wait(1)
                local s = PlayerGui:FindFirstChild("Run") and PlayerGui.Run:FindFirstChild("Frame") and PlayerGui.Run.Frame:FindFirstChild("Frame") and PlayerGui.Run.Frame.Frame:FindFirstChild("StaminaBarScript")
                if s then s.Disabled = true end
            end
        end)
    end,
})

local promptConn
LocalPlayerTab:CreateToggle({
    Name = "Instant Interact",
    CurrentValue = false,
    Callback = function(enabled)
        if enabled then
            for _, p in ipairs(Workspace:GetDescendants()) do
                if p:IsA("ProximityPrompt") then p.HoldDuration = 0 end
            end
            promptConn = game:GetService("ProximityPromptService").PromptButtonHoldBegan:Connect(function(p) p.HoldDuration = 0 end)
        elseif promptConn then
            promptConn:Disconnect(); promptConn = nil
        end
    end,
})

LocalPlayerTab:CreateToggle({
    Name = "Instant Revive",
    CurrentValue = false,
    Callback = function(Value)
        _G.respawn = Value
        if Value then
            task.spawn(function()
                while _G.respawn and task.wait(1) do
                    local c = LocalPlayer.Character
                    local h = c and c:FindFirstChildOfClass("Humanoid")
                    if h and h.Health <= 0 then
                        ReplicatedStorage.RespawnRE:FireServer()
                        task.wait(1)
                    end
                end
            end)
        end
    end,
})

local stealm, stealTask = false, nil
LocalPlayerTab:CreateToggle({
    Name = "Auto Pickup Cash",
    CurrentValue = false,
    Flag = "AutoPickupToggle",
    Callback = function(value)
        stealm = value
        if stealTask then task.cancel(stealTask); stealTask = nil end
        if stealm then
            stealTask = task.spawn(function()
                while stealm do
                    task.wait()
                    local found = false
                    local dollas = Workspace:FindFirstChild("Dollas")
                    if dollas then
                        for _, v in ipairs(dollas:GetDescendants()) do
                            if v:IsA("ProximityPrompt") and v.Name == "ProximityPrompt" and stealm then
                                found = true
                                v.HoldDuration, v.RequiresLineOfSight = 0, false
                                Camera.CFrame = CFrame.new(Camera.CFrame.Position, v.Parent.CFrame.Position)
                                teleportCFrame(v.Parent.CFrame)
                                task.wait(0.25)
                                fireproximityprompt(v)
                            end
                        end
                    end
                    if not found then
                        pcall(function() Rayfield:Notify({ Title = "Auto Cash Pickup", Content = "No dropped cash found!", Duration = 4 }) end)
                        task.wait(3)
                    end
                end
            end)
        end
    end,
})

LocalPlayerTab:CreateToggle({
    Name = "Disable Camera Bobbing",
    CurrentValue = false,
    Callback = function(Value)
        task.spawn(function()
            while Value do
                task.wait(1)
                local c = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("CameraBobbing")
                if c then c:Destroy() end
            end
        end)
    end,
})

LocalPlayerTab:CreateToggle({
    Name = "Disable Blood Effects",
    CurrentValue = false,
    Callback = function(Value)
        local blood = PlayerGui:FindFirstChild("BloodGui")
        if blood then blood.Enabled = not Value end
        local ds = ReplicatedStorage:FindFirstChild("deathScreen")
        if ds then ds.Enabled = not Value end
    end,
})

LocalPlayerTab:CreateToggle({
    Name = "Bypass Locked Cars",
    CurrentValue = false,
    Callback = function(Value)
        if Value then
            local cars = Workspace:FindFirstChild("CivCars")
            if cars then
                for _, car in ipairs(cars:GetChildren()) do
                    local seat = car:FindFirstChild("DriveSeat", true)
                    if seat and seat:IsA("VehicleSeat") then seat.Disabled = false end
                end
            end
            game.StarterGui:SetCore("SendNotification", { Title = "Car Unlocker", Text = "All cars have been unlocked!", Duration = 5 })
        end
    end,
})

LocalPlayerTab:CreateToggle({
    Name = "No Jump Cooldown",
    CurrentValue = false,
    Callback = function(Value)
        getgenv().noJumpCooldown = Value
        task.spawn(function()
            while getgenv().noJumpCooldown do
                task.wait(0.2)
                if PlayerGui:FindFirstChild("JumpDebounce") then PlayerGui.JumpDebounce:Destroy() end
            end
        end)
    end,
})

LocalPlayerTab:CreateToggle({
    Name = "No Rent Pay",
    CurrentValue = false,
    Callback = function(Value)
        task.spawn(function()
            while Value do
                task.wait(1)
                local r = PlayerGui:FindFirstChild("RentGui")
                local s = r and r:FindFirstChildWhichIsA("LocalScript")
                if s then s.Disabled = true; s:Destroy() end
            end
        end)
    end,
})

LocalPlayerTab:CreateToggle({
    Name = "No Fall Damage",
    CurrentValue = false,
    Callback = function(Value)
        task.spawn(function()
            while Value do
                task.wait(1)
                local f = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("FallDamageRagdoll")
                if f then f.Disabled = true end
            end
        end)
    end,
})

LocalPlayerTab:CreateToggle({
    Name = "No KnockBack",
    CurrentValue = false,
    Callback = function(Value)
        local char = LocalPlayer.Character
        if char and char:GetAttribute("KnockAt") ~= nil then char:SetAttribute("KnockAt", Value and 1000 or 27) end
    end,
})

local respawnAtDeathPosition, lastDeathPosition = false, nil
LocalPlayer.CharacterAdded:Connect(function(char)
    if respawnAtDeathPosition and lastDeathPosition then char:WaitForChild("HumanoidRootPart").CFrame = lastDeathPosition end
    char:WaitForChild("Humanoid").Died:Connect(function()
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then lastDeathPosition = hrp.CFrame end
    end)
end)
LocalPlayerTab:CreateToggle({
    Name = "Respawn Where You Died",
    CurrentValue = false,
    Callback = function(Value) respawnAtDeathPosition = Value end,
})

LocalPlayerTab:CreateSection("Character Modifications")
local jumpEnabled, jumpValue = false, 50
LocalPlayerTab:CreateToggle({
    Name = "Modify JumpPower",
    CurrentValue = false,
    Callback = function(Value)
        jumpEnabled = Value
        local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
        if h then h.JumpPower = Value and jumpValue or 50 end
    end,
})

local clickTpConn, mouse = nil, LocalPlayer:GetMouse()
LocalPlayerTab:CreateToggle({
    Name = "Click Teleport",
    CurrentValue = false,
    Callback = function(Value)
        if Value then
            clickTpConn = mouse.Button1Down:Connect(function()
                if mouse.Hit then teleportCoords(mouse.Hit.p.X, mouse.Hit.p.Y + 3, mouse.Hit.p.Z) end
            end)
        elseif clickTpConn then
            clickTpConn:Disconnect(); clickTpConn = nil
        end
    end,
})

local NoclipConnection, Clip = nil, true
LocalPlayerTab:CreateToggle({
    Name = "No Clip",
    CurrentValue = false,
    Callback = function(Value)
        Clip = not Value
        if NoclipConnection then NoclipConnection:Disconnect(); NoclipConnection = nil end
        if not Clip then
            NoclipConnection = RunService.Stepped:Connect(function()
                if not Clip and LocalPlayer.Character then
                    for _, v in ipairs(LocalPlayer.Character:GetDescendants()) do
                        if v:IsA("BasePart") and v.CanCollide then v.CanCollide = false end
                    end
                end
            end)
        end
    end,
})

LocalPlayerTab:CreateDivider()
LocalPlayerTab:CreateSlider({
    Name = "JumpPower Value",
    Range = { 50, 100 },
    Increment = 1,
    Suffix = "%",
    CurrentValue = 50,
    Callback = function(Value)
        jumpValue = Value
        local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
        if jumpEnabled and h then h.JumpPower = Value end
    end,
})

-- ==========================================
-- COMBAT TAB
-- ==========================================
local CombatTab = Window:CreateTab("Combat", nil)
CombatTab:CreateSection("Weapon Modifications")

local silentAimEnabled = false
CombatTab:CreateToggle({
    Name = "Silent Aim",
    CurrentValue = false,
    Flag = "SilentAimToggle",
    Callback = function(Value) silentAimEnabled = Value end,
})

do
    local __namecall
    __namecall = hookmetamethod(game, "__namecall", function(self, ...)
        local args, method = { ... }, tostring(getnamecallmethod())
        if not checkcaller() and silentAimEnabled and self == Workspace and method == "Raycast" then
            local mPos = UserInputService:GetMouseLocation()
            local bestDist, bestHRP = math.huge, nil
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character and p.Character:FindFirstChildWhichIsA("Humanoid", false) then
                    local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        local vp, onScreen = Camera:WorldToViewportPoint(hrp.Position)
                        if onScreen then
                            local d = (mPos - Vector2.new(vp.X, vp.Y)).Magnitude
                            if d < bestDist then bestDist, bestHRP = d, hrp end
                        end
                    end
                end
            end
            if bestHRP then
                args[2] = (bestHRP.Position - args[1]).Unit * 1000
                return __namecall(self, unpack(args))
            end
        end
        return __namecall(self, ...)
    end)
end

local function setSetting(childName, prop, val)
    local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
    if tool and tool:FindFirstChild(childName) then
        require(tool[childName])[prop] = val
    end
end

CombatTab:CreateToggle({ Name = "Instant Equip", CurrentValue = false, Callback = function(v) setSetting("Setting", "EquippedAnimationSpeed", v and 0 or 1) end })
CombatTab:CreateToggle({ Name = "Instant Reload", CurrentValue = false, Callback = function(v) setSetting("Setting", "ReloadTime", v and 0 or 1.5) end })
CombatTab:CreateToggle({ Name = "No Jam", CurrentValue = false, Callback = function(v) setSetting("Setting", "JamChance", v and 0 or 1) end })
CombatTab:CreateToggle({ Name = "No Recoil", CurrentValue = false, Callback = function(v) setSetting("Settings", "Recoil", v and 0 or 1) end })
CombatTab:CreateToggle({ Name = "No Spread", CurrentValue = false, Callback = function(v) setSetting("Settings", "Recoil", v and 0 or 1) end })
CombatTab:CreateToggle({ Name = "Full Auto", CurrentValue = false, Callback = function(v) setSetting("Setting", "Auto", v and 9e9 or 1) end })
CombatTab:CreateToggle({ Name = "Infinite Ammo (Use One Mag)", CurrentValue = false, Callback = function(v) setSetting("Setting", "AmmoPerMag", v and 1e9 or 30) end })
CombatTab:CreateToggle({ Name = "Infinite Range", CurrentValue = false, Callback = function(v) setSetting("Setting", "Range", v and 9e9 or 100) end })
CombatTab:CreateToggle({
    Name = "Life Steal",
    CurrentValue = false,
    Callback = function(v)
        local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
        if tool and tool:FindFirstChild("Setting") then
            local s = require(tool.Setting)
            s.LimitedAmmoEnabled = not v
            s.MaxAmmo = v and 1e8 or 100
            s.AmmoPerMag = v and 1e7 or 30
            s.Ammo = v and 1e8 or 100
        end
    end,
})
CombatTab:CreateToggle({ Name = "1 Tap", CurrentValue = false, Callback = function(v) setSetting("Setting", "BaseDamage", v and 9e9 or 10) end })
CombatTab:CreateToggle({ Name = "Sniper Mode", CurrentValue = false, Callback = function(v) setSetting("Setting", "SniperEnabled", v) end })

CombatTab:CreateSection("Aimbot")
do
    local keyAimOn, lockHead, bindKey = false, nil, Enum.KeyCode.K
    local function closestHead()
        local best, dMin = nil, math.huge
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return nil end
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local hum = p.Character:FindFirstChildOfClass("Humanoid")
                local head = p.Character:FindFirstChild("Head")
                if hum and hum.Health > 0 and head then
                    local d = (head.Position - hrp.Position).Magnitude
                    if d < dMin then dMin, best = d, head end
                end
            end
        end
        return best
    end
    local tog = CombatTab:CreateToggle({
        Name = "Enable Aimbot",
        Flag = "LockOnEnabled",
        CurrentValue = false,
        Callback = function(v) keyAimOn = v; lockHead = keyAimOn and closestHead() or nil end,
    })
    CombatTab:CreateInput({
        Name = "Keybind",
        PlaceholderText = "Input",
        RemoveTextAfterFocusLost = false,
        Callback = function(txt)
            local ok, k = pcall(function() return Enum.KeyCode[txt:upper()] end)
            bindKey = (ok and k) or Enum.KeyCode.K
        end,
    })
    UserInputService.InputBegan:Connect(function(inp, proc)
        if not proc and inp.UserInputType == Enum.UserInputType.Keyboard and inp.KeyCode == bindKey then
            keyAimOn = not keyAimOn
            tog:Set(keyAimOn)
            lockHead = keyAimOn and closestHead() or nil
        end
    end)
    RunService.RenderStepped:Connect(function()
        if keyAimOn then
            local hum = lockHead and lockHead.Parent and lockHead:IsDescendantOf(Workspace) and lockHead.Parent:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                Camera.CFrame = CFrame.new(Camera.CFrame.Position, lockHead.Position)
            else
                lockHead = closestHead()
            end
        end
    end)
end

CombatTab:CreateSection("Mobile Aimbot")
do
    local mobOn, mobPart = false, "HumanoidRootPart"
    RunService.RenderStepped:Connect(function()
        if mobOn then
            local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if not myRoot then return end
            local best, dMin = nil, math.huge
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character then
                    local hum = p.Character:FindFirstChild("Humanoid")
                    local part = p.Character:FindFirstChild(mobPart)
                    if hum and part and hum.Health > 0 then
                        local d = (myRoot.Position - part.Position).Magnitude
                        if d < dMin then dMin, best = d, part end
                    end
                end
            end
            if best then Camera.CFrame = CFrame.new(Camera.CFrame.Position, best.Position) end
        end
    end)
    CombatTab:CreateToggle({ Name = "Enable Aimbot", CurrentValue = false, Flag = "AimbotToggle", Callback = function(v) mobOn = v end })
    CombatTab:CreateDropdown({ Name = "Select Aim Part", Options = { "HumanoidRootPart", "Head" }, CurrentOption = { "HumanoidRootPart" }, Flag = "AimPartDropdown", Callback = function(v) mobPart = v[1] end })
end

CombatTab:CreateSection("FOV Circle")
do
    local sides, radius, fovOn, rain, col = 0, 100, false, false, Color3.fromRGB(255, 255, 255)
    local circle = Drawing.new("Circle")
    circle.Color, circle.Thickness, circle.NumSides, circle.Transparency, circle.Visible, circle.Filled, circle.Radius = col, 2, 300, 1, false, false, radius
    local poly = {}

    local function setPoly(n)
        for _, l in ipairs(poly) do l:Remove() end
        table.clear(poly)
        for _ = 1, n do
            local l = Drawing.new("Line")
            l.Color, l.Thickness, l.Transparency, l.Visible = col, 2, 1, false
            table.insert(poly, l)
        end
    end

    task.spawn(function()
        while true do
            task.wait()
            if rain then
                local c = Color3.fromHSV((tick() * 0.5) % 1, 1, 1)
                circle.Color = c
                for _, l in ipairs(poly) do l.Color = c end
            end
        end
    end)

    CombatTab:CreateToggle({
        Name = "Enable FOV Circle",
        CurrentValue = false,
        Flag = "EnableFOVShape",
        Callback = function(v)
            fovOn = v
            circle.Visible = fovOn and (sides == 0)
            for _, l in ipairs(poly) do l.Visible = fovOn and (sides >= 3) end
        end,
    })
    CombatTab:CreateToggle({
        Name = "Rainbow FOV Circle",
        CurrentValue = false,
        Flag = "RainbowToggle",
        Callback = function(v)
            rain = v
            if not rain then
                circle.Color = col
                for _, l in ipairs(poly) do l.Color = col end
            end
        end,
    })
    CombatTab:CreateColorPicker({
        Name = "FOV ColorPicker",
        Color = col,
        Flag = "FOVColorPicker",
        Callback = function(c)
            col = c
            if not rain then
                circle.Color = col
                for _, l in ipairs(poly) do l.Color = col end
            end
        end,
    })
    CombatTab:CreateSlider({
        Name = "Sides",
        Range = { 0, 13 },
        Increment = 1,
        Suffix = "%",
        CurrentValue = sides,
        Flag = "SidesSlider",
        Callback = function(v)
            sides = (v >= 3 or v == 0) and v or 0
            setPoly(sides >= 3 and sides or 0)
            circle.Visible = fovOn and (sides == 0)
            for _, l in ipairs(poly) do l.Visible = fovOn and (sides >= 3) end
        end,
    })
    CombatTab:CreateSlider({
        Name = "Radius",
        Range = { 10, 300 },
        Increment = 1,
        Suffix = "%",
        CurrentValue = radius,
        Flag = "RadiusSlider",
        Callback = function(v) radius = v; circle.Radius = radius end,
    })
    RunService.RenderStepped:Connect(function()
        local pos = Vector2.new(mouse.X, mouse.Y)
        if fovOn and sides == 0 then
            circle.Position, circle.Radius, circle.Visible = pos, radius, true
            for _, l in ipairs(poly) do l.Visible = false end
        elseif fovOn and sides >= 3 then
            circle.Visible = false
            for i = 1, sides do
                local a1 = (2 * math.pi / sides) * (i - 1) - math.pi / 2
                local a2 = (2 * math.pi / sides) * (i % sides) - math.pi / 2
                poly[i].From = Vector2.new(pos.X + radius * math.cos(a1), pos.Y + radius * math.sin(a1))
                poly[i].To = Vector2.new(pos.X + radius * math.cos(a2), pos.Y + radius * math.sin(a2))
                poly[i].Visible = true
            end
        else
            circle.Visible = false
            for _, l in ipairs(poly) do l.Visible = false end
        end
    end)
end

CombatTab:CreateSection("Snap Lines")
do
    local snapOn, snapRain, snapCol = false, false, Color3.fromRGB(255, 0, 0)
    local line = Drawing.new("Line")
    line.Visible, line.Thickness, line.Color = false, 2, snapCol

    RunService.RenderStepped:Connect(function()
        if not snapOn then line.Visible = false; return end
        local myHRP = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local mPos = UserInputService:GetMouseLocation()
        local best, dMin = nil, 300
        if myHRP then
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character then
                    local hrp = p.Character:FindFirstChild("HumanoidRootPart")
                    local head = p.Character:FindFirstChild("Head")
                    local hum = p.Character:FindFirstChildOfClass("Humanoid")
                    if hrp and head and hum and hum.Health > 0 then
                        local hScreen, hVis = Camera:WorldToViewportPoint(head.Position)
                        if hVis and (Vector2.new(hScreen.X, hScreen.Y) - mPos).Magnitude <= 150 then
                            local d = (myHRP.Position - hrp.Position).Magnitude
                            if d < dMin then dMin, best = d, hrp end
                        end
                    end
                end
            end
        end
        if best then
            local sp, vis = Camera:WorldToViewportPoint(best.Position)
            if vis then
                line.From = mPos
                line.To = Vector2.new(sp.X, sp.Y)
                line.Color = snapRain and Color3.fromRGB(math.sin(tick()) * 127 + 128, math.sin(tick() + 2) * 127 + 128, math.sin(tick() + 4) * 127 + 128) or snapCol
                line.Visible = true
                return
            end
        end
        line.Visible = false
    end)

    CombatTab:CreateToggle({ Name = "Snapline Enabled", CurrentValue = false, Callback = function(s) snapOn = s; if not s then line.Visible = false end end })
    CombatTab:CreateColorPicker({ Name = "Snapline Colorpicker", Color = snapCol, Callback = function(c) snapCol = c end })
    CombatTab:CreateToggle({ Name = "Rainbow Snaplines", CurrentValue = false, Callback = function(s) snapRain = s end })
end

CombatTab:CreateSection("TriggerBot (Pc Only)")
do
    local tbOn, tbDelay = false, 0.1
    CombatTab:CreateToggle({ Name = "TriggerBot", CurrentValue = false, Callback = function(v) tbOn = v end })
    CombatTab:CreateSlider({ Name = "Clicking Delay", Range = { 0.05, 1 }, Increment = 0.05, Suffix = "s", CurrentValue = 0.1, Callback = function(v) tbDelay = v end })
    task.spawn(function()
        while true do
            if tbOn and mouse.Target and mouse.Target.Parent and mouse.Target.Parent:FindFirstChild("Humanoid") and mouse.Target.Parent.Name ~= LocalPlayer.Name then
                mouse1press(); task.wait(); mouse1release(); task.wait(tbDelay)
            else
                task.wait(0.05)
            end
        end
    end)
end

-- ==========================================
-- MISC & SETTINGS TABS
-- ==========================================
local MiscTab = Window:CreateTab("Misc", nil)
MiscTab:CreateSection("BANK/ATM")
do
    local amt, autoDrop = "0", false
    MiscTab:CreateInput({ Name = "Amount (Cash) - Max: 10,000", PlaceholderText = "<ENTER_$_AMOUNT>", RemoveTextAfterFocusLost = false, Callback = function(v) amt = tostring(v) end })
    MiscTab:CreateButton({ Name = "Withdraw Amount", Callback = function() ReplicatedStorage:WaitForChild("BankAction"):FireServer("with", amt) end })
    MiscTab:CreateButton({ Name = "Deposit Amount", Callback = function() ReplicatedStorage:WaitForChild("BankProcessRemote"):InvokeServer("depo", amt) end })
    MiscTab:CreateButton({ Name = "Drop Amount", Callback = function() ReplicatedStorage:WaitForChild("BankProcessRemote"):InvokeServer("Drop", amt) end })
    MiscTab:CreateToggle({
        Name = "Automatic Drop Cash",
        CurrentValue = false,
        Callback = function(s)
            autoDrop = s
            if s then
                task.spawn(function()
                    while autoDrop do
                        ReplicatedStorage:WaitForChild("BankProcessRemote"):InvokeServer("Drop", amt)
                        task.wait(1.5)
                    end
                end)
            end
        end,
    })
end

MiscTab:CreateSection("Community")
MiscTab:CreateButton({ Name = "Discord", Callback = function() fireDiscord() end })

local SettingsTab = Window:CreateTab("Settings", nil)
SettingsTab:CreateSection("Game")
SettingsTab:CreateButton({ Name = "Rejoin Same Server", Callback = function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end })
SettingsTab:CreateButton({
    Name = "Hop server",
    Callback = function()
        local placeId = game.PlaceId
        local seen = {}
        pcall(function() seen = HttpService:JSONDecode(readfile("NotSameServers.json")) end)
        if #seen == 0 then table.insert(seen, os.date("!*t").hour); pcall(function() writefile("NotSameServers.json", HttpService:JSONEncode(seen)) end) end
        local cursor = ""
        while task.wait() do
            local url = "https://games.roblox.com/v1/games/" .. placeId .. "/servers/Public?sortOrder=Asc&limit=100" .. (cursor ~= "" and ("&cursor=" .. cursor) or "")
            local site = HttpService:JSONDecode(game:HttpGet(url))
            cursor = (site.nextPageCursor and site.nextPageCursor ~= "null") and site.nextPageCursor or ""
            for _, v in ipairs(site.data or {}) do
                local id = tostring(v.id)
                if tonumber(v.maxPlayers) > tonumber(v.playing) and not table.find(seen, id) then
                    table.insert(seen, id)
                    pcall(function()
                        writefile("NotSameServers.json", HttpService:JSONEncode(seen))
                        TeleportService:TeleportToPlaceInstance(placeId, id, LocalPlayer)
                    end)
                    task.wait(4)
                end
            end
        end
    end,
})
SettingsTab:CreateButton({
    Name = "Join server with lowest players",
    Callback = function()
        local site = HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
        if site.data and site.data[1] then
            TeleportService:TeleportToPlaceInstance(game.PlaceId, site.data[1].id, LocalPlayer)
        end
    end,
})
SettingsTab:CreateButton({ Name = "Join VC Server", Callback = function() TeleportService:Teleport(13453616108, LocalPlayer) end })

SettingsTab:CreateSection("Themes")
do
    local themes = { "Default", "Amber Glow", "Amethyst", "Bloom", "Dark Blue", "Green", "Light", "Ocean", "Serenity" }
    local selTheme = "Default"
    SettingsTab:CreateDropdown({ Name = "Select Theme", Options = themes, CurrentOption = { "Default" }, MultipleOptions = false, Flag = "ThemeSelector", Callback = function(o) selTheme = o[1] end })
    SettingsTab:CreateButton({ Name = "Apply Theme", Callback = function() Window.ModifyTheme(selTheme:gsub(" ", "")) end })
end

SettingsTab:CreateSection("Menu")
SettingsTab:CreateButton({
    Name = "Unload Script",
    Callback = function()
        trollMarketSoundEnabled = false
        if stopTrollAndKickAllFn then stopTrollAndKickAllFn(false) end
        if cancelPostStopAntiFlingFn then cancelPostStopAntiFlingFn() end
        stopPreview(false)
        local cg = game.CoreGui:FindFirstChild("CustomScreenGui")
        if cg then cg:Destroy() end
        Rayfield:Destroy()
    end,
})
SettingsTab:CreateButton({
    Name = "Panic Button",
    Callback = function() LocalPlayer:Kick("#1 Panic Button") end,
})
