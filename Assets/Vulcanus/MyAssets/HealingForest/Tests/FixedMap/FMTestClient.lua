-- Throwaway spike (2026-11-11): a painted map on the ground, a fixed camera and the 3D character walking by itself.
-- ClientScriptObject FM_Test in Scenes/FixedMapTest.unity. Not part of the game.
-- APIs (docs-confirmed 2026-11-11): Character:MoveTo / IsMoveToActive, CharacterInputController,
-- CameraService:FindCameraController + controller.priority (as CRGameplayClient uses for its fixed shots).
---@class FMTestClient: MetaTables
---@type FMTestClient: MetaTables
local this = __CREATOR__.new()

this.AutoStart = __EX_VARIABLE__.bool(true)

-- Ground size in metres (the Plane's x / z scale) and stops in map picture coordinates (0..1 from the top-left).
local GROUND_W, GROUND_D = 20, 13.73
-- Behind the counter first (the counter and the tables are 3D, everything else is painted), then round the tables.
local stops = { { .5, .31 }, { .4, .31 }, { .4, .5 }, { .78, .5 }, { .58, .72 }, { .42, .72 }, { .4, .5 }, { .4, .31 } }
local index, waitUntil, elapsed = 0, 2, 0
local ready, cameraSet, cameraTries = false, false, 0

local function world(u, v)
    return sg.Vector3.New((u - .5) * GROUND_W, 0, (.5 - v) * GROUND_D)
end

function this.OnStart()
    this.scriptObject:Log("[FM_TEST] start")
end

---@param deltaTime number
function this.OnUpdate(deltaTime)
    elapsed = elapsed + (deltaTime or 0)
    if not cameraSet and elapsed > 1 then
        cameraSet = true
        local service = this.serviceApi.cameraService
        local fixed = service:FindCameraController("FM_Camera")
        local follow = service:FindCameraController("PlayerCamera")
        if fixed then fixed.priority = 100 end
        if follow then follow.priority = 0 end
        this.scriptObject:Log("[FM_TEST] camera fixed=" .. tostring(fixed ~= nil) .. " follow=" .. tostring(follow ~= nil))
    end
    local player = this.serviceApi.playerService.localPlayer
    local character = player and player.character
    if not character then return end
    if not ready then
        ready = true
        this.scriptObject:Log("[FM_TEST] character ready")
    end
    if elapsed < waitUntil or character:IsMoveToActive() then return end
    local at = character.position
    index = index % #stops + 1
    local stop = stops[index]
    character:MoveTo(world(stop[1], stop[2]), .25)
    waitUntil = elapsed + 2
    this.scriptObject:Log(string.format("[FM_TEST] stop %d from %.1f,%.1f active=%s", index, at.x, at.z, tostring(character:IsMoveToActive())))
end

function this.OnDestroy()
end
