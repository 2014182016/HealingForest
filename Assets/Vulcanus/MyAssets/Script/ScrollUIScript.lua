local this = __CREATOR__.new()

---@type sg.ServiceApi
local serviceApi
---@type sg.ScriptObject
local scriptObject

local root
local scrollVo
local contentRoot
local poolRoot
local usePool = true
local uiService = nil

local activeChildren = {}
local pooledChildren = {}
local registeredDragSources = {}
local isBlockScroll = false
local hasChangedScrollBlock = false

this.SlotObject = __EX_VARIABLE__.gameEntity()
this.MaxPoolCount = __EX_VARIABLE__.int(32)

local function IsAlive(vo)
    if vo == nil then return false end
    local ok = pcall(function()
        return vo.name
    end)
    return ok
end


local function Log(message)
    if scriptObject == nil then
        return
    end

    scriptObject:Log(message)
end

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

local function ResolveRoots()
    root = scriptObject.parent    

    local rootUIObject = ToUIObject(root)
    if rootUIObject ~= nil then
        local _, component = rootUIObject:GetComponentByType(typeof(sg.UI.ScrollRect))
        scrollVo = component
    end

    if scrollVo == nil then
        Log("can`t get scroll view component")        
    end

    contentRoot = root:Find("Viewport/Content")
    if contentRoot == nil then
        Log("can`t get ContentRoot Object")
    end
    poolRoot = root:Find("Pool")
    if poolRoot == nil then
        Log("can`t get poolRoot Object for use Pooling Option")
    end

end

local function Contains(list, target)
    for i = 1, #list do
        if list[i] == target then
            return i
        end
    end
    return nil
end

local function RemoveAt(list, index)
    if index == nil then return nil end
    local value = list[index]
    table.remove(list, index)
    return value
end

-- draggedVo는 C# 이벤트가 넘긴 UIObject라 activeChildren 쪽도 같은 캐스트를 거쳐 비교한다.
local function IsActiveChild(draggedVo)
    if draggedVo == nil then
        return false
    end

    for i = 1, #activeChildren do
        if ToUIObject(activeChildren[i]) == draggedVo then
            return true
        end
    end

    return false
end

local function UnregisterDragEventsForChild(child)
    for i = #registeredDragSources, 1, -1 do
        local entry = registeredDragSources[i]
        if child == nil or entry.child == child then
            local uiObject = entry.uiObject
            if uiObject ~= nil and uiObject.OnDragBegin ~= nil then
                uiObject.OnDragBegin:RemoveListener(this.OnDragBeginSlot)
                uiObject.OnDragEnd:RemoveListener(this.OnDragEndSlot)
            end
            table.remove(registeredDragSources, i)
        end
    end
end

-- 드래그 이벤트는 끌린 UIObject 자신이 발화하므로 스크롤이 관리하는 자식에 직접 건다.
local function RegisterDragEventsForChild(child)
    UnregisterDragEventsForChild(child)

    local uiObject = ToUIObject(child)
    if uiObject == nil then
        return
    end

    uiObject.OnDragBegin:RemoveListener(this.OnDragBeginSlot)
    uiObject.OnDragEnd:RemoveListener(this.OnDragEndSlot)
    uiObject.OnDragBegin:AddListener(this.OnDragBeginSlot)
    uiObject.OnDragEnd:AddListener(this.OnDragEndSlot)
    table.insert(registeredDragSources, { child = child, uiObject = uiObject })
end

local function TrimPool()
    local maxPoolCount = this.MaxPoolCount or 0
    while #pooledChildren > maxPoolCount do
        local victim = table.remove(pooledChildren, 1)
        if IsAlive(victim) then
            victim:Destroy()
        end
    end
end

local function MoveToPool(child)
    if child == nil then return end
    if poolRoot == nil then return end
    
    child:SetActive(false)
    child:SetParent(poolRoot)
    table.insert(pooledChildren, child)
    TrimPool()
end

--[[local function AddExistingChildren()
    if contentRoot == nil then return end

    local children = contentRoot:GetChildren()
    for i = 1, #children do
        RegisterActiveChild(children[i])
    end
end]]--

function this.GetSlotSize()
    if this.SlotObject == nil then
        return nil
    end

    return this.SlotObject.sizeDelta
end

function this.OnAwake()
    serviceApi = this.serviceApi
    scriptObject = this.scriptObject
    uiService = serviceApi.uiService    

    if this.SlotObject ~= nil then
        this.SlotObject:SetActive(false)
    end

    ResolveRoots()    

    activeChildren = {}
    pooledChildren = {}    
end

function this.OnDestroy()
    UnregisterDragEventsForChild(nil)
    activeChildren = {}
    pooledChildren = {}
end

function this.GetContentRoot()
    return contentRoot
end

function this.GetChildCount()
    return #activeChildren
end

function this.GetPoolCount()
    return #pooledChildren
end

function this.GetChild(index)
    return activeChildren[index]
end

function this.FindChildByName(name)
    if name == nil or name == "" then
        return nil
    end

    for i = 1, #activeChildren do
        local child = activeChildren[i]
        if child ~= nil and child.name == name then
            return child
        end
    end

    return nil
end

function this.GetPooledChild(index)
    return pooledChildren[index]
end

function this.FindPooledChildByName(name)
    if name == nil or name == "" then
        return nil
    end

    for i = 1, #pooledChildren do
        local child = pooledChildren[i]
        if IsAlive(child) and child.name == name then
            return child
        end
    end

    return nil
end

function this.PopPooledChild()
    if #pooledChildren == 0 then
        return nil
    end

    local child = table.remove(pooledChildren, 1)
    --SetParent nil is violent setting
    --child:SetParent(nil)    
    return child
end

function this.CreateNewChild()
    if #pooledChildren > 0 then
        Log("Remain pooled child objects")
        return nil
    end

    if this.SlotObject ~= nil and uiService ~= nil then
        local emptyObj = uiService:Instantiate(this.SlotObject)
        if emptyObj ~= nil then     
            emptyObj:SetActive(true)            

            emptyObj.anchorMin = sg.Vector2.New(0.5, 0.5)
            emptyObj.anchorMax = sg.Vector2.New(0.5, 0.5)
            emptyObj.sizeDelta = this.SlotObject.sizeDelta                        
            emptyObj.anchoredPosition = sg.Vector2.New(0, 0)
            
            return emptyObj
        end
    end

    return nil
end

function this.AddChild(child)
    if child == nil then
        return false
    end

    if child == nil then 
        return false
    end

    local activeIndex = Contains(activeChildren, child)
    if activeIndex ~= nil then
        Log("Alaready exist")
        return false
    end

    if usePool == true then
        local pooledIndex = Contains(pooledChildren, child)
        if pooledIndex ~= nil then
            RemoveAt(pooledChildren, pooledIndex)
        end
    end

    child:SetParent(contentRoot)
    child:SetActive(true)
    table.insert(activeChildren, child)    
    RegisterDragEventsForChild(child)
    
    return true
end

function this.RemoveChild(child)
    if child == nil then
        return false
    end

    local activeIndex = Contains(activeChildren, child)
    if activeIndex == nil then
        return false
    end

    RemoveAt(activeChildren, activeIndex)
    UnregisterDragEventsForChild(child)

    if usePool == true then
        MoveToPool(child)
    elseif IsAlive(child) then        
        child:Destroy()
    end

    return true
end

function this.RemoveAll()    
    for i = 1, #activeChildren do
        local child = activeChildren[i]
        UnregisterDragEventsForChild(child)
        if usePool == true then
            MoveToPool(child)
        elseif IsAlive(child) then        
            child:Destroy()
        end
    end

    activeChildren = {}
end

function this.ClearPool()
    local snapshot = {}
    for i = 1, #pooledChildren do
        snapshot[i] = pooledChildren[i]
    end

    pooledChildren = {}
    for i = 1, #snapshot do
        if IsAlive(snapshot[i]) then
            snapshot[i]:Destroy()
        end
    end
end

function this.AddNewChild()
    local childObj = nil
    if usePool then
        childObj = this.PopPooledChild()
    end     

    if childObj == nil then
        childObj = this.CreateNewChild()
    end

    if childObj ~= nil then
        this.AddChild(childObj)
    end

    return childObj
end

function this.SetScrollBlock(block)
    isBlockScroll = block

    if hasChangedScrollBlock == false then
        if scrollVo ~= nil then
            scrollVo.vertical = block == false
        end
    end
end

function this.OnDragBeginSlot(draggedVo)
    --scriptObject:Log("OnDragBeginSlot")
    if IsActiveChild(draggedVo) == false then
        Log("not exist")
        return        
    end    
    
    if isBlockScroll == false then
        if scrollVo ~= nil then
            hasChangedScrollBlock = true
            scrollVo.vertical = false
        end
    end
end

function this.OnDragEndSlot(draggedVo, reason)
    if IsActiveChild(draggedVo) == false then
        Log("not exist")
        return        
    end        
    
    if isBlockScroll == false or hasChangedScrollBlock == true then
        if scrollVo ~= nil then
            hasChangedScrollBlock = false
            scrollVo.vertical = true
        end
    end
end
