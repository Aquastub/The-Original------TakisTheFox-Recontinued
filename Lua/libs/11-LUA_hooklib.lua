--this file is completely reusable if you wanna add compat for
--takis and soap for your mod, just make sure you keep the existing event types
--not my code anyway lol, its unmatched_brackets (AND JISKS) from PTSR and SaxaMM

if not rawget(_G,"Takis_Hook")
	rawset(_G, "Takis_Hook", {})
	Takis_Hook.events = {}
end

/*
	return value: Boolean (override default behavior?)
	true = override, otherwise hook is ran then the default function after
*/
local handler_snaptrue = {
	func = function(current, result)
		return result or current
	end,
	initial = false
}

/*
	if true, then the default func will run
	if false, then the default func will be forced to not run
	if nil, use the default behavior
	...generally
*/
local handler_snapany = {
	func = function(current, result)
		if result ~= nil then
			return result
		else
			return current
		end
	end,
	initial = nil
}
local handler_default = handler_snaptrue

local typefor_mobj = function(this_mobj, type)
	return this_mobj.type == type
end

local events = {}
events["CanPlayerHurtPlayer"] = {handler = handler_snapany}
events["CanFlingThing"] = {handler = handler_snapany, typefor = typefor_mobj}
events["NoAbility"] = {}

--check for new events...
for event_name, event_t in pairs(events)
	if (Takis_Hook.events[event_name] == nil)
		Takis_Hook.events[event_name] = event_t
	else
		print("\x83TAKIS:\x80 Hooklib found an existing hookevent, not adding. (\""..event_name..'")')
	end
end

Takis_Hook.addHook = function(hooktype, func, typefor)
	if Takis_Hook.events[hooktype] then
		table.insert(Takis_Hook.events[hooktype], {
			func = func,
			typedef = typefor,
			errored = false
		})
	else
		error("\x83TAKIS: \x82WARNING:\x80 Hook type \""..hooktype.."\" does not exist.", 2)
	end
end

Takis_Hook.runHook = function(hooktype, ...)
	if not Takis_Hook.events[hooktype] then
		error("\x83TAKIS: \x82WARNING:\x80 Can't run a nonexistant hooktype! (\""..hooktype..'"', 2)
	end
	
	local handler = Takis_Hook.events[hooktype].handler or handler_default
	local override = handler.initial

    for i,v in ipairs(Takis_Hook.events[hooktype]) do
		if Takis_Hook.events[hooktype].typefor ~= nil
			if Takis_Hook.events[hooktype].typefor( ({...})[1], v.typedef) == false then continue end
		end
		
		local status, result = pcall(v.func, ...)
		if status then
			override = handler.func(override, result)
		elseif not v.errored then
			v.errored = true
			print("\x83TAKIS: \x82WARNING:\x80 Hook " .. hooktype .. " handler #" .. i .. " error:")
			print(result)
		end
    end

    return override
end
