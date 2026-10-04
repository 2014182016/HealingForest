local rawget = rawget
local rawset = rawset
local setmetatable = setmetatable

local Rect = {}
local get = tolua.initget(Rect)

Rect.__index = function(t, k)
    local value = rawget(Rect, k)
    if value == nil then
        local getter = rawget(get, k)
        if getter ~= nil then
            return getter(t)
        end
    end
    return value
end

Rect.__newindex = function(t, k, value)
    if k == "position" then
        rawset(t, "x", value.x)
        rawset(t, "y", value.y)
        return
    end
    if k == "center" then
        rawset(t, "x", value.x - t.width * 0.5)
        rawset(t, "y", value.y - t.height * 0.5)
        return
    end
    if k == "size" then
        rawset(t, "width", value.x)
        rawset(t, "height", value.y)
        return
    end
    rawset(t, k, value)
end

function Rect.New(x, y, width, height)
    return setmetatable({
        x = x or 0,
        y = y or 0,
        width = width or 0,
        height = height or 0,
    }, Rect)
end

Rect.__call = function(_, x, y, width, height)
    return Rect.New(x, y, width, height)
end

function Rect:Get()
    return self.x, self.y, self.width, self.height
end

get.position = function(self)
    return sg.Vector2.New(self.x, self.y)
end

get.center = function(self)
    return sg.Vector2.New(
        self.x + self.width * 0.5,
        self.y + self.height * 0.5)
end

get.size = function(self)
    return sg.Vector2.New(self.width, self.height)
end

UnityEngine.Rect = Rect
setmetatable(Rect, Rect)
return Rect
