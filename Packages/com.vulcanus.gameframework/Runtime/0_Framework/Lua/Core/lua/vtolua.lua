--------------------------------------------------------------------------------
--      Copyright (c) 2015 - 2016 , 蒙占志(topameng) topameng@gmail.com
--      All rights reserved.
--      Use, modification and distribution are subject to the "MIT License"
--------------------------------------------------------------------------------
sg = sg or {}

if jit then
	if jit.opt then
		jit.opt.start(3)
	end

	print("ver"..jit.version_num.." jit: ", jit.status())
	print(string.format("os: %s, arch: %s", jit.os, jit.arch))
end

require "misc.functions"
Mathf		= require "UnityEngine.Mathf"
Vector3 	= require "UnityEngine.Vector3"
Quaternion	= require "UnityEngine.Quaternion"
Vector2		= require "UnityEngine.Vector2"
Vector4		= require "UnityEngine.Vector4"
Color		= require "UnityEngine.Color"
Ray			= require "UnityEngine.Ray"
Bounds		= require "VBounds"
RaycastHit	= require "UnityEngine.RaycastHit"
AnimatorStateInfo	= require "VAnimatorStateInfo"
ContactPoint	= require "UnityEngine.ContactPoint"
Touch		= require "UnityEngine.Touch"
LayerMask	= require "UnityEngine.LayerMask"
Rect		= require "VRect"
Time		= reimport "VTime"

sg.Vector3 = Vector3
sg.Quaternion = Quaternion
sg.Vector2 = Vector2
sg.Vector4 = Vector4
sg.Color = Color
sg.Ray = Ray
sg.Bounds = Bounds
sg.RaycastHit = RaycastHit
sg.AnimatorStateInfo = AnimatorStateInfo
sg.ContactPoint = ContactPoint
sg.Touch = Touch
sg.LayerMask = LayerMask
sg.Rect = Rect

-- Install framework behavior into the original cached value tables.
require("VVector3")(sg.Vector3, sg.Quaternion, Mathf)
require("VVector4")(sg.Vector4)
require("VQuaternion")(sg.Quaternion, sg.Vector3, Mathf)
require("VColor")(sg.Color)

list		= require "list"
utf8		= require "misc.utf8"

require "event"
require "typeof"

require "System.ValueType"
AddValueType(sg.Rect, 13)
require "System.Reflection.BindingFlags"

--require "misc.strict"
