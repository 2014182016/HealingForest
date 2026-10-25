-- Client-local orthographic follow. The Independent rig owns camera translation.
---@class KitchenTestCamera: MetaTables
---@type KitchenTestCamera: MetaTables
local this = __CREATOR__.new()
-- Preserve existing exposed-reference order for serialized Scene bindings.
this.Controller = __EX_VARIABLE__.worldEntity()
this.Target = __EX_VARIABLE__.worldEntity()
this.OrthographicController = __EX_VARIABLE__.worldEntity()
this.FollowRig = __EX_VARIABLE__.worldEntity()

---@type sg.FreeCameraController|nil
local camera = nil
---@type sg.WorldEntity|nil
local rig = nil
---@type sg.Character|nil
local trackedCharacter = nil
---@type sg.Quaternion|nil
local rigRotation = nil
---@type number
local frameDelta = 0
---@type number
local focusX = 0
---@type number
local focusY = 0
---@type number
local focusZ = 0
local followTime = 0.12
local focusHeight = 1.0
local snapDistanceSquared = 64

function this.OnStart()
    if this.OrthographicController == nil or this.FollowRig == nil then
        this.scriptObject:Log("[HF Kitchen] Camera requires OrthographicController and FollowRig")
        return
    end
    local found = false
    ---@type sg.FreeCameraController|nil
    local controller = nil
    found, controller = this.OrthographicController:CastByType(typeof(sg.FreeCameraController))
    if not found or controller == nil then
        this.scriptObject:Log("[HF Kitchen] OrthographicController must be a FreeCameraController")
        return
    end
    camera = controller
    rig = this.FollowRig
    rigRotation = rig.rotation
    trackedCharacter = nil
    -- Scene lens: Orthographic, Size=9.25 (2x zoom from 18.5).
    -- The camera's fixed local offset/rotation aims at the rig origin.
    camera.priority = 40
end

---@param deltaTime number
function this.OnUpdate(deltaTime)
    frameDelta = math.max(0, deltaTime or 0)
end

function this.OnLateUpdate()
    if camera == nil or rig == nil or rigRotation == nil then return end
    -- OnLateUpdate has no delta argument. Sample movement after the frame update.
    local dt = frameDelta
    frameDelta = 0
    local service = this.serviceApi.playerService
    local player = service and service.localPlayer
    local character = player and player.character
    if character == nil then
        trackedCharacter = nil
        return
    end

    local position = character.position
    local x, y, z = position.x, position.y + focusHeight, position.z
    local dx, dy, dz = x - focusX, y - focusY, z - focusZ
    -- Reacquire after delayed spawn/respawn; do not fly across the map on teleport.
    if character ~= trackedCharacter or dx*dx + dy*dy + dz*dz > snapDistanceSquared then
        trackedCharacter = character
        focusX, focusY, focusZ = x, y, z
    elseif dt > 0 then
        -- Exponential damping has the same response at different frame rates.
        local alpha = 1 - math.exp(-dt / followTime)
        focusX = focusX + dx * alpha
        focusY = focusY + dy * alpha
        focusZ = focusZ + dz * alpha
        if dx*dx + dy*dy + dz*dz < 0.000001 then
            focusX, focusY, focusZ = x, y, z
        end
    end
    rig:SetTransform(sg.Vector3.New(focusX, focusY, focusZ), rigRotation)
end

function this.OnDisable()
    trackedCharacter = nil
    frameDelta = 0
end
