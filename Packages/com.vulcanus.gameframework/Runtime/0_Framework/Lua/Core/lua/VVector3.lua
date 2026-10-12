-- GameFramework VM-local extensions; preserve the shared ToLua value table.
return function(Vector3, Quaternion, Mathf, time)
    local _new = Vector3.New
    local min, max, abs, sqrt = math.min, math.max, math.abs, math.sqrt
    local acos, sin = math.acos, math.sin
    local dot = Vector3.Dot
    local rad2Deg = Mathf.Rad2Deg
    local function ClampedMove(lhs, rhs, clampedDelta)
        local delta = rhs - lhs

        if delta > 0 then
            return lhs + min(delta, clampedDelta)
        else
            return lhs - min(-delta, clampedDelta)
        end
    end

    local overSqrt2 = 0.7071067811865475244008443621048490

    local function OrthoNormalVector(vec)
        local res = _new()

        if abs(vec.z) > overSqrt2 then
            local a = vec.y * vec.y + vec.z * vec.z
            local k = 1 / sqrt (a)
            res.x = 0
            res.y = -vec.z * k
            res.z = vec.y * k
        else
            local a = vec.x * vec.x + vec.y * vec.y
            local k = 1 / sqrt (a)
            res.x = -vec.y * k
            res.y = vec.x * k
            res.z = 0
        end

        return res
    end

    function Vector3.RotateTowards(current, target, maxRadiansDelta, maxMagnitudeDelta)
        local len1 = current:Magnitude()
        local len2 = target:Magnitude()

        if len1 > 1e-6 and len2 > 1e-6 then
            local from = current / len1
            local to = target / len2
            local cosom = min(1, max(-1, dot(from, to)))

            if cosom > 1 - 1e-6 then
                return Vector3.MoveTowards (current, target, maxMagnitudeDelta)
            elseif cosom < -1 + 1e-6 then
                local axis = OrthoNormalVector(from)
                local q = Quaternion.AngleAxis(min(maxRadiansDelta, math.pi) * rad2Deg, axis)
                local rotated = q:MulVec3(from)
                local delta = ClampedMove(len1, len2, maxMagnitudeDelta)
                rotated:Mul(delta)
                return rotated
            else
                local angle = acos(cosom)
                local axis = Vector3.Cross(from, to)
                axis:SetNormalize ()
                local q = Quaternion.AngleAxis(min(maxRadiansDelta, angle) * rad2Deg, axis)
                local rotated = q:MulVec3(from)
                local delta = ClampedMove(len1, len2, maxMagnitudeDelta)
                rotated:Mul(delta)
                return rotated
            end
        end

        return Vector3.MoveTowards(current, target, maxMagnitudeDelta)
    end

    function Vector3.Slerp(from, to, t)
        local omega, sinom, scale0, scale1

        if t <= 0 then
            return from:Clone()
        elseif t >= 1 then
            return to:Clone()
        end

        local v2     = to:Clone()
        local v1     = from:Clone()
        local len2     = to:Magnitude()
        local len1     = from:Magnitude()
        -- A zero vector has no direction; interpolate its magnitude linearly.
        if len1 < 1e-6 or len2 < 1e-6 then
            return Vector3.Lerp(from, to, t)
        end
        v2:Div(len2)
        v1:Div(len1)

        local len     = (len2 - len1) * t + len1
        local cosom = min(1, max(-1, dot(v1, v2)))

        if cosom > 1 - 1e-6 then
            scale0 = 1 - t
            scale1 = t
        elseif cosom < -1 + 1e-6 then
            local axis = OrthoNormalVector(v1)
            local q = Quaternion.AngleAxis(180.0 * t, axis)
            local v = q:MulVec3(v1)
            v:Mul(len)
            return v
        else
            omega     = acos(cosom)
            sinom     = sin(omega)
            scale0     = sin((1 - t) * omega) / sinom
            scale1     = sin(t * omega) / sinom
        end

        v1:Mul(scale0)
        v2:Mul(scale1)
        v2:Add(v1)
        v2:Mul(len)
        return v2
    end

    -- Preserve the shared four-argument calculation with GameFramework time.
    function Vector3.SmoothDamp(current, target, currentVelocity, smoothTime)
        local maxSpeed = Mathf.Infinity
        local deltaTime = time.deltaTime
        smoothTime = max(0.0001, smoothTime)
        local num = 2 / smoothTime
        local num2 = num * deltaTime
        local num3 = 1 / (1 + num2 + 0.48 * num2 * num2 + 0.235 * num2 * num2 * num2)
        local vector2 = target:Clone()
        local maxLength = maxSpeed * smoothTime
        local vector = current - target
        vector:ClampMagnitude(maxLength)
        target = current - vector
        local vec3 = (currentVelocity + (vector * num)) * deltaTime
        currentVelocity = (currentVelocity - (vec3 * num)) * num3
        local vector4 = target + (vector + vec3) * num3

        if Vector3.Dot(vector2 - current, vector4 - vector2) > 0 then
            vector4 = vector2
            currentVelocity:Set(0, 0, 0)
        end

        return vector4, currentVelocity
    end
end
