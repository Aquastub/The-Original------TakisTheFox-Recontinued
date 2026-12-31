/*	HEADER
	Funny stupid SRB2K gimmicks
	
*/
local prn = CONS_Printf
local function GetPlayerHelper(pname)
	-- Find a player using their node or part of their name.
	local N = tonumber(pname)
	if N ~= nil and N >= 0 and N < 32 then
		for player in players.iterate do
			if #player == N then
	return player
			end
		end
	end
	for player in players.iterate do
		if string.find(string.lower(player.name), string.lower(pname)) then
			return player
		end
	end
	return nil
end
local function GetPlayer(player, pname)
	local player2 = GetPlayerHelper(pname)
	if not player2 then
		CONS_Printf(player, "No one here has that name.")
	end
	return player2
end
local function notinlevel()
	if not isdedicatedserver
		return gamestate ~= GS_LEVEL
	else
		if (p == server)
			return false
		else
			return gamestate ~= GS_LEVEL
		end
	end
	return false
end

SafeFreeslot("MT_TAKIS_BOMBLMAO")
SafeFreeslot("S_TAKIS_BOMBLMAO")
states[S_TAKIS_BOMBLMAO] = {
	sprite = SPR_PLAY,
	frame = A|FF_FULLBRIGHT,
	action = function(mo)
		mo.color = 1
		mo.skin = TAKIS_SKIN
		mo.sprite = SPR_PLAY
		mo.sprite2 = SPR2_KART
	end,
	tics = -1,
}
mobjinfo[MT_TAKIS_BOMBLMAO] = {
	doomednum = -1,
	spawnstate = S_TAKIS_BOMBLMAO,
	spawnhealth = 1,
	height = 48*FRACUNIT,
	radius = 24*FRACUNIT,
	speed = 80*FRACUNIT,
	flags = MF_NOGRAVITY|MF_NOCLIP|MF_NOCLIPHEIGHT|MF_SPECIAL|MF_RUNSPAWNFUNC,
	mass = 100,
}

SafeFreeslot("MT_TAKIS_BUMPERLMAO")
SafeFreeslot("S_TAKIS_BUMPERLMAO")
states[S_TAKIS_BUMPERLMAO] = {
	sprite = SPR_TMIS,
	frame = G|FF_FULLBRIGHT,
	tics = -1,
}
mobjinfo[MT_TAKIS_BUMPERLMAO] = {
	doomednum = -1,
	spawnstate = S_TAKIS_BUMPERLMAO,
	painstate = S_TAKIS_BUMPERLMAO,
	spawnhealth = 4,
	damage = 1,
	activesound = sfx_s3k96,
	height = 32*FRACUNIT,
	radius = 45*FRACUNIT,
	speed = 128*FRACUNIT,
	flags = MF_SPECIAL|MF_SLIDEME,
	mass = 100,
}


-- https://github.com/STJr/Kart-Public/blob/44b4a6852858eebba5f9f50da2ac9f4b2889ad1a/src/p_enemy.c#L193
--rubberbanding on this one is a bit harsh but thats the whole point
addHook("MobjThinker",function(spb)
	if not (spb and spb.valid) then return end
	
	spb.succ = true
	spb.skin = TAKIS_SKIN
	spb.sprite2 = SPR2_KART
	spb.color = TakisKart_DriftColor(5)
	local desiredspeed = FixedMul(spb.myspeed,spb.scale)
	local wspeed = desiredspeed
	local xyspeed = desiredspeed
	local zspeed = desiredspeed
	local hang,vang,dist = 0,0,0
	local cx,cy = 0,0
	local targ = spb.target
	if targ == nil
	or not (targ and targ.valid and targ.health)
		if #TAKIS_NET.scoreboard == 0
			P_KillMobj(spb)
			return
		end
		for k,v in ipairs(TAKIS_NET.scoreboard)
			if v and v.realmo and v.realmo.valid and v.realmo.health
				spb.target = v.realmo
				break
			end
		end
		targ = spb.target
	end
	if not (targ and targ.valid) then return end
	
	local p = targ.player
	targ.spbtarg = spb
	
	if targ.pizza_in or targ.pizza_out
		return true
	end
	
	if (targ and targ.health and not (p and p.spectator))
		local defspeed = wspeed
		local range = FixedDiv(100*targ.scale,FixedDiv(spb.myspeed,48*FU))
		local spark = ((10-9)+4)/2
		local easiness = ((9+(10-spark)) << FRACBITS)/2
		
		spb.flags = $ &~MF_NOCLIPTHING
		
		if p
			local fracmax = 32
			
			defspeed = FixedMul(((fracmax+1)<<FRACBITS) - easiness, (148+36)<<14)/fracmax
			
			cx,cy = p.cmomx,p.cmomy
		end
		
		dist = P_AproxDistance(P_AproxDistance(spb.x - targ.x, spb.y - targ.y), spb.z - targ.z)
		
		wspeed = FixedMul(defspeed, FU + FixedDiv(dist-range, range))
		if (wspeed < defspeed)
			wspeed = defspeed;
		end
		if (wspeed > 3*defspeed)
			wspeed = 3*defspeed;
		end
		if (wspeed < 30*targ.scale)
			wspeed = 30*targ.scale;
		end
		if (p.pflags & PF_SLIDING)
			wspeed = p.speed/2;		
		end
		
		hang = R_PointToAngle2(spb.x,spb.y, targ.x,targ.y)
		vang = R_PointToAngle2(0,spb.z, dist, targ.z)
		
		if wspeed > spb.cvmem
			spb.cvmem = $+(wspeed - spb.cvmem)/TR
		else
			spb.cvmem = wspeed
		end
		
		local input = hang - spb.angle
		local invert = (AngleFixed(input) > 180*FU)
		if invert
			input = InvAngle($)
		end
		
		xyspeed = FixedMul(spb.cvmem, max(0, (((195<<FRACBITS) - AngleFixed(input))/90)-FU))
		
		input = FixedAngle(AngleFixed(input)/4)
		if invert
			input = InvAngle($)
		end
		
		spb.angle = $+input
		
		input = vang - spb.movedir
		invert = (AngleFixed(input) > 180*FU)
		if invert
			input = InvAngle($)
		end
		
		zspeed = FixedMul(spb.cvmem, max(0, (((195<<FRACBITS) - AngleFixed(input))/90)-FU))
		input = FixedAngle(AngleFixed(input)/4)
		if invert
			input = InvAngle($)
		end
		
		spb.movedir = $+input
	end
	spb.momx = cx+FixedMul(FixedMul(xyspeed,cos(spb.angle)),cos(spb.movedir))
	spb.momy = cy+FixedMul(FixedMul(xyspeed,sin(spb.angle)),cos(spb.movedir))
	spb.momz = FixedMul(zspeed,sin(spb.movedir))
	
	if spb.viewaway == nil
	or not (spb.viewaway and spb.viewaway.valid)
		spb.viewaway = P_SpawnMobjFromMobj(spb,-100*cos(spb.angle),-100*sin(spb.angle),80*spb.scale,MT_THOK)
		spb.viewaway.angle = spb.angle
		spb.viewaway.flags2 = MF2_DONTDRAW
		spb.viewaway.fuse,spb.viewaway.tics = -1,-1
	elseif (spb.viewaway and spb.viewaway.valid)
		spb.viewaway.angle = spb.angle
		spb.viewaway.flags2 = MF2_DONTDRAW
		spb.viewaway.fuse,spb.viewaway.tics = -1,-1
		P_MoveOrigin(spb.viewaway,
			spb.x-150*cos(spb.angle)+spb.momx,
			spb.y-150*sin(spb.angle)+spb.momy,
			spb.z+70*spb.scale+spb.momz
		)
		if spb.tracer.player.spectator
			spb.tracer.player.awayviewmobj = spb.viewaway
			spb.tracer.player.awayviewtics = 1
		end
	end
	
	if not S_SoundPlaying(spb,sfx_kc64)
		S_StartSound(spb,sfx_kc64)
	end
	
	local waveforce = FixedDiv(FixedHypot(FixedHypot(spb.momx,spb.momy),spb.momz),spb.scale)/FU+5
	spb.spriteyoffset = FixedMul(4*FU,sin(FixedAngle(leveltime*waveforce*FU)))
	spb.shadowscale = FU-(FixedDiv(spb.spriteyoffset,16*FU))
	TakisDoWindLines(spb,spb.momz,spb.color)
	
	local frame = A
	
	if abs((AngleFixed(hang) - AngleFixed(spb.angle))*2) >= 12*FU
		if not S_SoundPlaying(spb,sfx_kartdr)
			S_StartSoundAtVolume(spb,sfx_kartdr,255/2)
		end
		
		local sign = 0
		if ((AngleFixed(hang) - AngleFixed(spb.angle))*2) > 0
			frame = K
			sign = 1
		else
			frame = M
			sign = $-2
		end
		spb.angle = $+(45*FU*sign)
	else
		S_StopSoundByID(spb,sfx_kartdr)
	end
	
	local cang = -(hang - spb.angle)*2
	local viewang = R_PointToAngle(spb.x,spb.y)
	local angledelta = spb.angle - viewang
	local rolladd = FixedMul(cang,sin(abs(angledelta))) +
					FixedMul(cang,cos(angledelta))
	spb.rollangle = rolladd
	spb.frame = ($ &~FF_FRAMEMASK)|(frame+(leveltime % 2))

	if (CV_FindVar("renderer").value == 2
	and CV_FindVar("gr_models").value)
		return
	end
	
	local gh = P_SpawnGhostMobj(spb)
	gh.colorized = true
	gh.blendmode = AST_ADD
	
	
end,MT_TAKIS_BOMBLMAO)

addHook("TouchSpecial",function(spb,th)
	if not (spb and spb.valid) then return end
	if not (th and th.valid) then return true end
	
	local tracer = (gametype ~= GT_SAXAMM) and spb.tracer or nil
	
	if (th.health)
	and CanFlingThing(nil, th,MF_ENEMY|MF_BOSS)
		P_KillMobj(th,spb,tracer)
		return true
	elseif (th.player)
		if (spb.target == th)
			--i'll destroy you to death
			P_DamageMobj(th,spb,tracer,DMG_INSTAKILL)
			if (spb and spb.valid)
				P_KillMobj(th,spb,tracer)
				P_RemoveMobj(spb.viewaway)
			end
			
			S_StartSound(spb, sfx_bkpoof)
			S_StartSound(spb, sfx_bkpoof)
			S_StartSound(spb, sfx_tkapow)
			for i = 0,5
				TakisFancyExplode(th,
					spb.x, spb.y, spb.z,
					P_RandomRange(40,64)*spb.scale,
					16,
					nil,
					10,30
				)
			end
			P_StartQuake(30*FU, TR,
				{x = spb.x, y = spb.y, z = spb.z},
				512*spb.scale
			)
		else
			P_DamageMobj(th,spb,tracer)
			return true
		end
	end
	
end,MT_TAKIS_BOMBLMAO)

addHook("ShouldDamage",function(spb,_,_,_,dmgt)
	if not (spb and spb.valid) then return end
	
	if dmgt == DMG_DEATHPIT
		return false
	end
end,MT_TAKIS_BOMBLMAO)
addHook("MobjDeath",function(spb,_,_,_,dmgt)
	if not (spb and spb.valid) then return end
	
	if dmgt == DMG_DEATHPIT
		return true
	end
end,MT_TAKIS_BOMBLMAO)
addHook("MobjRemoved",function(spb)
	if not (spb and spb.valid) then return end
	
	return true
end,MT_TAKIS_BOMBLMAO)

addHook("TouchSpecial",function(drop,me)
	if not (drop and drop.valid) then return end
	if not (me and me.valid) then return end
	if (me.eflags & MFE_SPRUNG) then return true; end
	
	local strength = 0
	local p = me.player
	local takis = p.takistable
	
	if (drop.health <= 0 or me.health <= 0)
		return true
	end
	
	strength = 140
	
	P_Thrust(drop,R_PointToAngle2(drop.x,drop.y, me.x,me.y),strength*me.scale)
	
	local bumppower = FU
	do
		local speeddamp = FixedDiv(takis.accspeed, 2*p.runspeed)
		bumppower = ease.inquad(
			min(speeddamp,FU),
			FU,
			3*FU*4
		)
		
	end
	drop.health = $-1
	
	if drop.health == 3
		drop.color = SKINCOLOR_LIME
	elseif drop.health == 2
		drop.color = SKINCOLOR_GOLD
	elseif drop.health == 1
		drop.color = SKINCOLOR_CRIMSON
	end
	
	S_StartSound(me,P_RandomRange(sfx_takbn1,sfx_takbn3))
	
	if (p.inkart)
		P_Thrust(me.tracer,
			R_PointToAngle2(me.x,me.y,drop.x,drop.y),
			-FixedMul(FixedHypot(drop.momx,drop.momy) + FixedHypot(me.momx,me.momy),FU) --bumppower)
		)
	end
	
	P_Thrust(me,
		R_PointToAngle2(me.x,me.y,drop.x,drop.y),
		-FixedMul(FixedHypot(drop.momx,drop.momy) + FixedHypot(me.momx,me.momy),FU) --bumppower)
	)
	P_InstaThrust(drop,
		R_PointToAngle2(me.x,me.y,drop.x,drop.y),
		FixedMul(FixedHypot(drop.momx,drop.momy) + FixedHypot(me.momx,me.momy),FU)/2 --bumppower)
	)
	me.momz = -$
	me.eflags = $|MFE_SPRUNG
	
	drop.flags = drop.info.flags
	
	local b1,b2 = SpawnBam(drop,true)
	
	b1.colorized = true
	b1.color = SKINCOLOR_WHITE
	b2.colorized = true
	b2.color = SKINCOLOR_WHITE
	
	if drop.health == 0
		P_RemoveMobj(drop)
	end
	return true
	
end,MT_TAKIS_BUMPERLMAO)
addHook("MobjThinker",P_ButteredSlope,MT_TAKIS_BUMPERLMAO)
addHook("MobjMoveBlocked",function(drop,mo,line)
	P_BounceMove(drop)
end,MT_TAKIS_BUMPERLMAO)

COM_AddCommand("spb", function(p,node,allowself,speed)
	if notinlevel()
		prn(p,"You can't use this right now.")
		return
	end
	
	local thok = P_SpawnMobj(0,0,0,MT_THOK)
	local realmo = (p.realmo or thok)
	local targetmo = TAKIS_NET.scoreboard[1].realmo
	
	local spb = P_SpawnMobjFromMobj(realmo,
		-140*cos(realmo.angle),
		-140*sin(realmo.angle),
		0,MT_TAKIS_BOMBLMAO)
	spb.parent = p
	spb.tracer = realmo
	--P_SetOrigin(spb,0,0,0)
	
	if speed == nil then speed = 48*FU end
	speed = tofixed($)
	print(string.format("%f",speed))
	
	if node ~= nil
		local p2 = GetPlayer(p,node)
		if p2
			
			if not (p2.mo.health)
				prn(p,"This person is already dead, sending to 1st place...")
			else
				targetmo = p2.realmo
			end
			
		end
	end
	
	if targetmo == realmo
	and not allowself
		prn(p,"This would've sent to you. Add true to the end of the command to allow this.")
		P_RemoveMobj(spb)
		return
	end
	
	spb.target = targetmo
	spb.movedir = R_PointToAngle2(spb.x,spb.y, targetmo.x,targetmo.y)
	for p in players.iterate
		if p.realmo ~= targetmo
			S_StartSound(spb,sfx_kc57,p)
		else
			S_StartSound(nil,sfx_kc57,p)
		end
	end
	spb.myspeed = speed
	
	prn(p,"Sent out SPB to "..targetmo.player.name)
end,COM_ADMIN)

COM_AddCommand("bumperlol", function(p)
	if notinlevel()
		prn(p,"You can't use this right now.")
		return
	end
	
	local craw = P_SpawnMobjFromMobj(p.mo,
		P_ReturnThrustX(nil,p.realmo.angle,100*p.mo.scale) + p.realmo.momx,
		P_ReturnThrustY(nil,p.realmo.angle,100*p.mo.scale) + p.realmo.momy,
		0,
		MT_TAKIS_BUMPERLMAO
	)
	craw.flags = $|MF_SLIDEME
	craw.angle = p.realmo.angle
	P_Thrust(craw,craw.angle,64*craw.scale + FixedHypot(p.realmo.momx,p.realmo.momy))
	S_StartSound(p.realmo,sfx_kc5b)
	S_StartSound(p.realmo,sfx_s3k51)
end,COM_ADMIN)

SafeFreeslot("MT_TAKIS_GLIDER")
SafeFreeslot("S_TAKIS_GLIDER")
states[S_TAKIS_GLIDER] = {
	sprite = SPR_TMIS,
	frame = F|FF_FLOORSPRITE,
	action = function(glide)
		if (glide.flags & MF_SPECIAL) then return end
		
		local me = glide.target
		
		if (glide.killme == nil)
			if not (me and me.valid)
			or (me.tracer ~= glide)
			or (me.player.powers[pw_carry] ~= CR_GENERIC)
			or not (me.health)
				glide.killme = TR
				glide.fuse = TR
				glide.target = nil
			end
		end
		
		if (glide.killme)
			glide.flags = $ &~MF_NOGRAVITY
			glide.flags2 = $^^MF2_DONTDRAW
			glide.killme = $ - 1
			if glide.killme <= 0 then P_RemoveMobj(glide); return end
		end
	end,
	tics = 1,
	nextstate = S_TAKIS_GLIDER
}
mobjinfo[MT_TAKIS_GLIDER] = {
	doomednum = -1,
	spawnstate = S_TAKIS_GLIDER,
	deathstate = S_TAKIS_GLIDER,
	spawnhealth = 1,
	height = 24*FRACUNIT,
	radius = 24*FRACUNIT,
	speed = 20*FRACUNIT,
	flags = MF_SPECIAL|MF_NOGRAVITY,
	mass = 100,
}

local function spec(g)
	g.health = g.info.spawnhealth
	g.flags = $|MF_SPECIAL
end

addHook("TouchSpecial",function(glide, me)
	if not (me and me.valid) then return end
	local p = me.player
	
	if not (p and p.valid) then spec(glide); return end
	if (p.powers[pw_carry]) then spec(glide); return end
	
	p.powers[pw_carry] = CR_GENERIC
	me.tracer = glide
	p.pflags = $|PF_JUMPSTASIS
	glide.target = me
	glide.flags = $ &~MF_SPECIAL
end,MT_TAKIS_GLIDER)

addHook("MobjMoveBlocked",function(car, thing,line)
	if ((thing) and (thing.valid)) or ((line) and (line.valid))
		local oldangle = car.angle
		if thing and thing.valid
			
			if (thing.flags & MF_MONITOR)-- and thing.health)
				return false
			end
			K_KartBouncing(false,car,thing)
			
		elseif line and line.valid
			P_BouncePlayerMove(nil,car,car,false)
		end
		
		local bam = SpawnBam(car)
		bam.scale = $/2
		
		S_StartSound(car,sfx_s3k49)
		car.speed = 0
		
		return true
	end
	
end,MT_TAKIS_GLIDER)

addHook("MobjThinker",function(me)
	local p = me.player
	local takis = p.takistable
	
	if p.powers[pw_carry] ~= CR_GENERIC then return end
	if not (me.tracer and me.tracer.valid) then return end
	if me.tracer.type ~= MT_TAKIS_GLIDER then return end
	
	local glide = me.tracer
	glide.flags = $ &~(MF_NOCLIP|MF_NOCLIPHEIGHT|MF_NOCLIPTHING)
	takis.clutchingtime = $ + 1
	glide.color = p.skincolor
	glide.dontdrawforviewmobj = me
	
	if not glide.init
		glide.maxspeed = glide.info.speed
		glide.destspeed = glide.maxspeed
		glide.speed = 0
		glide.init = true
		glide.justbumped = 0
		glide.speedup = 0
		P_CreateFloorSpriteSlope(glide)
		glide.renderflags = $|RF_NOSPLATBILLBOARD|RF_SLOPESPLAT
	end
	
	do
		local target = glide.info.speed
		if (p.cmd.buttons & BT_CUSTOM3)
			target = $*5/2
			target = $ + glide.speedup*2750
			glide.speedup = $ + 1
		else
			glide.speedup = 0
		end
		glide.maxspeed = ease.linear(FU/3, $, target)
	end
	
	if glide.justbumped
		if not glide.nospeedreduct
			glide.speed = 0
			glide.destspeed = glide.info.speed
			glide.speedup = 0
		end
		glide.justbumped = max($ - 1, 0)
	else
		glide.nospeedreduct = nil
	end
	
	glide.angle = $ + FixedMul(me.angle - $, FU/10)
	glide.speed = ease.linear(FU/2, $, glide.destspeed)
	P_Thrust(glide,glide.angle, FixedMul(glide.speed/9, glide.scale))
	
	if (p.cmd.forwardmove ~= 0)
		local factor = FixedDiv(p.cmd.forwardmove*FU, 50*FU)
		factor = $ * P_MobjFlip(me)
		
		local speedmul = FixedMul(max(glide.destspeed - glide.maxspeed, 0), glide.scale)/10
		
		if factor > 0
			speedmul = max($,FU)
			if glide.destspeed <= glide.maxspeed + 5*FU
				glide.destspeed = ease.linear(FixedMul(FU/20, abs(factor)/2), $, FU/2)
			end
		else
			glide.momz = $ + FixedMul(P_GetMobjGravity(glide),
				speedmul
			)
			glide.destspeed = $ + FU*3/2
		end
		P_SetObjectMomZ(glide, FixedMul(FU, FixedMul(factor,speedmul)), true)
	else
		glide.destspeed = ease.linear(FU/15, $, glide.maxspeed)
	end
	
	if glide.z + glide.momz <= glide.floorz
	or glide.z + glide.height + glide.momz >= glide.ceilingz
	and abs(glide.momz) > glide.scale*15
	and not glide.justbumped
		local sign = P_MobjFlip(glide)
		if glide.z + glide.momz <= glide.floorz then sign = -$ end
		
		glide.momz = 0
		if abs(glide.momz) < 15*glide.scale
			glide.momz = -15*glide.scale * sign
		end
		P_ZMovement(glide)
		
		local bam = SpawnBam(glide)
		bam.scale = $/2
		bam.renderflags = $|RF_FLOORSPRITE
		S_StartSound(glide,sfx_s3k49)
		glide.justbumped = 3
		glide.nospeedreduct = true
	end
	
	glide.momx,glide.momy = FixedMul($1,glide.friction),FixedMul($2,glide.friction)
	glide.momz = $*95/100
	
	local mang = R_PointToAngle2(0,0, FixedHypot(glide.momx, glide.momy), glide.momz)
	do
		local angle = glide.angle
		local mang = InvAngle(mang)
		
		me.roll = FixedMul(mang, sin(angle))
		me.pitch = FixedMul(mang, cos(angle))
	end
	
	do
		local slope = glide.floorspriteslope
		slope.o = {
			x = glide.x, y = glide.y, z = glide.z
		}
		slope.zangle = mang
		slope.xydirection = glide.angle
		
		--wumbo steve
		glide.spritexscale = glide.scale
		glide.spriteyscale = FixedMul(cos(slope.zangle), glide.scale + (slope.zangle == ANGLE_90 - 1 and 1024 or 0))
	end
	
	if (p.cmd.buttons & (BT_JUMP|BT_SPIN))
	and not (p.lastbuttons & (BT_JUMP|BT_SPIN))
		glide.flags = $ &~MF_SPECIAL
		glide.killme = TR
		glide.fuse = TR
		p.powers[pw_carry] = CR_NONE
		me.tracer = nil
		glide.target = nil
		me.state = S_PLAY_FALL
		return
	end
	
end,MT_PLAYER)

addHook("PostThinkFrame",do
for p in players.iterate
	local me = p.mo
	
	if not (me and me.valid) then continue end
	if p.powers[pw_carry] ~= CR_GENERIC then continue end
	if not (me.tracer and me.tracer.valid) then continue end
	if me.tracer.type ~= MT_TAKIS_GLIDER then continue end
	
	if R_PointToDist2(me.x,me.y, me.tracer.x,me.tracer.y) > me.tracer.radius * INT8_MAX
		P_MoveOrigin(me.tracer,
			me.x,
			me.y,
			me.z
		)
	end
	
	me.momx = me.tracer.momx
	me.momy = me.tracer.momy
	me.momz = me.tracer.momz
	
	me.z = $ - 27*me.scale*P_MobjFlip(me)
end
end)

TAKIS_FILESLOADED = $+1