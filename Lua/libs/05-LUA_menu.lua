/*	HEADER
	Master table for Takis Menu
	
*/

local liteBuild = dofile("liteBuild.lua")

--this isnt synched so we can put functions in here!!!!!!!
rawset(_G, "TAKIS_MENU",{})
local tm = TAKIS_MENU
tm.entries = {}
tm.nextid = 0

--CV_Possible_Value-like
local TV_OnOff = {[0] = "Off",[1] = "On"}

local function CreateMenuPage(prop)
	local id = tm.nextid
	tm.entries[id] = shallowCopy(prop)
	tm.nextid = $ + 1
	return id
end

/*
tm.achpage = 1
tm.linpage = 3
tm.toypage = 4
tm.netpage = 6
*/
tm.achpage = -1
tm.linpage = -1
tm.toypage = -1
tm.netpage = -1

CreateMenuPage({
	title = "Takis Help",
	color = "p.skincolor",
	text = {
		"Menu Help",
		"Takis Manual",
		"Takis Tutorial",
		'Important Letter',
	},
	commands = {
		"showmenuhints",
		"instructions",
		"takistutorial",
		"importantletter",
	},
	hints = {
		"Show the controls.",
		"Print the manual URL in console.",
		"Warp to the Tutorial level. Singleplayer only.",
		"Get important lore for your journey's purpose."
	}
})
if not liteBuild
	tm.achpage = CreateMenuPage({
		title = "Achievements",
		color = SKINCOLOR_CARBON,
		text = {''},
	})
end
CreateMenuPage({
	title = "Takis Options",
	color = SKINCOLOR_FOREST,
	text = {
		"",
		"No PT Happy Hour",
		"More Happy Hour",
		"",
		"",
		"Taunt Menu Cursor",
		"Clutch Meter Location",
		"Don't Show Ach. Messages",
		"MinHud",
		"",
		"",
		"Quakes",
		"Flashes",
		"Share Combos",
		"",
		"",
		"Laggy Model",
		"Autosaving",
	},
	patches = {
		[1] = {on = "TA_POOPSHIT"},
	},
	table = "takis.io",
	values = {
	"Pizza Time Spice Runners",
		"nohappyhour",
		"morehappyhour",
	"",
	"HUD Options",
		"tmcursorstyle",
		"clutchstyle",
		"dontshowach",
		"minhud",
	"",
	"Gameplay Options",
		"quakes",
		"flashes",
		"sharecombos",
	"",
	"Misc.",
		"laggymodel",
		"autosave",
	},
	textvalues = {
		nil, --"Pizza Time Spice Runners",
		TV_OnOff,TV_OnOff,
		nil,
		nil, --"HUD Options",
		{[1] = "Numbers 1-7",[2] = "Weapon Next/Prev"},
		{[0] = "Lives area",[1] = "Near Takis"},
		TV_OnOff,TV_OnOff,
		nil,
		nil, --"Gameplay Options",
		TV_OnOff,TV_OnOff,TV_OnOff,
		nil,
		nil, --"Misc.",
		TV_OnOff,TV_OnOff
	},
	commands = {
		nil,
		"nohappyhour",
		"morehappyhour",
		nil,
		nil,
		"tauntmenucursor",
		"clutchstyle",
		"dontshowach",
		"minhud",
		nil,
		nil,
		"quakes",
		"flashes",
		"sharecombos",
		nil,
		nil,
		"laggymodel",
		"letautosave",
	},
	hints = {
		nil,
		"Toggles Happy Hour in Pizza Time Spice Runners.",
		"Toggles other characters getting Happy Hour in PTSR.",
		nil,
		nil,
		"Toggles the cursor in the Taunt Menu. (TF+C1)",
		"Clutch Bar or Clutch Meter.",
		"Don't show other Takis' achievements.",
		"Toggles Minimal HUD elements for Takis.",
		nil,
		nil,
		"Toggles screen quakes.",
		"Toggles screen flashes and flashing objects.",
		"Share combos with other Takis.",
		nil,
		nil,
		"Toggles Afterimage color shifting for models.",
		"Toggles Autosaving every minute and when exiting levels.",
	}
})
tm.linpage = CreateMenuPage({
	title = "Driver's License",
	color = SKINCOLOR_GOLD,
	text = {''},
	commands = {
		"changemugshot"
	}
})
tm.toypage = CreateMenuPage({
	title = "Toys",
	color = SKINCOLOR_GALAXY,
	text = {''},
})
CreateMenuPage({
	title = "Config Stuff",
	color = SKINCOLOR_GREY,
	text = {
		"Save Config",
		"Create Backup",
		"Load Config",
		"Load Backup",
		"Delete Achievements",
		"",
		"$$$$$",
		"$$$$$$",
	},
	commands = {
		"saveconfig",
		"saveconfig true",
		"loadconfig",
		"loadconfig true",
		"deleteachievements",
	},
	hints = {
		nil,nil,nil,nil,nil,nil,
		"If your config is outdated, it simply means it is not\n"..
		"up to date with your current settings."
	}
})
tm.netpage = CreateMenuPage({
	title = "Net Stuff",
	color = SKINCOLOR_GOLD,
	text = {
		"Nerf Armas",
		"Tauntkills",
		"No achievements",
		"Ragdoll collaterals",
		"Heartcards",
		"Hammer quakes",
		"Toggle Happy Hour",
		"No effects",
	},
	values = {
		"nerfarma",
		"tauntkillsenabled",
		"noachs",
		"collaterals",
		"cards",
		"hammerquakes",
		CV_TAKIS.happytime.value == 1,
		"noeffects",
	},
	--must be consvar_t, must be on/off, yes/no, true/false
	cvars = {
		CV_TAKIS.nerfarma,
		CV_TAKIS.tauntkills,
		CV_TAKIS.achs,
		CV_TAKIS.collaterals,
		CV_TAKIS.heartcards,
		CV_TAKIS.hammerquake,
		CV_TAKIS.happytime,
		CV_TAKIS.noeffects,
	},
	hints = {
		"Toggles Powerful Arma & normal Arma for Takis.",
		"Toggles tauntkills for Takis.",
		"Toggles Takis being able to get achievements.",
		"Toggles ragdolls being able to kill other things.",
		"Toggles things dropping Heart Cards on death.",
		"Toggles Takis' Hammer Blast causing quakes when landing.",
		"Toggles Singleplayer Happy Hour.\nRestart map for changes to take place.",
		"Toggles Takis' more taxxing effects.",
	}
})

--Epic.
--hacky solution to get this thing in, since it isnt a _NET var anymore
addHook("ThinkFrame",do
	if tm.netpage == -1 then return end
	
	tm.entries[tm.netpage].values[7] = CV_TAKIS.happytime.value == 1
end)

if (TAKIS_ISDEBUG)
	tm.debugpage = #tm.entries + 1
	tm.entries[tm.debugpage] = {
		title = "Debug",
		color = SKINCOLOR_SEAFOAM,
		noprefix = true,
		text = {
			"Instant exit",
			"Panic!",
			"Shotgunify",
			"Test Map 1",
			"Test Map 2",
			"\x82".."Debug Flags:",
		},
		table = "_G",
		values = {
			nil,
			nil,
			nil,
			nil,
			nil,
			nil
		},
		commands = {
			"leave",
			"panic 3 2",
			"shotgun",
			"testmap 1",
			"testmap 2",
			nil,
		},
		hints = {
			"Leave the level instantly.",
			"Triggers Happy Hour with 3 minutes.",
			"Instant shotgunify.",
			"Warp to Test Room.",
			"Warp to Kart Test Room.",
			"Clientside debug flags.",
		}
	}
	local numtxt = #tm.entries[tm.debugpage].text
	local dbgflags = {
		"BUTTONS",
		"STATE",
		"ACH",
		"QUAKE",
		"HAPPYHOUR",
		"ALIGNER",
		"PFLAGS",
		"BLOCKMAP",
		"SPEEDOMETER",
		"HURTMSG",
		"BOSSCARD",
		"NET",
		"MUSIC",
	}
	for k,v in ipairs(dbgflags)
		tm.entries[tm.debugpage].text[numtxt+k] = v
	end
	for k,v in ipairs(dbgflags)
		tm.entries[tm.debugpage].commands[numtxt+k] = "setdebug "..v
	end
	addHook("ThinkFrame",do
		for i = 1,#dbgflags
			local bit = 1<<(i-1)
			tm.entries[tm.debugpage].values[numtxt+i] = (TAKIS_DEBUGFLAG&bit)==bit
		end
	end)
	
end

TAKIS_FILESLOADED = $+1
