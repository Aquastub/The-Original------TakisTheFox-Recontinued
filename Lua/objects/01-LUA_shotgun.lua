/*	HEADER
	Handles shotgun mobj, bullets, and boxes
	
*/

SafeFreeslot("SPR2_SGST")
SafeFreeslot("S_PLAY_TAKIS_SHOULDERBASH")
states[S_PLAY_TAKIS_SHOULDERBASH] = {
    sprite = SPR_PLAY,
    frame = SPR2_PLHD, --SPR2_SGBS,
    tics = TR,
    nextstate = S_PLAY_TAKIS_RESETSTATE
}
SafeFreeslot("S_PLAY_TAKIS_SHOULDERBASH_JUMP")
states[S_PLAY_TAKIS_SHOULDERBASH_JUMP] = {
    sprite = SPR_PLAY,
    frame = SPR2_PLHD, --SPR2_SGBS,
    tics = 4,
    nextstate = S_PLAY_TAKIS_SHOULDERBASH
}

SafeFreeslot("S_PLAY_TAKIS_SHOTGUNSTOMP")
states[S_PLAY_TAKIS_SHOTGUNSTOMP] = {
    sprite = SPR_PLAY,
    frame = A|FF_ANIMATE|SPR2_SGST,
    tics = -1,
    nextstate = S_PLAY_STND
}

SafeFreeslot("SPR_SHGN")

local colorlist = {
	SKINCOLOR_FLAME,
	SKINCOLOR_GARNET,
	SKINCOLOR_KETCHUP
}
SafeFreeslot("MT_TAKIS_GUNSHOT")
SafeFreeslot("S_TAKIS_GUNSHOT")
states[S_TAKIS_GUNSHOT] = {
	sprite = SPR_SHGN,
	frame = D|FF_FULLBRIGHT,
	action = function(mo)
		A_ThrownRing(mo)
		mo.color = colorlist[P_RandomRange(1,#colorlist)]
		mo.flags2 = $|MF2_RAILRING
	end,
	tics = 1,
	nextstate = S_TAKIS_GUNSHOT
}
mobjinfo[MT_TAKIS_GUNSHOT] = {
	doomednum = -1,
	spawnstate = S_TAKIS_GUNSHOT,
	spawnhealth = 1,
	height = 32*FRACUNIT,
	radius = 16*FRACUNIT,
	speed = 120*FRACUNIT,
	flags = MF_NOBLOCKMAP|MF_MISSILE|MF_NOGRAVITY|MF_RUNSPAWNFUNC
}

SafeFreeslot("S_TAKIS_SHOTGUN")
states[S_TAKIS_SHOTGUN] = {
	sprite = SPR_SHGN,
	frame = A,
	tics = -1,
}

SafeFreeslot("MT_TAKIS_SHOTGUN")
mobjinfo[MT_TAKIS_SHOTGUN] = {
	doomednum = -1,
	spawnstate = S_TAKIS_SHOTGUN,
	--mt_playuer
	flags = MF_NOCLIP|MF_NOCLIPHEIGHT|MF_NOCLIPTHING|MF_NOGRAVITY,
	height = 5*FRACUNIT,
	radius = 5*FRACUNIT,
}

function A_ShotgunBox(mo)
	local gun = P_SpawnMobjFromMobj(mo,0,0,0,MT_TAKIS_SHOTGUN)
	gun.dropped = true
	local oldscale = gun.scale
	gun.scale = $/20
	L_ZLaunch(gun,4*FU)
	gun.destscale = oldscale
	if mo.forcebox
		gun.forceon = true
	end
	
	if mo.info.seesound
		local g = P_SpawnGhostMobj(mo)
		g.tics = -1
		g.flags2 = $|MF2_DONTDRAW
		g.fuse = TR
		S_StartSound(g,mo.info.seesound)
	end
	
end

SafeFreeslot("S_SHOTGUN_BOX")
states[S_SHOTGUN_BOX] = {
	sprite = SPR_TVSG,
	frame = A,
	tics = 2,
	nextstate = S_BOX_FLICKER
}
SafeFreeslot("S_SHOTGUN_ICON1")
SafeFreeslot("S_SHOTGUN_ICON2")
states[S_SHOTGUN_ICON1] = {
	sprite = SPR_TVSG,
	frame = FF_ANIMATE|C,
	tics = 18,
	var1 = 3,
	var2 = 4,
	nextstate = S_SHOTGUN_ICON2
}
states[S_SHOTGUN_ICON2] = {
	sprite = SPR_TVSG,
	frame = C,
	tics = 18,
	action = A_ShotgunBox,
	nextstate = S_NULL
}

SafeFreeslot("MT_SHOTGUN_BOX")
SafeFreeslot("MT_SHOTGUN_ICON")
SafeFreeslot("MT_SHOTGUN_GOLDBOX")

function A_GoldMonitorPop(mo)
	--override shotgun boxesx
	--these guys use a different action
	if mo.type == MT_SHOTGUN_GOLDBOX
		
		local item = 0
		if mo.info.damage == MT_UNKNOWN
			super(mo)
			return
		else
			item = mo.info.damage
		end
		
		if item == 0
			super(mo)
			return
		end
		
		if (mo.target and mo.target.player)
			mo.target.player.numboxes = $-1
		end
		mo.fuse = 0
		
		local itemmo = P_SpawnMobjFromMobj(mo,0,0,13*FU,item)
		itemmo.target = mo.target
		itemmo.forcebox = mo.forcebox
		
		S_StartSound(mo,mo.info.deathsound)
		
		mo.flags = $ &~(MF_MONITOR|MF_SHOOTABLE)
		
		return
	else
		super(mo)
	end
	
end

function A_MonitorPop(mo)
	--override shotgun boxesx
	if mo.type == MT_SHOTGUN_BOX
	--or mo.type == MT_SHOTGUN_GOLDBOX
	--these guys use a different action
		
		local item = 0
		if mo.info.damage == MT_UNKNOWN
			super(mo)
			return
		else
			item = mo.info.damage
		end
		
		if item == 0
			super(mo)
			return
		end
		
		local itemmo = P_SpawnMobjFromMobj(mo,0,0,13*FU,item)
		itemmo.target = mo.target
		itemmo.forcebox = mo.forcebox
		
		S_StartSound(mo,mo.info.deathsound)
		P_SpawnMobjFromMobj(mo,0,0,mo.height/4,MT_EXPLODE)
		
		mo.health = 0
		mo.flags = $|MF_NOCLIP &~MF_SOLID
		
		return
	else
		super(mo)
	end
	
end

mobjinfo[MT_SHOTGUN_BOX] = {
	--$Name Shotgun Box
	--$Sprite TVSGA0
	--$Category Takis Stuff
	
	--DEPRECATED
	--Flags4Text Force On
	--Flags8Text Golden
	
	--$Arg0 Parameters
	--$Arg0Type 12
	--$Arg0Enum {1="Golden"; 2="Force On";}
	--$Arg0Flags {1="Golden"; 2="Force On";}
	
	--$NotAngled
	
	doomednum = 7002,
	spawnstate = S_SHOTGUN_BOX,
	painstate = S_SHOTGUN_BOX,
	deathstate = S_BOX_POP1,
	deathsound = sfx_pop,
	reactiontime = 8,
	speed = 1,
	damage = MT_SHOTGUN_ICON,
	mass = 100,
	flags = MF_SOLID|MF_SHOOTABLE|MF_MONITOR,
	height = 40*FRACUNIT,
	radius = 18*FRACUNIT,
}
mobjinfo[MT_SHOTGUN_ICON] = {
	doomednum = -1,
	spawnstate = S_SHOTGUN_ICON1,
	seesound = sfx_ncitem,
	reactiontime = 10,
	speed = 2*FRACUNIT,
	damage = 62*FRACUNIT,
	mass = 100,
	flags = MF_NOBLOCKMAP|MF_NOCLIP|MF_SCENERY|MF_NOGRAVITY|MF_BOXICON,
	height = 14*FRACUNIT,
	radius = 8*FRACUNIT,
}

SafeFreeslot("S_SHOTGUN_GOLDBOX")
states[S_SHOTGUN_GOLDBOX] = {
	sprite = SPR_TVSG,
	frame = B,
	tics = 2,
	nextstate = S_GOLDBOX_FLICKER,
	action = A_GoldMonitorSparkle,
}
mobjinfo[MT_SHOTGUN_GOLDBOX] = {
	doomednum = -1,
	spawnstate = S_SHOTGUN_GOLDBOX,
	painstate = S_SHOTGUN_GOLDBOX,
	deathstate = S_GOLDBOX_OFF1,
	attacksound = sfx_monton,
	deathsound = sfx_pop,
	reactiontime = 8,
	speed = 1,
	damage = MT_SHOTGUN_ICON,
	mass = 100,
	flags = MF_SOLID|MF_SHOOTABLE|MF_MONITOR|MF_GRENADEBOUNCE,
	height = 44*FRACUNIT,
	radius = 20*FRACUNIT,
}

local function L_ZCollide(mo1,mo2)
	if mo1.z > mo2.height+mo2.z then return false end
	if mo2.z > mo1.height+mo1.z then return false end
	return true
end

--SHOTGUN
addHook("MobjThinker",function(mo)
	if not mo
	or not mo.valid
		return
	end
	
	if (mo.dropped)
		mo.flags = MF_SPECIAL|MF_NOGRAVITY
		mo.momz = $*70/71
		
		local grounded = P_IsObjectOnGround(mo)
		if mo.groundtime == nil
			mo.groundtime = 0
		end
		if mo.timealive == nil
			mo.timealive = 1
		else
			mo.timealive = $+1
		end
		
		--end of life blinking
		if (mo.timealive >= 50*TR)
			if (mo.timealive%2)
				mo.flags2 = $ &~MF2_DONTDRAW
			else
				mo.flags2 = $|MF2_DONTDRAW
			end
			if (mo.timealive >= 60*TR)
				P_RemoveMobj(mo)
				return
			end
		end
		
		if grounded			
			mo.groundtime = $+1
			local waveforce = FU
			local ay = FixedMul(waveforce,sin(mo.groundtime*3*ANG2))
			mo.spriteyoffset = 6*FU+ay
		else
			if mo.groundtime
				mo.groundtime = $-1
			end
		end
		
		mo.angle = $+FixedAngle(5*FU)
		return
	end
	
	if not mo.ragdoll
		if not mo.target
		or not mo.target.valid
			P_KillMobj(mo)
			return
		end
		
		local p = mo.target.player
		if not (p.takistable.transfo & TRANSFO_SHOTGUN)
			P_KillMobj(mo)
			return
		end
		
		local trans = 0
		
		if (p.takistable.noability & NOABIL_SHOTGUN)
			trans = FF_TRANS50
		end
		
		local angle = p.drawangle-ANGLE_90
		
		mo.angle = p.drawangle
		mo.scale = mo.target.scale
		
		if mo.target.eflags & MFE_VERTICALFLIP
			mo.eflags = $|MFE_VERTICALFLIP
		else
			mo.eflags = $ &~MFE_VERTICALFLIP
		end
		P_MoveOrigin(mo,
			mo.target.x + P_ReturnThrustX(nil,angle,18*mo.scale),
			mo.target.y + P_ReturnThrustY(nil,angle,18*mo.scale),
			GetActorZ(mo.target,mo,1)
				+(mo.target.height/2*P_MobjFlip(mo.target))
		)
		
		if not (camera.chase)
			mo.flags2 = $|MF2_DONTDRAW
		else
			mo.flags2 = $ &~MF2_DONTDRAW
		end
		
		mo.pitch,mo.roll = mo.target.pitch,mo.target.roll
		mo.frame = A|trans
	else
		local rag = mo
		
		rag.pitch,rag.roll = 0,0
		
		rag.timealive = $+1
		if rag.timealive % 5 == 0
			TakisSpawnDust(rag,
				rag.angle,
				0,
				0,
				{
					xspread = 0,
					yspread = 0,
					zspread = 0,
					
					thrust = 0,
					thrustspread = 0,
					
					momz = 0,
					momzspread = 0,
					
					scale = rag.scale,
					scalespread = 0,
					
					fuse = 15,
				}
			)
		end
		
	end
	
end,MT_TAKIS_SHOTGUN)

local function gunragdoll(gun,i)
	local rag = P_SpawnMobjFromMobj(gun,0,0,0,MT_TAKIS_SHOTGUN)
	rag.ragdoll = true
	rag.timealive = 0
	rag.flags = $ &~MF_NOGRAVITY
	rag.fuse = 4*TR
	rag.frame = B
	rag.rollangle = ANGLE_90-(ANG10*3)
	
	L_ZLaunch(rag,10*FU)
	if i and i.valid
		P_Thrust(rag, R_PointToAngle2(rag.x,rag.y, i.x,i.y), -5*rag.scale)
	end
	S_StartSound(i,sfx_shgnk)
end

addHook("MobjDeath",function(gun,i,s)
	if not gun.dropped
		if not gun.ragdoll
			gunragdoll(gun,i)
		end
	else
		if (s and s.valid)
		and s.health
		and (s.player and s.player.valid)
			if (s.skin == TAKIS_SKIN)
				if (s.player.takistable.transfo & TRANSFO_SHOTGUN)
					gun.flags = MF_SPECIAL|MF_NOGRAVITY
					gun.dropped = true
					gun.health = 1
					return true
				end
				TakisShotgunify(s.player,gun.forceon ~= nil)
				TakisGiveCombo(s.player,s.player.takistable,false,true)
			else
				gun.flags = MF_SPECIAL|MF_NOGRAVITY
				gun.dropped = true
				gun.health = 1
				return true
				--gunragdoll(gun,s)
			end
		end
	end
end,MT_TAKIS_SHOTGUN)
--

--SHOTGUN SHOT

--specki is strangely invulnerable to this
addHook("MobjMoveCollide",function(shot,mo)
	if not shot
	or not shot.valid
		return
	end
	
	if not L_ZCollide(shot,mo)
		return
	end
	
	if not mo.health
		return
	end
	
	if not (shot.parent and shot.parent.valid)
		return
	end
	
	--i saw a server do this, so let em do it *externally*.....
	if mobjinfo[MT_TAKIS_GUNSHOT].noinstakill ~= nil then return end
	
	if (SPIKE_LIST[mo.type] == true)
		P_KillMobj(mo,shot,shot.parent)
		return
	end
	
	if (CanFlingThing(shot.parent.player, mo)
	or (
		mo.type == MT_PLAYER
		and CanPlayerHurtPlayer(shot.parent.player,mo.player,true)
		--dont kill ourselves though
		and (mo ~= shot.parent)
	))
	and (mo.health)
		S_StartSound(mo,sfx_sdmkil)
		SpawnEnemyGibs(shot,mo)
		SpawnBam(mo,true)
		if (mo.type ~= MT_PLAYER)
			if (mo.flags & MF_BOSS)
				local boom = P_SpawnMobjFromMobj(mo,0,0,0,MT_THOK)
				boom.flags2 = $|MF2_DONTDRAW
				boom.radius,boom.height = mo.radius,mo.height
				
				S_StartSound(mo,sfx_tkapow)
				for i = 0,P_RandomRange(10,20)
					A_BossScream(boom,1,MT_SONIC3KBOSSEXPLODE)
				end
				DoFlash(shot.parent.player,PAL_WHITE,3)
			end
			SpawnRagThing(mo,shot,shot.parent)
		else
			--dont hurt other shotgunners with chainguns
			if (mo.player.takistable.transfo & TRANSFO_SHOTGUN)
			and (TAKIS_NET.chaingun)
				return false
			end
			
			P_KillMobj(mo,shot,shot.parent)
			P_InstaThrust(mo,R_PointToAngle2(shot.x,shot.y, mo.x,mo.y),50*shot.scale)
			local boom = P_SpawnMobjFromMobj(mo,0,0,0,MT_THOK)
			boom.flags2 = $|MF2_DONTDRAW
			boom.radius,boom.height = mo.radius,mo.height
			
			S_StartSound(mo,sfx_tkapow)
			for i = 0,P_RandomRange(10,20)
				A_BossScream(boom,1,MT_SONIC3KBOSSEXPLODE)
			end
			DoFlash(mo.player,PAL_NUKE,3)
			TakisFancyExplode(mo,
				mo.x, mo.y, mo.z,
				P_RandomRange(60,64)*mo.scale,
				40,
				nil,
				15,20
			)
		end
		return true
	end
	
end,MT_TAKIS_GUNSHOT)

local colorlist = {
	SKINCOLOR_FLAME,
	SKINCOLOR_GARNET,
	SKINCOLOR_KETCHUP
}
local hitscan = true

addHook("MobjThinker",function(shot)
	TakisBreakAndBust(nil,shot)
	shot.timealive = $+1
	
	if shot.timealive < 3 and hitscan then return end
	
	if hitscan
		for i = 1,256
			if not (shot and shot.valid)
				return
			end
			
			shot.color = colorlist[P_RandomRange(1,#colorlist)]
			local ghost = P_SpawnGhostMobj(shot)
			ghost.fuse = TR/2
			ghost.colorized = true
			ghost.blendmode = AST_ADD
			ghost.destscale = 1
			ghost.angle = shot.angle+(P_RandomRange(-20,20)*FU+((P_RandomChance(FU/2) and 1 or -1)*P_RandomFixed()))
			P_Thrust(ghost,ghost.angle,-P_RandomRange(10,20)*shot.scale)
			ghost.angle = shot.angle
			P_SetObjectMomZ(ghost,P_RandomRange(-3,3)*ghost.scale)
			
			P_XYMovement(shot)
			if (shot and shot.valid)
				P_ZMovement(shot)
			else
				return
			end
		end
		
		if (shot and shot.valid)
			P_RemoveMobj(shot)
		end
	else
		shot.color = colorlist[P_RandomRange(1,#colorlist)]
		local ghost = P_SpawnGhostMobj(shot)
		ghost.colorized = true
		ghost.blendmode = AST_ADD
		ghost.destscale = 1
		ghost.angle = shot.angle+(P_RandomRange(-20,20)*FU+((P_RandomChance(FU/2) and 1 or -1)*P_RandomFixed()))
		P_Thrust(ghost,ghost.angle,-P_RandomRange(10,20)*shot.scale)
		ghost.angle = shot.angle
		P_SetObjectMomZ(ghost,P_RandomRange(-3,3)*ghost.scale)
	
	end
	
end,MT_TAKIS_GUNSHOT)

addHook("MobjDeath",function(shot,i,s)
	if (shot.timealive)
		shot.health = 1
		return true
	end
	if ((i == shot.parent) or (s == shot.parent))
	or ((i and i.valid or s and s.valid))
		shot.health = 1
		return true
	end
end,MT_TAKIS_GUNSHOT)
--

--SHOTGUN BOXES
local SHOTGUN_GOLDEN = (1<<0)
local SHOTGUN_FORCED = (1<<1)

addHook("MapThingSpawn",function(mo,mt)
	if not (mo and mo.valid) then return end
	
	if mt.args[0] & SHOTGUN_GOLDEN
		mo.type = MT_SHOTGUN_GOLDBOX
	end
	if mt.args[0] & SHOTGUN_FORCED
		mo.forcebox = true
	end
	
	/*
	if mt.options & MTF_AMBUSH
		mo.type = MT_SHOTGUN_GOLDBOX
		if mt.options & MTF_OBJECTSPECIAL
			mo.forcebox = true
		end
		return
	end
	if mt.options & MTF_OBJECTSPECIAL
		mo.forcebox = true
	end
	*/
	
end,MT_SHOTGUN_BOX)
--

TAKIS_FILESLOADED = $+1