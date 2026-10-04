-- GameFramework VM-local extensions; preserve the shared ToLua value table.
return function(Color)
    local min, max = math.min, math.max
    local originalHSVToRGB = Color.HSVToRGB
    function Color.HSVToRGB(H, S, V, hdr)
        local color = originalHSVToRGB(H, S, V, hdr)
        -- The shared helper discards false; preserve its grayscale/zero-value branches.
        if hdr == false and S ~= 0 and V ~= 0 then
            color.r = min(max(color.r, 0), 1)
            color.g = min(max(color.g, 0), 1)
            color.b = min(max(color.b, 0), 1)
        end
        return color
    end
end
