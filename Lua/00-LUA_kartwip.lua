/*	HEADER
	Kart rewrite
	
*/

local CMD_DEADZONE		= 14
local MAPSCALE			= FU

--double ternary oooo ma gawd
local function sign(a)
	return a > 1 and 1 or (a < 0 and -1 or 0)
end
rawset(_G,"TakisKart_GetGearMul",function()
	return FU
end)

rawset(_G,"TakisKart_Framesets",{
	--takiskart v1
	norm = {
		neutral = A,
		turnL = D,
		turnR = G,
		pain = J,
		driftL = K,
		driftR = M,
		
		glanceL = O,
		glanceR = R,
		lookL = U,
		lookR = X,
		
		vibrateoffset = 1,
		tireshineoffset = 2,
	},
	--srb2k
	legacy = {
		neutral = A,
		turnL = C,
		turnR = E,
		pain = Q,
		driftL = M,
		driftR = O,
		
		glanceL = A,
		glanceR = A,
		lookL = A,
		lookR = A,
		
		vibrateoffset = 1,
		tireshineoffset = 9,
		
		turnLts = 8,
		turnRts = 7,
		
	},
	--drrr like
	--this one isnt as easy since theyre all spr2s lol
	extended = {
		neutral = A,
		turnL = D,
		turnR = G,
		pain = J,
		driftL = K,
		driftR = M,
		
		glanceL = O,
		glanceR = R,
		lookL = U,
		lookR = X,
		
		vibrateoffset = 1,
		tireshineoffset = 2,	
	},
})
local frames = TakisKart_Framesets

if not TakisKart_KarterData
	rawset(_G,"TakisKart_KarterData",{})
end

local WORKFLAGS = {
	"TKART_SRB2KFRAMES",
	"TKART_EXTENDEDFRAMES",
	"TKART_BIKEMODE",
	"TKART_INSIDEDRIFT",
	"TKART_NOLOOKBACKFRAMES",
}
for k, flag in ipairs(WORKFLAGS)
	rawset(_G,flag, (k - 1)<<1)
	print("Enummed flag "..flag)
end

local function registerracer(name,options)
	TakisKart_KarterData[name] = {
		speed = options.speed or 5,
		weight = options.weight or 5,
		
		height = options.height,
		radius = options.radius,
		shadowscale = options.shadowscale or FU*6/4,
		
		flags = options.flags or 0,
	}
end
rawset(_G,"TakisKart_RegisterRacer",registerracer)

registerracer(TAKIS_SKIN,{
	speed = 9,
	weight = 4,
	flags = TKART_SRB2KFRAMES
})
registerracer("sonic",{
	speed = 8,
	weight = 2,
})

--combination of drrr and srb2k source
-- countersteer is how strong the controls are telling us we are turning
-- turndir is the direction the controls are telling us to turn, -1 if turning right and 1 if turning left
local function driftval(p,car, countersteer,data)
	local basedrift
	local driftangle
	local driftweight = car.stats.weight*14;

	-- If they aren't drifting or on the ground this doesn't apply
	if (car.drift == 0 or not car.grounded)
		return 0
	end
	
	/*
	if (player.kartstuff[k_driftend] != 0)
		return -266*car.drift; // Drift has ended and we are tweaking their angle back a bit
	end
	*/
	
	local style = 1 --1 for kart, 2 for drrr
	
	if style == 1
		--basedrift = 90*player.kartstuff[k_drift]; // 450
		--basedrift = 93*player.kartstuff[k_drift] - driftweight*3*player.kartstuff[k_drift]/10; // 447 - 303
		basedrift = 83*car.drift - (driftweight - 14)*car.drift/5; // 415 - 303
		driftangle = abs((252 - driftweight)*car.drift/5);
		return basedrift + FixedMul(driftangle, countersteer);
	elseif style == 2
		basedrift = (83 * car.drift) - (((driftweight - 14) * car.drift) / 5)
		local driftadjust = abs((252 - driftweight) * car.drift / 5)
		
		/*
		if car.tiregrease
			basedrift = $+(($/greasetics)*car.tiregrease)
		end
		*/
		
		return basedrift + FixedMul(driftadjust, countersteer)
	end
	
end
local function spawntiredust(p,me,car,spawnfire)
	local sign = 0
	if car.drift ~= 0
		sign = 1
		if car.drift < 0
			sign = -1
		end
		--local drift = car.drift*sign
	end
	
	local myangle = (car.inpain) and p.drawangle or car.angle
	
	local momang = myangle + ((ANGLE_45/5)*car.drift)
	
	local offx = P_ReturnThrustX(nil,momang + ANGLE_90*sign,-me.radius*3/4) 
	local offy = P_ReturnThrustY(nil,momang + ANGLE_90*sign,-me.radius*3/4) 
	
	local spawn1,spawn2
	local spawn1 = P_SpawnMobjFromMobj(me,0,0,0,MT_RAY)	
	local spawn2 = P_SpawnMobjFromMobj(me,0,0,0,MT_RAY)
	
	local particles = {}
	
	for i = -1,1,2
		
		
		local spawn = i == -1 and spawn1 or spawn2
		
		local newx = me.x + P_ReturnThrustX(nil,momang + ANGLE_135*i, 32*me.scale) + offx
		local newy = me.y + P_ReturnThrustY(nil,momang + ANGLE_135*i, 32*me.scale) + offy
		
		if me.standingslope
			spawn.z = P_GetZAt(me.standingslope,spawn.x,spawn.y)
		end
		
		spawn.scale = me.scale
		spawn.flags2 = $|MF2_DONTDRAW
		P_SetOrigin(spawn,
			newx,
			newy,
			GetActorZ(me,spawn,1)
		)
		if me.standingslope
			P_SetOrigin(spawn,
				spawn.x,spawn.y,
				P_GetZAt(me.standingslope,spawn.x,spawn.y)
			)
		end
		
		if not spawnfire
			for j = 0,1
				local dust = P_SpawnMobjFromMobj(spawn,0,0,0,MT_SPINDUST)
				dust.scale = FixedMul(me.scale,FU*8/10 + P_RandomFixed())
				P_SetObjectMomZ(dust,P_RandomRange(0,3)*FU)
				dust.momx,dust.momy = me.momx,me.momy
				
				local angle = momang + P_RandomRange(-15,15)*ANG1
				dust.angle = angle
				P_Thrust(dust,angle,P_RandomRange(0,-15)*me.scale)
				
				dust.colorized = true
				dust.color = SKINCOLOR_CLOUDY
				
				table.insert(particles,dust)
			end
		else
			local flame = P_SpawnMobjFromMobj(spawn,0,0,0,MT_SPINFIRE)
			flame.scale = me.scale/4+ FixedMul(me.scale,FU*8/10 + P_RandomFixed())
			flame.target = me
			flame.fuse = TR/2
			flame.flags = $|MF_NOCLIPTHING &~(MF_PAIN)
			
			/*
			if not (gametyperules & GTR_FRIENDLY)
			and (false == true)
				flame.state = S_TEAM_SPINFIRE1
				flame.color = me.color
			end
			*/
			
			table.insert(particles,flame)
		end
		
	end
	
	if spawn1 and spawn1.valid
		P_RemoveMobj(spawn1)
	end
	if spawn2 and spawn2.valid
		P_RemoveMobj(spawn2)
	end
	
	return particles
end
local function getkartstats(car,type,stat)
	--K_GetKartSpeed
	if type == 1
		local xspeed = 3*FU/64
		local g_cc = TakisKart_GetGearMul() + xspeed
		local k_speed = 150
		local finalspeed
		
		if car.inringslinger
			stat = 1
		end
		
		k_speed = $+stat*3
		
		finalspeed = FixedMul(k_speed<<14, g_cc)
		finalspeed = FixedMul($, car.boostpower + car.speedboost)
		
		return finalspeed
	--K_GetKartAccel
	else
		local k_accel = 32
		if car.inringslinger then stat = 1 end
		
		k_accel = $ + 4*(9 - stat)
		k_accel = FixedMul($, FU + car.accelboost)
		return k_accel
	end
end
local function kartnewspeed(p,me,car,data)
	local accelmax = 4000
	local p_speed = getkartstats(car,1,car.stats.speed)
	local p_accel = getkartstats(car,2,car.stats.weight)*5/4
	
	local newspeed,oldspeed
	
	oldspeed = min(car.accspeed,p_speed) --FixedMul(GetCarSpeed(car),car.scale)
	newspeed = FixedDiv(
		FixedDiv(
			FixedMul(oldspeed,accelmax - p_accel) + 
			FixedMul(p_speed,p_accel),
		accelmax),car.friction
	)
	
	return (newspeed - oldspeed)
end
local function kart3dmovement(p,me,car,data,gas,brake)
	local finalspeed = abs(kartnewspeed(p,me,car,data))
	--finalspeed = $ + FixedDiv(car.maxspeed,car.basemaxspeed) - FU
	
	/*
	if car.inpain
	or car.stasis
		return 0
	end
	*/
	
	local movemul = FU
	local forwardmove = (brake < 0) and brake or gas
	if abs(forwardmove) > CMD_DEADZONE
		forwardmove = $ + (forwardmove >= 0 and abs(p.cmd.sidemove/2) or -abs(p.cmd.sidemove/2))
	end
	
	forwardmove = clamp(-50,$,50)
	if car.forcegas
		forwardmove = 50
		car.forcegas = $-1
	end
	movemul = abs(forwardmove*FU)/50
	
	if forwardmove >= 0
		finalspeed = FixedMul($,movemul)
	else
		finalspeed = FixedMul(-$*3/4,movemul)
	end
	
	finalspeed = FixedMul($,car.scale)
	return finalspeed
end
local function dokartacceleration(p,me,car,data,gas,brake)
	
	local takis = p.takistable
	
	local movepush = 0
	local moveangle = car.angle
	
	--accelerate midair too
	do
		movepush = kart3dmovement(p,me,car,data,gas,brake)
		if not P_IsObjectOnGround(car)
			movepush = $/8
			if false --GetCarSpeed(car) > car.maxspeed
				movepush = 0
			end
		end
	end
	
	car.braking = false
	/*
	if reversing
		if TakisAngleSpeed(car)/car.scale > 5
			if car.grounded
				brakegfx(p,car)
				if not S_SoundPlaying(car,sfx_takskd)
					S_StartSound(car,sfx_takskd)
				end
			end
			if car.drift == 0
				car.accel = $*185/200
				car.momx,car.momy = $1*185/200,$2*185/200
			end
			movepush = 0
			car.braking = true
		else
			S_StopSoundByID(car,sfx_takskd)
		end
	else
		S_StopSoundByID(car,sfx_takskd)
	end
	*/
	
	if car.grounded
		/*
		if car.drift ~= 0
			local outsideangle = (AngleFixed(ANGLE_45)/9)*car.drift
			
			--you still slip even with inside drift!
			if me.movefactor ~= FU
				local movefactor = FU - car.fakemovefactor
				local weightmul = FixedDiv(car.stats[2]*FU,9*FU)
				
				movefactor = FixedMul($,FU - weightmul)
				
				outsideangle = FixedMul($,FU + (movefactor*14/10))
			elseif car.insidedrift
				outsideangle = 0
			end
			
			moveangle = $ - FixedAngle(outsideangle)
		end
		*/
		
		if car.offroad > 0
			if car.accspeed/FU ~= 0
				if not (leveltime % 6)
					S_StartSound(car,sfx_cdfm70)
				end
				if not (leveltime % 3)
					spawntiredust(p,me,car)
				end
			end
			movepush = FixedDiv($,(car.offroad/4)+FU)
		end
		
		/*
		if takis.inWater
			local steer = p.cmd.sidemove
			do 
				if car.drift == 0
					steer = $*9/5
				end
				
				local minspeed = 11*car.scale
				local baseline = INT32_MAX
				baseline = getkartstats(car,1,car.stats[1])*2/3
				
				local strafe = max(0,FixedDiv(max(FixedMul(GetCarSpeed(car),car.scale),minspeed) - minspeed, baseline - minspeed))
				steer = FixedMul($,8*strafe)
			end
			local adjust = 0
			
			if steer
				local maxadjust = ANG10/4
				
				adjust = steer/4
				
				adjust = clamp(-maxadjust,$,maxadjust)
				moveangle = $ + FixedAngle(adjust*FU/5)
				
			end
			
		end
		*/
		
		if me.movefactor ~= FU
			movepush = FixedMul($,me.movefactor)
		end
		--movepush = FixedMul($,FixedMul(me.friction,me.movefactor))
		
	end
	car.accel = ease.outquad(FU/4,$,FixedDiv(abs(movepush),car.scale)*7/5)
	if car.accel/FU < 0
		car.accel = 0
	end
	
	/*
	if car.standingsec.friction > car.friction
		car.friction = car.standingsec.friction
	else
		if not extrastuff
			car.friction = ORIG_FRICTION + (FU/130)
		end
	end
	*/
	
	car.movefactor = me.movefactor
	if movepush
		P_Thrust(car,moveangle,movepush)
	end
	
	if not car.grounded
		local speedcap = 50*MAPSCALE
		local speed = FixedMul(car.accspeed,car.scale)
		
		if speed > speedcap
			local div = 32*FU
			
			local newspeed = speed - FixedDiv(speed - speedcap,div)
			car.momx = FixedMul(FixedDiv(car.momx,speed), newspeed)
			car.momy = FixedMul(FixedDiv(car.momy,speed), newspeed)
		end
	end
	
end

local function driftstuff(p,car,data)
	local cmd = p.cmd
	local me = p.mo
	local takis = p.takistable
	local grounded = car.grounded --P_IsObjectOnGround(car)
	if car.pogospring
		grounded = true
	end
	
	/*
	if car.sliptide
	and (car.drift == 0)
	and CanISliptide(car)
		local turndir = -(car.sidemove >= 0 and 1 or -1)
		if (cmd.sidemove ~= 0)
		and turndir == car.sliptide
			takis.tiltdo = false
			
			if abs(car.sliptidetilt) <= ANGLE_22h
				car.sliptidetilt = (abs($) + ANGLE_11hh / 4) * car.sliptide
			end
			
			if abs(car.sliptidetilt) <= ANGLE_112h
				car.sliptidetilt = (abs($) + ANGLE_11hh) * car.sliptide
			end
			car.sliptidetime = TR/4
		else
			car.sliptidetime = $-1
			car.sliptidetilt = $*7/8
			
			if car.sliptidetime == 0
			or true
				car.sliptide = 0
			end
		end
		
		return
	else
		car.sliptide = 0
		car.sliptidetilt = $ - ($/4)
		if (abs(car.sliptidetilt) <= ANGLE_11hh / 4)
			car.sliptidetilt = 0
		end
	end
	*/
	
	if cmd.buttons & BT_SPIN
		if abs(car.drift) < 5
			if car.drift < 0
				car.drift = $-1
			elseif car.drift > 0
				car.drift = $+1
			end
		end
		
		if car.drift ~= 0
		and grounded			
			if car.accspeed < FU
				car.driftedout = true
				car.drift = 0
				car.driftspark = 0
				return
			elseif car.accspeed <= 8*FU
				car.driftspark = $*9/10
			end
			
			--effects and whatnot
			
			local momang = car.angle + (ANGLE_45/5)*car.drift
			
			car.drifttime = $+1
			if not (car.offroad)
			and (car.accspeed >= 10*FU)
				car.driftspark = $+24
			end
			if data.flags & TKART_BIKEMODE
				car.driftspark = min($,TakisKart_DriftSparkValue(car.stats)*3)
			end
			
			local turndir = -(car.sidemove >= 0 and 1 or -1)
			if (abs(car.sidemove) < CMD_DEADZONE) then turndir = 0 end
			
			local driftdir = ((car.drift > 0) and 1 or -1)
	
			/*
			if not car.pogospring
				--gain back some lost speed, but not when youre
				--countersteering
				if car.maxspeed < car.basemaxspeed
				and (turndir == driftdir)
				and not car.driftboost
					if GetCarSpeed(car) >= car.maxspeed
						car.maxspeed = $+(FU/255)
					end
					
				end
			end
			
			--you dont just get "free speed", you need to actually
			--maintain it
			if GetCarSpeed(car) <= car.maxspeed - 2*FU
			and car.maxspeed >= car.basemaxspeed + 2*FU
				car.maxspeed = max(GetCarSpeed(car),car.basemaxspeed)
			elseif GetCarSpeed(car) <= car.basemaxspeed
				car.maxspeed = $ + (FU/15)
			end
			*/
			
			if TakisKart_DriftLevel(car.stats,car.driftspark) ~= car.lastdriftlevel
				S_StartSoundAtVolume(car,sfx_s3ka2,192)
				local level = TakisKart_DriftLevel(car.stats,car.driftspark)
				if level ~= 5
					if level == 4
						S_StartSound(car,sfx_cdfm40)
						S_StartSound(car,sfx_kc4d)
					elseif level == 3
						S_StartSound(car,sfx_cdfm40)
					end
				else
					S_StartSound(car,sfx_kc4d)
					S_StartSoundAtVolume(car,sfx_s3k9c,192)
				end
				
				for i = 10,P_RandomRange(15,20)
					local angle = momang+FixedAngle(P_RandomRange(-20,20)*FU+P_RandomFixed())
					local color = TakisKart_DriftColor(TakisKart_DriftLevel(car.stats,car.driftspark))
					local spark = TakisKart_SpawnSpark(car,angle,color)					
				end
				
				car.driftfxS = $+FU
			end
			
			car.driftfxS = ease.linear(FU/10,$,0)
		end
		
		--drift sliding
		if P_IsObjectOnGround(car)
			car.turning = $ - (car.drift*2*FU)
		end
	else
		--keep our drift if we let go midair
		
		--if we let go grounded, then mini turbo
		--if grounded
		if car.driftspark >= TakisKart_DriftSparkValue(car.stats)
		and not car.driftbrake
			
			local turbothrust = 0
			local turbotime = 0
			local oldturbo = car.driftboost
			
			car.driftboostcolor = 1
			if car.driftspark >= TakisKart_DriftSparkValue(car.stats)*4
				turbothrust = 25*car.scale
				turbotime = 125
				S_StartSound(car,sfx_kc5b)
				S_StartSound(car,sfx_s3kc4l)
				car.driftboostcolor = 5
				
			elseif car.driftspark >= TakisKart_DriftSparkValue(car.stats)*3
				turbothrust = 20*car.scale
				turbotime = 85
				S_StartSound(car,sfx_kc5b)
				car.driftboostcolor = 4
				
			elseif car.driftspark >= TakisKart_DriftSparkValue(car.stats)*2
				turbothrust = 15*car.scale
				turbotime = 50
				S_StartSound(car,sfx_kc5b)
				car.driftboostcolor = 3
				
			elseif car.driftspark >= TakisKart_DriftSparkValue(car.stats)
				turbothrust = 10*car.scale
				turbotime = 20
				car.driftboostcolor = 2
			end
			
			if (p.powers[pw_shield] & SH_PROTECTELECTRIC)
			and car.driftspark >= TakisKart_DriftSparkValue(car.stats)*2
				P_RemoveShield(p)
				P_Thrust(car,
					car.angle,
					turbothrust*3/2
				)
			end
			
			car.angle = $ - (driftval(p,car,car.turning/FU,data)+((ANGLE_45/9)*car.drift))*14/10
			
			P_Thrust(car,
				car.angle,
				turbothrust
			)
			if not grounded
				P_SetObjectMomZ(car,-car.accspeed/2-20*FU,true)
			end
			
			S_StartSound(car,sfx_s23c)
			car.driftboost = turbotime
			if car.driftboost > oldturbo
				car.driftboost = (38 + car.stats.weight + car.stats.speed) * $ / 40
			end
			
			--car.maxspeed = car.basemaxspeed*3/2
			--car.accel = max($,car.maxspeed)
		elseif car.driftspark > 0
			
			--check if we wanted to sliptide first
			/*
			if CanISliptide(car)
			and (p.cmd.sidemove ~= 0)
			and grounded
				car.sliptide = -(car.sidemove > 0 and 1 or -1)
			else*/if car.driftspark < TakisKart_DriftSparkValue(data.stats)
			and (false == true)
				car.accel = $*3/5
			end
			
		end
		
		if car.sliptide == 0
		and car.drift ~= 0
			car.driftrelease = (car.drift > 0) and 5 or -5
		end
		
		car.driftedout = false
		car.drifttime = 0
		car.drift = 0
		car.driftspark = 0
		car.driftbrake = 0
	end
	
	if (car.drift == 0)
		if (car.driftfxL and car.driftfxL.valid)
			P_RemoveMobj(car.driftfxL)
			car.driftfxL = nil
		end
		if (car.driftfxR and car.driftfxR.valid)
			P_RemoveMobj(car.driftfxR)
			car.driftfxR = nil
		end
	end
	
	if (car.drift ~= 0)
		local momang = car.angle + (ANGLE_45/5)*car.drift
		
		local drift = abs(car.drift)
		
		local DS_minscale = FU*7/10
		local DS_maxscale = FU*13/10
		
		local turndir = -(car.sidemove >= 0 and 1 or -1)
		if (abs(car.sidemove) < CMD_DEADZONE) then turndir = 0 end
		
		local driftdir = ((car.drift > 0) and 1 or -1)
		
		if not car.pogospring
			if not (car.driftfxL and car.driftfxL.valid)
				local spawner = P_SpawnMobjFromMobj(me,
					P_ReturnThrustX(nil,momang,-FixedDiv(me.radius,me.scale)),
					P_ReturnThrustY(nil,momang,-FixedDiv(me.radius,me.scale)),
					0,
					MT_TAKIS_DRIFTSPARK
				)
				P_SetOrigin(spawner,
					spawner.x+FixedMul(me.radius*5/2,cos(momang+ANGLE_90)),
					spawner.y+FixedMul(me.radius*5/2,sin(momang+ANGLE_90)),
					spawner.z
				)
				spawner.angle = R_PointToAngle2(
					spawner.x,spawner.y,
					me.x,me.y
				)
				--spawner.tracer = car
				car.driftfxL = spawner
			end
			
			if not (car.driftfxR and car.driftfxR.valid)
				local spawner2 = P_SpawnMobjFromMobj(me,
					P_ReturnThrustX(nil,momang,-FixedDiv(me.radius,me.scale)),
					P_ReturnThrustY(nil,momang,-FixedDiv(me.radius,me.scale)),
					0,
					MT_TAKIS_DRIFTSPARK
				)
				P_SetOrigin(spawner2,
					spawner2.x-FixedMul(me.radius*5/2,cos(momang+ANGLE_90)),
					spawner2.y-FixedMul(me.radius*5/2,sin(momang+ANGLE_90)),
					spawner2.z
				)
				spawner2.angle = R_PointToAngle2(
					spawner2.x,spawner2.y,
					me.x,me.y
				)
				--spawner2.tracer = car
				car.driftfxR = spawner2
			end
		end

		do
			local color = TakisKart_DriftColor(TakisKart_DriftLevel(car.stats,car.driftspark))
			local offx = P_ReturnThrustX(nil,momang + ANGLE_90*sign(car.drift),-me.radius) 
			local offy = P_ReturnThrustY(nil,momang + ANGLE_90*sign(car.drift),-me.radius) 
			local newangle = momang + ((ANGLE_45/5)*car.drift)
			local spawndust = false
			
			if (turndir ~= 0
			or car.accspeed <= 15*FU)
			and (leveltime % 6 == 0)
				spawndust = true
			end
			
			if car.grounded
			and (me.lastgrounded == false)
				spawndust = true
			end
			
			if not car.grounded then spawndust = false end
			
			if spawndust
				S_StartSound(car,sfx_kartsc)
				spawntiredust(p,me,car)
			end
			
			for i = -1,1,2
			
				local spawn = car.driftfxL
				if i == 1 then spawn = car.driftfxR end
				
				if not (spawn and spawn.valid) then continue end
				
				if i == sign(car.drift)
					spawn.dispoffset = me.dispoffset + 2
				else
					spawn.dispoffset = me.dispoffset - 2
				end
				
				local newx = me.x + P_ReturnThrustX(nil,momang + ANGLE_135*i, 42*me.scale) + offx
				local newy = me.y + P_ReturnThrustY(nil,momang + ANGLE_135*i, 42*me.scale) + offy
				
				spawn.color = color
				spawn.scale = me.scale
				spawn.tracer = car
				
				/*
				for j = 1,2
					local g = P_SpawnGhostMobj(spawn)
					P_SetOrigin(g,
						newx + P_ReturnThrustX(nil,momang + ANGLE_135*i, 32*me.scale) + (offx)*j,
						newy + P_ReturnThrustY(nil,momang + ANGLE_135*i, 32*me.scale) + (offy)*j,
						g.z
					)
					g.momx,g.momy = car.momx,car.momy
					g.destscale = 0
					g.tics = 3
				end
				*/
				
				if car.driftbrake
					local angle = momang+FixedAngle(P_RandomRange(-20,20)*FU+P_RandomFixed())
					TakisKart_SpawnSpark(spawn,angle,SKINCOLOR_ORANGE,true)
				end
				
				P_MoveOrigin(spawn,
					newx,
					newy,
					GetActorZ(me,spawn,1)
				)
				if me.standingslope
					spawn.z = P_GetZAt(me.standingslope,spawn.x,spawn.y)
				end
				
				spawn.angle = newangle
				
				local s1 = FU
				if turndir ~= 0
					if turndir == driftdir
						if sign(car.drift) == i
							s1 = DS_maxscale
						else
							s1 = DS_minscale
						end
					else
						if sign(car.drift) == -i
							s1 = DS_maxscale
						else
							s1 = DS_minscale
						end
						
					end
				end
				local stagecharge = TakisKart_DriftSparkValue(data.stats)
				
				--s1 = FixedMul($, FU/2 + FixedDiv(car.driftspark*FU,stagecharge*4*FU))
				s1 = $1+car.driftfxS
				spawn.spritexscale,spawn.spriteyscale = s1,s1
			
				local chance = 0
				if car.driftspark > stagecharge
					chance = FixedDiv(car.driftspark - stagecharge,stagecharge*3)
					if s1 == DS_minscale
						chance = $/3
					end
					if car.driftspark ~= stagecharge*4
						chance = $/3
					end
				end
				
				if P_RandomChance(chance)
					local spark = P_SpawnMobjFromMobj(me,
						newx - me.x,newy - me.y,
						0,
						MT_SOAP_SUPERTAUNT_FLYINGBOLT
					)
					spark.tracer = me
					spark.state = P_RandomRange(S_SOAP_SUPERTAUNT_FLYINGBOLT1,S_SOAP_SUPERTAUNT_FLYINGBOLT5)			
					spark.blendmode = AST_ADD
					spark.color = color
					spark.angle = R_PointToAngle2(
						spark.x,spark.y,
						me.x,me.y
					)
					P_SetObjectMomZ(spark,P_RandomRange(7,12)*FU)
					P_Thrust(spark,spark.angle,P_RandomRange(-15,-20)*spark.scale)
					spark.momx,spark.momy = $+me.momx,$+me.momy
					spark.allowothers = true
					spark.destscale = 0
					spark.scalespeed = P_RandomRange(FU/12,FU/2)
				end
				
			end
		end
	end
	
	if car.drift ~= 0
	and not S_SoundPlaying(car,sfx_kartdr)
	and grounded
		S_StartSound(car,sfx_kartdr)
	elseif (car.drift == 0 or not grounded)
		S_StopSoundByID(car,sfx_kartdr)
	end
	car.lastdriftlevel = TakisKart_DriftLevel(car.stats,car.driftspark)
end

local function carinit(car,data)
	car.init = true
	car.stats = {
		weight = data.weight,
		speed = data.speed,
	}
	car.drawangle = car.angle
	car.accspeed = 0
	car.grounded = false
	
	/*
		drifting
	*/
	car.drift = 0
	car.driftspark = 0
	car.lastdriftlevel = 0
	car.driftedout = false
	car.drifttime = 0
	car.driftfxL = nil
	car.driftfxR = nil
	car.driftfxS = 0
	car.driftboost = 0
	car.driftboostcolor = 0
	
	/*
		inputs
	*/
	car.sidemove = 0
	car.forcegas = 0	--tic counter for forcing acceleration
	car.gas = 0
	car.brakes = 0
	car.braking = false
	car.accel = 0		--hud
	car.turning = 0
	car.targetturn = 0
	
	car.accelboost = 0
	--TODO: K_GetKartBoostPower
	car.boostpower = FU
	car.speedboost = 0
	car.offroad = 0
	
	--carinit end
end

--kartthinker
--kart thinker
local function KartThinker(car)
	local me = car.target
	
	if not (me and me.valid)
	or not me.health
		P_RemoveMobj(car)
		return
	end
	
	
	local p = me.player
	local takis = p.takistable
	local data = TakisKart_KarterData[me.skin]
	local cmd = p.cmd
	
	if not car.init
		carinit(car,data)
	end
	
	me.tracer = car
	me.kartmobj = car
	if data.height ~= nil
		me.height = FixedMul(data.height,me.scale)
	end
	if data.radius ~= nil
		me.radius = FixedMul(data.radius,me.scale)
	end
	car.height,car.radius = me.height,me.radius
	me.momx,me.momy,me.momz = car.momx,car.momy,car.momz
	car.friction = me.friction
	car.movefactor = me.movefactor
	
	if data.shadowscale ~= nil
		if not me.oldshadowscale then me.oldshadowscale = me.shadowscale end
		me.shadowscale = FixedMul(data.shadowscale,me.scale)
	end
	
	p.inkart = $+1
	p.charflags = $|SF_NOSKID|SF_RUNONWATER
	p.pflags = $|PF_JUMPSTASIS
	p.powers[pw_underwater] = 0
	p.dashmode = 0
	p.charability,p.charability2 = CA_NONE,CA2_NONE
	car.scale = me.scale
	car.data = data
	if (me.state ~= S_PLAY_TAKIS_KART)
		me.state = S_PLAY_TAKIS_KART
	end
	
	car.sidemove = cmd.sidemove
	if car.sidemove == 0 then car.sidemove = takis.kart.sidemove end
	car.gas = cmd.forwardmove
	car.brakes = min(cmd.forwardmove,0)
	car.grounded = P_IsObjectOnGround(car)
	
	--turning
	do
		local canturn = false
		if (car.accspeed >= FU)
		or not car.grounded
			canturn = true
		end
		
		local baseturn = 47*FU
		local driftturn = 53*FU
		local cdriftturn = -5*FU
		local turndir = -(car.sidemove > 0 and 1 or -1)
		
		--start a drift
		if (cmd.buttons & BT_SPIN)
		and not (car.driftedout)
		and (car.accspeed >= 10*FU)
		and car.drift == 0
		--and grounded
		and abs(car.sidemove) >= CMD_DEADZONE
		and car.gas >= CMD_DEADZONE
		and not car.brakes
		and not car.ebrake
		and not (TAKIS_TUTORIALSTAGE and TAKIS_TUTORIALSTAGE <= 2)
			car.drift = $ + turndir
			car.driftangle = car.angle
			if (data.flags & TKART_EXTENDEDFRAMES)
				--car.drawangle = $ - ANGLE_45
			end
		end
		
		local driftdir = ((car.drift > 0) and 1 or -1)
		local driftease = FU
		
		if canturn
			local sidemove = 0
			if abs(car.sidemove) >= CMD_DEADZONE
				sidemove = FixedDiv(abs(car.sidemove),32)
			end
			sidemove = min($,FU)
			
			--drifting controls
			if car.drift ~= 0
			and car.grounded
				local driftadd = 0
				
				--if we're drifting, then countersteer a bit
				if turndir ~= driftdir
				
					local dest = -FixedMul(cdriftturn,sidemove)*driftdir
					car.targetturn = ease.inexpo(driftease,$,dest)
					
					if not (car.offroad)
						driftadd = $ - FixedMul(7,sidemove)
					end
				else
					/*
					if turndir == driftdir	
					and car.maxspeed > car.basemaxspeed/2
					and not car.ctrcar
						--local sidemove = min(sidemove,FU)
						car.maxspeed = $*199/201 --,FixedMul(FixedDiv(FU*198,FU*201)
					end
					*/
					
					local dest = -FixedMul(driftturn,sidemove)*turndir
					car.targetturn = ease.inexpo(driftease,$,dest)
					
					if not (car.offroad)
						driftadd = $ + FixedMul(5,sidemove)
					end
				end
				if (car.accspeed >= 10*FU)
					car.driftspark = $+driftadd
				end
				if data.flags & TKART_BIKEMODE
					car.driftspark = min($,TakisKart_DriftSparkValue(car.stats)*3)
				end
			
			else
				car.targetturn = FixedMul(baseturn,sidemove) * sign(car.sidemove)
			end
		end
		driftstuff(p,car,data)
	end
	car.angle = $ - FixedAngle(car.turning/16)
	car.drawangle = car.angle
	
	car.turning = ease.outcubic(FU*4/5, $, car.targetturn)
	car.targetturn = $/2
	
	--acceleration
	do
		dokartacceleration(p,me,car,data,car.gas,car.brakes)
		car.accspeed = FixedDiv(abs(FixedHypot(car.momx - p.cmomx,car.momy - p.cmomy)), car.scale)
	end
	
	if R_PointToDist2(
		car.x - car.momx,
		car.y - car.momy,
		me.x - me.momx,
		me.y - me.momy) > car.radius*INT8_MAX
	or (me.reactiontime)
	or (me.justwarped == 0 and me.lastdoorcords.x ~= nil)
		P_MoveOrigin(car, me.x, me.y, GetActorZ(me,car,1))
		
		if (me.reactiontime)
		or (me.justwarped == 0 and me.lastdoorcords.x ~= nil)
			car.momx,car.momy,car.momz = 0,0,0
			car.angle = me.angle
			car.drawangle = car.angle
		end
	else
		P_MoveOrigin(me,
			car.x, -- + car.momx,
			car.y, -- + car.momy,
			GetActorZ(car,me,1)
		)
	end
	
	me.angle = car.angle
	p.drawangle = car.drawangle
end
addHook("MobjThinker",KartThinker,MT_TAKIS_KART_HELPER)

addHook("MobjCollide",function(car,mo)
	if (mo.flags & MF_MISSILE)
		return false
	end
end,MT_TAKIS_KART_HELPER)

addHook("MobjMoveCollide",function(car,mo)
	if (mo.type == MT_PLAYER)-- and mo == car.target)
	or (mo.flags & MF_SPRING)
	--rs lo,loloskdoisjro3iwhjriekujfhlkdxzucfhlais8durhb7asdv807
	or (mo.flags & MF_MISSILE)
		return false
	elseif (mo.type == MT_DUSTDEVIL)
	and L_ZCollide(car,mo)
		L_ZLaunch(car,20*FU)
	elseif (car.bumpinginside or mo.bumpinginside)
		return false
	elseif mo.iskart
		if car.momz*P_MobjFlip(car) < 0
		and car.z + car.momz*2 <= mo.z+mo.height
		and car.z + car.momz*2 >= mo.z+car.momz
			car.momz = -$*2
			local bam = SpawnBam(car)
			bam.scale = $/2
			bam.renderflags = $|RF_FLOORSPRITE
			
			S_StartSound(car,sfx_s3k49)
		end
	/*
	elseif (mo.type == MT_BIGGRABCHAIN)
	or (mo.type == MT_SMALLGRABCHAIN)
	and L_ZCollide(car,mo)
	and (leveltime == 0)
		L_ZLaunch(car,40*FU)
	*/
	end
end,MT_TAKIS_KART_HELPER)

TAKIS_FILESLOADED = $+1