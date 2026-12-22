-- Jupiter 2011 score. Classroom, then the hallway tune; the chase is the same tune in minor, locked to the same bar,
-- so it can take over on a beat and hand back on a bar line. To swap a track, change its id here.
local IDS={Classroom=89476523644830,Hallway=130167677655580,Chase=71252225287004,Outside=131939277003574,College=126670970981590,Training=115736030485592,Finish=128683144017123,Space=105179921829267,Countdown=136628265374178,Storm=97668584963324,Fight=126407031414366,Last=89222688016030,Boss=72341445317701}
local LEVEL=.26 -- overall music volume
if not game:IsLoaded() then game.Loaded:Wait() end
local SS,Tween,Run=game:GetService("SoundService"),game:GetService("TweenService"),game:GetService("RunService")
local player=game:GetService("Players").LocalPlayer
local group=Instance.new("SoundGroup") group.Name="Music" group.Volume=LEVEL group.Parent=SS
local hush=1 -- drops while the bell rings
local function level(t) Tween:Create(group,TweenInfo.new(t),{Volume=player:GetAttribute("MusicOff") and 0 or LEVEL*hush*((player:GetAttribute("MusicVol") or .6)/.6)^1.6}):Play() end
player:GetAttributeChangedSignal("MusicOff"):Connect(function() level(.4) end) player:GetAttributeChangedSignal("MusicVol"):Connect(function() level(.1) end)
local tracks={}
for n,id in IDS do local s=Instance.new("Sound") s.Name="Music "..n s.SoundId="rbxassetid://"..id s.Looped=n~="Finish" s.Volume=0 s.SoundGroup=group s.Parent=SS tracks[n]=s end
local all={} for _,s in tracks do all[#all+1]=s end
task.spawn(function() pcall(function() game:GetService("ContentProvider"):PreloadAsync(all) end) end)
local SPB=60/132
local function fade(s,v,t) Tween:Create(s,TweenInfo.new(t,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{Volume=v}):Play() end
-- every stage has its own tune and keeps it from the first step to the last. only the bullies can interrupt
local function zone()
	if player:GetAttribute("InMenu")~=false and game:GetService("ReplicatedFirst"):FindFirstChild("Title") then return "Outside" end
	if player:GetAttribute("Chased") then return "Chase" end
	local i=player:GetAttribute("Stage") or 0 local cue=player:GetAttribute("Cue") if i>=24 and cue and IDS[cue] then return cue end if i>=36 then return "Space" elseif i>=31 or i==30 then return "Storm" elseif i>=26 then return "Space" elseif i>=24 then return "Training" elseif i>=16 then return "Training" elseif i>=11 then return "College" end
	return i==0 and "Classroom" or "Hallway"
end
local now,busy=nil,false
local IN={Classroom=1.2,Hallway=.5,Chase=.12,Outside=2,College=1.6,Training=1.2,Space=2.4,Countdown=.5,Storm=2,Fight=.4,Last=.3,Boss=.3}
local OUT={Classroom=1,Hallway=.9,Chase=.9,Outside=1,College=1,Training=1,Space=1.6,Countdown=1.2,Storm=1.4,Fight=1.4,Last=1.6,Boss=1.6}
local PAIR={Hallway="Chase",Chase="Hallway"} -- these two always run together; only their volumes change, so they can't slip apart
local function go(to)
	local from=now busy=true
	if PAIR[to] then
		local a,b=tracks[to],tracks[PAIR[to]]
		if not (a.IsPlaying and b.IsPlaying) then a:Stop() b:Stop() a:Play() b:Play() end
		if from and PAIR[from] then -- in on the next beat, out on the next bar
			local step=to=="Chase" and SPB or SPB*4 local last=b.TimePosition%step local t0=os.clock()
			while os.clock()-t0<step+.1 do Run.Heartbeat:Wait() local x=b.TimePosition%step if x<last then break end last=x end
		end
	elseif not tracks[to].IsPlaying then tracks[to].TimePosition=0 tracks[to]:Play() end
	now=to fade(tracks[to],1,IN[to])
	for n,s in tracks do if n~=to and n~="Finish" and s.IsPlaying then
		local t=to=="Chase" and n=="Hallway" and .12 or OUT[n] fade(s,0,t)
		if PAIR[to]~=n then task.delay(t+.05,function() if now~=n and PAIR[now]~=n then s:Stop() end end) end
	end end
	busy=false
end
-- safety net: if the silent one of the pair ever slips, nudge it back under the one you can hear
task.spawn(function() while true do local sum,c=0,0 for _=1,30 do task.wait(1/30) local h,b=tracks.Hallway,tracks.Chase if h.IsPlaying and b.IsPlaying and h.TimeLength>0 then local L=h.TimeLength sum+=(h.TimePosition-b.TimePosition+L/2)%L-L/2 c+=1 end end
	if c==30 and not busy and PAIR[now] then local d=sum/c player:SetAttribute("MusicSlip",d*1000) local quiet=tracks[PAIR[now]] if math.abs(d)>.03 and quiet.Volume<.01 then quiet.TimePosition=tracks[now].TimePosition end end end end)
-- one clean ending the first time you reach the bus, then the outdoor tune drifts back
local ended={}
local function finish()
	busy=true for n,s in tracks do if n~="Finish" and s.IsPlaying then fade(s,0,.25) end end
	local f=tracks.Finish f.Volume=1 f.TimePosition=0 f:Play() task.wait(8.6) for n,s in tracks do if n~="Finish" then s:Stop() end end now=nil busy=false
end
player:GetAttributeChangedSignal("Stage"):Connect(function() local i=player:GetAttribute("Stage") if i==0 or i==11 then table.clear(ended) end if (i==10 or i==23) and not ended[i] then ended[i]=true task.spawn(finish) end end)
-- step back while the school bell rings
task.spawn(function() local b=SS:WaitForChild("SchoolBell",30) if not b then return end local low=false while true do task.wait(.1) local on=b.IsPlaying and b.Volume>.05 if on~=low then low=on hush=on and .35 or 1 level(on and .2 or 1.2) end end end)
local want,since=nil,0
while true do
	task.wait(.05) local z=zone()
	if z~=want then want,since=z,os.clock() end
	-- the chase cuts in at once and rides through being caught; everything else holds a moment so doorways don't flicker
	local hold=(want=="Chase" or now==nil) and 0 or (now=="Chase" and want=="Hallway") and 2.5 or .25
	if want and want~=now and not busy and os.clock()-since>=hold then go(want) end
end
