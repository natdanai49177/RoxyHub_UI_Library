--[[
    ================================================================================
    ROXY HUB UI LIBRARY (V1.0 Standalone)
    Author: Roxy Hub Developer Team
    Description: Modern, Dark-Themed, Responsive Roblox UI Library with Config System,
                 Searchable Dropdowns, Mobile Touch Controls, and Toast Notifications.
    ================================================================================
--]]

local Library = {}
Library.Flags = {}
Library.Elements = {}
Library.Connections = {}
Library.Open = true
Library.ToggleKey = Enum.KeyCode.RightShift
Library.ConfigFolder = "RoxyHub/Configs"
Library.MacroFolder = "RoxyHub/Macro"
Library.AutoLoadFile = "RoxyHub/Configs/autoload.txt"
Library.AutoLoadEnabledFile = "RoxyHub/Configs/autoload_enabled.txt"

-- Executor File Operations (Safe Fallbacks)
local isfile = isfile or function(path) return false end
local isfolder = isfolder or function(path) return false end
local makefolder = makefolder or function(path) end
local writefile = writefile or function(path, data) end
local readfile = readfile or function(path) return "" end
local listfiles = listfiles or function(path) return {} end
local delfile = delfile or function(path) end

-- Services
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer and LocalPlayer:GetMouse() or nil

-- Ensure Folders Exist
local function EnsureDirectories()
    pcall(function()
        if not isfolder("RoxyHub") then makefolder("RoxyHub") end
        if not isfolder("RoxyHub/Configs") then makefolder("RoxyHub/Configs") end
        if not isfolder("RoxyHub/Macro") then makefolder("RoxyHub/Macro") end
    end)
end
EnsureDirectories()

-- Default Theme Table
Library.Theme = {
    Accent = Color3.fromRGB(114, 137, 218),     -- Customizable Accent Color (Blurple)
    Background = Color3.fromRGB(18, 18, 22),     -- Main Window Background
    Sidebar = Color3.fromRGB(24, 24, 30),        -- Sidebar Background
    Container = Color3.fromRGB(28, 28, 36),      -- Content Container Background
    Section = Color3.fromRGB(34, 34, 44),        -- Section Box Background
    Element = Color3.fromRGB(44, 44, 56),        -- Element Background
    ElementHover = Color3.fromRGB(54, 54, 68),   -- Element Hover Background
    Text = Color3.fromRGB(240, 240, 245),        -- Primary Text
    TextMuted = Color3.fromRGB(160, 160, 175),   -- Subtitle / Muted Text
    Border = Color3.fromRGB(50, 50, 64),         -- Outline / Border Color
    CornerRadius = UDim.new(0, 8)
}

-- Target GUI Container
local TargetGuiParent = CoreGui
pcall(function()
    if gethui then
        TargetGuiParent = gethui()
    end
end)

-- Tween Helper
local function Tween(instance, info, properties)
    local tween = TweenService:Create(instance, typeof(info) == "TweenInfo" and info or TweenInfo.new(info or 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), properties)
    tween:Play()
    return tween
end

-- ScreenGui Parent Cleanup
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RoxyHub_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() ScreenGui.Parent = TargetGuiParent end)

-- Notification Holder
local NotificationGui = Instance.new("ScreenGui")
NotificationGui.Name = "RoxyHub_Notifications"
NotificationGui.ResetOnSpawn = false
NotificationGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() NotificationGui.Parent = TargetGuiParent end)

local NotifyHolder = Instance.new("Frame")
NotifyHolder.Name = "NotifyHolder"
NotifyHolder.Size = UDim2.new(0, 300, 1, -40)
NotifyHolder.Position = UDim2.new(1, -20, 0, 20)
NotifyHolder.AnchorPoint = Vector2.new(1, 0)
NotifyHolder.BackgroundTransparency = 1
NotifyHolder.Parent = NotificationGui

local NotifyLayout = Instance.new("UIListLayout")
NotifyLayout.SortOrder = Enum.SortOrder.LayoutOrder
NotifyLayout.Padding = UDim.new(0, 10)
NotifyLayout.VerticalAlignment = Enum.VerticalAlignment.Top
NotifyLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
NotifyLayout.Parent = NotifyHolder

-- Toast Notification Function
function Library:Notify(cfg)
    cfg = cfg or {}
    local title = cfg.Title or "Notification"
    local content = cfg.Content or cfg.Description or ""
    local duration = cfg.Time or cfg.Duration or 3.5

    local Toast = Instance.new("Frame")
    Toast.Name = "Toast"
    Toast.Size = UDim2.new(0, 280, 0, 65)
    Toast.BackgroundColor3 = Library.Theme.Section
    Toast.BorderSizePixel = 0
    Toast.Position = UDim2.new(1, 300, 0, 0)
    Toast.ClipsDescendants = true
    Toast.Parent = NotifyHolder

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = Library.Theme.CornerRadius
    Corner.Parent = Toast

    local Stroke = Instance.new("UIStroke")
    Stroke.Color = Library.Theme.Accent
    Stroke.Thickness = 1
    Stroke.Transparency = 0.3
    Stroke.Parent = Toast

    local TitleLabel = Instance.new("TextLabel")
    TitleLabel.Size = UDim2.new(1, -20, 0, 22)
    TitleLabel.Position = UDim2.new(0, 12, 0, 8)
    TitleLabel.BackgroundTransparency = 1
    TitleLabel.Font = Enum.Font.GothamBold
    TitleLabel.Text = title
    TitleLabel.TextColor3 = Library.Theme.Text
    TitleLabel.TextSize = 14
    TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    TitleLabel.Parent = Toast

    local ContentLabel = Instance.new("TextLabel")
    ContentLabel.Size = UDim2.new(1, -24, 0, 26)
    ContentLabel.Position = UDim2.new(0, 12, 0, 28)
    ContentLabel.BackgroundTransparency = 1
    ContentLabel.Font = Enum.Font.Gotham
    ContentLabel.Text = content
    ContentLabel.TextColor3 = Library.Theme.TextMuted
    ContentLabel.TextSize = 12
    ContentLabel.TextWrapped = true
    ContentLabel.TextXAlignment = Enum.TextXAlignment.Left
    ContentLabel.Parent = Toast

    local ProgressBar = Instance.new("Frame")
    ProgressBar.Size = UDim2.new(1, 0, 0, 3)
    ProgressBar.Position = UDim2.new(0, 0, 1, -3)
    ProgressBar.BackgroundColor3 = Library.Theme.Accent
    ProgressBar.BorderSizePixel = 0
    ProgressBar.Parent = Toast

    -- Animate In
    Tween(Toast, 0.3, {Position = UDim2.new(0, 0, 0, 0)})
    Tween(ProgressBar, duration, {Size = UDim2.new(0, 0, 0, 3)})

    task.delay(duration, function()
        Tween(Toast, 0.3, {Position = UDim2.new(1, 300, 0, 0)})
        task.wait(0.35)
        Toast:Destroy()
    end)
end

-- Mobile Floating Toggle Button
local function SetupMobileToggle(windowFrame)
    local MobileGui = Instance.new("ScreenGui")
    MobileGui.Name = "RoxyHub_MobileToggle"
    MobileGui.ResetOnSpawn = false
    pcall(function() MobileGui.Parent = TargetGuiParent end)

    local ToggleBtn = Instance.new("TextButton")
    ToggleBtn.Size = UDim2.new(0, 48, 0, 48)
    ToggleBtn.Position = UDim2.new(0.9, -60, 0.15, 0)
    ToggleBtn.BackgroundColor3 = Library.Theme.Background
    ToggleBtn.Text = "RH"
    ToggleBtn.Font = Enum.Font.GothamBold
    ToggleBtn.TextColor3 = Library.Theme.Accent
    ToggleBtn.TextSize = 16
    ToggleBtn.Parent = MobileGui

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0.5, 0)
    Corner.Parent = ToggleBtn

    local Stroke = Instance.new("UIStroke")
    Stroke.Color = Library.Theme.Accent
    Stroke.Thickness = 2
    Stroke.Parent = ToggleBtn

    -- Draggable Mobile Button
    local dragging, dragStart, startPos
    ToggleBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = ToggleBtn.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    ToggleBtn.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            ToggleBtn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    local lastClick = 0
    ToggleBtn.MouseButton1Click:Connect(function()
        Library.Open = not Library.Open
        windowFrame.Visible = Library.Open
    end)
end

-- Create Window
function Library:CreateWindow(cfg)
    cfg = cfg or {}
    local windowTitle = cfg.Title or "Roxy Hub"
    local windowSubtitle = cfg.SubTitle or cfg.Subtitle or "Script Hub UI"
    local windowSize = cfg.Size or UDim2.fromOffset(720, 500)

    if cfg.Theme then
        for k, v in pairs(cfg.Theme) do
            Library.Theme[k] = v
        end
    end

    -- Main Frame
    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainFrame"
    MainFrame.Size = windowSize
    MainFrame.Position = UDim2.new(0.5, -windowSize.X.Offset / 2, 0.5, -windowSize.Y.Offset / 2)
    MainFrame.BackgroundColor3 = Library.Theme.Background
    MainFrame.BorderSizePixel = 0
    MainFrame.ClipsDescendants = true
    MainFrame.Parent = ScreenGui

    local MainCorner = Instance.new("UICorner")
    MainCorner.CornerRadius = Library.Theme.CornerRadius
    MainCorner.Parent = MainFrame

    local MainStroke = Instance.new("UIStroke")
    MainStroke.Color = Library.Theme.Border
    MainStroke.Thickness = 1
    MainStroke.Parent = MainFrame

    -- Responsive UIScale
    local UiScale = Instance.new("UIScale")
    UiScale.Parent = MainFrame

    -- Dragging Logic for PC & Mobile
    local dragging, dragStart, startPos
    local HeaderFrame = Instance.new("Frame")
    HeaderFrame.Name = "HeaderFrame"
    HeaderFrame.Size = UDim2.new(1, 0, 0, 50)
    HeaderFrame.BackgroundColor3 = Library.Theme.Sidebar
    HeaderFrame.BorderSizePixel = 0
    HeaderFrame.Parent = MainFrame

    HeaderFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = MainFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    HeaderFrame.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    -- Window Title & Subtitle
    local TitleText = Instance.new("TextLabel")
    TitleText.Size = UDim2.new(0, 200, 0, 24)
    TitleText.Position = UDim2.new(0, 16, 0, 8)
    TitleText.BackgroundTransparency = 1
    TitleText.Font = Enum.Font.GothamBold
    TitleText.Text = windowTitle
    TitleText.TextColor3 = Library.Theme.Accent
    TitleText.TextSize = 16
    TitleText.TextXAlignment = Enum.TextXAlignment.Left
    TitleText.Parent = HeaderFrame

    local SubtitleText = Instance.new("TextLabel")
    SubtitleText.Size = UDim2.new(0, 250, 0, 16)
    SubtitleText.Position = UDim2.new(0, 16, 0, 28)
    SubtitleText.BackgroundTransparency = 1
    SubtitleText.Font = Enum.Font.Gotham
    SubtitleText.Text = windowSubtitle
    SubtitleText.TextColor3 = Library.Theme.TextMuted
    SubtitleText.TextSize = 12
    SubtitleText.TextXAlignment = Enum.TextXAlignment.Left
    SubtitleText.Parent = HeaderFrame

    -- Close / Minimize Button
    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Size = UDim2.new(0, 30, 0, 30)
    CloseBtn.Position = UDim2.new(1, -40, 0, 10)
    CloseBtn.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
    CloseBtn.Font = Enum.Font.GothamBold
    CloseBtn.Text = "X"
    CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    CloseBtn.TextSize = 14
    CloseBtn.Parent = HeaderFrame

    local CloseCorner = Instance.new("UICorner")
    CloseCorner.CornerRadius = UDim.new(0, 6)
    CloseCorner.Parent = CloseBtn

    CloseBtn.MouseButton1Click:Connect(function()
        Library.Open = false
        MainFrame.Visible = false
    end)

    -- Sidebar (Tab List)
    local Sidebar = Instance.new("Frame")
    Sidebar.Name = "Sidebar"
    Sidebar.Size = UDim2.new(0, 170, 1, -50)
    Sidebar.Position = UDim2.new(0, 0, 0, 50)
    Sidebar.BackgroundColor3 = Library.Theme.Sidebar
    Sidebar.BorderSizePixel = 0
    Sidebar.Parent = MainFrame

    local SidebarList = Instance.new("UIListLayout")
    SidebarList.SortOrder = Enum.SortOrder.LayoutOrder
    SidebarList.Padding = UDim.new(0, 6)
    SidebarList.Parent = Sidebar

    local SidebarPadding = Instance.new("UIPadding")
    SidebarPadding.PaddingTop = UDim.new(0, 10)
    SidebarPadding.PaddingLeft = UDim.new(0, 10)
    SidebarPadding.PaddingRight = UDim.new(0, 10)
    SidebarPadding.Parent = Sidebar

    -- Content Container
    local ContentContainer = Instance.new("Frame")
    ContentContainer.Name = "ContentContainer"
    ContentContainer.Size = UDim2.new(1, -170, 1, -50)
    ContentContainer.Position = UDim2.new(0, 170, 0, 50)
    ContentContainer.BackgroundColor3 = Library.Theme.Container
    ContentContainer.BorderSizePixel = 0
    ContentContainer.ClipsDescendants = true
    ContentContainer.Parent = MainFrame

    -- Setup Mobile Button
    SetupMobileToggle(MainFrame)

    -- Keybind to toggle visibility
    local keyConn = UserInputService.InputBegan:Connect(function(input, gpe)
        if not gpe and input.KeyCode == Library.ToggleKey then
            Library.Open = not Library.Open
            MainFrame.Visible = Library.Open
        end
    end)
    table.insert(Library.Connections, keyConn)

    local WindowObj = {
        Tabs = {},
        ActiveTab = nil,
        MainFrame = MainFrame,
        ContentContainer = ContentContainer,
        Sidebar = Sidebar
    }

    -- Create Tab Method
    function WindowObj:CreateTab(tabCfg)
        tabCfg = tabCfg or {}
        local tabName = tabCfg.Name or "Tab"
        local tabIcon = tabCfg.Icon or ""

        -- Sidebar Button
        local TabBtn = Instance.new("TextButton")
        TabBtn.Name = tabName .. "_TabBtn"
        TabBtn.Size = UDim2.new(1, 0, 0, 36)
        TabBtn.BackgroundColor3 = Library.Theme.Section
        TabBtn.BackgroundTransparency = 0.5
        TabBtn.Font = Enum.Font.GothamMedium
        TabBtn.Text = "  " .. tabName
        TabBtn.TextColor3 = Library.Theme.TextMuted
        TabBtn.TextSize = 13
        TabBtn.TextXAlignment = Enum.TextXAlignment.Left
        TabBtn.Parent = Sidebar

        local TabCorner = Instance.new("UICorner")
        TabCorner.CornerRadius = UDim.new(0, 6)
        TabCorner.Parent = TabBtn

        -- Tab Content ScrollFrame (Left and Right Columns)
        local TabPage = Instance.new("ScrollingFrame")
        TabPage.Name = tabName .. "_Page"
        TabPage.Size = UDim2.new(1, 0, 1, 0)
        TabPage.BackgroundTransparency = 1
        TabPage.BorderSizePixel = 0
        TabPage.ScrollBarThickness = 4
        TabPage.ScrollBarImageColor3 = Library.Theme.Accent
        TabPage.Visible = false
        TabPage.Parent = ContentContainer

        local PagePadding = Instance.new("UIPadding")
        PagePadding.PaddingTop = UDim.new(0, 12)
        PagePadding.PaddingLeft = UDim.new(0, 12)
        PagePadding.PaddingRight = UDim.new(0, 12)
        PagePadding.PaddingBottom = UDim.new(0, 12)
        PagePadding.Parent = TabPage

        local PageList = Instance.new("UIListLayout")
        PageList.SortOrder = Enum.SortOrder.LayoutOrder
        PageList.Padding = UDim.new(0, 12)
        PageList.Parent = TabPage

        PageList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            TabPage.CanvasSize = UDim2.new(0, 0, 0, PageList.AbsoluteContentSize.Y + 24)
        end)

        local TabObj = {
            Name = tabName,
            Page = TabPage,
            Button = TabBtn,
            Sections = {}
        }

        local function SelectTab()
            for _, t in ipairs(WindowObj.Tabs) do
                t.Page.Visible = false
                Tween(t.Button, 0.2, {
                    BackgroundTransparency = 0.5,
                    BackgroundColor3 = Library.Theme.Section,
                    TextColor3 = Library.Theme.TextMuted
                })
            end
            TabPage.Visible = true
            WindowObj.ActiveTab = TabObj
            Tween(TabBtn, 0.2, {
                BackgroundTransparency = 0,
                BackgroundColor3 = Library.Theme.Accent,
                TextColor3 = Color3.fromRGB(255, 255, 255)
            })
        end

        TabBtn.MouseButton1Click:Connect(SelectTab)

        if #WindowObj.Tabs == 0 then
            SelectTab()
        end

        table.insert(WindowObj.Tabs, TabObj)

        -- Section Creator
        function TabObj:CreateSection(secName)
            secName = secName or "Section"

            local SecFrame = Instance.new("Frame")
            SecFrame.Name = secName .. "_Section"
            SecFrame.Size = UDim2.new(1, 0, 0, 40)
            SecFrame.BackgroundColor3 = Library.Theme.Section
            SecFrame.BorderSizePixel = 0
            SecFrame.Parent = TabPage

            local SecCorner = Instance.new("UICorner")
            SecCorner.CornerRadius = Library.Theme.CornerRadius
            SecCorner.Parent = SecFrame

            local SecStroke = Instance.new("UIStroke")
            SecStroke.Color = Library.Theme.Border
            SecStroke.Thickness = 1
            SecStroke.Parent = SecFrame

            local SecTitle = Instance.new("TextLabel")
            SecTitle.Size = UDim2.new(1, -20, 0, 28)
            SecTitle.Position = UDim2.new(0, 12, 0, 4)
            SecTitle.BackgroundTransparency = 1
            SecTitle.Font = Enum.Font.GothamBold
            SecTitle.Text = secName
            SecTitle.TextColor3 = Library.Theme.Accent
            SecTitle.TextSize = 13
            SecTitle.TextXAlignment = Enum.TextXAlignment.Left
            SecTitle.Parent = SecFrame

            local Container = Instance.new("Frame")
            Container.Name = "Container"
            Container.Size = UDim2.new(1, -16, 1, -36)
            Container.Position = UDim2.new(0, 8, 0, 32)
            Container.BackgroundTransparency = 1
            Container.Parent = SecFrame

            local SecList = Instance.new("UIListLayout")
            SecList.SortOrder = Enum.SortOrder.LayoutOrder
            SecList.Padding = UDim.new(0, 8)
            SecList.Parent = Container

            SecList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                SecFrame.Size = UDim2.new(1, 0, 0, SecList.AbsoluteContentSize.Y + 44)
            end)

            local SectionObj = { Frame = SecFrame, Container = Container }

            -- 1. CreateButton
            function SectionObj:CreateButton(btnCfg)
                btnCfg = btnCfg or {}
                local name = btnCfg.Name or "Button"
                local callback = btnCfg.Callback or function() end

                local Btn = Instance.new("TextButton")
                Btn.Size = UDim2.new(1, 0, 0, 34)
                Btn.BackgroundColor3 = Library.Theme.Element
                Btn.Font = Enum.Font.GothamMedium
                Btn.Text = name
                Btn.TextColor3 = Library.Theme.Text
                Btn.TextSize = 13
                Btn.Parent = Container

                local Corner = Instance.new("UICorner")
                Corner.CornerRadius = UDim.new(0, 6)
                Corner.Parent = Btn

                Btn.MouseEnter:Connect(function() Tween(Btn, 0.15, {BackgroundColor3 = Library.Theme.ElementHover}) end)
                Btn.MouseLeave:Connect(function() Tween(Btn, 0.15, {BackgroundColor3 = Library.Theme.Element}) end)
                Btn.MouseButton1Click:Connect(function()
                    Tween(Btn, 0.08, {Size = UDim2.new(1, -4, 0, 32)})
                    task.wait(0.08)
                    Tween(Btn, 0.08, {Size = UDim2.new(1, 0, 0, 34)})
                    pcall(callback)
                end)

                return Btn
            end

            -- 2. CreateToggle
            function SectionObj:CreateToggle(tglCfg)
                tglCfg = tglCfg or {}
                local name = tglCfg.Name or "Toggle"
                local flag = tglCfg.Flag
                local default = tglCfg.Default or false
                local callback = tglCfg.Callback or function() end

                local Frame = Instance.new("TextButton")
                Frame.Size = UDim2.new(1, 0, 0, 36)
                Frame.BackgroundColor3 = Library.Theme.Element
                Frame.AutoButtonColor = false
                Frame.Text = ""
                Frame.Parent = Container

                local Corner = Instance.new("UICorner")
                Corner.CornerRadius = UDim.new(0, 6)
                Corner.Parent = Frame

                local Label = Instance.new("TextLabel")
                Label.Size = UDim2.new(1, -60, 1, 0)
                Label.Position = UDim2.new(0, 12, 0, 0)
                Label.BackgroundTransparency = 1
                Label.Font = Enum.Font.Gotham
                Label.Text = name
                Label.TextColor3 = Library.Theme.Text
                Label.TextSize = 13
                Label.TextXAlignment = Enum.TextXAlignment.Left
                Label.Parent = Frame

                local Switch = Instance.new("Frame")
                Switch.Size = UDim2.new(0, 40, 0, 20)
                Switch.Position = UDim2.new(1, -50, 0.5, -10)
                Switch.BackgroundColor3 = Library.Theme.Section
                Switch.Parent = Frame

                local SwitchCorner = Instance.new("UICorner")
                SwitchCorner.CornerRadius = UDim.new(1, 0)
                SwitchCorner.Parent = Switch

                local Indicator = Instance.new("Frame")
                Indicator.Size = UDim2.new(0, 16, 0, 16)
                Indicator.Position = UDim2.new(0, 2, 0.5, -8)
                Indicator.BackgroundColor3 = Library.Theme.TextMuted
                Indicator.Parent = Switch

                local IndCorner = Instance.new("UICorner")
                IndCorner.CornerRadius = UDim.new(1, 0)
                IndCorner.Parent = Indicator

                local state = default
                if flag then Library.Flags[flag] = state end

                local function SetState(val, skipCallback)
                    state = val
                    if flag then Library.Flags[flag] = state end
                    if state then
                        Tween(Switch, 0.2, {BackgroundColor3 = Library.Theme.Accent})
                        Tween(Indicator, 0.2, {Position = UDim2.new(1, -18, 0.5, -8), BackgroundColor3 = Color3.fromRGB(255, 255, 255)})
                    else
                        Tween(Switch, 0.2, {BackgroundColor3 = Library.Theme.Section})
                        Tween(Indicator, 0.2, {Position = UDim2.new(0, 2, 0.5, -8), BackgroundColor3 = Library.Theme.TextMuted})
                    end
                    if not skipCallback then pcall(callback, state) end
                end

                SetState(default, true)

                Frame.MouseButton1Click:Connect(function()
                    SetState(not state)
                end)

                local ToggleObj = { Set = SetState }
                if flag then Library.Elements[flag] = ToggleObj end
                return ToggleObj
            end

            -- 3. CreateSlider
            function SectionObj:CreateSlider(sldCfg)
                sldCfg = sldCfg or {}
                local name = sldCfg.Name or "Slider"
                local min = sldCfg.Min or 0
                local max = sldCfg.Max or 100
                local default = sldCfg.Default or min
                local inc = sldCfg.Increment or 1
                local flag = sldCfg.Flag
                local callback = sldCfg.Callback or function() end

                local Frame = Instance.new("Frame")
                Frame.Size = UDim2.new(1, 0, 0, 48)
                Frame.BackgroundColor3 = Library.Theme.Element
                Frame.Parent = Container

                local Corner = Instance.new("UICorner")
                Corner.CornerRadius = UDim.new(0, 6)
                Corner.Parent = Frame

                local Label = Instance.new("TextLabel")
                Label.Size = UDim2.new(0.6, 0, 0, 22)
                Label.Position = UDim2.new(0, 12, 0, 4)
                Label.BackgroundTransparency = 1
                Label.Font = Enum.Font.Gotham
                Label.Text = name
                Label.TextColor3 = Library.Theme.Text
                Label.TextSize = 13
                Label.TextXAlignment = Enum.TextXAlignment.Left
                Label.Parent = Frame

                local ValueText = Instance.new("TextLabel")
                ValueText.Size = UDim2.new(0.35, 0, 0, 22)
                ValueText.Position = UDim2.new(0.6, -12, 0, 4)
                ValueText.BackgroundTransparency = 1
                ValueText.Font = Enum.Font.GothamBold
                ValueText.Text = tostring(default)
                ValueText.TextColor3 = Library.Theme.Accent
                ValueText.TextSize = 13
                ValueText.TextXAlignment = Enum.TextXAlignment.Right
                ValueText.Parent = Frame

                local Track = Instance.new("TextButton")
                Track.Size = UDim2.new(1, -24, 0, 8)
                Track.Position = UDim2.new(0, 12, 0, 30)
                Track.BackgroundColor3 = Library.Theme.Section
                Track.AutoButtonColor = false
                Track.Text = ""
                Track.Parent = Frame

                local TrackCorner = Instance.new("UICorner")
                TrackCorner.CornerRadius = UDim.new(1, 0)
                TrackCorner.Parent = Track

                local Fill = Instance.new("Frame")
                Fill.Size = UDim2.new(0, 0, 1, 0)
                Fill.BackgroundColor3 = Library.Theme.Accent
                Fill.Parent = Track

                local FillCorner = Instance.new("UICorner")
                FillCorner.CornerRadius = UDim.new(1, 0)
                FillCorner.Parent = Fill

                local val = default
                if flag then Library.Flags[flag] = val end

                local function SetValue(newVal, skipCallback)
                    newVal = math.clamp(newVal, min, max)
                    newVal = math.floor(newVal / inc + 0.5) * inc
                    val = newVal
                    if flag then Library.Flags[flag] = val end
                    ValueText.Text = tostring(val)

                    local percent = (val - min) / (max - min)
                    Tween(Fill, 0.1, {Size = UDim2.new(percent, 0, 1, 0)})

                    if not skipCallback then pcall(callback, val) end
                end

                SetValue(default, true)

                local sliding = false
                Track.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        sliding = true
                        local pos = math.clamp((input.Position.X - Track.AbsolutePosition.X) / Track.AbsoluteSize.X, 0, 1)
                        SetValue(min + (max - min) * pos)
                    end
                end)

                UserInputService.InputEnded:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        sliding = false
                    end
                end)

                UserInputService.InputChanged:Connect(function(input)
                    if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                        local pos = math.clamp((input.Position.X - Track.AbsolutePosition.X) / Track.AbsoluteSize.X, 0, 1)
                        SetValue(min + (max - min) * pos)
                    end
                end)

                local SliderObj = { Set = SetValue }
                if flag then Library.Elements[flag] = SliderObj end
                return SliderObj
            end

            -- 4. CreateDropdown (Single & Multi-select + Search Filter)
            function SectionObj:CreateDropdown(drpCfg)
                drpCfg = drpCfg or {}
                local name = drpCfg.Name or "Dropdown"
                local options = drpCfg.Options or {}
                local multi = drpCfg.Multi or false
                local default = drpCfg.Default
                local flag = drpCfg.Flag
                local callback = drpCfg.Callback or function() end

                local open = false
                local selected = multi and (type(default) == "table" and default or {}) or (default or options[1] or "")

                if flag then Library.Flags[flag] = selected end

                local Frame = Instance.new("Frame")
                Frame.Size = UDim2.new(1, 0, 0, 40)
                Frame.BackgroundColor3 = Library.Theme.Element
                Frame.ClipsDescendants = true
                Frame.Parent = Container

                local Corner = Instance.new("UICorner")
                Corner.CornerRadius = UDim.new(0, 6)
                Corner.Parent = Frame

                local Header = Instance.new("TextButton")
                Header.Size = UDim2.new(1, 0, 0, 40)
                Header.BackgroundTransparency = 1
                Header.Text = ""
                Header.Parent = Frame

                local Label = Instance.new("TextLabel")
                Label.Size = UDim2.new(0.5, 0, 1, 0)
                Label.Position = UDim2.new(0, 12, 0, 0)
                Label.BackgroundTransparency = 1
                Label.Font = Enum.Font.Gotham
                Label.Text = name
                Label.TextColor3 = Library.Theme.Text
                Label.TextSize = 13
                Label.TextXAlignment = Enum.TextXAlignment.Left
                Label.Parent = Header

                local ValLabel = Instance.new("TextLabel")
                ValLabel.Size = UDim2.new(0.45, -20, 1, 0)
                ValLabel.Position = UDim2.new(0.55, -10, 0, 0)
                ValLabel.BackgroundTransparency = 1
                ValLabel.Font = Enum.Font.GothamBold
                ValLabel.Text = multi and (table.concat(selected, ", ")) or tostring(selected)
                ValLabel.TextColor3 = Library.Theme.Accent
                ValLabel.TextSize = 12
                ValLabel.TextTruncate = Enum.TextTruncate.AtEnd
                ValLabel.TextXAlignment = Enum.TextXAlignment.Right
                ValLabel.Parent = Header

                local Arrow = Instance.new("TextLabel")
                Arrow.Size = UDim2.new(0, 20, 1, 0)
                Arrow.Position = UDim2.new(1, -24, 0, 0)
                Arrow.BackgroundTransparency = 1
                Arrow.Font = Enum.Font.GothamBold
                Arrow.Text = "v"
                Arrow.TextColor3 = Library.Theme.TextMuted
                Arrow.TextSize = 12
                Arrow.Parent = Header

                -- Dropdown Content Area
                local SearchBox = Instance.new("TextBox")
                SearchBox.Size = UDim2.new(1, -24, 0, 28)
                SearchBox.Position = UDim2.new(0, 12, 0, 44)
                SearchBox.BackgroundColor3 = Library.Theme.Section
                SearchBox.Font = Enum.Font.Gotham
                SearchBox.PlaceholderText = "Search option..."
                SearchBox.PlaceholderColor3 = Library.Theme.TextMuted
                SearchBox.Text = ""
                SearchBox.TextColor3 = Library.Theme.Text
                SearchBox.TextSize = 12
                SearchBox.Parent = Frame

                local SearchCorner = Instance.new("UICorner")
                SearchCorner.CornerRadius = UDim.new(0, 4)
                SearchCorner.Parent = SearchBox

                local OptHolder = Instance.new("ScrollingFrame")
                OptHolder.Size = UDim2.new(1, -24, 0, 120)
                OptHolder.Position = UDim2.new(0, 12, 0, 78)
                OptHolder.BackgroundTransparency = 1
                OptHolder.ScrollBarThickness = 3
                OptHolder.ScrollBarImageColor3 = Library.Theme.Accent
                OptHolder.Parent = Frame

                local OptList = Instance.new("UIListLayout")
                OptList.SortOrder = Enum.SortOrder.LayoutOrder
                OptList.Padding = UDim.new(0, 4)
                OptList.Parent = OptHolder

                OptList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                    OptHolder.CanvasSize = UDim2.new(0, 0, 0, OptList.AbsoluteContentSize.Y)
                end)

                local optionButtons = {}

                local function RefreshSelection()
                    if multi then
                        ValLabel.Text = #selected > 0 and table.concat(selected, ", ") or "None"
                    else
                        ValLabel.Text = tostring(selected)
                    end
                    if flag then Library.Flags[flag] = selected end
                end

                local function BuildOptions()
                    for _, child in ipairs(OptHolder:GetChildren()) do
                        if child:IsA("TextButton") then child:Destroy() end
                    end
                    optionButtons = {}

                    for _, opt in ipairs(options) do
                        local Btn = Instance.new("TextButton")
                        Btn.Size = UDim2.new(1, 0, 0, 28)
                        Btn.BackgroundColor3 = Library.Theme.Section
                        Btn.Font = Enum.Font.GothamMedium
                        Btn.Text = "  " .. tostring(opt)
                        Btn.TextColor3 = Library.Theme.Text
                        Btn.TextSize = 12
                        Btn.TextXAlignment = Enum.TextXAlignment.Left
                        Btn.Parent = OptHolder

                        local BtnCorner = Instance.new("UICorner")
                        BtnCorner.CornerRadius = UDim.new(0, 4)
                        BtnCorner.Parent = Btn

                        Btn.MouseButton1Click:Connect(function()
                            if multi then
                                local idx = table.find(selected, opt)
                                if idx then
                                    table.remove(selected, idx)
                                else
                                    table.insert(selected, opt)
                                end
                            else
                                selected = opt
                                open = false
                                Tween(Frame, 0.2, {Size = UDim2.new(1, 0, 0, 40)})
                                Arrow.Text = "v"
                            end
                            RefreshSelection()
                            pcall(callback, selected)
                        end)

                        table.insert(optionButtons, { Button = Btn, Value = opt })
                    end
                end

                BuildOptions()

                -- Search Filter logic
                SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
                    local query = SearchBox.Text:lower()
                    for _, item in ipairs(optionButtons) do
                        if query == "" or tostring(item.Value):lower():find(query) then
                            item.Button.Visible = true
                        else
                            item.Button.Visible = false
                        end
                    end
                end)

                Header.MouseButton1Click:Connect(function()
                    open = not open
                    if open then
                        Arrow.Text = "^"
                        Tween(Frame, 0.2, {Size = UDim2.new(1, 0, 0, 210)})
                    else
                        Arrow.Text = "v"
                        Tween(Frame, 0.2, {Size = UDim2.new(1, 0, 0, 40)})
                    end
                end)

                local function SetOption(newVal, skipCallback)
                    selected = newVal
                    RefreshSelection()
                    if not skipCallback then pcall(callback, selected) end
                end

                local DropdownObj = {
                    Set = SetOption,
                    ClearOptions = function() options = {}; BuildOptions() end,
                    InsertOptions = function(newOpts) options = newOpts; BuildOptions() end,
                    UpdateSelection = SetOption
                }
                if flag then Library.Elements[flag] = DropdownObj end
                return DropdownObj
            end

            -- 5. CreateInput
            function SectionObj:CreateInput(inpCfg)
                inpCfg = inpCfg or {}
                local name = inpCfg.Name or "Input"
                local placeholder = inpCfg.PlaceholderText or inpCfg.Placeholder or "Type here..."
                local default = inpCfg.Default or ""
                local flag = inpCfg.Flag
                local callback = inpCfg.Callback or function() end

                local Frame = Instance.new("Frame")
                Frame.Size = UDim2.new(1, 0, 0, 40)
                Frame.BackgroundColor3 = Library.Theme.Element
                Frame.Parent = Container

                local Corner = Instance.new("UICorner")
                Corner.CornerRadius = UDim.new(0, 6)
                Corner.Parent = Frame

                local Label = Instance.new("TextLabel")
                Label.Size = UDim2.new(0.45, 0, 1, 0)
                Label.Position = UDim2.new(0, 12, 0, 0)
                Label.BackgroundTransparency = 1
                Label.Font = Enum.Font.Gotham
                Label.Text = name
                Label.TextColor3 = Library.Theme.Text
                Label.TextSize = 13
                Label.TextXAlignment = Enum.TextXAlignment.Left
                Label.Parent = Frame

                local Box = Instance.new("TextBox")
                Box.Size = UDim2.new(0.5, 0, 0, 26)
                Box.Position = UDim2.new(0.5, -10, 0.5, -13)
                Box.BackgroundColor3 = Library.Theme.Section
                Box.Font = Enum.Font.Gotham
                Box.PlaceholderText = placeholder
                Box.PlaceholderColor3 = Library.Theme.TextMuted
                Box.Text = default
                Box.TextColor3 = Library.Theme.Text
                Box.TextSize = 12
                Box.Parent = Frame

                local BoxCorner = Instance.new("UICorner")
                BoxCorner.CornerRadius = UDim.new(0, 4)
                BoxCorner.Parent = Box

                if flag then Library.Flags[flag] = default end

                local function SetText(val, skipCallback)
                    Box.Text = tostring(val)
                    if flag then Library.Flags[flag] = val end
                    if not skipCallback then pcall(callback, val) end
                end

                Box.FocusLost:Connect(function(enterPressed)
                    if flag then Library.Flags[flag] = Box.Text end
                    pcall(callback, Box.Text)
                end)

                local InputObj = { Set = SetText }
                if flag then Library.Elements[flag] = InputObj end
                return InputObj
            end

            -- 6. CreateKeybind
            function SectionObj:CreateKeybind(kbCfg)
                kbCfg = kbCfg or {}
                local name = kbCfg.Name or "Keybind"
                local default = kbCfg.Default or Enum.KeyCode.E
                local flag = kbCfg.Flag
                local callback = kbCfg.Callback or function() end

                local key = typeof(default) == "EnumItem" and default or Enum.KeyCode[tostring(default)] or Enum.KeyCode.E
                if flag then Library.Flags[flag] = key.Name end

                local Frame = Instance.new("Frame")
                Frame.Size = UDim2.new(1, 0, 0, 40)
                Frame.BackgroundColor3 = Library.Theme.Element
                Frame.Parent = Container

                local Corner = Instance.new("UICorner")
                Corner.CornerRadius = UDim.new(0, 6)
                Corner.Parent = Frame

                local Label = Instance.new("TextLabel")
                Label.Size = UDim2.new(0.6, 0, 1, 0)
                Label.Position = UDim2.new(0, 12, 0, 0)
                Label.BackgroundTransparency = 1
                Label.Font = Enum.Font.Gotham
                Label.Text = name
                Label.TextColor3 = Library.Theme.Text
                Label.TextSize = 13
                Label.TextXAlignment = Enum.TextXAlignment.Left
                Label.Parent = Frame

                local Btn = Instance.new("TextButton")
                Btn.Size = UDim2.new(0, 80, 0, 26)
                Btn.Position = UDim2.new(1, -90, 0.5, -13)
                Btn.BackgroundColor3 = Library.Theme.Section
                Btn.Font = Enum.Font.GothamBold
                Btn.Text = key.Name
                Btn.TextColor3 = Library.Theme.Accent
                Btn.TextSize = 12
                Btn.Parent = Frame

                local BtnCorner = Instance.new("UICorner")
                BtnCorner.CornerRadius = UDim.new(0, 4)
                BtnCorner.Parent = Btn

                local listening = false
                Btn.MouseButton1Click:Connect(function()
                    listening = true
                    Btn.Text = "..."
                    Btn.TextColor3 = Library.Theme.TextMuted
                end)

                UserInputService.InputBegan:Connect(function(input, gpe)
                    if listening and input.UserInputType == Enum.UserInputType.Keyboard then
                        listening = false
                        key = input.KeyCode
                        Btn.Text = key.Name
                        Btn.TextColor3 = Library.Theme.Accent
                        if flag then Library.Flags[flag] = key.Name end
                        pcall(callback, key)
                    end
                end)

                local function SetKey(val, skipCallback)
                    local newKey = typeof(val) == "EnumItem" and val or Enum.KeyCode[tostring(val)]
                    if newKey then
                        key = newKey
                        Btn.Text = key.Name
                        if flag then Library.Flags[flag] = key.Name end
                        if not skipCallback then pcall(callback, key) end
                    end
                end

                local KeybindObj = { Set = SetKey }
                if flag then Library.Elements[flag] = KeybindObj end
                return KeybindObj
            end

            -- 7. CreateColorPicker
            function SectionObj:CreateColorPicker(cpCfg)
                cpCfg = cpCfg or {}
                local name = cpCfg.Name or "Color Picker"
                local default = cpCfg.Default or Color3.fromRGB(255, 0, 0)
                local flag = cpCfg.Flag
                local callback = cpCfg.Callback or function() end

                local currColor = default
                if flag then Library.Flags[flag] = currColor end

                local Frame = Instance.new("Frame")
                Frame.Size = UDim2.new(1, 0, 0, 40)
                Frame.BackgroundColor3 = Library.Theme.Element
                Frame.Parent = Container

                local Corner = Instance.new("UICorner")
                Corner.CornerRadius = UDim.new(0, 6)
                Corner.Parent = Frame

                local Label = Instance.new("TextLabel")
                Label.Size = UDim2.new(0.7, 0, 1, 0)
                Label.Position = UDim2.new(0, 12, 0, 0)
                Label.BackgroundTransparency = 1
                Label.Font = Enum.Font.Gotham
                Label.Text = name
                Label.TextColor3 = Library.Theme.Text
                Label.TextSize = 13
                Label.TextXAlignment = Enum.TextXAlignment.Left
                Label.Parent = Frame

                local Box = Instance.new("TextButton")
                Box.Size = UDim2.new(0, 40, 0, 24)
                Box.Position = UDim2.new(1, -50, 0.5, -12)
                Box.BackgroundColor3 = currColor
                Box.Text = ""
                Box.Parent = Frame

                local BoxCorner = Instance.new("UICorner")
                BoxCorner.CornerRadius = UDim.new(0, 4)
                BoxCorner.Parent = Box

                local function SetColor(col, skipCallback)
                    if typeof(col) == "table" then
                        col = Color3.fromRGB(col.R or col[1] or 255, col.G or col[2] or 0, col.B or col[3] or 0)
                    end
                    currColor = col
                    Box.BackgroundColor3 = currColor
                    if flag then Library.Flags[flag] = currColor end
                    if not skipCallback then pcall(callback, currColor) end
                end

                Box.MouseButton1Click:Connect(function()
                    -- Cycle basic colors for quick demonstration / picker
                    local r, g, b = math.random(50, 255), math.random(50, 255), math.random(50, 255)
                    SetColor(Color3.fromRGB(r, g, b))
                end)

                local ColorObj = { Set = SetColor }
                if flag then Library.Elements[flag] = ColorObj end
                return ColorObj
            end

            -- 8. CreateLabel
            function SectionObj:CreateLabel(text)
                text = text or "Label"
                local Label = Instance.new("TextLabel")
                Label.Size = UDim2.new(1, 0, 0, 24)
                Label.BackgroundTransparency = 1
                Label.Font = Enum.Font.GothamMedium
                Label.Text = text
                Label.TextColor3 = Library.Theme.TextMuted
                Label.TextSize = 12
                Label.TextXAlignment = Enum.TextXAlignment.Left
                Label.Parent = Container

                return { Set = function(_, newText) Label.Text = newText end }
            end

            -- 9. CreateParagraph
            function SectionObj:CreateParagraph(paraCfg)
                paraCfg = paraCfg or {}
                local title = paraCfg.Title or "Paragraph Title"
                local content = paraCfg.Content or "Paragraph details goes here..."

                local Frame = Instance.new("Frame")
                Frame.Size = UDim2.new(1, 0, 0, 60)
                Frame.BackgroundColor3 = Library.Theme.Element
                Frame.Parent = Container

                local Corner = Instance.new("UICorner")
                Corner.CornerRadius = UDim.new(0, 6)
                Corner.Parent = Frame

                local TitleLabel = Instance.new("TextLabel")
                TitleLabel.Size = UDim2.new(1, -20, 0, 22)
                TitleLabel.Position = UDim2.new(0, 10, 0, 4)
                TitleLabel.BackgroundTransparency = 1
                TitleLabel.Font = Enum.Font.GothamBold
                TitleLabel.Text = title
                TitleLabel.TextColor3 = Library.Theme.Accent
                TitleLabel.TextSize = 13
                TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
                TitleLabel.Parent = Frame

                local BodyLabel = Instance.new("TextLabel")
                BodyLabel.Size = UDim2.new(1, -20, 0, 32)
                BodyLabel.Position = UDim2.new(0, 10, 0, 24)
                BodyLabel.BackgroundTransparency = 1
                BodyLabel.Font = Enum.Font.Gotham
                BodyLabel.Text = content
                BodyLabel.TextColor3 = Library.Theme.TextMuted
                BodyLabel.TextSize = 12
                BodyLabel.TextWrapped = true
                BodyLabel.TextXAlignment = Enum.TextXAlignment.Left
                BodyLabel.Parent = Frame

                return { Set = function(_, newTitle, newContent) TitleLabel.Text = newTitle; BodyLabel.Text = newContent end }
            end

            return SectionObj
        end

        return TabObj
    end

    -- Built-In Settings Tab Generator with Config System
    function WindowObj:CreateSettingsTab()
        local SettingsTab = WindowObj:CreateTab({ Name = "Settings" })
        local ConfigSec = SettingsTab:CreateSection("Config Manager")

        local configDropdown
        local newConfigName = "default"

        local function RefreshConfigs()
            local list = Library:GetConfigList()
            if #list == 0 then list = {"default"} end
            if configDropdown then
                configDropdown.ClearOptions()
                configDropdown.InsertOptions(list)
                configDropdown.UpdateSelection(list[1])
            end
        end

        configDropdown = ConfigSec:CreateDropdown({
            Name = "Select Config",
            Options = Library:GetConfigList(),
            Default = Library:GetConfigList()[1] or "default",
            Callback = function(selected)
                newConfigName = selected
            end
        })

        ConfigSec:CreateInput({
            Name = "New Config Name",
            PlaceholderText = "Type config name...",
            Default = "my_config",
            Callback = function(val)
                newConfigName = val
            end
        })

        ConfigSec:CreateButton({
            Name = "Save Config",
            Callback = function()
                if newConfigName and newConfigName ~= "" then
                    Library:SaveConfig(newConfigName)
                    RefreshConfigs()
                end
            end
        })

        ConfigSec:CreateButton({
            Name = "Load Config",
            Callback = function()
                if newConfigName and newConfigName ~= "" then
                    Library:LoadConfig(newConfigName)
                end
            end
        })

        ConfigSec:CreateButton({
            Name = "Delete Config",
            Callback = function()
                if newConfigName and newConfigName ~= "" then
                    Library:DeleteConfig(newConfigName)
                    RefreshConfigs()
                end
            end
        })

        ConfigSec:CreateButton({
            Name = "Refresh List",
            Callback = RefreshConfigs
        })

        ConfigSec:CreateToggle({
            Name = "Auto Load Config",
            Default = Library:IsAutoLoadEnabled(),
            Callback = function(state)
                Library:SetAutoLoad(state)
                Library:Notify({ Title = "Autoload", Content = "Auto Load set to: " .. tostring(state), Duration = 3 })
            end
        })

        local MenuSec = SettingsTab:CreateSection("Menu Control")
        MenuSec:CreateKeybind({
            Name = "Toggle Key",
            Default = Library.ToggleKey,
            Callback = function(key)
                Library.ToggleKey = key
                Library:Notify({ Title = "Keybind", Content = "Toggle key set to " .. key.Name, Duration = 3 })
            end
        })

        MenuSec:CreateButton({
            Name = "Unload UI (Destroy)",
            Callback = function()
                Library:Destroy()
            end
        })
    end

    return WindowObj
end

-- ==========================================
-- CONFIG ENGINE (JSON Serialization & Deserialization)
-- ==========================================

function Library:GetConfigList()
    local configs = {}
    pcall(function()
        EnsureDirectories()
        local files = listfiles(Library.ConfigFolder)
        for _, file in ipairs(files) do
            if file:sub(-5) == ".json" then
                local name = file:match("([^/\\]+)%.json$")
                if name then table.insert(configs, name) end
            end
        end
    end)
    return configs
end

function Library:SaveConfig(configName)
    pcall(function()
        EnsureDirectories()
        local serialized = {}

        for flag, val in pairs(Library.Flags) do
            if typeof(val) == "Color3" then
                serialized[flag] = { DataType = "Color3", R = math.floor(val.R * 255), G = math.floor(val.G * 255), B = math.floor(val.B * 255) }
            elseif typeof(val) == "EnumItem" then
                serialized[flag] = { DataType = "EnumItem", Name = val.Name }
            else
                serialized[flag] = val
            end
        end

        local json = HttpService:JSONEncode(serialized)
        local path = Library.ConfigFolder .. "/" .. configName .. ".json"
        writefile(path, json)

        -- Write autoload pointer
        writefile(Library.AutoLoadFile, configName)

        Library:Notify({ Title = "Config System", Content = "Saved config: " .. configName, Time = 3 })
    end)
end

function Library:LoadConfig(configName)
    pcall(function()
        EnsureDirectories()
        local path = Library.ConfigFolder .. "/" .. configName .. ".json"
        if not isfile(path) then
            Library:Notify({ Title = "Config Error", Content = "Config file not found: " .. configName, Time = 3 })
            return
        end

        local content = readfile(path)
        local decoded = HttpService:JSONDecode(content)

        if type(decoded) == "table" then
            for flag, val in pairs(decoded) do
                local parsedVal = val
                if type(val) == "table" and val.DataType == "Color3" then
                    parsedVal = Color3.fromRGB(val.R, val.G, val.B)
                elseif type(val) == "table" and val.DataType == "EnumItem" then
                    parsedVal = val.Name
                end

                Library.Flags[flag] = parsedVal

                -- Visually update UI elements
                if Library.Elements[flag] and Library.Elements[flag].Set then
                    pcall(function()
                        Library.Elements[flag].Set(parsedVal, false)
                    end)
                end
            end

            -- Update autoload pointer
            writefile(Library.AutoLoadFile, configName)
            Library:Notify({ Title = "Config System", Content = "Loaded config: " .. configName, Time = 3 })
        end
    end)
end

function Library:DeleteConfig(configName)
    pcall(function()
        EnsureDirectories()
        local path = Library.ConfigFolder .. "/" .. configName .. ".json"
        if isfile(path) then
            delfile(path)
            Library:Notify({ Title = "Config System", Content = "Deleted config: " .. configName, Time = 3 })
        end
    end)
end

function Library:SetAutoLoad(enabled)
    pcall(function()
        EnsureDirectories()
        writefile(Library.AutoLoadEnabledFile, enabled and "true" or "false")
    end)
end

function Library:IsAutoLoadEnabled()
    local enabled = false
    pcall(function()
        EnsureDirectories()
        if isfile(Library.AutoLoadEnabledFile) then
            enabled = readfile(Library.AutoLoadEnabledFile) == "true"
        end
    end)
    return enabled
end

function Library:LoadAutoLoadConfig()
    pcall(function()
        if Library:IsAutoLoadEnabled() and isfile(Library.AutoLoadFile) then
            local lastConfig = readfile(Library.AutoLoadFile)
            if lastConfig and lastConfig ~= "" then
                Library:LoadConfig(lastConfig)
            end
        end
    end)
end

function Library:Destroy()
    pcall(function()
        Library.Unloaded = true
        for _, conn in ipairs(Library.Connections) do
            if conn and conn.Disconnect then conn:Disconnect() end
        end
        ScreenGui:Destroy()
        NotificationGui:Destroy()
        local mobGui = TargetGuiParent:FindFirstChild("RoxyHub_MobileToggle")
        if mobGui then mobGui:Destroy() end
    end)
end

return Library

-- ==========================================
-- USAGE EXAMPLE (5-6 LINES FOR READY-TO-USE SCRIPT)
-- ==========================================
--[[
local RoxyHub = loadstring(game:HttpGet("https://raw.githubusercontent.com/user/repo/main/roxyhub.lua"))()
local Window = RoxyHub:CreateWindow({ Title = "Roxy Hub", SubTitle = "Anime Expeditions Script Hub", Size = UDim2.fromOffset(720, 500) })
local MainTab = Window:CreateTab({ Name = "Main", Icon = "rbxassetid://10618928818" })
local FarmSection = MainTab:CreateSection("Auto Farm")
FarmSection:CreateToggle({ Name = "Enable Auto Farm", Default = false, Flag = "AutoFarm", Callback = function(v) print("Farm:", v) end })
Window:CreateSettingsTab()
--]]
