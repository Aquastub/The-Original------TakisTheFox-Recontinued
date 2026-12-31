/*	HEADER
	Ring Racers broly ki
	
*/

SafeFreeslot("MT_TAKIS_BROLYKI")
SafeFreeslot("S_TAKIS_BROLYKI")
states[S_TAKIS_BROLYKI] = {
    sprite = SPR_TMIS,
    frame = S|FF_FULLBRIGHT,
	action = function(mo)
		mo.dispoffset = -4
		mo.blendmode = AST_SUBTRACT
		if mo.target and mo.target.valid
			mo.color = mo.target.color
		end
	end,
	tics = TR,
}
mobjinfo[MT_TAKIS_BROLYKI] = {
	doomednum = -1,
	spawnstate = S_TAKIS_BROLYKI,
	dispoffset = -5,
	spawnhealth = 1000,
	height = 80*FRACUNIT,
	radius = 40*FRACUNIT,
	flags = MF_NOBLOCKMAP|MF_NOCLIP|MF_NOCLIPTHING|MF_NOCLIPHEIGHT|MF_NOGRAVITY|MF_RUNSPAWNFUNC,
	mass = 100,
}

--Ringracers
addHook("MobjThinker",function(ki)
	local notinthismode = false
	if TAKIS_NET.noeffects
		notinthismode = true
	end
	if not (gametyperules & GTR_FRIENDLY)
		notinthismode = true
	end
	if (MM and MM:isMM())
	or (gametype == GT_COOP)
		notinthismode = false
	end
	
	if notinthismode
		P_RemoveMobj(ki)
		return
	end
	
	if (ki.tracer and ki.tracer.valid)
		if (ki.tracer.player and ki.tracer.player.valid)
			if ki.tracer.player.takistable
			and ki.tracer.player.takistable.deathfunny
			and TakisIsScreenPlayer(ki.tracer.player)
			and CV_FindVar("showhud").value
			and gametype ~= GT_SAXAMM
				ki.flags2 = $|MF2_DONTDRAW
			else
				ki.flags2 = $ &~MF2_DONTDRAW
			end
		end
		
		ki.color = ki.tracer.color
		ki.blendmode = AST_SUBTRACT
		
		--?????
		local func = P_MoveOrigin
		if not ki.interp
			func = P_SetOrigin
			ki.interp = true
		end
		func(ki,
			ki.tracer.x,ki.tracer.y,
			ki.tracer.z - (ki.height/2)
		)
	
		ki.threshold = $ or TR
		ki.scalemul = $ or FU
		
		local tics = ki.threshold - ki.tics
		local scale = ki.tracer.scale*32
		local fadeout = ki.threshold*2/3
		local fadeout2 = ki.threshold - (ki.threshold*2/3)
		
		if tics > fadeout
			tics = $ - fadeout
			scale = ease.outsine((FU/fadeout2)*tics,ki.tracer.scale*32,0)
		elseif tics < 8
			scale = ease.outsine((FU/8)*tics,0,ki.tracer.scale*32)
		end
		
		scale = FixedMul($,ki.scalemul)
		P_SetScale(ki,scale)
		P_MoveOrigin(ki,
			ki.tracer.x,ki.tracer.y,
			ki.tracer.z - (ki.height/2)
		)
		
	else
		P_RemoveMobj(ki)
	end
	
end,MT_TAKIS_BROLYKI)

addHook("MobjDeath",function(ki,_,_)
	return true
end,MT_TAKIS_BROLYKI)

TAKIS_FILESLOADED = $+1