local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local player = game.Players.LocalPlayer

-- Удаляем старое окно, если скрипт запускается повторно
if CoreGui:FindFirstChild("TeleportUI_Pro") then
    CoreGui.TeleportUI_Pro:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TeleportUI_Pro"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = CoreGui

-- ===== СТИЛИ И НАСТРОЙКИ =====
local Colors = {
    Background = Color3.fromRGB(25, 25, 30),
    Header = Color3.fromRGB(20, 20, 25),
    Button = Color3.fromRGB(45, 45, 55),
    ButtonHover = Color3.fromRGB(85, 110, 255),
    Text = Color3.fromRGB(240, 240, 240),
    Watermark = Color3.fromRGB(120, 120, 130)
}
local AnimInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
local FastAnim = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

-- ===== КНОПКА ОТКРЫТИЯ/ЗАКРЫТИЯ =====
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0, 100, 0, 40)
ToggleBtn.Position = UDim2.new(0, 20, 0, 20)
ToggleBtn.BackgroundColor3 = Colors.Header
ToggleBtn.TextColor3 = Colors.Text
ToggleBtn.Text = "Закрыть"
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 14
ToggleBtn.AutoButtonColor = false
ToggleBtn.Parent = ScreenGui

local ToggleCorner = Instance.new("UICorner")
ToggleCorner.CornerRadius = UDim.new(0, 8)
ToggleCorner.Parent = ToggleBtn

local ToggleStroke = Instance.new("UIStroke")
ToggleStroke.Color = Colors.ButtonHover
ToggleStroke.Thickness = 1.5
ToggleStroke.Parent = ToggleBtn

-- ===== ГЛАВНОЕ ОКНО =====
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 320, 0, 450)
-- Позиции для анимации выезда
local PosOpen = UDim2.new(0.5, -160, 0.5, -225)
local PosClosed = UDim2.new(0.5, -160, 1.2, 0)
MainFrame.Position = PosOpen
MainFrame.BackgroundColor3 = Colors.Background
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

-- Тень/Обводка главного окна
local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(50, 50, 60)
MainStroke.Thickness = 1
MainStroke.Parent = MainFrame

-- Заголовок
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 50)
Title.BackgroundColor3 = Colors.Header
Title.TextColor3 = Colors.Text
Title.Text = " Телепорт по этапам"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 18
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = MainFrame

local TitlePadding = Instance.new("UIPadding")
TitlePadding.PaddingLeft = UDim.new(0, 20)
TitlePadding.Parent = Title

-- Вотермарк (by as_ek1234)
local Watermark = Instance.new("TextLabel")
Watermark.Size = UDim2.new(1, 0, 0, 30)
Watermark.Position = UDim2.new(0, 0, 1, -30)
Watermark.BackgroundTransparency = 1
Watermark.TextColor3 = Colors.Watermark
Watermark.Text = "by as_ek1234"
Watermark.Font = Enum.Font.GothamMedium
Watermark.TextSize = 12
Watermark.Parent = MainFrame

-- Область прокрутки
local ScrollFrame = Instance.new("ScrollingFrame")
ScrollFrame.Size = UDim2.new(1, -20, 1, -95) -- Оставляем место для вотермарка и заголовка
ScrollFrame.Position = UDim2.new(0, 10, 0, 60)
ScrollFrame.BackgroundTransparency = 1
ScrollFrame.ScrollBarThickness = 4
ScrollFrame.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 110)
ScrollFrame.Parent = MainFrame

local GridLayout = Instance.new("UIGridLayout")
GridLayout.CellSize = UDim2.new(0, 140, 0, 40)
GridLayout.CellPadding = UDim2.new(0, 10, 0, 10)
GridLayout.SortOrder = Enum.SortOrder.LayoutOrder
GridLayout.Parent = ScrollFrame

-- ===== ЛОГИКА ТЕЛЕПОРТА =====
local function teleportToStage(stage)
    local char = player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    
    local checkpointsFolder = workspace:FindFirstChild("Checkpoints") 
                           or workspace:FindFirstChild("Stages") 
                           or workspace:FindFirstChild("SpawnPoints")
    
    if checkpointsFolder then
        local stagePart = checkpointsFolder:FindFirstChild(tostring(stage))
        if stagePart then
            char.HumanoidRootPart.CFrame = stagePart.CFrame + Vector3.new(0, 3, 0)
        else
            warn("Этап " .. stage .. " не найден!")
        end
    end
end

-- ===== ГЕНЕРАЦИЯ КНОПОК И ИХ АНИМАЦИИ =====
for i = 1, 14 do
    local btn = Instance.new("TextButton")
    btn.Text = "Этап " .. i
    btn.LayoutOrder = i
    btn.BackgroundColor3 = Colors.Button
    btn.TextColor3 = Colors.Text
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 14
    btn.AutoButtonColor = false -- Отключаем стандартную серую реакцию на клик
    btn.Parent = ScrollFrame
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = btn

    -- Анимация наведения мыши
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, FastAnim, {BackgroundColor3 = Colors.ButtonHover}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, FastAnim, {BackgroundColor3 = Colors.Button}):Play()
    end)

    -- Анимация клика и телепорт
    btn.MouseButton1Down:Connect(function()
        TweenService:Create(btn, FastAnim, {Size = UDim2.new(0, 135, 0, 38)}):Play()
    end)
    btn.MouseButton1Up:Connect(function()
        TweenService:Create(btn, FastAnim, {Size = UDim2.new(0, 140, 0, 40)}):Play()
        teleportToStage(i)
    end)
end

ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, math.ceil(14 / 2) * 50 + 10)

-- ===== АНИМАЦИЯ ОТКРЫТИЯ/ЗАКРЫТИЯ ОКНА =====
local isOpen = true
ToggleBtn.MouseButton1Click:Connect(function()
    isOpen = not isOpen
    
    if isOpen then
        ToggleBtn.Text = "Закрыть"
        TweenService:Create(ToggleBtn, FastAnim, {BackgroundColor3 = Colors.Header}):Play()
        TweenService:Create(ToggleStroke, FastAnim, {Color = Colors.ButtonHover}):Play()
        
        -- Плавно выезжает в центр
        TweenService:Create(MainFrame, AnimInfo, {Position = PosOpen}):Play()
    else
        ToggleBtn.Text = "Меню"
        TweenService:Create(ToggleBtn, FastAnim, {BackgroundColor3 = Colors.ButtonHover}):Play()
        TweenService:Create(ToggleStroke, FastAnim, {Color = Colors.Header}):Play()
        
        -- Плавно уезжает вниз за экран
        TweenService:Create(MainFrame, AnimInfo, {Position = PosClosed}):Play()
    end
end)
