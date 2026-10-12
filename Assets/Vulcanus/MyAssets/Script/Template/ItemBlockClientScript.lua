local this = __CREATOR__.new()

---@type sg.ScriptObject
local scriptObject

this.Item = __EX_VARIABLE__.item()
this.ServerScript = __EX_VARIABLE__.serverScript()

local function IsLocalOwner(item)
    if item == nil then
        return false
    end

    local owner = item:GetOwnerCharacter()
    if owner == nil or owner.player == nil then
        return false
    end

    return owner.player.isLocalPlayer
end

function this.OnStart()
    scriptObject = this.scriptObject

    if this.Item ~= nil then
        this.Item.OnUseBegin:AddListener(this.OnUseBegin)
    end
end

function this.OnDestroy()
    if this.Item ~= nil then
        this.Item.OnUseBegin:RemoveListener(this.OnUseBegin)
    end
end

function this.OnUseBegin(item)
    if this.ServerScript == nil or IsLocalOwner(item) == false then
        return
    end

    local owner = item:GetOwnerCharacter()
    local targetPosition = owner.position
    local targetRotation = owner.rotation * sg.Quaternion.Euler(90, 0, 0)

    scriptObject:CallServer(
        this.ServerScript,
        "SetTarget",
        targetPosition,
        targetRotation:ToEulerAngles()
    )
end
