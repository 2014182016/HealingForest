local this = __CREATOR__.new()

local serviceApi
local scriptObject
local inputService

local bindHandler = nil

this.DisplayOnStart = __EX_VARIABLE__.bool(true)

this.Key = _VCOMPONENT_.text()

this.Enter = __EX_VARIABLE__.gameEntity()
this.Shift = __EX_VARIABLE__.gameEntity()
this.Tab = __EX_VARIABLE__.gameEntity()
this.Space = __EX_VARIABLE__.gameEntity()
this.LeftArrow = __EX_VARIABLE__.gameEntity()
this.RightArrow = __EX_VARIABLE__.gameEntity()
this.UpArrow = __EX_VARIABLE__.gameEntity()
this.DownArrow = __EX_VARIABLE__.gameEntity()

this.LMouse = __EX_VARIABLE__.gameEntity()
this.RMouse = __EX_VARIABLE__.gameEntity()
this.WheelMouse = __EX_VARIABLE__.gameEntity()



local hotKeys = {}
local keyTextMap = {
	Semicolon = ';',
	Equals = '=',
	Comma = ',',
	Period = '.',
	Slash = '/',
	Minus = '-',
	LeftBracket = '[',
	RightBracket = ']',
	Escape = 'Esc',
	LeftShift = 'L Shift',
	RightShift = 'R Shift',
	LeftControl = 'L Ctrl',
	RightControl = 'R Ctrl',
	LeftAlt = 'L Alt',
	RightAlt = 'R Alt'
}

local enableShowHotKey = true

local function ResolveComponentLookupTarget(vo)
	if vo == nil then
		return nil
	end

	local ok, uiObject = vo:CastByType(typeof(sg.UI.UIObject))
	if ok and uiObject ~= nil then
		return uiObject
	end

	local worldOk, worldObject = vo:CastByType(typeof(sg.WorldObject))
	if worldOk and worldObject ~= nil then
		return worldObject
	end

	return nil
end

local function hideAll()
	for _, v in pairs(hotKeys) do
		v:SetActive(false)
	end
end

function this.OnAwake()
    serviceApi = this.serviceApi
    scriptObject = this.scriptObject
	inputService = serviceApi.inputService

	hotKeys['Key'] = this.Key.gameEntity.parent
	hotKeys['Enter'] = this.Enter
	hotKeys['Shift'] = this.Shift
	hotKeys['Tab'] = this.Tab
	hotKeys['Space'] = this.Space
	hotKeys['LeftArrow'] = this.LeftArrow
	hotKeys['RightArrow'] = this.RightArrow
	hotKeys['UpArrow'] = this.UpArrow
	hotKeys['DownArrow'] = this.DownArrow
	hotKeys['Mouse Button 1'] = this.LMouse
	hotKeys['Mouse Button 2'] = this.RMouse
	hotKeys['Mouse Button 3'] = this.WheelMouse

	hideAll()
end

local function displayKeyText(keyCode)

	if keyTextMap[keyCode] == nil then	
		this.Key.text = keyCode
	else
		this.Key.text = keyTextMap[keyCode]
	end
end

local function displayKeyCode(keyCode)	
	if hotKeys[keyCode] == nil then
		hotKeys['Key']:SetActive(true)
		displayKeyText(keyCode)
	else
		hotKeys[keyCode]:SetActive(true)
	end
end

local function displayKeyTable(inputs)
	if inputs == nil or #inputs <= 0 then return end
	
	if #inputs > 1 then
		local keyText = table.concat(inputs, ", ")

		displayKeyText(keyText)
	else
		local code = inputs[1]
		displayKeyCode(code)
	end
end

local function canDisplayDevice(inputType)
	if inputService.KeyboardEnabled and inputType == sg.InputDeviceType.Keyboard then
		return true
	end
	if inputService.MouseEnabled and inputType == sg.InputDeviceType.Mouse then
		return true
	end

	return true
end

local function displayInputFromHandler(handler)
	if enableShowHotKey == false then return end

	local inputs = handler:GetInputs()
	for _, v in ipairs(inputs) do
		if canDisplayDevice(v.deviceType) then
			displayKeyCode(v.key)
			break
		end
	end
end

function this.OnStart()
	
	local target = scriptObject.parent.parent
	if target == nil then return end
	
	local lookupTarget = ResolveComponentLookupTarget(target)
	if lookupTarget == nil then
		return
	end

    local ok, handler = lookupTarget:GetComponentByType(typeof(sg.InputBindingHandler))
	if ok then

		bindHandler = handler

		if not this.DisplayOnStart then return end

		displayInputFromHandler(bindHandler)
	end
end

function this.EnableHotKeyByPlatform(enable)
    -- modify only pc platform
    enableShowHotKey = enable	
end

local _actionName = ''

local function displayKeyCodeFromAction(actionName)
	if enableShowHotKey == false then return end

	local inputKeys = inputService:GetInputKeysInAction(_actionName)
	displayKeyTable(inputKeys)
end

function this.SetActionName(actionName)
	_actionName = actionName
end

function this.Show()
	if enableShowHotKey == false then return end

	if bindHandler ~= nil then
		displayInputFromHandler(bindHandler)
	else
		hideAll()
		displayKeyCodeFromAction(_actionName)
	end
end

function this.Hide()
	hideAll()
end

function this.DisplayKeyCode(keyCode)
	if enableShowHotKey == false then return end

	hideAll()
	displayKeyCode(keyCode)
end

function this.DisplayKeyCodeFromAction(actionName)
	if enableShowHotKey == false then return end

	hideAll()
	displayKeyCodeFromAction(actionName)
end


