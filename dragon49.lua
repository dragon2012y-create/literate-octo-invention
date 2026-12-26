--// DRAGON HUB - UI สไตล์เมนูมืดโค้งมน (เขียนเอง ไม่ใช้ไลบรารี)
--// มี: เมนูข้าง, หัวหน้าต่าง (Discord/ค้นหา/ซ่อน/ปิด), การ์ดพับได้, สวิตช์, ช่องพิมพ์, ปุ่ม,
--//     สลับภาษา TH/EN, ปุ่มโลโก้ลอยตอนซ่อน UI, ลากย้ายหน้าต่างได้

local DISCORD_LINK = ""   -- ใส่ลิงก์ Discord ตรงนี้ (เว้นว่างไว้ ปุ่มจะแจ้งเตือนว่ายังไม่ได้ตั้งลิงก์)
local LOGO_URL = "https://raw.githubusercontent.com/dragon2012y-create/effective-potato/refs/heads/main/file_00000000a6049211a704ea35deee5948.png"
local LOGO_FILE = "DragonHub_logo.png"
local FLAG_TH_URL = "https://raw.githubusercontent.com/dragon2012y-create/effective-funicular/refs/heads/main/84e0c958114d35d5346c97813a6a20b1.jpg"
local FLAG_TH_FILE = "DragonHub_flag_th.jpg"
local FLAG_EN_URL = "https://raw.githubusercontent.com/dragon2012y-create/effective-funicular/refs/heads/main/733531563f31cdfeb73ebc9860cc45cf.jpg"
local FLAG_EN_FILE = "DragonHub_flag_en.jpg"

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local MarketplaceService = game:GetService("MarketplaceService")
local TeleportService = game:GetService("TeleportService")
local LP = Players.LocalPlayer

-- เก็บกวาดรอบก่อน (รันซ้ำแล้วไม่ซ้อนกัน)
local genv = (getgenv and getgenv()) or _G
if genv.DragonHubUnload then pcall(genv.DragonHubUnload) end

local conns = {}
local function connect(sig, fn)
    local c = sig:Connect(fn)
    table.insert(conns, c)
    return c
end

----------------------------------------------------------------
-- โลโก้
----------------------------------------------------------------
local function getLogo()
    local ok, asset = pcall(function()
        if not (isfile and isfile(LOGO_FILE)) then
            writefile(LOGO_FILE, game:HttpGet(LOGO_URL))
        end
        return (getcustomasset or getsynasset)(LOGO_FILE)
    end)
    if ok and asset and asset ~= "" then return asset end
    return nil
end
local logo = getLogo()

-- โหลดรูปจากลิงก์มาเซฟเป็นไฟล์ แล้วใช้ซ้ำ (ต้องมี writefile / getcustomasset ในตัวรัน)
local function getImage(url, file)
    local ok, asset = pcall(function()
        if not (isfile and isfile(file)) then writefile(file, game:HttpGet(url)) end
        return (getcustomasset or getsynasset)(file)
    end)
    if ok and asset and asset ~= "" then return asset end
    return nil
end

----------------------------------------------------------------
-- ข้อความ 2 ภาษา
----------------------------------------------------------------
local lang = "th"
local L = {
    home      = { th = "หน้าหลัก", en = "Home" },
    player    = { th = "ผู้เล่น", en = "Player" },
    settings  = { th = "ตั้งค่า", en = "Settings" },
    member    = { th = "สมาชิก", en = "Member" },
    c_info    = { th = "ข้อมูล", en = "Info" },
    r_game    = { th = "เกม", en = "Game" },
    r_players = { th = "ผู้เล่นในเซิร์ฟเวอร์", en = "Players in server" },
    c_tools   = { th = "เครื่องมือ", en = "Tools" },
    b_rejoin  = { th = "เข้าเซิร์ฟเวอร์ใหม่", en = "Rejoin Server" },
    b_lowest  = { th = "เข้าเซิร์ฟคนน้อยที่สุด", en = "Join Least Populated Server" },
    t_lowest_none   = { th = "ไม่พบเซิร์ฟเวอร์อื่นที่เข้าได้", en = "No other server available" },
    t_lowest_fail   = { th = "หาเซิร์ฟเวอร์ไม่สำเร็จ ลองใหม่อีกครั้ง", en = "Couldn't fetch servers, try again" },
    c_speed   = { th = "วิ่งเร็ว", en = "Speed" },
    t_speed   = { th = "เปิดวิ่งเร็ว", en = "Enable Speed" },
    d_speed   = { th = "วิ่งตามความเร็วที่ตั้งไว้ด้านล่าง", en = "Run at the speed set below" },
    t_speedv  = { th = "ความเร็ว", en = "Speed value" },
    d_speedv  = { th = "พิมพ์ตัวเลขได้ไม่จำกัด (ปกติ 16)", en = "Type any number, no limit (default 16)" },
    c_window  = { th = "หน้าต่าง", en = "Window" },
    c_lock    = { th = "ล็อก UI", en = "Lock UI" },
    t_lock    = { th = "ล็อกตำแหน่ง UI", en = "Lock UI position" },
    d_lock    = { th = "เปิด = หน้าต่างและปุ่มโลโก้ลอยขยับไม่ได้ ปิด = ปลดล็อก", en = "On = window and floating logo can't be moved. Off = unlock" },
    t_scale   = { th = "ขนาด UI", en = "UI size" },
    d_scale   = { th = "ลากแล้วปล่อยเพื่อปรับ (0.5 - 1.5)", en = "Drag, then release to apply (0.5 - 1.5)" },
    b_unload  = { th = "ปิดสคริปต์ (ลบ UI)", en = "Unload script" },
    hide      = { th = "ซ่อน UI", en = "Hide GUI" },
    search    = { th = "ค้นหา...", en = "Search..." },
    nolink    = { th = "ยังไม่ได้ตั้งลิงก์ Discord", en = "Discord link is not set" },
    copied    = { th = "คัดลอกลิงก์ Discord แล้ว", en = "Discord link copied" },
}
local i18n = {}   -- {label, key}

local function setText(lb, key)
    local t = L[key]
    lb.Text = t and t[lang] or key
end

----------------------------------------------------------------
-- ตัวช่วยสร้าง UI
----------------------------------------------------------------
local C = {
    win    = Color3.fromRGB(14, 14, 17),
    side   = Color3.fromRGB(10, 10, 12),
    card   = Color3.fromRGB(20, 20, 24),
    stroke = Color3.fromRGB(42, 42, 48),
    text   = Color3.fromRGB(246, 246, 248),
    sub    = Color3.fromRGB(168, 168, 176),
    btn    = Color3.fromRGB(28, 28, 33),
    sel    = Color3.fromRGB(36, 36, 42),
    on     = Color3.fromRGB(238, 238, 242),
    off    = Color3.fromRGB(60, 60, 66),
    red    = Color3.fromRGB(255, 59, 59),    -- สวิตช์ตอนเปิด + จุดเด่นของ UI
}
local BOLD, MED = Enum.Font.GothamBold, Enum.Font.GothamMedium

local function new(class, props, kids)
    local o = Instance.new(class)
    local parent
    for k, v in pairs(props or {}) do
        if k == "Parent" then parent = v else o[k] = v end
    end
    for _, c in ipairs(kids or {}) do c.Parent = o end
    if parent then o.Parent = parent end
    return o
end
local function corner(r) return new("UICorner", { CornerRadius = UDim.new(0, r) }) end
local function stroke(col, th) return new("UIStroke", { Color = col, Thickness = th or 1 }) end

local function text(parent, key, o)
    o = o or {}
    local lb = new("TextLabel", {
        BackgroundTransparency = 1, Parent = parent, Text = "",
        Font = o.font or MED, TextSize = o.size or 18, TextColor3 = o.color or C.text,
        TextXAlignment = o.align or Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Position = o.pos or UDim2.new(), Size = o.sz or UDim2.new(1, 0, 1, 0),
        AnchorPoint = o.anchor or Vector2.new(0, 0),
    })
    setText(lb, key)
    if L[key] then table.insert(i18n, { lb, key }) end
    return lb
end

local function tweenE(o, t, style, dir, props)
    local tw = TweenService:Create(o, TweenInfo.new(t, style, dir), props)
    tw:Play()
    return tw
end
local function tween(o, t, props)       -- ค่าเริ่มต้น: หน่วงท้ายนุ่ม ๆ (Quart Out)
    return tweenE(o, t, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, props)
end

-- กดแล้วปุ่มยุบลงนิดนึง ปล่อยแล้วเด้งกลับ
local function pressFx(btn, amt)
    local sc = new("UIScale", { Parent = btn })
    connect(btn.MouseButton1Down, function()
        tweenE(sc, 0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, { Scale = amt or 0.95 })
    end)
    local function release()
        tweenE(sc, 0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Scale = 1 })
    end
    connect(btn.MouseButton1Up, release)
    connect(btn.MouseLeave, release)
end

-- เอาเมาส์ชี้แล้วสีไล่เปลี่ยนนุ่ม ๆ
local function hoverFx(b, hoverCol)
    connect(b.MouseEnter, function() tween(b, 0.18, { BackgroundColor3 = hoverCol or C.sel }) end)
    connect(b.MouseLeave, function() tween(b, 0.18, { BackgroundColor3 = C.btn }) end)
end


----------------------------------------------------------------
-- ไอคอนแบบเส้น สีเดียว (วาดด้วย Frame เปลี่ยนสีได้ ไม่ใช้อีโมจิสี)
----------------------------------------------------------------
local function makeIcon(parent, kind, px, pos, color)
    local ic = { parts = {} }
    local box = new("Frame", {
        BackgroundTransparency = 1, Size = UDim2.fromOffset(px, px), Position = pos or UDim2.new(),
        ClipsDescendants = (kind == "player"), Parent = parent,
    })
    ic.box = box
    local th = math.max(1.6, px / 12)
    local function u(v) return v / 24 end
    local function line(cx, cy, len, rot)
        local f = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(u(cx), u(cy)),
            Size = UDim2.new(u(len), 0, 0, th), Rotation = rot, BackgroundColor3 = color, BorderSizePixel = 0, Parent = box,
        }, { new("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
        table.insert(ic.parts, { f, "BackgroundColor3" })
    end
    local function dot(cx, cy, d)
        local f = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(u(cx), u(cy)),
            Size = UDim2.fromScale(u(d), u(d)), BackgroundColor3 = color, BorderSizePixel = 0, Parent = box,
        }, { new("UICorner", { CornerRadius = UDim.new(0.5, 0) }) })
        table.insert(ic.parts, { f, "BackgroundColor3" })
    end
    local function outline(x, y, w, h, rad, round)   -- กรอบเส้น (round=true จะเป็นวงกลม/วงรี)
        local st = new("UIStroke", { Color = color, Thickness = th })
        new("Frame", {
            BackgroundTransparency = 1, Position = UDim2.fromScale(u(x), u(y)), Size = UDim2.fromScale(u(w), u(h)), Parent = box,
        }, { new("UICorner", { CornerRadius = round and UDim.new(0.5, 0) or UDim.new(0, rad * px / 24) }), st })
        table.insert(ic.parts, { st, "Color" })
    end

    if kind == "home" then
        line(7.6, 7.6, 12.6, -45); line(16.4, 7.6, 12.6, 45)       -- หลังคา
        outline(5, 11, 14, 10, 2)                                  -- ตัวบ้าน
        outline(10, 14.5, 4, 6.5, 1)                               -- ประตู
    elseif kind == "player" then
        outline(8, 3, 8, 8, 0, true)                               -- หัว
        outline(4.5, 14, 15, 16, 0, true)                          -- ไหล่ (ครึ่งบนของวงรี)
    elseif kind == "settings" then
        outline(5, 5, 14, 14, 0, true)                             -- วงนอก
        outline(9.5, 9.5, 5, 5, 0, true)                           -- วงใน
        for k = 0, 7 do                                            -- ฟันเฟือง 8 ซี่
            local a = math.rad(k * 45)
            local cx, cy = 12 + 9.4 * math.sin(a), 12 - 9.4 * math.cos(a)
            local f = new("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(u(cx), u(cy)),
                Size = UDim2.fromScale(u(3.2), u(4.2)), Rotation = k * 45, BackgroundColor3 = color, BorderSizePixel = 0, Parent = box,
            }, { new("UICorner", { CornerRadius = UDim.new(0, 1) }) })
            table.insert(ic.parts, { f, "BackgroundColor3" })
        end
    elseif kind == "search" then
        outline(3.5, 3.5, 12, 12, 0, true)
        line(17.8, 17.8, 7, 45)
    elseif kind == "shrink" then                                   -- ลูกศรชี้เข้า 2 ตัว
        line(17, 7, 8.5, -45); line(14, 5.5, 5.5, 90); line(16.7, 10, 5.5, 0)
        line(7, 17, 8.5, -45); line(10, 18.5, 5.5, 90); line(7.3, 14, 5.5, 0)
    elseif kind == "chat" then
        outline(3, 4, 18, 13, 5)
        local tail = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(u(8.5), u(18)),
            Size = UDim2.fromScale(u(3.6), u(3.6)), Rotation = 45, BackgroundColor3 = color, BorderSizePixel = 0, Parent = box,
        })
        table.insert(ic.parts, { tail, "BackgroundColor3" })
        dot(8.5, 10.5, 2.2); dot(12, 10.5, 2.2); dot(15.5, 10.5, 2.2)
    end

    function ic.set(c)
        for _, p in ipairs(ic.parts) do p[1][p[2]] = c end
    end
    function ic.fade(c, t)
        for _, p in ipairs(ic.parts) do tween(p[1], t, { [p[2]] = c }) end
    end
    return ic
end

local function getGuiParent()
    local ok, h = pcall(function() return gethui and gethui() end)
    if ok and h then return h end
    local ok2, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok2 and cg then
        local t = Instance.new("Folder")
        local ok3 = pcall(function() t.Parent = cg end)
        t:Destroy()
        if ok3 then return cg end
    end
    return LP:WaitForChild("PlayerGui")
end

----------------------------------------------------------------
-- หน้าต่างหลัก
----------------------------------------------------------------
local Gui = new("ScreenGui", {
    Name = "DragonHubUI", ResetOnSpawn = false, IgnoreGuiInset = true,
    DisplayOrder = 999, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
pcall(function() if syn and syn.protect_gui then syn.protect_gui(Gui) end end)
Gui.Parent = getGuiParent()

local W, H = 700, 390
local Win = new("CanvasGroup", {      -- CanvasGroup = เฟดโปร่งใสทั้งหน้าต่างพร้อมกันได้
    Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(W, H), BackgroundColor3 = C.win, BorderSizePixel = 0, Parent = Gui,
}, { corner(22), stroke(C.stroke, 1.5) })
local winStroke = Win:FindFirstChildOfClass("UIStroke")

local scaleObj = new("UIScale", { Parent = Win })
local userScale, baseScale = 1, 1
local popV = Instance.new("NumberValue")        -- ตัวคูณขนาดตอนหน้าต่างเด้งเข้า/ออก
popV.Value = 1
local function applyScale() scaleObj.Scale = baseScale * popV.Value end
connect(popV.Changed, applyScale)
local function fitScale()
    local cam = workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    local s = math.min((vp.X - 24) / W, (vp.Y - 24) / H, 1.2)
    baseScale = math.max(0.45, s * userScale)
    applyScale()
end
fitScale()
if workspace.CurrentCamera then
    connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), fitScale)
end

-- ป๊อปอัพ "เปิดใช้งานสำเร็จ" มุมขวาล่าง (ประกาศไว้ก่อน เพราะสวิตช์เรียกใช้ตั้งแต่ก่อนตัวจริงถูกสร้าง)
local showActivated = function() end

-- ลากย้าย (และแตะ ถ้าระบุ onTap)
local uiLocked = false   -- true = ล็อก UI ไม่ให้ลากย้าย
local function makeDraggable(handle, target, onTap)
    local dragging, moved, startPos, origin, goal = false, false, nil, nil, nil
    connect(handle.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, moved, startPos, origin, goal = true, false, i.Position, target.Position, nil
            local ch
            ch = i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if ch then ch:Disconnect() end
                    if not moved and onTap then onTap() end
                end
            end)
        end
    end)
    connect(UIS.InputChanged, function(i)
        if dragging and not uiLocked and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - startPos
            if d.Magnitude > 6 then moved = true end
            if moved then
                goal = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
            end
        end
    end)
    -- ไหลตามเป้าหมายแบบนุ่ม ๆ (ไม่กระชากตามนิ้วตรง ๆ)
    connect(RunService.RenderStepped, function(dt)
        if not goal then return end
        local cur = target.Position
        local nxt = cur:Lerp(goal, 1 - math.exp(-dt * 24))
        if math.abs(nxt.X.Offset - goal.X.Offset) + math.abs(nxt.Y.Offset - goal.Y.Offset) < 0.5 then
            nxt = goal
            if not dragging then goal = nil end
        end
        target.Position = nxt
    end)
end

----------------------------------------------------------------
-- เมนูข้าง
----------------------------------------------------------------
local SBW = 190
local Side = new("Frame", {
    Name = "Sidebar", Size = UDim2.fromOffset(SBW, H), BackgroundColor3 = C.side, BorderSizePixel = 0, Parent = Win,
}, { corner(22) })
new("Frame", {   -- ปิดมุมโค้งด้านขวาของแถบข้าง
    Size = UDim2.fromOffset(26, H), Position = UDim2.fromOffset(SBW - 26, 0),
    BackgroundColor3 = C.side, BorderSizePixel = 0, Parent = Side,
})
new("Frame", {   -- เส้นแบ่ง
    Size = UDim2.fromOffset(1, H), Position = UDim2.fromOffset(SBW, 0),
    BackgroundColor3 = C.stroke, BorderSizePixel = 0, Parent = Win,
})

local function logoBox(parent, size, pos, radius)
    local b = new("Frame", {
        Size = UDim2.fromOffset(size, size), Position = pos, BackgroundColor3 = Color3.new(0, 0, 0),
        BorderSizePixel = 0, Parent = parent,
    }, { corner(radius), stroke(C.stroke, 1.5) })
    if logo then
        new("ImageLabel", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = logo,
            ScaleType = Enum.ScaleType.Fit, Parent = b,
        }, { corner(radius) })
    else
        new("TextLabel", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "D", Font = BOLD,
            TextSize = size * 0.6, TextColor3 = Color3.fromRGB(235, 30, 30), Parent = b,
        })
    end
    return b
end

logoBox(Side, 56, UDim2.fromOffset(16, 16), 14)
local sideDrag = new("Frame", { Size = UDim2.fromOffset(SBW, 80), BackgroundTransparency = 1, Parent = Side })
makeDraggable(sideDrag, Win)
new("TextLabel", {
    Text = "DRAGON HUB", Font = BOLD, TextSize = 21, TextColor3 = C.text, BackgroundTransparency = 1,
    TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(82, 14), Size = UDim2.fromOffset(104, 28), Parent = Side,
})
local verPill = new("Frame", {
    Position = UDim2.fromOffset(82, 46), Size = UDim2.fromOffset(60, 22), BackgroundColor3 = C.sel, BorderSizePixel = 0, Parent = Side,
}, { corner(11) })
new("TextLabel", {
    Text = "v1.0.0", Font = BOLD, TextSize = 14, TextColor3 = C.text, BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1), Parent = verPill,
})

----------------------------------------------------------------
-- หน้า / การ์ด / แถว
----------------------------------------------------------------
local pages, navs, currentPage = {}, {}, nil
local searchQuery = ""

local ContentTop = 76
local Scrolls = new("CanvasGroup", {
    Position = UDim2.fromOffset(SBW + 14, ContentTop), Size = UDim2.fromOffset(W - SBW - 28, H - ContentTop - 60),
    BackgroundTransparency = 1, ClipsDescendants = true, Parent = Win,
})

local function makePage(key)
    local sc = new("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 4, ScrollBarImageColor3 = Color3.fromRGB(90, 90, 98),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Visible = false, Parent = Scrolls,
    }, {
        new("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }),
        new("UIPadding", { PaddingRight = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10) }),
    })
    pages[key] = { scroll = sc, cards = {} }
    return pages[key]
end

local function hayOf(keys)
    local s = ""
    for _, k in ipairs(keys) do
        if k then
            if L[k] then s = s .. " " .. L[k].th .. " " .. L[k].en else s = s .. " " .. k end
        end
    end
    return string.lower(s)
end

local function applySearch()
    local pg = pages[currentPage]
    if not pg then return end
    local q = string.lower(searchQuery)
    for _, cd in ipairs(pg.cards) do
        local any = false
        for _, r in ipairs(cd.rows) do
            local vis = (q == "") or (string.find(r.hay(), q, 1, true) ~= nil)
            r.frame.Visible = vis
            any = any or vis
        end
        cd.frame.Visible = (q == "") or any or (string.find(string.lower(L[cd.key] and (L[cd.key].th .. L[cd.key].en) or cd.key), q, 1, true) ~= nil)
    end
end

local function newCard(page, titleKey)
    local cd = { rows = {}, key = titleKey }
    cd.frame = new("Frame", {
        BackgroundColor3 = C.card, BorderSizePixel = 0, AutomaticSize = Enum.AutomaticSize.Y,
        Size = UDim2.new(1, 0, 0, 0), LayoutOrder = #page.cards + 1, Parent = page.scroll,
    }, { corner(16), stroke(C.stroke, 1), new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }) })

    local head = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 52), LayoutOrder = 1, Parent = cd.frame })
    text(head, titleKey, { font = BOLD, size = 22, pos = UDim2.fromOffset(18, 0), sz = UDim2.new(1, -72, 1, 0) })
    cd.body = new("Frame", {
        BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0),
        LayoutOrder = 2, Parent = cd.frame,
    }, {
        new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
        new("UIPadding", { PaddingLeft = UDim.new(0, 18), PaddingRight = UDim.new(0, 18), PaddingBottom = UDim.new(0, 12) }),
    })
    local collapse = new("TextButton", {
        Text = "—", Font = BOLD, TextSize = 22, TextColor3 = C.sub, BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(40, 40), Parent = head,
    })
    -- พับ/กางแบบค่อย ๆ สไลด์ (คำนวณความสูงเต็มจากแถวที่มองเห็น)
    local function naturalH()
        local n, sum = 0, 0
        for _, r in ipairs(cd.rows) do
            if r.frame.Visible then n += 1; sum += r.frame.Size.Y.Offset end
        end
        return sum + math.max(n - 1, 0) * 4 + 12
    end
    local expanded, token, curTw = true, 0, nil
    connect(collapse.Activated, function()
        token += 1
        local my = token
        expanded = not expanded
        if curTw then curTw:Cancel() end
        local body = cd.body
        local cur = (body.AutomaticSize == Enum.AutomaticSize.Y) and naturalH() or body.Size.Y.Offset
        body.AutomaticSize = Enum.AutomaticSize.None
        body.ClipsDescendants = true
        body.Size = UDim2.new(1, 0, 0, cur)
        body.Visible = true
        collapse.Text = expanded and "—" or "+"
        local goalH = expanded and naturalH() or 0
        curTw = tween(body, 0.38, { Size = UDim2.new(1, 0, 0, goalH) })
        curTw.Completed:Connect(function()
            if my ~= token then return end
            if expanded then
                body.AutomaticSize = Enum.AutomaticSize.Y
                body.Size = UDim2.new(1, 0, 0, 0)
                body.ClipsDescendants = false
            else
                body.Visible = false
            end
        end)
    end)
    table.insert(page.cards, cd)
    return cd
end

local function rowBase(cd, titleKey, descKey, rightW)
    local h = descKey and 64 or 50
    local r = new("Frame", {
        BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, h), LayoutOrder = #cd.rows + 1, Parent = cd.body,
    })
    local tw = -(rightW + 14)
    if descKey then
        text(r, titleKey, { font = BOLD, size = 19, pos = UDim2.fromOffset(0, 6), sz = UDim2.new(1, tw, 0, 26) })
        text(r, descKey, { size = 15, color = C.sub, pos = UDim2.fromOffset(0, 34), sz = UDim2.new(1, tw, 0, 22) })
    else
        text(r, titleKey, { font = BOLD, size = 19, pos = UDim2.new(0, 0, 0.5, -13), sz = UDim2.new(1, tw, 0, 26) })
    end
    table.insert(cd.rows, { frame = r, hay = function() return hayOf({ titleKey, descKey }) end })
    return r
end

local function addToggle(cd, titleKey, descKey, cb)
    local r = rowBase(cd, titleKey, descKey, 56)
    local track = new("TextButton", {
        Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(54, 30), BackgroundColor3 = C.off, BorderSizePixel = 0, Parent = r,
    }, { corner(15) })
    local glow = new("UIStroke", { Color = C.red, Thickness = 1.5, Transparency = 1, Parent = track })   -- ขอบเรืองแดงตอนเปิด
    local knob = new("Frame", {
        AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Size = UDim2.fromOffset(24, 24),
        BackgroundColor3 = Color3.fromRGB(215, 215, 220), BorderSizePixel = 0, Parent = track,
    }, { corner(12) })
    local state = false
    local function set(v, silent)
        state = v
        tween(track, 0.28, { BackgroundColor3 = v and C.red or C.off })      -- เปิด = สวิตช์สีแดง
        tween(glow, 0.28, { Transparency = v and 0.5 or 1 })
        tweenE(knob, 0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out, {
            Position = v and UDim2.new(1, -27, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
            BackgroundColor3 = v and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(215, 215, 220),
        })
        if not silent then cb(v) end
    end
    pressFx(track, 0.93)
    connect(track.Activated, function()
        local newV = not state
        set(newV)
        if newV then showActivated() end   -- เปิดสวิตช์ -> โชว์ป๊อปอัพมุมขวาล่าง (ปิดสวิตช์ไม่โชว์)
    end)
    return set
end

local function addInput(cd, titleKey, descKey, default, cb)
    local r = rowBase(cd, titleKey, descKey, 134)
    local box = new("TextBox", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(122, 38),
        BackgroundColor3 = C.btn, BorderSizePixel = 0, Font = BOLD, TextSize = 20, TextColor3 = C.text,
        Text = tostring(default), PlaceholderText = tostring(default), ClearTextOnFocus = false, Parent = r,
    }, { corner(10), stroke(C.stroke, 1) })
    connect(box.FocusLost, function()
        local v = cb(box.Text)
        box.Text = tostring(v)
    end)
    return box
end

local function addSlider(cd, titleKey, descKey, min, max, step, default, onApply)
    local r = rowBase(cd, titleKey, descKey, 236)
    local holder = new("Frame", {
        BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(224, 40), Parent = r,
    })
    local valLb = new("TextLabel", {
        BackgroundTransparency = 1, Text = "", Font = BOLD, TextSize = 18, TextColor3 = C.text,
        TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(58, 30), Parent = holder,
    })
    local hit = new("TextButton", {
        Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(160, 40), Parent = holder,
    })
    local track = new("Frame", {
        BackgroundColor3 = C.off, BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 11, 0.5, 0), Size = UDim2.new(1, -22, 0, 6), Parent = hit,
    }, { corner(3) })
    local fill = new("Frame", { BackgroundColor3 = C.on, BorderSizePixel = 0, Size = UDim2.fromScale(0, 1), Parent = track }, { corner(3) })
    local knob = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(22, 22),
        BackgroundColor3 = C.on, BorderSizePixel = 0, ZIndex = 2, Parent = track,
    }, { corner(11) })

    local value = default
    local function show(v)
        local ratio = (v - min) / (max - min)
        fill.Size = UDim2.fromScale(ratio, 1)
        knob.Position = UDim2.fromScale(ratio, 0.5)
        valLb.Text = string.format("%.2fx", v)
    end
    local function fromX(x)
        local ratio = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
        local v = min + ratio * (max - min)
        v = math.floor(v / step + 0.5) * step
        return math.clamp(v, min, max)
    end
    local function isPress(i)
        return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
    end

    local scroll = cd.frame.Parent
    local dragging = false
    connect(hit.InputBegan, function(i)
        if isPress(i) then
            dragging = true
            if scroll and scroll:IsA("ScrollingFrame") then scroll.ScrollingEnabled = false end   -- กันหน้าเลื่อนขณะลาก
            value = fromX(i.Position.X)
            show(value)
        end
    end)
    connect(UIS.InputChanged, function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            value = fromX(i.Position.X)
            show(value)
        end
    end)
    connect(UIS.InputEnded, function(i)
        if dragging and isPress(i) then
            dragging = false
            if scroll and scroll:IsA("ScrollingFrame") then scroll.ScrollingEnabled = true end
            onApply(value)   -- ใช้ค่าตอนปล่อยนิ้ว (ไม่ปรับระหว่างลาก เพราะหน้าต่างจะขยับหนีนิ้ว)
        end
    end)
    show(value)
end

local function addButton(cd, key, cb)
    local r = new("Frame", {
        BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 54), LayoutOrder = #cd.rows + 1, Parent = cd.body,
    })
    local b = new("TextButton", {
        Text = "", AutoButtonColor = false, BackgroundColor3 = C.btn, BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 6), Size = UDim2.new(1, 0, 0, 44), Parent = r,
    }, { corner(12), stroke(C.stroke, 1) })
    text(b, key, { font = BOLD, size = 19, align = Enum.TextXAlignment.Center })
    connect(b.MouseEnter, function() tween(b, 0.12, { BackgroundColor3 = C.sel }) end)
    connect(b.MouseLeave, function() tween(b, 0.12, { BackgroundColor3 = C.btn }) end)
    pressFx(b, 0.97)
    connect(b.Activated, cb)
    table.insert(cd.rows, { frame = r, hay = function() return hayOf({ key }) end })
end

local function addInfo(cd, titleKey, value)
    local r = rowBase(cd, titleKey, nil, 200)
    local v = new("TextLabel", {
        BackgroundTransparency = 1, Text = value, Font = MED, TextSize = 18, TextColor3 = C.sub,
        TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd,
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(200, 26), Parent = r,
    })
    return v
end

----------------------------------------------------------------
-- หัวหน้าต่าง
----------------------------------------------------------------
local headDrag = new("Frame", { Size = UDim2.fromOffset(W - SBW, 70), Position = UDim2.fromOffset(SBW, 0), BackgroundTransparency = 1, Parent = Win })
makeDraggable(headDrag, Win)
local headIcon = new("Frame", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(SBW + 20, 19), Size = UDim2.fromOffset(34, 34), Parent = Win,
})
local headIcons = {}
for _, k in ipairs({ "home", "player", "settings" }) do
    local ic = makeIcon(headIcon, k, 34, UDim2.new(), C.text)
    ic.box.Visible = false
    headIcons[k] = ic
end
local headTitle = new("TextLabel", {
    BackgroundTransparency = 1, Text = "", Font = BOLD, TextSize = 30, TextColor3 = C.text,
    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
    Position = UDim2.fromOffset(SBW + 66, 12), Size = UDim2.fromOffset(W - SBW - 66 - 270, 48), Parent = Win,
})

local function headBtn(x, w, hoverCol)
    local b = new("TextButton", {
        Text = "", AutoButtonColor = false, BackgroundColor3 = C.btn, BorderSizePixel = 0,
        Position = UDim2.fromOffset(x, 16), Size = UDim2.fromOffset(w, 40), Parent = Win,
    }, { corner(12), stroke(C.stroke, 1) })
    hoverFx(b, hoverCol)
    pressFx(b, 0.92)
    return b
end

local closeBtn = headBtn(W - 54, 40, Color3.fromRGB(150, 30, 30))   -- ปุ่มปิด: ชี้แล้วออกแดง
for _, rot in ipairs({ 45, -45 }) do
    new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(18, 2.5),
        Rotation = rot, BackgroundColor3 = C.text, BorderSizePixel = 0, Parent = closeBtn,
    })
end
----------------------------------------------------------------
-- ส่วนล่าง: ชื่อ + ปุ่มซ่อน + ภาษา
----------------------------------------------------------------
new("TextLabel", {
    Text = "DRAGON HUB  v1.0.0", Font = MED, TextSize = 15, TextColor3 = C.sub, BackgroundTransparency = 1,
    TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(SBW + 18, H - 46), Size = UDim2.fromOffset(200, 34), Parent = Win,
})
local function footBtn(x, w)
    local b = new("TextButton", {
        Text = "", AutoButtonColor = false, BackgroundColor3 = C.btn, BorderSizePixel = 0,
        Position = UDim2.fromOffset(x, H - 48), Size = UDim2.fromOffset(w, 38), Parent = Win,
    }, { corner(12), stroke(C.stroke, 1) })
    hoverFx(b)
    pressFx(b, 0.94)
    return b
end
local enBtn = footBtn(W - 14 - 50, 50)
local thBtn = footBtn(W - 14 - 50 - 6 - 50, 50)
local thText = new("TextLabel", { Text = "TH", Font = BOLD, TextSize = 18, TextColor3 = C.text, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = thBtn })
local thFlag = new("ImageLabel", {
    Visible = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(34, 23), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop,
    Image = "", Parent = thBtn,
}, { corner(5) })
task.spawn(function()
    local img = getImage(FLAG_TH_URL, FLAG_TH_FILE)
    if img then
        thFlag.Image = img
        thFlag.Visible = true
        thText.Visible = false
    end
end)
local enText = new("TextLabel", { Text = "EN", Font = BOLD, TextSize = 18, TextColor3 = C.text, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = enBtn })
local enFlag = new("ImageLabel", {
    Visible = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(34, 23), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Crop,
    Image = "", Parent = enBtn,
}, { corner(5) })
task.spawn(function()
    local img = getImage(FLAG_EN_URL, FLAG_EN_FILE)
    if img then
        enFlag.Image = img
        enFlag.Visible = true
        enText.Visible = false
    end
end)

----------------------------------------------------------------
-- ตัวโหลดหมุน (มุมขวาล่าง ข้างปุ่มภาษา)
----------------------------------------------------------------
local loader = new("Frame", {
    BackgroundTransparency = 1, Visible = false,
    Position = UDim2.fromOffset(W - 158, H - 42), Size = UDim2.fromOffset(26, 26), Parent = Win,
}, { corner(13) })
local loaderStroke = new("UIStroke", {
    Thickness = 3, Color = Color3.fromRGB(255, 59, 59),
    ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = loader,
})
local loaderGrad = new("UIGradient", {
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.6, 0.1),
        NumberSequenceKeypoint.new(0.62, 1), NumberSequenceKeypoint.new(1, 1),
    }),
    Parent = loaderStroke,
})
connect(RunService.Heartbeat, function()
    if loader.Visible then loaderGrad.Rotation = (os.clock() * 420) % 360 end
end)
local loaderId = 0
local function showLoader(seconds)
    loaderId += 1
    local my = loaderId
    loader.Visible = true
    if seconds then
        task.delay(seconds, function()
            if my == loaderId then loader.Visible = false end
        end)
    end
end
local function hideLoader()
    loaderId += 1
    loader.Visible = false
end

----------------------------------------------------------------
-- แจ้งเตือนสั้นๆ
----------------------------------------------------------------
local toastLb = new("TextLabel", {
    Visible = false, BackgroundColor3 = C.sel, BorderSizePixel = 0, Font = BOLD, TextSize = 18, TextColor3 = C.text,
    AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, SBW / 2, 1, -62), Size = UDim2.fromOffset(300, 40),
    ZIndex = 20, Parent = Win,
}, { corner(12), stroke(C.stroke, 1) })
local toastBase = UDim2.new(0.5, SBW / 2, 1, -62)
local toastStroke = toastLb:FindFirstChildOfClass("UIStroke")
local toastId = 0
local function toast(key)
    toastId += 1
    local my = toastId
    setText(toastLb, key)
    toastLb.Visible = true
    toastLb.Position = toastBase + UDim2.fromOffset(0, 16)
    toastLb.BackgroundTransparency, toastLb.TextTransparency = 1, 1
    toastStroke.Transparency = 1
    tweenE(toastLb, 0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out,
        { Position = toastBase, BackgroundTransparency = 0, TextTransparency = 0 })
    tween(toastStroke, 0.3, { Transparency = 0 })
    task.delay(2.2, function()
        if my ~= toastId then return end
        tween(toastLb, 0.3, { Position = toastBase + UDim2.fromOffset(0, 10), BackgroundTransparency = 1, TextTransparency = 1 })
        tween(toastStroke, 0.3, { Transparency = 1 })
        task.delay(0.32, function()
            if my == toastId then toastLb.Visible = false end
        end)
    end)
end

----------------------------------------------------------------
-- ป๊อปอัพ "เปิดใช้งานสำเร็จ" มุมขวาล่าง (โชว์เฉพาะตอนเปิดสวิตช์)
----------------------------------------------------------------
local actPop = new("Frame", {   -- Parent = Gui (ไม่ใช่ Win) มุมขวาล่างของ "จอ" จริง ๆ ไม่ใช่มุมของหน้าต่าง
    Visible = false, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -24, 1, -24),
    Size = UDim2.fromOffset(236, 60), BackgroundColor3 = C.card, BorderSizePixel = 0,
    ZIndex = 25, Parent = Gui,
}, { corner(14), stroke(C.stroke, 1) })
local actBase = UDim2.new(1, -24, 1, -24)

local actIcon = new("Frame", {
    Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(40, 40),
    BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Parent = actPop,
}, { corner(20) })
if logo then
    new("ImageLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = logo,
        ScaleType = Enum.ScaleType.Fit, Parent = actIcon,
    }, { corner(20) })
end
local actRing = new("UIStroke", { Color = C.red, Thickness = 2.5, Transparency = 0.1, Parent = actIcon })
local actGrad = new("UIGradient", {
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0),
        NumberSequenceKeypoint.new(0.5, 0.9),
        NumberSequenceKeypoint.new(1, 0),
    }),
    Parent = actRing,
})

local actText = new("TextLabel", {
    Position = UDim2.fromOffset(60, 0), Size = UDim2.fromOffset(166, 60),
    BackgroundTransparency = 1, Text = "", Font = BOLD, TextSize = 16, TextColor3 = C.sub,
    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
    TextWrapped = true, Parent = actPop,
})

local actToken = 0
showActivated = function()
    actToken += 1
    local my = actToken

    -- เด้งขึ้นมา (เฟด + ไถลขึ้นนิดนึง เหมือน toast)
    actPop.Visible = true
    actPop.Position = actBase + UDim2.fromOffset(0, 26)
    actPop.BackgroundTransparency = 1
    actText.TextTransparency = 1
    actText.TextColor3 = C.sub
    actText.Text = "กำลังเปิดใช้งาน..."
    actRing.Transparency = 0.1
    actRing.Color = C.red
    actGrad.Rotation = 0
    tweenE(actPop, 0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out,
        { Position = actBase, BackgroundTransparency = 0 })
    tween(actText, 0.3, { TextTransparency = 0 })

    -- วงแหวนหมุนโหลด ๆ รอบไอคอนโลโก้ (เหมือนกำลังโหลด)
    local spinConn
    spinConn = connect(RunService.Heartbeat, function(dt)
        if my ~= actToken then
            if spinConn then spinConn:Disconnect() end
            return
        end
        actGrad.Rotation = (actGrad.Rotation + dt * 520) % 360
    end)

    -- โหลดเสร็จ -> ขึ้นข้อความสำเร็จสีแดง เด้งนิดนึง
    task.delay(0.55, function()
        if spinConn then spinConn:Disconnect() end
        if my ~= actToken then return end
        actText.Text = "เปิดใช้งานสำเร็จ"
        actText.TextColor3 = C.red
        local sc = new("UIScale", { Scale = 0.85, Parent = actText })
        tweenE(sc, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Scale = 1 })
    end)

    -- หายไปเอง
    task.delay(2.3, function()
        if my ~= actToken then return end
        tween(actPop, 0.3, { Position = actBase + UDim2.fromOffset(0, 18), BackgroundTransparency = 1 })
        tween(actText, 0.25, { TextTransparency = 1 })
        task.delay(0.32, function()
            if my == actToken then actPop.Visible = false end
        end)
    end)
end

----------------------------------------------------------------
-- เมนูข้าง: รายการเมนู + การ์ดผู้ใช้
----------------------------------------------------------------
local ICON_OFF, ICON_ON = Color3.fromRGB(190, 190, 198), C.text

local navPill, navBar          -- แถบไฮไลต์ + ขีดแดง ที่เลื่อนไปหาเมนูที่เลือก (สร้างก่อนรายการเมนู)
local firstShow = true

local function showPage(key)
    local changed = (key ~= currentPage)
    currentPage = key
    for k, pg in pairs(pages) do pg.scroll.Visible = (k == key) end
    for k, n in pairs(navs) do
        local sel = (k == key)
        n.icon.fade(sel and ICON_ON or ICON_OFF, 0.3)
        tween(n.label, 0.3, { TextColor3 = sel and C.text or C.sub })
    end
    local n = navs[key]
    if n and navPill then
        navPill.Visible, navBar.Visible = true, true
        if firstShow then
            navPill.Position = UDim2.fromOffset(12, n.y)
            navBar.Position = UDim2.fromOffset(2, n.y + 11)
        else
            tween(navPill, 0.42, { Position = UDim2.fromOffset(12, n.y) })
            tween(navBar, 0.42, { Position = UDim2.fromOffset(2, n.y + 11) })
        end
    end
    for k, ic in pairs(headIcons) do ic.box.Visible = (k == key) end
    setText(headTitle, key)
    applySearch()
    if changed and not firstShow then
        local pg = pages[key]
        Scrolls.GroupTransparency = 1
        pg.scroll.Position = UDim2.fromOffset(0, 18)
        tween(Scrolls, 0.32, { GroupTransparency = 0 })
        tween(pg.scroll, 0.45, { Position = UDim2.new() })
        headTitle.TextTransparency = 1
        tween(headTitle, 0.35, { TextTransparency = 0 })
    end
    firstShow = false
end

local function navItem(key, y)
    local b = new("TextButton", {
        Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BorderSizePixel = 0,
        Position = UDim2.fromOffset(12, y), Size = UDim2.fromOffset(SBW - 24, 46), Parent = Side,
    }, { corner(12) })
    local icon = makeIcon(b, key, 26, UDim2.fromOffset(12, 10), ICON_OFF)
    local lb = text(b, key, { font = BOLD, size = 19, color = C.sub, pos = UDim2.fromOffset(52, 0), sz = UDim2.new(1, -58, 1, 0) })
    pressFx(b, 0.96)
    connect(b.Activated, function() showPage(key) end)
    navs[key] = { btn = b, icon = icon, label = lb, y = y }
end

navPill = new("Frame", {
    Visible = false, BackgroundColor3 = C.sel, BorderSizePixel = 0,
    Position = UDim2.fromOffset(12, 96), Size = UDim2.fromOffset(SBW - 24, 46), Parent = Side,
}, { corner(12) })
navBar = new("Frame", {
    Visible = false, BackgroundColor3 = C.red, BorderSizePixel = 0,
    Position = UDim2.fromOffset(2, 107), Size = UDim2.fromOffset(3, 24), Parent = Side,
}, { corner(2) })
navItem("home", 96)
navItem("player", 150)

-- การ์ดผู้ใช้
local userCard = new("Frame", {
    Position = UDim2.fromOffset(12, H - 138), Size = UDim2.fromOffset(SBW - 24, 66),
    BackgroundColor3 = C.card, BorderSizePixel = 0, Parent = Side,
}, { corner(14), stroke(C.stroke, 1) })
local avatar = new("ImageLabel", {
    Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(46, 46), BackgroundColor3 = C.btn,
    BorderSizePixel = 0, Image = "", Parent = userCard,
}, { corner(23) })
task.spawn(function()
    local ok, img = pcall(function()
        return Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
    end)
    if ok and img then avatar.Image = img end
end)
local pill = new("Frame", {
    Position = UDim2.fromOffset(64, 8), Size = UDim2.fromOffset(82, 24), BackgroundColor3 = C.sel, BorderSizePixel = 0, Parent = userCard,
}, { corner(12), stroke(C.stroke, 1) })
text(pill, "member", { font = BOLD, size = 15, align = Enum.TextXAlignment.Center })
new("TextLabel", {
    Text = LP.DisplayName, Font = MED, TextSize = 16, TextColor3 = C.sub, BackgroundTransparency = 1,
    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
    Position = UDim2.fromOffset(64, 36), Size = UDim2.fromOffset(SBW - 24 - 72, 22), Parent = userCard,
})
new("Frame", { Position = UDim2.fromOffset(16, H - 64), Size = UDim2.fromOffset(SBW - 32, 1), BackgroundColor3 = C.stroke, BorderSizePixel = 0, Parent = Side })
navItem("settings", H - 56)

----------------------------------------------------------------
-- หน้า: หน้าหลัก
----------------------------------------------------------------
local home = makePage("home")
local cInfo = newCard(home, "c_info")
local gameLb = addInfo(cInfo, "r_game", game.Name)
local playersLb = addInfo(cInfo, "r_players", tostring(#Players:GetPlayers()))
task.spawn(function()
    local ok, info = pcall(function() return MarketplaceService:GetProductInfo(game.PlaceId) end)
    if ok and info and info.Name then gameLb.Text = info.Name end
end)
local function refreshCount() playersLb.Text = tostring(#Players:GetPlayers()) end
connect(Players.PlayerAdded, refreshCount)
connect(Players.PlayerRemoving, function() task.defer(refreshCount) end)

local cTools = newCard(home, "c_tools")
addButton(cTools, "b_rejoin", function()
    pcall(function()
        if #Players:GetPlayers() <= 1 then
            LP:Kick("\nRejoining...")
            task.wait()
            TeleportService:Teleport(game.PlaceId, LP)
        else
            TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP)
        end
    end)
end)

-- เข้าเซิร์ฟเวอร์ที่มีคนน้อยที่สุด (ดึงรายการเซิร์ฟเวอร์สาธารณะ เรียงจากคนน้อยไปมาก)
local HttpService = game:GetService("HttpService")
local lowestBusy = false
addButton(cTools, "b_lowest", function()
    if lowestBusy then return end
    lowestBusy = true
    showLoader(10)   -- หมุนระหว่างหาเซิร์ฟ/กำลังย้าย (สูงสุด 10 วิ)
    task.spawn(function()
        local ok = pcall(function()
            local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&excludeFullGames=true&limit=100")
                :format(game.PlaceId)
            local req = (syn and syn.request) or http_request or request
            local body
            if req then
                local r = req({ Url = url, Method = "GET" })
                body = r and r.Body
            else
                body = game:HttpGet(url)
            end
            local data = HttpService:JSONDecode(body)
            local best
            for _, sv in ipairs(data.data or {}) do
                if sv.id ~= game.JobId and sv.playing and sv.maxPlayers and sv.playing < sv.maxPlayers then
                    if not best or sv.playing < best.playing then best = sv end
                end
            end
            if best then
                TeleportService:TeleportToPlaceInstance(game.PlaceId, best.id, LP)
            else
                hideLoader()
                toast("t_lowest_none")
            end
        end)
        if not ok then hideLoader() toast("t_lowest_fail") end
        task.delay(4, function() lowestBusy = false end)
    end)
end)

----------------------------------------------------------------
-- หน้า: ผู้เล่น (วิ่งเร็ว)
----------------------------------------------------------------
local player = makePage("player")
local speedEnabled, speedValue, DEFAULT_SPEED = false, 50, 16
local originalSpeed = setmetatable({}, { __mode = "k" })

local function getHumanoid()
    local ch = LP.Character
    return ch and ch:FindFirstChildOfClass("Humanoid")
end
local function restoreSpeed()
    local hum = getHumanoid()
    if hum then hum.WalkSpeed = originalSpeed[hum] or DEFAULT_SPEED end
end
-- เกมมักรีเซ็ตความเร็ว จึงตั้งซ้ำทุกเฟรมขณะเปิดอยู่ (เกิดใหม่ก็ยังทำงาน)
connect(RunService.Heartbeat, function()
    if not speedEnabled then return end
    local hum = getHumanoid()
    if not hum then return end
    if originalSpeed[hum] == nil then originalSpeed[hum] = hum.WalkSpeed end
    if hum.WalkSpeed ~= speedValue then hum.WalkSpeed = speedValue end
end)

local cSpeed = newCard(player, "c_speed")
addToggle(cSpeed, "t_speed", "d_speed", function(v)
    speedEnabled = v
    if not v then restoreSpeed() end
end)
addInput(cSpeed, "t_speedv", "d_speedv", speedValue, function(txt)
    local n = tonumber(txt)
    -- รับทุกค่าไม่จำกัดเพดาน แต่ไม่รับค่าที่ไม่ใช่ตัวเลข / ติดลบ / อินฟินิตี้
    if n and n == n and n >= 0 and n ~= math.huge then speedValue = n end
    return speedValue
end)

----------------------------------------------------------------
-- หน้า: ตั้งค่า
----------------------------------------------------------------
local settings = makePage("settings")
local cWin = newCard(settings, "c_window")
addSlider(cWin, "t_scale", "d_scale", 0.5, 1.5, 0.05, 1, function(v)
    userScale = v
    fitScale()
end)

local function unload()
    speedEnabled = false
    pcall(restoreSpeed)
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    pcall(function() Gui:Destroy() end)
    genv.DragonHubUnload = nil
end
genv.DragonHubUnload = unload
addButton(cWin, "b_unload", unload)

-- ล็อก UI: เปิดแล้วลากหน้าต่าง/ปุ่มโลโก้ไม่ได้ (ปุ่มโลโก้ยังแตะเพื่อเปิดได้) ปิดสวิตช์เพื่อปลดล็อก
local cLock = newCard(settings, "c_lock")
addToggle(cLock, "t_lock", "d_lock", function(v)
    uiLocked = v
end)

----------------------------------------------------------------
-- ปุ่มโลโก้ลอย (ตอนซ่อน UI) แตะเพื่อเปิด ลากย้ายได้
----------------------------------------------------------------
local Float = new("Frame", {
    Visible = false, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -24, 0, 24),
    Size = UDim2.fromOffset(64, 64), BackgroundTransparency = 1, Parent = Gui,
})
logoBox(Float, 64, UDim2.new(), 16)
local floatHit = new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 5, Parent = Float })

local floatScale = new("UIScale", { Parent = Float })
local showToken = 0
local function setShown(v)
    showToken += 1
    local my = showToken
    if v then
        Float.Visible = false
        Win.Visible = true
        Win.GroupTransparency = 1
        winStroke.Transparency = 1
        popV.Value = 0.86
        tween(Win, 0.28, { GroupTransparency = 0 })
        tween(winStroke, 0.28, { Transparency = 0 })
        tweenE(popV, 0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Value = 1 })
    else
        tween(Win, 0.2, { GroupTransparency = 1 })
        tween(winStroke, 0.2, { Transparency = 1 })
        tweenE(popV, 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In, { Value = 0.9 })
        task.delay(0.22, function()
            if my ~= showToken then return end
            Win.Visible = false
            popV.Value = 1
            Float.Visible = true
            floatScale.Scale = 0.3
            tweenE(floatScale, 0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out, { Scale = 1 })
        end)
    end
end
makeDraggable(floatHit, Float, function() setShown(true) end)
connect(closeBtn.Activated, function() setShown(false) end)   -- กากบาท = ซ่อน UI (ไม่ลบ/ไม่ปิดสคริปต์)

----------------------------------------------------------------
-- สลับภาษา
----------------------------------------------------------------
local function setLang(l)
    lang = l
    for _, p in ipairs(i18n) do
        local obj, key, isPlaceholder = p[1], p[2], p[3]
        if isPlaceholder then obj.PlaceholderText = L[key][lang] else setText(obj, key) end
    end
    local function mark(btn, isOn)
        tween(btn.UIStroke, 0.3, {
            Color = isOn and Color3.fromRGB(255, 255, 255) or C.stroke,
            Thickness = isOn and 2 or 1,
        })
    end
    mark(thBtn, l == "th")
    mark(enBtn, l == "en")
    tween(thFlag, 0.3, { ImageTransparency = (l == "th") and 0 or 0.45 })
    tween(enFlag, 0.3, { ImageTransparency = (l == "en") and 0 or 0.45 })
    if currentPage then setText(headTitle, currentPage) end
end
connect(thBtn.Activated, function() setLang("th") end)
connect(enBtn.Activated, function() setLang("en") end)

setLang("th")
showPage("home")
setShown(true)   -- เด้งเข้าตอนเริ่มรัน
