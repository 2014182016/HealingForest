

local this = __CREATOR__.new()
local Type = sg.Type

local serviceApi
local script

local playerService
local physicService
local soundService

local currentTime

this.activateOnEnable = __EX_VARIABLE__.bool(false)
this.activateOnCollision = __EX_VARIABLE__.bool(true)
this.autoDestory = __EX_VARIABLE__.bool(true)
this.bombTime = __EX_VARIABLE__.float(5)
this.bombrange = __EX_VARIABLE__.float(6)
this.explosionForce = __EX_VARIABLE__.float(100)
this.replaceKnockbackForceHeight = __EX_VARIABLE__.float(55)
this.explosionMaxSpeed = __EX_VARIABLE__.float(0)
this.vfxPre = __EX_VARIABLE__.gameEntity()
this.vfxPre1 = __EX_VARIABLE__.gameEntity()
this.vfxPre2 = __EX_VARIABLE__.gameEntity()
this.boomEffect = __EX_VARIABLE__.gameEntity()
this.boomSound = __EX_VARIABLE__.asset.audioClip()


this.OnBombExploded = sg.Event.new()

local active = false
local exploded = false
local initVelocity = true
local boobState = 0
local bombObject
local isStart = false


local world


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

local function Init()

    currentTime = this.bombTime
    boobState = 0
    active = false
    exploded = false
    initVelocity = true
    this.vfxPre:SetActive(false)
    this.vfxPre1:SetActive(false)
    this.vfxPre2:SetActive(false)
    
end

local function Start()
    if currentTime == nil then
        Init()
    end
    active = true
end

local function Stop()
    active = false
end

function this.Restart()
    Init() 
    Start()
end

function this.ContinueWithTime(continueTime)
     active = true

     currentTime = continueTime


     if boobState == 0 then
        this.vfxPre1:SetActive(true)
        boobState = 1
     end

     if boobState == 1 then
        if currentTime <= 1 then
            this.vfxPre1:SetActive(false)
            this.vfxPre2:SetActive(true)
            this.vfxPre:SetActive(true)
            boobState = 2
        end
    end

    if boobState == 2 then
        if currentTime <= 1 then
            boobState = 3
        end
    end


end

function this.GetLeftTime()
    return currentTime
end


function this.OnStart()    
    serviceApi = this.serviceApi        
    script = this.scriptObject   
    

    playerService = serviceApi.playerService
    physicService = serviceApi.physicsService
    soundService = serviceApi.soundService

    world = serviceApi.world

    isStart = true

    if active == false then
        Init() 
    end

end    

function this.OnEnable()    

    if this.activateOnEnable then
        Start()
    end
end

function this.OnDisable()
    Stop()
end



function this.OnUpdate(deltaTime)

    if active == false then return end
    if exploded == true then return end 

    currentTime = currentTime - deltaTime

    if boobState == 3 then
        if currentTime <= 0 then

            this.vfxPre:SetActive(false)
            boobState = 4
            local pos = script.parent.position
            local colliders = physicService:OverlapSphere(pos, this.bombrange)

            -- 같은 캐릭터의 자식 콜라이더가 여러 개 잡혀도 폭발력은 한 번만 적용한다.
            local hitCharacters = {}

            for i = 1, #colliders do
                local v = colliders[i]
                local go = v.gameEntity
                if go ~= script.parent then
                    -- 콜라이더가 캐릭터 자식(Figure)에 붙어 있어도 소유 캐릭터를 찾아낸다.
                    local character = ResolveCharacter(go)
                    if not character then
                        if v.attachedRigidbody then
                            v.attachedRigidbody:AddExplosionForce(this.explosionForce, pos, this.bombrange, 0.55, sg.ForceMode.Impulse);
                        end
                    else
                        -- 캐릭터이면 Knockback 를 하고
                        if hitCharacters[character] == nil then
                            hitCharacters[character] = true
                            character:AddExplosionForce(this.explosionForce, pos, this.bombrange, this.replaceKnockbackForceHeight, sg.ForceMode.Impulse, this.explosionMaxSpeed)
                        end
                    end


                end

            end

            if this.boomEffect then
                local th = world:Instantiate(this.boomEffect, pos, sg.Quaternion.New(0,0,0,1))

            end

            if this.boomSound then
                soundService:Play(this.boomSound)
            end

            exploded = true 
            this.OnBombExploded:Call()


            if this.autoDestory then
                script.parent:Destroy()
            end

            


        end
    end

    if boobState == 2 then
        if currentTime <= 1 then
            boobState = 3
        end
    end

    if boobState == 1 then
        if currentTime <= 1 then
            this.vfxPre1:SetActive(false)
            this.vfxPre2:SetActive(true)
            this.vfxPre:SetActive(true)
            boobState = 2
        end
    end

     if boobState == 0 then
        this.vfxPre1:SetActive(true)
        boobState = 1
     end


end


function this.OnCollisionEnter(collision)

    if active then return end
    if exploded then return end
    if this.activateOnCollision == false then return end
    if isStart == false then return end

      

    active = true 
    
    if initVelocity == true then
        bombObject = script.parent

        local _, bombWorldObject = bombObject:CastByType(typeof(sg.WorldObject))
        if bombWorldObject == nil then
            return
        end

        local _, rd = bombWorldObject:GetComponentByType(typeof(sg.Rigidbody))
        if rd == nil then
            return
        end

        rd.velocity = sg.Vector3.New(0,0,0)
        rd.angularVelocity = sg.Vector3.New(0,0,0)


        initVelocity = false


    end

    
end


