local Environment = getgenv and getgenv() or _G

if Environment.VantaWelcome and Environment.VantaWelcome.Destroy then
    Environment.VantaWelcome.Destroy()
end

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")

local Invite = "discord.gg/getvanta"
local Hub = type(Environment.Library) == "table" and Environment.Library or nil
local OnPhone = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

local Icons = {
    Logo = "rbxassetid://81021255636553",
    Main = "rbxassetid://88960050838348",
    Esp = "rbxassetid://113295983123588",
    World = "rbxassetid://99815294395395",
    Farm = "rbxassetid://86283958664356",
    Configs = "rbxassetid://87358885049469",
    Search = "rbxassetid://137050946252766",
    Check = "rbxassetid://105359176465228",
    Close = "rbxassetid://139582539051428",
    Dots = "rbxassetid://83416852850307",
    Play = "rbxassetid://78505438216680",
    Autoload = "rbxassetid://128715374725322",
    Plus = "rbxassetid://114921348829203",
    Link = "rbxassetid://101810247707520",
}

local Theme = {
    ["Background"] = Color3.fromRGB(20, 20, 23),
    ["Inline"] = Color3.fromRGB(24, 24, 28),
    ["Tab Background"] = Color3.fromRGB(27, 27, 31),
    ["Element"] = Color3.fromRGB(33, 33, 39),
    ["Hovered Element"] = Color3.fromRGB(43, 43, 49),
    ["Liner"] = Color3.fromRGB(30, 30, 35),
    ["Dark Icon"] = Color3.fromRGB(70, 70, 85),
    ["Dark Text 1"] = Color3.fromRGB(92, 92, 112),
    ["Text"] = Color3.fromRGB(244, 244, 244),
    ["Accent"] = Color3.fromRGB(255, 87, 90),
}

if Hub and type(Hub.Theme) == "table" then
    for Name in Theme do
        if typeof(Hub.Theme[Name]) == "Color3" then
            Theme[Name] = Hub.Theme[Name]
        end
    end
end

Theme["Soft Text"] = Theme["Dark Text 1"]:Lerp(Theme["Text"], 0.45)

if Hub and type(Hub.Logo) == "string" then
    Icons.Logo = Hub.Logo
end

local InterFont = Font.new("rbxassetid://12187365364", Enum.FontWeight.SemiBold)

local Quint, Quad, Sine = Enum.EasingStyle.Quint, Enum.EasingStyle.Quad, Enum.EasingStyle.Sine
local Out, InOut = Enum.EasingDirection.Out, Enum.EasingDirection.InOut

local Motion = {
    Hover = TweenInfo.new(0.16, Quad, Out),
    Quick = TweenInfo.new(0.14, Quad, Out),
    Settle = TweenInfo.new(0.26, Quint, Out),
    Page = TweenInfo.new(0.34, Quint, Out),
    Morph = TweenInfo.new(0.55, Quint, Out),
    Glow = TweenInfo.new(0.6, Sine, InOut),
}

local ReducedMotion = false
pcall(function()
    ReducedMotion = GuiService.ReducedMotionEnabled
end)

local CardSize = Vector2.new(600, 424)
local PillSize = Vector2.new(196, 45)

local Welcome = {}
local Connections = {}
local StepConnections = {}
local Closed = false
local HiddenPill = {}

local function Connect(Signal, Callback)
    local Connection = Signal:Connect(Callback)
    table.insert(Connections, Connection)
    return Connection
end

local function ConnectStep(Signal, Callback)
    local Connection = Signal:Connect(Callback)
    table.insert(StepConnections, Connection)
    return Connection
end

local function ClearStep()
    for _, Connection in StepConnections do
        Connection:Disconnect()
    end
    table.clear(StepConnections)
end

local function Tween(Object, Info, Goal)
    local Animation = TweenService:Create(Object, Info, Goal)
    Animation:Play()
    return Animation
end

local function Make(Class, Parent, Properties)
    local Object = Instance.new(Class)
    if Object:IsA("GuiObject") then
        Object.BorderSizePixel = 0
        Object.BackgroundTransparency = 1
    end
    if Object:IsA("TextLabel") or Object:IsA("TextBox") or Object:IsA("TextButton") then
        Object.FontFace = InterFont
        Object.TextSize = 14
        Object.TextColor3 = Theme["Text"]
        Object.Text = ""
    end
    if Object:IsA("GuiButton") then
        Object.AutoButtonColor = false
    end
    for Property, Value in Properties do
        Object[Property] = Value
    end
    Object.Parent = Parent
    return Object
end

local function Round(Object, Radius)
    return Make("UICorner", Object, { CornerRadius = UDim.new(0, Radius) })
end

local function Outline(Object, Color, Transparency)
    return Make("UIStroke", Object, {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color = Color or Theme["Liner"]:Lerp(Theme["Text"], 0.08),
        Transparency = Transparency or 0,
    })
end

local function Panel(Parent, Color, Radius, Properties)
    Properties.BackgroundColor3 = Theme[Color]
    Properties.BackgroundTransparency = Properties.BackgroundTransparency or 0
    local Object = Make("Frame", Parent, Properties)
    Round(Object, Radius)
    return Object
end

local function Icon(Parent, Image, Size, Properties)
    Properties.Image = Image
    Properties.Size = UDim2.fromOffset(Size, Size)
    Properties.AnchorPoint = Properties.AnchorPoint or Vector2.new(0.5, 0.5)
    Properties.Position = Properties.Position or UDim2.fromScale(0.5, 0.5)
    Properties.ImageColor3 = Properties.ImageColor3 or Theme["Text"]
    return Make("ImageLabel", Parent, Properties)
end

local function OnHover(Button, Enter, Leave)
    ConnectStep(Button.MouseEnter, Enter)
    ConnectStep(Button.MouseLeave, Leave)
end

local FadeProperties = {
    Frame = { "BackgroundTransparency" },
    ScrollingFrame = { "BackgroundTransparency" },
    TextLabel = { "BackgroundTransparency", "TextTransparency" },
    TextButton = { "BackgroundTransparency", "TextTransparency" },
    TextBox = { "BackgroundTransparency", "TextTransparency" },
    ImageLabel = { "BackgroundTransparency", "ImageTransparency" },
    ImageButton = { "BackgroundTransparency", "ImageTransparency" },
    UIStroke = { "Transparency" },
}

local function EachFade(Root, Callback)
    local Objects = Root:GetDescendants()
    table.insert(Objects, Root)
    for _, Object in Objects do
        for _, Property in FadeProperties[Object.ClassName] or {} do
            if Object[Property] < 1 then
                Callback(Object, Property, Object[Property])
            end
        end
    end
end

local function FadeIn(Root, Info)
    EachFade(Root, function(Object, Property, Rest)
        Object[Property] = 1
        Tween(Object, Info, { [Property] = Rest })
    end)
end

local function FadeOut(Root, Info)
    local Faded = {}
    EachFade(Root, function(Object, Property, Rest)
        table.insert(Faded, { Object, Property, Rest })
        Tween(Object, Info, { [Property] = 1 })
    end)
    return Faded
end

local function FadeBack(Faded, Info)
    for _, Entry in Faded do
        Tween(Entry[1], Info, { [Entry[2]] = Entry[3] })
    end
end

local function KeyName()
    local Name = Hub and tostring(Hub.MenuKeybind or "") or ""
    Name = Name:match("([%w]+)$")
    return Name and Name ~= "" and Name or "X"
end

local function KeyLabel()
    local Name = KeyName()
    local Found, Symbol = pcall(function()
        return UserInputService:GetStringForKeyCode(Enum.KeyCode[Name])
    end)
    if Found and Symbol:match("^%w$") then
        return Symbol:upper()
    end
    return (Name:gsub("(%l)(%u)", "%1 %2"))
end

local function MenuKeyPressed(Input)
    local Name = KeyName()
    return Input.KeyCode.Name == Name or Input.UserInputType.Name == Name
end

local Gui = Make("ScreenGui", nil, {
    Name = "\0",
    IgnoreGuiInset = true,
    ResetOnSpawn = false,
    DisplayOrder = 5000,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
Gui.Parent = gethui and gethui() or game:GetService("CoreGui")

local Shade = Make("TextButton", Gui, {
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.new(0, 0, 0),
    Modal = true,
})

local Card = Panel(Gui, "Background", 22, {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(PillSize.X, PillSize.Y),
    ClipsDescendants = true,
    Active = true,
})
local CardCorner = Card:FindFirstChildOfClass("UICorner")
local CardStroke = Outline(Card)
local CardScale = Make("UIScale", Card, {})

local PillText = Make("Frame", Card, {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(PillSize.X, PillSize.Y),
})
Round(Make("Frame", PillText, {
    AnchorPoint = Vector2.new(0, 0.5),
    Position = UDim2.new(0, 17, 0.5, 0),
    Size = UDim2.fromOffset(10, 10),
    BackgroundTransparency = 0,
    BackgroundColor3 = Color3.fromRGB(85, 255, 12),
}), 5)
Make("TextLabel", PillText, {
    Position = UDim2.fromOffset(38, 0),
    Size = UDim2.new(1, -38, 1, 0),
    Text = "Welcome to Vanta",
    TextXAlignment = Enum.TextXAlignment.Left,
})

local Content = Make("Frame", Card, {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(CardSize.X, CardSize.Y),
    Visible = false,
})

local Stage = Panel(Content, "Inline", 20, {
    Position = UDim2.fromOffset(14, 14),
    Size = UDim2.new(1, -28, 0, 226),
    ClipsDescendants = true,
})

local Words = Make("Frame", Content, {
    Position = UDim2.fromOffset(28, 254),
    Size = UDim2.new(1, -56, 0, 100),
})

local Segments = Make("Frame", Content, {
    AnchorPoint = Vector2.new(0, 0.5),
    Position = UDim2.new(0, 28, 1, -38),
    Size = UDim2.fromOffset(160, 4),
})
Make("UIListLayout", Segments, {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
})

local function FooterButton(Offset, Width, Color)
    local Button = Make("TextButton", Content, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, Offset, 1, -38),
        Size = UDim2.fromOffset(Width, 38),
        BackgroundTransparency = Color and 0 or 1,
        BackgroundColor3 = Theme[Color or "Element"],
        TextColor3 = Theme[Color and "Text" or "Soft Text"],
    })
    Round(Button, 12)
    return Button
end

local NextButton = FooterButton(-20, 128, "Element")
local BackButton = FooterButton(-156, 76)

local Steps = {}
local Current = 0
local Ticked = {}
local Chips = {}
local StagePage, WordsPage
local NextHovered = false

local function PaintNext()
    local Step = Steps[Current]
    if not Step then
        return
    end
    local Ready = true
    for Position in Step.Tasks do
        Ready = Ready and Ticked[Current][Position] == true
    end
    local Color = Ready and Theme["Accent"] or Theme["Element"]
    if NextHovered then
        Color = Color:Lerp(Theme["Text"], 0.1)
    end
    local Bright = Color.R * 0.299 + Color.G * 0.587 + Color.B * 0.114 > 0.55
    Tween(NextButton, Motion.Hover, {
        BackgroundColor3 = Color,
        TextColor3 = Bright and Color3.fromRGB(22, 22, 28) or Theme["Text"],
    })
end

local function Tick(Position)
    local Done = Ticked[Current]
    if not Done or Done[Position] then
        return
    end
    Done[Position] = true
    local Chip = Chips[Position]
    if Chip then
        Tween(Chip.Frame, Motion.Settle, { BackgroundColor3 = Theme["Accent"], BackgroundTransparency = 0.82 })
        Tween(Chip.Label, Motion.Settle, { TextColor3 = Theme["Text"] })
        Tween(Chip.Ring, Motion.Quick, { Transparency = 1 })
        Chip.Check.Size = UDim2.fromOffset(6, 6)
        Tween(Chip.Check, Motion.Settle, { ImageTransparency = 0, Size = UDim2.fromOffset(14, 14) })
    end
    PaintNext()
end

local function BuildChips(Parent, Step)
    table.clear(Chips)
    local Row = Make("Frame", Parent, {
        Position = UDim2.fromOffset(0, 62),
        Size = UDim2.new(1, 0, 0, 30),
    })
    Make("UIListLayout", Row, {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
    for Position, Text in Step.Tasks do
        local Done = Ticked[Current][Position]
        local Frame = Panel(Row, Done and "Accent" or "Inline", 15, {
            LayoutOrder = Position,
            Size = UDim2.fromOffset(0, 30),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = Done and 0.82 or 0,
        })
        local Dot = Make("Frame", Frame, {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 10, 0.5, 0),
            Size = UDim2.fromOffset(12, 12),
        })
        Round(Dot, 6)
        local Label = Make("TextLabel", Frame, {
            Position = UDim2.fromOffset(30, 0),
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            Text = Text,
            TextSize = 13,
            TextColor3 = Done and Theme["Text"] or Theme["Soft Text"],
        })
        Make("UIPadding", Label, { PaddingRight = UDim.new(0, 13) })
        Chips[Position] = {
            Frame = Frame,
            Label = Label,
            Ring = Outline(Dot, Theme["Dark Text 1"], Done and 1 or 0),
            Check = Icon(Dot, Icons.Check, 14, { ImageColor3 = Theme["Accent"], ImageTransparency = Done and 0 or 1 }),
        }
    end
end

local function Switch(Parent, Position, On)
    local Track = Make("TextButton", Parent, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = Position,
        Size = UDim2.fromOffset(38, 22),
        BackgroundTransparency = 0,
    })
    Round(Track, 11)
    local Knob = Make("Frame", Track, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(16, 16),
        BackgroundTransparency = 0,
    })
    Round(Knob, 8)

    local function Paint(State, Info)
        Tween(Track, Info, {
            BackgroundColor3 = State and Theme["Accent"] or Theme["Element"],
            BackgroundTransparency = State and 0.75 or 0,
        })
        Tween(Knob, Info, {
            BackgroundColor3 = State and Theme["Accent"] or Theme["Dark Text 1"],
            Position = UDim2.new(0, State and 27 or 11, 0.5, 0),
        })
    end

    Track.BackgroundColor3 = On and Theme["Accent"] or Theme["Element"]
    Track.BackgroundTransparency = On and 0.75 or 0
    Knob.BackgroundColor3 = On and Theme["Accent"] or Theme["Dark Text 1"]
    Knob.Position = UDim2.new(0, On and 27 or 11, 0.5, 0)
    return Track, Paint
end

local function BuildHello(Page)
    local Badge = Icon(Page, Icons.Logo, 74, { Position = UDim2.new(0.5, 0, 0, 78), ScaleType = Enum.ScaleType.Fit })
    local Grow = Make("UIScale", Badge, { Scale = ReducedMotion and 1 or 0.9 })
    Tween(Grow, Motion.Morph, { Scale = 1 })

    local Tabs = { { "Main", Icons.Main }, { "ESP", Icons.Esp }, { "World", Icons.World }, { "Auto Farm", Icons.Farm }, { "Configs", Icons.Configs } }
    for Position, Tab in Tabs do
        local Rest = UDim2.new(0.5, (Position - 3) * 92, 0, 164)
        local Holder = Make("Frame", Page, {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = ReducedMotion and Rest or Rest + UDim2.fromOffset(0, 16),
            Size = UDim2.fromOffset(84, 60),
        })
        Icon(Holder, Tab[2], 20, { Position = UDim2.new(0.5, 0, 0, 16), ImageColor3 = Theme["Soft Text"] })
        Make("TextLabel", Holder, {
            Position = UDim2.fromOffset(0, 34),
            Size = UDim2.new(1, 0, 0, 16),
            Text = Tab[1],
            TextSize = 12,
            TextColor3 = Theme["Dark Text 1"],
        })
        Tween(Holder, TweenInfo.new(0.45, Quint, Out, 0, false, 0.05 * Position), { Position = Rest })
    end
end

local function BuildMenu(Page)
    local Window = Panel(Page, "Background", 16, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 104, 0.5, 0),
        Size = UDim2.fromOffset(260, 160),
        ClipsDescendants = true,
    })
    Outline(Window)
    local Grow = Make("UIScale", Window, {})
    local Side = Panel(Window, "Inline", 10, { Position = UDim2.fromOffset(10, 10), Size = UDim2.new(0, 40, 1, -20) })
    for Position, Image in { Icons.Main, Icons.Esp, Icons.World } do
        Icon(Side, Image, 14, {
            Position = UDim2.new(0.5, 0, 0, 24 + (Position - 1) * 32),
            ImageColor3 = Theme[Position == 1 and "Text" or "Dark Icon"],
        })
    end
    for Position = 1, 4 do
        local Row = Panel(Window, "Inline", 8, {
            Position = UDim2.fromOffset(60, 10 + (Position - 1) * 36),
            Size = UDim2.new(1, -70, 0, 30),
        })
        Panel(Row, "Element", 4, { Position = UDim2.new(0, 10, 0.5, -4), Size = UDim2.fromOffset(40 + Position % 3 * 22, 8) })
        Panel(Row, Position == 2 and "Accent" or "Element", 7, { Position = UDim2.new(1, -34, 0.5, -7), Size = UDim2.fromOffset(24, 14) })
    end

    local Key = Make("TextButton", Page, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, -164, 0.5, 0),
        Size = UDim2.fromOffset(OnPhone and 70 or math.max(76, #KeyLabel() * 10 + 36), OnPhone and 70 or 76),
        BackgroundTransparency = 0,
        BackgroundColor3 = Theme["Element"],
        Text = OnPhone and "" or KeyLabel(),
        TextSize = #KeyLabel() > 2 and 17 or 26,
    })
    Round(Key, OnPhone and 10 or 18)
    local KeyStroke = Outline(Key)
    local KeyScale = Make("UIScale", Key, {})
    if OnPhone then
        Icon(Key, Icons.Logo, 34, { ScaleType = Enum.ScaleType.Fit })
    end

    local Shown = true
    local function Press()
        Shown = not Shown
        KeyScale.Scale = 0.93
        Tween(KeyScale, Motion.Settle, { Scale = 1 })
        KeyStroke.Color = Theme["Accent"]
        Tween(KeyStroke, Motion.Page, { Color = Theme["Liner"]:Lerp(Theme["Text"], 0.08) })
        if Shown then
            Window.Visible = true
        end
        local State = Shown
        Tween(Window, Motion.Settle, { Position = UDim2.new(0.5, 104, Shown and 0.5 or 1.6, 0) })
        Tween(Grow, Motion.Settle, { Scale = (Shown or ReducedMotion) and 1 or 0.92 }).Completed:Once(function()
            if Shown == State and not State then
                Window.Visible = false
            end
        end)
        Tick(1)
        if Shown then
            Tick(2)
        end
    end

    ConnectStep(Key.Activated, Press)
    ConnectStep(UserInputService.InputBegan, function(Input)
        if MenuKeyPressed(Input) and not UserInputService:GetFocusedTextBox() then
            Press()
        end
    end)
end

local DemoTabs = {
    { Name = "Main", Icon = Icons.Main, Rows = { { "Fly", "Speed", 0.4 }, { "NoClip" }, { "Infinite Jump", "Height", 0.5 } } },
    { Name = "ESP", Icon = Icons.Esp, Rows = { { "Enable Players ESP", "Range", 0.6 }, { "Box" }, { "Health Bar" } } },
    { Name = "World", Icon = Icons.World, Rows = { { "Fullbright", "Brightness", 0.3 }, { "FOV Changer", "FOV", 0.7 }, { "Freecam", "Speed", 0.2 } } },
}

local function BuildFeatures(Page)
    local Side = Panel(Page, "Background", 16, { Position = UDim2.fromOffset(16, 16), Size = UDim2.new(0, 64, 1, -32) })
    local List = Panel(Page, "Background", 16, { Position = UDim2.fromOffset(90, 16), Size = UDim2.new(1, -106, 1, -32), ClipsDescendants = true })
    local Marker = Panel(Side, "Tab Background", 12, { Position = UDim2.fromOffset(6, 12), Size = UDim2.new(1, -12, 0, 50) })
    local States, Buttons = {}, {}
    local Rows, Popup

    local function ClosePopup()
        if Popup then
            Popup:Destroy()
            Popup = nil
        end
    end

    local function OpenPopup(Row, Entry)
        ClosePopup()
        Popup = Panel(List, "Tab Background", 12, {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -92, 0, math.clamp(Row.Position.Y.Offset - 6, 8, 114)),
            Size = UDim2.fromOffset(206, 64),
            ZIndex = 5,
            Active = true,
        })
        Outline(Popup)
        Make("TextLabel", Popup, {
            Position = UDim2.fromOffset(14, 10),
            Size = UDim2.new(1, -28, 0, 16),
            Text = Entry[2],
            TextSize = 13,
            TextColor3 = Theme["Soft Text"],
            TextXAlignment = Enum.TextXAlignment.Left,
        })
        local Bar = Make("TextButton", Popup, {
            Position = UDim2.fromOffset(14, 34),
            Size = UDim2.new(1, -28, 0, 16),
            BackgroundTransparency = 0,
            BackgroundColor3 = Theme["Element"],
        })
        Round(Bar, 5)
        local Fill = Panel(Bar, "Accent", 5, { Size = UDim2.fromScale(Entry[3], 1) })
        local Handle = Make("Frame", Bar, {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(Entry[3], 0.5),
            Size = UDim2.new(0, 9, 1, 4),
            BackgroundTransparency = 0,
            BackgroundColor3 = Color3.new(1, 1, 1),
        })
        Round(Handle, 3)
        local Dragging = false
        local function Drag(Input)
            Entry[3] = math.clamp((Input.Position.X - Bar.AbsolutePosition.X) / Bar.AbsoluteSize.X, 0.03, 0.97)
            Fill.Size = UDim2.fromScale(Entry[3], 1)
            Handle.Position = UDim2.fromScale(Entry[3], 0.5)
        end
        Bar.InputBegan:Connect(function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                Dragging = true
                Drag(Input)
            end
        end)
        ConnectStep(UserInputService.InputChanged, function(Input)
            if Dragging and Bar.Parent and (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch) then
                Drag(Input)
            end
        end)
        ConnectStep(UserInputService.InputEnded, function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                Dragging = false
            end
        end)
        FadeIn(Popup, Motion.Hover)
        local Grow = Make("UIScale", Popup, { Scale = ReducedMotion and 1 or 0.95 })
        Tween(Grow, Motion.Settle, { Scale = 1 })
        Tick(2)
    end

    local function Open(Index, Instant)
        ClosePopup()
        for Position, Button in Buttons do
            Tween(Button.Icon, Motion.Hover, { ImageColor3 = Theme[Position == Index and "Text" or "Dark Icon"] })
        end
        Tween(Marker, Instant and TweenInfo.new(0) or Motion.Settle, { Position = UDim2.fromOffset(6, 12 + (Index - 1) * 56) })
        if Rows then
            Rows:Destroy()
        end
        Rows = Make("Frame", List, { Position = UDim2.fromOffset(18, 6), Size = UDim2.new(1, -36, 1, -12) })
        for Position, Entry in DemoTabs[Index].Rows do
            local Row = Make("Frame", Rows, { Position = UDim2.fromOffset(0, (Position - 1) * 61), Size = UDim2.new(1, 0, 0, 60) })
            local Label = Make("TextLabel", Row, {
                Size = UDim2.new(1, -110, 1, 0),
                Text = Entry[1],
                TextXAlignment = Enum.TextXAlignment.Left,
                TextColor3 = States[Entry[1]] and Theme["Text"] or Theme["Dark Text 1"],
            })
            if Position < 3 then
                Make("Frame", Row, { Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 1), BackgroundTransparency = 0, BackgroundColor3 = Theme["Liner"] })
            end
            local Track, Paint = Switch(Row, UDim2.new(1, 0, 0.5, 0), States[Entry[1]])
            ConnectStep(Track.Activated, function()
                States[Entry[1]] = not States[Entry[1]]
                Paint(States[Entry[1]], Motion.Settle)
                Tween(Label, Motion.Hover, { TextColor3 = States[Entry[1]] and Theme["Text"] or Theme["Dark Text 1"] })
                if States[Entry[1]] then
                    Tick(1)
                end
            end)
            if Entry[2] then
                local Dots = Make("ImageButton", Row, {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -46, 0.5, 0),
                    Size = UDim2.fromOffset(28, 28),
                })
                local DotsIcon = Icon(Dots, Icons.Dots, 18, { ImageColor3 = Theme["Dark Text 1"] })
                OnHover(Dots, function()
                    Tween(DotsIcon, Motion.Hover, { ImageColor3 = Theme["Text"] })
                end, function()
                    Tween(DotsIcon, Motion.Hover, { ImageColor3 = Theme["Dark Text 1"] })
                end)
                ConnectStep(Dots.Activated, function()
                    if Popup and Popup.Name == Entry[1] then
                        ClosePopup()
                        return
                    end
                    OpenPopup(Row, Entry)
                    Popup.Name = Entry[1]
                end)
            end
        end
        if not Instant then
            FadeIn(Rows, Motion.Settle)
        end
    end

    for Position, Tab in DemoTabs do
        local Button = Make("TextButton", Side, { Position = UDim2.fromOffset(6, 12 + (Position - 1) * 56), Size = UDim2.new(1, -12, 0, 50) })
        Buttons[Position] = { Icon = Icon(Button, Tab.Icon, 20, { ImageColor3 = Theme["Dark Icon"] }) }
        ConnectStep(Button.Activated, function()
            Open(Position)
        end)
    end
    Open(1, true)
end

local SearchFeatures = {
    { "Fly", "Main  ›  Movement", Icons.Main },
    { "Speedhack", "Main  ›  Movement", Icons.Main },
    { "NoClip", "Main  ›  Movement", Icons.Main },
    { "Infinite Jump", "Main  ›  Movement", Icons.Main },
    { "Server Hop", "Main  ›  Server Actions", Icons.Main },
    { "Join Lowest", "Main  ›  Server Actions", Icons.Main },
    { "Enable Players ESP", "Players  ›  ESP", Icons.Esp },
    { "Health Bar", "Players  ›  ESP", Icons.Esp },
    { "Fullbright", "World  ›  Removals", Icons.World },
    { "Freecam", "World  ›  Camera", Icons.World },
    { "FOV Changer", "World  ›  Camera", Icons.World },
}

local function CloseHubSearch()
    local Watermark = Hub and Hub.AllPages and Hub.AllPages[1] and Hub.AllPages[1].Window.Watermark
    if Watermark and Watermark.Searching and Watermark.CloseSearch then
        Watermark.CloseSearch()
    end
end

local function BuildSearch(Page)
    local Found = Make("Frame", Page, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 22),
        Size = UDim2.fromOffset(340, 60),
        Visible = false,
    })
    local FoundCard = Panel(Found, "Background", 14, { Size = UDim2.fromScale(1, 1), ClipsDescendants = true })
    local Light = Panel(FoundCard, "Accent", 14, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0.8 })
    local LightFade = Make("UIGradient", Light, {
        Rotation = -90,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(0.5, 0),
            NumberSequenceKeypoint.new(0.62, 1),
            NumberSequenceKeypoint.new(1, 1),
        }),
    })
    local FoundName = Make("TextLabel", FoundCard, { Position = UDim2.fromOffset(18, 0), Size = UDim2.new(1, -90, 1, 0), TextXAlignment = Enum.TextXAlignment.Left })
    Switch(FoundCard, UDim2.new(1, -18, 0.5, 0), false)

    local Pill = Make("TextButton", Page, {
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 16),
        Size = UDim2.fromOffset(OnPhone and 134 or 104, 42),
        BackgroundTransparency = 0,
        BackgroundColor3 = Theme["Element"],
        ClipsDescendants = true,
        ZIndex = 3,
    })
    Round(Pill, 21)
    local PillStroke = Outline(Pill, nil, 1)
    local Dot = Make("Frame", Pill, { Position = UDim2.fromOffset(16, 16), Size = UDim2.fromOffset(10, 10), BackgroundTransparency = 0, BackgroundColor3 = Color3.fromRGB(85, 255, 12) })
    Round(Dot, 5)
    local Name = Make("TextLabel", Pill, { Position = UDim2.fromOffset(36, 0), Size = UDim2.fromOffset(60, 42), Text = "Vanta", TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left })
    local Glass = Icon(Pill, Icons.Search, 15, { Position = OnPhone and UDim2.new(1, -20, 0, 21) or UDim2.fromOffset(22, 21), ImageTransparency = OnPhone and 0 or 1, ImageColor3 = Theme["Soft Text"] })
    local Box = Make("TextBox", Pill, {
        Position = UDim2.fromOffset(42, 0),
        Size = UDim2.new(1, -56, 0, 42),
        PlaceholderText = "Type fly",
        PlaceholderColor3 = Theme["Dark Text 1"],
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTransparency = 1,
        ClearTextOnFocus = false,
        Visible = false,
    })
    local Results = {}
    local Opened, Lines = false, {}

    local Close

    local function Pick(Position)
        local Entry = Results[Position]
        if not Entry then
            return
        end
        Close()
        FoundName.Text = Entry[1]
        Found.Visible = true
        LightFade.Offset = Vector2.new(0, 0.62)
        Found.Position = UDim2.new(0.5, 0, 0.5, ReducedMotion and 22 or 34)
        Tween(Found, Motion.Page, { Position = UDim2.new(0.5, 0, 0.5, 22) })
        Tween(LightFade, ReducedMotion and TweenInfo.new(0) or Motion.Glow, { Offset = Vector2.new(0, -0.62) })
        Tick(2)
    end

    for Position = 1, 3 do
        local Line = Make("TextButton", Pill, {
            Position = UDim2.fromOffset(6, 44 + (Position - 1) * 44),
            Size = UDim2.new(1, -12, 0, 42),
            BackgroundColor3 = Theme["Hovered Element"],
            BackgroundTransparency = Position == 1 and 0 or 1,
            Visible = false,
        })
        Round(Line, 14)
        Lines[Position] = {
            Button = Line,
            Icon = Icon(Line, Icons.Main, 16, { Position = UDim2.new(0, 20, 0.5, 0), ImageColor3 = Theme["Soft Text"] }),
            Title = Make("TextLabel", Line, { RichText = true, Position = UDim2.fromOffset(40, 5), Size = UDim2.new(1, -48, 0, 16), TextXAlignment = Enum.TextXAlignment.Left }),
            Path = Make("TextLabel", Line, { TextSize = 12, TextColor3 = Theme["Soft Text"], Position = UDim2.fromOffset(40, 21), Size = UDim2.new(1, -48, 0, 14), TextXAlignment = Enum.TextXAlignment.Left }),
        }
        ConnectStep(Line.Activated, function()
            Pick(Position)
        end)
        OnHover(Line, function()
            for Other, Entry in Lines do
                Tween(Entry.Button, Motion.Quick, { BackgroundTransparency = Other == Position and 0 or 1 })
            end
        end, function() end)
    end

    local function Resize(Info)
        local Width = Opened and math.clamp(Box.TextBounds.X + 90, 270, 340) or (OnPhone and 134 or 104)
        local Height = 42
        if Opened and Box.Text ~= "" then
            Height += math.max(#Results, 1) * 44 + 4
        end
        Tween(Pill, Info, { Size = UDim2.fromOffset(Width, Height) })
    end

    local function Refresh()
        local Query = Box.Text:lower():gsub("%s+", "")
        table.clear(Results)
        if Query ~= "" then
            for _, Entry in SearchFeatures do
                if #Results < 3 and Entry[1]:lower():gsub("%s+", ""):find(Query, 1, true) then
                    table.insert(Results, Entry)
                end
            end
            Tick(1)
        end
        for Position, Line in Lines do
            local Entry = Results[Position]
            Line.Button.Visible = Entry ~= nil or Position == 1 and Query ~= ""
            Line.Icon.Visible = Entry ~= nil
            Line.Button.BackgroundTransparency = Position == 1 and Entry and 0 or 1
            if Entry then
                local From, To = Entry[1]:lower():find(Box.Text:lower(), 1, true)
                Line.Icon.Image = Entry[3]
                Line.Path.Text = Entry[2]
                Line.Title.Text = From and Entry[1]:sub(1, From - 1) .. '<font color="#' .. Theme["Accent"]:ToHex() .. '">' .. Entry[1]:sub(From, To) .. "</font>" .. Entry[1]:sub(To + 1) or Entry[1]
            else
                Line.Title.Text = "Nothing here"
                Line.Path.Text = "Try fly, esp or server"
            end
        end
        Resize(Motion.Settle)
    end

    local function Open()
        if Opened then
            return
        end
        Opened = true
        Found.Visible = false
        Box.Text = ""
        Box.Visible = true
        Refresh()
        Tween(Dot, Motion.Quick, { BackgroundTransparency = 1 })
        Tween(Name, Motion.Quick, { TextTransparency = 1 })
        Tween(Glass, Motion.Settle, { ImageTransparency = 0, Position = UDim2.fromOffset(22, 21) })
        Tween(Box, Motion.Quick, { TextTransparency = 0 })
        Tween(PillStroke, Motion.Quick, { Transparency = 0 })
        task.spawn(function()
            for _ = 1, 3 do
                RunService.Heartbeat:Wait()
            end
            CloseHubSearch()
            if Opened and Box.Parent then
                Box:CaptureFocus()
            end
        end)
    end

    Close = function()
        if not Opened then
            return
        end
        Opened = false
        Box:ReleaseFocus()
        Tween(Dot, Motion.Settle, { BackgroundTransparency = 0 })
        Tween(Name, Motion.Settle, { TextTransparency = 0 })
        Tween(Glass, Motion.Settle, { ImageTransparency = OnPhone and 0 or 1, Position = OnPhone and UDim2.new(1, -20, 0, 21) or UDim2.fromOffset(22, 21) })
        Tween(PillStroke, Motion.Settle, { Transparency = 1 })
        Box.Visible = false
        Resize(Motion.Settle)
    end

    ConnectStep(Pill.Activated, Open)
    ConnectStep(Box:GetPropertyChangedSignal("Text"), function()
        if Opened then
            Refresh()
        end
    end)
    ConnectStep(Box.FocusLost, function(Enter)
        if Enter and Opened then
            Pick(1)
        end
    end)
    ConnectStep(UserInputService.InputBegan, function(Input)
        local Control = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
        if Input.KeyCode == Enum.KeyCode.K and Control then
            if Opened then
                Close()
            else
                Open()
            end
        elseif Input.KeyCode == Enum.KeyCode.Escape then
            Close()
        end
    end)
end

local function BuildConfigs(Page)
    local Bar = Panel(Page, "Background", 16, {
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 38),
        Size = UDim2.fromOffset(420, 58),
    })
    Icon(Bar, Icons.Configs, 18, { Position = UDim2.new(0, 30, 0.5, 0), ImageColor3 = Theme["Soft Text"] })
    Make("TextLabel", Bar, {
        Position = UDim2.fromOffset(52, 0),
        Size = UDim2.new(1, -170, 1, 0),
        Text = "My settings",
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    local Save = Make("TextButton", Bar, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -11, 0.5, 0),
        Size = UDim2.fromOffset(92, 36),
        BackgroundTransparency = 0,
        BackgroundColor3 = Theme["Element"],
    })
    Round(Save, 11)
    Icon(Save, Icons.Plus, 15, { Position = UDim2.new(0, 22, 0.5, 0) })
    Make("TextLabel", Save, { Position = UDim2.fromOffset(37, 0), Size = UDim2.new(1, -37, 1, 0), Text = "Save", TextXAlignment = Enum.TextXAlignment.Left })
    OnHover(Save, function()
        Tween(Save, Motion.Hover, { BackgroundColor3 = Theme["Hovered Element"] })
    end, function()
        Tween(Save, Motion.Hover, { BackgroundColor3 = Theme["Element"] })
    end)

    local Config
    local function AddConfig()
        if Config then
            return
        end
        local Rest = UDim2.new(0.5, 0, 0, 108)
        Config = Panel(Page, "Background", 16, {
            AnchorPoint = Vector2.new(0.5, 0),
            Position = ReducedMotion and Rest or Rest - UDim2.fromOffset(0, 18),
            Size = UDim2.fromOffset(420, 78),
        })
        Icon(Config, Icons.Play, 16, { Position = UDim2.new(0, 30, 0.5, 0), ImageColor3 = Theme["Soft Text"] })
        Make("TextLabel", Config, { Position = UDim2.fromOffset(52, 20), Size = UDim2.new(1, -120, 0, 18), Text = "My settings", TextXAlignment = Enum.TextXAlignment.Left })
        local Info = Make("TextLabel", Config, { Position = UDim2.fromOffset(52, 41), Size = UDim2.new(1, -120, 0, 16), Text = "Saved just now", TextSize = 12, TextColor3 = Theme["Soft Text"], TextXAlignment = Enum.TextXAlignment.Left })
        local Auto = Make("TextButton", Config, {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -16, 0.5, 0),
            Size = UDim2.fromOffset(42, 42),
            BackgroundTransparency = 0,
            BackgroundColor3 = Theme["Element"],
        })
        Round(Auto, 12)
        local AutoIcon = Icon(Auto, Icons.Autoload, 18, { ImageColor3 = Theme["Soft Text"] })
        local On = false
        ConnectStep(Auto.Activated, function()
            On = not On
            Tween(Auto, Motion.Settle, { BackgroundColor3 = On and Theme["Accent"] or Theme["Element"], BackgroundTransparency = On and 0.8 or 0 })
            Tween(AutoIcon, Motion.Settle, { ImageColor3 = On and Theme["Accent"] or Theme["Soft Text"] })
            Info.Text = On and "Loads by itself every time" or "Saved just now"
            if On then
                Tick(2)
            end
        end)
        FadeIn(Config, Motion.Settle)
        Tween(Config, Motion.Page, { Position = Rest })
        Tick(1)
    end
    ConnectStep(Save.Activated, AddConfig)
end

local function BuildFinish(Page)
    local Disc = Panel(Page, "Accent", 42, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0, 84),
        Size = UDim2.fromOffset(84, 84),
        BackgroundTransparency = 0.82,
    })
    Icon(Disc, Icons.Check, 38, { ImageColor3 = Theme["Accent"] })
    local Grow = Make("UIScale", Disc, { Scale = ReducedMotion and 1 or 0.85 })
    Tween(Grow, Motion.Morph, { Scale = 1 })

    local Copy = Make("TextButton", Page, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0, 176),
        Size = UDim2.fromOffset(230, 40),
        BackgroundTransparency = 0,
        BackgroundColor3 = Theme["Element"],
    })
    Round(Copy, 12)
    Icon(Copy, Icons.Link, 16, { Position = UDim2.new(0, 24, 0.5, 0) })
    local Label = Make("TextLabel", Copy, { Position = UDim2.fromOffset(42, 0), Size = UDim2.new(1, -50, 1, 0), Text = Invite, TextXAlignment = Enum.TextXAlignment.Left })
    OnHover(Copy, function()
        Tween(Copy, Motion.Hover, { BackgroundColor3 = Theme["Hovered Element"] })
    end, function()
        Tween(Copy, Motion.Hover, { BackgroundColor3 = Theme["Element"] })
    end)
    ConnectStep(Copy.Activated, function()
        local Clipboard = setclipboard or toclipboard
        local Copied = Clipboard and pcall(Clipboard, "https://" .. Invite)
        Label.Text = Copied and "Invite copied" or Invite
        task.delay(1.6, function()
            if Label.Parent then
                Label.Text = Invite
            end
        end)
    end)
end

Steps = {
    {
        Title = "Welcome to Vanta",
        Text = "Let's look around before you start. It takes about 30 seconds.",
        Tasks = {},
        Next = "Show me",
        Build = BuildHello,
    },
    {
        Title = "Open and close the menu",
        Text = OnPhone and "Tap the floating Vanta button to hide the menu, tap it again to bring it back." or "Press " .. KeyLabel() .. " to hide the menu, press it again to bring it back.",
        Tasks = { "Hide the menu", "Bring it back" },
        Build = BuildMenu,
    },
    {
        Title = "Turn things on",
        Text = "Pick a tab on the left and flip a switch. The 3 dots hold the extra options.",
        Tasks = { "Flip a switch", "Open the 3 dots" },
        Build = BuildFeatures,
    },
    {
        Title = "Find anything",
        Text = OnPhone and "Tap the search icon at the top of your screen and type what you want." or "Press CTRL + K anywhere and type what you want. It takes you straight there.",
        Tasks = { "Search for something", "Pick a result" },
        Build = BuildSearch,
    },
    {
        Title = "Keep your setup",
        Text = "Save a config, then press the bolt next to it so it loads by itself next time.",
        Tasks = { "Save a config", "Turn on autoload" },
        Build = BuildConfigs,
    },
    {
        Title = "You're ready",
        Text = "If you get stuck, ask in our Discord. Have fun!",
        Tasks = {},
        Next = "Open Vanta",
        Build = BuildFinish,
    },
}

local Bars = {}
for Position in Steps do
    Ticked[Position] = {}
    Bars[Position] = Panel(Segments, "Element", 2, { LayoutOrder = Position, Size = UDim2.fromOffset(16, 4) })
end

local function Show(Position)
    local Direction = Position >= Current and 1 or -1
    local First = Current == 0
    Current = Position
    local Step = Steps[Position]
    ClearStep()

    for _, Old in { StagePage, WordsPage } do
        FadeOut(Old, Motion.Quick)
        for _, Object in Old:GetDescendants() do
            if Object:IsA("GuiButton") then
                Object.Interactable = false
            end
        end
        if not ReducedMotion then
            Tween(Old, Motion.Quick, { Position = UDim2.fromOffset(-14 * Direction, 0) })
        end
        task.delay(Motion.Quick.Time, Old.Destroy, Old)
    end

    local Start = UDim2.fromOffset((First or ReducedMotion) and 0 or 22 * Direction, 0)
    StagePage = Make("Frame", Stage, { Size = UDim2.fromScale(1, 1), Position = Start })
    WordsPage = Make("Frame", Words, { Size = UDim2.fromScale(1, 1), Position = Start })
    Make("TextLabel", WordsPage, {
        Size = UDim2.new(1, 0, 0, 26),
        Text = Step.Title,
        TextSize = 21,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    Make("TextLabel", WordsPage, {
        Position = UDim2.fromOffset(0, 30),
        Size = UDim2.new(1, 0, 0, 20),
        Text = Step.Text,
        TextColor3 = Theme["Soft Text"],
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    BuildChips(WordsPage, Step)
    Step.Build(StagePage)

    for _, New in { StagePage, WordsPage } do
        FadeIn(New, Motion.Page)
        Tween(New, Motion.Page, { Position = UDim2.fromOffset(0, 0) })
    end
    for Index, Bar in Bars do
        Tween(Bar, Motion.Settle, {
            Size = UDim2.fromOffset(Index == Position and 34 or 16, 4),
            BackgroundColor3 = Index <= Position and Theme["Accent"] or Theme["Element"],
        })
    end
    NextButton.Text = Step.Next or "Next"
    BackButton.Text = Position == 1 and "Skip" or "Back"
    PaintNext()
end

local function HubWindow()
    return Hub and type(Hub.AllPages) == "table" and Hub.AllPages[1] and Hub.AllPages[1].Window
end

local function HideHub(Hidden)
    pcall(function()
        Hub.Holder.Instance.Enabled = not Hidden
    end)
end

function Welcome.Destroy()
    if not Gui.Parent then
        return
    end
    Closed = true
    ClearStep()
    for _, Connection in Connections do
        Connection:Disconnect()
    end
    table.clear(Connections)
    HideHub(false)
    Gui:Destroy()
end

function Welcome.Finish()
    if Closed then
        return
    end
    Closed = true
    ClearStep()
    Shade.Modal = false
    FadeOut(Content, Motion.Quick)
    FadeBack(HiddenPill, Motion.Settle)
    Tween(Shade, Motion.Page, { BackgroundTransparency = 1 })
    Tween(CardCorner, Motion.Page, { CornerRadius = UDim.new(0, 22) })
    Tween(Card, Motion.Morph, {
        Size = UDim2.fromOffset(PillSize.X, PillSize.Y),
        Position = UDim2.new(0.5, 0, 0, 15 + PillSize.Y / 2 * CardScale.Scale),
    })
    task.wait(0.5)
    HideHub(false)
    local Window = HubWindow()
    if Window and not Window.IsOpen then
        pcall(Window.SetOpen, Window, true)
    end
    FadeOut(Card, Motion.Settle)
    task.wait(Motion.Settle.Time)
    if type(Welcome.Done) == "function" then
        task.spawn(Welcome.Done)
    end
    Welcome.Destroy()
end

local function Fit()
    local Screen = Gui.AbsoluteSize
    CardScale.Scale = math.clamp(math.min((Screen.X - 24) / CardSize.X, (Screen.Y - 24) / CardSize.Y), 0.4, 1)
end

local function GoNext()
    if Closed or Current == 0 then
        return
    end
    if Current == #Steps then
        Welcome.Finish()
    else
        Show(Current + 1)
    end
end

local function GoBack()
    if Closed or Current == 0 then
        return
    end
    if Current == 1 then
        Welcome.Finish()
    else
        Show(Current - 1)
    end
end

Connect(NextButton.Activated, GoNext)
Connect(BackButton.Activated, GoBack)
Connect(NextButton.MouseEnter, function()
    NextHovered = true
    PaintNext()
end)
Connect(NextButton.MouseLeave, function()
    NextHovered = false
    PaintNext()
end)
Connect(BackButton.MouseEnter, function()
    Tween(BackButton, Motion.Hover, { TextColor3 = Theme["Text"] })
end)
Connect(BackButton.MouseLeave, function()
    Tween(BackButton, Motion.Hover, { TextColor3 = Theme["Soft Text"] })
end)
Connect(Gui:GetPropertyChangedSignal("AbsoluteSize"), Fit)
Connect(UserInputService.InputBegan, function(Input)
    if UserInputService:GetFocusedTextBox() then
        return
    end
    if Input.KeyCode == Enum.KeyCode.Right then
        GoNext()
    elseif Input.KeyCode == Enum.KeyCode.Left and Current > 1 then
        GoBack()
    end
end)

function Welcome.Start()
    Fit()
    HideHub(true)
    Tween(Shade, Motion.Page, { BackgroundTransparency = 0.45 })
    FadeIn(Card, Motion.Settle)
    task.wait(ReducedMotion and 0.2 or 0.7)
    if Closed then
        return
    end
    HiddenPill = FadeOut(PillText, Motion.Quick)
    Tween(CardCorner, Motion.Morph, { CornerRadius = UDim.new(0, 30) })
    Tween(Card, Motion.Morph, { Size = UDim2.fromOffset(CardSize.X, CardSize.Y) })
    task.wait(0.14)
    if Closed then
        return
    end
    Content.Visible = true
    Show(1)
    FadeIn(Content, Motion.Page)
end

Environment.VantaWelcome = Welcome
task.spawn(Welcome.Start)

return Welcome
