local this = __CREATOR__.new()
local Type = sg.Type

local serviceApi
local script
local respawnPolicy
local policyRevision = 0
local pendingCharacters = {}

-- Template-owned synchronous predicate. Replacing it invalidates queued requests.
function this.SetRespawnPolicy(policy)
    respawnPolicy = policy
    policyRevision = policyRevision + 1
end

this.StartSpawnPoint = __EX_VARIABLE__.bool(false)      
this.LastSpawnPoint = __EX_VARIABLE__.bool(false)       
this.ReferencedSpawner = __EX_VARIABLE__.bool(false)    
this.SpawnerRef = __EX_VARIABLE__.playerSpawnPoint()
this.SavePointPriority = __EX_VARIABLE__.bool(false)
this.RespawnDelay = __EX_VARIABLE__.float(0.5)            
this.OnPlayerCollided = sg.Event.new(Type.player)

function this.OnAwake()    
    serviceApi = this.serviceApi        
    script = this.scriptObject                            
end    

local function IsRespawnablePlayer(player, character)
    return player ~= nil and character ~= nil and player.character == character
        and (respawnPolicy == nil or respawnPolicy(player, character) == true)
end

-- 캐릭터 콜라이더가 root가 아닌 자식(Figure)에 붙는 구조로 바뀌어서,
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

local function RespawnSequenceAsync(player, character, revision)
    if this.RespawnDelay > 0 then
        sg.WaitForSeconds(this.RespawnDelay)
    end

    pendingCharacters[character] = nil
    if revision ~= policyRevision or not IsRespawnablePlayer(player, character) then return end

    local targetSpawnPoint = nil

    if this.SavePointPriority and player.savePlayerSpawnPoint ~= nil then
        targetSpawnPoint = player.savePlayerSpawnPoint
    end

    if targetSpawnPoint == nil then
        if this.StartSpawnPoint then
            targetSpawnPoint = player.startPlayerSpawnPoint
        elseif this.LastSpawnPoint then
            targetSpawnPoint = player.lastPlayerSpawnPoint
        elseif this.ReferencedSpawner and this.SpawnerRef ~= nil then
            targetSpawnPoint = this.SpawnerRef
        end
    end

    character:Respawn(targetSpawnPoint)
end

function this.OnTriggerEnter(collider)
    local character = ResolveCharacter(collider.gameEntity)
    if character == nil then return end

    local player = character.player
    if player == nil then return end
    if not IsRespawnablePlayer(player, character) then return end
    if pendingCharacters[character] then return end

    pendingCharacters[character] = true
    this.OnPlayerCollided:Call(player)
    -- 라이프 차감 이벤트가 탈락시키거나 캐릭터를 교체할 수 있다.
    if not IsRespawnablePlayer(player, character) then
        pendingCharacters[character] = nil
        return
    end
    local revision = policyRevision
    script:AsyncCall(function() RespawnSequenceAsync(player, character, revision) end)
end

function this.OnDestroy()
    policyRevision = policyRevision + 1
    pendingCharacters = {}
    respawnPolicy = nil
end
