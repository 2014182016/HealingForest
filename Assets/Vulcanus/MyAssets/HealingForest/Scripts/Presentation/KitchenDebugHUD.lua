-- Client diagnostic HUD. Never grants roles, simulates commands, or changes server state.
-- Render(model) is a local adapter for ClientPresenter/HudView after authorized state synchronization.
---@class KitchenDebugHUD: MetaTables
---@type KitchenDebugHUD: MetaTables
local this = __CREATOR__.new()
this.Label = __EX_VARIABLE__.component.text()
this.RerunButton = __EX_VARIABLE__.component.button()
this.SmokeRunner = __EX_VARIABLE__.clientScript()
this.SupportFactory = __EX_VARIABLE__.clientScript()
this.ViewFactory = __EX_VARIABLE__.clientScript()
this.CookStation = __EX_VARIABLE__.worldEntity()
this.PassStation = __EX_VARIABLE__.worldEntity()
this.ServeStation = __EX_VARIABLE__.worldEntity()
---@type table|nil
local view = nil
---@type table|nil
local gameModel = nil
---@type sg.InputService|nil
local input = nil
---@type number
local elapsed = 0
---@type number
local refresh = 0
---@type number
local lastModelAt = 0
local inputCount, reruns = 0, 0
local lastInput, notice = "아직 없음", ""
local labels = {"2인 준비 조건", "행동별 역할 권한", "원자적 상태 변경", "정지 / 300초 마감", "미수습 임무 실패", "마감 시 성공 확정", "의심도 실패 우선"}
---@param value any
---@return string
local function safe(value)
    return tostring(value or "--"):gsub("<", "["):gsub(">", "]"):sub(1, 70)
end
---@param values table|nil
---@return number
local function count(values)
    local n = 0
    for _ in pairs(values or {}) do n = n + 1 end
    return n
end
---@param model table
---@return boolean,string|nil
function this.Render(model)
    if type(model) ~= "table" then return false, "INVALID_HUD_MODEL" end
    if view == nil then return false, "HUD_NOT_READY" end
    return view.Render(model)
end
function this.RequestChecks()
    local runner = this.SmokeRunner and this.SmokeRunner:GetLua() or nil
    if runner == nil or type(runner.RequestChecks) ~= "function" then
        notice = "검사기 연결을 기다리는 중"
        return
    end
    runner.RequestChecks()
    reruns = reruns + 1
    notice = "로컬 검사 재실행 #" .. reruns
end
---@param actionName string
---@param state sg.ButtonState
function this.OnInput(actionName, state)
    if state ~= sg.ButtonState.Press then return end
    inputCount = inputCount + 1
    lastInput = safe(actionName)
end
function this.OnStart()
    elapsed, refresh, inputCount, reruns = 0, 0, 0, 0
    gameModel, view = nil, nil
    lastInput, notice = "아직 없음", ""
    input = this.serviceApi.inputService
    input.OnButtonAction:AddListener(this.OnInput)
    if this.RerunButton then this.RerunButton.onClick:AddListener(this.RequestChecks) end
end
---@param deltaTime number
function this.OnUpdate(deltaTime)
    elapsed = elapsed + deltaTime
    refresh = refresh + deltaTime
    if refresh < 0.2 then return end
    refresh = 0
    if this.Label == nil then return end
    if view == nil then
        local support = this.SupportFactory and this.SupportFactory:GetLua() or nil
        local factory = this.ViewFactory and this.ViewFactory:GetLua() or nil
        if support and factory then
            view = factory.Create({FrameworkSupport = support.Create({}), Adapters = {
                renderHud = function(model)
                    gameModel = model
                    lastModelAt = elapsed
                    return true
                end
            }})
        end
    end
    local rows = {"<size=22><b>HEALING FOREST</b></size>", "<color=#83DDBB>프레임워크 진단  ·  CLIENT</color>"}
    local player = this.serviceApi.playerService.localPlayer
    rows[#rows + 1] = "사용자  " .. (player and safe(player.nickname) or "접속 대기")
    local character = player and player.character or nil
    if character then
        local p = character.position
        rows[#rows + 1] = string.format("위치  X %.1f   Y %.1f   Z %.1f", p.x, p.y, p.z)
        local nearest, distance = "없음", math.huge
        for _, pair in ipairs({{this.CookStation, "조리대"}, {this.PassStation, "인계대"}, {this.ServeStation, "서빙 테이블"}}) do
            if pair[1] then
                local q = pair[1].position
                local d = math.sqrt((p.x-q.x)^2 + (p.z-q.z)^2)
                if d < distance then nearest, distance = pair[2], d end
            end
        end
        rows[#rows + 1] = distance == math.huge and "관찰 지점  미연결" or string.format("가까운 지점  %s  %.1fm", nearest, distance)
    else
        rows[#rows + 1] = "캐릭터  생성 대기"
        rows[#rows + 1] = "가까운 지점  --"
    end
    rows[#rows + 1] = "<color=#6F9690>────────────────────</color>"
    local runner = this.SmokeRunner and this.SmokeRunner:GetLua() or nil
    ---@type table|nil
    local report = runner and runner.Report or nil
    if report then
        rows[#rows + 1] = string.format("<b>로컬 검사</b>  <color=#83DDBB>%d 통과</color> / <color=#F6C86D>%d 실패</color>", report.passed, report.failed)
        for i, item in ipairs(report.cases) do
            rows[#rows + 1] = (item.passed and "<color=#83DDBB>PASS</color>  " or "<color=#FF8585>FAIL</color>  ") .. (labels[i] or safe(item.name))
        end
    else
        rows[#rows + 1] = elapsed < 5 and "로컬 검사  실행 대기" or "<color=#F6C86D>로컬 검사  결과 없음 · 연결 확인</color>"
    end
    rows[#rows + 1] = "<color=#6F9690>────────────────────</color>"
    if gameModel then
        rows[#rows + 1] = "서버 모델  " .. safe(gameModel.phase) .. string.format("  (%.1fs 전)", elapsed-lastModelAt)
        rows[#rows + 1] = "게임 시간  " .. safe(gameModel.stageTime) .. " / 300"
        rows[#rows + 1] = "음식  " .. (gameModel.items and tostring(count(gameModel.items)) or "미제공") .. "  작업  " .. (gameModel.tasks and tostring(count(gameModel.tasks)) or "미제공")
        local served = 0
        for _, order in pairs(gameModel.orders or {}) do if order.state == "Served" then served = served + 1 end end
        rows[#rows + 1] = "주문  " .. count(gameModel.orders) .. "  서빙 완료  " .. served
    else
        rows[#rows + 1] = "<color=#F6C86D>게임 상태  서버 모델 미연결</color>"
        rows[#rows + 1] = "조리 · 소지 음식 · 인계  --"
        rows[#rows + 1] = "주문 · 서빙 결과  --"
    end
    rows[#rows + 1] = "입력 #" .. inputCount .. "  " .. lastInput
    rows[#rows + 1] = "<size=12><color=#A6BCB8>로컬 검사 통과는 서버 행동 성공과 별개입니다.</color></size>"
    if notice ~= "" then rows[#rows + 1] = "<size=12>" .. notice .. "</size>" end
    this.Label.text = table.concat(rows, "\n")
end
function this.OnDestroy()
    if input then input.OnButtonAction:RemoveListener(this.OnInput) end
    if this.RerunButton then this.RerunButton.onClick:RemoveListener(this.RequestChecks) end
    input, view, gameModel = nil, nil, nil
end
