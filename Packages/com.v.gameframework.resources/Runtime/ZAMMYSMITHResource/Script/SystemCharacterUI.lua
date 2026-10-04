local this = __CREATOR__.new()

this.TargetTracker = __EX_VARIABLE__.targetTracker()
this.PlayerName = __EX_VARIABLE__.component.text()
this.myArrow = __EX_VARIABLE__.gameEntity()

---@type sg.Character|nil
local targetCharacter

---@param displayName string|nil
function this.SetCharacterUIDisplayName(displayName)
    this.PlayerName.text = displayName or ""
end

---@param character sg.Character
function this.OnCharacterUISetup(character)
    targetCharacter = character
    if not targetCharacter then
        return
    end

    local ui = targetCharacter.ui
    local isLocalPlayer = false
    if not targetCharacter.isNpc then
        local player = targetCharacter.player
        isLocalPlayer = player ~= nil and player.isLocalPlayer
    end

    this.SetCharacterUIDisplayName(ui and ui.displayName)
    this.TargetTracker:SetTargetObject(targetCharacter)
    this.myArrow:SetActive(isLocalPlayer)
    this.PlayerName.color = isLocalPlayer and sg.Color.yellow or sg.Color.white
end

function this.OnCharacterUIRelease()
    targetCharacter = nil
    this.TargetTracker:SetTargetObject(nil)
    this.myArrow:SetActive(false)
    this.PlayerName.text = ""
end
