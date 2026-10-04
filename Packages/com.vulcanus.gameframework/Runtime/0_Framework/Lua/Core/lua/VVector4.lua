-- GameFramework VM-local extensions; preserve the shared ToLua value table.
return function(Vector4)
    local min, max = math.min, math.max
    function Vector4.Min(lhs, rhs)
        return Vector4.New(min(lhs.x, rhs.x), min(lhs.y, rhs.y), min(lhs.z, rhs.z), min(lhs.w, rhs.w))
    end

    function Vector4.Max(lhs, rhs)
        return Vector4.New(max(lhs.x, rhs.x), max(lhs.y, rhs.y), max(lhs.z, rhs.z), max(lhs.w, rhs.w))
    end

end
