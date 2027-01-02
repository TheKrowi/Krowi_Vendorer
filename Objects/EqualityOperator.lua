-- [[ Namespaces ]] --
local _, addon = ...;
local objects = addon.Objects;
objects.EqualityOperator = {};
local equalityOperator = objects.EqualityOperator;

equalityOperator.List = {
    "<",
    "<=",
    "==",
    ">=",
    ">"
};

-- Saved in the rules: a new one takes the next number, none changes or comes back
equalityOperator.Enum = {
    LessThan = 1,
    LessThanOrEqualTo = 2,
    EqualTo = 3,
    GreaterThanOrEqualTo = 4,
    GreaterThan = 5
};

equalityOperator.Func = {
    function(a, b) return a < b; end,
    function(a, b) return a <= b; end,
    function(a, b) return a == b; end,
    function(a, b) return a >= b; end,
    function(a, b) return a > b; end,
}