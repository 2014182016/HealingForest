local this = __CREATOR__.new()

local serviceApi
local script

local canvas
local root
local animator
local bgRectTransform
local bgRectTransformRect
local handleRectTransform
local directionEffect
local directionEffectImage

local joystick

local startPosition
local cachedMovement

local ANI_OPEN = 'open'
local ANI_CLOSE = 'close'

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
	
	joystick = script.parent
	
	if joystick then
		if joystick.OnTouchDown then joystick.OnTouchDown:AddListener(this.OnTouchDown) end
		if joystick.OnTouch then joystick.OnTouch:AddListener(this.OnTouch) end
		if joystick.OnTouchUp then joystick.OnTouchUp:AddListener(this.OnTouchUp) end
	end

	canvas = serviceApi.uiService.anchoredCanvas 
	root = joystick:Find("Area")
	local animationVo = joystick:Find("Area/Animation")
	local animationUIObject = ToUIObject(animationVo)
	if animationUIObject ~= nil then
		local _, animatorComponent = animationUIObject:GetComponentByType(typeof(sg.Animator))
		animator = animatorComponent
	end
	
	bgRectTransform = joystick:Find("Area/Animation/BG_Dark")
	bgRectTransformRect = bgRectTransform.rect
	directionEffect = joystick:Find("Area/Animation/@Eff_Direction")
	local directionEffectUIObject = ToUIObject(directionEffect)
	if directionEffectUIObject ~= nil then
		local _, imageComponent = directionEffectUIObject:GetComponentByType(typeof(sg.UI.Image))
		directionEffectImage = imageComponent
	end
	handleRectTransform = joystick:Find("Area/Animation/Handle")
	
	animator:Play(ANI_CLOSE, 0, 0)
	
	startPosition = sg.Vector2.zero
	cachedMovement = sg.Vector2.zero
end

function this.OnGameFinished()
	serviceApi.inputService.isInputLock = true
	root:SetActive(false)
end

function this.OnTouchDown(value)
	startPosition = value
	animator:Play(ANI_OPEN, 0, 0)
end

function this.OnTouch(value)
	local positionGap = (value - startPosition) / serviceApi.uiService.scaleFactor
	local halfSize = bgRectTransformRect.width / 2
	local magnitude = positionGap.magnitude
	local ratio = Mathf.InverseLerp(0, halfSize, magnitude)
	ratio = Mathf.Clamp01(ratio)
	
	local color = directionEffectImage.color
	color.a = Mathf.Clamp01(ratio * 2)
	directionEffectImage.color = color
	
	local directionVector = sg.Vector2.New(positionGap.x, positionGap.y).normalized
	local angle = sg.Vector2.Angle(sg.Vector2.up, directionVector)
	if positionGap.x > 0 then
		angle = angle * -1
	end
	
	directionEffect.rotation = sg.Quaternion.Euler(sg.Vector3.New(0, 0, angle))
	
	local newPosition = positionGap / magnitude * ratio * halfSize
	handleRectTransform.anchoredPosition = newPosition
	
	if ratio < 0.15 then
		if cachedMovement.x ~= 0 or cachedMovement.y ~= 0 then
			cachedMovement.x = 0
			cachedMovement.y = 0
			this.InvokeInputBinding()
		end
		return
	end
	
	cachedMovement.x = handleRectTransform.anchoredPosition.x / (bgRectTransformRect.width / 2)
	cachedMovement.y = handleRectTransform.anchoredPosition.y / (bgRectTransformRect.height / 2)
	
	this.InvokeInputBinding()
end

function this.OnTouchUp(value)
	this.ResetPosition()
	animator:Play(ANI_CLOSE, 0, 0)
end

function this.ResetPosition()
	handleRectTransform.localPosition = sg.Vector3.zero
	
	cachedMovement.x = 0
	cachedMovement.y = 0
	
	this.InvokeInputBinding()
end

function this.InvokeInputBinding()
	if joystick then
		joystick:SetVector2Value(cachedMovement)
	end
end

function this.ShowControlUI()
	root:SetActive(true)
	serviceApi.inputService.isInputLock = false
end

function this.HideControlUI()
	root:SetActive(false)
	serviceApi.inputService.isInputLock = true
end

function this.ShowByInputControl()
	root:SetActive(true)
end

function this.HideByInputControl()
	root:SetActive(false)
end
