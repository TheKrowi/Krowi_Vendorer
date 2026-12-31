-- [[ Namespaces ]] --
local _, addon = ...
addon.Options = {Window = {}}
local window = addon.Options.Window
local settings = addon.Settings

-- One row of the options window, in the interface Krowi_Options reads (Libs/Krowi_Options/RowMixins.lua's header).
-- Fields:
--   Type, Label, Description     the last two a text or a function
--   Key                          a setting's key (Settings/Declarations.lua), its Id too
--   Id                           for a row that is no setting; it gives its own Get and Set, and GetDefault when it has one
--   Values                       a dropdown's {{value, text}, ...}, or a function
--   Hidden, Disabled             a value or a function
--   Parent                       the option it hangs under
--   ButtonText, Confirm, Placeholder   as the library reads them; ButtonText a text or a function
local Option = {}
Option.__index = Option

local function Evaluate(value)
    if type(value) == "function" then
        return value()
    end
    return value
end

function window.NewOption(fields)
    fields.Id = fields.Id or fields.Key
    if fields.Parent then
        fields.Indent = 1
    end
    return setmetatable(fields, Option)
end

function Option:GetLabel()
    return Evaluate(self.Label) or ""
end

function Option:GetDescription()
    return Evaluate(self.Description) or ""
end

function Option:IsHidden()
    return Evaluate(self.Hidden) and true or false
end

function Option:IsDisabled()
    if self.Parent and not self.Parent:Get() then
        return true
    end
    return Evaluate(self.Disabled) and true or false
end

function Option:GetParent()
    return self.Parent
end

function Option:GetNeedsReload()
    return false
end

function Option:GetValues()
    return Evaluate(self.Values)
end

function Option:GetButtonText()
    return Evaluate(self.ButtonText) or self:GetLabel()
end

function Option:FormatValue(value)
    if type(value) == "boolean" then
        return value and addon.Util.L["Checked"] or addon.Util.L["Unchecked"]
    end
    for _, pair in ipairs(self.Type == "select" and self:GetValues() or {}) do
        if pair[1] == value then
            return pair[2]
        end
    end
    return tostring(value)
end

function Option:Get()
    if self.Key then
        return settings.Get(self.Key)
    end
end

function Option:Set(value)
    if self.Key then
        settings.Set(self.Key, value)
    end
end

-- Whether it has a default, and the default
function Option:GetDefault()
    if self.Key then
        return true, settings.Declaration(self.Key).Default
    end
    return false
end

function Option:IsChanged()
    local hasDefault, default = self:GetDefault()
    return hasDefault and self:Get() ~= default
end

function Option:Reset()
    local hasDefault, default = self:GetDefault()
    if hasDefault then
        self:Set(default)
    end
end