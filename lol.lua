--// Fling Things and People: визуальный скрипт
--// Однотонное серое небо, FOV 120, твои паллеты цвета #6725cb из материала Cracked Lava

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

------------------------------------------------------------------
-- НАСТРОЙКИ
------------------------------------------------------------------
local FOV             = 120
local SKY_COLOR       = Color3.fromRGB(128, 128, 128)
local DOME_DIST       = 1020
local PALLET_COLOR    = Color3.fromHex("#6725cb")
local PALLET_MATERIAL = Enum.Material.CrackedLava
local PALLET_KEYWORD  = "pallet"
local TOYS_FOLDER     = LocalPlayer.Name .. "SpawnedInToys"

------------------------------------------------------------------
-- НЕБО ОДНИМ ЦВЕТОМ (освещение игры не меняется)
------------------------------------------------------------------
local dome = Instance.new("Model")
dome.Name = "FlatSky"

local SIZE  = 2048
local THICK = 1
local faces = {
    { Vector3.new( DOME_DIST, 0, 0), Vector3.new(THICK, SIZE, SIZE) },
    { Vector3.new(-DOME_DIST, 0, 0), Vector3.new(THICK, SIZE, SIZE) },
    { Vector3.new(0,  DOME_DIST, 0), Vector3.new(SIZE, THICK, SIZE) },
    { Vector3.new(0, -DOME_DIST, 0), Vector3.new(SIZE, THICK, SIZE) },
    { Vector3.new(0, 0,  DOME_DIST), Vector3.new(SIZE, SIZE, THICK) },
    { Vector3.new(0, 0, -DOME_DIST), Vector3.new(SIZE, SIZE, THICK) },
}

local walls = {}
for i, f in ipairs(faces) do
    local p = Instance.new("Part")
    p.Name       = "SkyWall" .. i
    p.Anchored   = true
    p.CanCollide = false
    p.CanTouch   = false
    p.CanQuery   = false
    p.CastShadow = false
    p.Material   = Enum.Material.SmoothPlastic
    p.Color      = SKY_COLOR
    p.Size       = f[2]
    p.Parent     = dome
    walls[i] = { part = p, offset = f[1] }
end

local flat = Instance.new("Highlight")
flat.Adornee             = dome
flat.FillColor           = SKY_COLOR
flat.FillTransparency    = 0
flat.OutlineTransparency = 1
flat.DepthMode           = Enum.HighlightDepthMode.Occluded
flat.Parent              = dome

dome.Parent = workspace.CurrentCamera

RunService.RenderStepped:Connect(function()
    local pos = workspace.CurrentCamera.CFrame.Position
    for _, w in ipairs(walls) do
        w.part.CFrame = CFrame.new(pos + w.offset)
    end
end)

------------------------------------------------------------------
-- FOV 120
------------------------------------------------------------------
RunService.RenderStepped:Connect(function()
    local cam = workspace.CurrentCamera
    if cam and cam.FieldOfView ~= FOV then
        cam.FieldOfView = FOV
    end
end)

------------------------------------------------------------------
-- ПАЛЕТЫ
------------------------------------------------------------------
local function isPallet(obj)
    return string.find(string.lower(obj.Name), PALLET_KEYWORD, 1, true) ~= nil
end

local function paintPart(part)
    if not part:IsA("BasePart") then
        return
    end
    part.Color    = PALLET_COLOR
    part.Material = PALLET_MATERIAL

    for _, d in ipairs(part:GetChildren()) do
        if d:IsA("Texture") or d:IsA("Decal") then
            d.Transparency = 1
        end
    end

    part:GetPropertyChangedSignal("Color"):Connect(function()
        if part.Color ~= PALLET_COLOR then
            part.Color = PALLET_COLOR
        end
    end)
    part:GetPropertyChangedSignal("Material"):Connect(function()
        if part.Material ~= PALLET_MATERIAL then
            part.Material = PALLET_MATERIAL
        end
    end)
end

local function paintPallet(toy)
    if not isPallet(toy) then
        return
    end
    paintPart(toy)
    for _, d in ipairs(toy:GetDescendants()) do
        paintPart(d)
    end
    toy.DescendantAdded:Connect(paintPart)
end

local function hookToysFolder(folder)
    for _, toy in ipairs(folder:GetChildren()) do
        paintPallet(toy)
    end
    folder.ChildAdded:Connect(function(toy)
        task.wait(0.1)
        paintPallet(toy)
    end)
end

local existing = workspace:FindFirstChild(TOYS_FOLDER)
if existing then
    hookToysFolder(existing)
end

workspace.ChildAdded:Connect(function(child)
    if child.Name == TOYS_FOLDER then
        hookToysFolder(child)
    end
end)

print("[Visuals] однотонное небо, FOV 120, паллеты #6725cb / Cracked Lava")