-- GameFramework VM-local extensions; preserve the shared ToLua value table.
return function(Vector2, time)
    local smoothDamp = Vector2.SmoothDamp

    function Vector2.SmoothDamp(current, target, Velocity, smoothTime, maxSpeed, deltaTime)
        return smoothDamp(current, target, Velocity, smoothTime, maxSpeed, deltaTime or time.deltaTime)
    end
end
