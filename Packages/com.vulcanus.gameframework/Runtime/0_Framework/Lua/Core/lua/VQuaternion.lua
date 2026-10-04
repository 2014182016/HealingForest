-- GameFramework VM-local extensions; preserve the shared ToLua value table.
return function(Quaternion, Vector3, Mathf)
    local min, max, acos, sqrt = math.min, math.max, math.acos, math.sqrt
    local rad2Deg = Mathf.Rad2Deg
    function Quaternion:ToAngleAxis()
        local w = min(max(self.w, -1), 1)
        local angle = 2 * acos(w)
        local sinHalfAngle = sqrt(max(0, 1 - w * w))
        if sinHalfAngle < 1e-6 then
            return angle * rad2Deg, Vector3.New(1, 0, 0)
        end
        return angle * rad2Deg, Vector3.New(
            self.x / sinHalfAngle, self.y / sinHalfAngle, self.z / sinHalfAngle)
    end

end
