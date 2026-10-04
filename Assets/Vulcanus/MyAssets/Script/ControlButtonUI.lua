local this = __CREATOR__.new()

local serviceApi
local script

this.uiRoot = __EX_VARIABLE__.gameEntity()

this.jumpButton = __EX_VARIABLE__.gameEntity()
this.dashButton = __EX_VARIABLE__.gameEntity()

this.itemButtons = __EX_VARIABLE__.list(__EX_VARIABLE__.gameEntity())

local cachedActionButtons = {}
local actionButtonsInitialized = false

local function ToUIObject(vo)
	if vo == nil then
		return nil
	end

	local ok, uiObject = vo:CastByType(typeof(sg.UI.UIObject))
	if ok == false then
		return nil
	end

	return uiObject
end


function this.OnStart()
	serviceApi = this.serviceApi
	script = this.scriptObject

	
	script:Log("Start")
	
	this.InitActionButtons()
end


function this.OnUpdate(deltaTime)

	
	for i,v in ipairs(cachedActionButtons) do 
		if v.active == true then
			if v.currentCoolTime > 0 then
				v.currentCoolTime = v.currentCoolTime - deltaTime
				if v.currentCoolTime < 0 then
					 v.currentCoolTime = 0
					 v.fxAction:SetActive(true)					 
				end
				this.UpdateCooltime(v)
			end
		end
	end

end

function this.OnGameFinished()
	this.uiRoot:SetActive(false)
end

function this.ShowControlUI()
	this.uiRoot:SetActive(true)
end

function this.HideControlUI()
	this.uiRoot:SetActive(false)
end

function this.ShowByInputControl()
	this.uiRoot:SetActive(true)
end

function this.HideByInputControl()
	this.uiRoot:SetActive(false)
end

local function LoadActionButton(root)
	local actionButton = {}
	
	actionButton['root'] = root
	actionButton['icon'] = root:Find("Icon")
	actionButton['countInfo'] = root:Find("CountInfo")
	actionButton['coolTimeGO'] = root:Find("CoolTime")
	actionButton['stack'] = root:Find("Stack")
	actionButton['fxAction'] = root:Find("@FX_Action")	

	local rootUIObject = ToUIObject(actionButton.root)
	local iconUIObject = ToUIObject(actionButton.icon)
	local countInfoUIObject = ToUIObject(actionButton.countInfo)
	local countInfoTextVo = actionButton.countInfo and actionButton.countInfo:Find("Text_Num") or nil
	local countInfoTextUIObject = ToUIObject(countInfoTextVo)
	local coolTimeUIObject = ToUIObject(actionButton.coolTimeGO)
	local stackUIObject = ToUIObject(actionButton.stack)
	local fxActionUIObject = ToUIObject(actionButton.fxAction)

	local inputBinding = nil
	if rootUIObject ~= nil then
		_, inputBinding = rootUIObject:GetComponentByType(typeof(sg.InputBindingHandler))
	end
	local iconImage = nil
	if iconUIObject ~= nil then
		_, iconImage = iconUIObject:GetComponentByType(typeof(sg.UI.Image))
	end
	local countInfoText = nil
	if countInfoTextUIObject ~= nil then
		_, countInfoText = countInfoTextUIObject:GetComponentByType(typeof(sg.TextMeshProUGUI))
	end
	local countInfoAnimator = nil
	if countInfoUIObject ~= nil then
		_, countInfoAnimator = countInfoUIObject:GetComponentByType(typeof(sg.Animator))
	end
	local coolTimeSlider = nil
	if coolTimeUIObject ~= nil then
		_, coolTimeSlider = coolTimeUIObject:GetComponentByType(typeof(sg.UI.Slider))
	end
	local stackSlider = nil
	if stackUIObject ~= nil then
		_, stackSlider = stackUIObject:GetComponentByType(typeof(sg.UI.Slider))
	end
	local fxActionPS = nil
	if fxActionUIObject ~= nil then
		_, fxActionPS = fxActionUIObject:GetComponentByType(typeof(sg.ParticleSystem))
	end
	actionButton['inputBinding'] = inputBinding
	actionButton['iconImage'] = iconImage
	actionButton['countInfoText'] = countInfoText
	actionButton['countInfoAnimator'] = countInfoAnimator
	actionButton['coolTimeSlider'] = coolTimeSlider
	actionButton['stackSlider'] = stackSlider
	actionButton['fxActionPS'] = fxActionPS
	
	actionButton['active'] = false
	actionButton['count'] = 0
	actionButton['infinite'] = false
	actionButton['coolTime'] = 0
	actionButton['currentCoolTime'] = 0
	actionButton['stackCooltime'] = 0
	actionButton['currentStackCooltime'] = 0
	
	return actionButton
end

function this.UpdateCooltime(actionButton)
	if actionButton.active == false then return end

	if actionButton.coolTime > 0 and actionButton.currentCoolTime > 0 then
		if actionButton.currentCoolTime <= 0 then
			actionButton.coolTimeGO:SetActive(false)
			actionButton.currentCoolTime = 0
			actionButton.inputBinding.inputEnabled = true
		else
			actionButton.coolTimeGO:SetActive(true)
			actionButton.coolTimeSlider.value = actionButton.currentCoolTime / actionButton.coolTime
			actionButton.inputBinding.inputEnabled = false
		end
	else
		actionButton.coolTimeGO:SetActive(false)
		actionButton.inputBinding.inputEnabled = true
	end

		
	if actionButton.stackCooltime > 0 and actionButton.currentStackCooltime > 0 then
		if actionButton.currentStackCooltime <= 0 then
			actionButton.stack:SetActive(false)
			actionButton.currentStackCooltime = 0
		else
			actionButton.stack:SetActive(true)
			actionButton.stackSlider.value = (actionButton.stackCooltime - actionButton.currentStackCooltime) / actionButton.stackCooltime
		end
	else
		actionButton.stack:SetActive(false)
	end

end

local function UpdateActionButtonUI(actionButton)
	if not actionButton.active then 
		actionButton.root:SetActive(false)
		return
	end
	
	actionButton.root:SetActive(true)
	
	if actionButton.sprite then
		actionButton.icon:SetActive(true)
		actionButton.iconImage.sprite = actionButton.sprite
	else 
		actionButton.icon:SetActive(false)
	end
	
	if actionButton.count then
		actionButton.countInfo:SetActive(true)

		if actionButton.infinite ~= nil and actionButton.infinite == true then
			actionButton.countInfoText.text = '∞'
		else
			actionButton.countInfoText.text = tostring(actionButton.count)
		end
		
	else 
		actionButton.countInfo:SetActive(false)
	end

	if actionButton.coolTime == nil then
		local a = 0
		a = a + 1
	end
	
	if actionButton.coolTime > 0 and actionButton.currentCoolTime > 0 then
		if actionButton.currentCoolTime <= 0 then
			actionButton.coolTimeGO:SetActive(false)
			actionButton.currentCoolTime = 0
			actionButton.inputBinding.inputEnabled = true
		else
			actionButton.coolTimeGO:SetActive(true)
			actionButton.inputBinding.inputEnabled = false
			actionButton.coolTimeSlider.value = actionButton.currentCoolTime / actionButton.coolTime
		end
	else
		actionButton.coolTimeGO:SetActive(false)
		actionButton.inputBinding.inputEnabled = true
	end
	
	if actionButton.stackCooltime > 0 and actionButton.currentStackCooltime > 0 then
		if actionButton.currentStackCooltime <= 0 then
			actionButton.stack:SetActive(false)
			actionButton.currentStackCooltime = 0
		else
			actionButton.stack:SetActive(true)
			actionButton.stackSlider.value = (actionButton.stackCooltime - actionButton.currentStackCooltime) / actionButton.stackCooltime
		end
	else
		actionButton.stack:SetActive(false)
	end
end

local function UpdateActionCoolTime(actionButton)
	UpdateActionButtonUI(actionButton)
end

function this.InitActionButtons()
	if actionButtonsInitialized then return true end

	cachedActionButtons = {}

	for _, itemButton in ipairs(this.itemButtons or {}) do
		table.insert(cachedActionButtons, LoadActionButton(itemButton))
	end

	actionButtonsInitialized = #cachedActionButtons > 0
	return actionButtonsInitialized
end

local function GetActionButton(buttonIndex)
	local actionButton = cachedActionButtons[buttonIndex]
	if actionButton == nil then
		-- ItemChanged RPC can arrive before this client script's OnStart.
		this.InitActionButtons()
		actionButton = cachedActionButtons[buttonIndex]
	end

	if actionButton == nil and script then
		script:Log("[ControlButtonUI] Action button is not configured: " .. tostring(buttonIndex))
	end

	return actionButton
end

function this.EnableActionButton(buttonIndex, sprite, count, infinite, coolTime)

	--script:Log("EnableActionButton " .. tostring(count))
	local actionButton = GetActionButton(buttonIndex)
	if actionButton == nil then return false end

	if actionButton.active == false then
		actionButton.currentCoolTime = 0
	end

	if count > 0 then
		actionButton.countInfoAnimator:Play('Skill_Count', 0, 0)
		actionButton.fxActionPS:Play()
	end

	actionButton.active = true
	actionButton.sprite = sprite
	actionButton.infinite = infinite
	actionButton.count = count
	actionButton.coolTime = coolTime
	UpdateActionButtonUI(actionButton)
	UpdateActionCoolTime(actionButton)
	return true
end



function this.DisableActionButton(buttonIndex)
	local actionButton = GetActionButton(buttonIndex)
	if actionButton == nil then return false end

	actionButton.active = false
	actionButton.coolTime = 0
	actionButton.currentCoolTime = 0
	UpdateActionButtonUI(actionButton)
	UpdateActionCoolTime(actionButton)
	return true
end

function this.SetCount(buttonIndex, count)
	local actionButton = GetActionButton(buttonIndex)
	if actionButton == nil then return false end

	actionButton.count = count
	actionButton.fxAction:SetActive(false)	
	UpdateActionButtonUI(actionButton)
	return true
end

function this.SetCoolTimeOnActionButton(buttonIndex, coolTime, currentCoolTime)
	local actionButton = GetActionButton(buttonIndex)
	if actionButton == nil then return false end

	actionButton.coolTime = coolTime
	actionButton.currentCoolTime = currentCoolTime
	UpdateActionCoolTime(actionButton)
	return true
end

function this.SetStackCoolTimeOnActionButton(buttonIndex, stackCooltime, currentStackCooltime)
	local actionButton = GetActionButton(buttonIndex)
	if actionButton == nil then return false end

	actionButton.stackCooltime = stackCooltime
	actionButton.currentStackCooltime = currentStackCooltime
	UpdateActionCoolTime(actionButton)
	return true
end

function this.IsActionButtonVaild(buttonIndex)
	local actionButton = GetActionButton(buttonIndex)
	if actionButton == nil then return false end

	if actionButton.active == false or actionButton.currentCoolTime > 0  then
		return false
	end

	return true
end
