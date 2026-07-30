--[[
================================================================================
ROXY HUB UI LIBRARY (V1.1 Standalone) — FULL USAGE REFERENCE FOR CODE GENERATORS
Author: Roxy Hub Developer Team
================================================================================

READ THIS ENTIRE COMMENT BLOCK BEFORE WRITING ANY CODE AGAINST THIS LIBRARY.
It documents every public function, every field name, and every gotcha.
Two calling styles are supported and can be freely mixed:

  (A) NATIVE STYLE   — CreateWindow / CreateTab / CreateSection / CreateToggle...
  (B) FLUENT STYLE   — CreateWindow / AddTab / AddToggle... (same call pattern
                        as the popular "Fluent" UI library, so code written for
                        Fluent mostly works here unchanged except the loadstring
                        URL and the SaveManager/InterfaceManager lines below).

--------------------------------------------------------------------------------
1) LOADING THE LIBRARY
--------------------------------------------------------------------------------
    local RoxyHub = loadstring(game:HttpGet("PUT_YOUR_RAW_URL_HERE"))()

Do NOT try to loadstring three separate files (Fluent/SaveManager/InterfaceManager
style) — RoxyHub is a single file. If ported code expects separate managers, get
them off the same table instead (see section 7):
    local SaveManager      = RoxyHub.SaveManager
    local InterfaceManager = RoxyHub.InterfaceManager

--------------------------------------------------------------------------------
2) CREATING THE WINDOW
--------------------------------------------------------------------------------
    local Window = RoxyHub:CreateWindow({
        Title    = "Roxy Hub",         -- string, shown in the header
        SubTitle = "Game Name",        -- string, optional, shown under Title
        Size     = UDim2.fromOffset(720, 500), -- optional, default provided
        Theme    = { ... }              -- optional, overrides default color table
    })

Window is a table. It is also the thing you call :CreateTab / :AddTab on.
Autoload of the last-saved config happens AUTOMATICALLY and asynchronously right
after this call returns — you do not need to call anything extra for it to work,
but if you are using the SaveManager style (section 7) call
`SaveManager:LoadAutoloadConfig()` yourself at the very end of your script, same
as you would with Fluent — it is idempotent and safe to call either way.

--------------------------------------------------------------------------------
3) TABS
--------------------------------------------------------------------------------
  Native:
    local MainTab = Window:CreateTab({ Name = "Main", Icon = "rbxassetid://..." })
  Fluent-style (identical behavior, `Title` also accepted instead of `Name`):
    local MainTab = Window:AddTab({ Title = "Main", Icon = "" })

  Selecting a tab programmatically (Fluent-style):
    Window:SelectTab(1)          -- by creation order (1-based)
    Window:SelectTab("Main")     -- or by its Name/Title

--------------------------------------------------------------------------------
4) SECTIONS (native style grouping — optional under Fluent style)
--------------------------------------------------------------------------------
    local Sec = MainTab:CreateSection("Auto Farm")   -- draws a titled box
  Every native Create* element below is called ON A SECTION, e.g. Sec:CreateToggle(...).

  Under Fluent style you skip this and call Add* DIRECTLY on the tab
  (e.g. MainTab:AddToggle(...)) — it auto-creates an invisible section for you.

--------------------------------------------------------------------------------
5) ELEMENTS — both calling styles, side by side
--------------------------------------------------------------------------------
  Every element that stores a value takes a `Flag` (native) or a positional
  `name` (Fluent) — THIS IS THE SAME THING: a unique string key used to:
    - read/write it via Library.Options[flag] / Library:GetFlag(flag)
    - save/load it automatically with the Config system (section 6)
  Pick ONE unique string per element and reuse it consistently.

  BUTTON
    Sec:CreateButton({ Name = "Farm Now", Callback = function() end })
    MainTab:AddButton({ Title = "Farm Now", Callback = function() end })

  TOGGLE
    Sec:CreateToggle({ Name="Auto Farm", Flag="AutoFarm", Default=false,
                        Callback=function(value) end })
    MainTab:AddToggle("AutoFarm", { Title="Auto Farm", Default=false,
                        Callback=function(value) end })

  SLIDER
    Sec:CreateSlider({ Name="Speed", Flag="Speed", Min=0, Max=100, Default=50,
                        Increment=1, Callback=function(value) end })
    MainTab:AddSlider("Speed", { Title="Speed", Min=0, Max=100, Default=50,
                        Rounding=0, Callback=function(value) end })
                        -- Rounding=N (Fluent-style decimal places) is converted
                        -- to Increment automatically; you can pass Increment directly too.

  DROPDOWN (single or multi-select)
    Sec:CreateDropdown({ Name="Map", Flag="Map", Options={"A","B","C"},
                          Multi=false, Default="A", Callback=function(value) end })
    MainTab:AddDropdown("Map", { Title="Map", Values={"A","B","C"},
                          Multi=false, Default=1, Callback=function(value) end })
                          -- Fluent-style `Values` = our `Options`.
                          -- Fluent-style numeric `Default` (an index) is
                          -- automatically translated to the actual option value.
                          -- When Multi=true, Default should be a table of
                          -- { ["A"]=true, ["B"]=true } OR a plain array {"A","B"}.

  INPUT (textbox)
    Sec:CreateInput({ Name="Player Name", Flag="PlayerName", Default="",
                       PlaceholderText="Type here...", Callback=function(value) end })
    MainTab:AddInput("PlayerName", { Title="Player Name", Default="",
                       Placeholder="Type here...", Callback=function(value) end })
                       -- Fluent-style `Placeholder` = our `PlaceholderText`.
                       -- NOTE: `Numeric` and `Finished` (Fluent options) are not
                       -- implemented — the input always accepts any text and
                       -- always fires on every keystroke change / focus lost.

  KEYBIND
    Sec:CreateKeybind({ Name="Toggle Menu", Flag="ToggleKey",
                         Default=Enum.KeyCode.RightShift, Callback=function(key) end })
    MainTab:AddKeybind("ToggleKey", { Title="Toggle Menu",
                         Default="RightShift", -- string OR Enum.KeyCode both work
                         Callback=function(key) end })
                         -- NOTE: `Mode` ("Always"/"Toggle"/"Hold", a Fluent option)
                         -- is not implemented. This only supports a simple
                         -- "press key -> Callback(key) fires once" behavior.
                         -- Mouse buttons ("MB1"/"MB2") are NOT supported, keyboard only.

  COLORPICKER
    Sec:CreateColorPicker({ Name="Highlight Color", Flag="HighlightColor",
                             Default=Color3.fromRGB(255,0,0), Callback=function(color) end })
    MainTab:AddColorpicker("HighlightColor", { Title="Highlight Color",
                             Default=Color3.fromRGB(255,0,0), Callback=function(color) end })
                             -- Opens a small panel with R/G/B sliders + a Hex box.
                             -- NOTE: `Transparency` (a Fluent option) is not implemented.

  LABEL / PARAGRAPH (no Flag, display-only, no Callback)
    Sec:CreateLabel("Just some text")
    Sec:CreateParagraph({ Title="Heads up", Content="Multi-line info text" })
    MainTab:AddParagraph({ Title="Heads up", Content="Multi-line info text" })

--------------------------------------------------------------------------------
6) THE RETURNED ELEMENT OBJECT — same for every element above
--------------------------------------------------------------------------------
  Every Create*/Add* call (except Label/Paragraph) returns an object with:

    obj.Value                 -- current value (read-only convenience field)
    obj:SetValue(newValue)     -- change it programmatically, fires Callback + OnChanged
    obj:Set(newValue, skip)    -- same as SetValue but `skip=true` suppresses callbacks
                                  (used internally for restoring saved configs quietly)
    obj:OnChanged(function(value) ... end)  -- register an EXTRA listener, can call
                                                multiple times, does not replace the
                                                Callback passed at creation

    -- ColorPicker only, matches Fluent's naming:
    obj:SetValueRGB(Color3.fromRGB(r,g,b))  -- identical to obj:SetValue(...)

  Example:
    local Toggle = MainTab:AddToggle("AutoFarm", { Default=false })
    Toggle:OnChanged(function(v) print("changed to", v) end)
    Toggle:SetValue(true)              -- flips it on and fires both callbacks
    print(RoxyHub.Options.AutoFarm.Value) -- true

--------------------------------------------------------------------------------
7) READING / WRITING SETTINGS FROM ANYWHERE (order-independent — IMPORTANT)
--------------------------------------------------------------------------------
    RoxyHub.Options.SomeFlag             -- the raw element object (may be nil
                                             if that element hasn't been created yet!)
    RoxyHub:GetFlag("SomeFlag")          -- ALWAYS safe: returns the current value,
                                             or nil if it has never been set
    RoxyHub:SetFlag("SomeFlag", value)   -- ALWAYS safe: sets the value now. If the
                                             matching element already exists, it updates
                                             visually + fires callbacks. If the element
                                             doesn't exist YET (e.g. you're setting this
                                             before creating the UI, or another script
                                             creates it later), the value is queued and
                                             applied automatically the moment the
                                             element with that same Flag/name IS created.
    RoxyHub:GetAllFlags()                -- returns a plain table snapshot of every
                                             flag -> value currently registered
                                             (handy for debugging "why isn't my
                                             setting saving/loading" issues)

  PREFER Library:GetFlag / Library:SetFlag over touching Options.X directly when
  you are not 100% sure the element has already been created — it removes an
  entire class of "works sometimes, not others" bugs caused by creation order.

--------------------------------------------------------------------------------
8) CONFIG SYSTEM (Save / Load / Autoload)
--------------------------------------------------------------------------------
  Every element with a Flag/name is AUTOMATICALLY included in configs — you do
  not need to register anything manually.

  Quick built-in Settings tab (easiest, does everything for you):
    Window:CreateSettingsTab()
        -- Adds a "Settings" tab with: config dropdown, new-config-name input,
        -- Save/Load/Delete/Refresh buttons, an "Auto Load Config" toggle, a
        -- keybind to change the menu toggle key, and an "Unload UI" button.

  Fluent-style manual building (if you want the config UI inside a tab you
  already made yourself, e.g. an existing "Settings" tab):
    local SaveManager = RoxyHub.SaveManager    -- see section 9, this is RoxyHub itself
    SaveManager:SetFolder("MyHub/game-name")   -- optional, defaults to "RoxyHub"
    SaveManager:BuildConfigSection(Tabs.Settings)
    SaveManager:LoadAutoloadConfig()           -- optional: CreateWindow already
                                                   autoloads once automatically,
                                                   but calling this again is harmless

  Manual/scripted control (no UI needed):
    RoxyHub:SaveConfig("my_config")
    RoxyHub:LoadConfig("my_config")
    RoxyHub:DeleteConfig("my_config")
    RoxyHub:GetConfigList()          -- array of config names on disk
    RoxyHub:SetAutoLoad(true)        -- marks current config for autoload next time
    RoxyHub:IsAutoLoadEnabled()      -- bool

--------------------------------------------------------------------------------
9) SAVEMANAGER / INTERFACEMANAGER COMPATIBILITY SHIM
--------------------------------------------------------------------------------
  If you have code written against Fluent's separate SaveManager/InterfaceManager
  addons, get equivalent objects straight off RoxyHub instead of loadstring-ing
  two more files:
    local SaveManager      = RoxyHub.SaveManager       -- == RoxyHub itself
    local InterfaceManager = RoxyHub.InterfaceManager  -- == RoxyHub itself
  Supported no-op-safe calls (won't error, some are genuinely no-ops):
    SaveManager:SetLibrary(RoxyHub)      -- no-op, safe to call
    SaveManager:IgnoreThemeSettings()    -- no-op, safe to call
    SaveManager:SetIgnoreIndexes({...})  -- stored but currently unused
    SaveManager:SetFolder(path)          -- REAL: changes where configs/macros save
    SaveManager:BuildConfigSection(Tab)  -- REAL: builds the config UI into Tab
    SaveManager:LoadAutoloadConfig()     -- REAL: loads the marked autoload config
    InterfaceManager:BuildInterfaceSection(Tab) -- adds a placeholder "Interface"
                                                    section (no real theme switcher yet)

--------------------------------------------------------------------------------
10) NOTIFICATIONS
--------------------------------------------------------------------------------
    RoxyHub:Notify({ Title="Roxy Hub", Content="Script loaded.", Duration=5 })
    -- Duration is seconds; omit/nil to require manual dismissal if supported.

--------------------------------------------------------------------------------
11) UNLOADING
--------------------------------------------------------------------------------
    RoxyHub:Destroy()   -- disconnects everything and removes all UI instances

--------------------------------------------------------------------------------
12) COMMON MISTAKES TO AVOID
--------------------------------------------------------------------------------
  - Do NOT give two different elements the same Flag/name — the second one will
    silently overwrite the first in Library.Options / Library.Flags.
  - Do NOT expect Keybind Mode, ColorPicker Transparency, or Input
    Numeric/Finished to do anything — they are accepted (won't error) but ignored.
  - Do NOT call CreateToggle/AddToggle etc. with NO Flag/name if you want its
    value saved/loaded by the Config system — Flag-less elements work fine for
    display but are invisible to Save/Load/Autoload.
  - Sections/Tabs must be created BEFORE you add elements to them (standard
    Lua execution order — nothing special here, just don't reference a
    tab/section variable before its Create*/Add* call has run).
================================================================================
--]]


local Library = {}
Library.Flags = {}
Library.Elements = {}
Library.Options = Library.Elements -- alias so `Options.MyFlag:SetValue(x)` works (matches Fluent-style API)
Library.PendingConfig = {} -- Holds loaded flag values for elements not yet created (order-independent config)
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

-- Tracks the currently open Dropdown so only one can be open at a time,
-- and so clicking outside of it can close it automatically.
Library.OpenDropdownClose = nil
Library.OpenDropdownFrame = nil

UserInputService.InputBegan:Connect(function(input)
    if not Library.OpenDropdownClose then return end
    if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
    local frame = Library.OpenDropdownFrame
    if not frame or not frame.Parent then
        Library.OpenDropdownClose = nil
        Library.OpenDropdownFrame = nil
        return
    end
    local pos = input.Position
    local abs, size = frame.AbsolutePosition, frame.AbsoluteSize
    if pos.X < abs.X or pos.X > abs.X + size.X or pos.Y < abs.Y or pos.Y > abs.Y + size.Y then
        local close = Library.OpenDropdownClose
        Library.OpenDropdownClose = nil
        Library.OpenDropdownFrame = nil
        close()
    end
end)

-- Ensure Folders Exist (supports nested paths like "FluentScriptHub/specific-game/Configs")
local function EnsureFolderPath(path)
    local built = ""
    for segment in path:gmatch("[^/]+") do
        built = (built == "") and segment or (built .. "/" .. segment)
        if not isfolder(built) then makefolder(built) end
    end
end

local function EnsureDirectories()
    pcall(function()
        EnsureFolderPath(Library.ConfigFolder)
        EnsureFolderPath(Library.MacroFolder)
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

    -- Responsive UIScale: shrink the window on small screens (mobile / small viewports)
    local UiScale = Instance.new("UIScale")
    UiScale.Parent = MainFrame

    local Camera = workspace.CurrentCamera
    local function UpdateScale()
        local viewport = Camera and Camera.ViewportSize
        if not viewport then return end
        local margin = 40
        local scaleX = math.min(1, (viewport.X - margin) / windowSize.X.Offset)
        local scaleY = math.min(1, (viewport.Y - margin) / windowSize.Y.Offset)
        UiScale.Scale = math.clamp(math.min(scaleX, scaleY), 0.5, 1)
    end
    UpdateScale()
    if Camera then
        table.insert(Library.Connections, Camera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateScale))
    end
    workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
        Camera = workspace.CurrentCamera
        UpdateScale()
    end)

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
            local newX = startPos.X.Offset + delta.X
            local newY = startPos.Y.Offset + delta.Y

            -- Clamp so the window can't be dragged fully off-screen.
            -- MainFrame.Position uses Scale = 0.5 on both axes (a manual centering trick),
            -- so AbsolutePosition = 0.5 * viewportSize + offset. We clamp the offset so the
            -- resulting AbsolutePosition always keeps at least ~40px of the window visible.
            local viewport = Camera and Camera.ViewportSize
            if viewport then
                local absSize = MainFrame.AbsoluteSize
                local minOffsetX = (-absSize.X + 40) - 0.5 * viewport.X
                local maxOffsetX = (viewport.X - 40) - 0.5 * viewport.X
                local minOffsetY = 0 - 0.5 * viewport.Y
                local maxOffsetY = (viewport.Y - 30) - 0.5 * viewport.Y
                newX = math.clamp(newX, minOffsetX, maxOffsetX)
                newY = math.clamp(newY, minOffsetY, maxOffsetY)
            end

            MainFrame.Position = UDim2.new(startPos.X.Scale, newX, startPos.Y.Scale, newY)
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

    -- Auto Load Config on Startup (deferred so tabs/sections/flags exist first)
    task.defer(function()
        pcall(function()
            Library:LoadAutoLoadConfig()
        end)
    end)

    -- Create Tab Method
    function WindowObj:CreateTab(tabCfg)
        tabCfg = tabCfg or {}
        local tabName = tabCfg.Name or tabCfg.Title or "Tab"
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
            local isFlat = secName == "" -- used internally by the Fluent-style Add* sugar methods

            local SecFrame = Instance.new("Frame")
            SecFrame.Name = (isFlat and "Default" or secName) .. "_Section"
            SecFrame.Size = UDim2.new(1, 0, 0, 40)
            SecFrame.BackgroundColor3 = isFlat and Color3.new(0, 0, 0) or Library.Theme.Section
            SecFrame.BackgroundTransparency = isFlat and 1 or 0
            SecFrame.BorderSizePixel = 0
            SecFrame.Parent = TabPage

            local SecCorner = Instance.new("UICorner")
            SecCorner.CornerRadius = Library.Theme.CornerRadius
            SecCorner.Parent = SecFrame

            if not isFlat then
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
            end

            local Container = Instance.new("Frame")
            Container.Name = "Container"
            Container.Size = isFlat and UDim2.new(1, 0, 1, 0) or UDim2.new(1, -16, 1, -36)
            Container.Position = isFlat and UDim2.new(0, 0, 0, 0) or UDim2.new(0, 8, 0, 32)
            Container.BackgroundTransparency = 1
            Container.Parent = SecFrame

            local SecList = Instance.new("UIListLayout")
            SecList.SortOrder = Enum.SortOrder.LayoutOrder
            SecList.Padding = UDim.new(0, 8)
            SecList.Parent = Container

            SecList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                SecFrame.Size = UDim2.new(1, 0, 0, SecList.AbsoluteContentSize.Y + (isFlat and 0 or 44))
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

                local ChangeListeners = {}
                local ToggleObj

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
                    if ToggleObj then ToggleObj.Value = state end
                    if not skipCallback then
                        pcall(callback, state)
                        for _, fn in ipairs(ChangeListeners) do pcall(fn, state) end
                    end
                end

                SetState(default, true)

                -- If a config was already loaded before this Toggle existed, apply it now
                if flag and Library.PendingConfig[flag] ~= nil then
                    SetState(Library.PendingConfig[flag], true)
                end

                Frame.MouseButton1Click:Connect(function()
                    SetState(not state)
                end)

                ToggleObj = { Set = SetState, SetValue = SetState, Value = state }
                function ToggleObj:OnChanged(fn)
                    table.insert(ChangeListeners, fn)
                    return ToggleObj
                end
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

                local ChangeListeners = {}
                local SliderObj

                local function SetValue(newVal, skipCallback)
                    newVal = math.clamp(newVal, min, max)
                    newVal = math.floor(newVal / inc + 0.5) * inc
                    val = newVal
                    if flag then Library.Flags[flag] = val end
                    ValueText.Text = tostring(val)

                    local percent = (max > min) and (val - min) / (max - min) or 0
                    Tween(Fill, 0.1, {Size = UDim2.new(percent, 0, 1, 0)})

                    if SliderObj then SliderObj.Value = val end
                    if not skipCallback then
                        pcall(callback, val)
                        for _, fn in ipairs(ChangeListeners) do pcall(fn, val) end
                    end
                end

                SetValue(default, true)

                -- If a config was already loaded before this Slider existed, apply it now
                if flag and Library.PendingConfig[flag] ~= nil then
                    SetValue(Library.PendingConfig[flag], true)
                end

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

                SliderObj = { Set = SetValue, SetValue = SetValue, Value = val }
                function SliderObj:OnChanged(fn)
                    table.insert(ChangeListeners, fn)
                    return SliderObj
                end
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
                                if Library.OpenDropdownFrame == Frame then
                                    Library.OpenDropdownClose = nil
                                    Library.OpenDropdownFrame = nil
                                end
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

                local function CloseDropdown()
                    open = false
                    Arrow.Text = "v"
                    Tween(Frame, 0.2, {Size = UDim2.new(1, 0, 0, 40)})
                end

                Header.MouseButton1Click:Connect(function()
                    if open then
                        CloseDropdown()
                        if Library.OpenDropdownClose == CloseDropdown then
                            Library.OpenDropdownClose = nil
                            Library.OpenDropdownFrame = nil
                        end
                    else
                        -- Close whichever other dropdown is currently open, if any
                        if Library.OpenDropdownClose then
                            Library.OpenDropdownClose()
                        end
                        open = true
                        Arrow.Text = "^"
                        Tween(Frame, 0.2, {Size = UDim2.new(1, 0, 0, 210)})
                        Library.OpenDropdownClose = CloseDropdown
                        Library.OpenDropdownFrame = Frame
                    end
                end)

                local ChangeListeners = {}
                local DropdownObj

                local function SetOption(newVal, skipCallback)
                    selected = newVal
                    RefreshSelection()
                    if DropdownObj then DropdownObj.Value = selected end
                    if not skipCallback then
                        pcall(callback, selected)
                        for _, fn in ipairs(ChangeListeners) do pcall(fn, selected) end
                    end
                end

                DropdownObj = {
                    Set = SetOption,
                    SetValue = SetOption,
                    Value = selected,
                    ClearOptions = function() options = {}; BuildOptions() end,
                    InsertOptions = function(newOpts) options = newOpts; BuildOptions() end,
                    UpdateSelection = SetOption
                }
                function DropdownObj:OnChanged(fn)
                    table.insert(ChangeListeners, fn)
                    return DropdownObj
                end
                if flag then Library.Elements[flag] = DropdownObj end

                -- If a config was already loaded before this Dropdown existed, apply it now
                if flag and Library.PendingConfig[flag] ~= nil then
                    SetOption(Library.PendingConfig[flag], true)
                end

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

                local ChangeListeners = {}
                local InputObj

                local function SetText(val, skipCallback)
                    Box.Text = tostring(val)
                    if flag then Library.Flags[flag] = val end
                    if InputObj then InputObj.Value = val end
                    if not skipCallback then
                        pcall(callback, val)
                        for _, fn in ipairs(ChangeListeners) do pcall(fn, val) end
                    end
                end

                Box.FocusLost:Connect(function(enterPressed)
                    SetText(Box.Text)
                end)

                InputObj = { Set = SetText, SetValue = SetText, Value = default }
                function InputObj:OnChanged(fn)
                    table.insert(ChangeListeners, fn)
                    return InputObj
                end
                if flag then Library.Elements[flag] = InputObj end

                -- If a config was already loaded before this Input existed, apply it now
                if flag and Library.PendingConfig[flag] ~= nil then
                    SetText(Library.PendingConfig[flag], true)
                end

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

                local ChangeListeners = {}
                local KeybindObj

                local listening = false
                Btn.MouseButton1Click:Connect(function()
                    listening = true
                    Btn.Text = "..."
                    Btn.TextColor3 = Library.Theme.TextMuted
                end)

                local function SetKey(val, skipCallback)
                    local newKey = typeof(val) == "EnumItem" and val or Enum.KeyCode[tostring(val)]
                    if newKey then
                        key = newKey
                        Btn.Text = key.Name
                        Btn.TextColor3 = Library.Theme.Accent
                        if flag then Library.Flags[flag] = key.Name end
                        if KeybindObj then KeybindObj.Value = key.Name end
                        if not skipCallback then
                            pcall(callback, key)
                            for _, fn in ipairs(ChangeListeners) do pcall(fn, key) end
                        end
                    end
                end

                UserInputService.InputBegan:Connect(function(input, gpe)
                    if listening and input.UserInputType == Enum.UserInputType.Keyboard then
                        listening = false
                        SetKey(input.KeyCode)
                    end
                end)

                KeybindObj = { Set = SetKey, SetValue = SetKey, Value = key.Name }
                function KeybindObj:OnChanged(fn)
                    table.insert(ChangeListeners, fn)
                    return KeybindObj
                end
                if flag then Library.Elements[flag] = KeybindObj end

                -- If a config was already loaded before this Keybind existed, apply it now
                if flag and Library.PendingConfig[flag] ~= nil then
                    SetKey(Library.PendingConfig[flag], true)
                end

                return KeybindObj
            end

            -- 7. CreateColorPicker (Real R/G/B sliders + Hex input popup)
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
                Label.Size = UDim2.new(0.7, 0, 1, 0)
                Label.Position = UDim2.new(0, 12, 0, 0)
                Label.BackgroundTransparency = 1
                Label.Font = Enum.Font.Gotham
                Label.Text = name
                Label.TextColor3 = Library.Theme.Text
                Label.TextSize = 13
                Label.TextXAlignment = Enum.TextXAlignment.Left
                Label.Parent = Header

                local Box = Instance.new("Frame")
                Box.Size = UDim2.new(0, 40, 0, 24)
                Box.Position = UDim2.new(1, -50, 0.5, -12)
                Box.BackgroundColor3 = currColor
                Box.Parent = Header

                local BoxCorner = Instance.new("UICorner")
                BoxCorner.CornerRadius = UDim.new(0, 4)
                BoxCorner.Parent = Box

                local BoxStroke = Instance.new("UIStroke")
                BoxStroke.Color = Library.Theme.Border
                BoxStroke.Thickness = 1
                BoxStroke.Parent = Box

                -- Expandable panel with R/G/B sliders + Hex box
                local Panel = Instance.new("Frame")
                Panel.Size = UDim2.new(1, -24, 0, 150)
                Panel.Position = UDim2.new(0, 12, 0, 44)
                Panel.BackgroundTransparency = 1
                Panel.Parent = Frame

                local PanelList = Instance.new("UIListLayout")
                PanelList.SortOrder = Enum.SortOrder.LayoutOrder
                PanelList.Padding = UDim.new(0, 6)
                PanelList.Parent = Panel

                local function MakeChannelSlider(channelName, initial)
                    local Row = Instance.new("Frame")
                    Row.Size = UDim2.new(1, 0, 0, 26)
                    Row.BackgroundColor3 = Library.Theme.Section
                    Row.Parent = Panel

                    local RowCorner = Instance.new("UICorner")
                    RowCorner.CornerRadius = UDim.new(0, 4)
                    RowCorner.Parent = Row

                    local ChLabel = Instance.new("TextLabel")
                    ChLabel.Size = UDim2.new(0, 20, 1, 0)
                    ChLabel.Position = UDim2.new(0, 8, 0, 0)
                    ChLabel.BackgroundTransparency = 1
                    ChLabel.Font = Enum.Font.GothamBold
                    ChLabel.Text = channelName
                    ChLabel.TextColor3 = Library.Theme.TextMuted
                    ChLabel.TextSize = 12
                    ChLabel.TextXAlignment = Enum.TextXAlignment.Left
                    ChLabel.Parent = Row

                    local Track = Instance.new("TextButton")
                    Track.Size = UDim2.new(1, -70, 0, 6)
                    Track.Position = UDim2.new(0, 30, 0.5, -3)
                    Track.BackgroundColor3 = Library.Theme.Element
                    Track.AutoButtonColor = false
                    Track.Text = ""
                    Track.Parent = Row

                    local TrackCorner = Instance.new("UICorner")
                    TrackCorner.CornerRadius = UDim.new(1, 0)
                    TrackCorner.Parent = Track

                    local Fill = Instance.new("Frame")
                    Fill.Size = UDim2.new(initial / 255, 0, 1, 0)
                    Fill.BackgroundColor3 = Library.Theme.Accent
                    Fill.Parent = Track

                    local FillCorner = Instance.new("UICorner")
                    FillCorner.CornerRadius = UDim.new(1, 0)
                    FillCorner.Parent = Fill

                    local ValLabel = Instance.new("TextLabel")
                    ValLabel.Size = UDim2.new(0, 32, 1, 0)
                    ValLabel.Position = UDim2.new(1, -32, 0, 0)
                    ValLabel.BackgroundTransparency = 1
                    ValLabel.Font = Enum.Font.Gotham
                    ValLabel.Text = tostring(initial)
                    ValLabel.TextColor3 = Library.Theme.Text
                    ValLabel.TextSize = 11
                    ValLabel.Parent = Row

                    return Track, Fill, ValLabel
                end

                local rTrack, rFill, rVal = MakeChannelSlider("R", math.floor(currColor.R * 255))
                local gTrack, gFill, gVal = MakeChannelSlider("G", math.floor(currColor.G * 255))
                local bTrack, bFill, bVal = MakeChannelSlider("B", math.floor(currColor.B * 255))

                local HexRow = Instance.new("Frame")
                HexRow.Size = UDim2.new(1, 0, 0, 26)
                HexRow.BackgroundColor3 = Library.Theme.Section
                HexRow.Parent = Panel

                local HexCorner = Instance.new("UICorner")
                HexCorner.CornerRadius = UDim.new(0, 4)
                HexCorner.Parent = HexRow

                local HexBox = Instance.new("TextBox")
                HexBox.Size = UDim2.new(1, -16, 1, 0)
                HexBox.Position = UDim2.new(0, 8, 0, 0)
                HexBox.BackgroundTransparency = 1
                HexBox.Font = Enum.Font.Gotham
                HexBox.PlaceholderText = "#RRGGBB"
                HexBox.PlaceholderColor3 = Library.Theme.TextMuted
                HexBox.Text = string.format("#%02X%02X%02X", currColor.R * 255, currColor.G * 255, currColor.B * 255)
                HexBox.TextColor3 = Library.Theme.Text
                HexBox.TextSize = 12
                HexBox.TextXAlignment = Enum.TextXAlignment.Left
                HexBox.Parent = HexRow

                local r, g, b = currColor.R * 255, currColor.G * 255, currColor.B * 255
                local updatingFromHex = false
                local ChangeListeners = {}
                local ColorObj

                local function ApplyColor(skipCallback)
                    currColor = Color3.fromRGB(math.clamp(r, 0, 255), math.clamp(g, 0, 255), math.clamp(b, 0, 255))
                    Box.BackgroundColor3 = currColor
                    if not updatingFromHex then
                        HexBox.Text = string.format("#%02X%02X%02X", math.floor(r), math.floor(g), math.floor(b))
                    end
                    if flag then Library.Flags[flag] = currColor end
                    if ColorObj then ColorObj.Value = currColor end
                    if not skipCallback then
                        pcall(callback, currColor)
                        for _, fn in ipairs(ChangeListeners) do pcall(fn, currColor) end
                    end
                end

                local function BindChannel(track, fill, valLabel, getSet)
                    local sliding = false
                    local function update(input)
                        local pct = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
                        local v = math.floor(pct * 255 + 0.5)
                        getSet(v)
                        fill.Size = UDim2.new(pct, 0, 1, 0)
                        valLabel.Text = tostring(v)
                        ApplyColor()
                    end
                    track.InputBegan:Connect(function(input)
                        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                            sliding = true
                            update(input)
                        end
                    end)
                    UserInputService.InputEnded:Connect(function(input)
                        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                            sliding = false
                        end
                    end)
                    UserInputService.InputChanged:Connect(function(input)
                        if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                            update(input)
                        end
                    end)
                end

                BindChannel(rTrack, rFill, rVal, function(v) r = v end)
                BindChannel(gTrack, gFill, gVal, function(v) g = v end)
                BindChannel(bTrack, bFill, bVal, function(v) b = v end)

                HexBox.FocusLost:Connect(function()
                    local hex = HexBox.Text:gsub("#", "")
                    if #hex == 6 and hex:match("^%x+$") then
                        updatingFromHex = true
                        r = tonumber(hex:sub(1, 2), 16)
                        g = tonumber(hex:sub(3, 4), 16)
                        b = tonumber(hex:sub(5, 6), 16)
                        rFill.Size = UDim2.new(r / 255, 0, 1, 0)
                        gFill.Size = UDim2.new(g / 255, 0, 1, 0)
                        bFill.Size = UDim2.new(b / 255, 0, 1, 0)
                        rVal.Text, gVal.Text, bVal.Text = tostring(r), tostring(g), tostring(b)
                        ApplyColor()
                        updatingFromHex = false
                    else
                        HexBox.Text = string.format("#%02X%02X%02X", math.floor(r), math.floor(g), math.floor(b))
                    end
                end)

                local open = false
                Header.MouseButton1Click:Connect(function()
                    open = not open
                    Tween(Frame, 0.2, {Size = open and UDim2.new(1, 0, 0, 204) or UDim2.new(1, 0, 0, 40)})
                end)

                local function SetColor(col, skipCallback)
                    if typeof(col) == "table" then
                        col = Color3.fromRGB(col.R or col[1] or 255, col.G or col[2] or 0, col.B or col[3] or 0)
                    end
                    r, g, b = col.R * 255, col.G * 255, col.B * 255
                    rFill.Size = UDim2.new(r / 255, 0, 1, 0)
                    gFill.Size = UDim2.new(g / 255, 0, 1, 0)
                    bFill.Size = UDim2.new(b / 255, 0, 1, 0)
                    rVal.Text, gVal.Text, bVal.Text = tostring(math.floor(r)), tostring(math.floor(g)), tostring(math.floor(b))
                    ApplyColor(skipCallback)
                end

                ColorObj = { Set = SetColor, SetValue = SetColor, SetValueRGB = SetColor, Value = currColor }
                function ColorObj:OnChanged(fn)
                    table.insert(ChangeListeners, fn)
                    return ColorObj
                end
                if flag then Library.Elements[flag] = ColorObj end

                -- If a config was already loaded before this ColorPicker existed, apply it now
                if flag and Library.PendingConfig[flag] ~= nil then
                    SetColor(Library.PendingConfig[flag], true)
                end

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

        -- ==========================================
        -- FLUENT-STYLE SUGAR METHODS
        -- Lets external/AI-generated code (which usually assumes Fluent's API)
        -- call Tabs.X:AddToggle(name, {...}) directly without needing a Section.
        -- ==========================================
        function TabObj:_DefaultSection()
            if not self._defaultSection then
                self._defaultSection = self:CreateSection("")
            end
            return self._defaultSection
        end

        function TabObj:AddButton(cfg)
            cfg = cfg or {}
            return self:_DefaultSection():CreateButton({
                Name = cfg.Title or cfg.Name or "Button",
                Callback = cfg.Callback
            })
        end

        function TabObj:AddParagraph(cfg)
            cfg = cfg or {}
            return self:_DefaultSection():CreateParagraph({
                Title = cfg.Title,
                Content = cfg.Content
            })
        end

        function TabObj:AddToggle(flagName, cfg)
            cfg = cfg or {}
            return self:_DefaultSection():CreateToggle({
                Name = cfg.Title or cfg.Name or flagName,
                Flag = flagName,
                Default = cfg.Default,
                Callback = cfg.Callback
            })
        end

        function TabObj:AddSlider(flagName, cfg)
            cfg = cfg or {}
            local inc = cfg.Increment
            if not inc and cfg.Rounding then
                inc = 1 / (10 ^ cfg.Rounding)
            end
            return self:_DefaultSection():CreateSlider({
                Name = cfg.Title or cfg.Name or flagName,
                Flag = flagName,
                Min = cfg.Min or 0,
                Max = cfg.Max or 100,
                Default = cfg.Default,
                Increment = inc or 1,
                Callback = cfg.Callback
            })
        end

        function TabObj:AddDropdown(flagName, cfg)
            cfg = cfg or {}
            local options = cfg.Values or cfg.Options or {}
            local default = cfg.Default
            -- Fluent allows Default to be an index into Values; translate to the actual value
            if type(default) == "number" and options[default] ~= nil then
                default = options[default]
            end
            return self:_DefaultSection():CreateDropdown({
                Name = cfg.Title or cfg.Name or flagName,
                Flag = flagName,
                Options = options,
                Multi = cfg.Multi or false,
                Default = default,
                Callback = cfg.Callback
            })
        end

        function TabObj:AddColorpicker(flagName, cfg)
            cfg = cfg or {}
            return self:_DefaultSection():CreateColorPicker({
                Name = cfg.Title or cfg.Name or flagName,
                Flag = flagName,
                Default = cfg.Default,
                Callback = cfg.Callback
            })
        end
        TabObj.AddColorPicker = TabObj.AddColorpicker

        function TabObj:AddKeybind(flagName, cfg)
            cfg = cfg or {}
            return self:_DefaultSection():CreateKeybind({
                Name = cfg.Title or cfg.Name or flagName,
                Flag = flagName,
                Default = cfg.Default,
                Callback = cfg.Callback
            })
        end

        function TabObj:AddInput(flagName, cfg)
            cfg = cfg or {}
            return self:_DefaultSection():CreateInput({
                Name = cfg.Title or cfg.Name or flagName,
                Flag = flagName,
                Default = cfg.Default,
                PlaceholderText = cfg.Placeholder,
                Callback = cfg.Callback
            })
        end

        TabObj.Select = SelectTab -- exposes the tab-switch function so WindowObj:SelectTab() can call it

        return TabObj
    end

    WindowObj.AddTab = WindowObj.CreateTab -- alias to match Fluent's Window:AddTab({...})

    -- Selects a tab by its 1-based creation order OR by its Name/Title (Fluent-style Window:SelectTab(1))
    function WindowObj:SelectTab(idxOrName)
        local tab
        if type(idxOrName) == "number" then
            tab = self.Tabs[idxOrName]
        else
            for _, t in ipairs(self.Tabs) do
                if t.Name == idxOrName then tab = t break end
            end
        end
        if tab and tab.Select then tab.Select() end
    end

    -- Built-In Settings Tab Generator with Config System
    function WindowObj:CreateSettingsTab()
        local SettingsTab = WindowObj:CreateTab({ Name = "Settings" })
        Library:BuildConfigSection(SettingsTab)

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

        return SettingsTab
    end

    return WindowObj
end

-- ==========================================
-- CONFIG ENGINE (JSON Serialization & Deserialization)
-- ==========================================

-- ==========================================
-- ==========================================
-- SAVEMANAGER / INTERFACEMANAGER COMPATIBILITY (Fluent-style)
-- Lets code written for Fluent's SaveManager/InterfaceManager addons run against
-- RoxyHub with only the loadstring URLs changed. Point both at Library itself:
--   local RoxyHub = loadstring(game:HttpGet("YOUR_URL"))()
--   local SaveManager = RoxyHub.SaveManager
--   local InterfaceManager = RoxyHub.InterfaceManager
-- ==========================================

-- Builds the Config Manager UI (dropdown + save/load/delete/refresh + autoload toggle)
-- directly into an existing tab. Equivalent to Fluent's SaveManager:BuildConfigSection(Tab).
function Library:BuildConfigSection(tabObj)
    if not tabObj or not tabObj.CreateSection then return end

    local ConfigSec = tabObj:CreateSection("Config Manager")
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

    return ConfigSec
end

-- Minimal InterfaceManager-style stand-in (RoxyHub doesn't have a theme switcher yet,
-- this just prevents "attempt to call a nil value" errors if generated code expects it)
function Library:BuildInterfaceSection(tabObj)
    if not tabObj or not tabObj.CreateSection then return end
    local sec = tabObj:CreateSection("Interface")
    sec:CreateLabel("Theme customization: coming soon")
    return sec
end

-- No-op chaining methods so `SaveManager:SetLibrary(Fluent)` / `:IgnoreThemeSettings()` /
-- `:SetIgnoreIndexes({...})` style calls don't error when reused against RoxyHub.
function Library:SetLibrary(lib) return self end
function Library:IgnoreThemeSettings() return self end
function Library:SetIgnoreIndexes(indexes) self.IgnoredIndexes = indexes; return self end

-- Changes where configs/macros are saved on disk. Equivalent to Fluent's
-- SaveManager:SetFolder("MyHub/game-name") / InterfaceManager:SetFolder(...).
function Library:SetFolder(path)
    if not path or path == "" then return self end
    Library.ConfigFolder = path .. "/Configs"
    Library.MacroFolder = path .. "/Macro"
    Library.AutoLoadFile = Library.ConfigFolder .. "/autoload.txt"
    Library.AutoLoadEnabledFile = Library.ConfigFolder .. "/autoload_enabled.txt"
    EnsureDirectories()
    return self
end

Library.SaveManager = Library      -- so `RoxyHub.SaveManager:BuildConfigSection(Tab)` works
Library.InterfaceManager = Library -- so `RoxyHub.InterfaceManager:BuildInterfaceSection(Tab)` works

-- PUBLIC SETTINGS API (order-independent, safe to call from any script)
-- ==========================================

-- Reads the current value of a setting/flag. Returns nil if it doesn't exist yet.
function Library:GetFlag(flagName)
    return Library.Flags[flagName]
end

-- Writes a value to a setting/flag.
-- - If the UI element already exists, it updates visually right away.
-- - If the UI element doesn't exist yet (e.g. created later by another script,
--   like code generated by an external tool), the value is queued in
--   PendingConfig and gets applied automatically the moment that element is created.
function Library:SetFlag(flagName, value, skipCallback)
    if not flagName then return end
    Library.Flags[flagName] = value
    Library.PendingConfig[flagName] = value
    if Library.Elements[flagName] and Library.Elements[flagName].Set then
        pcall(function()
            Library.Elements[flagName].Set(value, skipCallback)
        end)
    end
end

-- Returns a snapshot table of every flag currently registered (name -> value).
function Library:GetAllFlags()
    local copy = {}
    for k, v in pairs(Library.Flags) do
        copy[k] = v
    end
    return copy
end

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
                Library.PendingConfig[flag] = parsedVal -- so elements created later still pick it up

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
Library.LoadAutoloadConfig = Library.LoadAutoLoadConfig -- alias matching Fluent's SaveManager:LoadAutoloadConfig() spelling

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
-- USAGE EXAMPLE #1 — NATIVE STYLE (simplest, recommended for new scripts)
-- ==========================================
--[[
local RoxyHub = loadstring(game:HttpGet("https://https://raw.githubusercontent.com/natdanai49177/RoxyHub_UI_Library/refs/heads/main/RoxyHub_UI_Library.lua"))()

local Window = RoxyHub:CreateWindow({
    Title = "Roxy Hub",
    SubTitle = "Anime Tower Defense",
    Size = UDim2.fromOffset(720, 500)
})

local MainTab = Window:CreateTab({ Name = "Main" })
local FarmSection = MainTab:CreateSection("Auto Farm")

FarmSection:CreateToggle({
    Name = "Enable Auto Farm",
    Default = false,
    Flag = "AutoFarm",
    Callback = function(v) print("Farm:", v) end
})

Window:CreateSettingsTab() -- adds Save/Load/Autoload UI automatically

RoxyHub:Notify({ Title = "Roxy Hub", Content = "Script loaded.", Duration = 5 })
--]]

-- ==========================================
-- USAGE EXAMPLE #2 — FLUENT STYLE (for code ported from Fluent-based generators)
-- ==========================================
--[[
local Fluent = loadstring(game:HttpGet("https://https://raw.githubusercontent.com/natdanai49177/RoxyHub_UI_Library/refs/heads/main/RoxyHub_UI_Library.lua"))()
local SaveManager = Fluent.SaveManager
local InterfaceManager = Fluent.InterfaceManager

local Window = Fluent:CreateWindow({
    Title = "Roxy Hub",
    SubTitle = "Anime Tower Defense",
    Size = UDim2.fromOffset(720, 500)
})

local Tabs = {
    Main = Window:AddTab({ Title = "Main" }),
    Settings = Window:AddTab({ Title = "Settings" })
}

local Options = Fluent.Options

local Toggle = Tabs.Main:AddToggle("AutoFarm", { Title = "Enable Auto Farm", Default = false })
Toggle:OnChanged(function(v) print("Farm:", v) end)

local Slider = Tabs.Main:AddSlider("FarmSpeed", { Title = "Farm Speed", Min = 1, Max = 10, Default = 5 })
local Dropdown = Tabs.Main:AddDropdown("Map", { Title = "Map", Values = {"Map1", "Map2"}, Default = 1 })

SaveManager:SetFolder("RoxyHub/AnimeTowerDefense")
SaveManager:BuildConfigSection(Tabs.Settings)

Window:SelectTab(1)

Fluent:Notify({ Title = "Roxy Hub", Content = "Script loaded.", Duration = 5 })

SaveManager:LoadAutoloadConfig()
--]]

