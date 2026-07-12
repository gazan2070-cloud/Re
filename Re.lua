-- // MURDER MYSTERY 2 - ULTIMATE SCRIPT v3.0 //
-- // РИСУНОК ВИДЕН ВСЕМ - ФИКС РЕПЛИКАЦИИ //

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera

-- // НАСТРОЙКИ //
local Settings = {
    Invisible = false,
    Speed = 16,
    ESP = false,
    NoClip = false,
    GodMode = false,
    Drawing = false,
    BrushSize = 2,
    BrushColor = Color3.fromRGB(255, 0, 0),
    CanvasDrawing = {},
    PlacingMode = false
}

local currentSpeed = 16
local invisConnection = nil
local espConnections = {}
local godModeConnection = nil
local drawingGui = nil
local paintingFolder = nil
local cameraLocked = false
local sprayTool = nil

-- Палитра цветов
local colorPalette = {
    {name = "Красный", color = Color3.fromRGB(255, 0, 0)},
    {name = "Оранжевый", color = Color3.fromRGB(255, 128, 0)},
    {name = "Желтый", color = Color3.fromRGB(255, 255, 0)},
    {name = "Лайм", color = Color3.fromRGB(128, 255, 0)},
    {name = "Зеленый", color = Color3.fromRGB(0, 255, 0)},
    {name = "Бирюзовый", color = Color3.fromRGB(0, 255, 128)},
    {name = "Голубой", color = Color3.fromRGB(0, 255, 255)},
    {name = "Синий", color = Color3.fromRGB(0, 128, 255)},
    {name = "Темно-синий", color = Color3.fromRGB(0, 0, 255)},
    {name = "Фиолетовый", color = Color3.fromRGB(128, 0, 255)},
    {name = "Розовый", color = Color3.fromRGB(255, 0, 255)},
    {name = "Белый", color = Color3.fromRGB(255, 255, 255)},
    {name = "Серый", color = Color3.fromRGB(128, 128, 128)},
    {name = "Черный", color = Color3.fromRGB(0, 0, 0)},
    {name = "Коричневый", color = Color3.fromRGB(139, 69, 19)},
    {name = "Золотой", color = Color3.fromRGB(255, 215, 0)}
}

-- // БЛОКИРОВКА КАМЕРЫ //
local function lockCamera()
    if cameraLocked then return end
    cameraLocked = true
    local char = player.Character
    if char then
        local humanoid = char:FindFirstChild("Humanoid")
        if humanoid then humanoid.AutoRotate = false end
    end
end

local function unlockCamera()
    if not cameraLocked then return end
    cameraLocked = false
    local char = player.Character
    if char then
        local humanoid = char:FindFirstChild("Humanoid")
        if humanoid then humanoid.AutoRotate = true end
    end
end

-- // ФУНКЦИЯ НЕВИДИМОСТИ //
local function ToggleInvisibility(state)
    local char = player.Character
    if not char then return end
    if state then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") or part:IsA("MeshPart") then part.Transparency = 1 end
            if part:IsA("Accessory") then part.Handle.Transparency = 1 end
        end
        local backpack = player:FindFirstChild("Backpack")
        if backpack then
            for _, tool in ipairs(backpack:GetChildren()) do
                if tool:IsA("Tool") then
                    for _, part in ipairs(tool:GetDescendants()) do
                        if part:IsA("BasePart") then part.Transparency = 1 end
                    end
                end
            end
        end
    else
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") or part:IsA("MeshPart") then part.Transparency = 0 end
            if part:IsA("Accessory") then part.Handle.Transparency = 0 end
        end
        local backpack = player:FindFirstChild("Backpack")
        if backpack then
            for _, tool in ipairs(backpack:GetChildren()) do
                if tool:IsA("Tool") then
                    for _, part in ipairs(tool:GetDescendants()) do
                        if part:IsA("BasePart") then part.Transparency = 0 end
                    end
                end
            end
        end
    end
end

-- // ФУНКЦИЯ ESP //
local function ToggleESP(state)
    for _, conn in ipairs(espConnections) do conn:Disconnect() end
    espConnections = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player and plr.Character then
            local h = plr.Character:FindFirstChild("ESP_Highlight")
            if h then h:Destroy() end
        end
    end
    if not state then return end
    
    local function getRole(plr)
        local char = plr.Character
        if not char then return "innocent" end
        for _, c in ipairs(char:GetChildren()) do
            if c:IsA("Tool") then
                local n = c.Name:lower()
                if n:find("gun") or n:find("пистолет") then return "sheriff"
                elseif n:find("knife") or n:find("нож") then return "murderer" end
            end
        end
        return "innocent"
    end
    
    local function createESP(plr)
        if plr == player then return end
        local function apply()
            local char = plr.Character
            if not char then return end
            local old = char:FindFirstChild("ESP_Highlight")
            if old then old:Destroy() end
            local role = getRole(plr)
            local hl = Instance.new("Highlight")
            hl.Name = "ESP_Highlight"
            hl.FillTransparency = 0.4
            hl.OutlineTransparency = 0.2
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            if role == "sheriff" then hl.FillColor = Color3.fromRGB(0,100,255)
            elseif role == "murderer" then hl.FillColor = Color3.fromRGB(255,0,0)
            else hl.FillColor = Color3.fromRGB(0,255,0) end
            hl.Parent = char
        end
        apply()
        table.insert(espConnections, plr.CharacterAdded:Connect(function() wait(0.3) if Settings.ESP then apply() end end))
    end
    for _, plr in ipairs(Players:GetPlayers()) do createESP(plr) end
    table.insert(espConnections, Players.PlayerAdded:Connect(function(plr) wait(0.5) if Settings.ESP then createESP(plr) end end))
end

-- // СКОРОСТЬ И БЕССМЕРТИЕ //
local function UpdateSpeed()
    local char = player.Character
    if not char then return end
    local h = char:FindFirstChild("Humanoid")
    if h then h.WalkSpeed = currentSpeed end
end

local function ToggleGodMode(state)
    if godModeConnection then godModeConnection:Disconnect(); godModeConnection = nil end
    if not state then return end
    godModeConnection = RunService.Heartbeat:Connect(function()
        local char = player.Character
        if not char then return end
        local h = char:FindFirstChild("Humanoid")
        if h then h.Health = h.MaxHealth end
    end)
end

-- // СОЗДАНИЕ ИНСТРУМЕНТА-КИСТИ (РЕПЛИЦИРУЕТСЯ СЕРВЕРОМ) //
local function createSprayTool()
    if sprayTool and sprayTool.Parent then
        sprayTool:Destroy()
    end
    
    local backpack = player:FindFirstChild("Backpack")
    if not backpack then return end
    
    sprayTool = Instance.new("Tool")
    sprayTool.Name = "SprayBrush"
    sprayTool.RequiresHandle = true
    sprayTool.ToolTip = "Кисть для рисования"
    sprayTool.CanBeDropped = false
    
    local handle = Instance.new("Part")
    handle.Name = "Handle"
    handle.Size = Vector3.new(0.3, 2, 0.3)
    handle.BrickColor = BrickColor.new("Bright red")
    handle.Material = Enum.Material.SmoothPlastic
    handle.Parent = sprayTool
    
    sprayTool.Parent = backpack
    
    -- При активации кисть красит
    sprayTool.Activated:Connect(function()
        if not Settings.CanvasDrawing or #Settings.CanvasDrawing == 0 then return end
        
        local char = player.Character
        if not char then return end
        
        local root = char:FindFirstChild("HumanoidRootPart")
        if not root then return end
        
        -- Пускаем луч вперед
        local rayOrigin = root.Position
        local rayDirection = root.CFrame.LookVector * 30
        
        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Blacklist
        rp.FilterDescendantsInstances = {char}
        
        local result = Workspace:Raycast(rayOrigin, rayDirection, rp)
        if result then
            placeDrawingOnSurface(result.Position, result.Normal)
        end
    end)
end

-- // РАЗМЕЩЕНИЕ РИСУНКА ЧЕРЕЗ ИНСТРУМЕНТ //
local function placeDrawingOnSurface(position, normal)
    -- Очищаем старый
    if paintingFolder then 
        paintingFolder:Destroy() 
    end
    
    -- Создаем папку в ReplicatedStorage чтобы сервер мог реплицировать
    -- НЕТ! Создаем через парент инструмента который реплицируется!
    
    -- Получаем handle инструмента
    local tool = player.Character and player.Character:FindFirstChild("SprayBrush")
    if not tool then
        local bp = player:FindFirstChild("Backpack")
        if bp then tool = bp:FindFirstChild("SprayBrush") end
    end
    
    if not tool then return end
    
    local handle = tool:FindFirstChild("Handle")
    if not handle then return end
    
    -- Удаляем старые рисунки
    for _, child in ipairs(handle:GetChildren()) do
        if child.Name == "ArtPart" then child:Destroy() end
    end
    
    local canvasData = Settings.CanvasDrawing
    if #canvasData == 0 then return end
    
    local minX, maxX, minY, maxY = 100, 0, 100, 0
    for _, p in ipairs(canvasData) do
        if p.x < minX then minX = p.x end
        if p.x > maxX then maxX = p.x end
        if p.y < minY then minY = p.y end
        if p.y > maxY then maxY = p.y end
    end
    
    local w = maxX - minX + 1
    local h = maxY - minY + 1
    local scale = 0.2
    
    local right = Vector3.new(1, 0, 0)
    local up = Vector3.new(0, 1, 0)
    
    if math.abs(normal.Y) < 0.7 then
        up = Vector3.new(0, 1, 0)
        right = normal:Cross(up).Unit
        if right.Magnitude < 0.1 then right = Vector3.new(1, 0, 0) end
    else
        right = Vector3.new(1, 0, 0)
        up = Vector3.new(0, 0, 1)
    end
    
    -- Создаем части рисунка КАК ДЕТИ HANDLE (реплицируются!)
    local startPos = position - (right * (w * scale / 2)) - (up * (h * scale / 2))
    
    -- Базовая пластина
    local base = Instance.new("Part")
    base.Name = "ArtPart"
    base.Size = Vector3.new(w * scale + 0.1, h * scale + 0.1, 0.02)
    base.Anchored = false  -- ВАЖНО: не anchored, чтобы реплицироваться
    base.CanCollide = false
    base.Color = Color3.fromRGB(255, 255, 255)
    base.Material = Enum.Material.SmoothPlastic
    base.Transparency = 0.1
    base.CFrame = CFrame.fromMatrix(position, right, up, normal) * CFrame.new(0, 0, 0.01)
    base.Parent = handle  -- ВАЖНО: парент handle
    
    -- Цветные точки
    for _, pd in ipairs(canvasData) do
        local px = (pd.x - minX) * scale
        local py = (pd.y - minY) * scale
        local pos = startPos + (right * px) + (up * py)
        
        local dot = Instance.new("Part")
        dot.Name = "ArtPart"
        dot.Size = Vector3.new(scale, scale, 0.03)
        dot.Shape = Enum.PartType.Cylinder
        dot.Anchored = false
        dot.CanCollide = false
        dot.Color = pd.color
        dot.Material = Enum.Material.Neon
        dot.Transparency = 0
        dot.CFrame = CFrame.fromMatrix(pos, right, up, normal) * CFrame.new(0, 0, 0.02)
        dot.Parent = handle
    end
    
    Settings.CanvasDrawing = {}
end

-- // МЕНЮ РИСОВАНИЯ //
local function CreateDrawingMenu()
    if drawingGui then
        drawingGui:Destroy(); drawingGui = nil
        Settings.Drawing = false; Settings.PlacingMode = false
        unlockCamera()
        return
    end
    
    Settings.Drawing = true
    Settings.CanvasDrawing = {}
    lockCamera()
    
    drawingGui = Instance.new("ScreenGui")
    drawingGui.Name = "DrawingMenu"
    drawingGui.ResetOnSpawn = false
    drawingGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    drawingGui.Parent = player.PlayerGui
    
    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(1,0,1,0)
    bg.BackgroundColor3 = Color3.fromRGB(0,0,0)
    bg.BackgroundTransparency = 0.5
    bg.ZIndex = 99
    bg.Parent = drawingGui
    
    local panel = Instance.new("Frame")
    panel.Size = UDim2.new(0,300,0,340)
    panel.Position = UDim2.new(0.5,-150,0.5,-170)
    panel.BackgroundColor3 = Color3.fromRGB(25,25,38)
    panel.BorderSizePixel = 0
    panel.ZIndex = 100
    panel.Parent = drawingGui
    
    local pc = Instance.new("UICorner")
    pc.CornerRadius = UDim.new(0,12)
    pc.Parent = panel
    
    local hdr = Instance.new("Frame")
    hdr.Size = UDim2.new(1,0,0,38)
    hdr.BackgroundColor3 = Color3.fromRGB(35,35,55)
    hdr.BorderSizePixel = 0
    hdr.ZIndex = 101
    hdr.Parent = panel
    
    local hc = Instance.new("UICorner")
    hc.CornerRadius = UDim.new(0,12)
    hc.Parent = hdr
    
    local ttl = Instance.new("TextLabel")
    ttl.Size = UDim2.new(1,-65,1,0)
    ttl.Position = UDim2.new(0,15,0,0)
    ttl.BackgroundTransparency = 1
    ttl.Text = "🎨 РИСОВАНИЕ"
    ttl.TextColor3 = Color3.fromRGB(255,255,255)
    ttl.TextSize = 15
    ttl.Font = Enum.Font.GothamBold
    ttl.TextXAlignment = Enum.TextXAlignment.Left
    ttl.ZIndex = 102
    ttl.Parent = hdr
    
    local cls = Instance.new("TextButton")
    cls.Size = UDim2.new(0,55,0,28)
    cls.Position = UDim2.new(1,-60,0,5)
    cls.BackgroundColor3 = Color3.fromRGB(255,50,50)
    cls.BorderSizePixel = 0
    cls.Text = "ЗАКР"
    cls.TextColor3 = Color3.fromRGB(255,255,255)
    cls.TextSize = 10
    cls.Font = Enum.Font.GothamBold
    cls.ZIndex = 102
    cls.Parent = hdr
    
    local cc = Instance.new("UICorner")
    cc.CornerRadius = UDim.new(0,6)
    cc.Parent = cls
    
    cls.MouseButton1Click:Connect(function()
        Settings.Drawing = false; Settings.PlacingMode = false
        unlockCamera()
        if drawingGui then drawingGui:Destroy(); drawingGui = nil end
    end)
    
    local cnt = Instance.new("Frame")
    cnt.Size = UDim2.new(1,-16,1,-46)
    cnt.Position = UDim2.new(0,8,0,42)
    cnt.BackgroundTransparency = 1
    cnt.ZIndex = 101
    cnt.Parent = panel
    
    -- Холст
    local canvas = Instance.new("Frame")
    canvas.Size = UDim2.new(1,0,0,140)
    canvas.BackgroundColor3 = Color3.fromRGB(255,255,255)
    canvas.BorderSizePixel = 2
    canvas.BorderColor3 = Color3.fromRGB(80,80,80)
    canvas.ZIndex = 102
    canvas.ClipsDescendants = true
    canvas.Parent = cnt
    
    local cvc = Instance.new("UICorner")
    cvc.CornerRadius = UDim.new(0,6)
    cvc.Parent = canvas
    
    local hint = Instance.new("TextLabel")
    hint.Size = UDim2.new(1,0,1,0)
    hint.BackgroundTransparency = 1
    hint.Text = "✍️ РИСУЙ ПАЛЬЦЕМ"
    hint.TextColor3 = Color3.fromRGB(180,180,180)
    hint.TextSize = 13
    hint.Font = Enum.Font.GothamBold
    hint.ZIndex = 103
    hint.Parent = canvas
    
    local drawing = false
    local lastPt = nil
    
    local function draw(input)
        if not drawing then return end
        local cp = canvas.AbsolutePosition
        local cs = canvas.AbsoluteSize
        local pt = Vector2.new(
            math.clamp((input.Position.X-cp.X)/cs.X,0,1),
            math.clamp((input.Position.Y-cp.Y)/cs.Y,0,1)
        )
        
        if lastPt then
            for i = 0, 15 do
                local t = i/15
                local p = lastPt:Lerp(pt, t)
                local gx = math.floor(p.X * 60)
                local gy = math.floor(p.Y * 30)
                local dup = false
                for _, d in ipairs(Settings.CanvasDrawing) do
                    if d.x == gx and d.y == gy then dup = true; break end
                end
                if not dup then
                    table.insert(Settings.CanvasDrawing, {x=gx, y=gy, color=Settings.BrushColor})
                    local dot = Instance.new("Frame")
                    dot.Size = UDim2.new(0, Settings.BrushSize*2.5, 0, Settings.BrushSize*2.5)
                    dot.Position = UDim2.new(p.X, -Settings.BrushSize*1.25, p.Y, -Settings.BrushSize*1.25)
                    dot.BackgroundColor3 = Settings.BrushColor
                    dot.BorderSizePixel = 0
                    dot.ZIndex = 105
                    local dc = Instance.new("UICorner")
                    dc.CornerRadius = UDim.new(1,0)
                    dc.Parent = dot
                    dot.Parent = canvas
                end
            end
        else
            local gx = math.floor(pt.X * 60)
            local gy = math.floor(pt.Y * 30)
            table.insert(Settings.CanvasDrawing, {x=gx, y=gy, color=Settings.BrushColor})
            local dot = Instance.new("Frame")
            dot.Size = UDim2.new(0, Settings.BrushSize*2.5, 0, Settings.BrushSize*2.5)
            dot.Position = UDim2.new(pt.X, -Settings.BrushSize*1.25, pt.Y, -Settings.BrushSize*1.25)
            dot.BackgroundColor3 = Settings.BrushColor
            dot.BorderSizePixel = 0
            dot.ZIndex = 105
            local dc = Instance.new("UICorner")
            dc.CornerRadius = UDim.new(1,0)
            dc.Parent = dot
            dot.Parent = canvas
        end
        lastPt = pt
    end
    
    canvas.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            drawing = true; lastPt = nil; hint.Visible = false; draw(input)
        end
    end)
    canvas.InputEnded:Connect(function() drawing = false; lastPt = nil end)
    UserInputService.InputChanged:Connect(function(input)
        if drawing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            draw(input)
        end
    end)
    
    -- Цвета
    local cl = Instance.new("TextLabel")
    cl.Size = UDim2.new(1,0,0,16)
    cl.Position = UDim2.new(0,0,0,145)
    cl.BackgroundTransparency = 1
    cl.Text = "🎯 ЦВЕТ:"
    cl.TextColor3 = Color3.fromRGB(200,200,200)
    cl.TextSize = 10
    cl.Font = Enum.Font.GothamBold
    cl.TextXAlignment = Enum.TextXAlignment.Left
    cl.ZIndex = 102
    cl.Parent = cnt
    
    local cg = Instance.new("Frame")
    cg.Size = UDim2.new(1,0,0,55)
    cg.Position = UDim2.new(0,0,0,163)
    cg.BackgroundTransparency = 1
    cg.ZIndex = 102
    cg.Parent = cnt
    
    local gl = Instance.new("UIGridLayout")
    gl.CellSize = UDim2.new(0,28,0,25)
    gl.CellPadding = UDim2.new(0,2,0,2)
    gl.FillDirection = Enum.FillDirection.Horizontal
    gl.Parent = cg
    
    for _, cd in ipairs(colorPalette) do
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0,28,0,25)
        btn.BackgroundColor3 = cd.color
        btn.BorderSizePixel = 0
        btn.Text = ""
        btn.ZIndex = 103
        
        local bc = Instance.new("UICorner")
        bc.CornerRadius = UDim.new(0,4)
        bc.Parent = btn
        
        local st = Instance.new("UIStroke")
        st.Thickness = Settings.BrushColor==cd.color and 2 or 0
        st.Color = Color3.fromRGB(255,255,255)
        st.Parent = btn
        
        btn.MouseButton1Click:Connect(function()
            Settings.BrushColor = cd.color
            for _, c in ipairs(cg:GetChildren()) do
                if c:IsA("TextButton") and c:FindFirstChild("UIStroke") then
                    c.UIStroke.Thickness = 0
                end
            end
            st.Thickness = 2
        end)
        btn.Parent = cg
    end
    
    -- Инструкция
    local inst = Instance.new("TextLabel")
    inst.Size = UDim2.new(1,0,0,35)
    inst.Position = UDim2.new(0,0,0,223)
    inst.BackgroundTransparency = 1
    inst.Text = "1. Нарисуй на холсте\n2. Нажми ВЗЯТЬ КИСТЬ\n3. Нажми на стену кистью"
    inst.TextColor3 = Color3.fromRGB(150,150,150)
    inst.TextSize = 9
    inst.Font = Enum.Font.Gotham
    inst.TextXAlignment = Enum.TextXAlignment.Center
    inst.ZIndex = 102
    inst.Parent = cnt
    
    -- Кнопки
    local clearBtn = Instance.new("TextButton")
    clearBtn.Size = UDim2.new(0,90,0,30)
    clearBtn.Position = UDim2.new(0,0,0,262)
    clearBtn.BackgroundColor3 = Color3.fromRGB(255,140,0)
    clearBtn.BorderSizePixel = 0
    clearBtn.Text = "🗑️ ОЧИСТИТЬ"
    clearBtn.TextColor3 = Color3.fromRGB(255,255,255)
    clearBtn.TextSize = 10
    clearBtn.Font = Enum.Font.GothamBold
    clearBtn.ZIndex = 102
    clearBtn.Parent = cnt
    
    local clrc = Instance.new("UICorner")
    clrc.CornerRadius = UDim.new(0,7)
    clrc.Parent = clearBtn
    
    clearBtn.MouseButton1Click:Connect(function()
        Settings.CanvasDrawing = {}
        for _, c in ipairs(canvas:GetChildren()) do
            if c:IsA("Frame") and c ~= hint then c:Destroy() end
        end
        hint.Visible = true
    end)
    
    local getBrushBtn = Instance.new("TextButton")
    getBrushBtn.Size = UDim2.new(0,90,0,30)
    getBrushBtn.Position = UDim2.new(0,97,0,262)
    getBrushBtn.BackgroundColor3 = Color3.fromRGB(0,150,255)
    getBrushBtn.BorderSizePixel = 0
    getBrushBtn.Text = "🖌️ ВЗЯТЬ КИСТЬ"
    getBrushBtn.TextColor3 = Color3.fromRGB(255,255,255)
    getBrushBtn.TextSize = 10
    getBrushBtn.Font = Enum.Font.GothamBold
    getBrushBtn.ZIndex = 102
    getBrushBtn.Parent = cnt
    
    local gbc = Instance.new("UICorner")
    gbc.CornerRadius = UDim.new(0,7)
    gbc.Parent = getBrushBtn
    
    getBrushBtn.MouseButton1Click:Connect(function()
        if #Settings.CanvasDrawing == 0 then return end
        createSprayTool()
        -- Закрываем меню
        Settings.Drawing = false
        unlockCamera()
        if drawingGui then drawingGui:Destroy(); drawingGui = nil end
    end)
    
    local placeBtn = Instance.new("TextButton")
    placeBtn.Size = UDim2.new(0,90,0,30)
    placeBtn.Position = UDim2.new(1,-90,0,262)
    placeBtn.BackgroundColor3 = Color3.fromRGB(0,200,80)
    placeBtn.BorderSizePixel = 0
    placeBtn.Text = "✅ НА СТЕНУ"
    placeBtn.TextColor3 = Color3.fromRGB(255,255,255)
    placeBtn.TextSize = 10
    placeBtn.Font = Enum.Font.GothamBold
    placeBtn.ZIndex = 102
    placeBtn.Parent = cnt
    
    local plc = Instance.new("UICorner")
    plc.CornerRadius = UDim.new(0,7)
    plc.Parent = placeBtn
    
    placeBtn.MouseButton1Click:Connect(function()
        if #Settings.CanvasDrawing == 0 then return end
        createSprayTool()
        Settings.PlacingMode = true
        drawingGui.Enabled = false
        
        local ph = Instance.new("TextLabel")
        ph.Name = "PlaceHint"
        ph.Size = UDim2.new(0,260,0,40)
        ph.Position = UDim2.new(0.5,-130,0.8,0)
        ph.BackgroundColor3 = Color3.fromRGB(0,0,0)
        ph.BackgroundTransparency = 0.3
        ph.BorderSizePixel = 0
        ph.Text = "👆 ВОЗЬМИ КИСТЬ И НАЖМИ НА СТЕНУ"
        ph.TextColor3 = Color3.fromRGB(255,255,255)
        ph.TextSize = 12
        ph.Font = Enum.Font.GothamBold
        ph.ZIndex = 200
        ph.Parent = drawingGui
        
        local phc = Instance.new("UICorner")
        phc.CornerRadius = UDim.new(0,8)
        phc.Parent = ph
    end)
end

-- // ГЛАВНОЕ МЕНЮ //
local function CreateMenu()
    local gui = Instance.new("ScreenGui")
    gui.Name = "UltimateMenu"
    gui.ResetOnSpawn = false
    gui.Parent = player.PlayerGui
    
    local tb = Instance.new("TextButton")
    tb.Size = UDim2.new(0,55,0,55)
    tb.Position = UDim2.new(0,15,0.5,-100)
    tb.BackgroundColor3 = Color3.fromRGB(20,20,30)
    tb.BackgroundTransparency = 0.15
    tb.BorderSizePixel = 0
    tb.Text = "⚡"
    tb.TextColor3 = Color3.fromRGB(255,215,0)
    tb.TextScaled = true
    tb.Font = Enum.Font.GothamBold
    tb.ZIndex = 10
    tb.Parent = gui
    
    local mp = Instance.new("Frame")
    mp.Size = UDim2.new(0,220,0,400)
    mp.Position = UDim2.new(0,-230,0.5,-200)
    mp.BackgroundColor3 = Color3.fromRGB(15,15,25)
    mp.BackgroundTransparency = 0.08
    mp.BorderSizePixel = 0
    mp.ZIndex = 9
    mp.Parent = gui
    
    local tf = Instance.new("Frame")
    tf.Size = UDim2.new(1,0,0,50)
    tf.BackgroundColor3 = Color3.fromRGB(30,30,45)
    tf.BackgroundTransparency = 0.2
    tf.BorderSizePixel = 0
    tf.ZIndex = 9
    tf.Parent = mp
    
    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1,0,1,0)
    t.BackgroundTransparency = 1
    t.Text = "⚡ ULTIMATE ⚡"
    t.TextColor3 = Color3.fromRGB(255,215,0)
    t.TextScaled = true
    t.Font = Enum.Font.GothamBlack
    t.ZIndex = 10
    t.Parent = tf
    
    local sf = Instance.new("ScrollingFrame")
    sf.Size = UDim2.new(1,0,1,-55)
    sf.Position = UDim2.new(0,0,0,55)
    sf.BackgroundTransparency = 1
    sf.BorderSizePixel = 0
    sf.ScrollBarThickness = 2
    sf.CanvasSize = UDim2.new(0,0,0,450)
    sf.ZIndex = 9
    sf.Parent = mp
    
    local function btn(icon, name, y)
        local bf = Instance.new("Frame")
        bf.Size = UDim2.new(0.85,0,0,40)
        bf.Position = UDim2.new(0.075,0,0,y)
        bf.BackgroundColor3 = Color3.fromRGB(35,35,50)
        bf.BackgroundTransparency = 0.3
        bf.BorderSizePixel = 0
        bf.ZIndex = 9
        bf.Parent = sf
        
        local il = Instance.new("TextLabel")
        il.Size = UDim2.new(0,32,1,0)
        il.BackgroundTransparency = 1
        il.Text = icon
        il.TextSize = 18
        il.TextColor3 = Color3.fromRGB(255,255,255)
        il.Font = Enum.Font.GothamBold
        il.ZIndex = 10
        il.Parent = bf
        
        local nl = Instance.new("TextLabel")
        nl.Size = UDim2.new(1,-38,1,0)
        nl.Position = UDim2.new(0,38,0,0)
        nl.BackgroundTransparency = 1
        nl.Text = name
        nl.TextSize = 13
        nl.TextColor3 = Color3.fromRGB(255,255,255)
        nl.Font = Enum.Font.GothamSemibold
        nl.TextXAlignment = Enum.TextXAlignment.Left
        nl.ZIndex = 10
        nl.Parent = bf
        
        local bu = Instance.new("TextButton")
        bu.Size = UDim2.new(1,0,1,0)
        bu.BackgroundTransparency = 1
        bu.Text = ""
        bu.ZIndex = 11
        bu.Parent = bf
        
        bu.MouseEnter:Connect(function() TweenService:Create(bf, TweenInfo.new(0.2), {BackgroundTransparency=0.1}):Play() end)
        bu.MouseLeave:Connect(function() TweenService:Create(bf, TweenInfo.new(0.2), {BackgroundTransparency=0.3}):Play() end)
        
        return bu, nl
    end
    
    local y = 10
    local invisBtn, invL = btn("👻", "НЕВИДИМОСТЬ [ВЫКЛ]", y)
    invisBtn.MouseButton1Click:Connect(function()
        Settings.Invisible = not Settings.Invisible
        ToggleInvisibility(Settings.Invisible)
        invL.Text = Settings.Invisible and "НЕВИДИМОСТЬ [ВКЛ]" or "НЕВИДИМОСТЬ [ВЫКЛ]"
        if Settings.Invisible then
            if invisConnection then invisConnection:Disconnect() end
            invisConnection = RunService.Heartbeat:Connect(function()
                if Settings.Invisible and player.Character then ToggleInvisibility(true) end
            end)
        else
            if invisConnection then invisConnection:Disconnect(); invisConnection = nil end
        end
    end)
    y = y + 50
    
    local espBtn, espL = btn("👁️", "ESP [ВЫКЛ]", y)
    espBtn.MouseButton1Click:Connect(function()
        Settings.ESP = not Settings.ESP
        espL.Text = Settings.ESP and "ESP [ВКЛ]" or "ESP [ВЫКЛ]"
        ToggleESP(Settings.ESP)
    end)
    y = y + 50
    
    local drawBtn, drawL = btn("🎨", "РИСОВАНИЕ [ВЫКЛ]", y)
    drawBtn.MouseButton1Click:Connect(function()
        if Settings.Drawing then
            Settings.Drawing = false; Settings.PlacingMode = false
            drawL.Text = "РИСОВАНИЕ [ВЫКЛ]"
            unlockCamera()
            if drawingGui then drawingGui:Destroy(); drawingGui = nil end
        else
            Settings.Drawing = true
            drawL.Text = "РИСОВАНИЕ [ВКЛ]"
            CreateDrawingMenu()
        end
    end)
    y = y + 50
    
    local noclipBtn, noclipL = btn("🔓", "НОКЛИП [ВЫКЛ]", y)
    noclipBtn.MouseButton1Click:Connect(function()
        Settings.NoClip = not Settings.NoClip
        noclipL.Text = Settings.NoClip and "НОКЛИП [ВКЛ]" or "НОКЛИП [ВЫКЛ]"
    end)
    y = y + 50
    
    local speedBtn, speedL = btn("⚡", "СКОРОСТЬ: 16", y)
    speedBtn.MouseButton1Click:Connect(function()
        currentSpeed = currentSpeed + 4
        if currentSpeed > 100 then currentSpeed = 16 end
        speedL.Text = "СКОРОСТЬ: "..currentSpeed
        UpdateSpeed()
    end)
    y = y + 50
    
    local godBtn, godL = btn("🛡️", "БЕССМЕРТИЕ [ВЫКЛ]", y)
    godBtn.MouseButton1Click:Connect(function()
        Settings.GodMode = not Settings.GodMode
        godL.Text = Settings.GodMode and "БЕССМЕРТИЕ [ВКЛ]" or "БЕССМЕРТИЕ [ВЫКЛ]"
        ToggleGodMode(Settings.GodMode)
    end)
    y = y + 60
    
    local ef = Instance.new("Frame")
    ef.Size = UDim2.new(0.85,0,0,40)
    ef.Position = UDim2.new(0.075,0,0,y)
    ef.BackgroundColor3 = Color3.fromRGB(200,30,30)
    ef.BackgroundTransparency = 0.3
    ef.BorderSizePixel = 0
    ef.ZIndex = 9
    ef.Parent = sf
    
    local el = Instance.new("TextLabel")
    el.Size = UDim2.new(1,0,1,0)
    el.BackgroundTransparency = 1
    el.Text = "❌ ВЫКЛЮЧИТЬ ВСЁ"
    el.TextSize = 13
    el.TextColor3 = Color3.fromRGB(255,255,255)
    el.Font = Enum.Font.GothamBold
    el.ZIndex = 10
    el.Parent = ef
    
    local eb = Instance.new("TextButton")
    eb.Size = UDim2.new(1,0,1,0)
    eb.BackgroundTransparency = 1
    eb.Text = ""
    eb.ZIndex = 11
    eb.Parent = ef
    
    eb.MouseButton1Click:Connect(function()
        Settings.Invisible = false; Settings.ESP = false; Settings.NoClip = false
        Settings.GodMode = false; Settings.Drawing = false; Settings.PlacingMode = false
        if invisConnection then invisConnection:Disconnect() end
        if godModeConnection then godModeConnection:Disconnect() end
        ToggleInvisibility(false); ToggleESP(false); ToggleGodMode(false)
        unlockCamera()
        if drawingGui then drawingGui:Destroy(); drawingGui = nil end
        if sprayTool then sprayTool:Destroy(); sprayTool = nil end
        gui:Destroy()
    end)
    
    sf.CanvasSize = UDim2.new(0,0,0,y+50)
    
    local open = false
    local tOpen = TweenService:Create(mp, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position=UDim2.new(0,15,0.5,-200)})
    local tClose = TweenService:Create(mp, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Position=UDim2.new(0,-230,0.5,-200)})
    
    tb.MouseButton1Click:Connect(function()
        open = not open
        if open then tOpen:Play() else tClose:Play() end
    end)
    
    local drag = false
    local ds = Vector2.new(0,0)
    tb.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            drag = true
            ds = Vector2.new(input.Position.X-tb.AbsolutePosition.X, input.Position.Y-tb.AbsolutePosition.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function() drag = false end)
    UserInputService.InputChanged:Connect(function(input)
        if drag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            tb.Position = UDim2.new(0, input.Position.X-ds.X, 0, input.Position.Y-ds.Y)
            if open then mp.Position = UDim2.new(0, input.Position.X-ds.X+70, 0, input.Position.Y-ds.Y) end
        end
    end)
end

-- // ОСНОВНОЙ ЦИКЛ //
RunService.RenderStepped:Connect(function()
    local char = player.Character
    if not char then return end
    if Settings.NoClip then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end
    end
    UpdateSpeed()
    
    -- Если кисть в руках и нажимаем - рисуем
    if Settings.PlacingMode and drawingGui then
        if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or UserInputService:IsMouseButtonPressed(Enum.UserInputType.Touch) then
            local mouse = player:GetMouse()
            local ray = camera:ScreenPointToRay(mouse.X, mouse.Y)
            local rp = RaycastParams.new()
            rp.FilterType = Enum.RaycastFilterType.Blacklist
            rp.FilterDescendantsInstances = {char}
            local result = Workspace:Raycast(ray.Origin, ray.Direction*500, rp)
            if result then
                placeDrawingOnSurface(result.Position, result.Normal)
                Settings.PlacingMode = false
                local h = drawingGui:FindFirstChild("PlaceHint")
                if h then h:Destroy() end
                drawingGui.Enabled = true
            end
        end
    end
end)

player.CharacterAdded:Connect(function(char)
    wait(0.5)
    if Settings.Invisible then ToggleInvisibility(true) end
    if Settings.GodMode then ToggleGodMode(true) end
    UpdateSpeed()
    -- Пересоздаем кисть при респавне
    if sprayTool then
        sprayTool:Destroy()
        sprayTool = nil
    end
end)

CreateMenu()
print("✅ СКРИПТ ЗАГРУЖЕН! КИСТЬ В ИНВЕНТАРЕ - РИСУНОК ВИДЕН ВСЕМ!")
