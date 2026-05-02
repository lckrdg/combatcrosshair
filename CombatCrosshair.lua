local ADDON_NAME, CombatCrosshair = ...

CombatCrosshair.frame = CreateFrame("Frame")
CombatCrosshairDB = CombatCrosshairDB or {}

local defaults = {
    enabled = true,
}

local function copyDefaults(src, dst)
    for k, v in pairs(src) do
        if type(v) == "table" then
            dst[k] = dst[k] or {}
            copyDefaults(v, dst[k])
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
end

local function OnAddonLoaded(_, event, name)
    if event ~= "ADDON_LOADED" or name ~= ADDON_NAME then
        return
    end

    copyDefaults(defaults, CombatCrosshairDB)
    print("|cff00ff00CombatCrosshair|r loaded. /reload if needed.")
end

CombatCrosshair.frame:SetScript("OnEvent", OnAddonLoaded)
CombatCrosshair.frame:RegisterEvent("ADDON_LOADED")
