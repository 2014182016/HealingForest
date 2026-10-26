-- Own restaurant status UI. Account identity and persistence belong to the server.
---@class CRClientBootstrap: MetaTables
---@type CRClientBootstrap: MetaTables
local this = __CREATOR__.new()
this.CRClientStateFactory = __EX_VARIABLE__.clientScript()
this.InventoryProvider = __EX_VARIABLE__.clientScript()
this.Server = __EX_VARIABLE__.serverScript()

this.StatusText = __EX_VARIABLE__.component.text()
this.ReloadButton = __EX_VARIABLE__.component.button()
---@type table
local json
---@type any
local clickEvent
---@type number
local elapsed = 0
---@type number
local requestElapsed = 0
local sequence = 0
local requested, waiting, alive = false, false, false

local function display(message)
    if this.StatusText then this.StatusText.text = message end
end

function this.RequestOwn()
    if waiting or not alive then return end
    requested = true
    if not this.Server then display("식당 연결을 준비하지 못했습니다."); return end
    sequence = sequence + 1
    if sequence > 1000000 then sequence = 1 end
    waiting = true; requestElapsed = 0
    if this.ReloadButton then this.ReloadButton.interactable = false end
    display("내 캠핑식당\n식당과 개인 보관함을 불러오는 중입니다.")
    this.scriptObject:CallServer(this.Server, "RequestOwnProfile", sequence)
end

function this.OnStart()
    json = require("cjson")
    alive = true
    display("내 캠핑식당\n접속을 준비하고 있습니다.")
    if this.ReloadButton then
        clickEvent = this.ReloadButton.onClick
        clickEvent:AddListener(this.RequestOwn)
    end
end

__CLIENT_CALL__(this, sg.Type.int, sg.Type.string)
function this.ProfileStatus(requestId, payload)
    if not alive or requestId ~= sequence or not waiting then return end
    local ok, result = pcall(json.decode, payload)
    if not ok or type(result) ~= "table" then return end
    waiting = false
    if this.ReloadButton then this.ReloadButton.interactable = true end
    if result.status == "Ready" then
        local title = result.created and "나만의 식당이 준비되었습니다." or "내 식당을 다시 불러왔습니다."
        display(title .. "\n식당 매출: " .. tostring(result.salesBalance) ..
            "   개인 지갑: " .. tostring(result.wallet) .. "\n이제 캠핑식당의 첫날을 준비해 보세요.")
    elseif result.status == "Unknown" then
        display("처리 결과를 아직 확인하지 못했습니다.\n잠시 후 다시 불러와 주세요.")
    elseif result.status == "Busy" then
        display("식당을 불러오는 중입니다.\n잠시 후 다시 시도해 주세요.")
    else
        display("식당 정보를 불러오지 못했습니다.\n잠시 후 다시 시도해 주세요.")
    end
    this.scriptObject:Log("[CRPERSIST] CLIENT_STATUS " .. tostring(result.status) .. " " .. tostring(result.reason))
end

function this.OnUpdate(deltaTime)
    elapsed = elapsed + deltaTime
    if alive and not requested and elapsed >= 2 then this.RequestOwn() end
    if waiting then
        requestElapsed = requestElapsed + deltaTime
        if requestElapsed >= 35 then
            waiting = false
            if this.ReloadButton then this.ReloadButton.interactable = true end
            display("연결 결과를 확인하지 못했습니다.\n잠시 후 다시 불러와 주세요.")
            this.scriptObject:Log("[CRPERSIST] CLIENT_TIMEOUT")
        end
    end
end

function this.OnDestroy()
    alive = false
    if clickEvent then clickEvent:RemoveListener(this.RequestOwn) end
end

---@return table|nil, string|nil
function this.BuildLocalState()
    if not this.CRClientStateFactory then return nil, "CLIENT_STATE_REFERENCE_MISSING" end
    local factory = this.CRClientStateFactory:GetLua()
    if not factory or type(factory.Create) ~= "function" then return nil, "CLIENT_STATE_UNAVAILABLE" end
    return factory.Create({}).New()
end
function this.CanSendGameplay() return false, "GAMEPLAY_NOT_IMPLEMENTED" end
