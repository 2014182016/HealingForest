"""Exercise MCP-exported UI source in an isolated Lua VM; never reads .lua files."""
import ctypes
import json
from pathlib import Path

base = Path(__file__).resolve().parent
root = base.parents[2]
source = json.loads((base / 'action-ui-source.json').read_text(encoding='utf-8'))
dll = ctypes.CDLL(str(root / 'Packages/com.unity.china.luaframework/Plugins/x86_64/tolua.dll'))
dll.luaL_newstate.restype = ctypes.c_void_p
dll.luaL_openlibs.argtypes = [ctypes.c_void_p]
dll.luaL_loadstring.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
dll.lua_pcallk.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_int, ctypes.c_int, ctypes.c_longlong, ctypes.c_void_p]
dll.lua_tolstring.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.POINTER(ctypes.c_size_t)]
dll.lua_tolstring.restype = ctypes.c_char_p
dll.lua_close.argtypes = [ctypes.c_void_p]
prefix = '''
__CREATOR__={new=function() return {} end}
local expose=setmetatable({}, {__index=function(t,k) return function() return nil end end})
__EX_VARIABLE__=setmetatable({component=expose,asset=expose},{__index=expose})
__CLIENT_CALL__=function() end
sg={Type={string='string'},UI={RawImage={}},Color={New=function(r,g,b,a) return {r=r,g=g,b=b,a=a} end}}
typeof=function(v) return v end
'''
checks = '''
local count=0
state={items={},orders={},metadata={recipes={},ingredients={Meat='고기',Vegetables='채소'}}}
local function check(station,item,label,enabled,icon)
    local a,b,c=actionHint(station,item)
    assert(a==label and (b==true)==enabled and c==icon, tostring(a)..'/'..tostring(b)..'/'..tostring(c))
    count=count+1
end
check(nil,nil,'이동',false,'ActionPickup')
check(nil,{},'놓기',true,'ActionPlace')
check({kind='Ground'},nil,'집기',true,'ActionPickup')
check({kind='Supply'},nil,'집기',true,'ActionPickup')
check({kind='Supply'},{},'먼저 놓기',false,'ActionPickup')
check({kind='Supply',ingredients={'Meat'}},{quality='Raw',token='Vegetables'},'교체',true,'ActionPickup')
check({kind='Supply',ingredients={'Meat'}},{quality='Raw',token='Meat'},'소지 중',false,'ActionPickup')
check({kind='Supply',ingredients={'Meat'}},{quality='Raw',token='Vegetables',actionProgress={Chop={elapsed=1}}},'먼저 놓기',false,'ActionPickup')
check({kind='Supply',ingredients={'Meat'}},{quality='Ready',token='Vegetables'},'먼저 놓기',false,'ActionPickup')
check({kind='Trash'},nil,'버리기',false,'ActionDiscard')
check({kind='Trash'},{},'버리기',true,'ActionDiscard')
state.orders.T={state='Active',recipeId='r'}
check({kind='Table',id='T',orderId='T'},{quality='Ready',recipeId='r'},'서빙',true,'ActionServe')
check({kind='Table',id='T',orderId='T'},{quality='Raw',recipeId='r'},'서빙',false,'ActionServe')
check({kind='Table',id='T',orderId='T'},nil,'접시 회수',false,'ActionPlate')
state.orders.T.state='Served'
check({kind='Table',id='T',orderId='T'},nil,'접시 회수',true,'ActionPlate')
check({kind='Wash'},{quality='Dirty'},'설거지',true,'ActionWash')
check({kind='Wash'},{quality='Ready'},'설거지',false,'ActionWash')
check({kind='Wash',itemId='dirty'},nil,'설거지',true,'ActionWash')
local expected={Chop={'손질','ActionPrep'},Mix={'혼합','ActionPrep'},Roll={'반죽','ActionPrep'},PrepareCup={'컵 준비','ActionPlate'},Pot={'끓이기','ActionCook'},Pan={'굽기','ActionFry'},Oven={'오븐','ActionCook'},Assemble={'조합','ActionPlate'},Top={'토핑','ActionPlate'},Plate={'담기','ActionPlate'},FillCup={'채우기','ActionPlate'},Finish={'마무리','ActionServe'}}
for operation,v in pairs(expected) do
    state.metadata.recipes.r={steps={{operation=operation,inputs={raw=1}}}}
    check({kind='Prep',operations={operation},itemIds={}},{recipeId='r',token='raw',quality='Raw'},v[1],true,v[2])
end
state.items.ready={quality='Ready',recipeId='r'}
check({kind='Pass',operations={'Finish'},itemIds={'ready'}},nil,'집기',true,'ActionPickup')
local raw={}
this.ActionIcon={GetComponentByType=function() return true,raw end}
this.KitchenUseLabel={text=''}
this.ActionPickup='hand';this.ActionServe='tray'
renderActionVisual('집기','ActionPickup',true)
assert(raw.texture=='hand' and raw.color.a==1 and this.KitchenUseLabel.text=='집기');count=count+1
renderActionVisual('서빙','ActionServe',true)
assert(raw.texture=='tray' and raw.color.a==1 and this.KitchenUseLabel.text=='서빙');count=count+1
renderActionVisual('서빙','ActionServe',false)
assert(raw.color.a==0.45);count=count+1
renderActionVisual('서빙','ActionServe',true)
assert(raw.color.a==1);count=count+1
print('Action UI: '..count..' cases passed (isolated Lua; no Unity runtime claim)')
'''
vm = dll.luaL_newstate()
try:
    dll.luaL_openlibs(vm)
    code = (prefix + source['text'] + checks).encode('utf-8')
    status = dll.luaL_loadstring(vm, code)
    if not status:
        status = dll.lua_pcallk(vm, 0, 0, 0, 0, None)
    if status:
        raise RuntimeError(dll.lua_tolstring(vm, -1, None).decode('utf-8'))
finally:
    dll.lua_close(vm)
