local Environment = getgenv and getgenv() or _G

if Environment.VantaWelcome and Environment.VantaWelcome.Destroy then
    Environment.VantaWelcome.Destroy()
end

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")

local Hub = type(Environment.Library) == "table" and Environment.Library or nil
local OnPhone = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

local Icons = {
    Glow = "rbxassetid://97200190214791",
    Logo = "rbxassetid://81021255636553",
    Main = "rbxassetid://88960050838348",
    Esp = "rbxassetid://113295983123588",
    World = "rbxassetid://99815294395395",
    Farm = "rbxassetid://86283958664356",
    Configs = "rbxassetid://87358885049469",
    Search = "rbxassetid://137050946252766",
    Resize = "rbxassetid://114282908657353",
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
local In, Out, InOut = Enum.EasingDirection.In, Enum.EasingDirection.Out, Enum.EasingDirection.InOut

local Motion = {
    Hover = TweenInfo.new(0.18, Quad, Out),
    Quick = TweenInfo.new(0.16, Quad, Out),
    Settle = TweenInfo.new(0.32, Quint, Out),
    Fade = TweenInfo.new(0.4, Sine, Out),
    Stamp = TweenInfo.new(0.26, Quad, In),
    Glow = TweenInfo.new(0.7, Sine, InOut),
}

local ReducedMotion = false
pcall(function()
    ReducedMotion = GuiService.ReducedMotionEnabled
end)

local CardSize = Vector2.new(600, 366)
local PillSize = Vector2.new(196, 45)
local GlowRoom = 31

local Welcome = {}
local Connections = {}
local Closed = false
local Current = 1

local function Connect(Signal, Callback)
    local Connection = Signal:Connect(Callback)
    table.insert(Connections, Connection)
    return Connection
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
    EachFade(Root, function(Object, Property)
        Tween(Object, Info, { [Property] = 1 })
    end)
end

local function Remember(Root)
    local Rests = {}
    EachFade(Root, function(Object, Property, Rest)
        table.insert(Rests, { Object, Property, Rest })
    end)
    return function(Info)
        for _, Entry in Rests do
            Entry[1][Entry[2]] = 1
            Tween(Entry[1], Info, { [Entry[2]] = Entry[3] })
        end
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

local function Spring(Value, Speed, Damping)
    return { Value = Value, Goal = Value, Velocity = 0, Speed = Speed, Damping = Damping }
end

local function MoveSpring(Target, Goal, Speed, Damping)
    Target.Goal = Goal
    Target.Speed = Speed or Target.Speed
    Target.Damping = Damping or Target.Damping
    if ReducedMotion then
        Target.Value = Goal
        Target.Velocity = 0
    end
end

local function StepSpring(Target, Delta)
    local Steps = math.max(1, math.ceil(Delta * 240))
    local Slice = Delta / Steps
    for _ = 1, Steps do
        local Force = (Target.Goal - Target.Value) * Target.Speed ^ 2 - Target.Velocity * 2 * Target.Damping * Target.Speed
        Target.Velocity += Force * Slice
        Target.Value += Target.Velocity * Slice
    end
end

local Shape = {
    Width = Spring(PillSize.X, 18, 0.7),
    Height = Spring(PillSize.Y, 18, 0.7),
    Lift = Spring(0, 12, 1),
    Scale = Spring(1, 14, 1),
    Page = Spring(0, 13, 0.92),
}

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

local Root = Make("Frame", Gui, {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Visible = false,
})
local RootScale = Make("UIScale", Root, {})
local StampScale = Make("NumberValue", nil, { Value = 1 })

local Glow = Make("ImageLabel", Root, {
    Position = UDim2.fromOffset(-GlowRoom, -GlowRoom),
    Size = UDim2.new(1, GlowRoom * 2, 1, GlowRoom * 2),
    Image = Icons.Glow,
    ImageColor3 = Theme["Accent"],
    ImageTransparency = 1,
    ScaleType = Enum.ScaleType.Slice,
    SliceCenter = Rect.new(99, 99, 101, 101),
    SliceScale = 0.5,
})

local Card = Panel(Root, "Inline", 22, {
    Size = UDim2.fromScale(1, 1),
    ClipsDescendants = true,
    Active = true,
    ZIndex = 2,
})
local CardCorner = Card:FindFirstChildOfClass("UICorner")
local CardStroke = Outline(Card)

local function PillLabel(Text, Width)
    local Holder = Make("Frame", Card, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(Width, PillSize.Y),
        Visible = false,
    })
    Round(Make("Frame", Holder, {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.fromOffset(15, 22),
        Size = UDim2.fromOffset(10, 10),
        BackgroundTransparency = 0,
        BackgroundColor3 = Color3.fromRGB(85, 255, 12),
    }), 5)
    Make("TextLabel", Holder, {
        Position = UDim2.fromOffset(35, 13),
        Size = UDim2.new(1, -35, 0, 15),
        Text = Text,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    return Holder
end

local HelloPill = PillLabel("Welcome to Vanta", PillSize.X)

local Content = Make("Frame", Card, {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(CardSize.X, CardSize.Y),
    Visible = false,
})
local ContentScale = Make("UIScale", Content, {})

local View = Make("Frame", Content, {
    Position = UDim2.fromOffset(14, 14),
    Size = UDim2.new(1, -28, 0, 288),
    ClipsDescendants = true,
})
local Track = Make("Frame", View, {
    Size = UDim2.fromScale(1, 1),
})

local function AddPage(Index, Title, Text)
    local Page = Make("Frame", Track, {
        Position = UDim2.new(Index - 1, (Index - 1) * 24, 0, 0),
        Size = UDim2.fromScale(1, 1),
    })
    local Stage = Panel(Page, "Inline", 20, {
        Size = UDim2.new(1, 0, 0, 220),
        ClipsDescendants = true,
    })
    Make("TextLabel", Page, {
        Position = UDim2.fromOffset(14, 236),
        Size = UDim2.new(1, -28, 0, 26),
        Text = Title,
        TextSize = 21,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    Make("TextLabel", Page, {
        Position = UDim2.fromOffset(14, 265),
        Size = UDim2.new(1, -28, 0, 20),
        Text = Text,
        TextColor3 = Theme["Soft Text"],
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    return Stage
end

local Segments = Make("Frame", Content, {
    AnchorPoint = Vector2.new(0, 0.5),
    Position = UDim2.new(0, 28, 1, -33),
    Size = UDim2.fromOffset(80, 4),
})
Make("UIListLayout", Segments, {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
})
local Bars = {}
for Index = 1, 3 do
    Bars[Index] = Panel(Segments, Index == 1 and "Accent" or "Element", 2, {
        LayoutOrder = Index,
        Size = UDim2.fromOffset(Index == 1 and 30 or 14, 4),
    })
end

local AccentIsBright = Theme["Accent"].R * 0.299 + Theme["Accent"].G * 0.587 + Theme["Accent"].B * 0.114 > 0.55
local OnAccent = AccentIsBright and Color3.fromRGB(22, 22, 28) or Theme["Text"]

local function FooterButton(Text, Width, Offset, Filled)
    local Button = Make("TextButton", Content, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, Offset, 1, -33),
        Size = UDim2.fromOffset(Width, 38),
        BackgroundTransparency = Filled and 0 or 1,
        BackgroundColor3 = Theme["Accent"],
        ClipsDescendants = true,
    })
    Round(Button, 12)
    local Press = Make("UIScale", Button, {})
    local Rest = Filled and OnAccent or Theme["Soft Text"]
    local Hovered = Filled and OnAccent or Theme["Text"]
    local Label

    local function AddLabel(Name, Shift)
        return Make("TextLabel", Button, {
            Position = UDim2.fromOffset(Shift, 0),
            Size = UDim2.fromScale(1, 1),
            Text = Name,
            TextColor3 = Rest,
            TextTransparency = Shift == 0 and 0 or 1,
        })
    end
    Label = AddLabel(Text, 0)

    local function Change(Name, NewWidth, NewOffset, Direction)
        Tween(Button, Motion.Settle, { Size = UDim2.fromOffset(NewWidth, 38), Position = UDim2.new(1, NewOffset, 1, -33) })
        if Label.Text == Name then
            return
        end
        local Old = Label
        Label = AddLabel(Name, 26 * Direction)
        Tween(Old, Motion.Settle, { Position = UDim2.fromOffset(-26 * Direction, 0), TextTransparency = 1 })
        Tween(Label, Motion.Settle, { Position = UDim2.fromOffset(0, 0), TextTransparency = 0 })
        task.delay(Motion.Settle.Time, Old.Destroy, Old)
    end

    Connect(Button.MouseEnter, function()
        Tween(Button, Motion.Hover, { BackgroundColor3 = Theme["Accent"]:Lerp(Color3.new(1, 1, 1), 0.14) })
        Tween(Label, Motion.Hover, { TextColor3 = Hovered })
    end)
    Connect(Button.MouseLeave, function()
        Tween(Button, Motion.Hover, { BackgroundColor3 = Theme["Accent"] })
        Tween(Label, Motion.Hover, { TextColor3 = Rest })
        Tween(Press, Motion.Settle, { Scale = 1 })
    end)
    Connect(Button.InputBegan, function(Input)
        if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
            Tween(Press, Motion.Quick, { Scale = 0.96 })
        end
    end)
    Connect(Button.InputEnded, function()
        Tween(Press, Motion.Settle, { Scale = 1 })
    end)
    return Button, Change
end

local NextButton, ChangeNext = FooterButton("Next", 116, -14, true)
local BackButton, ChangeBack = FooterButton("Skip", 74, -138)

local function OffSwitch(Parent, Position)
    local Track = Panel(Parent, "Element", 11, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = Position,
        Size = UDim2.fromOffset(38, 22),
    })
    Panel(Track, "Dark Text 1", 8, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 11, 0.5, 0),
        Size = UDim2.fromOffset(16, 16),
    })
end

local TabIcons = {}

local function BuildHello(Stage)
    local Badge = Icon(Stage, Icons.Logo, 76, {
        Position = UDim2.new(0.5, 0, 0, 80),
        ScaleType = Enum.ScaleType.Fit,
    })
    local Tabs = {
        { "Main", Icons.Main },
        { "ESP", Icons.Esp },
        { "World", Icons.World },
        { "Auto Farm", Icons.Farm },
        { "Configs", Icons.Configs },
    }
    for Position, Tab in Tabs do
        local Holder = Make("Frame", Stage, {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, (Position - 3) * 92, 0, 164),
            Size = UDim2.fromOffset(84, 60),
        })
        Icon(Holder, Tab[2], 20, {
            Position = UDim2.new(0.5, 0, 0, 16),
            ImageColor3 = Theme["Soft Text"],
        })
        Make("TextLabel", Holder, {
            Position = UDim2.fromOffset(0, 34),
            Size = UDim2.new(1, 0, 0, 16),
            Text = Tab[1],
            TextSize = 12,
            TextColor3 = Theme["Dark Text 1"],
        })
        TabIcons[Position] = Holder
    end
    return Badge
end

local function Loop(Stage, PlayOnce)
    local Token = 0

    local function Stop()
        Token += 1
    end

    local function Play()
        Token += 1
        local Mine = Token
        local function Pause(Time)
            task.wait(Time)
            if Mine ~= Token or not Stage.Parent then
                coroutine.yield()
            end
        end
        task.spawn(function()
            while true do
                PlayOnce(Pause)
            end
        end)
    end

    return Play, Stop
end

local function BuildLayout(Stage)
    local Slim, Open = 46, 124
    local Small, Big = Vector2.new(316, 158), Vector2.new(376, 184)
    local Corner = UDim2.new(0.5, -188, 0, 18)
    local Glide = TweenInfo.new(ReducedMotion and 0 or 0.9, Quint, InOut)

    local Menu = Panel(Stage, "Background", 18, {
        Position = Corner,
        Size = UDim2.fromOffset(Small.X, Small.Y),
        ClipsDescendants = true,
    })
    local Edge = Outline(Menu)
    local EdgeColor = Edge.Color
    local Side = Panel(Menu, "Tab Background", 13, {
        Position = UDim2.fromOffset(9, 9),
        Size = UDim2.new(0, Slim, 1, -18),
        ClipsDescendants = true,
    })
    local Marker = Panel(Side, "Accent", 2, {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0, 22),
        Size = UDim2.fromOffset(3, 12),
    })
    Marker.ZIndex = 2

    local Names = {}
    for Position, Tab in { { "Main", Icons.Main }, { "ESP", Icons.Esp }, { "World", Icons.World }, { "Farms", Icons.Farm }, { "Configs", Icons.Configs } } do
        local Y = 22 + (Position - 1) * 24
        Icon(Side, Tab[2], 14, {
            Position = UDim2.fromOffset(Slim / 2, Y),
            ImageColor3 = Position == 1 and Theme["Text"] or Theme["Soft Text"],
        })
        Names[Position] = Make("TextLabel", Side, {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.fromOffset(Slim - 2, Y),
            Size = UDim2.fromOffset(70, 16),
            Text = Tab[1],
            TextSize = 12,
            TextColor3 = Position == 1 and Theme["Text"] or Theme["Soft Text"],
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTransparency = 1,
        })
    end

    local Body = Make("Frame", Menu, {
        Position = UDim2.fromOffset(Slim + 20, 9),
        Size = UDim2.new(1, -Slim - 29, 1, -18),
    })
    for Column = 0, 1 do
        for Row = 0, 1 do
            local Box = Panel(Body, "Inline", 11, {
                Position = UDim2.new(Column * 0.5, Column * 4, Row * 0.5, Row * 4),
                Size = UDim2.new(0.5, -4, 0.5, -4),
            })
            for Line = 0, 1 do
                Panel(Box, "Element", 3, {
                    Position = UDim2.new(0, 12, 0, 15 + Line * 18),
                    Size = UDim2.new(Line == 0 and 0.45 or 0.3, 0, 0, 6),
                })
                Panel(Box, Line == Row and Column == 0 and "Accent" or "Element", 5, {
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, -12, 0, 13 + Line * 18),
                    Size = UDim2.fromOffset(18, 10),
                })
            end
        end
    end

    local Line = Panel(Menu, "Dark Text 1", 2, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, Slim + 14, 0.5, 0),
        Size = UDim2.fromOffset(3, 30),
        BackgroundTransparency = 1,
        ZIndex = 3,
    })

    local PointerSize = OnPhone and 26 or 58
    local Pointer = Make("ImageLabel", Stage, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(PointerSize, PointerSize),
        Image = OnPhone and "" or "rbxasset://textures/Cursors/KeyboardMouse/ArrowFarCursor.png",
        ImageTransparency = 1,
        BackgroundColor3 = Theme["Text"],
        ZIndex = 6,
    })
    Round(Pointer, 13)
    local PointerScale = Make("UIScale", Pointer, {})
    local Arrows = Icon(Pointer, Icons.Resize, 34, {
        Position = UDim2.fromScale(0.5, 0.5),
        ImageTransparency = 1,
        ZIndex = 7,
    })
    local ArrowsScale = Make("UIScale", Arrows, { Scale = 0.5 })

    local function ShowPointer(Shown)
        Tween(Pointer, Motion.Quick, {
            [OnPhone and "BackgroundTransparency" or "ImageTransparency"] = Shown and (OnPhone and 0.45 or 0) or 1,
        })
    end

    local function ShowArrows(Angle)
        if OnPhone then
            return
        end
        Arrows.Rotation = Angle or Arrows.Rotation
        Tween(Pointer, Motion.Quick, { ImageTransparency = Angle and 1 or 0 })
        Tween(Arrows, Motion.Quick, { ImageTransparency = Angle and 0 or 1 })
        Tween(ArrowsScale, Motion.Settle, { Scale = Angle and 1 or 0.5 })
    end

    local function Press(Down)
        Tween(PointerScale, Motion.Quick, { Scale = Down and 0.84 or 1 })
    end

    local function At(X, Y)
        return Corner + UDim2.fromOffset(X, Y)
    end

    local function Slide(Width)
        local Shown = Width > Slim
        Tween(Side, Glide, { Size = UDim2.new(0, Width, 1, -18) })
        Tween(Body, Glide, { Position = UDim2.fromOffset(Width + 20, 9), Size = UDim2.new(1, -Width - 29, 1, -18) })
        Tween(Line, Glide, { Position = UDim2.new(0, Width + 14, 0.5, 0) })
        for Position, Name in Names do
            Tween(Name, TweenInfo.new(0.35, Sine, Out, 0, false, Shown and 0.3 + Position * 0.03 or 0), { TextTransparency = Shown and 0 or 1 })
        end
    end

    return Loop(Stage, function(Pause)
        ShowPointer(false)
        Tween(Arrows, Motion.Quick, { ImageTransparency = 1 })
        Tween(Line, Motion.Quick, { BackgroundTransparency = 1, Size = UDim2.fromOffset(3, 30) })
        Press(false)
        Slide(Slim)
        Tween(Menu, Glide, { Size = UDim2.fromOffset(Small.X, Small.Y) })
        Pause(1.1)

        Pointer.Position = At(Small.X - 60, Small.Y - 30)
        ShowPointer(true)
        Pause(0.25)
        Tween(Pointer, TweenInfo.new(ReducedMotion and 0 or 0.6, Quint, InOut), { Position = At(Slim + 14, Small.Y / 2) })
        Pause(0.5)
        ShowArrows(0)
        Tween(Line, Motion.Settle, { BackgroundTransparency = 0.3, Size = UDim2.new(0, 3, 1, -50) })
        Pause(0.55)
        Press(true)
        Tween(Line, Motion.Quick, { BackgroundTransparency = 0, BackgroundColor3 = Theme["Accent"] })
        Pause(0.2)
        Slide(Open)
        Tween(Pointer, Glide, { Position = At(Open + 14, Small.Y / 2) })
        Pause(1.1)
        Press(false)
        Tween(Line, Motion.Settle, { BackgroundColor3 = Theme["Dark Text 1"] })
        Pause(0.7)

        ShowArrows(nil)
        Tween(Line, Motion.Quick, { BackgroundTransparency = 1, Size = UDim2.fromOffset(3, 30) })
        Tween(Pointer, TweenInfo.new(ReducedMotion and 0 or 0.7, Quint, InOut), { Position = At(Small.X - 5, Small.Y - 5) })
        Pause(0.65)
        ShowArrows(45)
        Pause(0.5)
        Press(true)
        Tween(Edge, Motion.Quick, { Color = Theme["Accent"] })
        Pause(0.2)
        Tween(Menu, Glide, { Size = UDim2.fromOffset(Big.X, Big.Y) })
        Tween(Pointer, Glide, { Position = At(Big.X - 5, Big.Y - 5) })
        Pause(1.1)
        Press(false)
        Tween(Edge, Motion.Settle, { Color = EdgeColor })
        Pause(1.4)
    end)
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

local function BuildSearch(Stage)
    local ClosedWidth = OnPhone and 134 or 104
    local GlassRest = OnPhone and UDim2.new(1, -20, 0, 21) or UDim2.fromOffset(22, 21)

    local Row = Panel(Stage, "Background", 14, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 22),
        Size = UDim2.fromOffset(340, 60),
        ClipsDescendants = true,
        Visible = false,
    })
    local Light = Panel(Row, "Accent", 14, {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 0.8,
    })
    local LightFade = Make("UIGradient", Light, {
        Rotation = -90,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(0.5, 0),
            NumberSequenceKeypoint.new(0.62, 1),
            NumberSequenceKeypoint.new(1, 1),
        }),
    })
    Make("TextLabel", Row, {
        Position = UDim2.fromOffset(18, 0),
        Size = UDim2.new(1, -90, 1, 0),
        Text = "Fly",
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    OffSwitch(Row, UDim2.new(1, -18, 0.5, 0))
    local ShowRow = Remember(Row)

    local Keys = {}
    if not OnPhone then
        for Index, Entry in { { "CTRL", 84, -36 }, { "K", 60, 44 } } do
            local Key = Panel(Stage, "Element", 15, {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, Entry[3], 0.5, 26),
                Size = UDim2.fromOffset(Entry[2], 56),
                BackgroundTransparency = 1,
            })
            Keys[Index] = {
                Frame = Key,
                Scale = Make("UIScale", Key, {}),
                Stroke = Outline(Key, nil, 1),
                Label = Make("TextLabel", Key, {
                    Size = UDim2.fromScale(1, 1),
                    Text = Entry[1],
                    TextSize = 17,
                    TextTransparency = 1,
                }),
            }
        end
    end

    local Pill = Panel(Stage, "Element", 21, {
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 16),
        Size = UDim2.fromOffset(ClosedWidth, 42),
        ClipsDescendants = true,
        ZIndex = 3,
    })
    local PillStroke = Outline(Pill, nil, 1)
    local Dot = Make("Frame", Pill, {
        Position = UDim2.fromOffset(16, 16),
        Size = UDim2.fromOffset(10, 10),
        BackgroundTransparency = 0,
        BackgroundColor3 = Color3.fromRGB(85, 255, 12),
    })
    Round(Dot, 5)
    local Name = Make("TextLabel", Pill, {
        Position = UDim2.fromOffset(36, 0),
        Size = UDim2.fromOffset(60, 42),
        Text = "Vanta",
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
    local Glass = Icon(Pill, Icons.Search, 15, {
        Position = GlassRest,
        ImageTransparency = OnPhone and 0 or 1,
        ImageColor3 = Theme["Soft Text"],
    })
    local Typed = Make("TextLabel", Pill, {
        Position = UDim2.fromOffset(42, 0),
        Size = UDim2.new(1, -56, 0, 42),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTransparency = 1,
    })
    local Caret = Make("Frame", Pill, {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.fromOffset(43, 21),
        Size = UDim2.fromOffset(2, 17),
        BackgroundColor3 = Theme["Accent"],
    })

    local Lines = {}
    for Position = 1, 3 do
        local Line = Panel(Pill, "Hovered Element", 14, {
            Position = UDim2.fromOffset(6, 44 + (Position - 1) * 44),
            Size = UDim2.new(1, -12, 0, 42),
            BackgroundTransparency = Position == 1 and 0 or 1,
            Visible = false,
        })
        Lines[Position] = {
            Frame = Line,
            Icon = Icon(Line, Icons.Main, 16, {
                Position = UDim2.new(0, 20, 0.5, 0),
                ImageColor3 = Theme["Soft Text"],
            }),
            Title = Make("TextLabel", Line, {
                RichText = true,
                Position = UDim2.fromOffset(40, 5),
                Size = UDim2.new(1, -48, 0, 16),
                TextXAlignment = Enum.TextXAlignment.Left,
            }),
            Path = Make("TextLabel", Line, {
                TextSize = 12,
                TextColor3 = Theme["Soft Text"],
                Position = UDim2.fromOffset(40, 21),
                Size = UDim2.new(1, -48, 0, 14),
                TextXAlignment = Enum.TextXAlignment.Left,
            }),
            Show = Remember(Line),
        }
    end

    local PointerStart = UDim2.new(0.5, 190, 0, 196)
    local Pointer = Make("ImageLabel", Stage, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = PointerStart,
        Size = UDim2.fromOffset(OnPhone and 26 or 58, OnPhone and 26 or 58),
        Image = OnPhone and "" or "rbxasset://textures/Cursors/KeyboardMouse/ArrowFarCursor.png",
        ImageTransparency = 1,
        BackgroundColor3 = Theme["Text"],
        ZIndex = 6,
    })
    Round(Pointer, 13)
    local PointerScale = Make("UIScale", Pointer, {})

    local function ShowPointer(Shown)
        Tween(Pointer, Motion.Quick, {
            [OnPhone and "BackgroundTransparency" or "ImageTransparency"] = Shown and (OnPhone and 0.45 or 0) or 1,
        })
    end

    local function ShowKeys(Shown)
        for _, Key in Keys do
            Tween(Key.Frame, Motion.Settle, { BackgroundTransparency = Shown and 0 or 1 })
            Tween(Key.Stroke, Motion.Settle, { Transparency = Shown and 0 or 1 })
            Tween(Key.Label, Motion.Settle, { TextTransparency = Shown and 0 or 1 })
        end
    end

    local function HoldKey(Key, Down)
        Tween(Key.Scale, Motion.Quick, { Scale = Down and 0.92 or 1 })
        Tween(Key.Frame, Motion.Quick, { BackgroundColor3 = Down and Theme["Accent"] or Theme["Element"] })
        Tween(Key.Label, Motion.Quick, { TextColor3 = Down and OnAccent or Theme["Text"] })
    end

    local function Type(Text)
        Typed.Text = Text
        Tween(Caret, Motion.Quick, { Position = UDim2.fromOffset(44 + Typed.TextBounds.X / RootScale.Scale, 21) })
        local Found = 0
        for _, Entry in Text ~= "" and SearchFeatures or {} do
            local From, To = Entry[1]:lower():find(Text, 1, true)
            if From and Found < 3 then
                Found += 1
                local Line = Lines[Found]
                Line.Icon.Image = Entry[3]
                Line.Path.Text = Entry[2]
                Line.Title.Text = Entry[1]:sub(1, From - 1) .. '<font color="#' .. Theme["Accent"]:ToHex() .. '">' .. Entry[1]:sub(From, To) .. "</font>" .. Entry[1]:sub(To + 1)
                if not Line.Frame.Visible then
                    Line.Frame.Visible = true
                    Line.Show(Motion.Settle)
                end
            end
        end
        for Position = Found + 1, 3 do
            Lines[Position].Frame.Visible = false
        end
        Tween(Pill, Motion.Settle, { Size = UDim2.fromOffset(290, Found > 0 and 46 + Found * 44 or 42) })
    end

    local function OpenPill()
        Type("")
        Tween(Dot, Motion.Quick, { BackgroundTransparency = 1 })
        Tween(Name, Motion.Quick, { TextTransparency = 1 })
        Tween(Glass, Motion.Settle, { ImageTransparency = 0, Position = UDim2.fromOffset(22, 21) })
        Tween(Typed, Motion.Quick, { TextTransparency = 0 })
        Tween(Caret, Motion.Quick, { BackgroundTransparency = 0 })
        Tween(PillStroke, Motion.Settle, { Transparency = 0 })
    end

    local function ClosePill()
        Tween(Dot, Motion.Settle, { BackgroundTransparency = 0 })
        Tween(Name, Motion.Settle, { TextTransparency = 0 })
        Tween(Glass, Motion.Settle, { ImageTransparency = OnPhone and 0 or 1, Position = GlassRest })
        Tween(Typed, Motion.Quick, { TextTransparency = 1 })
        Tween(Caret, Motion.Quick, { BackgroundTransparency = 1 })
        Tween(PillStroke, Motion.Settle, { Transparency = 1 })
        Tween(Pill, Motion.Settle, { Size = UDim2.fromOffset(ClosedWidth, 42) })
    end

    local function Click()
        Tween(PointerScale, Motion.Quick, { Scale = 0.8 })
        task.wait(0.13)
        Tween(PointerScale, Motion.Settle, { Scale = 1 })
    end

    local function MovePointer(Position)
        Tween(Pointer, TweenInfo.new(ReducedMotion and 0 or 0.6, Quint, InOut), { Position = Position })
    end

    local function Rewind()
        ShowPointer(false)
        ShowKeys(false)
        ClosePill()
        for _, Key in Keys do
            HoldKey(Key, false)
        end
        Row.Visible = false
        PointerScale.Scale = 1
    end

    local function PlayOnce(Pause)
        Rewind()
        Pause(0.5)
        Pointer.Position = PointerStart
        if OnPhone then
            ShowPointer(true)
            MovePointer(UDim2.new(0.5, ClosedWidth / 2 - 20, 0, 38))
            Pause(0.75)
            Click()
            ShowPointer(false)
        else
            ShowKeys(true)
            Pause(0.7)
            HoldKey(Keys[1], true)
            Pause(0.22)
            HoldKey(Keys[2], true)
            Pause(0.28)
            HoldKey(Keys[1], false)
            HoldKey(Keys[2], false)
            ShowKeys(false)
        end
        OpenPill()
        Pause(0.7)
        for Length = 1, 3 do
            Type(("fly"):sub(1, Length))
            Pause(0.32)
        end
        Pause(0.35)
        Pointer.Position = PointerStart
        ShowPointer(true)
        MovePointer(UDim2.new(0.5, 20, 0, 84))
        Pause(0.8)
        Click()
        Pause(0.08)
        ShowPointer(false)
        ClosePill()
        LightFade.Offset = Vector2.new(0, 0.62)
        Row.Position = UDim2.new(0.5, 0, 0.5, ReducedMotion and 22 or 36)
        Row.Visible = true
        ShowRow(Motion.Settle)
        Tween(Row, Motion.Settle, { Position = UDim2.new(0.5, 0, 0.5, 22) })
        Tween(LightFade, Motion.Glow, { Offset = Vector2.new(0, -0.62) })
        Pause(2.4)
        FadeOut(Row, Motion.Settle)
        Pause(0.4)
    end

    return Loop(Stage, PlayOnce)
end

local HelloText = OnPhone and "Tap the floating Vanta button to open and close the menu." or "Press " .. KeyLabel() .. " to open and close the menu whenever you want."
local LayoutText = "Drag the line to show the tab names, drag the corner to make the menu bigger."
local SearchText = OnPhone and "Tap the search icon at the top and type what you want." or "Press CTRL + K and type what you want. It takes you straight there."

local Badge = BuildHello(AddPage(1, "Welcome to Vanta", HelloText))
local Shows = {}
for Index, Entry in { [2] = { BuildLayout, "Make it fit you", LayoutText }, [3] = { BuildSearch, "Find anything", SearchText } } do
    local Play, Stop = Entry[1](AddPage(Index, Entry[2], Entry[3]))
    Shows[Index] = { Play = Play, Stop = Stop }
end

local function StopShows()
    for _, Show in Shows do
        Show.Stop()
    end
end

local function HubWindow()
    return Hub and type(Hub.AllPages) == "table" and Hub.AllPages[1] and Hub.AllPages[1].Window
end

local function HideHub(Hidden)
    pcall(function()
        Hub.Holder.Instance.Enabled = not Hidden
    end)
end

local function Fit()
    local Screen = Gui.AbsoluteSize
    return math.clamp(math.min((Screen.X - 24) / CardSize.X, (Screen.Y - 24) / CardSize.Y), 0.4, 1)
end

local function Draw()
    local Screen = Gui.AbsoluteSize
    if Screen.X <= 0 then
        return
    end
    local Width, Height = math.max(Shape.Width.Value, 20), math.max(Shape.Height.Value, 20)
    Root.Size = UDim2.fromScale(Width / Screen.X, Height / Screen.Y)
    Root.Position = UDim2.fromScale(0.5, 0.5 + Shape.Lift.Value / Screen.Y)
    RootScale.Scale = Shape.Scale.Value * StampScale.Value
    local Grown = math.clamp((Height - PillSize.Y) / (CardSize.Y - PillSize.Y), 0, 1)
    CardCorner.CornerRadius = UDim.new(0, math.min(22 + 8 * Grown, Height / 2))
    Card.BackgroundColor3 = Theme["Inline"]:Lerp(Theme["Background"], Grown)
    Track.Position = UDim2.new(-Shape.Page.Value, -Shape.Page.Value * 24, 0, 0)
end

local function Settled(Names)
    for _, Name in Names do
        local Target = Shape[Name]
        if math.abs(Target.Goal - Target.Value) > 0.4 or math.abs(Target.Velocity) > 6 then
            return false
        end
    end
    return true
end

local function WaitSettled(Names, Longest)
    local Deadline = os.clock() + Longest
    while not Settled(Names) and os.clock() < Deadline do
        RunService.RenderStepped:Wait()
    end
end

local function WaitForSmoothFrames()
    pcall(function()
        task.spawn(function()
            game:GetService("ContentProvider"):PreloadAsync({ Glow, Badge })
        end)
    end)
    local Good, Deadline = 0, os.clock() + 1.5
    while Good < 12 and os.clock() < Deadline do
        Good = RunService.RenderStepped:Wait() < 1 / 40 and Good + 1 or 0
    end
end

local function Go(Index)
    if Closed or Index == Current or Index < 1 or Index > 3 then
        return
    end
    local Direction = Index > Current and 1 or -1
    Current = Index
    StopShows()
    if Shows[Index] then
        Shows[Index].Play()
    end
    MoveSpring(Shape.Page, Index - 1)
    ChangeNext(Index == 3 and "Open Vanta" or "Next", Index == 3 and 132 or 116, -14, Direction)
    ChangeBack(Index > 1 and "Back" or "Skip", 74, Index == 3 and -154 or -138, Direction)
    for Position, Bar in Bars do
        Tween(Bar, Motion.Settle, {
            Size = UDim2.fromOffset(Position == Index and 30 or 14, 4),
            BackgroundColor3 = Position <= Index and Theme["Accent"] or Theme["Element"],
        })
    end
end

function Welcome.Destroy()
    if not Gui.Parent then
        return
    end
    StopShows()
    Closed = true
    for _, Connection in Connections do
        Connection:Disconnect()
    end
    table.clear(Connections)
    HideHub(false)
    Gui:Destroy()
    StampScale:Destroy()
    if Environment.VantaWelcome == Welcome then
        Environment.VantaWelcome = nil
    end
end

local function ShowHubWindow(Window)
    local Watermark = Window.Watermark
    local Status = Watermark.Status
    Watermark.Items.Watermark.Instance.Visible = false
    Watermark.Status = function() end
    Window.IsOpen = false
    Window.Items.MainFrame.Instance.Visible = false
    HideHub(false)
    Window:SetOpen(true)
    Watermark.Status = Status
end

local function ShowHubPill(Window)
    local Items = Window.Watermark.Items
    for _, Name in { "FPSText", "TimeText" } do
        Items[Name].Instance.TextTransparency = 1
        Tween(Items[Name].Instance, Motion.Fade, { TextTransparency = 0 })
    end
    Items.Watermark.Instance.Visible = true
end

function Welcome.Finish()
    if Closed then
        return
    end
    Closed = true
    if type(Welcome.Done) == "function" then
        task.spawn(Welcome.Done)
    end
    StopShows()
    Shade.Modal = false

    local Window = HubWindow()
    local HubPill = Window and Window.Watermark and Window.Watermark.Items.Watermark.Instance
    local PillWidth = HubPill and HubPill.Size.X.Offset or 109
    local LastPill = PillLabel("Vanta", PillWidth)

    FadeOut(Content, Motion.Quick)
    Tween(ContentScale, Motion.Settle, { Scale = 0.94 })
    Tween(Shade, TweenInfo.new(0.7, Sine, InOut), { BackgroundTransparency = 1 })
    task.wait(0.08)

    MoveSpring(Shape.Width, PillWidth, 11, 1)
    MoveSpring(Shape.Height, PillSize.Y, 12.5, 1)
    MoveSpring(Shape.Scale, 1, 11, 1)
    task.wait(0.07)
    MoveSpring(Shape.Lift, 15 + PillSize.Y / 2 - Gui.AbsoluteSize.Y / 2, 9.5, 1)
    task.wait(0.16)
    LastPill.Visible = true
    FadeIn(LastPill, Motion.Fade)
    if Window then
        pcall(ShowHubWindow, Window)
    end
    WaitSettled({ "Width", "Height", "Lift", "Scale" }, 1.6)
    Tween(Glow, Motion.Fade, { ImageTransparency = 1 })
    Tween(CardStroke, Motion.Fade, { Transparency = 1 })
    if Window then
        pcall(ShowHubPill, Window)
    end
    task.wait(0.05)
    FadeOut(Card, Motion.Fade)
    task.wait(Motion.Fade.Time)
    pcall(function()
        HubPill.Visible = true
    end)
    Welcome.Destroy()
end

local function GoNext()
    if Current < 3 then
        Go(Current + 1)
    else
        Welcome.Finish()
    end
end

local function GoBack()
    if Current == 1 then
        Welcome.Finish()
    else
        Go(Current - 1)
    end
end

Connect(NextButton.Activated, GoNext)
Connect(BackButton.Activated, GoBack)
Connect(Gui:GetPropertyChangedSignal("AbsoluteSize"), function()
    if not Closed then
        MoveSpring(Shape.Scale, Fit())
    end
end)
Connect(UserInputService.InputBegan, function(Input)
    if Closed or not Content.Visible or UserInputService:GetFocusedTextBox() then
        return
    end
    if Input.KeyCode == Enum.KeyCode.Right then
        Go(Current + 1)
    elseif Input.KeyCode == Enum.KeyCode.Left then
        Go(Current - 1)
    end
end)
Connect(RunService.RenderStepped, function(Delta)
    Delta = math.min(Delta, 1 / 30)
    for _, Target in Shape do
        StepSpring(Target, Delta)
    end
    Draw()
end)

local function Stamp()
    Root.Visible = true
    HelloPill.Visible = true
    FadeIn(Card, Motion.Stamp)
    if ReducedMotion then
        Glow.ImageTransparency = 0.6
        return
    end
    StampScale.Value = 1.7
    Tween(StampScale, Motion.Stamp, { Value = 1 })
    task.wait(Motion.Stamp.Time)
    MoveSpring(Shape.Width, PillSize.X, 24, 0.42)
    MoveSpring(Shape.Height, PillSize.Y, 24, 0.42)
    Shape.Width.Velocity = 620
    Shape.Height.Velocity = -330
    Glow.ImageTransparency = 0.15
    Tween(Glow, TweenInfo.new(0.7, Sine, Out), { ImageTransparency = 0.55 })
end

local function Grow()
    MoveSpring(Shape.Width, PillSize.X * 1.12, 22, 0.8)
    MoveSpring(Shape.Height, PillSize.Y * 0.72, 22, 0.8)
    task.wait(0.17)
    FadeOut(HelloPill, Motion.Quick)
    MoveSpring(Shape.Scale, Fit(), 14, 1)
    MoveSpring(Shape.Width, CardSize.X, 13.5, 0.64)
    task.wait(0.03)
    MoveSpring(Shape.Height, CardSize.Y, 13.5, 0.64)
    Tween(Glow, Motion.Glow, { ImageTransparency = 0.72 })
end

local function RevealContent()
    ContentScale.Scale = ReducedMotion and 1 or 0.92
    Content.Visible = true
    FadeIn(Content, Motion.Fade)
    Tween(ContentScale, TweenInfo.new(0.6, Quint, Out), { Scale = 1 })
    if ReducedMotion then
        return
    end
    for Position, Holder in TabIcons do
        local Rest = Holder.Position
        Holder.Position = Rest + UDim2.fromOffset(0, 18)
        Tween(Holder, TweenInfo.new(0.6, Quint, Out, 0, false, 0.05 * Position), { Position = Rest })
    end
end

function Welcome.Start()
    HideHub(true)
    Shape.Scale.Value = 1
    Tween(Shade, TweenInfo.new(0.6, Sine, Out), { BackgroundTransparency = 0.45 })
    WaitForSmoothFrames()
    if Closed then
        return
    end
    Stamp()
    task.wait(0.75)
    if Closed then
        return
    end
    Grow()
    task.wait(0.13)
    if not Closed then
        RevealContent()
    end
end

Environment.VantaWelcome = Welcome
task.spawn(function()
    if not pcall(Welcome.Start) then
        Welcome.Destroy()
    end
end)

return Welcome
