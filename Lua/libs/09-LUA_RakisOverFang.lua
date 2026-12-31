/*	HEADER
	Replaces Fang bossfight with Rakis
	
	CREDITS: UnmatchedBracket
	
*/

local numberFrames = {Z+2, Z+3, Z+4, Z+5, Z+6, Z+7, Z+8, Z+9}
numberFrames[0] = Z+1

local cv_models
local function GetModelsVal()
	if not cv_models
		cv_models = CV_FindVar("gr_models")
	end
	
	return cv_models.value
end

local function afterimage(th,me)
	if not me
	or not me.valid
		return
	end
	
	local ghost = P_SpawnMobjFromMobj(me,0,0,0,MT_TAKIS_AFTERIMAGE)
	ghost.target = me
	
	--ghost.fuse = SoapFetchConstant("afterimages_fuse")
	
	ghost.skin = me.skin
	ghost.scale = me.scale
	
	--ghost.state = me.state
	ghost.sprite = me.sprite
	ghost.sprite2 = me.sprite2
	ghost.takis_frame = me.frame
	ghost.frame = me.frame
	ghost.flags2 = $|MF2_DONTDRAW
	
	ghost.tics = -1
	ghost.colorized = true
	
	ghost.angle = me.angle
	
	local color = SKINCOLOR_GREEN
	
	--not everyone is salmon
	local salnum = #skincolors[ColorOpposite(me.color)]
	do
		th.afterimagecolor = $+1
		if (th.afterimagecolor > #skincolors-1-salnum)
			th.afterimagecolor = 1
		end
	end
	local shift = th.afterimagecolor
	
	--laggy model? dont color shift if it is!
	if (consoleplayer and consoleplayer.valid)
	and (GetModelsVal() and consoleplayer.takistable.io.laggymodel and CV_FindVar("renderer").value == 2)
		shift = 0
	end
	
	color = salnum + shift
	
	if G_GametypeHasTeams()
		color = me.color-1
	end
	ghost.blendmode = AST_ADD
	
	ghost.color = color
	ghost.takis_spritexscale,ghost.takis_spriteyscale = me.spritexscale, me.spriteyscale
	ghost.takis_spritexoffset,ghost.takis_spriteyoffset = me.spritexoffset, me.spriteyoffset
	ghost.takis_rollangle = me.rollangle
	ghost.takis_pitch = me.pitch
	ghost.takis_roll = me.roll
	
	return ghost
end

/*
[x] a = stand
[x] b-d = wait
[x] e = skid
[x] f-h = shoot
[x] i-k = bounce, going higher
[x] l = spring
[x] m,n = fall
[x] o = hurt
[x] p,q = laugh
[x] r = dead
[x] s-u = bomb throw?
[x] v = trip
[x] w = faceplant
[x] x,y = just hopped out of bin
[x] z = above but peeking
[x] 0 = epic smear frame of panik
[x] 1-4 = roll
[x] 5-8 = panik
*/

local fangs = {}

local function UseCloneFighter(fang)
	local onlyfang = false
	local hasrakis = false
	
	for p in players.iterate()
		if (p.spectator) then continue end
		
		if (skins[p.skin].name == TAKIS_SKIN)
		and (p.skincolor == SKINCOLOR_SALMON)
			hasrakis = true
		end
	end
	
	return hasrakis
end

addHook("MobjSpawn",function(mo)
	table.insert(fangs,mo)
	
	if not UseCloneFighter(mo)
		mo.flags2 = $ &~MF2_SLIDEPUSH
		mo.colorized = false
		mo.color = SKINCOLOR_SALMON
	else
		mo.color = SKINCOLOR_SILVER
		mo.flags2 = $|MF2_SLIDEPUSH
		mo.colorized = true
	end
	
	mo.skin = TAKIS_SKIN
end,MT_FANG)

addHook("MobjDamage",function(mo, inf, sor)
	
	if (mo.health > 1)
		S_StartAntonOw(mo)
	elseif P_RandomChance(FU/10)
		S_StartSound(mo, sfx_takoww)
	end
	
	SpawnBam(mo,true)
	S_StartSound(mo,sfx_smack)
	SpawnEnemyGibs(inf or mo,mo,nil,nil,false)
	S_StartSound(mo,sfx_shldls)
end,MT_FANG)

addHook("PostThinkFrame", function()
	if gamestate ~= GS_LEVEL
		fangs = {}
		return
	end
	
	--for mo in mobjs.iterate() do
	for k,mo in ipairs(fangs) do
		if not (mo and mo.valid) then table.remove(fangs,k); continue end
		
		mo.skin = TAKIS_SKIN
		if not UseCloneFighter(mo)
			mo.flags2 = $ &~MF2_SLIDEPUSH
			mo.colorized = false
			mo.color = SKINCOLOR_SALMON
		else
			mo.color = SKINCOLOR_SILVER
			mo.flags2 = $|MF2_SLIDEPUSH
			mo.colorized = true
		end
		local spr2 = mo.sprite2
		local l_spr2 = mo.rakis_lastspr2
		
		--lol
		if (mo.momz*P_MobjFlip(mo) > 0)
		and (mo.flags & (MF_NOCLIP|MF_NOCLIPHEIGHT|MF_NOCLIPTHING))
		and (mo.health)
			mo.flags = $ &~(MF_NOCLIP|MF_NOCLIPHEIGHT|MF_NOCLIPTHING)
		end
		if not mo.health
		and not UseCloneFighter(mo)
			mo.flags2 = $ &~MF2_DONTDRAW
		end
		
		local frame
		if (spr2 == SPR2_CNT1)
		or (spr2 == SPR2_PAIN)
			mo.sprite2 = SPR2_PAIN
			frame = (leveltime / 2) % (skins[TAKIS_SKIN].sprites[SPR2_PAIN].numframes)
		end
		
		if (spr2 == SPR2_FIRE)
		and (l_spr2 ~= SPR2_FIRE)
			S_StartSound(mo,sfx_shgnl)
		elseif (l_spr2 == SPR2_FIRE)
		and (spr2 ~= SPR2_FIRE)
			P_KillMobj(
				P_SpawnMobjFromMobj(mo, 0,0, FixedDiv(mo.height,mo.scale)/2, MT_TAKIS_SHOTGUN),
				mo
			)
		end
		
		if mo.rakis_taunttime
		and not (mo.rakis_delay)
			mo.state = S_PLAY_TAKIS_SMUGASSGRIN
			mo.frame = mo.rakis_tauntspecial and B or A
			mo.rakis_taunttime = $ - 1
			
			if (mo.rakis_taunttime == 0)
				mo.state = S_FANG_IDLE1
			end
		end
		
		if mo.rakis_delay then mo.rakis_delay = $ - 1 end
		
		if (mo.p_target and mo.p_target.valid)
		and not (mo.p_target.health)
		and not (mo.rakis_taunttime)
		and P_IsObjectOnGround(mo)
			mo.rakis_taunttime = 12
			mo.rakis_delay = mo.rakis_taunttime + 1
			mo.rakis_tauntspecial = P_RandomChance(FU/10)
			S_StartSound(mo,sfx_tawhip)
			
		end
		
		if (mo.state == S_FANG_LOBSHOT0)
			mo.state = S_FANG_FIRESTART1
		end
		
		if mo.state >= S_FANG_BOUNCE1
		and mo.state <= S_FANG_BOUNCE4
			if not mo.rakis_bouncing
				mo.rakis_spin = 9
				mo.rakis_angle = mo.angle
			end
			mo.rakis_bouncing = true
		else
			mo.rakis_bouncing = false
		end
		
		if mo.rakis_spin
			mo.sprite2 = SPR2_NADO
			mo.angle = mo.rakis_angle - (mo.rakis_spin*ANG30)
			
			afterimage(mo,mo)
			
			mo.rakis_spin = $ - 1
			if (mo.rakis_spin == 0)
				mo.angle = mo.rakis_angle
			end
		else
			if mo.rakis_angle
				mo.angle = mo.rakis_angle
			end
			mo.rakis_angle = nil
			mo.rakis_spin = nil
			
			if mo.rakis_bouncing
				if mo.momz*P_MobjFlip(mo) > 0
					frame = A
					mo.sprite2 = SPR2_JUMP
				end
				
				afterimage(mo,mo)
			else
				if mo.sprite2 == SPR2_JUMP
					mo.sprite2 = SPR2_FALL
				end
				
				mo.afterimagecolor = 0
			end
		end
		
		if (spr2 == SPR2_MSC4)
			mo.rollangle = $ - ANG2*2
		else
			if l_spr2 == SPR2_MSC4
			or (l_spr2 == SPR2_TDED and P_IsObjectOnGround(mo))
				S_StartSound(mo,sfx_altdi1)
				S_StartSound(mo,sfx_smack)
				S_StartSound(mo,sfx_s3k5d)
				
				P_StartQuake(10*FU, 15, {mo.x, mo.y, mo.z},
					510*mo.scale
				)
				
				for i = 0, 8
					local radius = mo.scale*16
					local fa = (i*ANGLE_45)
					local mz = mo.scale
					local dust = TakisSpawnDust(mo,
						fa,
						0,
						P_RandomRange(-1,2)*mo.scale,
						{
							xspread = 0,
							yspread = 0,
							zspread = (P_RandomFixed()/2*((P_RandomChance(FU/2)) and 1 or -1)),
							
							thrust = 0,
							thrustspread = 0,
							
							momz = P_RandomRange(0,1)*mo.scale,
							momzspread = P_RandomFixed()*((P_RandomChance(FU/2)) and 1 or -1),
							
							scale = mo.scale,
							scalespread = (P_RandomFixed()/2*((P_RandomChance(FU/2)) and 1 or -1)),
							
							fuse = 23+P_RandomRange(-2,3),
						}
					)
					dust.momx = FixedMul(FixedMul(sin(fa),radius),mz)/2
					dust.momy = FixedMul(FixedMul(cos(fa),radius),mz)/2
				end
				
				if (mo.rollangle)
				and not mo.rakis_killedme
					P_SetObjectMomZ(mo, 10*FU)
					mo.state = S_FANG_DIE2
					mo.sprite2 = SPR2_TDED
					mo.rakis_killedme = true
				elseif mo.sprite2 == SPR2_TDED
					mo.sprite2 = SPR2_MSC5
				end
			end
			
			mo.rollangle = 0
		end
		
		if (spr2 == SPR2_SKID)
			frame = B
		else
			S_StopSoundByID(mo, skins[TAKIS_SKIN].soundsid[SKSSKID])
		end
		
		if frame ~= nil
			mo.frame = ($ & ~FF_FRAMEMASK)|frame
		end
		
		mo.rakis_lastspr2 = mo.sprite2
		
		if mo.type == MT_FANG and (mo.sprite == SPR_FANG or mo.sprite == SPR_PLAY)
		and (leveltime == 0)
			local oframe
			if mo.sprite == SPR_FANG then
				oframe = mo.frame & FF_FRAMEMASK
				mo.rakfang_lastframe = oframe
			else
				oframe = mo.rakfang_lastframe or A
			end
			
			mo.sprite = SPR_PLAY
			mo.skin = TAKIS_SKIN
			mo.sprite2 = SPR2_STND
			
--  			print(string.char(oframe + 65))
			local frame = A
			if oframe >= numberFrames[1] and oframe <= numberFrames[4] then
				mo.sprite2 = SPR2_ROLL
				frame = oframe - numberFrames[1]
			elseif oframe == numberFrames[0] or (oframe >= numberFrames[5] and oframe <= numberFrames[8]) then
				mo.sprite2 = SPR2_PAIN
				frame = (leveltime / 2) % 2
			elseif (oframe >= B and oframe <= D) then
				mo.sprite2 = SPR2_STUN
			elseif oframe == E then
				mo.sprite2 = SPR2_SKID
			elseif oframe >= F and oframe <= H then
				mo.sprite2 = SPR2_STND
			elseif oframe >= I and oframe <= K then
				mo.sprite2 = SPR2_NADO
				mo.angle = $ + ANGLE_45
			elseif oframe == L then
				mo.sprite2 = SPR2_SPNG
			elseif oframe == M or oframe == N then
				mo.sprite2 = SPR2_FALL
				frame = oframe - M
			elseif oframe == O then
				mo.sprite2 = SPR2_PAIN
				frame = (leveltime / 2) % 2
				if not mo.rakfang_pain then
					S_StartAntonOw(mo)
				end
			elseif (oframe >= P and oframe <= Q) then
				mo.sprite2 = SPR2_TBRD
				frame = (leveltime / 4) % 6
			elseif oframe == R then
				mo.sprite2 = SPR2_DEAD
				if not mo.rakfang_hasscreamed then
					mo.rakfang_hasscreamed = true
					
					S_StopSound(mo)
					S_StartSound(mo,sfx_buzz3)
					mo.deathfunny = TR
					
					/*
					local gh = P_SpawnGhostMobj(mo)
					gh.flags2 = $|MF2_DONTDRAW
					gh.tics = TR
					
					--this keeps getting removed so idk
					local ki = P_SpawnMobjFromMobj(mo,0,0,0,MT_TAKIS_BROLYKI)
					ki.tracer = gh
					ki.color = mo.color
					*/
					
					/*
					
					local thok = P_SpawnMobjFromMobj(mo,
						0,0,mo.height/2,
						MT_THOK
					)
					thok.height = 40*mo.scale
					thok.dispoffset = -2
					thok.blendmode = AST_SUBTRACT
					thok.color = SKINCOLOR_SALMON
					thok.sprite = SPR_TMIS
					thok.frame = S
					thok.fuse = -1
					thok.tics = TR
					thok.scale = mo.scale/20
					thok.destscale = mo.scale*20
					thok.scalespeed = FixedDiv(thok.destscale - thok.scale,5*FU)
					mo.thok = thok
					*/
				end
				
				if mo.deathfunny
					
					/*
					mo.thok.height = 40*mo.thok.scale
					P_MoveOrigin(mo.thok,
						mo.x,mo.y,
						mo.z - (mo.thok.height/2)
					)
					
					if TR - mo.deathfunny == TR*2/3
						mo.thok.destscale = 0
						mo.thok.scalespeed = FixedDiv(mo.thok.scale,(TR - (TR*2/3))*FU)
					end
					*/
					
					mo.spritexoffset = (mo.deathfunny)*2*FU*((leveltime & 1) and 1 or -1)
					mo.momx,mo.momy,mo.momz = 0,0,0
					mo.flags = $|MF_NOGRAVITY|MF_NOCLIPHEIGHT|MF_NOCLIP
					mo.deathfunny = $-1
					
					if mo.deathfunny == 18
						S_StartSound(mo,sfx_megadi)
					end
					
					if not mo.deathfunny
						mo.flags = $ &~(MF_NOGRAVITY)
						P_Thrust(mo,
							FixedAngle(
								P_RandomRange(0,360)*FU
							),
							25*mo.scale
						)
						L_ZLaunch(mo,25*FU)
						TakisFancyExplode(mo,
							mo.x, mo.y, mo.z,
							P_RandomRange(60,64)*mo.scale,
							16,
							nil,
							15,20
						)
						SpawnEnemyGibs(mo,mo)
						for i = 0,3
							S_StartSound(mo,sfx_tkapow)
						end
						--P_RemoveMobj(mo.thok)
						--mo.thok = nil
					end
				end
				
			elseif (oframe >= S and oframe <= U) then
				mo.sprite2 = SPR2_TBRD
				frame = oframe - S + 1
			elseif oframe == V then
				mo.sprite2 = SPR2_TDED
			elseif oframe == W then
				mo.sprite2 = SPR2_TDD3
				--lul
				/*
				if true
					mo.fuse = -1
				end
				*/
			elseif oframe >= X or oframe <= Z then
				mo.sprite2 = SPR2_STUN
			end
			if oframe == V then
				mo.rollangle = $ - ANG2
			else
				mo.rollangle = 0
			end
			
			mo.rakfang_pain = (oframe == O)
			
			local shotgunnow = (oframe >= F and oframe <= H)
			if shotgunnow != (not not mo.rakfang_hasshotgun) then
				if shotgunnow then
					S_StartSound(nil, sfx_shgnl)
					local x = cos(mo.angle-ANGLE_90)
					local y = sin(mo.angle-ANGLE_90)
					
					mo.rakfang_shotgun  = P_SpawnMobjFromMobj(mo,16*x,16*y,mo.height/2,MT_UNKNOWN)
					mo.rakfang_shotgun.state = S_TAKIS_SHOTGUN
					mo.rakfang_shotgun.target = mo
					mo.rakfang_shotgun.angle = mo.angle
				else
					if mo.rakfang_shotgun and mo.rakfang_shotgun.valid then
						gunragdoll(mo.rakfang_shotgun, mo)
					end
				end
			end
			
			if shotgunnow and mo.rakfang_shotgun and mo.rakfang_shotgun.valid then
				local x = cos(mo.angle-ANGLE_90)
				local y = sin(mo.angle-ANGLE_90)
				P_MoveOrigin(
					mo.rakfang_shotgun,
					mo.x + 16*x,
					mo.y + 16*y,
					mo.rakfang_shotgun.z
				)
				mo.rakfang_shotgun.angle = mo.angle
			end
			mo.rakfang_hasshotgun = shotgunnow
			mo.frame = ($ & ~FF_FRAMEMASK) + frame
			
			--lol
			if (mo.momz*P_MobjFlip(mo) > 0)
			and (mo.flags & (MF_NOCLIP|MF_NOCLIPHEIGHT|MF_NOCLIPTHING))
			and (mo.health)
				mo.flags = $ &~(MF_NOCLIP|MF_NOCLIPHEIGHT|MF_NOCLIPTHING)
			end
			if not mo.health
			and not UseCloneFighter(mo)
				mo.flags2 = $ &~MF2_DONTDRAW
			end
			
		end
	end
end)

local swapped = false
local count = 0
--??? putting this in whitespace errors
addHook("ThinkFrame", do
	if swapped then return end
	if count < 5 then count = $ + 1; return end
	
	TAKIS_BOSSCARDS.bossnames[MT_FANG] = "Rakis"
	
	states[S_FANG_DIE5].var1 = sfx_antjum
	mobjinfo[MT_FANG].activesound = sfx_none
	
	states[S_FANG_BOUNCE1].tics = 0
	states[S_FANG_BOUNCE2].tics = 0
	states[S_FANG_BOUNCE3].tics = 0
	swapped = true
end)

function A_Boss5MakeJunk(actor, var1, var2)
	super(actor, var1, var2)

	if (var2 & 2)
	and not UseCloneFighter(actor)
		local broked = P_SpawnMobjFromMobj(actor, 0, 0, 64<<FRACBITS, MT_GHOST);
		S_StartSound(broked, sfx_antow4 + P_RandomRange(0,1));
		broked.fuse = states[S_FANG_INTRO12].tics+10;
		broked.state = S_ALART1;
	elseif var2 & 1 then
		
	else
		S_StartSound(actor, sfx_s3kd3s);
	end
end

function A_FireShot(actor, var1, var2)
	super(actor, var1, var2)
	
	if actor.type == MT_FANG then
		S_StartSound(actor, sfx_shgns)
		
		local bam = SpawnBam(actor)
		P_MoveOrigin(bam,
			actor.x + P_ReturnThrustX(nil, actor.angle, 20*actor.scale),
			actor.y + P_ReturnThrustY(nil, actor.angle, 20*actor.scale),
			actor.z + actor.height/4
		)
		bam.angle = actor.angle + ANGLE_90
		bam.scale = $/2
		
		P_StartQuake(15*FU, 15, {actor.x, actor.y, actor.z},
			510*actor.scale
		)
		
		P_Thrust(actor, actor.angle, -actor.scale*2)
	end
end

function A_Boss5Jump(actor, var1, var2)
	super(actor, var1, var2)
	
	--make it look like rakis is clutch jumping
	if actor.type == MT_FANG then
		S_StartSoundAtVolume(actor,sfx_cltch2,255*3/5)
		S_StartSoundAtVolume(actor,sfx_cltch3,133)
		S_StartSoundAtVolume(actor,sfx_cltch4,179)
		
		local d1,d2
		local ang = actor.angle
		do
			d1 = P_SpawnMobjFromMobj(actor, -20*cos(ang + ANGLE_45), -20*sin(ang + ANGLE_45), 0, MT_TAKIS_CLUTCHDUST)
			d2 = P_SpawnMobjFromMobj(actor, -20*cos(ang - ANGLE_45), -20*sin(ang - ANGLE_45), 0, MT_TAKIS_CLUTCHDUST)
			d1.angle = R_PointToAngle2(actor.x, actor.y, d1.x, d1.y) --- ANG5
			d2.angle = R_PointToAngle2(actor.x, actor.y, d2.x, d2.y) --+ ANG5
			
			d1.state = S_TAKIS_CLUTCHDUST2
			d2.state = S_TAKIS_CLUTCHDUST2
		end
		
		for j = -1,1,2
			for i = 0,TAKIS_NET.noeffects and 2 or P_RandomRange(2,4)
				
				local dust = TakisSpawnDust(actor,
					ang+FixedAngle(45*FU*j+(P_RandomFixed()*((P_RandomChance(FU/2)) and 1 or -1))),
					P_RandomRange(0,-50),
					P_RandomRange(-1,2)*actor.scale,
					{
						--xspread = 0,--(P_RandomFixed()/2*((P_RandomChance(FU/2)) and 1 or -1)),
						--yspread = 0,--(P_RandomFixed()/2*((P_RandomChance(FU/2)) and 1 or -1)),
						zspread = (P_RandomFixed()*((P_RandomChance(FU/2)) and 1 or -1)),
						
						thrust = P_RandomRange(0,-10)*actor.scale,
						thrustspread = (P_RandomFixed()*((P_RandomChance(FU/2)) and 1 or -1)),
						
						momz = (P_RandomRange(4,0)*i)*(actor.scale/2),
						momzspread = ((P_RandomChance(FU/2)) and 1 or -1),
						
						scale = actor.scale,
						scalespread = (P_RandomFixed()*((P_RandomChance(FU/2)) and 1 or -1)),
						
						fuse = 15+P_RandomRange(-5,5),
					}
				)
			end
		end
		
		actor.sprite2 = SPR2_NADO
	end
end

function A_DoNPCPain(actor, var1, var2)
	super(actor, var1, var2)
	
	if actor.type == MT_FANG
	and (actor.state == S_FANG_DIE2 or not actor.health)
		actor.momz = $*3
	end
end

local colorlist = {
	SKINCOLOR_FLAME,
	SKINCOLOR_GARNET,
	SKINCOLOR_KETCHUP
}

addHook("MobjThinker", function(mo)
	if not (mo.health) then return end
	if (mo.state >= S_SMOKE1 and mo.state <= S_SMOKE5) then return end
	
	if mo.target and mo.target.valid and mo.target.type == MT_FANG then
		if mo.sprite == SPR_CORK then
			S_StopSound(mo)
			mo.sprite = SPR_SHGN
			mo.frame = D|FF_FULLBRIGHT
		end
		
		mo.timealive = ($ or 0)+1
		mo.color = colorlist[P_RandomRange(1,#colorlist)]
		
		local ghost = P_SpawnGhostMobj(mo)
		ghost.colorized = true
		ghost.blendmode = AST_ADD
		ghost.destscale = 1
		ghost.angle = mo.angle+(P_RandomRange(-20,20)*FU+((P_RandomChance(FU/2) and 1 or -1)*P_RandomFixed()))
		P_Thrust(ghost,ghost.angle,-P_RandomRange(10,20)*mo.scale)
		ghost.angle = mo.angle
		P_SetObjectMomZ(ghost,P_RandomRange(-3,3)*ghost.scale)
	end
end, MT_CORK)

addHook("NetVars",function(n)
	fangs = n($)
end)

TAKIS_FILESLOADED = $+1