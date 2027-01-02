-- [[ Namespaces ]] --
local _, addon = ...

-- How much the item tooltip says. The numbers are saved: a new one takes the next, none changes or comes back
addon.Objects.TooltipDetail = {
    None = 1,
    Basic = 2,
    Rules = 3,
    Detailed = 4,
}