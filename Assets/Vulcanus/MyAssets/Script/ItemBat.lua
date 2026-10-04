

local this = __CREATOR__.new()

local serviceApi
local script

local playerService
local physicService
local soundService

local delaytime = 0
local checkVisible = ture



local list = {}
local set = {}  


this.item = __EX_VARIABLE__.item()
this.IsVisibleOnStart = __EX_VARIABLE__.bool(true)
this.VisibleDelay = __EX_VARIABLE__.float(0)
this.power = __EX_VARIABLE__.float(5)
this.powerMaxSpeed = __EX_VARIABLE__.float(0)
this.hitSound = __EX_VARIABLE__.asset.audioClip()


function this.OnAwake()

    if this.item then
        this.item:SetWorldEnabled(this.IsVisibleOnStart)
    end
    
    checkVisible = this.IsVisibleOnStart
    
end


function this.OnStart()    
    serviceApi = this.serviceApi        
    script = this.scriptObject   
    

    playerService = serviceApi.playerService
    physicService = serviceApi.physicsService
    soundService = serviceApi.soundService


    if this.item then
        
        this.item.OnUseBegin:AddListener(this.OnAttackBegin)

        
    end

    
end    

function this.OnUpdate(deltaTime)

    if checkVisible == true then return end

    delaytime = delaytime + deltaTime

    if delaytime >= this.VisibleDelay then
        checkVisible = true
        if this.item then
            this.item:SetWorldEnabled(true)
        end

    end
            
end
    


local function add(obj)
  if set[obj] then return false end -- 이미 있으면 중복 추가 방지
  table.insert(list, obj)
  set[obj] = true
  return true
end

local function contains(obj)
  return set[obj] == true
end

-- 캐릭터 콜라이더가 root가 아닌 자식(Figure)에 붙는 구조라서,
-- 콜라이더의 vObject에서 부모 체인을 거슬러 올라가며 Character로 캐스팅을 시도한다.
local function ResolveCharacter(vObject)
    local node = vObject
    while node ~= nil do
        local _, character = node:CastByType(typeof(sg.Character))
        if character ~= nil then
            return character
        end
        node = node.parent
    end
    return nil
end


function this.OnAttackBegin(item)

    

    list = {}
    set  = {}  

end


function this.OnAttack(anmationEvent)

    

    local size = sg.Vector3.New(1, 5, 2)
    size = size / 2

    local colliders = physicService:OverlapBox(this.item.position, size, this.item.rotation)


    local myOwner = this.item:GetOwnerCharacter()

    for i = 1, #colliders do


        local v = colliders[i]




        local go = v.gameEntity

        -- 콜라이더가 캐릭터 자식(Figure)에 붙어 있어도 소유 캐릭터를 찾아낸다.
        local character = ResolveCharacter(go)

        -- 중복 타격/사운드 판정은 캐릭터 단위(자식 콜라이더가 여러 개일 수 있음)로 한다.
        local hitKey = character or go

        local playSound = true
        if contains(hitKey) then
            playSound = false
        else
            add(hitKey)
        end

        if myOwner ~= character and myOwner ~= go then

            if not character then
                -- 캐릭터가  아니면 Add Force 를 하자. 
                if v.attachedRigidbody then
                    local to = v.attachedRigidbody.transform.position + sg.Vector3.New(0, 1, 0)
                    local direct = to - this.item.position
                    local f = direct.normalized * this.power

                    v.attachedRigidbody:AddForce(f, sg.ForceMode.Impulse)

                    if this.hitSound and playSound then
                        soundService:Play(this.hitSound)
                    end

                end

                
            else
                -- 캐릭터이면 Knockback 를 하고
                local to = v.attachedRigidbody.transform.position + sg.Vector3.New(0, 1, 0)
                local direct = to - this.item.position
                local f = direct.normalized * this.power

                character:KnockBack(f,  sg.ForceMode.Impulse, this.powerMaxSpeed)

                if this.hitSound and playSound then
                    soundService:Play(this.hitSound)
                end

            end

        end
        
    end


end



function this.AppearOnEvent()

    checkVisible = true
    if this.item then
        this.item:SetWorldEnabled(true)
    end
end



function this.DisappearOnEvent()

    checkVisible = true
    if this.item then
        this.item:SetWorldEnabled(false)
    end
end
