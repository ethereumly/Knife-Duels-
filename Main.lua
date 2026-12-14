if _G.STARLIGHT_V7_UNLOAD then pcall(_G.STARLIGHT_V7_UNLOAD) end

local _cloneref = cloneref or function(ref) return ref end
local Players = _cloneref(game:GetService("Players"))
local Workspace = _cloneref(game:GetService("Workspace"))
local RunService = _cloneref(game:GetService("RunService"))
local UserInputService = _cloneref(game:GetService("UserInputService"))
local HttpService = _cloneref(game:GetService("HttpService"))

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local SCRIPT_TITLE = "Aveorà.fun"
local LOGO_ASSET = "rbxassetid://109176645065256"
local RECOMMENDED_FOV = 35
local UID = tostring(LocalPlayer.UserId)
local CFG_PREFIX = "AVEORA_V7_" .. UID .. "_"
local AUTO_PATH = "AVEORA_V7_" .. UID .. "_auto.json"

local LUCIDE_ICONS = {
    aim = "rbxassetid://10734886735",
    visuals = "rbxassetid://10723346959",
    settings = "rbxassetid://10734950309",
    configs = "rbxassetid://10723434711",
    logs = "rbxassetid://10723434557",
}

local function detectMobile()
    return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local IS_MOBILE = detectMobile()

local THEMES = {
    ["Soft Black"] = {
        bg = Color3.fromRGB(10, 11, 13),
        bgTransp = 0.08,
        sidebar = Color3.fromRGB(13, 14, 17),
        sidebarTransp = 0.10,
        card = Color3.fromRGB(17, 18, 22),
        cardTransp = 0.12,
        control = Color3.fromRGB(24, 26, 31),
        stroke = Color3.fromRGB(38, 41, 48),
        text = Color3.fromRGB(240, 243, 248),
        subText = Color3.fromRGB(132, 138, 150),
        accent = Color3.fromRGB(240, 243, 248),
        accentDark = Color3.fromRGB(11, 12, 15),
        trackOff = Color3.fromRGB(36, 39, 46),
    },
    ["Pitch Black"] = {
        bg = Color3.fromRGB(4, 4, 5),
        bgTransp = 0.04,
        sidebar = Color3.fromRGB(6, 6, 7),
        sidebarTransp = 0.05,
        card = Color3.fromRGB(10, 10, 12),
        cardTransp = 0.06,
        control = Color3.fromRGB(16, 16, 19),
        stroke = Color3.fromRGB(28, 28, 33),
        text = Color3.fromRGB(245, 247, 250),
        subText = Color3.fromRGB(122, 127, 138),
        accent = Color3.fromRGB(245, 247, 250),
        accentDark = Color3.fromRGB(4, 4, 5),
        trackOff = Color3.fromRGB(26, 26, 30),
    },
    ["Matte Glass"] = {
        bg = Color3.fromRGB(12, 13, 16),
        bgTransp = 0.34,
        sidebar = Color3.fromRGB(14, 15, 19),
        sidebarTransp = 0.38,
        card = Color3.fromRGB(20, 22, 27),
        cardTransp = 0.36,
        control = Color3.fromRGB(28, 30, 36),
        stroke = Color3.fromRGB(52, 56, 66),
        text = Color3.fromRGB(240, 243, 248),
        subText = Color3.fromRGB(140, 146, 158),
        accent = Color3.fromRGB(240, 243, 248),
        accentDark = Color3.fromRGB(12, 13, 16),
        trackOff = Color3.fromRGB(44, 48, 56),
    },
}

local DEFAULT_CFG = {
    Theme = "Soft Black",
    SilentAim = false,
    WallCheck = false,
    TeamCheck = false,
    ShowFOV = false,
    FOVPixels = RECOMMENDED_FOV,
    FOVStyle = 1,
    SmartHitChance = false,
    HitChance = 72,
    ShowHitTag = false,
    HitSmooth = 0.82,
    AimPartMode = "Head",
    FOVColor = {235, 240, 248},
    SpinSpeed = 1400,

    ESPEnabled = false,
    Box3D = false,
    GlowChams = false,
    ESPInfo = false,
    MaxDist = 1000,
    BoxColor = {235, 240, 248},
    ChamsPrimary = {125, 185, 245},
    ChamsSecondary = {235, 240, 248},
    TextColor = {240, 244, 250},

    StreamProof = false,
    Keybinds = {
        ToggleUI = "RightShift",
        SilentAim = "E",
        WallCheck = "None",
        SmartHitChance = "None",
        ESPEnabled = "None",
        Box3D = "None",
        GlowChams = "None",
        StreamProof = "F8",
    },
}

local function cloneData(v)
    if type(v) ~= "table" then return v end
    local copy = {}
    for k, x in pairs(v) do copy[k] = cloneData(x) end
    return copy
end

local function normalizeRgb(rgb, fb)
    local fallback = fb or {235, 240, 248}
    if typeof(rgb) == "Color3" then
        return {
            math.clamp(math.round(rgb.R * 255), 0, 255),
            math.clamp(math.round(rgb.G * 255), 0, 255),
            math.clamp(math.round(rgb.B * 255), 0, 255),
        }
    end
    if type(rgb) == "table" and #rgb >= 3 then
        return {
            math.clamp(math.round(tonumber(rgb[1]) or fallback[1]), 0, 255),
            math.clamp(math.round(tonumber(rgb[2]) or fallback[2]), 0, 255),
            math.clamp(math.round(tonumber(rgb[3]) or fallback[3]), 0, 255),
        }
    end
    return {fallback[1], fallback[2], fallback[3]}
end

local function toColor(rgb)
    local n = normalizeRgb(rgb)
    return Color3.fromRGB(n[1], n[2], n[3])
end

local function parseRGB(txt, fb)
    local r, g, b = txt:match("^%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)%s*$")
    if r and g and b then
        return {
            math.clamp(tonumber(r), 0, 255),
            math.clamp(tonumber(g), 0, 255),
            math.clamp(tonumber(b), 0, 255),
        }
    end
    return normalizeRgb(fb)
end

local Cfg = cloneData(DEFAULT_CFG)

local function sanitizeCfg()
    if type(Cfg) ~= "table" then Cfg = cloneData(DEFAULT_CFG) end
    for k, v in pairs(DEFAULT_CFG) do
        if Cfg[k] == nil then
            Cfg[k] = cloneData(v)
        elseif type(v) == "boolean" and type(Cfg[k]) ~= "boolean" then
            Cfg[k] = v
        end
    end
    if type(Cfg.Keybinds) ~= "table" then
        Cfg.Keybinds = cloneData(DEFAULT_CFG.Keybinds)
    else
        for k, v in pairs(DEFAULT_CFG.Keybinds) do
            if type(Cfg.Keybinds[k]) ~= "string" or Cfg.Keybinds[k] == "" then
                Cfg.Keybinds[k] = v
            end
        end
    end
    if not THEMES[Cfg.Theme] then Cfg.Theme = "Soft Black" end
    Cfg.FOVPixels = math.clamp(math.round(tonumber(Cfg.FOVPixels) or RECOMMENDED_FOV), 10, 600)
    Cfg.HitChance = math.clamp(math.round(tonumber(Cfg.HitChance) or 72), 10, 94)
    Cfg.FOVStyle = math.clamp(math.round(tonumber(Cfg.FOVStyle) or 1), 1, 5)
    Cfg.HitSmooth = math.clamp(tonumber(Cfg.HitSmooth) or 0.82, 0.05, 1)
    Cfg.MaxDist = math.clamp(tonumber(Cfg.MaxDist) or 1000, 50, 10000)
    Cfg.SpinSpeed = math.clamp(tonumber(Cfg.SpinSpeed) or 1400, 0, 5000)
    if Cfg.AimPartMode ~= "Head" and Cfg.AimPartMode ~= "HumanoidRootPart" then
        Cfg.AimPartMode = "Head"
    end
    Cfg.FOVColor = normalizeRgb(Cfg.FOVColor, DEFAULT_CFG.FOVColor)
    Cfg.BoxColor = normalizeRgb(Cfg.BoxColor, DEFAULT_CFG.BoxColor)
    Cfg.ChamsPrimary = normalizeRgb(Cfg.ChamsPrimary, DEFAULT_CFG.ChamsPrimary)
    Cfg.ChamsSecondary = normalizeRgb(Cfg.ChamsSecondary, DEFAULT_CFG.ChamsSecondary)
    Cfg.TextColor = normalizeRgb(Cfg.TextColor, DEFAULT_CFG.TextColor)
end

local fsOK = (type(writefile) == "function")
    and (type(readfile) == "function")
    and (type(isfile) == "function")
    and (type(listfiles) == "function")
    and (type(delfile) == "function")

local function cleanId(s)
    local out = tostring(s or ""):gsub("[^%w_%-]", "")
    return out ~= "" and out or "default"
end

local function fileFor(name)
    return CFG_PREFIX .. cleanId(name) .. ".json"
end

local function saveProfile(name)
    sanitizeCfg()
    local n = cleanId(name)
    local encoded = HttpService:JSONEncode(Cfg)
    if fsOK then pcall(writefile, fileFor(n), encoded) end
    return n
end

local function loadProfile(name)
    local n = cleanId(name)
    local p = fileFor(n)
    if not (fsOK and pcall(isfile, p) and isfile(p)) then return false end
    local okR, raw = pcall(readfile, p)
    if not okR or not raw then return false end
    local okJ, tbl = pcall(function() return HttpService:JSONDecode(raw) end)
    if not okJ or type(tbl) ~= "table" then return false end
    Cfg = cloneData(DEFAULT_CFG)
    for k, v in pairs(tbl) do
        if DEFAULT_CFG[k] ~= nil then Cfg[k] = cloneData(v) end
    end
    sanitizeCfg()
    return true
end

local function deleteProfile(name)
    local n = cleanId(name)
    local p = fileFor(n)
    if fsOK and pcall(isfile, p) and isfile(p) then
        pcall(delfile, p)
        return true
    end
    return false
end

local function renameProfile(oldName, newName)
    local o = cleanId(oldName)
    local n = cleanId(newName)
    if o == n then return saveProfile(n) end
    local oldP = fileFor(o)
    if fsOK and pcall(isfile, oldP) and isfile(oldP) then
        local okR, raw = pcall(readfile, oldP)
        if okR and raw then
            pcall(writefile, fileFor(n), raw)
            pcall(delfile, oldP)
            return n
        end
    end
    return saveProfile(n)
end

local function getProfileList()
    local list = {}
    if not fsOK then return list end
    local ok, files = pcall(listfiles, "")
    if not ok or type(files) ~= "table" then return list end
    for _, full in ipairs(files) do
        local base = tostring(full):match("([^/\\]+)$") or tostring(full)
        local nm = base:match("^" .. CFG_PREFIX .. "(.+)%.json$")
        if nm and nm ~= "auto" then table.insert(list, nm) end
    end
    table.sort(list)
    return list
end

local autoLoadState = false
local activeProfile = "default"

local function saveAutoFlag(en, nm)
    if not fsOK then return end
    pcall(writefile, AUTO_PATH, HttpService:JSONEncode({
        enabled = en and true or false,
        name = cleanId(nm or activeProfile),
    }))
end

if fsOK and pcall(isfile, AUTO_PATH) and isfile(AUTO_PATH) then
    local okR, raw = pcall(readfile, AUTO_PATH)
    if okR and raw then
        local okJ, d = pcall(function() return HttpService:JSONDecode(raw) end)
        if okJ and type(d) == "table" then
            autoLoadState = d.enabled and true or false
            if autoLoadState and d.name and loadProfile(d.name) then
                activeProfile = cleanId(d.name)
            end
        end
    end
end

sanitizeCfg()

local gui = Instance.new("ScreenGui")
gui.Name = "AveoraV7UI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = PlayerGui

-- Intro with Custom Logo, Falling Stars, and Script Name
local introOverlay = Instance.new("Frame")
introOverlay.Size = UDim2.new(1, 0, 1, 0)
introOverlay.BackgroundColor3 = Color3.fromRGB(8, 9, 11)
introOverlay.BackgroundTransparency = 0.08
introOverlay.BorderSizePixel = 0
introOverlay.ZIndex = 60
introOverlay.Parent = gui

local introCard = Instance.new("Frame")
introCard.Size = UDim2.new(0, 410, 0, 180)
introCard.AnchorPoint = Vector2.new(0.5, 0.5)
introCard.Position = UDim2.new(0.5, 0, 0.5, 0)
introCard.BackgroundColor3 = Color3.fromRGB(14, 15, 18)
introCard.BackgroundTransparency = 0.06
introCard.BorderSizePixel = 0
introCard.ClipsDescendants = true
introCard.ZIndex = 61
introCard.Parent = introOverlay
Instance.new("UICorner", introCard).CornerRadius = UDim.new(0, 14)

local introStroke = Instance.new("UIStroke", introCard)
introStroke.Color = Color3.fromRGB(40, 43, 50)
introStroke.Thickness = 1

local starHolder = Instance.new("Frame")
starHolder.Size = UDim2.new(1, 0, 1, 0)
starHolder.BackgroundTransparency = 1
starHolder.ZIndex = 62
starHolder.Parent = introCard

local stars = {}
for i = 1, 20 do
    local st = Instance.new("Frame")
    local sz = (i % 3 == 0) and 4 or 3
    st.Size = UDim2.new(0, sz, 0, sz)
    st.Position = UDim2.new((i * 0.05) % 0.94 + 0.03, 0, ((i * 0.13) % 0.85), 0)
    st.BackgroundColor3 = Color3.fromRGB(240, 244, 250)
    st.BackgroundTransparency = 0.25
    st.BorderSizePixel = 0
    st.ZIndex = 62
    st.Parent = starHolder
    Instance.new("UICorner", st).CornerRadius = UDim.new(1, 0)
    table.insert(stars, {
        obj = st,
        x = ((i * 0.05) % 0.92 + 0.04),
        y = ((i * 0.17) % 1.0),
        speed = 0.28 + ((i % 5) * 0.08),
    })
end

local logoBox = Instance.new("Frame")
logoBox.Size = UDim2.new(0, 58, 0, 58)
logoBox.Position = UDim2.new(0.5, -29, 0, 24)
logoBox.BackgroundColor3 = Color3.fromRGB(20, 22, 26)
logoBox.BorderSizePixel = 0
logoBox.ClipsDescendants = true
logoBox.ZIndex = 63
logoBox.Parent = introCard
Instance.new("UICorner", logoBox).CornerRadius = UDim.new(0, 12)

local logoStroke = Instance.new("UIStroke", logoBox)
logoStroke.Color = Color3.fromRGB(58, 62, 72)
logoStroke.Thickness = 1

local logoImg = Instance.new("ImageLabel")
logoImg.Size = UDim2.new(1, -6, 1, -6)
logoImg.Position = UDim2.new(0, 3, 0, 3)
logoImg.BackgroundTransparency = 1
logoImg.Image = LOGO_ASSET
logoImg.ScaleType = Enum.ScaleType.Fit
logoImg.ZIndex = 64
logoImg.Parent = logoBox
Instance.new("UICorner", logoImg).CornerRadius = UDim.new(0, 10)

local scriptNameLbl = Instance.new("TextLabel")
scriptNameLbl.Size = UDim2.new(1, -32, 0, 28)
scriptNameLbl.Position = UDim2.new(0, 16, 0, 92)
scriptNameLbl.BackgroundTransparency = 1
scriptNameLbl.Text = SCRIPT_TITLE
scriptNameLbl.TextColor3 = Color3.fromRGB(245, 248, 255)
scriptNameLbl.TextSize = 20
scriptNameLbl.Font = Enum.Font.GothamBold
scriptNameLbl.ZIndex = 63
scriptNameLbl.Parent = introCard

local subLoadLbl = Instance.new("TextLabel")
subLoadLbl.Size = UDim2.new(1, -32, 0, 18)
subLoadLbl.Position = UDim2.new(0, 16, 0, 124)
subLoadLbl.BackgroundTransparency = 1
subLoadLbl.Text = "Loading interface..."
subLoadLbl.TextColor3 = Color3.fromRGB(145, 152, 166)
subLoadLbl.TextSize = 11
subLoadLbl.Font = Enum.Font.Gotham
subLoadLbl.ZIndex = 63
subLoadLbl.Parent = introCard

-- FOV Visuals (5 styles, immediate fast spin)
local fovRoot = Instance.new("Frame")
fovRoot.Name = "FOVVisual"
fovRoot.AnchorPoint = Vector2.new(0.5, 0.5)
fovRoot.Position = UDim2.new(0.5, 0, 0.5, 0)
fovRoot.Size = UDim2.new(0, Cfg.FOVPixels * 2, 0, Cfg.FOVPixels * 2)
fovRoot.BackgroundTransparency = 1
fovRoot.BorderSizePixel = 0
fovRoot.Visible = false
fovRoot.Parent = gui
Instance.new("UICorner", fovRoot).CornerRadius = UDim.new(1, 0)

local fovStroke = Instance.new("UIStroke", fovRoot)
fovStroke.Thickness = 2
fovStroke.Transparency = 0

local fovRotor = Instance.new("Frame")
fovRotor.Name = "FOVRotor"
fovRotor.AnchorPoint = Vector2.new(0.5, 0.5)
fovRotor.Position = UDim2.new(0.5, 0, 0.5, 0)
fovRotor.Size = UDim2.new(1, -4, 1, -4)
fovRotor.BackgroundTransparency = 0.08
fovRotor.BorderSizePixel = 0
fovRotor.Parent = fovRoot
Instance.new("UICorner", fovRotor).CornerRadius = UDim.new(1, 0)

local rotorGrad = Instance.new("UIGradient", fovRotor)
rotorGrad.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0.00, 0.85),
    NumberSequenceKeypoint.new(0.25, 0.05),
    NumberSequenceKeypoint.new(0.50, 0.85),
    NumberSequenceKeypoint.new(0.75, 0.05),
    NumberSequenceKeypoint.new(1.00, 0.85),
})

local ringInner = Instance.new("Frame")
ringInner.AnchorPoint = Vector2.new(0.5, 0.5)
ringInner.Position = UDim2.new(0.5, 0, 0.5, 0)
ringInner.Size = UDim2.new(0.80, 0, 0.80, 0)
ringInner.BackgroundTransparency = 1
ringInner.Parent = fovRoot
Instance.new("UICorner", ringInner).CornerRadius = UDim.new(1, 0)
local ringInnerStroke = Instance.new("UIStroke", ringInner)
ringInnerStroke.Thickness = 1.6
ringInnerStroke.Transparency = 0

local diamondCore = Instance.new("Frame")
diamondCore.AnchorPoint = Vector2.new(0.5, 0.5)
diamondCore.Position = UDim2.new(0.5, 0, 0.5, 0)
diamondCore.Size = UDim2.new(0.60, 0, 0.60, 0)
diamondCore.BackgroundTransparency = 1
diamondCore.Rotation = 45
diamondCore.Parent = fovRoot
local diamondStroke = Instance.new("UIStroke", diamondCore)
diamondStroke.Thickness = 1.5
diamondStroke.Transparency = 0

local crossH = Instance.new("Frame")
crossH.AnchorPoint = Vector2.new(0.5, 0.5)
crossH.Position = UDim2.new(0.5, 0, 0.5, 0)
crossH.Size = UDim2.new(1.14, 0, 0, 2)
crossH.BorderSizePixel = 0
crossH.Parent = fovRoot

local crossV = Instance.new("Frame")
crossV.AnchorPoint = Vector2.new(0.5, 0.5)
crossV.Position = UDim2.new(0.5, 0, 0.5, 0)
crossV.Size = UDim2.new(0, 2, 1.14, 0)
crossV.BorderSizePixel = 0
crossV.Parent = fovRoot

local function setFOVStyleMode(idx)
    idx = math.clamp(math.round(tonumber(idx) or 1), 1, 5)
    Cfg.FOVStyle = idx
    ringInner.Visible = (idx == 2 or idx == 5)
    diamondCore.Visible = (idx == 3 or idx == 5)
    crossH.Visible = (idx == 4 or idx == 5)
    crossV.Visible = (idx == 4 or idx == 5)
end

-- 3D Box + Glow Chams
local espOverlay = Instance.new("Frame")
espOverlay.Name = "ESP3DOverlay"
espOverlay.Size = UDim2.new(1, 0, 1, 0)
espOverlay.BackgroundTransparency = 1
espOverlay.Parent = gui

local chamsFolder = Instance.new("Folder")
chamsFolder.Name = "GlowChamsFolder"
chamsFolder.Parent = gui

local CUBE_EDGES = {
    {1, 2}, {2, 3}, {3, 4}, {4, 1},
    {5, 6}, {6, 7}, {7, 8}, {8, 5},
    {1, 5}, {2, 6}, {3, 7}, {4, 8},
}

local espItems = {}
local connections = {}
local aimTarget = nil
local aimPlayer = nil
local aimChance = 0
local origClock = nil
local spinAngle = 0

local function viewportMid()
    local cam = Workspace.CurrentCamera or Camera
    return Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
end

local function isAlly(plr)
    if not Cfg.TeamCheck then return false end
    if plr.Team and LocalPlayer.Team then return plr.Team == LocalPlayer.Team end
    return false
end

local function aliveChar(char)
    if not char then return false end
    if char:GetAttribute("Dead") then return false end
    local hp = char:GetAttribute("HP")
    if hp and hp <= 0 then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then return false end
    return true
end

local function getTargetPart(char)
    if not char then return nil end
    if Cfg.AimPartMode == "HumanoidRootPart" then
        return char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head")
    end
    return char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
end

local function clearPath(origin, part, char)
    if not Cfg.WallCheck then return true end
    local cam = Workspace.CurrentCamera or Camera
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.IgnoreWater = true
    local excl = {cam}
    if LocalPlayer.Character then table.insert(excl, LocalPlayer.Character) end
    if char then table.insert(excl, char) end
    rp.FilterDescendantsInstances = excl
    local hit = Workspace:Raycast(origin, part.Position - origin, rp)
    if not hit then return true end
    return char and hit.Instance and hit.Instance:IsDescendantOf(char)
end

local function evalSmartChance(dist, fovDist, vis)
    local base = math.clamp(math.round(tonumber(Cfg.HitChance) or 72), 10, 94)
    if not Cfg.SmartHitChance then
        return math.min(base, 94)
    end
    local centerScore = (1 - math.clamp(fovDist / math.max(Cfg.FOVPixels, 1), 0, 1)) * 10
    local rangeScore = (dist >= 35 and dist <= 180) and 8 or (dist > 180 and 4 or 2)
    local visScore = vis and 4 or -24
    return math.clamp(math.round(52 + centerScore + rangeScore + visScore), 10, 92)
end

local function build3DCorners(root, head)
    local cf = root.CFrame
    local hw, hd = 1.35, 1.05
    local topY = (head.Position.Y + head.Size.Y * 0.5 + 0.3) - root.Position.Y
    local botY = -3.1
    local localPts = {
        Vector3.new(-hw, topY, -hd), Vector3.new(hw, topY, -hd),
        Vector3.new(hw, topY, hd),  Vector3.new(-hw, topY, hd),
        Vector3.new(-hw, botY, -hd), Vector3.new(hw, botY, -hd),
        Vector3.new(hw, botY, hd),  Vector3.new(-hw, botY, hd),
    }
    local out = {}
    for i, lp in ipairs(localPts) do out[i] = cf:PointToWorldSpace(lp) end
    return out
end

local function mountESP(plr)
    if plr == LocalPlayer or espItems[plr] then return end
    local edges = {}
    for i = 1, 12 do
        local f = Instance.new("Frame")
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.BorderSizePixel = 0
        f.BackgroundTransparency = 0.05
        f.Visible = false
        f.Parent = espOverlay
        edges[i] = f
    end

    local hl = Instance.new("Highlight")
    hl.Name = "GlowChams"
    hl.FillTransparency = 0.22
    hl.OutlineTransparency = 0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Enabled = false
    hl.Parent = chamsFolder

    local statsLbl = Instance.new("TextLabel")
    statsLbl.BackgroundTransparency = 1
    statsLbl.Size = UDim2.new(0, 175, 0, 16)
    statsLbl.AnchorPoint = Vector2.new(0.5, 1)
    statsLbl.TextSize = 11
    statsLbl.Font = Enum.Font.GothamBold
    statsLbl.TextStrokeTransparency = 0.2
    statsLbl.Visible = false
    statsLbl.Parent = espOverlay

    local pctLbl = Instance.new("TextLabel")
    pctLbl.BackgroundTransparency = 1
    pctLbl.Size = UDim2.new(0, 64, 0, 18)
    pctLbl.AnchorPoint = Vector2.new(0.5, 1)
    pctLbl.TextSize = 13
    pctLbl.Font = Enum.Font.GothamBold
    pctLbl.TextColor3 = Color3.fromRGB(235, 240, 248)
    pctLbl.TextStrokeTransparency = 0.15
    pctLbl.Visible = false
    pctLbl.Parent = espOverlay

    espItems[plr] = { edges = edges, hl = hl, statsLbl = statsLbl, pctLbl = pctLbl }
end

local function unmountESP(plr)
    local item = espItems[plr]
    if not item then return end
    for _, b in ipairs(item.edges) do pcall(function() b:Destroy() end) end
    pcall(function() item.hl:Destroy() end)
    pcall(function() item.statsLbl:Destroy() end)
    pcall(function() item.pctLbl:Destroy() end)
    espItems[plr] = nil
end

local function hideESP(item)
    for _, b in ipairs(item.edges) do b.Visible = false end
    item.hl.Enabled = false
    item.statsLbl.Visible = false
    item.pctLbl.Visible = false
end

local function drawSegment(bar, a, b, col, thick)
    local d = b - a
    local len = d.Magnitude
    if len < 1 or len > 2500 then
        bar.Visible = false
        return
    end
    local mid = (a + b) * 0.5
    bar.Visible = true
    bar.Size = UDim2.new(0, len, 0, thick)
    bar.Position = UDim2.new(0, mid.X, 0, mid.Y)
    bar.Rotation = math.deg(math.atan2(d.Y, d.X))
    bar.BackgroundColor3 = col
end

local function findBestAim()
    local bestR = Cfg.FOVPixels
    local bestPart, bestPlr, bestPct = nil, nil, 0
    local cam = Workspace.CurrentCamera or Camera
    local mid = viewportMid()
    local origin = cam.CFrame.Position
    local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LocalPlayer or isAlly(plr) then continue end
        local char = plr.Character
        if not aliveChar(char) then continue end
        local part = getTargetPart(char)
        local root = char:FindFirstChild("HumanoidRootPart")
        if not part or not root then continue end

        local sp, onScreen = cam:WorldToViewportPoint(part.Position)
        if onScreen and sp.Z > 0 then
            local fDist = (Vector2.new(sp.X, sp.Y) - mid).Magnitude
            local vis = clearPath(origin, part, char)
            if fDist <= bestR and vis then
                bestR = fDist
                bestPart = part
                bestPlr = plr
                local wDist = myRoot and (myRoot.Position - root.Position).Magnitude or 40
                bestPct = evalSmartChance(wDist, fDist, vis)
            end
        end
    end
    return bestPart, bestPlr, bestPct
end

-- Main Window (Tactile Soft Black + Centered Title + Logo + Minimize & Close Buttons)
local window = Instance.new("Frame")
window.Name = "AveoraV7Window"
window.Size = UDim2.new(0, 680, 0, 445)
window.Position = UDim2.new(0.5, -340, 0.5, -222)
window.BackgroundColor3 = Color3.fromRGB(10, 11, 13)
window.BackgroundTransparency = 0.08
window.BorderSizePixel = 0
window.Active = true
window.Visible = false
window.Parent = gui
Instance.new("UICorner", window).CornerRadius = UDim.new(0, 11)

local windowStroke = Instance.new("UIStroke", window)
windowStroke.Color = Color3.fromRGB(38, 41, 48)
windowStroke.Thickness = 1

-- Top Bar with Centered Title, Logo, Minimize (—), and Close (X)
local topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.Size = UDim2.new(1, 0, 0, 36)
topBar.Position = UDim2.new(0, 0, 0, 0)
topBar.BackgroundColor3 = Color3.fromRGB(14, 15, 18)
topBar.BackgroundTransparency = 0.1
topBar.BorderSizePixel = 0
topBar.Parent = window
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 11)

local topBarStroke = Instance.new("UIStroke", topBar)
topBarStroke.Color = Color3.fromRGB(36, 39, 46)
topBarStroke.Thickness = 1

local topTitleHolder = Instance.new("Frame")
topTitleHolder.Size = UDim2.new(0, 220, 1, 0)
topTitleHolder.AnchorPoint = Vector2.new(0.5, 0.5)
topTitleHolder.Position = UDim2.new(0.5, 0, 0.5, 0)
topTitleHolder.BackgroundTransparency = 1
topTitleHolder.Parent = topBar

local topLogo = Instance.new("ImageLabel")
topLogo.Size = UDim2.new(0, 20, 0, 20)
topLogo.Position = UDim2.new(0.5, -62, 0.5, -10)
topLogo.BackgroundTransparency = 1
topLogo.Image = LOGO_ASSET
topLogo.ScaleType = Enum.ScaleType.Fit
topLogo.Parent = topTitleHolder
Instance.new("UICorner", topLogo).CornerRadius = UDim.new(0, 5)

local topBrandLbl = Instance.new("TextLabel")
topBrandLbl.Size = UDim2.new(0, 130, 1, 0)
topBrandLbl.Position = UDim2.new(0.5, -36, 0, 0)
topBrandLbl.BackgroundTransparency = 1
topBrandLbl.Text = SCRIPT_TITLE
topBrandLbl.TextColor3 = Color3.fromRGB(240, 243, 248)
topBrandLbl.TextSize = 13
topBrandLbl.Font = Enum.Font.GothamBold
topBrandLbl.TextXAlignment = Enum.TextXAlignment.Left
topBrandLbl.Parent = topTitleHolder

local winControls = Instance.new("Frame")
winControls.Size = UDim2.new(0, 56, 0, 22)
winControls.Position = UDim2.new(1, -64, 0.5, -11)
winControls.BackgroundTransparency = 1
winControls.Parent = topBar

local minBtn = Instance.new("TextButton")
minBtn.Name = "MinimizeBtn"
minBtn.Size = UDim2.new(0, 24, 0, 22)
minBtn.Position = UDim2.new(0, 0, 0, 0)
minBtn.BackgroundColor3 = Color3.fromRGB(24, 26, 31)
minBtn.Text = "—"
minBtn.TextColor3 = Color3.fromRGB(240, 243, 248)
minBtn.TextSize = 11
minBtn.Font = Enum.Font.GothamBold
minBtn.BorderSizePixel = 0
minBtn.Parent = winControls
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 5)

local minStroke = Instance.new("UIStroke", minBtn)
minStroke.Color = Color3.fromRGB(45, 48, 56)
minStroke.Thickness = 1

local closeBtn = Instance.new("TextButton")
closeBtn.Name = "CloseBtn"
closeBtn.Size = UDim2.new(0, 24, 0, 22)
closeBtn.Position = UDim2.new(0, 30, 0, 0)
closeBtn.BackgroundColor3 = Color3.fromRGB(32, 18, 21)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(248, 130, 130)
closeBtn.TextSize = 11
closeBtn.Font = Enum.Font.GothamBold
closeBtn.BorderSizePixel = 0
closeBtn.Parent = winControls
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 5)

local closeStroke = Instance.new("UIStroke", closeBtn)
closeStroke.Color = Color3.fromRGB(75, 36, 42)
closeStroke.Thickness = 1

local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 174, 1, -36)
sidebar.Position = UDim2.new(0, 0, 0, 36)
sidebar.BackgroundColor3 = Color3.fromRGB(13, 14, 17)
sidebar.BackgroundTransparency = 0.10
sidebar.BorderSizePixel = 0
sidebar.Parent = window
Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 10)

local sidebarStroke = Instance.new("UIStroke", sidebar)
sidebarStroke.Color = Color3.fromRGB(34, 37, 44)
sidebarStroke.Thickness = 1

local function addGroupLabel(text, yPos)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -24, 0, 16)
    l.Position = UDim2.new(0, 14, 0, yPos)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = Color3.fromRGB(132, 138, 150)
    l.TextSize = 11
    l.Font = Enum.Font.GothamMedium
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = sidebar
    return l
end

local grpMain = addGroupLabel("Main", 12)
local grpVis = addGroupLabel("Visuals", 76)
local grpSet = addGroupLabel("Settings", 140)

local contentArea = Instance.new("Frame")
contentArea.Size = UDim2.new(1, -192, 1, -54)
contentArea.Position = UDim2.new(0, 182, 0, 44)
contentArea.BackgroundTransparency = 1
contentArea.Parent = window

local headerBox = Instance.new("Frame")
headerBox.Size = UDim2.new(1, 0, 0, 42)
headerBox.BackgroundTransparency = 1
headerBox.Parent = contentArea

local headerIcon = Instance.new("ImageLabel")
headerIcon.Size = UDim2.new(0, 20, 0, 20)
headerIcon.Position = UDim2.new(0, 2, 0, 6)
headerIcon.BackgroundTransparency = 1
headerIcon.Image = LUCIDE_ICONS.aim
headerIcon.Parent = headerBox

local headerTitle = Instance.new("TextLabel")
headerTitle.Size = UDim2.new(1, -36, 0, 18)
headerTitle.Position = UDim2.new(0, 30, 0, 1)
headerTitle.BackgroundTransparency = 1
headerTitle.Text = "Aim Silent"
headerTitle.TextColor3 = Color3.fromRGB(240, 243, 248)
headerTitle.TextSize = 14
headerTitle.Font = Enum.Font.GothamBold
headerTitle.TextXAlignment = Enum.TextXAlignment.Left
headerTitle.Parent = headerBox

local headerSub = Instance.new("TextLabel")
headerSub.Size = UDim2.new(1, -36, 0, 16)
headerSub.Position = UDim2.new(0, 30, 0, 21)
headerSub.BackgroundTransparency = 1
headerSub.Text = "Silent targeting and hitbox configuration"
headerSub.TextColor3 = Color3.fromRGB(132, 138, 150)
headerSub.TextSize = 11
headerSub.Font = Enum.Font.Gotham
headerSub.TextXAlignment = Enum.TextXAlignment.Left
headerSub.Parent = headerBox

local pillTabBtn = Instance.new("TextButton")
pillTabBtn.Size = UDim2.new(0, 88, 0, 24)
pillTabBtn.Position = UDim2.new(0, 0, 0, 48)
pillTabBtn.BackgroundColor3 = Color3.fromRGB(24, 26, 31)
pillTabBtn.BackgroundTransparency = 0.12
pillTabBtn.Text = "General"
pillTabBtn.TextColor3 = Color3.fromRGB(240, 243, 248)
pillTabBtn.TextSize = 11
pillTabBtn.Font = Enum.Font.GothamMedium
pillTabBtn.BorderSizePixel = 0
pillTabBtn.Parent = contentArea
Instance.new("UICorner", pillTabBtn).CornerRadius = UDim.new(0, 6)

-- Movable Toggle Button at Top Center
local toggleBtn = Instance.new("TextButton")
toggleBtn.Name = "MovableToggle"
toggleBtn.Size = UDim2.new(0, 128, 0, 32)
toggleBtn.AnchorPoint = Vector2.new(0.5, 0)
toggleBtn.Position = UDim2.new(0.5, 0, 0, 12)
toggleBtn.BackgroundColor3 = Color3.fromRGB(14, 15, 18)
toggleBtn.BackgroundTransparency = 0.08
toggleBtn.Text = SCRIPT_TITLE
toggleBtn.TextColor3 = Color3.fromRGB(240, 244, 250)
toggleBtn.TextSize = 11
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.BorderSizePixel = 0
toggleBtn.Active = true
toggleBtn.Visible = false
toggleBtn.ZIndex = 25
toggleBtn.Parent = gui
Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 8)
local toggleStroke = Instance.new("UIStroke", toggleBtn)
toggleStroke.Color = Color3.fromRGB(45, 48, 56)
toggleStroke.Thickness = 1

local tDrag, tStart, tOrigin = false, nil, nil
toggleBtn.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        tDrag = true
        tStart = inp.Position
        tOrigin = toggleBtn.Position
        inp.Changed:Connect(function()
            if inp.UserInputState == Enum.UserInputState.End then tDrag = false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(inp)
    if tDrag and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
        local d = inp.Position - tStart
        toggleBtn.Position = UDim2.new(tOrigin.X.Scale, tOrigin.X.Offset + d.X, tOrigin.Y.Scale, tOrigin.Y.Offset + d.Y)
    end
end)

local function attachDrag(frameObj)
    local dragging, dStart, dOrigin = false, nil, nil
    frameObj.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dStart = inp.Position
            dOrigin = window.Position
            inp.Changed:Connect(function()
                if inp.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local d = inp.Position - dStart
            window.Position = UDim2.new(dOrigin.X.Scale, dOrigin.X.Offset + d.X, dOrigin.Y.Scale, dOrigin.Y.Offset + d.Y)
        end
    end)
end

attachDrag(topBar)
attachDrag(sidebar)

local pages = {}
local navBtns = {}
local themedCards = {}
local themedControls = {}
local themedLabels = {}
local themedSubLabels = {}
local switchSyncers = {}
local sliderSyncers = {}
local styleCardSyncers = {}

local function applyTheme()
    local th = THEMES[Cfg.Theme] or THEMES["Soft Black"]
    window.BackgroundColor3 = th.bg
    window.BackgroundTransparency = th.bgTransp
    windowStroke.Color = th.stroke
    topBar.BackgroundColor3 = th.sidebar
    topBar.BackgroundTransparency = th.sidebarTransp
    topBarStroke.Color = th.stroke
    topBrandLbl.TextColor3 = th.text

    minBtn.BackgroundColor3 = th.control
    minBtn.TextColor3 = th.text
    minStroke.Color = th.stroke

    sidebar.BackgroundColor3 = th.sidebar
    sidebar.BackgroundTransparency = th.sidebarTransp
    sidebarStroke.Color = th.stroke

    toggleBtn.BackgroundColor3 = th.sidebar
    toggleBtn.BackgroundTransparency = th.sidebarTransp
    toggleBtn.TextColor3 = th.text
    toggleStroke.Color = th.stroke

    pillTabBtn.BackgroundColor3 = th.control
    pillTabBtn.BackgroundTransparency = math.clamp(th.cardTransp, 0.05, 0.65)
    pillTabBtn.TextColor3 = th.text

    for _, g in ipairs({grpMain, grpVis, grpSet}) do g.TextColor3 = th.subText end
    headerTitle.TextColor3 = th.text
    headerSub.TextColor3 = th.subText
    headerIcon.ImageColor3 = th.text

    for _, c in ipairs(themedCards) do
        c.BackgroundColor3 = th.card
        c.BackgroundTransparency = th.cardTransp
        local st = c:FindFirstChildOfClass("UIStroke")
        if st then st.Color = th.stroke end
    end
    for _, ctrl in ipairs(themedControls) do
        ctrl.BackgroundColor3 = th.control
        ctrl.BackgroundTransparency = math.clamp(th.cardTransp, 0.05, 0.65)
        ctrl.TextColor3 = th.text
    end
    for _, l in ipairs(themedLabels) do l.TextColor3 = th.text end
    for _, sl in ipairs(themedSubLabels) do sl.TextColor3 = th.subText end

    for name, b in pairs(navBtns) do
        local isAct = (pages[name] and pages[name].root.Visible)
        b.BackgroundColor3 = isAct and th.control or th.sidebar
        b.BackgroundTransparency = isAct and 0.08 or th.sidebarTransp
        b.TextColor3 = isAct and th.text or th.subText
        local ic = b:FindFirstChildOfClass("ImageLabel")
        if ic then ic.ImageColor3 = isAct and th.text or th.subText end
        local bLbl = b:FindFirstChildOfClass("TextLabel")
        if bLbl then bLbl.TextColor3 = isAct and th.text or th.subText end
    end

    for _, fn in ipairs(switchSyncers) do fn() end
    for _, fn in ipairs(sliderSyncers) do fn() end
    for _, fn in ipairs(styleCardSyncers) do fn() end
end

local function makeDualPage(name)
    local holder = Instance.new("Frame")
    holder.Name = name
    holder.Size = UDim2.new(1, 0, 1, -80)
    holder.Position = UDim2.new(0, 0, 0, 80)
    holder.BackgroundTransparency = 1
    holder.Visible = false
    holder.Parent = contentArea

    local function makeSecCol(xScale)
        local sec = Instance.new("ScrollingFrame")
        sec.Size = UDim2.new(0.49, 0, 1, 0)
        sec.Position = UDim2.new(xScale, 0, 0, 0)
        sec.BackgroundColor3 = Color3.fromRGB(17, 18, 22)
        sec.BackgroundTransparency = 0.12
        sec.BorderSizePixel = 0
        sec.ScrollBarThickness = 2
        sec.ScrollBarImageColor3 = Color3.fromRGB(70, 75, 86)
        sec.CanvasSize = UDim2.new(0, 0, 0, 0)
        sec.AutomaticCanvasSize = Enum.AutomaticSize.Y
        sec.Parent = holder
        Instance.new("UICorner", sec).CornerRadius = UDim.new(0, 8)
        local colStroke = Instance.new("UIStroke", sec)
        colStroke.Color = Color3.fromRGB(36, 39, 46)
        colStroke.Thickness = 1
        table.insert(themedCards, sec)

        local pad = Instance.new("UIPadding", sec)
        pad.PaddingLeft = UDim.new(0, 12)
        pad.PaddingRight = UDim.new(0, 12)
        pad.PaddingTop = UDim.new(0, 10)
        pad.PaddingBottom = UDim.new(0, 10)

        local lay = Instance.new("UIListLayout", sec)
        lay.Padding = UDim.new(0, 7)

        local secLbl = Instance.new("TextLabel")
        secLbl.Size = UDim2.new(1, 0, 0, 16)
        secLbl.BackgroundTransparency = 1
        secLbl.Text = "SECTION"
        secLbl.TextColor3 = Color3.fromRGB(132, 138, 150)
        secLbl.TextSize = 10
        secLbl.Font = Enum.Font.GothamBold
        secLbl.TextXAlignment = Enum.TextXAlignment.Left
        secLbl.Parent = sec
        table.insert(themedSubLabels, secLbl)

        return sec
    end

    local leftCol = makeSecCol(0)
    local rightCol = makeSecCol(0.51)
    pages[name] = { root = holder, left = leftCol, right = rightCol }
    return leftCol, rightCol
end

local pageMeta = {
    ["Aim Silent"] = { sub = "Silent targeting and hitbox configuration", pill = "General", icon = LUCIDE_ICONS.aim },
    ["Visuals"] = { sub = "3D box, glow chams, and ESP info", pill = "Overlay", icon = LUCIDE_ICONS.visuals },
    ["Settings"] = { sub = "Themes and editable keybinds", pill = "Settings", icon = LUCIDE_ICONS.settings },
    ["Configs"] = { sub = "Per-account profiles, reload, and auto load", pill = "Profiles", icon = LUCIDE_ICONS.configs },
    ["Changelogs"] = { sub = "Latest script updates and fixes", pill = "Updates", icon = LUCIDE_ICONS.logs },
}

local function selectTab(name)
    for k, p in pairs(pages) do p.root.Visible = (k == name) end
    local m = pageMeta[name]
    if m then
        headerTitle.Text = name
        headerSub.Text = m.sub
        pillTabBtn.Text = m.pill
        headerIcon.Image = m.icon
    end
    applyTheme()
end

local navSpecs = {
    { name = "Aim Silent", y = 32, icon = LUCIDE_ICONS.aim },
    { name = "Visuals", y = 96, icon = LUCIDE_ICONS.visuals },
    { name = "Settings", y = 160, icon = LUCIDE_ICONS.settings },
    { name = "Configs", y = 192, icon = LUCIDE_ICONS.configs },
    { name = "Changelogs", y = 224, icon = LUCIDE_ICONS.logs },
}

for _, spec in ipairs(navSpecs) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -16, 0, 28)
    b.Position = UDim2.new(0, 8, 0, spec.y)
    b.BackgroundColor3 = Color3.fromRGB(13, 14, 17)
    b.BackgroundTransparency = 0.10
    b.Text = ""
    b.BorderSizePixel = 0
    b.Parent = sidebar
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)

    local ic = Instance.new("ImageLabel")
    ic.Size = UDim2.new(0, 14, 0, 14)
    ic.Position = UDim2.new(0, 10, 0.5, -7)
    ic.BackgroundTransparency = 1
    ic.Image = spec.icon
    ic.Parent = b

    local bLbl = Instance.new("TextLabel")
    bLbl.Size = UDim2.new(1, -34, 1, 0)
    bLbl.Position = UDim2.new(0, 30, 0, 0)
    bLbl.BackgroundTransparency = 1
    bLbl.Text = spec.name
    bLbl.TextColor3 = Color3.fromRGB(150, 155, 166)
    bLbl.TextSize = 12
    bLbl.Font = Enum.Font.GothamMedium
    bLbl.TextXAlignment = Enum.TextXAlignment.Left
    bLbl.TextTruncate = Enum.TextTruncate.AtEnd
    bLbl.Parent = b

    navBtns[spec.name] = b
    b.MouseButton1Click:Connect(function() selectTab(spec.name) end)
end

local listeningKey = nil
local kbRefreshers = {}

local function addSwitch(parent, title, desc, kbKey, getter, setter)
    local th = THEMES[Cfg.Theme] or THEMES["Soft Black"]
    local hasDesc = desc ~= nil and desc ~= ""
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, hasDesc and 42 or 28)
    row.BackgroundTransparency = 1
    row.Parent = parent

    local rightReserve = (not IS_MOBILE and kbKey) and 92 or 44
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -rightReserve, 0, 17)
    lbl.Position = UDim2.new(0, 0, 0, hasDesc and 1 or 5)
    lbl.BackgroundTransparency = 1
    lbl.Text = title
    lbl.TextColor3 = th.text
    lbl.TextSize = 12
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.Parent = row
    table.insert(themedLabels, lbl)

    if hasDesc then
        local dLbl = Instance.new("TextLabel")
        dLbl.Size = UDim2.new(1, -46, 0, 16)
        dLbl.Position = UDim2.new(0, 0, 0, 21)
        dLbl.BackgroundTransparency = 1
        dLbl.Text = desc
        dLbl.TextColor3 = th.subText
        dLbl.TextSize = 10
        dLbl.Font = Enum.Font.Gotham
        dLbl.TextXAlignment = Enum.TextXAlignment.Left
        dLbl.TextTruncate = Enum.TextTruncate.AtEnd
        dLbl.Parent = row
        table.insert(themedSubLabels, dLbl)
    end

    local track = Instance.new("TextButton")
    track.Size = UDim2.new(0, 38, 0, 20)
    track.Position = UDim2.new(1, -38, 0.5, -10)
    track.Text = ""
    track.BorderSizePixel = 0
    track.Parent = row
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.BorderSizePixel = 0
    knob.Parent = track
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local function syncSwitch()
        local curTh = THEMES[Cfg.Theme] or THEMES["Soft Black"]
        local on = getter() and true or false
        track.BackgroundColor3 = on and curTh.accent or curTh.trackOff
        knob.BackgroundColor3 = on and curTh.accentDark or curTh.text
        knob.Position = on and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
    end
    syncSwitch()
    table.insert(switchSyncers, syncSwitch)

    track.MouseButton1Click:Connect(function()
        setter(not getter())
        syncSwitch()
    end)

    if (not IS_MOBILE) and kbKey then
        local kbBtn = Instance.new("TextButton")
        kbBtn.Size = UDim2.new(0, 44, 0, 20)
        kbBtn.Position = UDim2.new(1, -86, 0.5, -10)
        kbBtn.BackgroundColor3 = th.control
        kbBtn.TextColor3 = th.subText
        kbBtn.TextSize = 10
        kbBtn.Font = Enum.Font.GothamMedium
        kbBtn.BorderSizePixel = 0
        kbBtn.Parent = row
        Instance.new("UICorner", kbBtn).CornerRadius = UDim.new(0, 5)
        table.insert(themedControls, kbBtn)

        local function syncKb()
            kbBtn.Text = tostring(Cfg.Keybinds[kbKey] or "None")
        end
        syncKb()
        kbRefreshers[kbKey] = syncKb

        kbBtn.MouseButton1Click:Connect(function()
            listeningKey = kbKey
            kbBtn.Text = "..."
        end)
    end

    return syncSwitch
end

local function addSlider(parent, label, minVal, maxVal, getter, setter, suffix)
    local th = THEMES[Cfg.Theme] or THEMES["Soft Black"]
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 36)
    row.BackgroundTransparency = 1
    row.Parent = parent

    local nameLbl = Instance.new("TextLabel")
    nameLbl.Size = UDim2.new(0.7, 0, 0, 16)
    nameLbl.Position = UDim2.new(0, 0, 0, 0)
    nameLbl.BackgroundTransparency = 1
    nameLbl.Text = label
    nameLbl.TextColor3 = th.text
    nameLbl.TextSize = 12
    nameLbl.Font = Enum.Font.GothamMedium
    nameLbl.TextXAlignment = Enum.TextXAlignment.Left
    nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
    nameLbl.Parent = row
    table.insert(themedLabels, nameLbl)

    local valLbl = Instance.new("TextLabel")
    valLbl.Size = UDim2.new(0.28, 0, 0, 16)
    valLbl.Position = UDim2.new(0.72, 0, 0, 0)
    valLbl.BackgroundTransparency = 1
    valLbl.TextColor3 = th.subText
    valLbl.TextSize = 11
    valLbl.Font = Enum.Font.GothamMedium
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.Parent = row
    table.insert(themedSubLabels, valLbl)

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, 0, 0, 3)
    track.Position = UDim2.new(0, 0, 0, 24)
    track.BackgroundColor3 = th.trackOff
    track.BorderSizePixel = 0
    track.Parent = row

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 11, 0, 11)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new(0, 0, 0.5, 0)
    knob.BackgroundColor3 = th.accent
    knob.BorderSizePixel = 0
    knob.Parent = track
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local function syncSlider()
        local curTh = THEMES[Cfg.Theme] or THEMES["Soft Black"]
        track.BackgroundColor3 = curTh.trackOff
        knob.BackgroundColor3 = curTh.accent
        local cur = math.clamp(math.round(tonumber(getter()) or minVal), minVal, maxVal)
        local ratio = (cur - minVal) / math.max(maxVal - minVal, 1)
        knob.Position = UDim2.new(ratio, 0, 0.5, 0)
        valLbl.Text = tostring(cur) .. (suffix or "")
    end
    syncSlider()
    table.insert(sliderSyncers, syncSlider)

    local draggingS = false
    track.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            draggingS = true
            local r = math.clamp((inp.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
            setter(math.clamp(math.round(minVal + r * (maxVal - minVal)), minVal, maxVal))
            syncSlider()
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if draggingS and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local r = math.clamp((inp.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
            setter(math.clamp(math.round(minVal + r * (maxVal - minVal)), minVal, maxVal))
            syncSlider()
        end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            draggingS = false
        end
    end)

    return syncSlider
end

local function addRgbInput(parent, label, getter, setter)
    local th = THEMES[Cfg.Theme] or THEMES["Soft Black"]
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 28)
    row.BackgroundTransparency = 1
    row.Parent = parent

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.42, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = th.text
    lbl.TextSize = 11
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.Parent = row
    table.insert(themedLabels, lbl)

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(0.55, 0, 0, 22)
    box.Position = UDim2.new(0.45, 0, 0.5, -11)
    box.BackgroundColor3 = th.control
    box.TextColor3 = th.text
    box.TextSize = 10
    box.Font = Enum.Font.Code
    box.BorderSizePixel = 0
    box.ClearTextOnFocus = false
    box.Parent = row
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
    table.insert(themedControls, box)

    local function syncC()
        local t = normalizeRgb(getter())
        box.Text = string.format("%d, %d, %d", t[1], t[2], t[3])
    end
    syncC()
    box.FocusLost:Connect(function()
        setter(parseRGB(box.Text, getter()))
        syncC()
    end)
    return syncC
end

local function addKeybindEditor(parent, label, kbKey, presets)
    local th = THEMES[Cfg.Theme] or THEMES["Soft Black"]
    local block = Instance.new("Frame")
    block.Size = UDim2.new(1, 0, 0, (presets and #presets > 0) and 48 or 28)
    block.BackgroundColor3 = th.control
    block.BackgroundTransparency = 0.2
    block.BorderSizePixel = 0
    block.Parent = parent
    Instance.new("UICorner", block).CornerRadius = UDim.new(0, 6)
    table.insert(themedCards, block)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.58, -8, 0, 20)
    lbl.Position = UDim2.new(0, 8, 0, 4)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = th.text
    lbl.TextSize = 11
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.Parent = block
    table.insert(themedLabels, lbl)

    local bindBtn = Instance.new("TextButton")
    bindBtn.Size = UDim2.new(0, 76, 0, 20)
    bindBtn.Position = UDim2.new(1, -82, 0, 4)
    bindBtn.BackgroundColor3 = th.card
    bindBtn.TextColor3 = th.text
    bindBtn.TextSize = 10
    bindBtn.Font = Enum.Font.GothamBold
    bindBtn.BorderSizePixel = 0
    bindBtn.Parent = block
    Instance.new("UICorner", bindBtn).CornerRadius = UDim.new(0, 5)
    table.insert(themedControls, bindBtn)

    local function refreshBind()
        bindBtn.Text = tostring(Cfg.Keybinds[kbKey] or "None")
    end
    refreshBind()

    local prevRefresh = kbRefreshers[kbKey]
    kbRefreshers[kbKey] = function()
        if prevRefresh then prevRefresh() end
        refreshBind()
    end

    bindBtn.MouseButton1Click:Connect(function()
        listeningKey = kbKey
        bindBtn.Text = "Press Key..."
    end)

    if presets and #presets > 0 then
        local pRow = Instance.new("Frame")
        pRow.Size = UDim2.new(1, -16, 0, 18)
        pRow.Position = UDim2.new(0, 8, 0, 26)
        pRow.BackgroundTransparency = 1
        pRow.Parent = block

        local count = #presets
        local gap = 4
        local totalGap = gap * (count - 1)
        for idx, pName in ipairs(presets) do
            local pb = Instance.new("TextButton")
            pb.Size = UDim2.new(1 / count, -totalGap / count, 1, 0)
            pb.Position = UDim2.new((idx - 1) / count, (idx - 1) * (gap - totalGap / count), 0, 0)
            pb.BackgroundColor3 = th.card
            pb.TextColor3 = th.subText
            pb.Text = pName
            pb.TextSize = 9
            pb.Font = Enum.Font.GothamMedium
            pb.BorderSizePixel = 0
            pb.Parent = pRow
            Instance.new("UICorner", pb).CornerRadius = UDim.new(0, 4)
            table.insert(themedControls, pb)

            pb.MouseButton1Click:Connect(function()
                Cfg.Keybinds[kbKey] = pName
                if kbRefreshers[kbKey] then kbRefreshers[kbKey]() end
            end)
        end
    end
end

local aimL, aimR = makeDualPage("Aim Silent")
local visL, visR = makeDualPage("Visuals")
local setL, setR = makeDualPage("Settings")
local cfgL, cfgR = makeDualPage("Configs")
local logL, logR = makeDualPage("Changelogs")

-- Aim Silent Left Column
local syncSilent = addSwitch(aimL, "Aim Silent", nil, "SilentAim", function() return Cfg.SilentAim end, function(v) Cfg.SilentAim = v end)
local syncWall = addSwitch(aimL, "Wall Check", nil, "WallCheck", function() return Cfg.WallCheck end, function(v) Cfg.WallCheck = v end)
local syncDrawFov = addSwitch(aimL, "Draw FOV", nil, nil, function() return Cfg.ShowFOV end, function(v) Cfg.ShowFOV = v end)
local syncSmart = addSwitch(aimL, "Hit Chances Smart", "Dynamic hit % below 100%", "SmartHitChance", function() return Cfg.SmartHitChance end, function(v) Cfg.SmartHitChance = v end)
local syncTag = addSwitch(aimL, "Hit % Over Target", nil, nil, function() return Cfg.ShowHitTag end, function(v) Cfg.ShowHitTag = v end)

local fovRow = Instance.new("Frame")
fovRow.Size = UDim2.new(1, 0, 0, 28)
fovRow.BackgroundTransparency = 1
fovRow.Parent = aimL

local fovLbl = Instance.new("TextLabel")
fovLbl.Size = UDim2.new(0.18, 0, 1, 0)
fovLbl.BackgroundTransparency = 1
fovLbl.Text = "FOV"
fovLbl.TextColor3 = Color3.fromRGB(240, 243, 248)
fovLbl.TextSize = 12
fovLbl.Font = Enum.Font.GothamMedium
fovLbl.TextXAlignment = Enum.TextXAlignment.Left
fovLbl.Parent = fovRow
table.insert(themedLabels, fovLbl)

local fovBox = Instance.new("TextBox")
fovBox.Size = UDim2.new(0, 46, 0, 22)
fovBox.Position = UDim2.new(0.19, 0, 0.5, -11)
fovBox.BackgroundColor3 = Color3.fromRGB(24, 26, 31)
fovBox.Text = tostring(Cfg.FOVPixels)
fovBox.TextColor3 = Color3.fromRGB(240, 243, 248)
fovBox.TextSize = 11
fovBox.Font = Enum.Font.GothamBold
fovBox.BorderSizePixel = 0
fovBox.Parent = fovRow
Instance.new("UICorner", fovBox).CornerRadius = UDim.new(0, 6)
table.insert(themedControls, fovBox)

local recTag = Instance.new("TextLabel")
recTag.Size = UDim2.new(0.54, 0, 1, 0)
recTag.Position = UDim2.new(0.46, 0, 0, 0)
recTag.BackgroundTransparency = 1
recTag.Text = "recommended 35"
recTag.TextColor3 = Color3.fromRGB(132, 138, 150)
recTag.TextSize = 10
recTag.Font = Enum.Font.Gotham
recTag.TextXAlignment = Enum.TextXAlignment.Right
recTag.Parent = fovRow
table.insert(themedSubLabels, recTag)

fovBox.FocusLost:Connect(function()
    local n = tonumber(fovBox.Text)
    if n then Cfg.FOVPixels = math.clamp(math.round(n), 10, 600) end
    fovBox.Text = tostring(Cfg.FOVPixels)
end)

local syncChanceSlider = addSlider(aimL, "Hit Chances Smart", 10, 94, function() return Cfg.HitChance end, function(v) Cfg.HitChance = math.min(v, 94) end, "%")

-- Aim Silent Right Column: Target Part + FOV Style + RGB + Stream Proof
local partPanel = Instance.new("Frame")
partPanel.Size = UDim2.new(1, 0, 0, 56)
partPanel.BackgroundColor3 = Color3.fromRGB(24, 26, 31)
partPanel.BackgroundTransparency = 0.15
partPanel.BorderSizePixel = 0
partPanel.Parent = aimR
Instance.new("UICorner", partPanel).CornerRadius = UDim.new(0, 7)

local partHeader = Instance.new("TextLabel")
partHeader.Size = UDim2.new(1, -16, 0, 16)
partHeader.Position = UDim2.new(0, 10, 0, 4)
partHeader.BackgroundTransparency = 1
partHeader.Text = "Aim Target Part"
partHeader.TextColor3 = Color3.fromRGB(240, 243, 248)
partHeader.TextSize = 11
partHeader.Font = Enum.Font.GothamBold
partHeader.TextXAlignment = Enum.TextXAlignment.Left
partHeader.Parent = partPanel
table.insert(themedLabels, partHeader)

local partRow = Instance.new("Frame")
partRow.Size = UDim2.new(1, -16, 0, 24)
partRow.Position = UDim2.new(0, 8, 0, 24)
partRow.BackgroundTransparency = 1
partRow.Parent = partPanel

local partModes = {
    { id = "Head", label = "Head" },
    { id = "HumanoidRootPart", label = "HumanoidRootPart" },
}
local partBtns = {}

local function syncPartButtons()
    local curTh = THEMES[Cfg.Theme] or THEMES["Soft Black"]
    partPanel.BackgroundColor3 = curTh.control
    partPanel.BackgroundTransparency = math.clamp(curTh.cardTransp, 0.05, 0.65)
    for _, pm in ipairs(partModes) do
        local btn = partBtns[pm.id]
        if btn then
            local act = (Cfg.AimPartMode == pm.id)
            btn.BackgroundColor3 = act and curTh.accent or curTh.card
            btn.BackgroundTransparency = act and 0.05 or math.clamp(curTh.cardTransp, 0.05, 0.65)
            btn.TextColor3 = act and curTh.accentDark or curTh.text
        end
    end
end
table.insert(styleCardSyncers, syncPartButtons)

for idx, pm in ipairs(partModes) do
    local pb = Instance.new("TextButton")
    pb.Size = UDim2.new(0.485, 0, 1, 0)
    pb.Position = UDim2.new((idx - 1) * 0.515, 0, 0, 0)
    pb.Text = pm.label
    pb.TextSize = 10
    pb.Font = Enum.Font.GothamMedium
    pb.BorderSizePixel = 0
    pb.Parent = partRow
    Instance.new("UICorner", pb).CornerRadius = UDim.new(0, 5)
    partBtns[pm.id] = pb
    pb.MouseButton1Click:Connect(function()
        Cfg.AimPartMode = pm.id
        syncPartButtons()
    end)
end

local stylePanel = Instance.new("Frame")
stylePanel.Size = UDim2.new(1, 0, 0, 96)
stylePanel.BackgroundColor3 = Color3.fromRGB(24, 26, 31)
stylePanel.BackgroundTransparency = 0.15
stylePanel.BorderSizePixel = 0
stylePanel.Parent = aimR
Instance.new("UICorner", stylePanel).CornerRadius = UDim.new(0, 7)

local styleHeader = Instance.new("TextLabel")
styleHeader.Size = UDim2.new(1, -16, 0, 16)
styleHeader.Position = UDim2.new(0, 10, 0, 5)
styleHeader.BackgroundTransparency = 1
styleHeader.Text = "FOV Style"
styleHeader.TextColor3 = Color3.fromRGB(240, 243, 248)
styleHeader.TextSize = 11
styleHeader.Font = Enum.Font.GothamBold
styleHeader.TextXAlignment = Enum.TextXAlignment.Left
styleHeader.Parent = stylePanel
table.insert(themedLabels, styleHeader)

local styleGrid = Instance.new("Frame")
styleGrid.Size = UDim2.new(1, -16, 0, 64)
styleGrid.Position = UDim2.new(0, 8, 0, 25)
styleGrid.BackgroundTransparency = 1
styleGrid.Parent = stylePanel

local gl = Instance.new("UIGridLayout", styleGrid)
gl.CellSize = UDim2.new(0.315, 0, 0, 29)
gl.CellPadding = UDim2.new(0.025, 0, 0, 6)

local styleBtns = {}
local function syncStyleButtons()
    local curTh = THEMES[Cfg.Theme] or THEMES["Soft Black"]
    stylePanel.BackgroundColor3 = curTh.control
    stylePanel.BackgroundTransparency = math.clamp(curTh.cardTransp, 0.05, 0.65)
    for i, b in ipairs(styleBtns) do
        local on = (i == Cfg.FOVStyle)
        b.BackgroundColor3 = on and curTh.accent or curTh.card
        b.BackgroundTransparency = on and 0.05 or math.clamp(curTh.cardTransp, 0.05, 0.65)
        b.TextColor3 = on and curTh.accentDark or curTh.text
    end
end
table.insert(styleCardSyncers, syncStyleButtons)

for i = 1, 5 do
    local sb = Instance.new("TextButton")
    sb.Text = "Style " .. tostring(i)
    sb.TextSize = 11
    sb.Font = Enum.Font.GothamMedium
    sb.BorderSizePixel = 0
    sb.Parent = styleGrid
    Instance.new("UICorner", sb).CornerRadius = UDim.new(0, 6)
    styleBtns[i] = sb
    sb.MouseButton1Click:Connect(function()
        setFOVStyleMode(i)
        syncStyleButtons()
    end)
end

local syncFovRgb = addRgbInput(aimR, "FOV RGB", function() return Cfg.FOVColor end, function(v) Cfg.FOVColor = v end)
local syncStream = addSwitch(aimR, "Stream Proof", "Hides ESP, FOV, and menu during recording", "StreamProof", function() return Cfg.StreamProof end, function(v) Cfg.StreamProof = v end)

-- Visuals Columns (3D Box, Glow Chams, ESP Info & RGB)
local syncEsp = addSwitch(visL, "ESP Enabled", nil, "ESPEnabled", function() return Cfg.ESPEnabled end, function(v) Cfg.ESPEnabled = v end)
local syncBox3D = addSwitch(visL, "3D Box", nil, "Box3D", function() return Cfg.Box3D end, function(v) Cfg.Box3D = v end)
local syncChams = addSwitch(visL, "Glow Chams", nil, "GlowChams", function() return Cfg.GlowChams end, function(v) Cfg.GlowChams = v end)
local syncInfo = addSwitch(visL, "Name & Distance", nil, nil, function() return Cfg.ESPInfo end, function(v) Cfg.ESPInfo = v end)

local syncBoxRgb = addRgbInput(visR, "3D Box RGB", function() return Cfg.BoxColor end, function(v) Cfg.BoxColor = v end)
local syncChamsRgb1 = addRgbInput(visR, "Glow Fill RGB", function() return Cfg.ChamsPrimary end, function(v) Cfg.ChamsPrimary = v end)
local syncChamsRgb2 = addRgbInput(visR, "Glow Edge RGB", function() return Cfg.ChamsSecondary end, function(v) Cfg.ChamsSecondary = v end)
local syncTextRgb = addRgbInput(visR, "Info Text RGB", function() return Cfg.TextColor end, function(v) Cfg.TextColor = v end)

-- Settings Tab: Themes (Left) + Editable Keybinds (Right)
local themeCard = Instance.new("Frame")
themeCard.Size = UDim2.new(1, 0, 0, 108)
themeCard.BackgroundColor3 = Color3.fromRGB(24, 26, 31)
themeCard.BackgroundTransparency = 0.15
themeCard.BorderSizePixel = 0
themeCard.Parent = setL
Instance.new("UICorner", themeCard).CornerRadius = UDim.new(0, 7)

local themeTitle = Instance.new("TextLabel")
themeTitle.Size = UDim2.new(1, -16, 0, 18)
themeTitle.Position = UDim2.new(0, 10, 0, 6)
themeTitle.BackgroundTransparency = 1
themeTitle.Text = "Themes"
themeTitle.TextColor3 = Color3.fromRGB(240, 243, 248)
themeTitle.TextSize = 12
themeTitle.Font = Enum.Font.GothamBold
themeTitle.TextXAlignment = Enum.TextXAlignment.Left
themeTitle.Parent = themeCard
table.insert(themedLabels, themeTitle)

local themeGrid = Instance.new("Frame")
themeGrid.Size = UDim2.new(1, -16, 0, 72)
themeGrid.Position = UDim2.new(0, 8, 0, 28)
themeGrid.BackgroundTransparency = 1
themeGrid.Parent = themeCard

local tgl = Instance.new("UIGridLayout", themeGrid)
tgl.CellSize = UDim2.new(0.485, 0, 0, 32)
tgl.CellPadding = UDim2.new(0.03, 0, 0, 6)

local themeNames = {"Soft Black", "Pitch Black", "Matte Glass"}
local themeBtns = {}
local function syncThemeButtons()
    local curTh = THEMES[Cfg.Theme] or THEMES["Soft Black"]
    themeCard.BackgroundColor3 = curTh.control
    themeCard.BackgroundTransparency = math.clamp(curTh.cardTransp, 0.05, 0.65)
    for _, tName in ipairs(themeNames) do
        local btn = themeBtns[tName]
        if btn then
            local act = (Cfg.Theme == tName)
            btn.BackgroundColor3 = act and curTh.accent or curTh.card
            btn.BackgroundTransparency = act and 0.05 or math.clamp(curTh.cardTransp, 0.05, 0.65)
            btn.TextColor3 = act and curTh.accentDark or curTh.text
        end
    end
end
table.insert(styleCardSyncers, syncThemeButtons)

for _, tName in ipairs(themeNames) do
    local tb = Instance.new("TextButton")
    tb.Text = tName
    tb.TextSize = 11
    tb.Font = Enum.Font.GothamMedium
    tb.BorderSizePixel = 0
    tb.Parent = themeGrid
    Instance.new("UICorner", tb).CornerRadius = UDim.new(0, 6)
    themeBtns[tName] = tb
    tb.MouseButton1Click:Connect(function()
        Cfg.Theme = tName
        applyTheme()
    end)
end

local kbHintLbl = Instance.new("TextLabel")
kbHintLbl.Size = UDim2.new(1, 0, 0, 32)
kbHintLbl.BackgroundTransparency = 1
kbHintLbl.Text = "Click any keybind button and press a key (or pick E / RightShift / LeftAlt / RightAlt)."
kbHintLbl.TextColor3 = Color3.fromRGB(132, 138, 150)
kbHintLbl.TextSize = 10
kbHintLbl.Font = Enum.Font.Gotham
kbHintLbl.TextWrapped = true
kbHintLbl.TextXAlignment = Enum.TextXAlignment.Left
kbHintLbl.Parent = setL
table.insert(themedSubLabels, kbHintLbl)

addKeybindEditor(setR, "Toggle Menu", "ToggleUI", {"RightShift", "LeftAlt", "RightAlt", "E"})
addKeybindEditor(setR, "Silent Aim", "SilentAim", {"E", "RightShift", "None"})
addKeybindEditor(setR, "Wall Check", "WallCheck", {"None", "E", "RightAlt"})
addKeybindEditor(setR, "ESP Enabled", "ESPEnabled", {"None", "RightShift", "RightAlt"})
addKeybindEditor(setR, "3D Box", "Box3D", {"None", "E", "LeftAlt"})
addKeybindEditor(setR, "Glow Chams", "GlowChams", {"None", "RightAlt", "None"})

-- Configs Columns (With Reload + Save / Delete / Rename / Reset / Auto Load / Export / Import)
local cfgNameBox = Instance.new("TextBox")
cfgNameBox.Size = UDim2.new(1, 0, 0, 28)
cfgNameBox.BackgroundColor3 = Color3.fromRGB(24, 26, 31)
cfgNameBox.Text = activeProfile
cfgNameBox.PlaceholderText = "Config name..."
cfgNameBox.TextColor3 = Color3.fromRGB(240, 243, 248)
cfgNameBox.TextSize = 11
cfgNameBox.Font = Enum.Font.GothamMedium
cfgNameBox.BorderSizePixel = 0
cfgNameBox.ClearTextOnFocus = false
cfgNameBox.Parent = cfgL
Instance.new("UICorner", cfgNameBox).CornerRadius = UDim.new(0, 6)
table.insert(themedControls, cfgNameBox)

local cfgRow1 = Instance.new("Frame")
cfgRow1.Size = UDim2.new(1, 0, 0, 26)
cfgRow1.BackgroundTransparency = 1
cfgRow1.Parent = cfgL

local saveCfgBtn = Instance.new("TextButton")
saveCfgBtn.Size = UDim2.new(0.315, 0, 1, 0)
saveCfgBtn.Position = UDim2.new(0, 0, 0, 0)
saveCfgBtn.BackgroundColor3 = Color3.fromRGB(24, 26, 31)
saveCfgBtn.Text = "Save"
saveCfgBtn.TextColor3 = Color3.fromRGB(240, 243, 248)
saveCfgBtn.TextSize = 11
saveCfgBtn.Font = Enum.Font.GothamBold
saveCfgBtn.BorderSizePixel = 0
saveCfgBtn.Parent = cfgRow1
Instance.new("UICorner", saveCfgBtn).CornerRadius = UDim.new(0, 6)
table.insert(themedControls, saveCfgBtn)

local reloadCfgBtn = Instance.new("TextButton")
reloadCfgBtn.Size = UDim2.new(0.315, 0, 1, 0)
reloadCfgBtn.Position = UDim2.new(0.3425, 0, 0, 0)
reloadCfgBtn.BackgroundColor3 = Color3.fromRGB(24, 26, 31)
reloadCfgBtn.Text = "Reload"
reloadCfgBtn.TextColor3 = Color3.fromRGB(240, 243, 248)
reloadCfgBtn.TextSize = 11
reloadCfgBtn.Font = Enum.Font.GothamBold
reloadCfgBtn.BorderSizePixel = 0
reloadCfgBtn.Parent = cfgRow1
Instance.new("UICorner", reloadCfgBtn).CornerRadius = UDim.new(0, 6)
table.insert(themedControls, reloadCfgBtn)

local delCfgBtn = Instance.new("TextButton")
delCfgBtn.Size = UDim2.new(0.315, 0, 1, 0)
delCfgBtn.Position = UDim2.new(0.685, 0, 0, 0)
delCfgBtn.BackgroundColor3 = Color3.fromRGB(24, 26, 31)
delCfgBtn.Text = "Delete"
delCfgBtn.TextColor3 = Color3.fromRGB(240, 243, 248)
delCfgBtn.TextSize = 11
delCfgBtn.Font = Enum.Font.GothamBold
delCfgBtn.BorderSizePixel = 0
delCfgBtn.Parent = cfgRow1
Instance.new("UICorner", delCfgBtn).CornerRadius = UDim.new(0, 6)
table.insert(themedControls, delCfgBtn)

local cfgRow2 = Instance.new("Frame")
cfgRow2.Size = UDim2.new(1, 0, 0, 26)
cfgRow2.BackgroundTransparency = 1
cfgRow2.Parent = cfgL

local renCfgBtn = Instance.new("TextButton")
renCfgBtn.Size = UDim2.new(0.485, 0, 1, 0)
renCfgBtn.Position = UDim2.new(0, 0, 0, 0)
renCfgBtn.BackgroundColor3 = Color3.fromRGB(24, 26, 31)
renCfgBtn.Text = "Rename"
renCfgBtn.TextColor3 = Color3.fromRGB(240, 243, 248)
renCfgBtn.TextSize = 11
renCfgBtn.Font = Enum.Font.GothamMedium
renCfgBtn.BorderSizePixel = 0
renCfgBtn.Parent = cfgRow2
Instance.new("UICorner", renCfgBtn).CornerRadius = UDim.new(0, 6)
table.insert(themedControls, renCfgBtn)

local resetCfgBtn = Instance.new("TextButton")
resetCfgBtn.Size = UDim2.new(0.485, 0, 1, 0)
resetCfgBtn.Position = UDim2.new(0.515, 0, 0, 0)
resetCfgBtn.BackgroundColor3 = Color3.fromRGB(24, 26, 31)
resetCfgBtn.Text = "Reset"
resetCfgBtn.TextColor3 = Color3.fromRGB(240, 243, 248)
resetCfgBtn.TextSize = 11
resetCfgBtn.Font = Enum.Font.GothamMedium
resetCfgBtn.BorderSizePixel = 0
resetCfgBtn.Parent = cfgRow2
Instance.new("UICorner", resetCfgBtn).CornerRadius = UDim.new(0, 6)
table.insert(themedControls, resetCfgBtn)

local syncAutoLoad = addSwitch(cfgL, "Auto Load", nil, nil, function() return autoLoadState end, function(v)
    autoLoadState = v and true or false
    saveAutoFlag(autoLoadState, activeProfile)
end)

local cfgStatus = Instance.new("TextLabel")
cfgStatus.Size = UDim2.new(1, 0, 0, 18)
cfgStatus.BackgroundTransparency = 1
cfgStatus.Text = "ID: " .. UID .. " (" .. (IS_MOBILE and "Mobile" or "PC") .. ")"
cfgStatus.TextColor3 = Color3.fromRGB(132, 138, 150)
cfgStatus.TextSize = 10
cfgStatus.Font = Enum.Font.Gotham
cfgStatus.TextXAlignment = Enum.TextXAlignment.Left
cfgStatus.TextTruncate = Enum.TextTruncate.AtEnd
cfgStatus.Parent = cfgR
table.insert(themedSubLabels, cfgStatus)

local cfgScroll = Instance.new("ScrollingFrame")
cfgScroll.Size = UDim2.new(1, 0, 0, 82)
cfgScroll.BackgroundTransparency = 1
cfgScroll.ScrollBarThickness = 0
cfgScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
cfgScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
cfgScroll.Parent = cfgR
Instance.new("UIListLayout", cfgScroll).Padding = UDim.new(0, 5)

local jsonBox = Instance.new("TextBox")
jsonBox.Size = UDim2.new(1, 0, 0, 42)
jsonBox.BackgroundColor3 = Color3.fromRGB(24, 26, 31)
jsonBox.Text = ""
jsonBox.PlaceholderText = "JSON preset..."
jsonBox.TextColor3 = Color3.fromRGB(240, 243, 248)
jsonBox.TextSize = 10
jsonBox.Font = Enum.Font.Code
jsonBox.MultiLine = true
jsonBox.TextWrapped = true
jsonBox.BorderSizePixel = 0
jsonBox.ClearTextOnFocus = false
jsonBox.Parent = cfgR
Instance.new("UICorner", jsonBox).CornerRadius = UDim.new(0, 6)
table.insert(themedControls, jsonBox)

local ioRow = Instance.new("Frame")
ioRow.Size = UDim2.new(1, 0, 0, 24)
ioRow.BackgroundTransparency = 1
ioRow.Parent = cfgR

local expBtn = Instance.new("TextButton")
expBtn.Size = UDim2.new(0.485, 0, 1, 0)
expBtn.Position = UDim2.new(0, 0, 0, 0)
expBtn.BackgroundColor3 = Color3.fromRGB(24, 26, 31)
expBtn.Text = "Export"
expBtn.TextColor3 = Color3.fromRGB(240, 243, 248)
expBtn.TextSize = 11
expBtn.Font = Enum.Font.GothamMedium
expBtn.BorderSizePixel = 0
expBtn.Parent = ioRow
Instance.new("UICorner", expBtn).CornerRadius = UDim.new(0, 6)
table.insert(themedControls, expBtn)

local impBtn = Instance.new("TextButton")
impBtn.Size = UDim2.new(0.485, 0, 1, 0)
impBtn.Position = UDim2.new(0.515, 0, 0, 0)
impBtn.BackgroundColor3 = Color3.fromRGB(24, 26, 31)
impBtn.Text = "Import"
impBtn.TextColor3 = Color3.fromRGB(240, 243, 248)
impBtn.TextSize = 11
impBtn.Font = Enum.Font.GothamMedium
impBtn.BorderSizePixel = 0
impBtn.Parent = ioRow
Instance.new("UICorner", impBtn).CornerRadius = UDim.new(0, 6)
table.insert(themedControls, impBtn)

-- Changelogs Page
local logLinesL = {
    "v7.3 - Added Config Reload & clean UI without loader bars",
    "v7.2 - Added Minimize (—) and Close (X) top bar buttons",
    "v7.1 - Tactile soft black UI & Aveorà.fun title",
    "v7.1 - Custom logo in intro and top bar",
}
for _, txt in ipairs(logLinesL) do
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 20)
    l.BackgroundTransparency = 1
    l.Text = "• " .. txt
    l.TextColor3 = Color3.fromRGB(240, 243, 248)
    l.TextSize = 11
    l.Font = Enum.Font.GothamMedium
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextTruncate = Enum.TextTruncate.AtEnd
    l.Parent = logL
    table.insert(themedLabels, l)
end

local logLinesR = {
    "v7.1 - Dedicated Settings tab for Themes & Keybinds",
    "v7.0 - Aim Target Part set to Head & HumanoidRootPart",
    "v6.0 - Dark & Transparent function tabs",
    "v4.0 - Per-account configs, export & auto load",
}
for _, txt in ipairs(logLinesR) do
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 20)
    l.BackgroundTransparency = 1
    l.Text = "• " .. txt
    l.TextColor3 = Color3.fromRGB(132, 138, 150)
    l.TextSize = 11
    l.Font = Enum.Font.Gotham
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextTruncate = Enum.TextTruncate.AtEnd
    l.Parent = logR
    table.insert(themedSubLabels, l)
end

local selectedCfg = activeProfile

local function refreshAllControls()
    sanitizeCfg()
    fovBox.Text = tostring(Cfg.FOVPixels)
    setFOVStyleMode(Cfg.FOVStyle)
    syncChanceSlider()
    syncFovRgb()
    syncBoxRgb()
    syncChamsRgb1()
    syncChamsRgb2()
    syncTextRgb()
    for _, fn in pairs(kbRefreshers) do fn() end
    applyTheme()
end

local function refreshConfigList()
    local curTh = THEMES[Cfg.Theme] or THEMES["Soft Black"]
    for _, ch in ipairs(cfgScroll:GetChildren()) do
        if ch:IsA("TextButton") then ch:Destroy() end
    end
    for _, nm in ipairs(getProfileList()) do
        local item = Instance.new("TextButton")
        item.Size = UDim2.new(1, 0, 0, 24)
        item.BackgroundColor3 = (nm == selectedCfg) and curTh.accent or curTh.control
        item.Text = nm .. (nm == activeProfile and " [Active]" or "")
        item.TextColor3 = (nm == selectedCfg) and curTh.accentDark or curTh.text
        item.TextSize = 11
        item.Font = Enum.Font.GothamMedium
        item.BorderSizePixel = 0
        item.Parent = cfgScroll
        Instance.new("UICorner", item).CornerRadius = UDim.new(0, 6)

        item.MouseButton1Click:Connect(function()
            selectedCfg = nm
            cfgNameBox.Text = nm
            if loadProfile(nm) then
                activeProfile = nm
                if autoLoadState then saveAutoFlag(true, activeProfile) end
                refreshAllControls()
                cfgStatus.Text = "Loaded: " .. nm
            else
                cfgStatus.Text = "Failed to load: " .. nm
            end
            refreshConfigList()
        end)
    end
end

saveCfgBtn.MouseButton1Click:Connect(function()
    local saved = saveProfile(cfgNameBox.Text)
    activeProfile = saved
    selectedCfg = saved
    cfgNameBox.Text = saved
    if autoLoadState then saveAutoFlag(true, saved) end
    cfgStatus.Text = "Saved: " .. saved
    refreshConfigList()
end)

reloadCfgBtn.MouseButton1Click:Connect(function()
    local target = cleanId(cfgNameBox.Text ~= "" and cfgNameBox.Text or (selectedCfg ~= "" and selectedCfg or activeProfile))
    if loadProfile(target) then
        activeProfile = target
        selectedCfg = target
        cfgNameBox.Text = target
        if autoLoadState then saveAutoFlag(true, target) end
        refreshAllControls()
        cfgStatus.Text = "Reloaded: " .. target
    else
        refreshConfigList()
        cfgStatus.Text = "No saved file: " .. target
    end
    refreshConfigList()
end)

delCfgBtn.MouseButton1Click:Connect(function()
    local targetDel = cleanId(selectedCfg ~= "" and selectedCfg or cfgNameBox.Text)
    if deleteProfile(targetDel) then
        if activeProfile == targetDel then activeProfile = "default" end
        if selectedCfg == targetDel then selectedCfg = "default" end
        if autoLoadState then saveAutoFlag(true, activeProfile) end
        cfgStatus.Text = "Deleted: " .. targetDel
    else
        cfgStatus.Text = "Not found: " .. targetDel
    end
    refreshConfigList()
end)

renCfgBtn.MouseButton1Click:Connect(function()
    local oldTarget = cleanId(selectedCfg ~= "" and selectedCfg or activeProfile)
    local newName = renameProfile(oldTarget, cfgNameBox.Text)
    activeProfile = newName
    selectedCfg = newName
    cfgNameBox.Text = newName
    if autoLoadState then saveAutoFlag(true, newName) end
    cfgStatus.Text = "Renamed: " .. newName
    refreshConfigList()
end)

resetCfgBtn.MouseButton1Click:Connect(function()
    Cfg = cloneData(DEFAULT_CFG)
    refreshAllControls()
    cfgStatus.Text = "Reset to default"
end)

expBtn.MouseButton1Click:Connect(function()
    sanitizeCfg()
    local enc = HttpService:JSONEncode(Cfg)
    jsonBox.Text = enc
    if type(setclipboard) == "function" then pcall(setclipboard, enc) end
    cfgStatus.Text = "Exported JSON"
end)

impBtn.MouseButton1Click:Connect(function()
    local okJ, tbl = pcall(function() return HttpService:JSONDecode(jsonBox.Text) end)
    if okJ and type(tbl) == "table" then
        Cfg = cloneData(DEFAULT_CFG)
        for k, v in pairs(tbl) do
            if DEFAULT_CFG[k] ~= nil then Cfg[k] = cloneData(v) end
        end
        refreshAllControls()
        cfgStatus.Text = "Imported JSON"
    else
        cfgStatus.Text = "Invalid JSON"
    end
end)

refreshConfigList()
refreshAllControls()
selectTab("Aim Silent")

minBtn.MouseButton1Click:Connect(function()
    window.Visible = false
    toggleBtn.Visible = true
end)

closeBtn.MouseButton1Click:Connect(function()
    if _G.STARLIGHT_V7_UNLOAD then
        pcall(_G.STARLIGHT_V7_UNLOAD)
    end
end)

toggleBtn.MouseButton1Click:Connect(function()
    window.Visible = not window.Visible
end)

table.insert(connections, UserInputService.InputBegan:Connect(function(inp, gpe)
    if inp.UserInputType == Enum.UserInputType.Keyboard then
        local kName = inp.KeyCode.Name
        if listeningKey then
            if inp.KeyCode == Enum.KeyCode.Escape or inp.KeyCode == Enum.KeyCode.Backspace then
                Cfg.Keybinds[listeningKey] = "None"
            else
                Cfg.Keybinds[listeningKey] = kName
            end
            if kbRefreshers[listeningKey] then kbRefreshers[listeningKey]() end
            listeningKey = nil
            return
        end
        if not gpe and not IS_MOBILE then
            if kName == tostring(Cfg.Keybinds.ToggleUI) then
                window.Visible = not window.Visible
            elseif kName == tostring(Cfg.Keybinds.SilentAim) then
                Cfg.SilentAim = not Cfg.SilentAim
                syncSilent()
            elseif kName == tostring(Cfg.Keybinds.WallCheck) then
                Cfg.WallCheck = not Cfg.WallCheck
                syncWall()
            elseif kName == tostring(Cfg.Keybinds.SmartHitChance) then
                Cfg.SmartHitChance = not Cfg.SmartHitChance
                syncSmart()
            elseif kName == tostring(Cfg.Keybinds.ESPEnabled) then
                Cfg.ESPEnabled = not Cfg.ESPEnabled
                syncEsp()
            elseif kName == tostring(Cfg.Keybinds.Box3D) then
                Cfg.Box3D = not Cfg.Box3D
                syncBox3D()
            elseif kName == tostring(Cfg.Keybinds.GlowChams) then
                Cfg.GlowChams = not Cfg.GlowChams
                syncChams()
            elseif kName == tostring(Cfg.Keybinds.StreamProof) then
                Cfg.StreamProof = not Cfg.StreamProof
                syncStream()
            end
        end
    end
end))

local function renderStep(dt)
    if introOverlay.Visible then
        for _, st in ipairs(stars) do
            st.y += st.speed * dt
            if st.y > 1.05 then
                st.y = -0.05
            end
            st.obj.Position = UDim2.new(st.x, 0, st.y, 0)
        end
    end

    local cam = Workspace.CurrentCamera or Camera
    local mid = viewportMid()
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")

    aimTarget, aimPlayer, aimChance = findBestAim()
    local locked = aimTarget ~= nil

    if Cfg.SmartHitChance and locked and aimPlayer and aimPlayer.Character then
        local tRoot = aimPlayer.Character:FindFirstChild("HumanoidRootPart")
        if tRoot and myRoot then
            local dist = (myRoot.Position - tRoot.Position).Magnitude
            local sp, _ = cam:WorldToViewportPoint(aimTarget.Position)
            local fDist = (Vector2.new(sp.X, sp.Y) - mid).Magnitude
            Cfg.HitChance = evalSmartChance(dist, fDist, true)
            syncChanceSlider()
        end
    end

    local hidden = Cfg.StreamProof == true
    local fovCol = toColor(Cfg.FOVColor)
    local boxCol = toColor(Cfg.BoxColor)
    local chams1 = toColor(Cfg.ChamsPrimary)
    local chams2 = toColor(Cfg.ChamsSecondary)
    local txtCol = toColor(Cfg.TextColor)

    local rate = locked and (Cfg.SpinSpeed * 1.65) or Cfg.SpinSpeed
    spinAngle = (spinAngle + (rate * dt)) % 360

    setFOVStyleMode(Cfg.FOVStyle)
    fovRoot.Visible = (not hidden) and Cfg.ShowFOV and Cfg.SilentAim
    fovRoot.Size = UDim2.new(0, Cfg.FOVPixels * 2, 0, Cfg.FOVPixels * 2)
    fovRoot.Position = UDim2.new(0, mid.X, 0, mid.Y)
    fovStroke.Color = fovCol
    fovRotor.BackgroundColor3 = fovCol
    rotorGrad.Rotation = spinAngle
    ringInnerStroke.Color = fovCol
    diamondStroke.Color = fovCol
    crossH.BackgroundColor3 = fovCol
    crossV.BackgroundColor3 = fovCol
    diamondCore.Rotation = 45 + spinAngle * 0.5

    for plr, item in pairs(espItems) do
        local char = plr.Character
        local head = char and char:FindFirstChild("Head")
        local root = char and char:FindFirstChild("HumanoidRootPart")

        if (not hidden) and Cfg.ESPEnabled and not isAlly(plr) and head and root and aliveChar(char) then
            local dist = myRoot and (myRoot.Position - root.Position).Magnitude or 0
            if dist <= Cfg.MaxDist then
                item.hl.Enabled = Cfg.GlowChams
                if Cfg.GlowChams then
                    item.hl.Adornee = char
                    item.hl.FillColor = chams1
                    item.hl.OutlineColor = chams2
                end

                local topSp, topVis = cam:WorldToViewportPoint(head.Position + Vector3.new(0, 0.55, 0))
                if topVis and topSp.Z > 0 then
                    if Cfg.Box3D then
                        local corners = build3DCorners(root, head)
                        local sPts = {}
                        local allOk = true
                        for i = 1, 8 do
                            local sp, vis = cam:WorldToViewportPoint(corners[i])
                            if sp.Z <= 0 or not vis then allOk = false end
                            sPts[i] = Vector2.new(sp.X, sp.Y)
                        end
                        if allOk then
                            for idx, edge in ipairs(CUBE_EDGES) do
                                local isVert = (edge[1] <= 4 and edge[2] > 4)
                                drawSegment(item.edges[idx], sPts[edge[1]], sPts[edge[2]], boxCol, isVert and 1.8 or 1.4)
                            end
                        else
                            for _, b in ipairs(item.edges) do b.Visible = false end
                        end
                    else
                        for _, b in ipairs(item.edges) do b.Visible = false end
                    end

                    if Cfg.ESPInfo then
                        item.statsLbl.Text = string.format("%s [%d]", plr.DisplayName, math.floor(dist))
                        item.statsLbl.Position = UDim2.new(0, topSp.X, 0, topSp.Y - 4)
                        item.statsLbl.TextColor3 = txtCol
                        item.statsLbl.Visible = true
                    else
                        item.statsLbl.Visible = false
                    end

                    if Cfg.ShowHitTag and locked and aimPlayer == plr then
                        item.pctLbl.Text = tostring(aimChance) .. "%"
                        item.pctLbl.Position = UDim2.new(0, topSp.X, 0, topSp.Y - 20)
                        item.pctLbl.Visible = true
                    else
                        item.pctLbl.Visible = false
                    end
                else
                    for _, b in ipairs(item.edges) do b.Visible = false end
                    item.statsLbl.Visible = false
                    item.pctLbl.Visible = false
                end
            else
                hideESP(item)
            end
        else
            hideESP(item)
        end
    end
end

if hookfunction and debug and debug.info then
    pcall(function()
        origClock = hookfunction(os.clock, function(...)
            if Cfg.SilentAim and aimTarget and aimTarget.Parent then
                pcall(function()
                    for i = 1, 12 do
                        local fn = debug.info(i, "f")
                        if not fn then break end
                        local fname = debug.info(fn, "n")
                        if fname == "AttemptThrow" or tostring(fname):find("Throw") then
                            local cam = Workspace.CurrentCamera or Camera
                            local oldcf = cam.CFrame
                            local look = CFrame.lookAt(cam.CFrame.Position, aimTarget.Position)
                            cam.CFrame = oldcf:Lerp(look, Cfg.HitSmooth or 0.82)
                            task.defer(function()
                                RunService.RenderStepped:Wait()
                                cam.CFrame = oldcf
                            end)
                            break
                        end
                    end
                end)
            end
            return origClock(...)
        end)
    end)
end

for _, p in ipairs(Players:GetPlayers()) do mountESP(p) end
table.insert(connections, Players.PlayerAdded:Connect(mountESP))
table.insert(connections, Players.PlayerRemoving:Connect(unmountESP))
table.insert(connections, RunService.RenderStepped:Connect(renderStep))

task.spawn(function()
    local elapsed = 0
    while elapsed < 3.5 do
        elapsed += RunService.RenderStepped:Wait()
        subLoadLbl.Text = "Loading interface..."
    end
    introOverlay.Visible = false
    window.Visible = true
    toggleBtn.Visible = true
end)

_G.STARLIGHT_V7_UNLOAD = function()
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    for plr in pairs(espItems) do unmountESP(plr) end
    pcall(function() chamsFolder:Destroy() end)
    if origClock and hookfunction then
        pcall(function() hookfunction(os.clock, origClock) end)
    end
    pcall(function() gui:Destroy() end)
    _G.STARLIGHT_V7_UNLOAD = nil
end
