-- GameFramework VM-local extensions; preserve the shared ToLua value table.
return function(Mathf, time)
    local smoothDamp = Mathf.SmoothDamp
    local smoothDampAngle = Mathf.SmoothDampAngle

    function Mathf.SmoothDamp(current, target, currentVelocity, smoothTime, maxSpeed, deltaTime)
        return smoothDamp(current, target, currentVelocity, smoothTime, maxSpeed, deltaTime or time.deltaTime)
    end

    function Mathf.SmoothDampAngle(current, target, currentVelocity, smoothTime, maxSpeed, deltaTime)
        return smoothDampAngle(current, target, currentVelocity, smoothTime, maxSpeed, deltaTime or time.deltaTime)
    end
end
