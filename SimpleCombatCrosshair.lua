local ADDON_NAME, CombatCrosshair = ...

CombatCrosshair.frame = CreateFrame("Frame")
CombatCrosshairDB = CombatCrosshairDB or {}

local DEFAULT_SIZE = 15
local MIN_SIZE = 8
local MAX_SIZE = 120

local function EnsureDefaults()
    if type(CombatCrosshairDB.size) ~= "number" then
        CombatCrosshairDB.size = DEFAULT_SIZE
    end
end

function CombatCrosshair:SetCrosshairSize(size)
    local clampedSize = math.max(MIN_SIZE, math.min(MAX_SIZE, size))
    CombatCrosshairDB.size = clampedSize

    if self.crosshair then
        self.crosshair:SetScale(clampedSize / DEFAULT_SIZE)
    end

    return clampedSize
end

local function HandleSlashCommand(msg)
    local value = tonumber((msg or ""):match("^%s*(.-)%s*$"))

    if not value then
        print("CombatCrosshair: usage /scc <size> (" .. MIN_SIZE .. "-" .. MAX_SIZE .. ")")
        print("CombatCrosshair: current size is " .. (CombatCrosshairDB.size or DEFAULT_SIZE))
        return
    end

    local applied = CombatCrosshair:SetCrosshairSize(value)
    print("CombatCrosshair: size set to " .. applied)
end

SLASH_COMBATCROSSHAIR1 = "/scc"
SlashCmdList["COMBATCROSSHAIR"] = HandleSlashCommand

function PlayerEnterCombat(self, event, ...)
    if event == "PLAYER_REGEN_DISABLED" then
        print("CombatCrosshair: Player has entered combat.")
        CombatCrosshair:ShowCrosshair()
    elseif event == "PLAYER_REGEN_ENABLED" then
        CombatCrosshair:HideCrosshair()
    end
end

CombatCrosshair.frame:SetScript("OnEvent", PlayerEnterCombat)
CombatCrosshair.frame:RegisterEvent("PLAYER_REGEN_DISABLED")
CombatCrosshair.frame:RegisterEvent("PLAYER_REGEN_ENABLED")

function CombatCrosshair:ShowCrosshair()
    EnsureDefaults()

    if not self.crosshair then
        self.crosshair = CreateFrame("Frame", nil, UIParent)
        self.crosshair:SetSize(DEFAULT_SIZE, DEFAULT_SIZE)
        self.crosshair:SetPoint("CENTER", UIParent, "CENTER", 0, -10)

        local armLength = 15
        local thickness = 3
        local outlineSize = 2
        local red, green, blue, alpha = 0, 1, 0, 0.9

        local function createArm(width, height, xOffset, yOffset)
            local outline = self.crosshair:CreateTexture(nil, "BACKGROUND")
            outline:SetColorTexture(0, 0, 0, 0.9)
            outline:SetSize(width + (outlineSize * 2), height + (outlineSize * 2))
            outline:SetPoint("CENTER", self.crosshair, "CENTER", xOffset, yOffset)

            local arm = self.crosshair:CreateTexture(nil, "ARTWORK")
            arm:SetColorTexture(red, green, blue, alpha)
            arm:SetSize(width, height)
            arm:SetPoint("CENTER", self.crosshair, "CENTER", xOffset, yOffset)
            return arm
        end

        -- Horizontal arms
        createArm(armLength, thickness, -(armLength / 2), 0)
        createArm(armLength, thickness, (armLength / 2), 0)

        -- Vertical arms
        createArm(thickness, armLength, 0, (armLength / 2))
        createArm(thickness, armLength, 0, -(armLength / 2))
    end

    self.crosshair:SetScale(CombatCrosshairDB.size / DEFAULT_SIZE)
    self.crosshair:Show()
end

function CombatCrosshair:HideCrosshair()
    if self.crosshair then
        self.crosshair:Hide()
    end
end