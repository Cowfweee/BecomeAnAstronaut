-- Checkpoint progress, respawns and looping animations for staff and students.
local Players=game:GetService("Players")
local Tags=game:GetService("CollectionService")
local school=workspace:WaitForChild("School")
-- Static observatory fittings shared by everyone. The optics and shutter move per player.
do
    local room=school:FindFirstChild("Observatory")
    if room then
        local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
        local origin=room["Telescope pier"].Position-V(0,2.3,0)
        local floor=C(origin)
        local function part(name,sz,cf,col,mat,clear)
            local p=Instance.new("Part")
            p.Name=name p.Anchored=true p.Size=sz p.CFrame=cf p.CanTouch=false
            p.Material=mat or Enum.Material.Metal p.Color=Color3.fromHex(col or "E3B62E")
            p.Transparency=clear and 1 or 0 p.CastShadow=not clear
            p.Parent=room
            return p
        end
        -- The moving slit is open to light. Overlapping stops on the fixed drum
        -- prevent a jump from the balcony or tube from taking a player outside.
        for i=0,23 do
            local frame=floor*A(0,i*math.pi/12,0)
            part("Upper drum stop",V(9.26,51,.75),frame*C(0,36.4,34.06),nil,nil,true)
        end
        -- Close the gap behind the platform and fit continuous guards between the bars.
        part("Balcony infill",V(13,.8,1.25),floor*C(0,16.6,-32.12),"8E979C",Enum.Material.DiamondPlate)
        part("Balcony infill",V(8.6,.8,.92),floor*C(0,16.6,-33.17),"8E979C",Enum.Material.DiamondPlate)
        for _,side in {-1,1} do
            for _,z in {-28,-31.43} do
                part("Balcony post",V(.18,3.1,.18),floor*C(side*11,18.55,z))
            end
            part("Side rail guard",V(.32,3.15,7.36),floor*C(side*11,18.575,-27.98),nil,nil,true)
            part("Front rail guard",V(6.56,3.15,.32),floor*C(side*7.8,18.575,-24.4),nil,nil,true)
        end
        local chart=room["Finder chart"].CFrame
        local stand=chart*A(.1,0,0)*C(0,-4.7,0)
        part("Chart backing",V(5.86,4.22,.18),chart*C(0,0,-.15),"805335",Enum.Material.Wood)
        part("Chart ledge",V(6,.18,.84),stand*C(0,2.53,-.04),"8A6238",Enum.Material.Wood)
        part("Easel crossbar",V(5,.31,.24),stand*C(0,1.18,-.36),"6E4A30",Enum.Material.Wood)
        part("Easel clearance",V(5.48,5.7,1.05),stand*C(0,2.85,-.28),nil,nil,true)
        for _,side in {-1,1} do
            part("Easel foot",V(.44,.19,1.95),stand*C(side*2.44,.1,-.33),"6E4A30",Enum.Material.Wood)
        end
    end
end


local pads={}
for _,t in Tags:GetTagged("Checkpoint") do pads[t:GetAttribute("Stage")]=t end
-- Stand in the aisle with room for the initial third-person view.
pads[24].CFrame=pads[24].CFrame*CFrame.new(0,0,-3.8)
local LAST=#pads
local RS=game:GetService("ReplicatedStorage") local Suit=RS:FindFirstChild("Suit") and require(RS.Suit)
---------------------------------------------------------------- stages
-- The briefing room and the same crew on duty aboard Halley.
do
 for _,person in school.People:GetChildren() do
  local name=person.Name:match("^(%w+) in the briefing$") or person.Name:match("^(%w+) on the wheel$")
  if name and Suit then Suit.crewDress(person,name:upper()) end
 end
 for _,obj in school.Briefing:GetChildren() do
  if obj.Name=="Model ship" or obj.Name=="Model ring" or obj.Name=="Model stand" then
   obj.CanCollide=true obj.CanQuery=true
  end
 end
end
local UNLOCK_ALL=true -- development only: turn off so each stage opens when the one before it is finished
local STAGE_START={[1]=0,[2]=11,[3]=16,[4]=24,[5]=31} -- the checkpoint each stage begins at
local remote=game:GetService("ReplicatedStorage"):FindFirstChild("PickStage") or Instance.new("RemoteEvent") remote.Name="PickStage" remote.Parent=game:GetService("ReplicatedStorage")
local picking={}
remote.OnServerEvent:Connect(function(player,i)
	if type(i)~="number" or not STAGE_START[i] or i>(player:GetAttribute("Unlocked") or 1) or picking[player] then return end
	picking[player]=true player:SetAttribute("Eva",nil) player:SetAttribute("SuitOn",nil) player:SetAttribute("FlightOn",nil) player:SetAttribute("Pack",nil) player:SetAttribute("Stage",STAGE_START[i]) pcall(function() player:LoadCharacter() end) task.wait(.5) picking[player]=nil
end)
Players.PlayerRemoving:Connect(function(p) picking[p]=nil end)
-- one place decides the outfit, so changing chapter always takes the last one off first
local CAMO="rbxassetid://100797937706645"
local function dress(player,char,stage) if not Suit then return end local want,fn if stage<11 then want,fn="kid",function() Suit.dress(char,"kid") end elseif stage<16 then want,fn="student",function() Suit.dress(char,"student") end elseif stage<20 and player:GetAttribute("SuitOn") and stage>=19 then want,fn="suit",function() Suit.strip(char) Suit.wear(char,{name="CASE"}) end elseif stage<20 and player:GetAttribute("FlightOn") then want,fn="flight",function() Suit.strip(char) Suit.flight(char,{name="CASE"}) end elseif stage<20 then want,fn="fatigues",function() Suit.dress(char,"fatigues",{camo=CAMO}) end elseif stage<24 then want,fn="suit",function() Suit.strip(char) Suit.wear(char,{name="CASE"}) end elseif stage==25 or stage==26 or stage>=30 and stage<36 or player:GetAttribute("Eva") then want,fn="suit",function() Suit.strip(char) Suit.wear(char,{name="CASE"}) end else want,fn="jump",function() Suit.dress(char,"jump") end end
	if char:GetAttribute("Wearing")~=want then char:SetAttribute("Wearing",want) local ok,e=pcall(fn) if not ok then warn("[outfit] "..tostring(e)) end end if stage==21 and player:GetAttribute("Pack") and not char:FindFirstChild("Jet pack") then pcall(Suit.pack,char) end end
-- School may end without spawning a fresh character. Apply the current chapter's
-- dimensions on the checkpoint change as well as after Roblox finishes dressing it.
local function applySize(player,char)
	if char~=player.Character then return end
	local hum=char:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	local stage=player:GetAttribute("Stage") or 0
	-- one body size for everyone, so every jump is the same jump
	if hum.RigType==Enum.HumanoidRigType.R15 then
		for _,n in {"BodyHeightScale","BodyWidthScale","BodyDepthScale","HeadScale"} do
			local v=hum:FindFirstChild(n) if v then v.Value=stage<11 and n~="HeadScale" and (n=="BodyHeightScale" and .96 or .9) or n=="BodyHeightScale" and 1.08 or 1 end
		end
		-- tall body types have longer legs than the hips allow for, which sinks their feet into every floor
		for _,n in {"BodyTypeScale","BodyProportionScale"} do local v=hum:FindFirstChild(n) if v then v.Value=0 end end
	end
	if hum.RigType==Enum.HumanoidRigType.R15 then
		task.defer(function()
			if char==player.Character and hum.Parent then char:SetAttribute("StandingHip",hum.HipHeight) end
		end)
	end
end
local function place(player,char)
	local stage=player:GetAttribute("Stage") or 0
	local hum=char:WaitForChild("Humanoid",10)
	local root=char:WaitForChild("HumanoidRootPart",10)
	if not hum or not root then return end
	applySize(player,char)
	local pad=pads[stage]
	if pad then
		task.wait()
		char:PivotTo(pad.CFrame*CFrame.new(0,-1,0))
	end
	char:SetAttribute("Placed",true)
	-- the avatar swaps its body parts while it loads, and anything fastened on before that falls off
	local t0=os.clock() while not player:HasAppearanceLoaded() and os.clock()-t0<8 and char.Parent do task.wait(.1) end task.wait(.15)
	if char.Parent and char==player.Character then applySize(player,char) dress(player,char,player:GetAttribute("Stage") or stage) end
end
local suitUp=RS:FindFirstChild("SuitUp") if suitUp then suitUp.OnServerEvent:Connect(function(player,kind) local c=player.Character if kind=="eva" or kind=="ship" then if c and (player:GetAttribute("Stage") or 0)>=24 then player:SetAttribute("Eva",kind=="eva" or nil) dress(player,c,player:GetAttribute("Stage")) end return end if kind=="pack" then local i=player:GetAttribute("Stage") or 0 if c and Suit and i>=20 and i<22 then pcall(Suit.pack,c) player:SetAttribute("Pack",true) end return end if kind=="flight" then local i=player:GetAttribute("Stage") or 0 if c and Suit and i>=16 and i<20 and not c:FindFirstChild("Spacesuit") then player:SetAttribute("FlightOn",true) dress(player,c,i) end return end if c and Suit and (player:GetAttribute("Stage") or 0)>=11 and not c:FindFirstChild("Spacesuit") then player:SetAttribute("SuitOn",true) if (player:GetAttribute("Stage") or 0)>=19 then dress(player,c,player:GetAttribute("Stage")) else c:SetAttribute("Wearing","suit") Suit.strip(c) pcall(Suit.wear,c,{name="CASE"}) end end end) end
Players.CharacterAutoLoads=true
Players.RespawnTime=1.2
local function join(player)
	player:SetAttribute("DevUnlock",UNLOCK_ALL) player:SetAttribute("Unlocked",UNLOCK_ALL and #STAGE_START or 1)
	player:GetAttributeChangedSignal("Stage"):Connect(function() do local c=player.Character local st=player:GetAttribute("Stage") or 0 if c and c:GetAttribute("Placed") then applySize(player,c) if st<24 then task.defer(dress,player,c,st) end end end if player:GetAttribute("Pack") and player:GetAttribute("Stage")~=21 then player:SetAttribute("Pack",nil) local c=player.Character if c and Suit then pcall(Suit.pack,c,{off=true}) end end for i,s in STAGE_START do if (player:GetAttribute("Stage") or 0)>=s and i>(player:GetAttribute("Unlocked") or 1) then player:SetAttribute("Unlocked",i) end end end)
	player:SetAttribute("Stage",0)
	player.CharacterAppearanceLoaded:Connect(function(c) applySize(player,c) end)
	player.CharacterAdded:Connect(function(c) place(player,c) end)
	if player.Character then place(player,player.Character) end
end
local adv=RS:FindFirstChild("Advance") if adv then adv.OnServerEvent:Connect(function(player,from,to) local now=player:GetAttribute("Stage") or 0 if type(from)=="number" and now==from and from>=23 and to==from+1 and to<=LAST then player:SetAttribute("Stage",to) player:SetAttribute("Eva",nil) local c=player.Character if c then if to==24 or to==25 or to==36 then task.spawn(place,player,c) else dress(player,c,to) end end end end) end
local triggers={} for i,t in pads do triggers[#triggers+1]={i,t} end
for _,t in Tags:GetTagged("CheckpointWide") do triggers[#triggers+1]={t:GetAttribute("Stage"),t} end
for _,q in triggers do local i,t=q[1],q[2]
	t.Touched:Connect(function(hit)
		local player=Players:GetPlayerFromCharacter(hit.Parent)
		if not player then return end
		local hum=hit.Parent:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health<=0 then return end
		-- in order, but in part two a pad you ran past never blocks the next one
		local now=player:GetAttribute("Stage") or 0 if now==i-1 or (now>=11 and i==now+2 and i~=16) then player:SetAttribute("Stage",i) end
	end)
end
-- doors that open with a yes instead of a step: signing on with the Jupiter Program
for _,g in Tags:GetTagged("Gate") do g.Triggered:Connect(function(player) local i=g:GetAttribute("Stage") local now=player:GetAttribute("Stage") or 0 if now>=11 and now<i then player:SetAttribute("Stage",i) end end) end
Players.PlayerAdded:Connect(join)
for _,p in Players:GetPlayers() do task.spawn(join,p) end
for _,m in Tags:GetTagged("Statue") do task.spawn(function() task.wait(.5) for _,q in {{"RightShoulder",CFrame.Angles(2.5,0,.25)},{"LeftShoulder",CFrame.Angles(-.1,0,-.35)},{"RightHip",CFrame.Angles(.35,0,0)},{"RightKnee",CFrame.Angles(-.5,0,0)},{"Neck",CFrame.Angles(.35,0,0)}} do for _,j in m:GetDescendants() do if j.Name==q[1] then if j:IsA("Motor6D") then j.C0*=q[2] elseif j:IsA("AnimationConstraint") then j.Transform=q[2] end end end end end) end
for _,m in Tags:GetTagged("Posed") do
	task.spawn(function()
		local hum=m:WaitForChild("Humanoid") local an=hum:FindFirstChildOfClass("Animator") or Instance.new("Animator",hum)
		local a=Instance.new("Animation") a.AnimationId=m:GetAttribute("Anim")
		local t=an:LoadAnimation(a) t.Looped=true t.Priority=Enum.AnimationPriority.Action
		t:Play(0,1,m:GetAttribute("Speed") or 1)
		task.wait(.1) if t.Length>0 then t.TimePosition=math.random()*t.Length end
	end)
end
