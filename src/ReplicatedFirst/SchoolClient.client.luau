-- Runs once per player: hazards, rolling carts, the bell and the hallway chase.
if not game:IsLoaded() then game.Loaded:Wait() end
local Players=game:GetService("Players")
local Tags=game:GetService("CollectionService")
local Run=game:GetService("RunService")
local Tween=game:GetService("TweenService")
local Storage=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local school=workspace:WaitForChild("School")
local cam=workspace.CurrentCamera
local GREEN,AMBER=Color3.fromRGB(96,214,128),Color3.fromRGB(242,179,61)
local function stage() return player:GetAttribute("Stage") or 0 end
local function parts() local c=player.Character local h=c and c:FindFirstChildOfClass("Humanoid") local r=c and c:FindFirstChild("HumanoidRootPart") if h and r and h.Health>0 then return c,h,r end end
---------------------------------------------------------------- pads
local function pad(i) return school:FindFirstChild("Checkpoint"..i) end
local function paint()
	for i=1,24 do local m=pad(i) local g=m and m:FindFirstChild("Glow")
		if g then local c=i<=stage() and GREEN or AMBER g.Color=c local l=g:FindFirstChildOfClass("PointLight") if l then l.Color=c end end
	end
end
---------------------------------------------------------------- reset with a quick fade
local gui=Instance.new("ScreenGui") gui.Name="Fade" gui.IgnoreGuiInset=true gui.ResetOnSpawn=false gui.DisplayOrder=50 gui.Parent=player:WaitForChild("PlayerGui")
local black=Instance.new("Frame") black.Size=UDim2.fromScale(1,1) black.BackgroundColor3=Color3.new() black.BackgroundTransparency=1 black.BorderSizePixel=0 black.Parent=gui
local function inMenu() return player:GetAttribute("InMenu")~=false and game:GetService("ReplicatedFirst"):FindFirstChild("Title")~=nil end -- nothing starts until the title screen is done
gui.Enabled=not inMenu() player:GetAttributeChangedSignal("InMenu"):Connect(function() gui.Enabled=not inMenu() end)
---------------------------------------------------------------- what the screen says: keycaps for controls, big plain type for news
local UI={SHEET="rbxassetid://116916272866016",PLATE="rbxassetid://78197959317914",skip=false,talk=0} -- talk: somebody is mid-sentence until then
do
	local INK=Color3.fromRGB(27,34,66)
	local function mk(class,props,parent) local o=Instance.new(class) for k,v in props do (o::any)[k]=v end o.Parent=parent return o end UI.mk=mk
	function UI.type(parent,text,size,props) local t=mk("TextLabel",{BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=size,TextColor3=Color3.new(1,1,1),Text=text,AutomaticSize=Enum.AutomaticSize.XY},parent) for k,v in props or {} do t[k]=v end mk("UIStroke",{Thickness=2,Color=Color3.new(0,0,0),Transparency=.55},t) return t end
	function UI.title(parent,text,size,col,props) local t=mk("TextLabel",{BackgroundTransparency=1,Font=Enum.Font.FredokaOne,TextSize=size,TextColor3=col or Color3.new(1,1,1),Text=text,AutomaticSize=Enum.AutomaticSize.XY},parent) for k,v in props or {} do t[k]=v end mk("UIStroke",{Thickness=math.max(3,size*.09),Color=INK,LineJoinMode=Enum.LineJoinMode.Round},t) return t end
	function UI.icon(parent,i,props) local o=mk("ImageLabel",{BackgroundTransparency=1,Image=UI.SHEET,ImageRectOffset=Vector2.new(i*104,708),ImageRectSize=Vector2.new(104,104)},parent) for k,v in props do o[k]=v end return o end
	function UI.key(parent,text,h) local k=mk("ImageLabel",{BackgroundTransparency=1,Image=UI.SHEET,ImageRectOffset=Vector2.new(436,712),ImageRectSize=Vector2.new(96,96),ScaleType=Enum.ScaleType.Slice,SliceCenter=Rect.new(30,26,66,60),SliceScale=h/96,Size=UDim2.fromOffset(math.max(h,h*.62+#text*h*.27),h)},parent) mk("TextLabel",{BackgroundTransparency=1,Size=UDim2.fromScale(1,.82),Font=Enum.Font.GothamBold,TextSize=math.floor(h*.42),TextColor3=Color3.fromRGB(40,42,48),Text=text},k) return k end
	local KEYS={W=1,A=1,S=1,D=1,C=1,E=1,F=1,R=1,Q=1,["RIGHT CLICK"]=1,SHIFT=1,SPACE=1,CLICK=1,["SHIFT + C"]=1,["A + D"]=1}
	-- a row of keys and what they do: {"SHIFT","Sprint","C","Slide"}
	function UI.keys(parent,list,h) local f=mk("Frame",{BackgroundTransparency=1,AutomaticSize=Enum.AutomaticSize.X,Size=UDim2.fromOffset(0,h)},parent) mk("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,h*.24),VerticalAlignment=Enum.VerticalAlignment.Center,SortOrder=Enum.SortOrder.LayoutOrder},f) local n=0 local function add(o) n+=1 o.LayoutOrder=n end
		for i,q in list do if KEYS[q] then if i>1 then add(mk("Frame",{BackgroundTransparency=1,Size=UDim2.fromOffset(h*.34,1)},f)) end for p in q:gmatch("[^%s%+]+") do add(UI.key(f,p,h)) end else add(UI.type(f,q,math.floor(h*.48))) end end return f end
	local function scale(o) mk("UIScale",{Scale=math.clamp(cam.ViewportSize.X/1150,.62,1.2)},o) end
	-- controls sit low and quiet; news comes in big near the top and leaves by itself
	function UI.show(list,secs)
		if KEYS[list[1]] then if not game:GetService("UserInputService").KeyboardEnabled then return end
			if UI.low then UI.low:Destroy() end local f=UI.keys(gui,list,40) UI.low=f f.AnchorPoint=Vector2.new(.5,1) f.Position=UDim2.new(.5,0,1,-26) scale(f) Tween:Create(f,TweenInfo.new(.3,Enum.EasingStyle.Quad),{Position=UDim2.new(.5,0,1,-44)}):Play() task.delay(secs,function() if f.Parent then Tween:Create(f,TweenInfo.new(.25),{Position=UDim2.new(.5,0,1,60)}):Play() task.wait(.3) f:Destroy() end end)
		else if UI.news then UI.news:Destroy() end local f=mk("Frame",{AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,.15,0),Size=UDim2.fromOffset(10,10),BackgroundTransparency=1},gui) UI.news=f scale(f) local a=UI.title(f,list[1],46,Color3.fromRGB(255,214,96),{AnchorPoint=Vector2.new(.5,0),Position=UDim2.fromOffset(5,0)}) local b=list[2] and UI.type(f,list[2],21,{AnchorPoint=Vector2.new(.5,0),Position=UDim2.fromOffset(5,56)})
			local pop=mk("UIScale",{Scale=.6},a) Tween:Create(pop,TweenInfo.new(.28,Enum.EasingStyle.Back),{Scale=1}):Play()
			task.delay(secs,function() if not f.Parent then return end for _,o in {a,b} do if o then Tween:Create(o,TweenInfo.new(.35),{TextTransparency=1}):Play() Tween:Create(o:FindFirstChildOfClass("UIStroke"),TweenInfo.new(.35),{Transparency=1}):Play() end end task.wait(.4) f:Destroy() end) end end
	---------------------------------------------------------------- sound and skip, next to Roblox's own buttons and dressed like them
	local SS=game:GetService("SoundService") local fx=mk("SoundGroup",{Name="Effects",Volume=1},SS)
	local function route(s) if s:IsA("Sound") and not s.SoundGroup then s.SoundGroup=fx end end
	for _,r in {workspace,SS,player:WaitForChild("PlayerGui")} do for _,s in r:GetDescendants() do route(s) end r.DescendantAdded:Connect(route) end
	local hud=mk("ScreenGui",{Name="Sound",ResetOnSpawn=false,DisplayOrder=60,ScreenInsets=Enum.ScreenInsets.TopbarSafeInsets},player.PlayerGui) local DARK=Color3.fromRGB(18,18,21)
	local function round(x,icon) local b=mk("ImageButton",{BackgroundColor3=DARK,BackgroundTransparency=.08,AnchorPoint=Vector2.new(0,.5),Position=UDim2.new(0,x,.5,0),Size=UDim2.fromOffset(44,44),BorderSizePixel=0,AutoButtonColor=true,Image=""},hud) mk("UICorner",{CornerRadius=UDim.new(1,0)},b) local i=UI.icon(b,icon,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(26,26)}) return b,i end
	local vol,vi=round(94,0) -- skip sits bottom-middle, just under the dialogue box, and says what it is
	local skip=mk("TextButton",{Name="Skip",AnchorPoint=Vector2.new(.5,1),Position=UDim2.new(.5,0,1,-46),Size=UDim2.fromOffset(150,38),BackgroundColor3=DARK,BackgroundTransparency=.08,BorderSizePixel=0,AutoButtonColor=true,Font=Enum.Font.GothamBold,TextSize=18,TextColor3=Color3.new(1,1,1),Text="SKIP  (X)",Visible=false},mk("ScreenGui",{Name="SkipBar",ResetOnSpawn=false,DisplayOrder=61},player.PlayerGui)) mk("UICorner",{CornerRadius=UDim.new(1,0)},skip)
	local pop=mk("Frame",{Visible=false,BackgroundColor3=DARK,BackgroundTransparency=.08,BorderSizePixel=0,Position=UDim2.new(0,94,1,8),Size=UDim2.fromOffset(236,96)},hud) mk("UICorner",{CornerRadius=UDim.new(0,14)},pop)
	local drag local rows={} for i,q in {{3,"MusicVol"},{0,"SoundVol"}} do local y=8+(i-1)*40 UI.icon(pop,q[1],{Position=UDim2.fromOffset(12,y+8),Size=UDim2.fromOffset(24,24)}) local hit=mk("TextButton",{Text="",BackgroundTransparency=1,Position=UDim2.fromOffset(44,y),Size=UDim2.fromOffset(180,40),AutoButtonColor=false},pop) local tr=mk("Frame",{BackgroundColor3=Color3.fromRGB(84,84,92),BorderSizePixel=0,AnchorPoint=Vector2.new(0,.5),Position=UDim2.new(0,8,.5,0),Size=UDim2.new(1,-16,0,4)},hit) mk("UICorner",{CornerRadius=UDim.new(1,0)},tr) local fl=mk("Frame",{BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,Size=UDim2.fromScale(.6,1)},tr) mk("UICorner",{CornerRadius=UDim.new(1,0)},fl) local kn=mk("Frame",{BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.6,.5),Size=UDim2.fromOffset(16,16)},tr) mk("UICorner",{CornerRadius=UDim.new(1,0)},kn)
		local function set(v) player:SetAttribute(q[2],v) fl.Size=UDim2.fromScale(v,1) kn.Position=UDim2.fromScale(v,.5) if i==2 then fx.Volume=(v/.6)^1.6 end local quiet=(player:GetAttribute("MusicVol") or .6)<.02 and (player:GetAttribute("SoundVol") or .6)<.02 vi.ImageRectOffset=Vector2.new(quiet and 104 or 0,708) end set(player:GetAttribute(q[2]) or .6)
		local function at(p) set(math.clamp((p.X-tr.AbsolutePosition.X)/tr.AbsoluteSize.X,0,1)) end hit.InputBegan:Connect(function(x) if x.UserInputType==Enum.UserInputType.MouseButton1 or x.UserInputType==Enum.UserInputType.Touch then drag=at at(x.Position) end end) end
	local U=game:GetService("UserInputService") U.InputChanged:Connect(function(x) if drag and (x.UserInputType==Enum.UserInputType.MouseMovement or x.UserInputType==Enum.UserInputType.Touch) then drag(x.Position) end end) U.InputEnded:Connect(function(x) if x.UserInputType==Enum.UserInputType.MouseButton1 or x.UserInputType==Enum.UserInputType.Touch then drag=nil end end)
	vol.Activated:Connect(function() pop.Visible=not pop.Visible end) skip.Activated:Connect(function() UI.skip=true end) U.InputBegan:Connect(function(x,typing) if not typing and x.KeyCode==Enum.KeyCode.X and skip.Visible then UI.skip=true end end)
	Run.Heartbeat:Connect(function() skip.Visible=os.clock()<UI.talk and not inMenu() end) local function vis() hud.Enabled=not inMenu() pop.Visible=false end vis() player:GetAttributeChangedSignal("InMenu"):Connect(vis)
	-- wait for a line to be read, or for the player to have heard it before
	function UI.rest(t) local t0=os.clock() UI.talk=t0+t+.15 while os.clock()-t0<t and not UI.skip do task.wait() end end
end
local chaseReset
local limp=false -- ragdolled
local hold -- what the player is hanging from, if anything
local busy=false
-- a puff of whatever you just landed in
local function burst(pos,col)
	local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.Transparency=1 p.Size=Vector3.new(2.5,.2,2.5) p.Position=pos p.Parent=workspace
	local e=Instance.new("ParticleEmitter") e.Color=ColorSequence.new(col) e.Size=NumberSequence.new(1,4.5) e.Transparency=NumberSequence.new(.35,1) e.Lifetime=NumberRange.new(.7,1.5) e.Speed=NumberRange.new(5,13) e.SpreadAngle=Vector2.new(55,55) e.Acceleration=Vector3.new(0,-9,0) e.Drag=2 e.RotSpeed=NumberRange.new(-90,90) e.Rate=0 e.Parent=p e:Emit(34) game:GetService("Debris"):AddItem(p,3)
end
local function reset(tint)
	if busy then return end
	local c,h,r=parts() if not c then return end
	busy=true
	if tint then burst(r.Position-Vector3.new(0,2.2,0),tint) end hold=nil r.Anchored=true
	if tint then task.wait(.22) end Tween:Create(black,TweenInfo.new(.14),{BackgroundTransparency=0}):Play() task.wait(.17)
	local p=pad(stage())
	local cf=p and p.Trigger.CFrame*CFrame.new(0,-1.2,0) or CFrame.new(33.6,3.4,14)
	if r.Parent then
		c:PivotTo(cf) r.Anchored=false r.AssemblyLinearVelocity=Vector3.zero
		cam.CFrame=CFrame.lookAt(cf.Position-cf.LookVector*11+Vector3.new(0,5,0),cf.Position+Vector3.new(0,1.5,0))
	end
	if chaseReset then chaseReset() end
	Tween:Create(black,TweenInfo.new(.25),{BackgroundTransparency=1}):Play()
	task.wait(.2) busy=false
end
-- Judge by where the player stands, not by a swinging limb: the rim of every spill is forgiving.
local RIM=.9
local TINT={["Industrial Arts Shop"]=Color3.fromRGB(214,184,134),Cafeteria=Color3.fromRGB(214,92,52),["Hall A Soda spill"]=Color3.fromRGB(178,222,70),["Hall C Floor wax"]=Color3.fromRGB(214,158,70),["Creek run"]=Color3.fromRGB(206,228,230)}
local hazards=Tags:GetTagged("Hazard")
Tags:GetInstanceAddedSignal("Hazard"):Connect(function(p) hazards[#hazards+1]=p end)
Run.Heartbeat:Connect(function()
	if busy then return end
	local c,h,r=parts() if not r then return end
	local feet=r.Position.Y-r.Size.Y/2-h.HipHeight
	for _,p in hazards do
		local q=p.CFrame:PointToObjectSpace(r.Position)
		if math.abs(q.X)<p.Size.X/2-RIM*.5 and math.abs(q.Z)<p.Size.Z/2-RIM and feet<p.Position.Y+p.Size.Y/2+.05 and feet>p.Position.Y-p.Size.Y/2-4 then local n=p.Parent.Name task.spawn(reset,TINT[n]) return end
	end
end)
---------------------------------------------------------------- rolling carts (deterministic, carry the rider)
local movers={}
local function addMover(m) task.spawn(function()
	while not m.PrimaryPart do task.wait() end
	local rel={} local base=m.PrimaryPart.CFrame
	for _,d in m:GetDescendants() do if d:IsA("BasePart") then rel[#rel+1]=d end end
	movers[#movers+1]={m=m,deck=m.PrimaryPart,base=base,off=m:GetAttribute("Offset"),per=m:GetAttribute("Period"),last=base}
end) end
for _,m in Tags:GetTagged("Mover") do addMover(m) end
local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Exclude
Run.PreSimulation:Connect(function()
	local t=workspace:GetServerTimeNow()
	local c,h,r=parts() local under
	if r then rp.FilterDescendantsInstances={c} local hit=workspace:Raycast(r.Position,Vector3.new(0,-4.2,0),rp) under=hit and hit.Instance end
	for _,m in movers do
		local s=math.sin(t*2*math.pi/m.per)
		local cf=m.base+m.off*s
		local d=cf.Position-m.last.Position
		m.m:PivotTo(cf*m.deck.PivotOffset) m.last=cf
		if under and under:IsDescendantOf(m.m) and d.Magnitude<3 then r.CFrame+=d end
	end
end)
---------------------------------------------------------------- movement: sprint, slide, crouch
-- Inputs only set WantSprint / WantLow; everything that changes speed goes through one place.
local CAS=game:GetService("ContextActionService")
local UIS=game:GetService("UserInputService")
local WALK_SPEED,SPRINT,CROUCH,WET=16,22,8,9
local frozen,slideT,slideDir=false,0,Vector3.new(0,0,-1) local barLand=0
local low,wasLow=false,false
local function want(n) return player:GetAttribute(n)==true end
local function bindHold(name,attr,title,pos,...)
	CAS:BindAction(name,function(_,state,input)
		if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.None then if state==Enum.UserInputState.Begin then player:SetAttribute(attr,not want(attr)) end
		else player:SetAttribute(attr,state==Enum.UserInputState.Begin) end
		return Enum.ContextActionResult.Pass
	end,true,...) CAS:SetTitle(name,title) CAS:SetPosition(name,pos)
end
bindHold("Sprint","WantSprint","RUN",UDim2.new(1,-170,1,-130),Enum.KeyCode.LeftShift,Enum.KeyCode.ButtonL3)
bindHold("Slide","WantLow","SLIDE",UDim2.new(1,-100,1,-190),Enum.KeyCode.C,Enum.KeyCode.ButtonB,Run:IsStudio() and Enum.KeyCode.C or Enum.KeyCode.LeftControl) -- ctrl is full of Studio shortcuts, so it only counts in the published game
-- on phones the two buttons are bigger and light up while they are switched on
for _,q in {{"Sprint","WantSprint"},{"Slide","WantLow"}} do local b=CAS:GetButton(q[1]) if b then b.Size=UDim2.fromOffset(72,72) local function paint() b.ImageColor3=want(q[2]) and Color3.fromRGB(255,190,70) or Color3.new(1,1,1) end paint() player:GetAttributeChangedSignal(q[2]):Connect(paint) end end
UIS.WindowFocusReleased:Connect(function() player:SetAttribute("WantSprint",false) player:SetAttribute("WantLow",false) end)
local races,lowG=Tags:GetTagged("Race"),Tags:GetTagged("LowG")
local ducks=Tags:GetTagged("Duck")
Tags:GetInstanceAddedSignal("Duck"):Connect(function(p) ducks[#ducks+1]=p end)
local function inGap(r) for _,p in ducks do local q=p.CFrame:PointToObjectSpace(r.Position) if math.abs(q.X)<p.Size.X/2+1.1 and math.abs(q.Z)<p.Size.Z/2+1.1 and math.abs(q.Y)<p.Size.Y/2+4 then return true end end return false end
-- Full-body poses. They are written after the Animator each frame, so a slide looks like a slide and not like running legs.
local joints,hip0={},2
local function learn(c)
	table.clear(joints) local h=c:WaitForChild("Humanoid",10) c:WaitForChild("HumanoidRootPart",10) if not h then return end task.wait(.3) hip0=h.HipHeight
	for _,d in c:GetDescendants() do if d:IsA("Motor6D") or d:IsA("AnimationConstraint") then joints[d.Name]=d end end
end
local R=function(x,y,z) return CFrame.Angles(x or 0,y or 0,z or 0) end
local ph=0 -- step phase for sneaking and hand-over-hand
local POSE={
	crouch=function(mv)
		local p={Waist=R(-.5,math.sin(ph)*.1*mv,0),Neck=R(.38),LeftWrist=R(.2),RightWrist=R(.2)}
		for k,s in {Left=1,Right=-1} do
			local u,l=math.sin(ph)*s*mv,math.max(0,math.cos(ph)*s)*mv
			local thigh=.95+.34*u+(1-mv)*.28*s+.2*l local shin=.95-.3*u-(1-mv)*.28*s+.45*l
			p[k.."Hip"]=R(thigh,0,-s*.07) p[k.."Knee"]=R(-(thigh+shin)) p[k.."Ankle"]=R(math.min(shin,.95))
			p[k.."Shoulder"]=R(.45-.35*u,0,-s*.16) p[k.."Elbow"]=R(1.25+.2*u)
		end return p end,
	slide=function() return {Root=R(.78,-.22,.1),Waist=R(-.2,.12,0),Neck=R(-.42,.1,0),
		LeftHip=R(.62,0,-.08),LeftKnee=R(-.12),LeftAnkle=R(.35),RightHip=R(1.02,.1,.16),RightKnee=R(-1.65),RightAnkle=R(.3),
		RightShoulder=R(-.85,0,.55),RightElbow=R(.25),RightWrist=R(-.5),LeftShoulder=R(1.15,0,-.4),LeftElbow=R(.55)} end,
	hang=function(mv) local a,b=math.sin(ph)*.3*mv,math.max(0,math.sin(ph))*.5*mv return {Root=R(0,math.sin(ph)*.12*mv,0),Waist=R(.06),Neck=R(.3),LeftShoulder=R(3.05+a,0,.06),RightShoulder=R(3.05-a,0,-.06),LeftElbow=R(b*.6),RightElbow=R(math.max(0,-math.sin(ph))*.3*mv),
		LeftHip=R(.3-a*.8,0,-.04),RightHip=R(.12+a*.8,0,.04),LeftKnee=R(-.45),RightKnee=R(-.6),LeftAnkle=R(-.3),RightAnkle=R(-.3)} end,
	zip=function() return {Waist=R(.1),Neck=R(.15),LeftShoulder=R(3.05,0,.05),RightShoulder=R(3.05,0,-.05),LeftHip=R(.85,0,-.05),RightHip=R(.6,0,.05),LeftKnee=R(-.9),RightKnee=R(-.7)} end,
	-- sprint keeps the running animation and leans the body into it
	sprint=function() return {Waist=R(-.2),Neck=R(.14)} end,
}
local shown,weight,wrote,under_={},{},{},{}
local function pose(n,mv,dt)
	local want_=POSE[n] and POSE[n](mv) or {} local a=1-math.exp(-dt*(n=="slide" and 22 or 14)) local add=n=="sprint"
	if limp then return end
	for k,j in joints do if j.Parent then
		local t=want_[k] local full=POSE[n] and not add
		weight[k]=(weight[k] or 0)+((full and 1 or 0)-(weight[k] or 0))*a
		shown[k]=(shown[k] or CFrame.identity):Lerp(t or CFrame.identity,a)
		-- full poses replace the animation; sprint (and fading out) sits on top of it
		-- a joint the animation did not touch this frame still holds our last value: start from what was under it
		local now=j.Transform if not (wrote[k] and now:FuzzyEq(wrote[k],1e-4)) then under_[k]=now end
		wrote[k]=CFrame.identity:Lerp(under_[k] or CFrame.identity,1-weight[k])*shown[k] j.Transform=wrote[k] local over=_G.J11 and _G.J11.arms if over and over[k] then j.Transform=over[k] end
	end end
end
if player.Character then task.spawn(learn,player.Character) end
player.CharacterAdded:Connect(function(c) hold=nil slideT=0 table.clear(shown) table.clear(weight) table.clear(wrote) learn(c) end)
local waters=Tags:GetTagged("Slow")
-- slide: carries whatever speed you had, kicks a little, then friction takes it
local SLIDE=.95 local soaked=false local slideV,run_,lastRun,queued,pressed=0,WALK_SPEED,0,false,0
local dust=Instance.new("Attachment") dust.Name="SlideDust"
local puff=Instance.new("ParticleEmitter") puff.Color=ColorSequence.new(Color3.fromRGB(226,220,206)) puff.Size=NumberSequence.new(.5,1.7) puff.Transparency=NumberSequence.new(.55,1) puff.Lifetime=NumberRange.new(.3,.6) puff.Speed=NumberRange.new(2,5) puff.SpreadAngle=Vector2.new(50,50) puff.Rate=55 puff.Enabled=false puff.Parent=dust
Run.PreSimulation:Connect(function(dt)
	local c,h,r=parts() if not r or limp then return end
	local grounded=h.FloorMaterial~=Enum.Material.Air local moving=h.MoveDirection.Magnitude>.1 local now=os.clock()
	local rig for _,z in lowG do local q=z.CFrame:PointToObjectSpace(r.Position) if math.abs(q.X)<z.Size.X/2 and math.abs(q.Y)<z.Size.Y/2 and math.abs(q.Z)<z.Size.Z/2 then rig=z end end if inMenu() then rig=nil end local grav=rig and rig:GetAttribute("G") or 196.2 if workspace.Gravity~=grav then workspace.Gravity=grav end local heavy=grav>300 player:SetAttribute("Gees",rig and grav/196.2 or nil) do local hd=c:FindFirstChild("Head") local l=hd and hd:FindFirstChild("Head lamp") if heavy and hd and not l then l=Instance.new("SpotLight") l.Name="Head lamp" l.Face=Enum.NormalId.Front l.Angle=70 l.Range=46 l.Brightness=1.6 l.Color=Color3.fromRGB(226,236,255) l.Parent=hd elseif l then l.Enabled=heavy end end
	local race=false for _,p in races do local q=p.CFrame:PointToObjectSpace(r.Position) if math.abs(q.X)<p.Size.X/2 and math.abs(q.Y)<p.Size.Y/2+1 and math.abs(q.Z)<p.Size.Z/2 then race=true end end
	if race and not frozen then slideT=.12 slideV=27 slideDir=Vector3.new(-1,0,0) end
	local gap=inGap(r) local asked=want("WantLow") local flat=Vector3.new(r.AssemblyLinearVelocity.X,0,r.AssemblyLinearVelocity.Z).Magnitude
	if moving and (want("WantSprint") or flat>18.5) then lastRun=now end
	-- press slide while sprinting, or in the air on the way down: it starts as soon as your feet touch
	if asked and not wasLow then pressed=now end
	if asked and not hold and slideT<=0 and now-pressed<.25 and now-lastRun<.3 then queued=true pressed=0 elseif not asked then queued=false end
	if queued and grounded and not frozen then queued=false if moving then slideT=SLIDE slideV=math.clamp(math.max(flat,run_)+9,27,33) slideDir=h.MoveDirection.Unit end end
	if slideT>0 then slideT-=dt slideV=math.max(10,slideV-(slideV*.55+6)*dt) if soaked then slideT-=dt*3 slideV=math.max(WET,slideV-95*dt) end if not grounded and slideT<SLIDE-.25 then slideT=0 end end
	wasLow=asked
	low=not hold and ((asked and not queued) or slideT>0 or (gap and low))
	for _,p in ducks do if p.CanCollide==low then p.CanCollide=not low end end
	local wet=false soaked=false for _,z in waters do local q=z.CFrame:PointToObjectSpace(r.Position) if math.abs(q.X)<z.Size.X/2 and math.abs(q.Z)<z.Size.Z/2 and r.Position.Y-h.HipHeight-1<.6 then wet=true soaked=true end end
	-- sprint winds up over a few steps instead of snapping
	run_+=((want("WantSprint") and moving and SPRINT or WALK_SPEED)-run_)*math.min(1,dt*9)
	local sp if frozen then sp=0 elseif os.clock()<barLand then sp=5 elseif slideT>0 then sp=slideV elseif low then sp=CROUCH elseif wet then sp=WET else sp=run_ end
	h.WalkSpeed=heavy and sp*.8 or sp h.JumpHeight=(low and gap) and 0 or rig and rig:GetAttribute("Jump") or 7.2
	local tall=(c:GetAttribute("StandingHip") or hip0)*(slideT>0 and .3 or low and .55 or 1) h.HipHeight+=(tall-h.HipHeight)*math.min(1,dt*18)
	local mv=0 if hold then mv=hold.g.kind=="bars" and math.abs(h.MoveDirection:Dot(hold.g.dir)) or 0 ph+=dt*8*mv elseif low then mv=math.clamp(flat/6,0,1) ph+=flat*dt*1.35 end
	pose(hold and (hold.g.kind=="zip" and "zip" or "hang") or slideT>0 and "slide" or low and "crouch" or (run_>19 and grounded and moving) and "sprint" or "none",mv,dt)
	if dust.Parent~=r then dust.Position=Vector3.new(0,-1.4,-.8) dust.Parent=r end puff.Enabled=slideT>.25 and grounded
	if cam.CameraType==Enum.CameraType.Custom then local f=(slideT>0 and 82) or (run_>19 and moving and not low and 76) or 70 cam.FieldOfView+=(f-cam.FieldOfView)*math.min(1,dt*8) end
end)
-- keep a slide going forward even if the key is let go
Run:BindToRenderStep("SlideDrive",Enum.RenderPriority.Character.Value+5,function() if slideT>0 and not frozen then local _,h=parts() if h then if h.MoveDirection.Magnitude>.1 and slideV~=27 then slideDir=slideDir:Lerp(h.MoveDirection.Unit,.06).Unit end h:Move(slideDir,false) end end end)
UIS.JumpRequest:Connect(function() if slideT>0 then slideT=0 player:SetAttribute("WantLow",false) end end)
---------------------------------------------------------------- playground gear and other moving things
local floorParams=RaycastParams.new() floorParams.FilterType=Enum.RaycastFilterType.Exclude
local function floorOf(c,r) floorParams.FilterDescendantsInstances={c} local hit=workspace:Raycast(r.Position,Vector3.new(0,-4.6,0),floorParams) return hit and hit.Instance end
for _,p in Tags:GetTagged("Conveyor") do p.AssemblyLinearVelocity=p:GetAttribute("Velocity") end
local function snap(m) local base=m.PrimaryPart.CFrame local rel={} for _,d in m:GetDescendants() do if d:IsA("BasePart") then rel[#rel+1]={d,base:ToObjectSpace(d.CFrame)} end end return {m=m,base=base,rel=rel,depth=0} end
local sinkers,spinners,marks={},{},Tags:GetTagged("BeltMark")
for _,m in Tags:GetTagged("Sinker") do sinkers[#sinkers+1]=snap(m) end
for _,m in Tags:GetTagged("Spinner") do local s=snap(m) s.c=CFrame.new(m:GetAttribute("Center")) s.k=m:GetAttribute("Rate") or .5 s.rate=s.k s.center=m.PrimaryPart.Position spinners[#spinners+1]=s end
local lastBounce=0
local loose,wheels,beacons={},{},{}
for _,m in Tags:GetTagged("Loose") do local q=snap(m) q.t=0 q.quick=m:GetAttribute("Quick") q.solid={} for _,d in m:GetDescendants() do if d:IsA("BasePart") and d.CanCollide then q.solid[#q.solid+1]=d end end loose[#loose+1]=q end
for _,m in Tags:GetTagged("Wheel") do wheels[#wheels+1]=snap(m) end
for _,p in Tags:GetTagged("Beacon") do local l=Instance.new("PointLight") l.Color=p.Color l.Range=16 l.Parent=p beacons[#beacons+1]={p,l,p.Color} end
-- a loose table rattles under you, then tips its load into the soup; a few seconds later it bobs back
local function tables(dt,under,h,near)
	for _,q in loose do
		if q.t==0 and under and under:IsDescendantOf(q.m) and h.FloorMaterial~=Enum.Material.Air then q.t=dt elseif q.t>0 then q.t+=dt end
		if q.t==0 and near and (q.base.Position-near).Magnitude<46 then local c=os.clock()*2.1+q.base.Position.X local cf=q.base*CFrame.new(0,math.sin(c*1.3)*.05,0)*CFrame.Angles(math.sin(c)*.02,0,math.cos(c*1.4)*.026) for _,p in q.rel do p[1].CFrame=cf*p[2] end
		elseif q.t>0 then local t=q.t+(q.quick and .5 or 0) local cf=q.base
			if t<.5 then cf*=CFrame.new(0,-t*.25,0)*CFrame.Angles(math.sin(t*60)*.03,0,math.sin(t*47)*.03)
			elseif t<3.2 then local k=math.min(1,(t-.5)/.45) if not q.down then q.down=true for _,p in q.solid do p.CanCollide=false end end cf*=CFrame.new(0,-3.4*k*k,0)*CFrame.Angles(0,0,1.15*k)
			elseif t<4.2 then local k=1-(t-3.2) cf*=CFrame.new(0,-3.4*k,0)*CFrame.Angles(0,0,1.15*k)
			else q.t=0 q.down=false for _,p in q.solid do p.CanCollide=true end end
			for _,p in q.rel do p[1].CFrame=cf*p[2] end
		end
	end
	for _,w in wheels do w.a=((w.a or 0)-dt*.7)%(2*math.pi) local cf=CFrame.new(w.base.Position)*CFrame.Angles(0,0,w.a)*w.base.Rotation for _,p in w.rel do p[1].CFrame=cf*p[2] end end
	local on=.5+.5*math.sin(os.clock()*7) for _,b in beacons do b[2].Brightness=on*2.2 b[1].Color=b[3]:Lerp(Color3.fromRGB(70,30,20),.75*(1-on)) end
end
Run.PreSimulation:Connect(function(dt)
	local c,h,r=parts() local under=r and floorOf(c,r) local t=workspace:GetServerTimeNow()
	tables(dt,under,h,r and r.Position)
	for _,s in sinkers do
		local on=under and under:IsDescendantOf(s.m) and h.FloorMaterial~=Enum.Material.Air
		local d=math.clamp(s.depth+(on and 1.15 or -1.3)*dt,0,2.4) if d~=s.depth then s.depth=d local cf=s.base*CFrame.new(0,-d,0) for _,q in s.rel do q[1].CFrame=cf*q[2] end end
	end
	for _,s in spinners do
		s.rate+=(s.k-s.rate)*math.min(1,dt*.35) local a=s.rate*dt s.angle=((s.angle or 0)+a)%(2*math.pi) local piv=CFrame.new(s.center) local rot=piv*CFrame.Angles(0,s.angle,0)*piv:Inverse()
		for _,q in s.rel do q[1].CFrame=rot*s.base*q[2] end
		if under and under:IsDescendantOf(s.m) and not r.Anchored then r.CFrame=piv*CFrame.Angles(0,a,0)*piv:Inverse()*r.CFrame end
	end
	for _,p in marks do local a,b=p:GetAttribute("X0"),p:GetAttribute("X1") local u=(p:GetAttribute("Phase")-t*p:GetAttribute("Speed")/(b-a))%1 p.Position=Vector3.new(a+(b-a)*u,p.Position.Y,p.Position.Z) end
	if under and under:HasTag("Bounce") and not hold and h.FloorMaterial~=Enum.Material.Air and os.clock()-lastBounce>.35 then
		lastBounce=os.clock() h:ChangeState(Enum.HumanoidStateType.Freefall) local v=r.AssemblyLinearVelocity r.AssemblyLinearVelocity=Vector3.new(v.X,under:GetAttribute("Speed"),v.Z)
	end
end)
-- grab rails: jump under one and you catch it. Jump again to let go.
local grabs={} for _,p in Tags:GetTagged("Grab") do local a,b=p:GetAttribute("A"),p:GetAttribute("B") grabs[#grabs+1]={a=a,b=b,dir=(b-a).Unit,len=(b-a).Magnitude,kind=p:GetAttribute("Kind")} end
local ARM,REACH,letGo=3.4,3.4,0
local zipHandle=school.Playground:FindFirstChild("Zip handle") local zipBase=zipHandle and zipHandle:GetPivot()
local function release(v) local g=hold hold=nil letGo=os.clock() if g and g.g.kind=="bars" then barLand=os.clock()+.5 end local _,h,r=parts() if r then r.Anchored=false r.AssemblyLinearVelocity=v h:ChangeState(Enum.HumanoidStateType.Freefall) end if g and g.g.kind=="zip" and zipHandle then task.delay(1.2,function() if not hold then zipHandle:PivotTo(zipBase) end end) end end
UIS.JumpRequest:Connect(function() if hold and hold.g.kind=="bars" and os.clock()-hold.t0>.25 and not busy then local _,h=parts() release(h.MoveDirection*8+Vector3.new(0,30,0)) end end)
Run.PreSimulation:Connect(function(dt)
	local c,h,r=parts() if not r or busy then return end
	if not hold then
		if os.clock()-letGo<.6 or h.FloorMaterial~=Enum.Material.Air or r.Anchored then return end
		local hand=r.Position+Vector3.new(0,REACH,0)
		for _,g in grabs do local s=math.clamp((hand-g.a):Dot(g.dir),0,g.len) local q=g.a+g.dir*s local d=hand-q
			if Vector3.new(d.X,0,d.Z).Magnitude<2 and d.Y>-1.7 and d.Y<4 then hold={g=g,s=math.max(s,.4),v=6,t0=os.clock()} slideT=0 r.Anchored=true break end end
		if not hold then return end
	end
	local g=hold.g
	if g.kind=="zip" then hold.v=math.min(36,hold.v+24*dt) hold.s+=hold.v*dt else hold.s+=h.MoveDirection:Dot(g.dir)*(want("WantSprint") and 10 or 7.5)*dt end
	-- measure the real hands, so palms close on the bar for any body
	local lh,rh=c:FindFirstChild("LeftHand"),c:FindFirstChild("RightHand") if lh and rh and os.clock()-hold.t0>.25 then local up=(r.CFrame:PointToObjectSpace(lh.Position).Y+r.CFrame:PointToObjectSpace(rh.Position).Y)/2 ARM+=(math.clamp(up+.05,1.8,4)-ARM)*math.min(1,dt*10) end
	local q=g.a+g.dir*math.clamp(hold.s,0,g.len) local flat=Vector3.new(g.dir.X,0,g.dir.Z).Unit
	local sway=g.kind=="bars" and math.sin(hold.s*1.9)*.12 or 0
	r.CFrame=CFrame.lookAt(q-Vector3.new(0,ARM,0),q-Vector3.new(0,ARM,0)+flat)*CFrame.Angles(g.kind=="zip" and .25 or 0,0,sway)
	if g.kind=="zip" and zipHandle then zipHandle:PivotTo(zipBase+(q-(g.a+g.dir*g.len*.03))) end
	if hold.s>=g.len-.2 then release(flat*(g.kind=="zip" and 9 or 5)+Vector3.new(0,g.kind=="zip" and 4 or 18,0)) elseif hold.s<=0 then release(-flat*12+Vector3.new(0,20,0)) end
end)
---------------------------------------------------------------- travelling saws and the tyre swing
-- the tyre and the lumber do not just reset you: they knock you flying first
local function ragdoll(dir)
	local c,h,r=parts() if not r or busy then return end busy=true hold=nil slideT=0 limp=true
	h.RequiresNeck=false h.AutoRotate=false h:ChangeState(Enum.HumanoidStateType.Physics)
	local made,off,limbs={},{},{}
	for k,j in joints do if k~="Root" and j.Parent then
		local a0,a1
		if j:IsA("Motor6D") then a0=Instance.new("Attachment") a0.CFrame=j.C0 a0.Parent=j.Part0 a1=Instance.new("Attachment") a1.CFrame=j.C1 a1.Parent=j.Part1 made[#made+1]=a0 made[#made+1]=a1 else a0,a1=j.Attachment0,j.Attachment1 end
		local b=Instance.new("BallSocketConstraint") b.Attachment0=a0 b.Attachment1=a1 b.LimitsEnabled=true b.UpperAngle=(k=="Neck" or k=="Waist") and 30 or 75 b.TwistLimitsEnabled=true b.TwistLowerAngle=-40 b.TwistUpperAngle=40 b.Parent=a0.Parent made[#made+1]=b j.Enabled=false off[#off+1]=j
	end end
	for _,p in c:GetChildren() do if p:IsA("BasePart") and (p.Name:find("Lower") or p.Name:find("Hand") or p.Name:find("Foot")) then limbs[#limbs+1]={p,p.CanCollide} end end
	r.AssemblyLinearVelocity=dir*42+Vector3.new(0,30,0) r.AssemblyAngularVelocity=Vector3.new(dir.Z,.4,-dir.X)*11
	local t0=os.clock() while os.clock()-t0<1.8 and r.Parent do for _,q in limbs do q[1].CanCollide=true end Run.PreSimulation:Wait() end
	for _,q in limbs do q[1].CanCollide=q[2] end for _,j in off do j.Enabled=true end for _,m in made do m:Destroy() end
	h.AutoRotate=true h:ChangeState(Enum.HumanoidStateType.GettingUp) limp=false busy=false -- you keep going from wherever you landed
end
local sweepers={}
for _,m in Tags:GetTagged("Sweeper") do task.spawn(function()
	while not m.PrimaryPart do task.wait() end
	local rel,blade={},m:FindFirstChild("Blade") local base=m.PrimaryPart.CFrame
	for _,d in m:GetDescendants() do if d:IsA("BasePart") then rel[#rel+1]={d,base:ToObjectSpace(d.CFrame),blade and d:IsDescendantOf(blade)} end end
	sweepers[#sweepers+1]={m=m,hit=m.PrimaryPart,rel=rel,base=base,kind=m:GetAttribute("Kind"),off=m:GetAttribute("Offset"),per=m:GetAttribute("Period"),pivot=m:GetAttribute("Pivot"),axis=m:GetAttribute("Axis"),ang=m:GetAttribute("Angle"),doll=m:GetAttribute("Ragdoll"),dir=m:GetAttribute("Dir"),speed=m:GetAttribute("Speed"),len=m:GetAttribute("Length"),phase=m:GetAttribute("Phase")}
end) end
Run.PreSimulation:Connect(function()
	local t=workspace:GetServerTimeNow() local c,h,r=parts()
	for _,w in sweepers do
		local s=math.sin(t*2*math.pi/w.per) local cf
		if w.kind=="orbit" then cf=CFrame.new(w.pivot)*CFrame.fromAxisAngle(w.axis,(t*w.speed)%(2*math.pi))*CFrame.new(-w.pivot)*w.base elseif w.kind=="lane" then cf=w.base+w.dir*(((t*w.speed+w.phase*w.len)%w.len)-w.len/2) elseif w.kind~="swing" then cf=w.base+w.off*s if w.kind=="walk" and math.cos(t*2*math.pi/w.per)*w.off.Z>0 then cf*=CFrame.Angles(0,math.pi,0) end else cf=CFrame.new(w.pivot)*CFrame.fromAxisAngle(w.axis,w.ang*s)*CFrame.new(-w.pivot)*w.base end
		local spin=CFrame.Angles(0,0,(t*14)%(2*math.pi))
		for _,q in w.rel do q[1].CFrame=q[3] and cf*spin*q[2] or cf*q[2] end
		if r and not busy then
			local q=cf:PointToObjectSpace(r.Position) local e=w.hit.Size/2 -- w.was is last frame, for the direction of the knock
			if math.abs(q.X)<e.X+.6 and math.abs(q.Y)<e.Y+2 and math.abs(q.Z)<e.Z+.6 then if w.doll then local v=w.dir and w.dir*.1 or cf.Position-(w.was or cf.Position) task.spawn(ragdoll,v.Magnitude>.001 and v.Unit or Vector3.new(1,0,0)) else task.spawn(reset) end end
		end w.was=cf.Position
	end
end)
---------------------------------------------------------------- slow zones (mop water)
local slowed=false
---------------------------------------------------------------- class, bell, lights on
task.spawn(function()
	local lights={} for _,d in school["Hall A Soda spill"]:GetDescendants() do if d.Name=="Recessed light" then lights[#lights+1]={d,d.Color,d:FindFirstChildOfClass("SurfaceLight")} end end
	table.sort(lights,function(a,b) return a[1].Position.Z>b[1].Position.Z end)
	local function set(l,on) l[1].Material=on and Enum.Material.Neon or Enum.Material.SmoothPlastic l[1].Color=on and l[2] or Color3.fromRGB(120,122,126) if l[3] then l[3].Enabled=on end end
	if stage()==0 then for _,l in lights do set(l,false) end end
	local SS=game:GetService("SoundService")
	local s=Instance.new("Sound") s.Name="SchoolBell" s.SoundId="rbxassetid://9118780110" s.Volume=.55 s.Parent=SS
	local ping=Instance.new("Sound") ping.Name="BellPing" ping.SoundId="rbxasset://sounds/electronicpingshort.wav" ping.Volume=.4 ping.Parent=SS
	pcall(function() game:GetService("ContentProvider"):PreloadAsync({s,ping}) end)
	while inMenu() or stage()~=0 do task.wait(.1) end task.wait(4)
	local real=s.TimeLength>0 player:SetAttribute("BellSource",real and "sample" or "ping") if real then s:Play() end
	local st=Tags:GetTagged("BellStriker")[1] local base=st and st.CFrame local t0,nextPing=os.clock(),0
	if real then s.Looped=true end while os.clock()-t0<2.9 do local e=os.clock()-t0
		if st then st.CFrame=base*CFrame.Angles(0,0,math.sin(os.clock()*90)*.14) end
		if not real and e>=nextPing then nextPing=e+.055 local p=ping:Clone() p.PlaybackSpeed=2.1+(math.floor(e/.055)%2)*.25 p.Parent=SS p:Play() game:GetService("Debris"):AddItem(p,1) end
		Run.RenderStepped:Wait() end
	if st then st.CFrame=base end if real then Tween:Create(s,TweenInfo.new(.4),{Volume=0}):Play() end
	for _,l in lights do set(l,true) task.wait(.05) set(l,false) task.wait(.06) set(l,true) task.wait(.14) end
end)
---------------------------------------------------------------- hints, each shown once
local function chips(list,secs) UI.show(list,secs) end
local hinted={}
local function hint(k,list,secs) if not hinted[k] then hinted[k]=true chips(list,secs) end end
---------------------------------------------------------------- speech bubbles, people who talk, things to poke
local function say(head,text,secs,loud)
	local old=head:FindFirstChild("Shout") if old then old:Destroy() end
	local g=Instance.new("BillboardGui") g.Name="Shout" g.Size=UDim2.fromScale(7.2,1.8) g.StudsOffsetWorldSpace=Vector3.new(0,2.4,0) g.MaxDistance=110 g.AlwaysOnTop=true g.Parent=head
	do local who=head:FindFirstAncestorOfClass("Model") local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Exclude local cn cn=Run.RenderStepped:Connect(function() if not g.Parent then cn:Disconnect() return end local top=head.Position+Vector3.new(0,2.4,0) local from=cam.CFrame.Position local list={head} if who and who~=workspace then list[2]=who end if player.Character then list[#list+1]=player.Character end local seen=true for _=1,5 do rp.FilterDescendantsInstances=list local hit=workspace:Raycast(from,top-from,rp) if not hit then break end if hit.Instance.Transparency<.4 and hit.Instance.LocalTransparencyModifier<.4 then seen=false break end list[#list+1]=hit.Instance end g.Enabled=seen end) end -- drawn over everything so it never cuts into a wall, and hidden while a wall is between you and the speaker
	local f=Instance.new("TextLabel") f.Size=UDim2.fromScale(1,1) f.BackgroundColor3=Color3.new(1,1,1) f.TextColor3=Color3.fromRGB(28,30,36) f.Font=Enum.Font.GothamBold f.TextScaled=true f.TextWrapped=true f.Text=text f.Parent=g
	local u=Instance.new("UICorner") u.CornerRadius=UDim.new(.3,0) u.Parent=f local p=Instance.new("UIPadding") p.PaddingLeft=UDim.new(.06,0) p.PaddingRight=UDim.new(.06,0) p.PaddingTop=UDim.new(.1,0) p.PaddingBottom=UDim.new(.1,0) p.Parent=f
	task.delay(secs,function() g:Destroy() end)
end
task.spawn(function()
	local folks={} for _,m in school:WaitForChild("People"):GetChildren() do local s=m:GetAttribute("Say") if s then folks[#folks+1]={m,s:split("|"),0,0} end end
	local quiet=0 -- one voice at a time: the nearest person goes first, the next waits for them to finish
	while task.wait(.3) do local _,_,r=parts() if r and not inMenu() and os.clock()>quiet then local best,bd for _,q in folks do local head=q[1]:FindFirstChild("Head") if head and os.clock()>q[3] then local d=(head.Position-r.Position).Magnitude if d<(q[1]:GetAttribute("Range") or 15) then if q[1]:GetAttribute("Loud") then d-=100 end if not bd or d<bd then best,bd=q,d end end end end if best then best[4]=best[4]%#best[2]+1 local loud=best[1]:GetAttribute("Loud") best[3]=os.clock()+(loud and 6.5 or 15) quiet=os.clock()+3.1 say(best[1].Head,best[1]:GetAttribute("Line") or best[2][best[4]],3,loud) if loud then local g=best[1].Head:FindFirstChild("Shout") if g then g.Size=UDim2.fromScale(12,3) g.StudsOffsetWorldSpace=Vector3.new(0,3.2,0) end end end end end
end)
-- one small routine per kind of thing you can poke
local Debris=game:GetService("Debris")
local function bit(size,col,cf,mat,shape) local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false p.Size=size p.Color=col p.Material=mat or Enum.Material.SmoothPlastic p.CFrame=cf if shape then p.Shape=shape end p.TopSurface=0 p.BottomSurface=0 p.Parent=workspace return p end
local function jet(at,props,secs) local e=Instance.new("ParticleEmitter") for k,v in props do (e::any)[k]=v end e.Parent=at task.wait(secs) e.Enabled=false Debris:AddItem(e,4) end
local function move(s,cf) for _,k in s.rel do k[1].CFrame=cf*k[2] end end
local WATER=Color3.fromRGB(196,226,236)
local quips={"Nobody's home.","Shouldn't you be in school?","We already have a vacuum!","Come back when school's out!","Is that the bus I hear?"} local quipN=0
local snaps={} local function snapOf(m) if not snaps[m] then snaps[m]=m.PrimaryPart and snap(m) or {} end return snaps[m] end
local ACT={}
function ACT.fountain(q,part) -- an arc of water from spout to basin
	local base=part.CFrame*CFrame.new(0,0,-.8) local drops={} for i=1,9 do drops[i]=bit(Vector3.new(.13,.13,.13),WATER,base,Enum.Material.Glass,Enum.PartType.Ball) end
	part.CFrame*=CFrame.new(0,0,-.06) local t0=os.clock()
	while os.clock()-t0<2.4 do local t=os.clock()*1.9 for i,d in drops do local u=(t+i/9)%1 d.CFrame=base*CFrame.new(.4-.8*u,1+1.5*u-2.1*u*u,-.02) end Run.RenderStepped:Wait() end
	part.CFrame*=CFrame.new(0,0,.06) for _,d in drops do d:Destroy() end
end
function ACT.spray(q,part) jet(part,{Color=ColorSequence.new(Color3.fromRGB(244,246,248)),Size=NumberSequence.new(.6,3.6),Transparency=NumberSequence.new(.25,1),Lifetime=NumberRange.new(.8,1.6),Speed=NumberRange.new(9,15),SpreadAngle=Vector2.new(24,24),Drag=2.4,Rate=70,EmissionDirection=Enum.NormalId.Back,RotSpeed=NumberRange.new(-60,60)},1.3) task.wait(1) end
local inside={} for _,d in school:GetDescendants() do if d.Name=="Locker contents" then inside[d:GetAttribute("Id")]=d:GetChildren() end end
function ACT.locker(q,part) local m=part.Parent local s=snapOf(m) local stuff=inside[m:GetAttribute("Id")] or {} local function show(on) for _,p in stuff do p.Transparency=on and 0 or 1 end end if s.shut then show(true) end local a=m:GetAttribute("Open") s.shut=not s.shut q.ActionText=s.shut and "Open" or "Slam" local t0,d=os.clock(),s.shut and .16 or .4
	while true do local u=math.min(1,(os.clock()-t0)/d) local k=s.shut and u*u or 1-u*(2-u) move(s,s.base*CFrame.Angles(0,a*k,0)) if u>=1 then break end Run.RenderStepped:Wait() end
	if s.shut then for i=1,6 do move(s,s.base*CFrame.Angles(0,a-(i%2)*.05/i,0)) task.wait(.03) end move(s,s.base*CFrame.Angles(0,a,0)) show(false) end end
function ACT.spin(q,part) for _,s in spinners do if (s.center-part.Position).Magnitude<70 then s.rate=math.min(1.5,s.rate+.5) end end task.wait(.6) end
-- before your turn, somebody else is having a worse day than you
for _,m in Tags:GetTagged("Rejected") do task.spawn(function()
	local rec=school.People:WaitForChild("Recruiter") local q=rec:WaitForChild("HumanoidRootPart"):WaitForChild("ProximityPrompt") local base=m:GetPivot() local id=0 local tr
	local SC={{1,"You LICKED the rocket?",2.2},{2,"I wanted to know if it was real.",2.2},{1,"It is a SIXTY THOUSAND DOLLAR MODEL!",2.4},{2,"...It tasted real.",2},{1,"OUT! GET OUT OF MY LINE!",2.2}}
	local function play() id+=1 local me_=id m:PivotTo(base) q.Enabled=false while me_==id do task.wait(.2) local _,_,r=parts() if r and stage()>=15 and stage()<16 and not inMenu() and (r.Position-base.Position).Magnitude<44 then break end end
		for _,l in SC do if me_~=id then return end say((l[1]==1 and rec or m).Head,l[2],l[3],l[1]==1) UI.rest(l[3]) end UI.skip=false UI.talk=0 if me_~=id then return end
		if not tr then local h=m:FindFirstChildOfClass("Humanoid") local an=h:FindFirstChildOfClass("Animator") local a=Instance.new("Animation") a.AnimationId="http://www.roblox.com/asset/?id=507777826" tr=an:LoadAnimation(a) tr.Priority=Enum.AnimationPriority.Action4 tr.Looped=true end tr:Play(.2)
		task.delay(1,function() if me_==id then say(rec.Head,"You. Yes, you. Skip the line. Surprise me.",4) q.Enabled=not q:GetAttribute("Done") end end)
		local y=base.Position.Y local pts={base.Position} for _,v in {Vector3.new(12,0,6),Vector3.new(12,-.8,13),Vector3.new(17.8,-.8,20),Vector3.new(17.8,-.8,64)} do pts[#pts+1]=base.Position+v end
		for i=2,#pts do local a,b=pts[i-1],pts[i] local t=(b-a).Magnitude/9 local t0=os.clock() while os.clock()-t0<t and me_==id do local u=(os.clock()-t0)/t local p=a:Lerp(b,u) m:PivotTo(CFrame.lookAt(p,p+Vector3.new(b.X-a.X,0,b.Z-a.Z))) Run.RenderStepped:Wait() end end local ring_={base.Position+Vector3.new(17.8,-.8,64),base.Position+Vector3.new(17.8,-.8,22)} tr:AdjustSpeed(.62) local n=1 while me_==id do n=n%2+1 local a,b=ring_[n%2+1],ring_[n] local t=(b-a).Magnitude/5 local t0=os.clock() while os.clock()-t0<t and me_==id do local u=(os.clock()-t0)/t local p=a:Lerp(b,u) m:PivotTo(CFrame.lookAt(p,p+(b-a))) Run.RenderStepped:Wait() end end end
	player:GetAttributeChangedSignal("InMenu"):Connect(function() if not inMenu() then task.delay(.1,play) end end) task.spawn(play)
end) end
-- the recruiter makes her case; only then can you sign
local gates=Tags:GetTagged("Gate") for _,g in gates do g.Enabled=false end
local function ask(title,opts)
	UI.talk=0 local pick local f=UI.mk("Frame",{AnchorPoint=Vector2.new(.5,1),Position=UDim2.new(.5,0,1,-40),Size=UDim2.fromOffset(600,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1},gui) UI.mk("UIScale",{Scale=math.clamp(cam.ViewportSize.X/1100,.55,1.25)},f) UI.mk("UIListLayout",{SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,9),HorizontalAlignment=Enum.HorizontalAlignment.Center},f)
	UI.title(f,title,27,nil,{AutomaticSize=Enum.AutomaticSize.Y,Size=UDim2.fromOffset(760,40),TextWrapped=true}) local keys={Enum.KeyCode.One,Enum.KeyCode.Two,Enum.KeyCode.Three}
	for i,o in opts do local b=UI.mk("TextButton",{LayoutOrder=i,Size=UDim2.fromOffset(520,48),BackgroundColor3=Color3.fromRGB(250,248,242),BorderSizePixel=0,AutoButtonColor=false,Text=o,Font=Enum.Font.GothamBold,TextSize=18,TextColor3=Color3.fromRGB(27,34,66)},f) UI.mk("UICorner",{CornerRadius=UDim.new(0,12)},b) local lip=UI.mk("UIStroke",{Thickness=3,Color=Color3.fromRGB(27,34,66),ApplyStrokeMode=Enum.ApplyStrokeMode.Border},b) local k=UI.key(b,tostring(i),34) k.AnchorPoint=Vector2.new(0,.5) k.Position=UDim2.new(0,9,.5,1) b.MouseEnter:Connect(function() b.BackgroundColor3=Color3.fromRGB(255,221,120) end) b.MouseLeave:Connect(function() b.BackgroundColor3=Color3.fromRGB(250,248,242) end) b.Activated:Connect(function() pick=i end) end
	local cn=UIS.InputBegan:Connect(function(inp,typing) if not typing then for i,k in keys do if inp.KeyCode==k and opts[i] then pick=i end end end end) local t0=os.clock() local _,_,r0=parts() local p0=r0 and r0.Position while not pick and os.clock()-t0<40 and not inMenu() do task.wait() local _,_,r=parts() if p0 and r and (r.Position-p0).Magnitude>22 then pick=0 end end cn:Disconnect() f:Destroy() return pick
end
local QUIZ={{"A pendulum swings out and comes back. How far does it come back?",{"Further than it left","Never further than it left","It depends on the color"},2},{"What is gravity like at Jupiter's surface?",{"The same as Earth","About two and a half times Earth","There isn't any"},2},{"How long is a day on Jupiter?",{"About 10 hours","About a month","24 hours, like here"},1}}
function ACT.offer(q,part) local head=part.Parent.Head
	UI.skip=false local function line(t,s) if UI.skip then return end say(head,t,s+.4) UI.rest(s) end
	local function me(t,x) local c=player.Character if c and c:FindFirstChild("Head") then if UI.skip then return end say(c.Head,t,x+.4) end UI.rest(x) end line("I know you. You're the kid from the space fair.",2.6) me("Yeah. I'm Case.",1.6) line("Well, Case. We've turned away two hundred people today.",2.6) line("Everyone in this gym has good grades. I want to see how you think.",2.8) line("Three questions. Miss one and we start again.",2.4)
	local i=1 while i<=#QUIZ do UI.skip=false local z=QUIZ[i] local a=ask(z[1],z[2]) if inMenu() or a==0 then return end if a==z[3] then line(({"Good.","Most people get that one wrong.","That's all three."})[i],1.5) i+=1 else line(a and "No. Be sure before you answer." or "Too slow up there and the crew dies. Again.",2.4) i=1 end end
	line("There's a surface under those clouds. We found it. Nobody has ever stood on it.",3.6) line("It's dark, it's heavy, and the only light is lightning.",3) line("It'll be the hardest thing you ever do. But I think you'd make a great astronaut, Case.",3.6) line("What do you say?",1.6)
	UI.skip=false UI.talk=0 for _,g in gates do g.Enabled=true end q:SetAttribute("Done",true) say(head,"The contract's on the desk. Read it first.",6) task.wait(6)
end

---------------------------------------------------------------- spaceport training
do
	local RS=game:GetService("ReplicatedStorage") local rng=Random.new()
	local function mkui(class,props,parent) local o=Instance.new(class) for k,v in props do o[k]=v end o.Parent=parent return o end
	local function fit(box,w,lo,hi) local u=mkui("UIScale",{},box) local function f() u.Scale=math.clamp(cam.ViewportSize.X/w,lo,hi) end f() cam:GetPropertyChangedSignal("ViewportSize"):Connect(f) end
	local function near(p,d) local _,_,r=parts() return r and (r.Position-p).Magnitude<d end
	-- doors that stay shut until you have done the thing
	local STAGED={Shot=19,Wings=19,GOk=19,Suited=20,Repaired=21,Dome=15} local locks={}
	for _,d in Tags:GetTagged("Lock") do locks[#locks+1]={d,d.CFrame,d:GetAttribute("Need"),0} end
	local function open(need) return player:GetAttribute(need)==true or stage()>=STAGED[need] end
	Run.Heartbeat:Connect(function(dt) for _,l in locks do local want=open(l[3]) and 1 or 0 if l[4]~=want then l[4]=math.clamp(l[4]+(want>l[4] and dt or -dt*4)/1.1,0,1) local k=l[4]*l[4]*(3-2*l[4]) l[1].CFrame=l[2]*CFrame.new(0,l[1].Size.Y*1.02*k*(l[1]:GetAttribute("Drop") and -1 or 1),0) l[1].CanCollide=l[4]<.6 l[1].Transparency=(l[4]>.98 or l[1]:GetAttribute("Ghost")) and 1 or 0 local g=l[1]:FindFirstChildOfClass("SurfaceGui") if g then g.Enabled=l[4]<.5 end end end end)
	-- the barrier arm swings up for anybody with wings, and the guard has something new to say
	do local arm={} local pv for _,p in Tags:GetTagged("WingsArm") do arm[#arm+1]={p,p.CFrame} if not pv or p.Position.X<pv.X then pv=p.Position end end if pv then local u=0 local w1=school.People:FindFirstChild("Line guard 1") local c0=CFrame.new(pv-Vector3.new(.6,0,0)) Run.Heartbeat:Connect(function(dt) local want=open("Wings") and 1 or 0 if u~=want then u=math.clamp(u+(want>u and dt or -dt)/1.1,0,1) local k=u*u*(3-2*u) local r=c0*CFrame.Angles(0,0,k*1.45)*c0:Inverse() for _,q in arm do q[1].CFrame=r*q[2] end end if w1 then w1:SetAttribute("Line",want==1 and "There they are. Go on through, pilot." or nil) end end) end end
	-- no prompt leaks through a shut door
	task.spawn(function() while task.wait(.25) do for _,q in Tags:GetTagged("Act") do local act=q:GetAttribute("Act") local need=(act=="flight" or act=="flightsuit") and "Shot" or act=="gforce" and "Wings" or act=="suit" and "GOk" or act=="repair" and "Suited" or nil if need then local d=open(need) and 12 or 0 if act=="suit" and d>0 then d=7 elseif act=="flightsuit" and d>0 then d=5 elseif act=="repair" and d>0 then d=11 end if q.MaxActivationDistance~=d then q.MaxActivationDistance=d end end end end end)
	-- progress inside a room is forgotten when you start the stage again
	player:GetAttributeChangedSignal("InMenu"):Connect(function() if not inMenu() then for k in STAGED do player:SetAttribute(k,nil) end end end)
	------------------------------------------------ small helpers for this block
	local GA=Color3.fromRGB
	local function corner(o,r) mkui("UICorner",{CornerRadius=UDim.new(0,r)},o) return o end
	local function inBox(z,p,m) local q=z.CFrame:PointToObjectSpace(p) m=m or 0 return math.abs(q.X)<z.Size.X/2+m and math.abs(q.Y)<z.Size.Y/2+m and math.abs(q.Z)<z.Size.Z/2+m,q end
	local function animate(m,id) local h=m:FindFirstChildOfClass("Humanoid") local an=h and (h:FindFirstChildOfClass("Animator") or mkui("Animator",{},h)) if not an then return end local a=Instance.new("Animation") a.AnimationId=id local t=an:LoadAnimation(a) t.Looped=true t.Priority=Enum.AnimationPriority.Action4 return t end
	------------------------------------------------ live rounds over the crawl. stand up in there and you are hit
	do local guns,zone_=Tags:GetTagged("Gun"),Tags:GetTagged("LiveFire")[1] local tr={}
		if #guns>0 and zone_ then local z0=guns[1].Position.Z
			for i=1,10 do local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false p.Size=Vector3.new(.14,.14,5) p.Color=GA(255,190,90) p.Material=Enum.Material.Neon p.Transparency=1 p.Parent=workspace tr[i]={p=p,t=1} end
			local snds={} for i=1,6 do snds[i]=mkui("Sound",{SoundId="rbxassetid://104001776755696",Volume=.3,RollOffMode=Enum.RollOffMode.InverseTapered,RollOffMinDistance=24,RollOffMaxDistance=130},guns[i%#guns+1]) end local k,nextShot,shown=0,0,0
			Run.Heartbeat:Connect(function(dt) local _,_,r=parts() if not r then return end local p=r.Position local on=math.abs(p.X-zone_.Position.X)<60 and p.Z>z0-14 and p.Z<z0+64 and stage()<18 and not inMenu() local now=os.clock()
				local ins,q=inBox(zone_,p) local cover=math.abs(q.X)<4.7 and q.Z<-15.2 local up=on and ins and not low and not cover and not busy and not limp
				shown=up and shown+dt or 0
				if on and now>nextShot then nextShot=now+(up and .05 or k%9==8 and 1.1 or .11) k+=1 local g=guns[k%2+1] local t=tr[k%#tr+1] local a=(g:GetAttribute("Aim")+Vector3.new(rng:NextNumber(-.1,.1),rng:NextNumber(-.004,.03),0)).Unit if up then a=(p+Vector3.new(0,.6,0)-g.Position).Unit end t.o=g.Position t.d=a t.len=up and (p-g.Position).Magnitude or 40.5/math.max(.2,a.Z) t.t=0 local sn=snds[k%#snds+1] sn.PlaybackSpeed=.96+rng:NextNumber()*.1 sn:Play() g.Transparency=0 task.delay(.04,function() g.Transparency=1 end) end
				for _,t in tr do if t.t<1 then t.t+=dt/.22 t.p.Transparency=t.t<1 and .1 or 1 local pos=t.o+t.d*(t.len*math.min(1,t.t)) t.p.CFrame=CFrame.lookAt(pos,pos+t.d) if t.t>=1 and rng:NextNumber()<.3 and on then burst(pos,GA(150,124,86)) end end end
				if shown>.3 then shown=0 chips({"HIT","Stay on your stomach"},3) task.spawn(reset,GA(220,60,50)) end end)
		end
		-- charges in the dirt: the ring lights, then it goes
		local blasts,was,CY=Tags:GetTagged("Blast"),{},3.8
		if #blasts>0 then local boom=mkui("Sound",{SoundId="rbxassetid://82046954033195",Volume=.42},game:GetService("SoundService")) local function crater(p) local at=mkui("Attachment",{WorldPosition=p},workspace.Terrain) local function em(o,n) local e=mkui("ParticleEmitter",o,at) e.Enabled=false e:Emit(n) end em({Texture="rbxasset://textures/particles/smoke_main.dds",Color=ColorSequence.new(GA(96,74,52)),Size=NumberSequence.new(1.1,.3),Lifetime=NumberRange.new(.7,1.3),Speed=NumberRange.new(26,48),SpreadAngle=Vector2.new(24,24),Acceleration=Vector3.new(0,-70,0),Rotation=NumberRange.new(0,360),LightInfluence=1},34) em({Texture="rbxasset://textures/particles/smoke_main.dds",Color=ColorSequence.new(GA(120,100,78),GA(150,136,116)),Size=NumberSequence.new(2.4,8),Transparency=NumberSequence.new(.25,1),Lifetime=NumberRange.new(.9,1.7),Speed=NumberRange.new(8,20),SpreadAngle=Vector2.new(30,30),Drag=3,LightInfluence=1},14) em({Color=ColorSequence.new(GA(255,220,150),GA(255,120,40)),Size=NumberSequence.new(4.6,1),Transparency=NumberSequence.new(0,1),Lifetime=NumberRange.new(.08,.16),Speed=NumberRange.new(2,8),LightEmission=1},8) local l=mkui("PointLight",{Color=GA(255,170,90),Brightness=6,Range=26},at) Tween:Create(l,TweenInfo.new(.3),{Brightness=0}):Play() Debris:AddItem(at,2) end Run.Heartbeat:Connect(function() local _,_,r=parts() if not r or (r.Position-blasts[1].Position).Magnitude>90 or stage()>=18 then for _,s in blasts do s.Transparency=1 end return end local now=workspace:GetServerTimeNow()
			for _,s in blasts do local u=(now/CY+s:GetAttribute("Phase"))%1 local warn=u>.68 s.Transparency=warn and .3+.35*math.abs(math.sin(u*70)) or .92 local lp=s:FindFirstChild("Lamp",true) if lp then lp.Transparency=warn and (math.sin(u*90)>0 and 0 or .8) or (math.sin(now*3+s.Position.X)>.6 and .2 or .75) end
				if was[s] and was[s]>.9 and u<.1 then local p=s.Position crater(p) if (p-r.Position).Magnitude<70 then boom.Volume=math.clamp(.5-(p-r.Position).Magnitude/160,.08,.5) boom.PlaybackSpeed=.92+rng:NextNumber()*.16 boom:Play() end local d=r.Position-p if Vector3.new(d.X,0,d.Z).Magnitude<3.5 and not busy then chips({"BOOM","Crawl away when the ring lights"},3) task.spawn(reset,GA(242,118,46)) end end was[s]=u end end) end
	end
	------------------------------------------------ the timed run: the three of them take the road, you take the course
	do local zone_=Tags:GetTagged("TimedRun")[1] local rivals={} for _,m in Tags:GetTagged("Rival") do if m:IsDescendantOf(school) then rivals[#rivals+1]=m end end local sgt=school.People:FindFirstChild("Drill instructor")
		if zone_ and #rivals==3 then table.sort(rivals,function(a,b) return a:GetAttribute("Lane")<b:GetAttribute("Lane") end)
			local TIME={21.8,23,24.4} local LIMIT=60 local lost=0 local at_={0,0,0} local z1,z2=zone_.Position.Z+zone_.Size.Z/2,zone_.Position.Z-zone_.Size.Z/2 local X=zone_.Position.X
			local base,walk={},{} for i,m in rivals do base[i]=m:GetPivot() end
			-- they run one lap of the track round the course, at a proper running pace
			local TCX,TR,TZN,TZS=2200,22.8,-480,-664 local TL1=TZN-TZS local TLEN=2*TL1+2*math.pi*TR
			local function TRACK(u,i,y) local s=math.clamp(u,0,1)*TLEN local rr=TR+(i-2)*1.6
				if s<TL1 then return Vector3.new(TCX-rr,y,TZN-s),Vector3.new(0,0,-1) end s-=TL1
				if s<math.pi*TR then local a=s/TR return Vector3.new(TCX-rr*math.cos(a),y,TZS-rr*math.sin(a)),Vector3.new(math.sin(a),0,-math.cos(a)) end s-=math.pi*TR
				if s<TL1 then return Vector3.new(TCX+rr,y,TZS+s),Vector3.new(0,0,1) end s-=TL1
				local a=s/TR return Vector3.new(TCX+rr*math.cos(a),y,TZN+rr*math.sin(a)),Vector3.new(-math.sin(a),0,math.cos(a)) end
			local tags={} for i,m in rivals do local bb=mkui("BillboardGui",{Size=UDim2.fromOffset(140,34),StudsOffsetWorldSpace=Vector3.new(0,4.4,0),AlwaysOnTop=true,MaxDistance=140,Enabled=false,Adornee=m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart",true)},gui) UI.title(bb,({"JOE","JYNXZI","SPEED"})[i],24,nil,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5)}) tags[i]=bb end
			local box=mkui("Frame",{AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,52),Size=UDim2.fromOffset(560,104),BackgroundTransparency=1,Visible=false},gui) fit(box,1150,.55,1.1)
			local clock=UI.title(box,"0.0",44,nil,{AnchorPoint=Vector2.new(.5,0),Position=UDim2.fromScale(.5,0)}) local yell=UI.type(box,"",18,{AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,78)})
			local bar=corner(mkui("Frame",{AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,60),Size=UDim2.fromOffset(420,6),BackgroundColor3=Color3.new(1,1,1),BackgroundTransparency=.35,BorderSizePixel=0},box),3) local dots={} for i,c in {GA(224,74,60),GA(224,74,60),GA(224,74,60),GA(255,214,96)} do dots[i]=corner(mkui("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(0,.5),Size=UDim2.fromOffset(i==4 and 22 or 15,i==4 and 22 or 15),BackgroundColor3=c,BorderSizePixel=0,ZIndex=i},bar),11) mkui("UIStroke",{Thickness=2,Color=GA(27,34,66)},dots[i]) end
			for i,n in {"JOE","JYNXZI","SPEED","YOU"} do UI.type(dots[i],n,i==4 and 16 or 13,{AnchorPoint=Vector2.new(.5,i==4 and 0 or 1),Position=i==4 and UDim2.new(.5,0,1,3) or UDim2.new(.5,0,0,-3),TextColor3=i==4 and GA(255,214,96) or Color3.new(1,1,1),ZIndex=6}) end
			local YELL={"MOVE! MOVE! MY GRANDMOTHER IS FASTER AND SHE'S A STATUE!","THEY'RE ON THE ROAD AND THEY'RE STILL BEATING YOU!","PICK YOUR FEET UP! THAT MUD IS NOT YOUR FRIEND!","DO YOU THINK JUPITER WAITS? IT DOES NOT WAIT!","HANDS! USE YOUR HANDS! THAT'S WHAT THE BARS ARE FOR!","I HAVE SEEN FURNITURE MOVE QUICKER!","IF YOU'VE GOT BREATH TO CRY YOU'VE GOT BREATH TO RUN!"} local yn,nextY=0,0
			local on,t0=false,0 local function home() on=false box.Visible=false for i,m in rivals do if walk[i] then walk[i]:Stop(.1) end m:PivotTo(base[i]) end end
			Run.Heartbeat:Connect(function(dt) local st16=stage()==16 and not inMenu() for _,t in tags do if t.Enabled~=st16 then t.Enabled=st16 end end local _,_,r=parts() if not r then return end local p=r.Position local ins=inBox(zone_,p)
				if not on then if ins and stage()==16 and not busy and not inMenu() and p.Z<z1-1 then on=true t0=os.clock() at_={0,0,0} box.Visible=true yn+=1 yell.Text=YELL[(yn-1)%#YELL+1] nextY=t0+6 for i,m in rivals do walk[i]=walk[i] or animate(m,"http://www.roblox.com/asset/?id=507767714") if walk[i] then walk[i]:Play(.1,1,1.45) end end end return end
				if inMenu() or p.Z>z1+3 then home() return end
				if stage()>=17 then on=false lost=0 yell.Text="HMPH. ACCEPTABLE. NOW GET DOWN IN THAT DIRT!" clock.Text=("%.1f"):format(os.clock()-t0) if sgt then say(sgt.Head,"HMPH. ACCEPTABLE.",4) end task.delay(3.4,function() if not on then home() end end) return end
				local t=os.clock()-t0 local left=LIMIT-t local me_=math.clamp((z1-p.Z)/(z1-z2),0,1) local lead=me_-at_[1] clock.Text=("%.1f"):format(t) clock.TextColor3=lead<0 and GA(255,110,90) or Color3.new(1,1,1)
				if os.clock()>nextY then nextY=os.clock()+6 yn+=1 yell.Text=at_[1]>.84 and "THEY CAN SEE THE FINISH! CAN YOU?!" or YELL[(yn-1)%#YELL+1] if sgt and (sgt.Head.Position-p).Magnitude<70 then say(sgt.Head,"MOVE!",1.6) end end
				for i,m in rivals do local k=me_-at_[i] local pace=(k<-.22 and .86 or 1)*(1-math.min(.24,math.max(0,lost-1)*.06))+math.sin(t*.9+i*2)*.06 at_[i]=math.min(1,at_[i]+dt*pace/TIME[i]) local u=at_[i] dots[i].Position=UDim2.fromScale(u,.5) local tp,td=TRACK(u,i,base[i].Position.Y) m:PivotTo(CFrame.lookAt(tp,tp+td)) end dots[4].Position=UDim2.fromScale(math.clamp((z1-p.Z)/(z1-z2),0,1),.5)
				if (left<=0 or at_[1]>=1) and not busy then yell.Text="TOO SLOW! BACK TO THE START!" lost+=1 chips({"TOO SLOW","Beat them to the wire"},4) home() task.spawn(reset) end end)
		end
	end
	------------------------------------------------ the jet: stick and rudder through sixteen rings, four misses and you walk
	do local jet=Tags:GetTagged("FlightJet")[1]
		if jet then local flying=false local FL=require(RS:WaitForChild("Flight")) local ORG=Vector3.new(2200,0,-460) local GROUND=4.6 local MISS=4
			local COURSE={{-943,100,-367,32},{-1257,119,-619,32},{-1351,137,-1012,32},{-1205,133,-1390,32},{-885,120,-1644,32},{-499,123,-1777,32},{-90,164,-1808,32},{313,188,-1738,32},{683,203,-1560,32},{986,211,-1285,32},{1187,213,-928,32},{1219,208,-525,32},{963,196,-219,32},{562,165,-220,32},{230,96,-303,32},{-190,52,-312,32}}
			-- ground height out in the far country, read from the same numbers it was modelled with
			local FAR={} do local info=RS:FindFirstChild("MeshInfo") info=info and require(info) for _,q in info and info.FAR or {} do local h={} for n in q[5]:gmatch("%-?%d+") do h[#h+1]=tonumber(n) end FAR[#FAR+1]={q[1],q[2],q[3],q[4],h} end end
			local function ground(x,z) for _,q in FAR do if x>=q[1] and x<q[2] and z>=q[3] and z<q[4] then local u,v=(x-q[1])/(q[2]-q[1])*22,(z-q[3])/(q[4]-q[3])*22 local i,j=math.floor(u),math.floor(v) local a,b,h=u-i,v-j,q[5] local k=j*23+i+1 return (h[k]*(1-a)+h[k+1]*a)*(1-b)+(h[k+23]*(1-a)+h[k+24]*a)*b end end return -50 end
			local function ring(c,dir,r,col) local m=Instance.new("Model") local cf=CFrame.lookAt(c,c+dir) for i=0,23 do local a=i/24*2*math.pi local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false p.Material=Enum.Material.Neon p.Color=col p.Size=Vector3.new(r*.268,2.4,2.4) p.CFrame=cf*CFrame.Angles(0,0,a)*CFrame.new(0,r,0) p.Parent=m end m.Parent=workspace return m end
			local GOLD,DIM,GOOD,BAD,HUD=GA(255,196,84),GA(120,150,210),GA(110,230,140),GA(230,80,70),GA(140,255,170)
			local function sfx(id,v,o) local s=mkui("Sound",{SoundId="rbxassetid://"..id,Volume=v},game:GetService("SoundService")) for k,x in o or {} do s[k]=x end return s end
			local sGun,sPop=sfx(104001776755696,.22),sfx(82046954033195,.22) local sRing,sBurn,sBoom=sfx(133363036718624,.35),sfx(133270510079841,.5),sfx(82046954033195,.6) local sJet=sfx(77271488206725,0,{Looped=true})
			function ACT.flight(q)
				if flying or busy then return end local c,h,r=parts() if not r then return end flying=true frozen=true hold=nil slideT=0 r.Anchored=true
				Tween:Create(black,TweenInfo.new(.35),{BackgroundTransparency=0}):Play() task.wait(.4)
				local rings={} for i,k in COURSE do local p=ORG+Vector3.new(k[1],k[2],k[3]) local a=i>1 and ORG+Vector3.new(COURSE[i-1][1],COURSE[i-1][2],COURSE[i-1][3]) or ORG+Vector3.new(-270,60,-312) local b=COURSE[i+1] and ORG+Vector3.new(COURSE[i+1][1],COURSE[i+1][2],COURSE[i+1][3]) or p+Vector3.new(-100,-8,0) local d=(b-a).Unit rings[i]={m=ring(p,d,k[4],i==1 and GOLD or DIM),p=p,d=d,r=k[4]} end
				local function paint(i,col) for _,p in rings[i].m:GetChildren() do p.Color=col end end
				for _,d in jet:GetDescendants() do if d:IsA("BasePart") then d.LocalTransparencyModifier=1 end end
				-- walls you cannot see are for people on foot: the sky above them is open
				local ghosts={} for _,d in school:GetDescendants() do if d:IsA("BasePart") and d.CanCollide and d.Transparency>.98 then ghosts[#ghosts+1]=d end end
				-- things to shoot at, if you feel like it: weather balloons beside the course and three old drones that will not land
				local marks_,shots,kills,nextShot,side_={},{},0,0,1 local TG=Instance.new("Folder") TG.Name="Targets" TG.Parent=workspace
				local function bitOf(size,col,mat,shape) local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false p.Size=size p.Color=col p.Material=mat or Enum.Material.SmoothPlastic if shape then p.Shape=shape end p.TopSurface=0 p.BottomSurface=0 p.Parent=TG return p end
				for i=1,#COURSE-2 do local a,b=ORG+Vector3.new(COURSE[i][1],COURSE[i][2],COURSE[i][3]),ORG+Vector3.new(COURSE[i+1][1],COURSE[i+1][2],COURSE[i+1][3]) local d=(b-a).Unit local sd=Vector3.new(-d.Z,0,d.X)*(i%2==0 and 1 or -1) local p=a:Lerp(b,.5)+sd*(17+i%3*6)+Vector3.new(0,(i%4-1.5)*6,0) local c_=({GA(226,72,58),GA(246,201,78),GA(240,238,230),GA(88,160,220)})[i%4+1]
					local ps={{bitOf(Vector3.new(15,15,15),c_,nil,Enum.PartType.Ball),CFrame.new()},{bitOf(Vector3.new(2.4,2.4,2.4),GA(60,62,68)),CFrame.new(0,-15,0)},{bitOf(Vector3.new(.2,7,.2),GA(230,228,220)),CFrame.new(0,-11,0)},{bitOf(Vector3.new(15.1,1.6,15.1),GA(27,34,66),nil,Enum.PartType.Ball),CFrame.new(0,0,0)}} ps[4][1]:Destroy() ps[4]=nil marks_[#marks_+1]={p=p,r=13,ps=ps,col=c_,n=i} end
				local src=RS.Assets:FindFirstChild("Drone") for i,q in {{4,120,1},{8,150,-1},{11,130,1}} do local c_=COURSE[q[1]] if src then local p=src:Clone() p.Size*=8 p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.Parent=TG marks_[#marks_+1]={c=ORG+Vector3.new(c_[1],c_[2]+26,c_[3]),R=q[2],w=q[3]*.62,p=Vector3.zero,r=13,ps={{p,CFrame.Angles(0,math.pi,0)}},col=GA(255,150,60),n=i} end end
				-- your own aircraft: body, glass, two flames, wing-tip vapour
				local JM=FL.mesh("Raptor",9.2,workspace) local body=JM.p for _,d in JM.p:GetDescendants() do if d:IsA("BasePart") and d.Name:find("glass") then d.Transparency=.5 end end local PI_=FL.pilot(workspace,.74) local flames={FL.plume(workspace,1.35),FL.plume(workspace,1.35)} local nz={} for _,s_ in {-1,1} do for j,q in {{1.1,2.1,Enum.Material.Metal,GA(52,55,60),26.45},{.5,2.35,Enum.Material.Metal,GA(78,82,88),25.95},{.08,1.55,Enum.Material.Neon,GA(255,150,70),26.98}} do local n_=Instance.new("Part") n_.Name="Engine nozzle" n_.Shape=Enum.PartType.Cylinder n_.Size=Vector3.new(q[1],q[2],q[2]) n_.Material=q[3] n_.Color=q[4] n_.CanCollide=false n_.CanQuery=false n_.CanTouch=false n_.Massless=true n_.CastShadow=false local w_=Instance.new("Weld") w_.Part0=body w_.Part1=n_ w_.C0=JM.rel:Inverse()*CFrame.new(s_*3,.45,q[5])*CFrame.Angles(0,math.pi/2,0) w_.Parent=n_ n_.Parent=body nz[#nz+1]=n_ end end
				local rel=JM.rel:Inverse() local trails={} for _,s in {-1,1} do local a0=mkui("Attachment",{CFrame=rel*CFrame.new(s*20,.7,12)},body) local a1=mkui("Attachment",{CFrame=rel*CFrame.new(s*19.4,.7,12)},body) trails[#trails+1]=mkui("Trail",{Attachment0=a0,Attachment1=a1,Lifetime=.9,Transparency=NumberSequence.new(.35,1),Color=ColorSequence.new(Color3.new(1,1,1)),LightInfluence=.6,FaceCamera=true,Enabled=false},body) end
				sJet.TimePosition=0 sJet.Volume=0 sJet:Play()
				local ov=mkui("ScreenGui",{Name="Flight",IgnoreGuiInset=true,DisplayOrder=55,ResetOnSpawn=false},gui.Parent) local sc=math.clamp(cam.ViewportSize.X/1100,.55,1.35)
				local top=mkui("Frame",{AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,54),Size=UDim2.fromOffset(430,52),BackgroundTransparency=1},ov) mkui("UIScale",{Scale=sc},top) local txt=UI.title(top,"",34,nil,{AnchorPoint=Vector2.new(.5,0),Position=UDim2.fromScale(.5,0)}) local txt2=UI.type(top,"",18,{AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,42)})
				local touchS,touchG=false,false local function touchS_(v) touchS=v end local function touchG_(v) touchG=v end local tip=mkui("Frame",{AnchorPoint=Vector2.new(.5,1),Position=UDim2.new(.5,0,1,-36),Size=UDim2.fromOffset(10,40),BackgroundTransparency=1},ov) mkui("UIScale",{Scale=sc},tip) do local k=UIS.KeyboardEnabled and UI.keys(tip,{"S","Pull up","W","Push down","A + D","Turn","SHIFT","Burner","SPACE","Slow","CLICK","Gun"},38) or UI.type(tip,"Pull the stick back to climb, push it forward to dive",20) k.AnchorPoint=Vector2.new(.5,0) k.Position=UDim2.fromScale(.5,0) end
				if UIS.TouchEnabled and not UIS.KeyboardEnabled then for k,n in {"GUN","SLOW"} do local b=corner(mkui("TextButton",{AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-30-(k-1)*96,1,-150),Size=UDim2.fromOffset(84,84),BackgroundColor3=GA(16,18,24),BackgroundTransparency=.35,Text=n,Font=Enum.Font.GothamBlack,TextSize=20,TextColor3=Color3.new(1,1,1)},ov),42) b.InputBegan:Connect(function() if k==1 then touchG_(true) else touchS_(true) end end) b.InputEnded:Connect(function() if k==1 then touchG_(false) else touchS_(false) end end) end end
				-- head-up display: pitch ladder, speed, height, heading
				local hud=mkui("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.46),Size=UDim2.fromOffset(360,300),BackgroundTransparency=1,ClipsDescendants=false},ov) mkui("UIScale",{Scale=sc},hud) local lad=mkui("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(1,1),BackgroundTransparency=1},hud) local rungs={}
				for k=-6,6 do local f=mkui("Frame",{AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(k==0 and 330 or 170,22),BackgroundTransparency=1},lad) for _,s in {-1,1} do mkui("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(.5,s*(k==0 and 110 or 58),.5,0),Size=UDim2.fromOffset(k==0 and 110 or 44,2),BackgroundColor3=HUD,BorderSizePixel=0,BackgroundTransparency=k<0 and .5 or .15},f) end if k~=0 then mkui("TextLabel",{AnchorPoint=Vector2.new(0,.5),Position=UDim2.new(.5,84,.5,0),Size=UDim2.fromOffset(34,16),BackgroundTransparency=1,Font=Enum.Font.Code,TextSize=15,TextColor3=HUD,Text=tostring(k*10),TextXAlignment=0},f) end rungs[k]=f end
				for _,s in {-1,1} do mkui("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(.5,s*15,.5,0),Size=UDim2.fromOffset(14,3),BackgroundColor3=HUD,BorderSizePixel=0},hud) end local dot_=corner(mkui("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(10,10),BackgroundTransparency=1},hud),5) mkui("UIStroke",{Thickness=2,Color=HUD},dot_)
				local function read(x,ax) return mkui("TextLabel",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(.5,x,.5,0),Size=UDim2.fromOffset(120,46),BackgroundTransparency=1,Font=Enum.Font.RobotoMono,TextSize=22,TextColor3=HUD,TextStrokeColor3=GA(6,30,20),TextStrokeTransparency=.25,Text="",TextXAlignment=ax},hud) end local tS,tA=read(-240,1),read(240,0) local tH=mkui("TextLabel",{AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,-34),Size=UDim2.fromOffset(120,24),BackgroundTransparency=1,Font=Enum.Font.RobotoMono,TextSize=22,TextColor3=HUD,TextStrokeColor3=GA(6,30,20),TextStrokeTransparency=.25,Text=""},hud) local warn=mkui("TextLabel",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(.5,0,.5,92),Size=UDim2.fromOffset(340,40),BackgroundTransparency=1,Font=Enum.Font.GothamBlack,TextSize=30,TextColor3=BAD,TextStrokeTransparency=.5,Text=""},hud)
				local mark=mkui("TextLabel",{AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(60,60),BackgroundTransparency=1,Font=Enum.Font.GothamBlack,TextSize=40,TextColor3=GOLD,TextStrokeTransparency=.4,Text="▼"},ov)
				local pos,yaw,pitch,roll,spd,vy,vp,camCF local function restart(k) if k<1 then pos,yaw,pitch,spd=ORG+Vector3.new(-270,GROUND,-312),math.pi/2,0,10 else local g=rings[k] local f=rings[k+1] and (rings[k+1].p-g.p).Unit or g.d pos,yaw,pitch,spd=g.p,math.atan2(-f.X,-f.Z),math.asin(f.Y),130 end roll,vy,vp,camCF=0,0,0,nil end restart(0)
				local down_=false local i,miss,done=1,0,nil local shake,burn,lift=0,0,0 local tStart=os.clock() local grace=os.clock()+3 local boom=false
				local controls pcall(function() controls=require(player.PlayerScripts:WaitForChild("PlayerModule",2)):GetControls() end)
				cam.CameraType=Enum.CameraType.Scriptable task.delay(.1,function() Tween:Create(black,TweenInfo.new(.5),{BackgroundTransparency=1}):Play() end) sBurn:Play()
				local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Exclude table.insert(ghosts,body) table.insert(ghosts,c) table.insert(ghosts,TG) rp.FilterDescendantsInstances=ghosts local land rp.RespectCanCollide=true
				Run:BindToRenderStep("Flight",Enum.RenderPriority.Camera.Value+30,function(dt) if boom then return end dt=math.min(dt,.05) local vs=cam.ViewportSize local ix,iy=0,0 local RWZ=ORG.Z-312
					-- keys only. pulling back (S) lifts the nose, pushing forward (W) drops it, like the real thing
					local mv=controls and controls:GetMoveVector() or Vector3.zero if math.abs(mv.X)>.1 then ix=mv.X end if math.abs(mv.Z)>.1 then iy=mv.Z end local fast=UIS:IsKeyDown(Enum.KeyCode.LeftShift) or UIS:IsKeyDown(Enum.KeyCode.ButtonR2)
					local brk=(UIS:IsKeyDown(Enum.KeyCode.Space) or UIS:IsKeyDown(Enum.KeyCode.ButtonL2) or touchS) and not fast local n=rings[math.min(i,#rings)] local l=CFrame.new(pos)*CFrame.Angles(0,yaw,0) l=l:PointToObjectSpace(n.p) local ea,ep=math.atan2(l.X,-l.Z),math.atan2(l.Y,Vector3.new(l.X,0,l.Z).Magnitude)-pitch
					if player:GetAttribute("AutoG") then ix=math.abs(ea+vy*.35)<.1 and 0 or math.sign(ea+vy*.35) iy=math.abs(ep-vp*.35)<.08 and 0 or math.sign(ep-vp*.35) end
					-- a light hand on the stick: a quarter of the way towards the ring, and never against you
					if l.Z<0 then local ax,ay=math.clamp(ea*1.5,-1,1)*.25,math.clamp(ep*1.5,-1,1)*.25 if ax*ix>=0 then ix=math.clamp(ix+ax,-1,1) end if ay*iy>=0 and (pos.Y>GROUND+2 or iy>0) then iy=math.clamp(iy+ay,-1,1) end end
					if land then ix,iy,fast=0,0,false end burn+=((fast and 1 or 0)-burn)*math.min(1,dt*4) if not land then spd+=((brk and pos.Y>GROUND+2 and 92 or 150+burn*60)-spd)*math.min(1,dt*(brk and 1.5 or .8)) end local grip=math.clamp((spd-60)/(brk and 26 or 50),0,1)
					vy+=(-ix*(brk and 1.25 or .95)*grip-vy)*math.min(1,dt*3.5) vp+=(iy*(brk and .95 or .75)*grip-vp)*math.min(1,dt*3.5) yaw+=vy*dt pitch=math.clamp(pitch+vp*dt,-1.1,1.1)
					if land then local want_=math.pi/2-math.clamp((pos.Z-RWZ)*.02,-.5,.5) local dy=(want_-yaw+math.pi)%(2*math.pi)-math.pi yaw+=dy*math.min(1,dt*2.4) vy=dy*.8 vp=0 local hh=pos.Y-GROUND
						-- she always touches down on the numbers and always stops before the far end, however fast you came in
						local tdx=ORG.X-440 local room=pos.X-(ORG.X-880) if hh>.05 then local run=math.max(40,pos.X-tdx) local gs=hh>6 and -math.atan2(hh,run) or -.05 pitch+=(math.clamp(gs,-.55,.05)-pitch)*math.min(1,dt*5) spd+=(88-spd)*math.min(1,dt*2.2) else if not down_ then down_=true shake=.7 sRing.PlaybackSpeed=.5 sRing:Play() for _,s in {-1,1} do burst((CFrame.new(pos)*CFrame.Angles(0,yaw,0)*CFrame.new(s*5,-GROUND+.4,4)).Position,GA(214,214,220)) end end pitch=0 pos=Vector3.new(pos.X,pos.Y,pos.Z+(RWZ-pos.Z)*math.min(1,dt*.8)) spd=math.max(0,spd-math.max(26,spd*spd/(2*math.max(20,room)))*dt) end end roll+=(vy*1.05-roll)*math.min(1,dt*4)
					local rot=CFrame.Angles(0,yaw,0)*CFrame.Angles(pitch,0,0) local step=rot.LookVector*spd*dt local old=pos pos+=step local onway=math.abs(pos.Z-(ORG.Z-312))<27 and pos.X>ORG.X-950 and pos.X<ORG.X-60 if onway and pos.Y<GROUND then pos=Vector3.new(pos.X,GROUND,pos.Z) pitch=math.max(pitch,0) end if pos.Y>460 then pos=Vector3.new(pos.X,460,pos.Z) pitch=math.min(pitch,0) end
					if pos.Y<GROUND+1 then roll*=.8 elseif lift==0 then lift=os.clock() end
					local cf=CFrame.new(pos)*rot*CFrame.Angles(0,0,roll) JM.put(cf) PI_.put(cf*CFrame.new(0,2.5,-12.2)) for i_,q in flames do q.put(cf*CFrame.new(i_==1 and -3 or 3,.45,27.05)) q.set(.45+.4*math.clamp(spd/150,0,1)+burn*.75,burn,24) end
					-- gun: two streams that meet well ahead, and a little help if you are nearly on it
					if not land and os.clock()>nextShot and grip>.75 and (UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or touchG or UIS:IsKeyDown(Enum.KeyCode.F) or UIS:IsKeyDown(Enum.KeyCode.ButtonR1)) then nextShot=os.clock()+.07 side_=-side_ local o=(cf*CFrame.new(side_*3.4,.6,-12)).Position local aim=pos+rot.LookVector*700 local bd=.21 for _,m in marks_ do if not m.dead then local dv=m.p-pos local L=dv.Magnitude local a=math.acos(math.clamp(dv.Unit:Dot(rot.LookVector),-1,1)) if L<900 and a<bd then bd=a aim=m.p+(m.v or Vector3.zero)*(L/1100) end end end local p=bitOf(Vector3.new(.5,.5,13),GA(255,206,110),Enum.Material.Neon) shots[#shots+1]={p=p,o=o,v=(aim-o).Unit*1100,t=0} sGun.PlaybackSpeed=.8+rng:NextNumber()*.08 sGun:Play() shake=math.max(shake,.1) end
					for i_=#shots,1,-1 do local b=shots[i_] local old_=b.o b.o+=b.v*dt b.t+=dt b.p.CFrame=CFrame.lookAt(b.o,b.o+b.v) local gone=b.t>1.1 for _,m in marks_ do if not m.dead and not gone then local ab=b.o-old_ local k=math.clamp((m.p-old_):Dot(ab)/ab:Dot(ab),0,1) if (old_+ab*k-m.p).Magnitude<m.r then gone=true m.dead=true kills+=1 burst(m.p,m.col) mkui("Explosion",{BlastPressure=0,BlastRadius=0,Position=m.p},workspace) for _,k_ in m.ps do k_[1].Transparency=1 end sPop.PlaybackSpeed=1.2+rng:NextNumber()*.3 sPop:Play() end end end if gone then b.p:Destroy() table.remove(shots,i_) end end
					do local t=os.clock() for _,m in marks_ do if not m.dead then if m.c then local a=t*m.w+m.n*2 m.p=m.c+Vector3.new(math.cos(a)*m.R,math.sin(a*2)*12,math.sin(a)*m.R) m.v=Vector3.new(-math.sin(a),0,math.cos(a))*m.R*m.w local cf_=CFrame.lookAt(m.p,m.p+m.v)*CFrame.Angles(0,0,m.w>0 and -.5 or .5) m.ps[1][1].CFrame=cf_*m.ps[1][2] else if not m.b then m.b=m.p end m.p=m.b+Vector3.new(0,math.sin(t*.6+m.n)*3,0) for _,k_ in m.ps do k_[1].CFrame=CFrame.new(m.p)*k_[2] end end end end end
					for _,t in trails do t.Enabled=math.abs(vy)>.55 or vp>.4 end
					local want_=CFrame.new(pos-rot.LookVector*(47+spd*.05)+Vector3.new(0,12,0)) want_=CFrame.lookAt(want_.Position,pos+rot.LookVector*80)*CFrame.Angles(0,0,roll*.3) camCF=camCF and camCF:Lerp(want_,math.min(1,dt*7)) or want_ shake=math.max(burn*.12,shake-dt*2) cam.CFrame=camCF*CFrame.Angles(rng:NextNumber(-shake,shake)*.02,rng:NextNumber(-shake,shake)*.02,0) cam.FieldOfView=70+spd*.06
					sJet.Volume=math.min(.34,sJet.Volume+dt*.3)*(burn>.5 and 1 or .97) sJet.PlaybackSpeed=.78+spd/640+burn*.1
					-- instruments
					lad.Rotation=-math.deg(roll) for k,f in rungs do local y=(math.deg(pitch)-k*10)*7 f.Position=UDim2.new(.5,0,.5,y) f.Visible=math.abs(y)<130 end tS.Text=("%d KT"):format(spd*2.6) tA.Text=("%d FT"):format(math.max(0,pos.Y-GROUND)*12) tH.Text=("%03d°"):format((-math.deg(yaw))%360)
					local gy=ground(pos.X,pos.Z) local ahead=pos+rot.LookVector*spd*1.6 local low=not land and os.clock()>grace and (ahead.Y<ground(ahead.X,ahead.Z)+14 or (not onway and workspace:Raycast(pos,rot.LookVector*spd*1.4,rp)~=nil)) warn.Text=low and (os.clock()*6%2<1.2 and "PULL UP" or "") or ""
					local a,b=(old-n.p):Dot(n.d),(pos-n.p):Dot(n.d) if not land and a<0 and b>=0 then local x=old:Lerp(pos,a/(a-b))-n.p if x.Magnitude<n.r+4 then paint(i,GOOD) shake=.25 sRing.PlaybackSpeed=1+i*.03 sRing:Play() elseif x.Magnitude<700 then paint(i,BAD) miss+=1 shake=.8 else a=1 end if a<0 then local m=n.m task.delay(.8,function() m:Destroy() end) i+=1 if rings[i] then paint(i,GOLD) end end end
					local n2=rings[i] if n2 then local v,on_=cam:WorldToViewportPoint(n2.p+Vector3.new(0,n2.r+8,0)) if on_ and v.X>40 and v.X<vs.X-40 and v.Y>40 and v.Y<vs.Y-40 then mark.Position=UDim2.fromOffset(v.X,v.Y) mark.Rotation=0 else local l_=cam.CFrame:PointToObjectSpace(n2.p) local d=Vector2.new(l_.X,-l_.Y) d=d.Magnitude>.1 and d.Unit or Vector2.new(1,0) mark.Position=UDim2.fromOffset(vs.X/2+d.X*vs.X*.4,vs.Y/2+d.Y*vs.Y*.36) mark.Rotation=math.deg(math.atan2(d.Y,d.X))-90 end end
					txt.Text=land and (down_ and "WELCOME BACK" or "BRINGING HER IN") or ("RING %d / %d"):format(math.min(i,#rings),#rings) txt2.Text=land and "" or (miss==0 and "" or miss.." of "..MISS.." misses")..(miss>0 and "      " or "")..("TARGETS %d / %d"):format(math.min(kills,math.min(3,#marks_)),math.min(3,#marks_))
					if lift>0 and os.clock()-lift>10 then tip.Position+=UDim2.fromOffset(0,dt*130) end
					if land then mark.Visible=false tip.Visible=false if spd<7 or os.clock()-land>12 then done="ok" end elseif i>#rings then if kills<math.min(3,#marks_) then done="targets" else land=os.clock() end elseif miss>=MISS then done="miss" elseif os.clock()>grace and (pos.Y<gy+3 or pos.Y<-12 or (not onway or pos.Y>GROUND+3) and workspace:Raycast(old,step+rot.LookVector*8,rp)) then boom=true elseif (pos-rings[i].p).Magnitude>2600 then boom=true elseif os.clock()-tStart>260 then done="miss" end end)
				while not done and not inMenu() do task.wait() if boom then -- punched out: back to the last ring you made, one miss lighter
					burst(pos,GA(255,160,70)) mkui("Explosion",{BlastPressure=0,BlastRadius=0,Position=pos},workspace) sBoom:Play() JM.hide(true) PI_.hide(true) for _,x in nz do x.LocalTransparencyModifier=1 end for _,q in flames do q.hide(true) end task.wait(.9) miss+=1 if miss>=MISS then done="crash" break end
					Tween:Create(black,TweenInfo.new(.25),{BackgroundTransparency=0}):Play() task.wait(.3) restart(i-1) JM.hide(false) PI_.hide(false) for _,x in nz do x.LocalTransparencyModifier=0 end for _,q in flames do q.hide(false) end for _,t in trails do t:Clear() end lift=0 grace=os.clock()+2.2 boom=false Tween:Create(black,TweenInfo.new(.3),{BackgroundTransparency=1}):Play() end end
				local how=done Run:UnbindFromRenderStep("Flight") Tween:Create(sJet,TweenInfo.new(.8),{Volume=0}):Play() task.delay(.9,function() if not flying then sJet:Stop() end end)
				Tween:Create(black,TweenInfo.new(.35),{BackgroundTransparency=0}):Play() task.wait(.4) for _,k in rings do k.m:Destroy() end TG:Destroy() JM.p:Destroy() PI_.gone() for _,q in flames do q.gone() end ov:Destroy() for _,d in jet:GetDescendants() do if d:IsA("BasePart") then d.LocalTransparencyModifier=0 end end
				c,h,r=parts() if r then r.Anchored=false end frozen=false flying=false if not inMenu() then cam.CameraType=Enum.CameraType.Custom cam.FieldOfView=70 if r then local at=how=="ok" and Vector3.new(0,3.2,-322) or Vector3.new(-54,3.2,-296) c:PivotTo(CFrame.new(ORG+at)) cam.CFrame=CFrame.lookAt(r.Position+Vector3.new(0,5,12),r.Position+Vector3.new(0,1.5,0)) end end Tween:Create(black,TweenInfo.new(.4),{BackgroundTransparency=1}):Play()
				if how=="ok" then player:SetAttribute("Wings",true) q:SetAttribute("Done",true) chips({"WINGS EARNED",kills>0 and ("%d of %d targets. The centrifuge door is open"):format(kills,#marks_) or "The centrifuge door is open"},6) elseif how then chips(how=="crash" and {"EJECTED","They have another jet. Just"} or how=="targets" and {"NOT ENOUGH HITS","Shoot at least 3 ground targets. Go again"} or {"WASHED OUT",MISS.." rings missed. Go again"},5) end
			end
		end
	end
	------------------------------------------------ centrifuge: strain on the beat or black out
	local arm=Tags:GetTagged("Centrifuge")[1]
	if arm then
		while not arm.PrimaryPart do task.wait() end local c0=CFrame.new(arm:GetAttribute("Center")) local rel={} for _,d in arm:GetDescendants() do if d:IsA("BasePart") then rel[#rel+1]={d,c0:ToObjectSpace(d.CFrame)} end end
		local toy,warnL,lampL={}, {}, nil local scr for _,q in rel do local n=q[1].Name if n:find("^Toy") then q.o=q[2] toy[#toy+1]=q elseif n=="Cabin warning" then warnL[q[1]:GetAttribute("N")]=q[1] elseif n=="Cabin lamp" then lampL=q[1] elseif n=="G screen" then scr=q[1] end end local TOP=CFrame.new(1.25,8.5,24.5)
		local sg=scr and mkui("SurfaceGui",{Face=Enum.NormalId.Back,SizingMode=Enum.SurfaceGuiSizingMode.FixedSize,CanvasSize=Vector2.new(540,340),LightInfluence=0},scr) local gBig,gSub,tr2={},nil,{} if sg then gBig=mkui("TextLabel",{BackgroundTransparency=1,Size=UDim2.fromOffset(330,170),Position=UDim2.fromOffset(16,4),Font=Enum.Font.Michroma,TextSize=96,TextColor3=GA(140,240,170),TextXAlignment=0,Text="1.0 g"},sg) gSub=mkui("TextLabel",{BackgroundTransparency=1,Size=UDim2.fromOffset(170,150),Position=UDim2.fromOffset(354,14),Font=Enum.Font.Code,TextSize=26,TextColor3=GA(140,240,170),TextXAlignment=1,TextYAlignment=0,Text=""},sg) for i=1,54 do tr2[i]=mkui("Frame",{BorderSizePixel=0,BackgroundColor3=GA(140,240,170),AnchorPoint=Vector2.new(0,.5),Position=UDim2.fromOffset((i-1)*10,250),Size=UDim2.fromOffset(9,4)},sg) end end local beat=0
		local function cabin(gs,dim,dt) beat+=dt*(1.1+gs*.22) local a=math.clamp((gs-1)*.15,0,1.2) for _,q in toy do q[2]=TOP*CFrame.Angles(-a+math.sin(os.clock()*2.1)*.06,0,math.sin(os.clock()*1.4)*.08+(gs>3 and rng:NextNumber(-.02,.02) or 0))*TOP:Inverse()*q.o end local hot=GA(140,240,170):Lerp(GA(255,96,70),math.clamp((gs-4)/4.5,0,1)) for i,l in warnL do local on=gs>1+i*1.25 l.Color=on and (i<3 and GA(96,214,128) or i<5 and GA(255,196,70) or (os.clock()*5%1<.6 and GA(255,70,50) or GA(80,24,20))) or GA(44,40,38) end if lampL then lampL.Color=GA(255,233,200):Lerp(GA(255,60,40),math.clamp(dim*1.2+(gs-6)*.08,0,1)) end if sg then gBig.Text=("%.1f g"):format(gs) gBig.TextColor3=hot gSub.TextColor3=hot gSub.Text=("PULSE\n%d\n%s"):format(72+gs*11+math.sin(os.clock())*3,dim>.6 and "TUNNEL VISION" or gs>6 and "STRAIN" or "STEADY") for i,f in tr2 do local u=(beat-(54-i)*.055)%1 local y=u<.06 and u/.06*.2 or u<.12 and .2-(u-.06)/.06*1.2 or u<.18 and -1+(u-.12)/.06*1.5 or u<.25 and .5-(u-.18)/.07*.5 or 0 f.Position=UDim2.fromOffset((i-1)*10,250+y*62) f.BackgroundColor3=hot end end end cabin(1,0,0)
		local ang,rate,riding=0,0,false local seat=CFrame.new(0,6.1,27.2) -- eyes, in the arm's own space
		local function setArm() local cf=c0*CFrame.Angles(0,ang,0) for _,q in rel do q[1].CFrame=cf*q[2] end end
		Run.PreSimulation:Connect(function(dt) if rate>.001 then ang=(ang+rate*dt)%(2*math.pi) setArm() end end)
		function ACT.gforce(q)
			if riding or busy then return end if not open("Wings") then chips({"WINGS FIRST","Fly the course, then come back"},4) return end local c,h,r=parts() if not r then return end riding=true frozen=true slideT=0 hold=nil r.Anchored=true
			local L=gui.Parent local ov=mkui("ScreenGui",{Name="GForce",IgnoreGuiInset=true,DisplayOrder=55,ResetOnSpawn=false},L)
			local vig={} for i=1,2 do vig[i]=mkui("Frame",{Size=UDim2.new(i==1 and .5 or 1,0,i==1 and 1 or .5,0),BackgroundColor3=Color3.new(),BorderSizePixel=0},ov) end vig[3]=mkui("Frame",{Size=UDim2.fromScale(.5,1),Position=UDim2.fromScale(.5,0),BackgroundColor3=Color3.new(),BorderSizePixel=0},ov) vig[4]=mkui("Frame",{Size=UDim2.fromScale(1,.5),Position=UDim2.fromScale(0,.5),BackgroundColor3=Color3.new(),BorderSizePixel=0},ov)
			for i,ro in {0,90,180,270} do mkui("UIGradient",{Rotation=ro,Transparency=NumberSequence.new(0,1)},vig[i]) end
			local box=mkui("Frame",{AnchorPoint=Vector2.new(.5,1),Position=UDim2.new(.5,0,1,-34),Size=UDim2.fromOffset(460,86),BackgroundTransparency=1},ov) fit(box,1000,.6,1.3)
			local msg=UI.type(box,"Tense up when the marker is in the green",19,{AnchorPoint=Vector2.new(.5,0),Position=UDim2.fromScale(.5,0)}) if UIS.KeyboardEnabled then local k=UI.key(box,"SPACE",34) k.AnchorPoint=Vector2.new(.5,0) k.Position=UDim2.new(.5,0,0,66) end
			local tr_=corner(mkui("Frame",{Position=UDim2.fromOffset(0,32),Size=UDim2.new(1,0,0,20),BackgroundColor3=GA(16,18,24),BackgroundTransparency=.25,BorderSizePixel=0},box),10) mkui("UIStroke",{Thickness=2,Color=Color3.new(1,1,1),Transparency=.2},tr_) local zone=corner(mkui("Frame",{BackgroundColor3=Color3.fromRGB(96,200,120),BorderSizePixel=0,Size=UDim2.fromScale(.24,1),Position=UDim2.fromScale(.38,0)},tr_),10) local mk_=corner(mkui("Frame",{BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,Size=UDim2.new(0,8,1,12),AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(0,.5)},tr_),4) mkui("UIStroke",{Thickness=2,Color=GA(27,34,66)},mk_)
			local hits,dim,ph_,done,gs=0,0,0,nil,1 local t0=os.clock() local last=-1 local cw=.24
			local function press() if done or os.clock()-t0<.15 or os.clock()-last<.22 then return end last=os.clock() local x=.5-.5*math.cos(ph_) if math.abs(x-zone.Position.X.Scale-cw/2)<cw/2+.015 then hits+=1 dim=math.max(0,dim-.2) zone.BackgroundColor3=Color3.fromRGB(190,255,200) cw=math.max(.11,.22-hits*.013) zone.Size=UDim2.fromScale(cw,1) zone.Position=UDim2.fromScale(rng:NextNumber(.08,.92-cw),0) else dim+=.17 zone.BackgroundColor3=Color3.fromRGB(230,90,74) end task.delay(.12,function() zone.BackgroundColor3=Color3.fromRGB(96,200,120) end) end
			local cn={UIS.InputBegan:Connect(function(i) if i.KeyCode==Enum.KeyCode.Space or i.KeyCode==Enum.KeyCode.ButtonA or i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then press() end end)}
			Run:BindToRenderStep("GForce",Enum.RenderPriority.Camera.Value+30,function(dt) local g=math.min(9,1+hits*.9) local tg=.5+hits*.42 rate+=(tg-rate)*math.min(1,dt*.9) ph_+=dt*(1.9+hits*.16) mk_.Position=UDim2.fromScale(.5-.5*math.cos(ph_),.5) gs+=(1+math.min(hits,9)*8/9-gs)*math.min(1,dt*2.6) if hits>=9 then gs=math.min(9,gs+dt*.5) end cabin(gs,dim,dt)
				if os.clock()-t0>2 then dim+=hits>=9 and 0 or dt*(.05+hits*.012) end for _,v in vig do v.BackgroundTransparency=1-math.clamp(dim,0,1) end
				local sh=hits*.006 cam.CameraType=Enum.CameraType.Scriptable cam.FieldOfView=70+hits*1.2 cam.CFrame=c0*CFrame.Angles(0,ang,0)*seat*CFrame.Angles(-.14+rng:NextNumber(-sh,sh),rng:NextNumber(-sh,sh),0)
				if hits>=9 and gs>=8.97 then done="ok" elseif dim>=1 then done="out" end end)
			while not done and not inMenu() do task.wait() if player:GetAttribute("AutoG") and math.abs(.5-.5*math.cos(ph_)-zone.Position.X.Scale-cw/2)<cw/3 then press() end end for _,x in cn do x:Disconnect() end
			msg.Text=done=="ok" and "Nine g. You held it." or "You blacked out. They're bringing you down." zone.Visible=false mk_.Visible=false
			Run:UnbindFromRenderStep("GForce") local t1=os.clock() while os.clock()-t1<1.6 do local dt=Run.RenderStepped:Wait() rate=math.max(0,rate-dt*2.6) gs+=(1-gs)*math.min(1,dt*2) cabin(gs,done=="ok" and 0 or 1,dt) cam.CFrame=c0*CFrame.Angles(0,ang,0)*seat*CFrame.Angles(-.14,0,0) end
			Tween:Create(black,TweenInfo.new(.3),{BackgroundTransparency=0}):Play() task.wait(.35) rate=0 ang=0 cabin(1,0,0) setArm() ov:Destroy() c,h,r=parts() if done=="ok" then player:SetAttribute("GOk",true) end
			if r then c:PivotTo(CFrame.new(c0.Position+(done=="ok" and Vector3.new(0,3.2,-35) or Vector3.new(9,3.2,35)))) r.Anchored=false r.AssemblyLinearVelocity=Vector3.zero end if not inMenu() then cam.CameraType=Enum.CameraType.Custom cam.FieldOfView=70 if r then cam.CFrame=CFrame.lookAt(r.Position+Vector3.new(0,5,11),r.Position+Vector3.new(0,1.5,0)) end end frozen=false riding=false Tween:Create(black,TweenInfo.new(.4),{BackgroundTransparency=1}):Play()
			if done=="ok" then hint("cleared",{"CLEARED","Through the door"},5) end
		end
	end
	------------------------------------------------ the observatory
	local function eachTag(t,f) for _,o in Tags:GetTagged(t) do f(o) end end
	local function about(list,p,axis,a) local t=CFrame.new(p)*CFrame.fromAxisAngle(axis,a)*CFrame.new(-p) for _,q in list do q[1].CFrame=t*q[2] end end
	local function still(m) local l={} for _,d in m:GetDescendants() do if d:IsA("BasePart") then l[#l+1]={d,d.CFrame,d.CanCollide} end end return l end
	-- The mount turns on the pier. Only the optics tilt about the brass bearings.
	-- Use the same azimuth for the roof and the mount, always from their saved poses.
	do
		local tel=Tags:GetTagged("Telescope")[1]
		local crank=Tags:GetTagged("DomeCrank")[1]
		if tel and crank then
			local at=tel:GetAttribute("Center")
			local pivot=tel.Trunnion.Position
			pivot=Vector3.new(at.X,pivot.Y,at.Z)
			local C,A=CFrame.new,CFrame.Angles
			local drive=still(crank)
			local wp,wax=crank.PrimaryPart.Position,crank.PrimaryPart.CFrame.RightVector
			local moving,home,poses={},{},{}
			local function add(part)
				local i=#moving+1
				moving[i]=part
				home[i]=C(pivot):ToObjectSpace(part.CFrame)
			end
			for _,p in tel.Parent:GetChildren() do
				if p.Name=="Dome panel" or p.Name=="Dome rib" or p.Name=="Slot rail" or p.Name=="Dome star" then add(p) end
			end
			for _,p in tel:GetChildren() do
				if p:IsA("BasePart") and (p.Name=="Turntable" or p.Name=="Trunnion" or p.Name=="Fork arm") then add(p) end
			end
			local fixed=#moving
			for _,p in tel:GetChildren() do
				if p:IsA("BasePart") and p.Name~="Turntable" and p.Name~="Trunnion" and p.Name~="Fork arm" then add(p) end
			end
			local lastX,lastY=0,0
			UI.slew=function(x,y)
				if x==lastX and y==lastY then return end
				lastX,lastY=x,y
				local yaw=C(pivot)*A(0,-math.rad(46)*x,0)
				-- The 39-degree home position gives 29..49 degrees of elevation.
				-- Even at the lower stop the objective clears the drum's upper rim.
				local tilt=yaw*A(-math.rad(10)*y,0,0)
				for i=1,#moving do poses[i]=(i<=fixed and yaw or tilt)*home[i] end
				workspace:BulkMoveTo(moving,poses,Enum.BulkMoveMode.FireCFrameChanged)
				about(drive,wp,wax,x*14+y*6)
			end
			task.spawn(function()
				while task.wait(.4) do
					if stage()==14 and not inMenu() and near(at,31) then
						hint("dome",{"FIND JUPITER","Step aside to the big wheel by the wall and turn it"},8)
						local hl=Instance.new("Highlight") hl.FillTransparency=1 hl.OutlineColor=Color3.fromRGB(255,214,96) hl.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop hl.Adornee=crank hl.Parent=crank
						local bb=Instance.new("BillboardGui") bb.Size=UDim2.fromOffset(220,96) bb.StudsOffsetWorldSpace=Vector3.new(0,4.6,0) bb.AlwaysOnTop=true bb.MaxDistance=80 bb.Adornee=crank.PrimaryPart bb.Parent=crank
						local tl=UI.title(bb,"TURN THE WHEEL",30,Color3.fromRGB(255,214,96),{AnchorPoint=Vector2.new(.5,0),Position=UDim2.fromScale(.5,0)}) local ar=UI.title(bb,"v",40,Color3.fromRGB(255,214,96),{AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,40)})
						task.spawn(function() while not player:GetAttribute("Dome") and stage()<=14 and not inMenu() do local k=.5+.5*math.sin(os.clock()*4) hl.OutlineTransparency=.6*k ar.Position=UDim2.new(.5,0,0,36+k*10) task.wait() end hl:Destroy() bb:Destroy() end)
						break
					end
				end
			end)
		end
	end

	local tick_=mkui("Sound",{SoundId="rbxasset://sounds/electronicpingshort.wav",Volume=.18},game:GetService("SoundService")) function UI.tick(p) tick_.PlaybackSpeed=p tick_:Play() end
	function ACT.domelever(q,part) local base=part.CFrame for i=1,10 do part.CFrame=base*CFrame.new(0,-.08*i,0) task.wait(.02) end UI.tick(.5) player:SetAttribute("Dome",true) q:SetAttribute("Done",true) chips({"DOOR OPEN","Back down to the floor"},4) task.delay(8,function() part.CFrame=base end) end
	-- find Jupiter: the real telescope turns while you turn the wheel, and the chart on the easel says where he is tonight
	local FIND do local R=Random.new() local s=R:NextNumber()<.5 and -1 or 1 local function line(x) return math.sin(x/34+1)*7-2 end local jx=s*R:NextNumber(25,38) local sx,mx=-s*R:NextNumber(26,38),s*R:NextNumber(8,14) FIND={J=Vector2.new(jx,line(jx)+R:NextNumber(-.8,.8)),Moon=Vector2.new(-s*R:NextNumber(12,18),R:NextNumber(10,15)),Saturn=Vector2.new(sx,line(sx)),Mars=Vector2.new(mx,line(mx)),line=line} end
	local function im(n) local a=RS:FindFirstChild("Assets") a=a and a:FindFirstChild("IM_"..n) return a and a.TextureID or "" end
	-- the same chart is drawn on paper in the dome and in the corner of the eyepiece
	local function drawChart(p,w,h,paper) local W,H_=46,24 local ink=paper and GA(60,48,40) or GA(150,170,220) local function at(v) return UDim2.fromScale(.5+v.X/W/2*.92,.5+v.Y/H_/2*.8) end for i=-2,2 do mkui("Frame",{BorderSizePixel=0,BackgroundColor3=ink,BackgroundTransparency=.75,Position=UDim2.fromScale(.5+i*.2,.06),Size=UDim2.new(0,1,.88,0)},p) if math.abs(i)<2 then mkui("Frame",{BorderSizePixel=0,BackgroundColor3=ink,BackgroundTransparency=.75,Position=UDim2.fromScale(.04,.5+i*.26),Size=UDim2.new(.92,0,0,1)},p) end end
		for x=-W,W,3 do mkui("Frame",{BorderSizePixel=0,BackgroundColor3=GA(222,150,50),AnchorPoint=Vector2.new(.5,.5),Position=at(Vector2.new(x,FIND.line(x))),Size=UDim2.fromOffset(h*.013,h*.013)},p) end
		for _,q in {{"Moon",.075,GA(200,198,190)},{"Saturn",.045,GA(214,180,120)},{"Mars",.035,GA(200,90,60)}} do corner(mkui("Frame",{AnchorPoint=Vector2.new(.5,.5),BorderSizePixel=0,BackgroundColor3=q[3],Position=at(FIND[q[1]]),Size=UDim2.fromOffset(h*q[2],h*q[2])},p),99) mkui("TextLabel",{AnchorPoint=Vector2.new(.5,0),BackgroundTransparency=1,Position=at(FIND[q[1]])+UDim2.fromOffset(0,h*.035),Size=UDim2.fromOffset(w*.2,h*.07),Font=Enum.Font.Garamond,TextScaled=true,TextColor3=ink,Text=q[1]},p) end
		local j=corner(mkui("Frame",{AnchorPoint=Vector2.new(.5,.5),BorderSizePixel=0,BackgroundColor3=GA(226,168,104),Position=at(FIND.J),Size=UDim2.fromOffset(h*.06,h*.06)},p),99) local o=corner(mkui("Frame",{AnchorPoint=Vector2.new(.5,.5),BackgroundTransparency=1,Position=at(FIND.J),Size=UDim2.fromOffset(h*.16,h*.16)},p),99) mkui("UIStroke",{Thickness=math.max(2,h*.009),Color=GA(214,50,40)},o) mkui("TextLabel",{AnchorPoint=Vector2.new(.5,1),BackgroundTransparency=1,Position=at(FIND.J)-UDim2.fromOffset(0,h*.09),Size=UDim2.fromOffset(w*.26,h*.10),Font=Enum.Font.GothamBlack,TextScaled=true,TextColor3=GA(214,50,40),Text="JUPITER"},p) return at end
	for _,p in Tags:GetTagged("FinderChart") do local g=mkui("SurfaceGui",{Face=Enum.NormalId.Back,SizingMode=Enum.SurfaceGuiSizingMode.FixedSize,CanvasSize=Vector2.new(840,600),LightInfluence=1,MaxDistance=90},p) local f=mkui("Frame",{Position=UDim2.fromOffset(20,84),Size=UDim2.fromOffset(800,420),BackgroundTransparency=1},g) drawChart(f,800,420,true) mkui("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(0,14),Size=UDim2.fromOffset(840,62),Font=Enum.Font.Garamond,TextScaled=true,TextColor3=GA(60,48,40),Text="Tonight's sky"},g) mkui("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(0,512),Size=UDim2.fromOffset(840,58),Font=Enum.Font.GothamBold,TextScaled=true,TextColor3=GA(160,40,32),Text=("Jupiter:  %d° %s,  %d° %s"):format(math.abs(FIND.J.X)+.5,FIND.J.X<0 and "left" or "right",math.abs(FIND.J.Y)+.5,FIND.J.Y<0 and "up" or "down")},g) end
	function ACT.eyepiece(q) local ov=mkui("ScreenGui",{Name="Eyepiece",ZIndexBehavior=Enum.ZIndexBehavior.Sibling,IgnoreGuiInset=true,DisplayOrder=56,ResetOnSpawn=false},gui.Parent) local bg=mkui("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1},ov) local D=math.min(cam.ViewportSize.X*.5,cam.ViewportSize.Y*.80) local CX=UDim2.new(1,-D*.5-D*.09,.5,0)
		local tel=Tags:GetTagged("Telescope")[1] local ta=tel and tel:GetAttribute("Center") or cam.CFrame.Position local tc=CFrame.lookAt(ta+Vector3.new(-11,10,26),ta+Vector3.new(11,16,-3)) cam.CameraType=Enum.CameraType.Scriptable cam.CFrame=tc cam.FieldOfView=74 local v=mkui("CanvasGroup",{AnchorPoint=Vector2.new(.5,.5),Position=CX,Size=UDim2.fromOffset(D,D),BackgroundColor3=GA(5,7,16),BorderSizePixel=0},bg) corner(v,D/2) do local mask=corner(mkui("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=CX,Size=UDim2.fromOffset(D,D),BackgroundTransparency=1,ZIndex=5},bg),D/2) mkui("UIStroke",{Thickness=D*.035,Color=GA(24,26,30)},mask) local rim=corner(mkui("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=CX,Size=UDim2.fromOffset(D,D),BackgroundTransparency=1,ZIndex=6},bg),D/2) mkui("UIStroke",{Thickness=D*.022,Color=GA(70,62,48)},rim) end
		local FOV=15 local px=D/FOV local R=Random.new() local W,H_=46,24 local function dotAt(x,y,s,c,tr) return {corner(mkui("Frame",{AnchorPoint=Vector2.new(.5,.5),BorderSizePixel=0,BackgroundColor3=c,BackgroundTransparency=tr or 0,Size=UDim2.fromOffset(s,s)},v),s/2),x,y} end
		local sky={} for i=1,900 do local m=R:NextNumber()^5 local x,y=R:NextNumber(-W-8,W+8),R:NextNumber(-H_-8,H_+8) if i%3==0 then y=y*.28+x*.32+6 end sky[i]=dotAt(x,y,2+m*5,i%6==0 and GA(255,206,160) or i%5==0 and GA(176,206,255) or GA(255,255,255),R:NextNumber(0,.5)*(1-m)) end
		local line=FIND.line for x=-W,W,1.6 do sky[#sky+1]=dotAt(x,line(x),2,GA(246,190,90),.55) end local J=FIND.J local function body(x,y,size,img) local s=size*px local f=mkui("Frame",{AnchorPoint=Vector2.new(.5,.5),BackgroundTransparency=1,Size=UDim2.fromOffset(s,s)},v) sky[#sky+1]={f,x,y} return f,s end
		do local f,s=body(J.X,J.Y,3.1) local pl=corner(mkui("ImageLabel",{BackgroundTransparency=1,Image="rbxassetid://120523852472532",ScaleType=Enum.ScaleType.Crop,Size=UDim2.fromScale(1,1)},f),s/2) mkui("UIGradient",{Rotation=-28,Color=ColorSequence.new(Color3.new(1,1,1),GA(120,110,120))},pl) for i,m in {{-2.6,5},{2.1,4},{3.3,6},{-1.7,4}} do sky[#sky+1]=dotAt(J.X+m[1],J.Y+m[1]*.12,m[2],GA(244,236,216)) end end
		local names={{J,nil}} local function decoy(x,y,size,col,text,fn) local f,s=body(x,y,size) corner(mkui("Frame",{Size=UDim2.fromScale(1,1),BackgroundColor3=col,BorderSizePixel=0},f),s/2) if fn then fn(f,s) end names[#names+1]={Vector2.new(x,y),text} end
		local function pic(n) return function(f) f:ClearAllChildren() mkui("ImageLabel",{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Image=im(n)},f) end end
		decoy(FIND.Moon.X,FIND.Moon.Y,8.5,GA(214,210,200),"The Moon. Bit obvious.",pic("Moon")) decoy(FIND.Saturn.X,FIND.Saturn.Y,5.4,GA(226,200,140),"Saturn. Right idea, wrong planet.",pic("Saturn")) decoy(FIND.Mars.X,FIND.Mars.Y,1.7,GA(224,104,62),"Mars. Keep going.",pic("Mars"))
		local cap=UI.type(bg,"",24,{ZIndex=8,AnchorPoint=Vector2.new(.5,1),Position=UDim2.new(1,-D*.59,1,-12)}) local keys=UIS.KeyboardEnabled and UI.keys(bg,{"W","A","S","D","Move the telescope","E","Leave"},32) if keys then keys.ZIndex=8 keys.AnchorPoint=Vector2.new(0,1) keys.Position=UDim2.new(0,24,1,-20) end
		-- the chart, with a box round the bit you are looking at
		local cw=math.clamp(cam.ViewportSize.X*.34,200,460) local ch_=cw*.53 local ch=corner(mkui("Frame",{AnchorPoint=Vector2.new(0,0),Position=UDim2.fromOffset(24,64),Size=UDim2.fromOffset(cw,ch_),BackgroundColor3=GA(20,27,58),BackgroundTransparency=.08,BorderSizePixel=0,ZIndex=8},bg),8) mkui("UIStroke",{Thickness=2,Color=GA(120,140,200)},ch) local chAt=drawChart(ch,cw,ch_,false) local box=mkui("Frame",{AnchorPoint=Vector2.new(.5,.5),BackgroundTransparency=1,Size=UDim2.fromScale(FOV/W/2*.92,FOV/H_/2*.8)},ch) mkui("UIStroke",{Thickness=2,Color=Color3.new(1,1,1)},box) UI.type(ch,"Put the box on the red ring",16,{AnchorPoint=Vector2.new(0,0),Position=UDim2.new(0,4,1,8),TextXAlignment=0})
		frozen=true local at,vel=Vector2.new(0,0),Vector2.zero local out=false local drag local held,found=0,false local t0=os.clock() local cn={UIS.InputBegan:Connect(function(i) if os.clock()-t0<.5 then return end if i.KeyCode==Enum.KeyCode.E or i.KeyCode==Enum.KeyCode.ButtonB then out=true elseif i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drag=Vector2.new(i.Position.X,i.Position.Y) end end),UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drag=nil end end),UIS.InputChanged:Connect(function(i) if drag and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then local p=Vector2.new(i.Position.X,i.Position.Y) at-=(p-drag)/px drag=p end end)}
		local controls pcall(function() controls=require(player.PlayerScripts:WaitForChild("PlayerModule",2)):GetControls() end) local hum_=mkui("Sound",{SoundId="rbxassetid://77271488206725",Volume=0,Looped=true,PlaybackSpeed=.42},ov) hum_:Play()
		while not out and not inMenu() do local dt=math.min(.05,Run.RenderStepped:Wait()) local mv=controls and controls:GetMoveVector() or Vector3.zero local want_=Vector2.new(mv.X,mv.Z)*(found and 0 or 17) vel+=(want_-vel)*math.min(1,dt*4) at+=vel*dt if found then at=at:Lerp(J,math.min(1,dt*3)) end at=Vector2.new(math.clamp(at.X,-W,W),math.clamp(at.Y,-H_,H_)) hum_.Volume=math.min(.12,vel.Magnitude*.01)
			if UI.slew then UI.slew(at.X/W,at.Y/H_) end for _,s in sky do local x,y=(s[2]-at.X)/FOV,(s[3]-at.Y)/FOV local on=math.abs(x)<.85 and math.abs(y)<.85 if s[1].Visible~=on then s[1].Visible=on end if on then s[1].Position=UDim2.fromScale(.5+x,.5+y) end end box.Position=chAt(at) cam.CameraType=Enum.CameraType.Scriptable cam.CFrame=CFrame.new(ta)*CFrame.Angles(0,-math.rad(at.X*.65),0)*CFrame.new(-ta)*tc
			local near_,nd=nil,2.4 for _,n in names do local d=(n[1]-at).Magnitude if d<nd then near_,nd=n,d end end if near_ and near_[2] then cap.Text=near_[2] held=0 elseif near_ then held+=dt cap.Text=found and "There you are." or "Hold it steady..." if held>1.1 and not found then found=os.clock() UI.tick(2) end else held=0 cap.Text="" end if found and os.clock()-found>3.2 then out=true end end
		for _,c in cn do c:Disconnect() end frozen=false ov:Destroy() if not inMenu() then cam.CameraType=Enum.CameraType.Custom cam.FieldOfView=70 end if found and UI.slew then UI.slew(J.X/W,J.Y/H_) end if found then player:SetAttribute("Dome",true) q:SetAttribute("Done",true) chips({"JUPITER","Found it. The exit is unlocked."},5) end end
	do local lit=false local was={} function ACT.stars(q) lit=not lit q.ActionText=lit and "Switch off" or "Switch on" UI.tick(lit and .8 or .6) eachTag("DomeLight",function(l) was[l]=was[l] or l.Brightness Tween:Create(l,TweenInfo.new(1),{Brightness=lit and was[l]*.12 or was[l]}):Play() end) eachTag("DomeStar",function(s) Tween:Create(s,TweenInfo.new(.6+rng:NextNumber()*1.6),{Transparency=lit and rng:NextNumber(0,.35) or 1}):Play() end) task.wait(1.2) end
		for _,q in Tags:GetTagged("Act") do if q:GetAttribute("Act")=="stars" then lit=true q.ActionText="Switch off" q.ObjectText="Star projector" eachTag("DomeLight",function(l) was[l]=l.Brightness l.Brightness=was[l]*.12 end) eachTag("DomeStar",function(s) s.Transparency=rng:NextNumber(0,.35) end) end end end
	------------------------------------------------ the career fair: things worth queueing for
	function ACT.wheel(q,part) local m=part.Parent local L=snapOf(m).still or still(m) snapOf(m).still=L local ax,p=part.CFrame.RightVector,part.Position local st=snapOf(m) local a=st.ang or 0 local v=rng:NextNumber(13,19) local last=0 while v>.16 do local dt=Run.RenderStepped:Wait() v*=math.exp(-dt*.62) v-=dt*.25 a+=v*dt about(L,p,ax,a) local k=math.floor(a/(math.pi/4)+.5) if k~=last then last=k UI.tick(1.9) end end st.ang=a%(2*math.pi)
		local n=math.round(-a/(math.pi/4))%8+1 local R_={{"A PEN","It nearly works"},{"A BIGGER PEN","It does not work"},{"A HAT","One size fits nobody"},{"NOTHING","Everybody else wins something"},{"A STICKER","It says MAYBE"},{"A ROCKET","The rest of it ships separately"},{"LUNCH","Yesterday's"},{"A GOOSE","He's in the car park. He knows your name"}} chips(R_[n],4) task.wait(1) end
	function ACT.toyrocket(q) local m=Tags:GetTagged("ToyRocket")[1] if not m then return end local L=still(m) local p0=m.PrimaryPart.Position for i=3,1,-1 do UI.tick(1) say(m.PrimaryPart,tostring(i),.8) task.wait(.7) end UI.tick(2) local at=mkui("Attachment",{},m.PrimaryPart) at.WorldPosition=p0-Vector3.new(0,1,0) local e=mkui("ParticleEmitter",{Texture="rbxasset://textures/particles/smoke_main.dds",Color=ColorSequence.new(GA(236,234,228)),Size=NumberSequence.new(.4,2),Transparency=NumberSequence.new(.3,1),Lifetime=NumberRange.new(.6,1.2),Speed=NumberRange.new(3,6),EmissionDirection=Enum.NormalId.Bottom,Rate=70,SpreadAngle=Vector2.new(20,20)},at)
		local y,v,t0=0,0,os.clock() local wob=0 while os.clock()-t0<8 do local dt=math.min(.05,Run.RenderStepped:Wait()) local t=os.clock()-t0 v+=(t<.9 and 34 or -30)*dt y+=v*dt if t>.9 then e.Enabled=false end if y>29 then y=29 v=-4 burst(p0+Vector3.new(0,29,0),GA(200,196,186)) UI.tick(.4) end if t>1 then wob+=dt*7 end if y<0 then break end for _,k in L do k[1].CFrame=CFrame.new(p0+Vector3.new(math.sin(wob)*.6*math.min(1,wob),y,0))*CFrame.Angles(0,wob,math.sin(wob*1.3)*.5)*CFrame.new(-p0)*k[2] end end for _,k in L do k[1].CFrame=k[2] end at:Destroy() task.wait(.4) end
	function ACT.photo(q,part) local c,h,r=parts() if not r then return end local at,face=part:GetAttribute("Pivot"),part:GetAttribute("Face") frozen=true r.Anchored=true c:PivotTo(CFrame.lookAt(Vector3.new(at.X,r.Position.Y,at.Z),Vector3.new(at.X,r.Position.Y,at.Z)+Vector3.new(face.X,0,face.Z))) cam.CameraType=Enum.CameraType.Scriptable cam.CFrame=CFrame.lookAt(part.Position+Vector3.new(at.X-part.Position.X,0,at.Z-part.Position.Z).Unit*1.6+Vector3.new(0,.7,0),at+Vector3.new(0,.6,0)) for i=3,1,-1 do UI.tick(1) task.wait(.45) end
		local fl=mkui("Frame",{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.new(1,1,1),BorderSizePixel=0,ZIndex=50},gui) UI.tick(2.4) local pol=mkui("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,1.4),Size=UDim2.fromOffset(250,300),Rotation=-5,BackgroundColor3=GA(250,248,240),BorderSizePixel=0},gui) mkui("UIScale",{Scale=math.clamp(cam.ViewportSize.Y/720,.7,1.4)},pol) local vp=mkui("ViewportFrame",{Position=UDim2.fromOffset(16,16),Size=UDim2.fromOffset(218,218),BackgroundColor3=GA(16,22,48),BorderSizePixel=0,LightColor=Color3.new(1,1,1),Ambient=GA(170,170,180)},pol) local disc=corner(mkui("Frame",{Position=UDim2.fromOffset(128,18),Size=UDim2.fromOffset(74,74),BackgroundColor3=GA(226,168,104),BorderSizePixel=0,ZIndex=0},vp),40)
		pcall(function() c.Archivable=true local k=c:Clone() for _,d in k:GetDescendants() do if d:IsA("LuaSourceContainer") or d:IsA("Sound") then d:Destroy() end end k.Parent=mkui("WorldModel",{},vp) local vc=mkui("Camera",{FieldOfView=34},vp) local hd=k:FindFirstChild("Head") vc.CFrame=CFrame.lookAt(hd.Position+hd.CFrame.LookVector*8+Vector3.new(.6,.2,0),hd.Position-Vector3.new(0,.5,0)) vp.CurrentCamera=vc end) mkui("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(0,240),Size=UDim2.new(1,0,0,48),Font=Enum.Font.IndieFlower,TextSize=27,TextColor3=GA(40,44,70),Text="going to Jupiter"},pol)
		Tween:Create(fl,TweenInfo.new(.6),{BackgroundTransparency=1}):Play() task.wait(.5) cam.CameraType=Enum.CameraType.Custom r.Anchored=false frozen=false Tween:Create(pol,TweenInfo.new(.5,Enum.EasingStyle.Back),{Position=UDim2.fromScale(.84,.62),Rotation=4}):Play() task.delay(4.6,function() Tween:Create(pol,TweenInfo.new(.4),{Position=UDim2.fromScale(.84,1.5)}):Play() task.wait(.5) pol:Destroy() fl:Destroy() end) end
	do local n=0 local R_={"ACCOUNTANT","GOOSE KEEPER","CARPET HEIR","LOUDER ACCOUNTANT","ASTRONAUT"} function ACT.career(q,part) local sc=Tags:GetTagged("CareerScreen")[1] local t=sc and sc:FindFirstChildWhichIsA("TextLabel",true) local B=Tags:GetTagged("CareerBulb") local old={} for i,b in B do old[i]=b.Color end for i=1,16 do for k,b in B do b.Color=(k+i)%3==0 and Color3.new(1,1,1) or old[k] end if t then t.Text=R_[i%5+1] end UI.tick(1+i%4*.2) task.wait(.05+i*.008) end for k,b in B do b.Color=old[k] end n+=1 if t then t.Text=R_[(n-1)%5+1] end UI.tick(2) task.wait(1.4) end end
	function ACT.popcorn(q,part) for i=1,26 do local p=bit(Vector3.new(.34,.34,.34),i%4==0 and GA(246,220,130) or GA(252,244,214),CFrame.new(part.Position+Vector3.new(rng:NextNumber(-.4,.4),.8,0)),nil,Enum.PartType.Ball) p.Anchored=false p.CanCollide=true p.AssemblyLinearVelocity=Vector3.new(rng:NextNumber(-9,9),rng:NextNumber(16,30),rng:NextNumber(-9,9)) Debris:AddItem(p,6) if i%3==0 then UI.tick(rng:NextNumber(2,3)) end task.wait(.05) end end
	function ACT.vend(q,part) UI.tick(.9) task.wait(.3) local p=bit(Vector3.new(.9,.5,.5),({GA(200,60,50),GA(90,180,110),GA(246,200,80)})[rng:NextInteger(1,3)],CFrame.new(part:GetAttribute("A")),Enum.Material.Metal,Enum.PartType.Cylinder) p.Anchored=false p.CanCollide=true p.AssemblyLinearVelocity=part.CFrame.LookVector*-9+Vector3.new(0,5,0) Debris:AddItem(p,10) UI.tick(.4) task.wait(1.2) end
	------------------------------------------------ flight suits, pool lights
	function ACT.flightsuit(q) local rem=RS:FindFirstChild("SuitUp") if not rem or player:GetAttribute("Suited") then return end Tween:Create(black,TweenInfo.new(.25),{BackgroundTransparency=0}):Play() task.wait(.3) rem:FireServer("flight") local c=player.Character if c then c:WaitForChild("Flightsuit",3) end Tween:Create(black,TweenInfo.new(.35),{BackgroundTransparency=1}):Play() chips({"SUITED UP","Looks better on you than on the hook"},4) task.wait(.5) end
	task.spawn(function() local st=school:WaitForChild("Air station",30) local pv=st and st:FindFirstChild("Wind sock pole") if not pv then return end local top=pv.Position+Vector3.new(0,8.6,0) local ps={} for _,s in st:GetChildren() do if s.Name=="Wind sock" then ps[#ps+1]={s,CFrame.new(top):ToObjectSpace(s.CFrame)} end end while #ps>0 do local t=os.clock() if (workspace.CurrentCamera.CFrame.Position-top).Magnitude<700 then local g=.5+.5*math.sin(t*.23)*math.sin(t*.61+1) local base=CFrame.new(top)*CFrame.Angles(0,math.sin(t*.17)*.6+math.sin(t*1.3)*.08*g,0)*CFrame.Angles(0,0,-(1-g)*1.1) for i,q in ps do q[1].CFrame=base*CFrame.Angles(math.sin(t*6+i)*.05*g,0,math.sin(t*5.3+i*.7)*.04*g)*q[2] end task.wait(1/30) else task.wait(1) end end end)
	do local n=0 local COL={{GA(224,87,75),GA(160,60,60)},{GA(242,179,61),GA(170,130,60)},{GA(90,200,130),GA(50,150,110)},{GA(190,120,240),GA(100,80,190)},{GA(127,210,242),GA(70,150,190)}} function ACT.poollights(q) n=n%#COL+1 UI.tick(.8+n*.15) local dp=school:FindFirstChild("Dive pool") for _,d in dp and dp:GetDescendants() or {} do if d.Name=="Pool lamp" or d.Name=="Tube light" then Tween:Create(d,TweenInfo.new(.8),{Color=COL[n][1]}):Play() local l=d:FindFirstChildOfClass("PointLight") if l then Tween:Create(l,TweenInfo.new(.8),{Color=COL[n][1]}):Play() end end end workspace.Terrain.WaterColor=COL[n][2] task.wait(.6) end end
	do local rem=RS:FindFirstChild("SuitUp") local function show() local on=player:GetAttribute("Pack") for _,m in Tags:GetTagged("PackStand") do for _,d in m:GetDescendants() do if d:IsA("BasePart") then d.LocalTransparencyModifier=on and 1 or 0 end end end end
		player:GetAttributeChangedSignal("Pack"):Connect(show) function ACT.jetpack(q) if player:GetAttribute("Pack") or not rem then return end rem:FireServer("pack") UI.tick(1.4) player:GetAttributeChangedSignal("Pack"):Wait() hint("pack",{"SPACE","Hold it in the air to fly","FENCES","Energy fences block the way. Fly round the open end","GREEN CELLS","Fly through one to refill your fuel"},10) task.wait(.4) end
		task.spawn(function() while task.wait(.25) do for _,q in Tags:GetTagged("Act") do if q:GetAttribute("Act")=="jetpack" then local d=player:GetAttribute("Pack") and 0 or 9 if q.MaxActivationDistance~=d then q.MaxActivationDistance=d end end end end end) end
	------------------------------------------------ jet pack: hold jump in the air, burn fuel, catch the green cells
	do local jz=Tags:GetTagged("JetZone")[1] local cells=Tags:GetTagged("FuelCell") if jz then local FULL=2.6 local fuel,seen=FULL,false local jet_,jet2 local snd=mkui("Sound",{SoundId="rbxassetid://77271488206725",Volume=0,Looped=true,PlaybackSpeed=1.5},game:GetService("SoundService")) local off={}
		local g=mkui("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(.5,120,.5,10),Size=UDim2.fromOffset(12,130),BackgroundColor3=GA(16,18,24),BackgroundTransparency=.3,BorderSizePixel=0,Visible=false},gui) corner(g,6) mkui("UIStroke",{Thickness=2,Color=Color3.new(1,1,1),Transparency=.2},g) local f=corner(mkui("Frame",{AnchorPoint=Vector2.new(0,1),Position=UDim2.fromScale(0,1),Size=UDim2.fromScale(1,1),BackgroundColor3=GA(120,230,150),BorderSizePixel=0},g),6)
		Run.PreSimulation:Connect(function(dt) local c,h,r=parts() local on=r and not inMenu() and not busy and player:GetAttribute("Pack") and inBox(jz,r.Position) g.Visible=on or false if not on then if snd.IsPlaying then snd:Stop() end if jet_ then jet_.Enabled=false end if jet2 then jet2.Enabled=false end fuel=FULL return end
			local ground_=h.FloorMaterial~=Enum.Material.Air if ground_ then fuel=math.min(FULL,fuel+dt*5) end
			local ut=c:FindFirstChild("UpperTorso") or r local noz={} do local pk=c:FindFirstChild("Jet pack") for _,d in pk and pk:GetDescendants() or {} do if d.Name=="Nozzle" then noz[#noz+1]=d end end end if not jet_ or not jet_.Parent or not jet_:IsDescendantOf(c) or (#noz>0 and jet_.Parent.Name~="Nozzle") then if jet_ then jet_:Destroy() end local a=noz[1] or mkui("Attachment",{Name="Pack",Position=Vector3.new(0,-.7,1.1)},ut) jet_=mkui("ParticleEmitter",{Texture="rbxasset://textures/particles/smoke_main.dds",EmissionDirection=Enum.NormalId.Bottom,Color=ColorSequence.new(GA(226,240,255)),LightEmission=.5,Size=NumberSequence.new(.7,1.8),Transparency=NumberSequence.new(.25,1),Lifetime=NumberRange.new(.25,.45),Speed=NumberRange.new(14,20),SpreadAngle=Vector2.new(9,9),Rate=90,Enabled=false},a) if jet2 then jet2:Destroy() jet2=nil end if noz[2] then jet2=jet_:Clone() jet2.Parent=noz[2] end end
			local v=r.AssemblyLinearVelocity local burn=not ground_ and fuel>0 and not limp and r.Position.Y<44 and v.Y<15 and (UIS:IsKeyDown(Enum.KeyCode.Space) or UIS:IsKeyDown(Enum.KeyCode.ButtonA) or h.Jump) local held=not ground_ and fuel>0 and (UIS:IsKeyDown(Enum.KeyCode.Space) or UIS:IsKeyDown(Enum.KeyCode.ButtonA) or h.Jump)
			if burn then r.AssemblyLinearVelocity=Vector3.new(v.X,math.min(15,v.Y+88*dt),v.Z) end if held and v.Y<17 then fuel-=dt jet_.Enabled=true if not snd.IsPlaying then snd:Play() end snd.Volume=.14 else jet_.Enabled=false if snd.IsPlaying then snd:Stop() end end
			for _,k in cells do if off[k] and os.clock()>off[k] then off[k]=nil k.Transparency=.25 for _,x in k:GetChildren() do if x:IsA("BasePart") then x.LocalTransparencyModifier=0 end end end if not off[k] and (k.Position-r.Position).Magnitude<5 then off[k]=os.clock()+5 k.Transparency=1 for _,x in k:GetChildren() do if x:IsA("BasePart") then x.LocalTransparencyModifier=1 end end fuel=FULL UI.tick(1.8) burst(k.Position,GA(150,240,170)) end end
			if jet2 then jet2.Enabled=jet_.Enabled end f.Size=UDim2.fromScale(1,math.clamp(fuel/FULL,0,1)) f.BackgroundColor3=fuel<.5 and GA(255,110,80) or GA(120,230,150) end) end end
	------------------------------------------------ suit
	player:GetAttributeChangedSignal("InMenu"):Connect(function() if not inMenu() then for _,m in Tags:GetTagged("SuitStand") do for _,d in m:GetDescendants() do if d:IsA("BasePart") then d.LocalTransparencyModifier=0 elseif d:IsA("SurfaceGui") then d.Enabled=true end end end end end)
	function ACT.suit(q) if player:GetAttribute("Suited") then return end local rem=RS:FindFirstChild("SuitUp") if not rem then return end Tween:Create(black,TweenInfo.new(.35),{BackgroundTransparency=0}):Play() task.wait(.45) rem:FireServer() local c=player.Character if c then c:WaitForChild("Spacesuit",4) end for _,m in Tags:GetTagged("SuitStand") do if m:GetAttribute("Suit")==q:GetAttribute("Suit") then for _,d in m:GetDescendants() do if d:IsA("BasePart") then d.LocalTransparencyModifier=1 elseif d:IsA("SurfaceGui") then d.Enabled=false end end end end for _,o in Tags:GetTagged("Act") do if o:GetAttribute("Act")=="suit" then o:SetAttribute("Done",true) o.Enabled=false end end task.wait(.3) player:SetAttribute("Suited",true) q:SetAttribute("Done",true) Tween:Create(black,TweenInfo.new(.5),{BackgroundTransparency=1}):Play() hint("suit",{"SUITED UP","The airlock is open"},5) task.wait(1) end
	------------------------------------------------ panel puzzles: wires, memory, pipes
	local function modal(title,sub,w,h_) local f=mkui("ImageLabel",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.52),Size=UDim2.fromOffset(w+44,h_+40),BackgroundTransparency=1,Image=UI.PLATE,ScaleType=Enum.ScaleType.Slice,SliceCenter=Rect.new(96,96,416,416),SliceScale=.55,Active=true,ZIndex=3},gui) mkui("UIScale",{Scale=math.clamp(math.min(cam.ViewportSize.X/900,cam.ViewportSize.Y/620),.5,1.15)},f)
		local inr=mkui("Frame",{Position=UDim2.fromOffset(22,20),Size=UDim2.fromOffset(w,h_),BackgroundTransparency=1,ZIndex=3},f)
		local lab=mkui("TextLabel",{Position=UDim2.fromOffset(34,8),Size=UDim2.fromOffset(20+#title*15,30),Rotation=-.7,BackgroundColor3=GA(24,24,27),BorderSizePixel=0,Font=Enum.Font.RobotoMono,TextSize=22,TextColor3=GA(244,242,236),Text=title,ZIndex=4},inr) mkui("UIStroke",{Thickness=1,Color=GA(60,60,64),ApplyStrokeMode=Enum.ApplyStrokeMode.Border},lab)
		mkui("TextLabel",{Position=UDim2.fromOffset(34,42),Size=UDim2.new(1,-110,0,26),Rotation=.35,BackgroundColor3=GA(236,224,184),BorderSizePixel=0,Font=Enum.Font.IndieFlower,TextSize=20,TextColor3=GA(36,44,84),Text=sub,ZIndex=4},inr)
		local st={f=inr,all=f} local x=corner(mkui("TextButton",{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-30,0,10),Size=UDim2.fromOffset(42,42),BackgroundColor3=GA(178,44,36),BorderSizePixel=0,AutoButtonColor=true,Font=Enum.Font.GothamBlack,TextSize=20,TextColor3=GA(255,236,228),Text="X",ZIndex=5},inr),21) mkui("UIStroke",{Thickness=4,Color=GA(44,46,50),ApplyStrokeMode=Enum.ApplyStrokeMode.Border},x) x.Activated:Connect(function() st.quit=true end) return st end
	local function well(st,x,y,w,h_,col) local o=corner(mkui("Frame",{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h_),BackgroundColor3=col or GA(30,32,36),BorderSizePixel=0,ZIndex=3},st.f),12) mkui("UIStroke",{Thickness=3,Color=GA(70,74,78)},o) return o end
	local blip=mkui("Sound",{SoundId="rbxasset://sounds/electronicpingshort.wav",Volume=.25},game:GetService("SoundService")) local function ping(p) blip.PlaybackSpeed=p blip:Play() end
	local PUZZLE={}
	PUZZLE[1]=function() local st=modal("POWER BUS","Join each plug to its match. One wrong and the breaker trips.",560,400) well(st,14,78,532,306) local COL={GA(224,84,72),GA(242,190,70),GA(90,170,236),GA(110,210,130),GA(190,120,230)} local sh={1,2,3,4,5} for i=5,2,-1 do local j=rng:NextInteger(1,i) sh[i],sh[j]=sh[j],sh[i] end local sel,got,lines=nil,0,{} local L,R_={},{}
		local function pin(x,i,c) local b=corner(mkui("TextButton",{Position=UDim2.fromOffset(x,86+(i-1)*58),Size=UDim2.fromOffset(84,44),BackgroundColor3=GA(92,97,102),BorderSizePixel=0,Text="",AutoButtonColor=true,ZIndex=5},st.f),22) mkui("UIStroke",{Thickness=2,Color=GA(18,19,22),ApplyStrokeMode=Enum.ApplyStrokeMode.Border},b) local L_=x<200 corner(mkui("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(L_ and .64 or .36,0,.5,0),Size=UDim2.fromOffset(44,28),BackgroundColor3=COL[c],BorderSizePixel=0,ZIndex=6},b),14) corner(mkui("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(L_ and .8 or .2,0,.5,0),Size=UDim2.fromOffset(12,12),BackgroundColor3=GA(20,21,24),BorderSizePixel=0,ZIndex=7},b),6) return b end
		local function cable(a,b,col) local pv for k=0,16 do local u=k/16 local p=a:Lerp(b,u)+Vector2.new(0,math.sin(u*math.pi)*34) if pv then local m,d=(p+pv)/2,p-pv for q=1,3 do lines[#lines+1]=corner(mkui("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset(m.X,m.Y-(q==3 and 2 or 0)),Size=UDim2.fromOffset(d.Magnitude+6,q==1 and 13 or q==2 and 9 or 2),Rotation=math.deg(math.atan2(d.Y,d.X)),BackgroundColor3=q==1 and GA(14,15,17) or q==2 and col or col:Lerp(Color3.new(1,1,1),.55),BorderSizePixel=0,ZIndex=q<3 and 7+q or 10},st.f),6) end end pv=p end end
		local function clear() for _,l in lines do l:Destroy() end table.clear(lines) got=0 for _,b in L do b:SetAttribute("On",nil) end for _,b in R_ do b:SetAttribute("On",nil) end end
		for i=1,5 do L[i]=pin(24,i,i) L[i].Activated:Connect(function() if not L[i]:GetAttribute("On") then sel=i ping(1.4) for k,b in L do b.BorderSizePixel=0 b.Size=UDim2.fromOffset(k==i and 98 or 84,44) end end end) R_[i]=pin(452,i,sh[i]) R_[i].Activated:Connect(function() if not sel or R_[i]:GetAttribute("On") then return end if sh[i]==sel then cable(Vector2.new(92,108+(sel-1)*58),Vector2.new(468,108+(i-1)*58),COL[sel]) L[sel]:SetAttribute("On",true) R_[i]:SetAttribute("On",true) got+=1 ping(1.2+got*.2) if got==5 then st.win=true end else ping(.5) clear() end sel=nil for _,b in L do b.Size=UDim2.fromOffset(84,44) end end) end return st end
	PUZZLE[2]=function() local st=modal("ANTENNA","Drag the dials until your green wave sits on the orange one.",520,430) local N=64 local scr=corner(mkui("Frame",{Position=UDim2.fromOffset(20,80),Size=UDim2.fromOffset(480,170),BackgroundColor3=GA(8,30,20),BorderSizePixel=0,ClipsDescendants=true,ZIndex=4},st.f),16) mkui("UIStroke",{Thickness=5,Color=GA(34,36,40)},scr) for i=1,11 do mkui("Frame",{Position=UDim2.fromOffset(i*40,0),Size=UDim2.new(0,i==6 and 2 or 1,1,0),BackgroundColor3=GA(70,150,100),BackgroundTransparency=.6,BorderSizePixel=0,ZIndex=4},scr) end for i=1,4 do mkui("Frame",{Position=UDim2.fromOffset(0,i*34),Size=UDim2.new(1,0,0,1),BackgroundColor3=GA(70,150,100),BackgroundTransparency=.6,BorderSizePixel=0,ZIndex=4},scr) end
		local want_={rng:NextInteger(2,6),rng:NextInteger(2,6),rng:NextInteger(0,7)} local have={} for k=1,3 do repeat have[k]=k==3 and rng:NextInteger(0,7) or rng:NextInteger(1,7) until math.abs(have[k]-want_[k])>1 end
		local function y(q,u,t) return 85-math.sin((u*(1+q[2]*.6)+q[3]/8+t*.12)*2*math.pi)*(12+q[1]*8.4) end local A_,B_={},{} for i=0,N do A_[i]=corner(mkui("Frame",{AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(9,9),BackgroundColor3=GA(242,162,59),BackgroundTransparency=.35,BorderSizePixel=0,ZIndex=5},scr),5) B_[i]=corner(mkui("Frame",{AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(6,6),BackgroundColor3=GA(150,255,180),BorderSizePixel=0,ZIndex=6},scr),3) end
		local val={} local drag local turn local bxs,wasM={},{} local stat=mkui("TextLabel",{Position=UDim2.fromOffset(0,6),Size=UDim2.new(1,0,0,30),BackgroundTransparency=1,Font=Enum.Font.GothamBlack,TextSize=18,Text="",TextColor3=GA(206,214,246),TextStrokeTransparency=.4,ZIndex=8},scr) local function check() if turn then turn() end local ok=0 for k=1,3 do local m=have[k]==want_[k] if m then ok+=1 end val[k].Text=({"HEIGHT","WIDTH","SHIFT"})[k]..(m and "  ✓ MATCH" or "") val[k].TextColor3=m and GA(110,230,140) or GA(206,214,246) if bxs[k] then bxs[k].BackgroundColor3=m and GA(30,96,52) or GA(40,43,48) if m and not wasM[k] then ping(2) end end wasM[k]=m end stat.Text=ok==3 and "SIGNAL LOCKED" or ok.." OF 3 DIALS MATCH" stat.TextColor3=ok==3 and GA(110,230,140) or GA(206,214,246) stat.TextSize=ok==3 and 30 or 18 if ok==3 then st.win=true end end
		local knob={} for k=1,3 do local x=20+(k-1)*164 local bx=well(st,x,268,152,136,GA(40,43,48)) bxs[k]=bx val[k]=mkui("TextLabel",{Position=UDim2.fromOffset(0,4),Size=UDim2.new(1,0,0,26),BackgroundTransparency=1,Font=Enum.Font.RobotoMono,TextSize=17,Text="",ZIndex=5},bx) for q=0,(k==3 and 7 or 6) do local a=k==3 and q/8*2*math.pi or math.rad(-120+q*40) mkui("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset(76+math.sin(a)*42,82-math.cos(a)*42),Size=UDim2.fromOffset(3,9),Rotation=math.deg(a),BackgroundColor3=GA(210,208,200),BorderSizePixel=0,ZIndex=5},bx) end knob[k]=corner(mkui("TextButton",{Text="",AutoButtonColor=false,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset(76,82),Size=UDim2.fromOffset(62,62),BackgroundColor3=GA(22,23,26),BorderSizePixel=0,ZIndex=5},bx),31) mkui("UIStroke",{Thickness=3,Color=GA(98,102,108),ApplyStrokeMode=Enum.ApplyStrokeMode.Border},knob[k]) mkui("Frame",{AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,3),Size=UDim2.fromOffset(5,20),BackgroundColor3=GA(255,150,50),BorderSizePixel=0,ZIndex=6},knob[k])
			local grab=mkui("TextButton",{Text="",BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromOffset(76,82),Size=UDim2.fromOffset(84,84),ZIndex=9},bx) grab.InputBegan:Connect(function(inp) if st.win or (inp.UserInputType~=Enum.UserInputType.MouseButton1 and inp.UserInputType~=Enum.UserInputType.Touch) then return end
				local function ang(p) local m=knob[k].AbsolutePosition+knob[k].AbsoluteSize/2 return math.deg(math.atan2(p.X-m.X,-(p.Y-m.Y))) end local last=ang(inp.Position) local cur=k==3 and have[3]*45 or -120+(have[k]-1)*40 drag=k local cn,ce cn=UIS.InputChanged:Connect(function(m) if m.UserInputType==Enum.UserInputType.MouseMovement or m.UserInputType==Enum.UserInputType.Touch then local a=ang(m.Position) local d=(a-last+180)%360-180 last=a cur+=d if k<3 then cur=math.clamp(cur,-120,120) end knob[k].Rotation=cur local n=k==3 and math.floor(cur/45+.5)%8 or math.clamp(math.floor((cur+120)/40+.5)+1,1,7) if n~=have[k] and not st.win then have[k]=n ping(.9+n*.08) check() end end end)
				ce=UIS.InputEnded:Connect(function(m) if m.UserInputType==inp.UserInputType then cn:Disconnect() ce:Disconnect() drag=nil if turn then turn() end end end) end)
			for _,d in {-1,1} do local b=mkui("TextButton",{Position=UDim2.fromOffset(d<0 and 0 or 76,30),Size=UDim2.fromOffset(76,106),BackgroundTransparency=1,Text=d<0 and "‹" or "›",Font=Enum.Font.GothamBlack,TextSize=34,TextXAlignment=d<0 and 0 or 1,TextColor3=GA(230,228,220),ZIndex=7},bx) mkui("UIPadding",{PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)},b) b.Activated:Connect(function() if st.win then return end if k==3 then have[3]=(have[3]+d)%8 else have[k]=math.clamp(have[k]+d,1,7) end ping(.9+have[k]*.08) check() end) end end turn=function() for k=1,3 do if k~=drag then Tween:Create(knob[k],TweenInfo.new(.12),{Rotation=k==3 and have[3]*45 or -120+(have[k]-1)*40}):Play() end end end check()
		task.spawn(function() while st.f.Parent do local t=os.clock() for i=0,N do local u=i/N A_[i].Position=UDim2.fromOffset(u*480,y(want_,u,t)) B_[i].Position=UDim2.fromOffset(u*480,y(have,u,t)) end Run.RenderStepped:Wait() end end) return st end
	PUZZLE[3]=function() local N=4 local st=modal("COOLANT LOOP","Turn the pipes until blue runs left to right.",440,480) well(st,36,76,362,362) local D={{0,-1},{1,0},{0,1},{-1,0}} local g={} -- arms as up,right,down,left
		local path,used={},{} local x,y=1,rng:NextInteger(1,N) local inY=y local from=4 while true do local opts={} if x<=N then for k,w in {[1]=1,[2]=2,[3]=1} do local nx,ny=x+D[k][1],y+D[k][2] if ny>=1 and ny<=N and not used[nx.."_"..ny] and k~=from then for _=1,w do opts[#opts+1]=k end end end end local k=opts[rng:NextInteger(1,#opts)] used[x.."_"..y]=true path[#path+1]={x,y,from,k} x,y=x+D[k][1],y+D[k][2] from=(k+1)%4+1 if x>N then break end end local outY=path[#path][2]
		for i=1,N do g[i]={} for j=1,N do g[i][j]={a=rng:NextNumber()<.5 and {1,2} or {1,3},r=0} end end for _,q in path do g[q[1]][q[2]]={a=math.abs(q[3]-q[4])==2 and {1,3} or {1,2},r=0} end
		local S=88 local function arms(t) local o={} for _,k in t.a do o[(k-1+t.r)%4+1]=true end return o end local draw
		for i=1,N do for j=1,N do local t=g[i][j] t.r=rng:NextInteger(0,3) t.b=corner(mkui("TextButton",{Position=UDim2.fromOffset(44+(i-1)*S,84+(j-1)*S),Size=UDim2.fromOffset(S-6,S-6),BackgroundColor3=GA(58,62,67),BorderSizePixel=0,Text="",AutoButtonColor=false,ZIndex=4},st.f),8) local w=mkui("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ZIndex=5},t.b) t.w=w t.p={} for _,k in t.a do t.p[#t.p+1]=mkui("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5+D[k][1]*.25,.5+D[k][2]*.25),Size=D[k][1]==0 and UDim2.fromScale(.26,.5) or UDim2.fromScale(.5,.26),BorderSizePixel=0,ZIndex=5},w) end t.p[#t.p+1]=corner(mkui("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(.34,.34),BorderSizePixel=0,ZIndex=5},w),8) t.rot=t.r*90 t.w.Rotation=t.rot
			t.b.Activated:Connect(function() if st.win then return end t.r=(t.r+1)%4 t.rot+=90 ping(1.1) Tween:Create(t.w,TweenInfo.new(.12),{Rotation=t.rot}):Play() draw() end) end end
		for _,q in {{30,inY},{44+N*S-4,outY}} do mkui("Frame",{Position=UDim2.fromOffset(q[1],84+(q[2]-1)*S+30),Size=UDim2.fromOffset(16,22),BackgroundColor3=GA(96,190,240),BorderSizePixel=0,ZIndex=5},st.f) end
		draw=function() local wet={} local i,j,f_=1,inY,4 while i>=1 and i<=N and j>=1 and j<=N and not wet[i.."_"..j] do local t=g[i][j] local a=arms(t) if not a[f_] then break end wet[i.."_"..j]=true local out for k in a do if k~=f_ then out=k end end i,j=i+D[out][1],j+D[out][2] f_=(out+1)%4+1 end if i==N+1 and j==outY then st.win=true end for x_=1,N do for y_=1,N do for _,p in g[x_][y_].p do p.BackgroundColor3=wet[x_.."_"..y_] and GA(84,186,240) or GA(168,172,176) end end end end
		draw() if st.win then local t=g[path[1][1]][path[1][2]] t.r=(t.r+1)%4 t.rot=t.r*90 t.w.Rotation=t.rot st.win=nil draw() end return st end
	local lamps=Tags:GetTagged("JobLamp") local jobs={} local tank=Tags:GetTagged("TankZone")[1]
	local function jobPaint() for _,l in lamps do l.Color=jobs[l:GetAttribute("Job")] and GA(110,220,130) or GA(224,87,75) end local n=0 for i=1,3 do n+=jobs[i] and 1 or 0 end player:SetAttribute("Repaired",n==3 or nil) return n end
	function ACT.repair(q) local j=q:GetAttribute("Job") if jobs[j] or busy then return end frozen=true local _,_,r=parts() if r then r.Anchored=true end local st=PUZZLE[j]() while not st.win and not st.quit and not inMenu() do task.wait() end if st.win then task.wait(.45) ping(2) end st.all:Destroy() if r then r.Anchored=false end frozen=false if not st.win or inMenu() then return end jobs[j]=true q:SetAttribute("Done",true) local n=jobPaint() chips(n<3 and {n.." OF 3","Panels repaired"} or {"HATCH OPEN","Swim through the tunnel and out the far end"},4) end
	player:GetAttributeChangedSignal("InMenu"):Connect(function() if not inMenu() then table.clear(jobs) jobPaint() end end)
	-- clean, lit pool water out here; creek water everywhere else
	do local T=workspace.Terrain local a,b,c=T.WaterTransparency,T.WaterReflectance,T.WaterColor local far Run.Heartbeat:Connect(function() local x=cam.CFrame.Position.X>1800 if x~=far then far=x T.WaterTransparency=x and .96 or a T.WaterReflectance=x and .08 or b T.WaterColor=x and Color3.fromRGB(70,150,190) or c end end) end
	-- in the tank you are weighted to float exactly where you are: no bobbing up, SPACE rises and C sinks
	Run.PreSimulation:Connect(function() local _,h,r=parts() if not r or not tank or h:GetState()~=Enum.HumanoidStateType.Swimming or not inBox(tank,r.Position,3) then return end local v=r.AssemblyLinearVelocity local up=not frozen and (UIS:IsKeyDown(Enum.KeyCode.Space) or h.Jump) local dn=want("WantLow") and not frozen
		if dn then r.AssemblyLinearVelocity=Vector3.new(v.X,-13,v.Z) elseif up and r.Position.Y<-3.4 then r.AssemblyLinearVelocity=Vector3.new(v.X,13,v.Z) elseif r.Position.Y<-3.4 and (frozen or h.MoveDirection.Magnitude<.1) then r.AssemblyLinearVelocity=Vector3.new(v.X*.94,-.79,v.Z*.94) end end)
	------------------------------------------------ harness: the trolley overhead follows you and its cable is clipped to your back
	local hz=Tags:GetTagged("Harness")[1]
	if hz then local top=hz.Position.Y-hz.Size.Y/2+76 local tro=Instance.new("Part") tro.Anchored=true tro.CanCollide=false tro.CanQuery=false tro.Size=Vector3.new(6,1.6,5) tro.Color=Color3.fromRGB(242,165,30) tro.Material=Enum.Material.Metal tro.Transparency=1 tro.Parent=workspace local bar=tro:Clone() bar.Size=Vector3.new(60,.8,1.2) bar.Color=Color3.fromRGB(142,151,156) bar.Parent=workspace
		local a0=mkui("Attachment",{Position=Vector3.new(0,-.8,0)},tro) local beams={} for i=1,2 do beams[i]=mkui("Beam",{Width0=.08,Width1=.08,FaceCamera=true,Color=ColorSequence.new(Color3.fromRGB(128,134,142)),Transparency=NumberSequence.new(0),LightInfluence=1,Segments=1,Enabled=false,Attachment0=a0},tro) end
		local pos=hz.Position Run.RenderStepped:Connect(function(dt) local c,_,r=parts() local on=false if r then local q=hz.CFrame:PointToObjectSpace(r.Position) on=math.abs(q.X)<hz.Size.X/2 and math.abs(q.Y)<hz.Size.Y/2 and math.abs(q.Z)<hz.Size.Z/2 and not inMenu() end
			if on then local t=r.Position pos=pos:Lerp(Vector3.new(math.clamp(t.X,hz.Position.X-27,hz.Position.X+27),top,t.Z),math.min(1,dt*7)) tro.CFrame=CFrame.new(pos) bar.CFrame=CFrame.new(hz.Position.X,top+1.2,pos.Z)
				local ut=c:FindFirstChild("UpperTorso") or r for i=1,2 do local n="Harness"..i local a=ut:FindFirstChild(n) or mkui("Attachment",{Name=n,Position=Vector3.new(i==1 and -.5 or .5,ut.Size.Y*.45,ut.Size.Z*.55)},ut) beams[i].Attachment1=a end end
			tro.Transparency=on and 0 or 1 bar.Transparency=on and 0 or 1 for _,b in beams do b.Enabled=on end end)
	end
	------------------------------------------------ the storm: flashes, thunder, and strikes you can see coming
	local storm,strikes=Tags:GetTagged("Storm"),Tags:GetTagged("Strike") local CYCLE=4.2
	if #strikes>0 then local base={} for _,s in strikes do base[s]=s.Color end local thunder=mkui("Sound",{SoundId="rbxassetid://115703641941100",Volume=.5},game:GetService("SoundService")) local bolts={}
		local function bolt(a,b) local n=9 local last=a for i=1,n do local u=i/n local q=a:Lerp(b,u)+(i<n and Vector3.new(rng:NextNumber(-2.4,2.4),0,rng:NextNumber(-2.4,2.4)) or Vector3.zero) local p=Instance.new("Part") p.Anchored=true p.CanCollide=false p.CanQuery=false p.CastShadow=false p.Material=Enum.Material.Neon p.Color=Color3.fromRGB(214,226,255) p.Size=Vector3.new(.35,.35,(q-last).Magnitude) p.CFrame=CFrame.lookAt((q+last)/2,q) p.Parent=workspace Debris:AddItem(p,.16) last=q end end
		local flash,nextFlash,was=0,0,{} Run.Heartbeat:Connect(function(dt) local _,_,r=parts() if not r or (r.Position-strikes[1].Position).Magnitude>130 then return end local now=workspace:GetServerTimeNow() if os.clock()>nextFlash then nextFlash=os.clock()+rng:NextNumber(2.5,6) flash=math.max(flash,.8) task.delay(rng:NextNumber(.2,.7),function() thunder.Volume=.28 thunder:Play() end) end
			for _,s in strikes do local u=((now/CYCLE)+s:GetAttribute("Phase"))%1 -- last 1.2 seconds warn, then it lands
				local warn=u>.7 s.Transparency=warn and .35+.4*math.abs(math.sin(u*70)) or 1 s.Color=warn and Color3.fromRGB(255,236,150) or base[s]
				if was[s] and was[s]>.9 and u<.1 then local _,_,r3=parts() bolt(s.Position+Vector3.new(0,38,0),s.Position) flash=1.6 thunder.Volume=.6 thunder:Play() if r3 and not busy then local d=r3.Position-s.Position if Vector3.new(d.X,0,d.Z).Magnitude<s.Size.Y/2+.4 and d.Y<9 then task.spawn(reset,Color3.fromRGB(214,226,255)) end end end was[s]=u end
			flash=math.max(0,flash-dt*3.4) local f=flash*(.7+.3*math.sin(os.clock()*60)) for _,p in storm do local l=p:FindFirstChildOfClass("PointLight") if l then l.Brightness=f*5 end end end)
	end
	------------------------------------------------ steam vents on the tower: three seconds off, one and a half on
	for _,v in Tags:GetTagged("Vent") do local e=mkui("ParticleEmitter",{Color=ColorSequence.new(Color3.new(1,1,1)),Size=NumberSequence.new(1,3.4),Transparency=NumberSequence.new(.35,1),Lifetime=NumberRange.new(.4,.6),Speed=NumberRange.new(15,19),SpreadAngle=Vector2.new(9,9),Rate=70,Enabled=false},mkui("Attachment",{Position=Vector3.new(0,-v.Size.Y/2,0)},v)) task.spawn(function() while v.Parent do task.wait(.05) local u=(workspace:GetServerTimeNow()/4.5+v:GetAttribute("Phase"))%1 local on=u<.33 e.Enabled=on and near(v.Position,140) or false local _,_,r=parts() if on and u>.04 and r and not busy then local q=v.CFrame:PointToObjectSpace(r.Position) if math.abs(q.X)<v.Size.X/2 and math.abs(q.Y)<v.Size.Y/2+1 and math.abs(q.Z)<v.Size.Z/2 then local d=Vector3.new(q.X,0,q.Z) task.spawn(ragdoll,d.Magnitude>.1 and d.Unit*.5 or Vector3.new(0,0,.5)) end end end end) end
	------------------------------------------------ the hologram at the career fair turns
	for _,m in Tags:GetTagged("Hologram") do local pl,info,as=RS:FindFirstChild("Planet"),RS:FindFirstChild("MeshInfo"),RS:FindFirstChild("Assets") if pl and info and as then pl=require(pl) local at=CFrame.new(m:GetAttribute("At"))*CFrame.Angles(0,0,-.05) local moons={} for i,q in {{"IO",.62,"E8CF6A",5.7,5.4,1.1},{"EUROPA",.54,"EDE7DA",7,5.7,.62},{"GANYMEDE",.86,"A89680",8.3,5.9,.34},{"CALLISTO",.78,"6E6258",9.6,6.1,.18}} do local b=mkui("Part",{Anchored=true,CanCollide=false,CanQuery=false,CanTouch=false,CastShadow=false,Shape=Enum.PartType.Ball,Size=Vector3.new(q[2],q[2],q[2])*1.5,Color=Color3.fromHex(q[3]),Material=Enum.Material.SmoothPlastic,TopSurface=0,BottomSurface=0},m) local g=mkui("BillboardGui",{Size=UDim2.fromScale(2.6,.5),StudsOffsetWorldSpace=Vector3.new(0,q[2]+.35,0),MaxDistance=60,LightInfluence=0},b) mkui("TextLabel",{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Font=Enum.Font.GothamBold,TextScaled=true,TextColor3=GA(255,226,176),TextStrokeTransparency=.6,Text=q[1]},g) moons[i]={b,q} end local list=pl.build(m,m:GetAttribute("R"),require(info),as,{spot=.4}) pl.step(list,at,.2) Run.RenderStepped:Connect(function() if near(at.Position,130) then pl.step(list,at,.2) local t=os.clock() for i,k in moons do local a=t*k[2][6]+i*1.7 k[1].CFrame=at*CFrame.new(math.cos(a)*k[2][4],0,math.sin(a)*k[2][5]) end end end) end end
end
local classOn=true
function ACT.lights(q,part) classOn=not classOn part.CFrame*=CFrame.Angles(classOn and .6 or -.6,0,0) for _,d in school["Room 201 Astronomy"]:GetDescendants() do if d.Name=="Recessed light" then d.Material=classOn and Enum.Material.Neon or Enum.Material.SmoothPlastic local l=d:FindFirstChildOfClass("SurfaceLight") if l then l.Enabled=classOn end end end task.wait(.2) end
local DUST={Color=ColorSequence.new(Color3.fromRGB(222,190,136)),Size=NumberSequence.new(.14,.05),Lifetime=NumberRange.new(.4,.9),Speed=NumberRange.new(7,14),SpreadAngle=Vector2.new(28,28),Acceleration=Vector3.new(0,-26,0),Rate=90}
function ACT.saw(q,part) local m=part.Parent local s=snapOf(m) local v,a=0,0 local t0=os.clock() task.spawn(jet,m.PrimaryPart,DUST,2.6) while os.clock()-t0<4 do local dt=Run.RenderStepped:Wait() v=os.clock()-t0<2.6 and math.min(38,v+60*dt) or v*math.exp(-dt*2.4) a+=v*dt for _,k in s.rel do if k[1]~=part then k[1].CFrame=s.base*CFrame.Angles(a,0,0)*k[2] end end end end
function ACT.drill(q,part) local m=part.Parent local s=snapOf(m) local t0=os.clock() task.spawn(jet,part,DUST,1.6) while os.clock()-t0<2.2 do local t=os.clock()-t0 move(s,s.base*CFrame.new(-.5*math.sin(math.pi*t/2.2),0,0)*CFrame.Angles(t*40,0,0)) Run.RenderStepped:Wait() end move(s,s.base) end
function ACT.bird(q,part) local o=part:GetAttribute("Out") local dir=(o-part.Position) dir=Vector3.new(dir.X,0,dir.Z).Unit local home_=CFrame.lookAt(o-dir*.75,o)
	local b={{bit(Vector3.new(.42,.42,.42),Color3.fromRGB(88,150,206),home_,nil,Enum.PartType.Ball),CFrame.new()},{bit(Vector3.new(.3,.3,.3),Color3.fromRGB(226,138,82),home_,nil,Enum.PartType.Ball),CFrame.new(0,-.1,-.1)},{bit(Vector3.new(.09,.07,.16),Color3.fromRGB(242,179,61),home_),CFrame.new(0,.02,-.26)},{bit(Vector3.new(.07,.07,.07),Color3.new(),home_,nil,Enum.PartType.Ball),CFrame.new(.12,.09,-.16)},{bit(Vector3.new(.07,.07,.07),Color3.new(),home_,nil,Enum.PartType.Ball),CFrame.new(-.12,.09,-.16)}}
	say(b[1][1],"Occupied!",1.6) local t0=os.clock() while os.clock()-t0<2 do local t=os.clock()-t0 local u=math.clamp(math.min(t/.18,(2-t)/.25),0,1) local cf=home_*CFrame.new(0,math.abs(math.sin(t*11))*.05,-.62*u)*CFrame.Angles(0,math.sin(t*6)*.35,0) for _,k in b do k[1].CFrame=cf*k[2] end Run.RenderStepped:Wait() end for _,k in b do k[1]:Destroy() end end
function ACT.service(q,part) local cf=part.CFrame for i=1,8 do part.CFrame=cf*CFrame.new(0,(i%2)*-.05,0) task.wait(.04) end part.CFrame=cf local s=school.People:FindFirstChild("Lunch server 2") if s and s:FindFirstChild("Head") then say(s.Head,({"I can SEE you, hon.","Hold your horses!","Ring it again. I dare you."})[math.random(3)],2.6) end task.wait(1.5) end
function ACT.rider(q,part) local s=snapOf(part.Parent) local t0=os.clock() while os.clock()-t0<3 do local t=os.clock()-t0 move(s,s.base*CFrame.Angles(math.sin(t*9)*.42*math.exp(-t*1.1),0,0)) Run.RenderStepped:Wait() end move(s,s.base) end
function ACT.seesaw(q,part) local s=snapOf(part.Parent) s.up=not s.up local a,b=s.ang or 0,s.up and -.4 or 0 local t0=os.clock() while os.clock()-t0<.9 do local u=(os.clock()-t0)/.9 local k=1-math.cos(u*math.pi*2.5)*(1-u) move(s,s.base*CFrame.Angles(0,0,a+(b-a)*math.min(k,1.08))) Run.RenderStepped:Wait() end s.ang=b move(s,s.base*CFrame.Angles(0,0,b)) end
function ACT.merry(q,part) for _,s in spinners do if part:IsDescendantOf(s.m) then s.rate=math.min(4.2,s.rate+1.9) end end task.wait(.35) end
function ACT.hydrant(q,part) task.spawn(jet,part,{Color=ColorSequence.new(WATER),Size=NumberSequence.new(.5,2),Transparency=NumberSequence.new(.3,1),Lifetime=NumberRange.new(.9,1.4),Speed=NumberRange.new(22,28),SpreadAngle=Vector2.new(7,7),Acceleration=Vector3.new(0,-38,0),Rate=120,EmissionDirection=Enum.NormalId.Top},3) task.wait(3.4) end
function ACT.doorbell(q,part) quipN=quipN%#quips+1 local a=bit(Vector3.new(.2,.2,.2),Color3.new(),part.CFrame*CFrame.new(-2.3,.6,1)) a.Transparency=1 part.Material=Enum.Material.Neon task.wait(.8) say(a,quips[quipN],2.8) task.wait(1) part.Material=Enum.Material.Metal Debris:AddItem(a,4) end
function ACT.beaver(q,part) local s=snapOf(part.Parent.PrimaryPart and part.Parent or (function() part.Parent.PrimaryPart=part return part.Parent end)()) say(part,({"*chomp chomp*","Dam fine morning.","This took me all summer. Careful."})[math.random(3)],2.8) for i=1,10 do move(s,s.base*CFrame.Angles(0,0,math.sin(i*1.6)*.05)) task.wait(.06) end move(s,s.base) task.wait(.8) end
local CATCH={{"An old boot.",{{Vector3.new(.5,1,.55),Color3.fromRGB(92,62,40),CFrame.new(0,.1,.1)},{Vector3.new(.5,.45,1.1),Color3.fromRGB(92,62,40),CFrame.new(0,-.5,-.18)},{Vector3.new(.54,.12,1.16),Color3.fromRGB(30,28,28),CFrame.new(0,-.76,-.18)}}},{"Somebody's lunchbox!",{{Vector3.new(1.2,.8,.5),Color3.fromRGB(45,100,168),CFrame.new(0,-.2,0)},{Vector3.new(1.22,.08,.52),Color3.fromRGB(242,179,61),CFrame.new(0,0,0)},{Vector3.new(.5,.12,.12),Color3.fromRGB(35,41,46),CFrame.new(0,.28,0)}}},{"A fish! It looks disappointed in you.",{{Vector3.new(.3,1.1,.55),Color3.fromRGB(120,150,130),CFrame.new(0,-.2,0)},{Vector3.new(.12,.45,.7),Color3.fromRGB(98,126,108),CFrame.new(0,-.95,0)},{Vector3.new(.34,.12,.12),Color3.new(),CFrame.new(0,.12,-.12)}}}} local catchN=0
function ACT.fish(q,part) local A_,B_=part:GetAttribute("A"),part:GetAttribute("B") local bm=school["Creek run"]:FindFirstChild("Bobber") local s=bm and snapOf(bm) if s then for i=1,14 do move(s,s.base*CFrame.new(0,-math.abs(math.sin(i*.9))*.55,0)) task.wait(.05) end move(s,s.base) end
	catchN=catchN%#CATCH+1 local c=CATCH[catchN] local ps={} for i,k in c[2] do ps[i]={bit(k[1],k[2],CFrame.new(A_)),k[3]} end burst(A_,WATER) local t0=os.clock() local told=false
	while os.clock()-t0<4 do local t=os.clock()-t0 local u=math.min(1,t/.7) u=u*(2-u) local out=math.clamp((t-3.3)/.6,0,1) local p=A_:Lerp(B_-Vector3.new(0,1.6,0),u)-Vector3.new(0,out*out*9,0) local cf=CFrame.new(p)*CFrame.Angles(0,t*1.6,math.sin(t*5)*.16) for _,k in ps do k[1].CFrame=cf*k[2] end if u>=1 and not told then told=true say(ps[1][1],c[1],2.4) end Run.RenderStepped:Wait() end for _,k in ps do k[1]:Destroy() end end
-- wet floor signs go flying when anyone barrels through them, then get put back
local knocks={} for _,m in Tags:GetTagged("Knock") do local lo=math.huge for _,d in m:GetDescendants() do if d:IsA("BasePart") then lo=math.min(lo,d.Position.Y-d.Size.Y/2) end end knocks[#knocks+1]={m=m,p=m:GetPivot().Position,t=-99,floor=lo} end
local function topple(k,dir) if k.down then return end k.t=os.clock() k.down=true task.spawn(function() local m=k.m local base=k.base or m:GetPivot() k.base=base local tip=math.rad(m.Name:find("cone") and 74 or 71) local ax=Vector3.new(0,1,0):Cross(dir).Unit local F=Vector3.new(base.Position.X,k.floor or base.Position.Y-1.3,base.Position.Z)+dir*.4
		local function at(a,sl) m:PivotTo(CFrame.new(F+dir*sl)*CFrame.fromAxisAngle(ax,a)*CFrame.new(-F)*base) end
		local t0=os.clock() while os.clock()-t0<.42 do local u=(os.clock()-t0)/.42 at(tip*u*u,2.4*(1-(1-u)^2)) Run.Heartbeat:Wait() end at(tip,2.4) for i=1,3 do at(tip-.05*(4-i),2.4) task.wait(.04) end at(tip,2.4)
		repeat task.wait(.5) local _,_,r=parts() local far=not r or (r.Position-base.Position).Magnitude>16 until os.clock()-k.t>7 and far
		local t1=os.clock() while os.clock()-t1<.5 do local u=(os.clock()-t1)/.5 at(tip*(1-u),2.4*(1-u)) Run.Heartbeat:Wait() end m:PivotTo(base) k.down=false k.t=os.clock() end) end
local function toppleOld(k,dir) k.t=os.clock() local c=k.m:Clone() c:RemoveTag("Knock") local root for _,d in c:GetDescendants() do if d:IsA("BasePart") then if not root then root=d else local w=Instance.new("WeldConstraint") w.Part0=root w.Part1=d w.Parent=d end d.CanCollide=d.Name=="Sign panel" or d.Name=="Cone" d.CustomPhysicalProperties=PhysicalProperties.new(.12,.5,.35) end end
	for _,d in k.m:GetDescendants() do if d:IsA("BasePart") then d.Transparency=1 elseif d:IsA("SurfaceGui") then d.Enabled=false end end
	c.Parent=workspace for _,d in c:GetDescendants() do if d:IsA("BasePart") then d.Anchored=false end end root.AssemblyLinearVelocity=dir*24+Vector3.new(0,17,0) root.AssemblyAngularVelocity=Vector3.new(dir.Z*9,math.random(-8,8),-dir.X*9)
	task.delay(9,function() c:Destroy() for _,d in k.m:GetDescendants() do if d:IsA("BasePart") then d.Transparency=0 elseif d:IsA("SurfaceGui") then d.Enabled=true end end end) end
Run.Heartbeat:Connect(function() local _,_,r=parts() if not r then return end for _,k in knocks do if not k.down and os.clock()-k.t>1.5 then local d=r.Position-k.p if Vector3.new(d.X,0,d.Z).Magnitude<2 and math.abs(d.Y)<4.5 then local v=r.AssemblyLinearVelocity v=Vector3.new(v.X,0,v.Z) if v.Magnitude>6 then topple(k,v.Unit) end end end end end)
-- goose eggs break if you tread on them, and the geese have opinions
local eggs={} for _,e in Tags:GetTagged("Egg") do eggs[#eggs+1]=e end local broke=0
Run.Heartbeat:Connect(function() if #eggs==0 then return end local _,h,r=parts() if not r then return end local feet=r.Position.Y-r.Size.Y/2-h.HipHeight
	for i=#eggs,1,-1 do local e=eggs[i] local d=e.Position-r.Position if Vector3.new(d.X,0,d.Z).Magnitude<1.15 and feet<e.Position.Y+.7 and feet>e.Position.Y-1.2 then
		table.remove(eggs,i) broke+=1 local p=e.Position e.Transparency=1
		bit(Vector3.new(.05,1.15,1.15),Color3.fromRGB(250,246,230),CFrame.new(p-Vector3.new(0,.2,0))*CFrame.Angles(0,0,math.pi/2),nil,Enum.PartType.Cylinder) bit(Vector3.new(.16,.5,.5),Color3.fromRGB(246,178,46),CFrame.new(p-Vector3.new(0,.15,0))*CFrame.Angles(0,0,math.pi/2),nil,Enum.PartType.Cylinder)
		for k=1,6 do local s=bit(Vector3.new(.3,.05,.24),Color3.fromRGB(244,239,224),CFrame.new(p)*CFrame.Angles(k,k*2,k)) s.Anchored=false s.CanCollide=true s.AssemblyLinearVelocity=Vector3.new(math.cos(k)*7,11,math.sin(k)*7) Debris:AddItem(s,7) end
		local best,bd for _,g in sweepers do if g.m.Name:find("goose") then local l=(g.hit.Position-p).Magnitude if not bd or l<bd then best,bd=g,l end end end
		if best then say(best.hit,({"HONK?!","...honk.","You monster.","That was Kevin."})[(broke-1)%4+1],3) end return end end
end)
for _,q in Tags:GetTagged("Act") do q.Triggered:Connect(function(who)
	if who~=player then return end local act=q:GetAttribute("Act") q.Enabled=false
	if act=="globe" then local s=snap(q.Parent.Parent) local v,a=13,0 while v>.05 do local dt=Run.Heartbeat:Wait() v*=math.exp(-dt*.75) a+=v*dt for _,k in s.rel do k[1].CFrame=s.base*CFrame.Angles(0,a,0)*k[2] end end
	elseif ACT[act] then ACT[act](q,q.Parent)
	elseif act=="vending" then local m=q.Parent.Parent local base=m:GetPivot() for i=1,10 do m:PivotTo(base*CFrame.Angles(0,0,math.sin(i*2.4)*.03)) task.wait(.03) end m:PivotTo(base)
		for i=1,3 do local p=Instance.new("Part") p.Shape=Enum.PartType.Cylinder p.Size=Vector3.new(.8,.5,.5) p.Color=({Color3.fromRGB(200,240,74),Color3.fromRGB(232,226,210),Color3.fromRGB(224,87,75)})[i] p.Material=Enum.Material.Metal p.CFrame=CFrame.new(q.Parent.Position+Vector3.new(.8,-1.4,(i-2)*.7)) p.AssemblyLinearVelocity=Vector3.new(14+i*3,14,(i-2)*6) p.Parent=workspace game:GetService("Debris"):AddItem(p,12) task.wait(.12) end task.wait(1) end
	q.Enabled=not q:GetAttribute("Done")
end) end
player:GetAttributeChangedSignal("InMenu"):Connect(function() if not inMenu() then for _,g in gates do g.Enabled=false end for _,q in Tags:GetTagged("Act") do if q:GetAttribute("Done") then q:SetAttribute("Done",nil) q.Enabled=true end end end end)
---------------------------------------------------------------- chases
-- Each scene: the stage it starts from, the route the bullies run, where they wait, and the camera reveal.
local V=Vector3.new
local SCENES={
	{stage=2,path={V(71,0,-73),V(-81,0,-73),V(-81,0,-104)},start={2,4.5,0.5},lane=4.5,speed=20.4,go=function(p) return p.Z<-62 end,early=function(p,s) return s==1 and p.Z<-40 end,
		cam=V(43,6.5,-75),look=V(65,4.2,-72.5),face=V(-1,0,0)},
	{stage=6,guard=true,path={V(-81,0,-347),V(-81,0,-314),V(-38,0,-314),V(74,0,-314)},start={3,5.5,1.5},lane=2.8,speed=21.6,hard=true,go=function() return true end,early=function(p,s) return s==5 and p.Z<-284 end,
		cam=V(-81,6.4,-312),look=V(-81,5,-342),face=V(1,0,0)},
}
for _,s in SCENES do s.len={0} for i=2,#s.path do s.len[i]=s.len[i-1]+(s.path[i]-s.path[i-1]).Magnitude end end
local function along(sc,d) -- position and direction at distance d
	local P,L=sc.path,sc.len d=math.clamp(d,0,L[#L])
	for i=2,#P do if d<=L[i] or i==#P then local dir=(P[i]-P[i-1]).Unit return P[i-1]+dir*(d-L[i-1]),dir end end
	return P[1],V(1,0,0)
end
local function project(sc,p) -- how far along the route is p
	local best,bd=0,1e9 p=V(p.X,0,p.Z)
	for i=2,#sc.path do local a,b=sc.path[i-1],sc.path[i] local ab=b-a local t=math.clamp((p-a):Dot(ab)/ab:Dot(ab),0,1) local d=(a+ab*t-p).Magnitude if d<bd then bd=d best=sc.len[i-1]+ab.Magnitude*t end end
	return best
end
local CAST=Storage:WaitForChild("Cast")
local RUNNERS={"Bully Tall","Bully Wide","Bully Quick"}
-- they are doing this for laughs, not because they care about space
local OPEN={{"Aww, is the little astronaut late?","Get his backpack!"},{"Going somewhere, moon boy?","Astronauts don't cry, do they?"}}
local TAUNTS={"HA! Look at him run!","You'll never be an astronaut!","Run, rocket boy!","Nice helmet... oh wait, that's your head!","Three, two, one... blast off!","Say hi to the aliens for us!"}
local hurdles=Tags:GetTagged("Hurdle")
local IDLE,WALK,RUN="http://www.roblox.com/asset/?id=507766388","http://www.roblox.com/asset/?id=507777826","http://www.roblox.com/asset/?id=507767714"
local crew,mode,scene,seen,clock,nextTaunt,hunting={},"off",nil,{},0,0,false
local function track(an,id) local a=Instance.new("Animation") a.AnimationId=id local t=an:LoadAnimation(a) t.Looped=true t.Priority=Enum.AnimationPriority.Movement return t end
local function play(b,k,speed) for n,t in b.tr do if n==k then if not t.IsPlaying then t:Play(.18) end t:AdjustSpeed(speed or 1) elseif t.IsPlaying then t:Stop(.18) end end end
local function bubble(b,text,secs) say(b.m.Head,text,secs,mode=="reveal") end
local function taunt() local b=crew[math.random(1,math.max(1,#crew))] if b then bubble(b,TAUNTS[math.random(1,#TAUNTS)],2.6) end end
local nextThrow=0
-- balled-up homework, thrown on the run. It never hurts; it just lands all round you.
local paper={Color3.fromRGB(247,244,234),Color3.fromRGB(247,244,234),Color3.fromRGB(246,226,122),Color3.fromRGB(221,235,240)}
local function throw(b,r)
	if b.low then return end b.arm=os.clock()
	task.delay(.16,function()
		if not b.m.Parent or not r.Parent then return end
		local from=b.pos+b.face*1.6+V(0,5.2,0) local far=(r.Position-from).Magnitude if far>75 then return end
		local t=math.clamp(far/58,.22,1) local sp_=scene and scene.hard and .4 or 1 local to=r.Position+r.AssemblyLinearVelocity*t*.95+V((math.random()*5-2.5)*sp_,math.random()*2.4-.4,(math.random()*5-2.5)*sp_)
		local p=Instance.new("Part") p.Name="Paper ball" p.Shape=Enum.PartType.Ball p.Size=V(.62,.62,.62) p.Color=paper[math.random(#paper)] p.Material=Enum.Material.Fabric p.CustomPhysicalProperties=PhysicalProperties.new(.02,.7,.45) p.CanTouch=false p.CFrame=CFrame.new(from)*CFrame.Angles(math.random()*6,math.random()*6,0)
		p.Parent=workspace p.AssemblyLinearVelocity=(to-from)/t+V(0,workspace.Gravity*t/2,0) p.AssemblyAngularVelocity=V(math.random(-20,20),math.random(-20,20),math.random(-20,20)) game:GetService("Debris"):AddItem(p,7)
	end)
end
local function spawnCrew()
	if #crew>0 then return end
	for i,n in RUNNERS do local src=CAST:FindFirstChild(n) if src then
		local m=src:Clone() m.Parent=workspace
		local r=m:WaitForChild("HumanoidRootPart") r.Anchored=true
		local hum=m:WaitForChild("Humanoid") local an=hum:FindFirstChildOfClass("Animator") or Instance.new("Animator",hum)
		crew[#crew+1]={m=m,r=r,stand=m:GetAttribute("Stand") or 3,tr={idle=track(an,IDLE),walk=track(an,WALK),run=track(an,RUN)},i=i,d=0,pos=V(0,0,0),face=V(1,0,0)}
	end end
end
-- they drop and slide under anything you have to slide under
local function dip(p) local k=0 for _,q in ducks do local l=q.CFrame:PointToObjectSpace(p+V(0,q.Position.Y,0)-V(0,p.Y,0)) if math.abs(l.Z)<q.Size.Z/2+1 then k=math.max(k,1-math.clamp((math.abs(l.X)-q.Size.X/2-1.4)/2.4,0,1)) end end return k end
local function put(b,y) local k=dip(b.pos) local p=b.pos+V(0,b.stand+(y or 0)-1.95*k,0) b.low=k>.4 b.r.CFrame=CFrame.lookAt(p,p+b.face)*CFrame.Angles(1.15*k,0,0) end
local function lane(sc,b,d) local p,dir=along(sc,d) return p+dir:Cross(V(0,1,0))*(b.i-2)*sc.lane,dir end
local function home() for _,b in crew do b.d=scene.start[b.i] local p,dir=lane(scene,b,b.d) b.pos=p b.face=(dir+dir:Cross(V(0,1,0))*(2-b.i)*.55).Unit put(b) play(b,"idle") end end
local function clear() for _,b in crew do b.m:Destroy() end table.clear(crew) end
local function quit() mode="off" scene=nil clear() end
chaseReset=function() if scene and mode~="stop" then if stage()==scene.stage then mode="wait" clock=0 home() elseif hunting then hunting=false mode="guard" home() else quit() end end end
local function hop(p)
	local y=0 for _,q in hurdles do local o=q.Position if math.abs(p.Z-o.Z)<q.Size.Z/2+3 then local d=math.abs(p.X-o.X) if d<5.5 then y=math.max(y,(q:GetAttribute("H")+1.4)*(1-(d/5.5)^2)) end end end return y
end
-- first chase only: the hall stops three times to teach run, slide and jump, with you and the three of them frozen
local BEATS={{keys={"SHIFT"},title="RUN!",text="Hold SHIFT to sprint",touch="Hold the RUN button to sprint"},
	{x=1,keys={"SHIFT","+","C"},title="SLIDE UNDER",text="While sprinting, press C to slide under the shutter",touch="While running, tap SLIDE to get under the shutter"},
	{x=-24,keys={"SHIFT","SPACE"},title="JUMP THE WATER",text="Keep sprinting and jump just before the puddle",touch="Keep running and jump just before the puddle"}}
local beatN,paused=0,false
local function lesson(bt)
	local _,_,r=parts() if not r then return end
	paused=true frozen=true slideT=0 local v=r.AssemblyLinearVelocity r.Anchored=true
	local kb=UIS.KeyboardEnabled local GOLD_=Color3.fromRGB(255,214,96)
	local f=UI.mk("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.38),Size=UDim2.fromOffset(660,kb and 226 or 160),BackgroundColor3=Color3.fromRGB(14,18,40),BackgroundTransparency=.2,BorderSizePixel=0,ZIndex=5},gui)
	UI.mk("UICorner",{CornerRadius=UDim.new(0,18)},f) UI.mk("UIStroke",{Thickness=3,Color=GOLD_},f) local sc_=UI.mk("UIScale",{Scale=.5*math.clamp(cam.ViewportSize.X/1150,.62,1.2)},f)
	Tween:Create(sc_,TweenInfo.new(.25,Enum.EasingStyle.Back),{Scale=math.clamp(cam.ViewportSize.X/1150,.62,1.2)}):Play()
	UI.title(f,bt.title,58,GOLD_,{AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,12),ZIndex=6})
	if kb then local k=UI.keys(f,bt.keys,56) k.AnchorPoint=Vector2.new(.5,0) k.Position=UDim2.new(.5,0,0,86) for _,d in k:GetDescendants() do if d:IsA("GuiObject") then d.ZIndex=7 end end end
	UI.type(f,kb and bt.text or bt.touch,24,{AnchorPoint=Vector2.new(.5,1),Position=UDim2.new(.5,0,1,-22),ZIndex=6})
	local bar=UI.mk("Frame",{AnchorPoint=Vector2.new(0,1),Position=UDim2.new(0,18,1,-10),Size=UDim2.new(1,-36,0,5),BackgroundColor3=GOLD_,BorderSizePixel=0,ZIndex=6},f) UI.mk("UICorner",{CornerRadius=UDim.new(1,0)},bar)
	local HOLD=bt.x and 2.6 or 3 Tween:Create(bar,TweenInfo.new(HOLD,Enum.EasingStyle.Linear),{Size=UDim2.new(0,0,0,5)}):Play()
	local t0=os.clock() while os.clock()-t0<HOLD and not inMenu() do task.wait() end f:Destroy()
	local _,_,r2=parts() if r2 then r2.Anchored=false r2.AssemblyLinearVelocity=v end frozen=false paused=false
end
local function reveal(sc)
	mode="reveal" seen[sc]=true
	local c,h,r=parts() if not r then mode="wait" return end
	frozen=true slideT=0 cam.CameraType=Enum.CameraType.Scriptable
	Tween:Create(cam,TweenInfo.new(.55,Enum.EasingStyle.Sine),{CFrame=CFrame.lookAt(sc.cam,sc.look)}):Play()
	task.wait(.8) for _,b in crew do local _,dir=along(sc,b.d) b.face=dir end
	local L=OPEN[sc.guard and 2 or 1] if crew[1] then bubble(crew[1],L[1],1.6) end task.wait(1.3) if crew[2] then bubble(crew[2],L[2],3.4) end task.wait(.5) for _,b in crew do play(b,"walk",1) end
	local t0=os.clock() while os.clock()-t0<.9 do local dt=Run.RenderStepped:Wait() for _,b in crew do b.d+=4.5*dt b.pos=lane(sc,b,b.d) put(b) end end
	local _,_,r2=parts() r2=r2 or r
	if r2.Parent then r2.CFrame=CFrame.lookAt(r2.Position,r2.Position+sc.face) end
	local tw=Tween:Create(cam,TweenInfo.new(.4,Enum.EasingStyle.Sine),{CFrame=CFrame.lookAt(r2.Position-sc.face*11+V(0,5,0),r2.Position+V(0,1.5,0))}) tw:Play() tw.Completed:Wait()
	cam.CameraType=Enum.CameraType.Custom
	if sc==SCENES[1] then beatN=1 lesson(BEATS[1]) else hint("run",{"SHIFT","Sprint","C","Slide while sprinting"},7) end
	frozen=false mode="run" clock=0 nextTaunt=1.2 nextThrow=1
end
Run.PreSimulation:Connect(function() for _,b in crew do if b.arm then local t=(os.clock()-b.arm)/.42 if t>=1 then b.arm=nil else if b.sh==nil then b.sh=false for _,d in b.m:GetDescendants() do if d.Name=="RightShoulder" and (d:IsA("Motor6D") or d:IsA("AnimationConstraint")) then b.sh=d end end end if b.sh then b.sh.Transform=CFrame.Angles(t<.38 and 2.9*math.sin(t/.38*math.pi/2) or 2.9-2.5*(t-.38)/.62,0,0) end end end end end)
Run.Heartbeat:Connect(function(dt)
	dt=math.min(dt,.1)
	local c,h,r=parts() local s=stage()
	if r then
		local p=r.Position if p.Y<(p.X>2050 and -60 or -25) and not busy then task.spawn(reset) end
	end
	local hot=mode=="run" or mode=="reveal" if player:GetAttribute("Chased")~=hot then player:SetAttribute("Chased",hot) end -- the music listens for this
	if inMenu() then return end
	if mode=="off" then
		if not r then return end
		for _,sc in SCENES do
			if s==sc.stage then scene=sc spawnCrew() home() mode="wait" clock=0 return
			elseif sc.early(r.Position,s) then if scene~=sc then scene=sc spawnCrew() home() end return end
		end
		if scene then quit() end
	elseif mode=="wait" then
		if s>scene.stage then if scene.guard and s==scene.stage+1 then mode="guard" home() else quit() end return end
		if not r then return end
		clock+=dt
		if scene.go(r.Position) and not busy then if not seen[scene] then task.spawn(reveal,scene) elseif clock>.6 then mode="run" clock=0 nextTaunt=.4 nextThrow=.8 end end
	elseif mode=="run" then
		if paused then for _,b in crew do play(b,b.low and "idle" or "run",0) end return end
		clock+=dt
		if hunting then if s~=scene.stage+1 or not r or r.Position.X>62 or r.Position.Z<-324.5 then hunting=false mode="stop" clock=0 return end
		elseif s>scene.stage then mode="stop" clock=0 return end
		if not r then return end
		local nb=scene==SCENES[1] and beatN>=1 and BEATS[beatN+1] if nb and r.Position.X<nb.x and (h.FloorMaterial~=Enum.Material.Air or r.Position.X<nb.x-4) and not busy then beatN+=1 task.spawn(lesson,nb) return end
		if clock>nextThrow and crew[1] then nextThrow=clock+(scene.hard and .3+math.random()*.5 or .45+math.random()*.8) throw(crew[math.random(1,#crew)],r) end
		if clock>nextTaunt then nextTaunt=clock+2.4+math.random() taunt() end
		local p=r.Position local target=project(scene,p)
		for _,b in crew do
			local speed=(scene.speed-b.i*.15)*math.clamp(clock/.5,.35,1)
			local flat=V(p.X-b.pos.X,0,p.Z-b.pos.Z) local goal
			if flat.Magnitude<(scene.hard and 18 or 9) then goal=V(p.X,0,p.Z)+(scene.hard and V(r.AssemblyLinearVelocity.X,0,r.AssemblyLinearVelocity.Z)*.25 or V(0,0,0)) else goal=lane(scene,b,project(scene,b.pos)+(target>=project(scene,b.pos) and 6 or -6)) end
			local to=goal-b.pos
			if to.Magnitude>.2 then local dir=to.Unit b.pos+=dir*math.min(speed*dt,to.Magnitude) b.face=b.face:Lerp(dir,math.min(1,dt*10)).Unit end
			local y=hop(b.pos) put(b,y) play(b,b.low and "idle" or "run",y>.4 and .35 or speed/16)
			if flat.Magnitude<(scene.hard and 3.6 or 3) and math.abs(y+3-p.Y)<5.5 and not busy then task.spawn(reset) return end
		end
	elseif mode=="stop" then
		clock+=dt
		if scene.guard and s>scene.stage+1 then quit() return end
		local allHome=true
		for _,b in crew do
			if clock<.45 then b.pos+=b.face*(16*(1-clock/.45))*dt put(b) play(b,"walk",1.2) allHome=false
			elseif clock<2.2 then put(b) play(b,"idle") allHome=false
			else
				local d=project(scene,b.pos) local goal=d>scene.start[b.i]+1 and lane(scene,b,math.max(scene.start[b.i],d-6)) or nil
				if goal then allHome=false local to=goal-b.pos local sp=scene.guard and 13 or 7 if to.Magnitude>.1 then b.face=b.face:Lerp(to.Unit,math.min(1,dt*6)).Unit b.pos+=to.Unit*math.min(sp*dt,to.Magnitude) end put(b,hop(b.pos)) play(b,sp>10 and "run" or "walk",sp>10 and .8 or 1.1) else put(b) play(b,"idle") end
			end
		end
		if scene.guard then if allHome then mode="guard" home() end elseif clock>7 then quit() end
		if scene and scene.guard and clock>3 and r and mode=="stop" and s==scene.stage+1 and r.Position.X<40 and r.Position.Z>-324 then for _,b in crew do if (b.pos-V(r.Position.X,0,r.Position.Z)).Magnitude<30 then hunting=true mode="run" clock=0 nextTaunt=.2 nextThrow=.8 return end end end
	elseif mode=="guard" then -- back on the door; anyone they spot gets chased again
		if s~=scene.stage+1 then quit() return end
		if r and not busy and r.Position.X<-30 and r.Position.X>-400 and r.Position.Z<-288 and r.Position.Z>-324 then hunting=true mode="run" clock=0 nextTaunt=.2 nextThrow=.8 end
	end
end)
---------------------------------------------------------------- finish: confetti at the bus
local done={}
-- black card between chapters, then you are standing somewhere else
local function travel(title,sub)
	while busy do task.wait() end busy=true hold=nil slideT=0 local c,_,r=parts() if r then r.Anchored=true end
	Tween:Create(black,TweenInfo.new(.5),{BackgroundTransparency=0}):Play() task.wait(.55)
	local made={} for i,q in {{title,44,Enum.Font.GothamBlack,-22},{sub,21,Enum.Font.GothamMedium,28}} do local t=Instance.new("TextLabel") t.BackgroundTransparency=1 t.Size=UDim2.new(.9,0,0,60) t.AnchorPoint=Vector2.new(.5,.5) t.Position=UDim2.new(.5,0,.5,q[4]) t.Text=q[1] t.TextSize=q[2] t.Font=q[3] t.TextColor3=i==1 and Color3.fromRGB(246,211,107) or Color3.new(1,1,1) t.TextTransparency=1 t.ZIndex=5 t.Parent=gui made[i]=t Tween:Create(t,TweenInfo.new(.5),{TextTransparency=0}):Play() end
	task.wait(.3) c,_,r=parts() local p=pad(stage()) if r and p then local cf=p.Trigger.CFrame*CFrame.new(0,-1.2,0) r.Anchored=true c:PivotTo(cf) cam.CFrame=CFrame.lookAt(cf.Position-cf.LookVector*11+Vector3.new(0,5,0),cf.Position+Vector3.new(0,1.5,0)) end
	task.wait(2.2) for _,t in made do Tween:Create(t,TweenInfo.new(.4),{TextTransparency=1}):Play() end task.wait(.4) for _,t in made do t:Destroy() end
	if r and r.Parent then r.Anchored=false r.AssemblyLinearVelocity=Vector3.zero end Tween:Create(black,TweenInfo.new(.6),{BackgroundTransparency=1}):Play() busy=false
end
local CARD={[11]={"TEN YEARS LATER","Halley University"},[16]={"ASTRONAUT TRAINING","The Jupiter Program"},[24]={"LAUNCH DAY","Cape Canaveral, Florida"},[31]={"JUPITER","Nobody has ever stood here before"}}
local last=stage()
local function onStage()
	local from=last last=stage() paint() if last<from then table.clear(done) end
	if stage()==1 then hint("sprint",{"SHIFT","Sprint"},5) elseif stage()==3 then hint("duck",{"C","Crouch","SHIFT + C","Slide"},6) elseif stage()==7 then hint("hang",{"SPACE","Jump to grab bars and the zip line"},7) end
	if CARD[stage()] and from==stage()-1 and not inMenu() then task.spawn(travel,CARD[stage()][1],CARD[stage()][2]) end
	if stage()==10 then hint("bus",{"YOU MADE IT","Hop on the bus"},8) elseif stage()==12 then hint("robots",{"LOOK BOTH WAYS","Robots have right of way"},5) elseif stage()==16 then hint("race",{"RACE","Beat Joe, Jynxzi and Speed round the track to the finish"},7) elseif stage()==17 then hint("crawl",{"C","Crawl. Stand up and you're shot"},7) elseif stage()==18 then hint("fly",{"READY ROOM","Rifle range first, then your jet"},6) elseif stage()==19 then hint("suits",{"E","Take any suit"},5) elseif stage()==20 then hint("dive",{"W","Swim where you look","SPACE","Up","C","Down"},10) elseif stage()==21 then hint("rig",{"HARNESS ON","It carries most of your weight"},6) elseif stage()==22 then hint("rig2",{"2.5 G","Sprint into short jumps. Leave a ring when it lights"},8) elseif stage()==23 then hint("end",{"ASTRONAUT CASE","Tell the director when you're ready for launch day"},14) end
	if (stage()==10 or stage()==23) and not done[stage()] then done[stage()]=true
		local m=pad(stage()) local at=Instance.new("Attachment") at.Position=Vector3.new(0,9,0) at.Parent=m.Trigger
		for _,c in {GREEN,AMBER,Color3.fromRGB(105,183,201),Color3.fromRGB(224,87,75)} do local e=Instance.new("ParticleEmitter") e.Color=ColorSequence.new(c) e.Size=NumberSequence.new(.28) e.Lifetime=NumberRange.new(2,3.5) e.Speed=NumberRange.new(12,20) e.SpreadAngle=Vector2.new(70,70) e.Acceleration=Vector3.new(0,-16,0) e.RotSpeed=NumberRange.new(-260,260) e.Rate=0 e.Parent=at e:Emit(45) end
	end
end
player:GetAttributeChangedSignal("Stage"):Connect(onStage) onStage()
-- back to the menu mid-chase: send the bullies home. Starting a stage again: they get their entrance back
player:GetAttributeChangedSignal("InMenu"):Connect(function() if scene then quit() end hunting=false if inMenu() then hold=nil slideT=0 else table.clear(seen) if stage()==11 then hint("walk2",{"SHIFT","Sprint"},5) end end end)
player.CharacterAdded:Connect(function() if cam.CameraType==Enum.CameraType.Scriptable and mode~="reveal" then cam.CameraType=Enum.CameraType.Custom end if chaseReset then chaseReset() end end)

-- afternoon at school, sunset for everything after it
do local RS=game:GetService("ReplicatedStorage") local Mood=require(RS:WaitForChild("Mood")) local function sync() if not inMenu() and stage()<24 then Mood.stage(stage()) end end player:GetAttributeChangedSignal("InMenu"):Connect(sync) player:GetAttributeChangedSignal("Stage"):Connect(sync) sync() end
-- life: strollers on their rounds, hands that move when people talk, doors that see you coming, planes made of homework
do local function clip(m,id,pr,loop) local h=m:FindFirstChildOfClass("Humanoid") local an=h and h:FindFirstChildOfClass("Animator") if not an then return end local a=Instance.new("Animation") a.AnimationId="http://www.roblox.com/asset/?id="..id local ok,t=pcall(function() return an:LoadAnimation(a) end) if not ok then return end t.Priority=pr t.Looped=loop return t end
	for _,m in Tags:GetTagged("Stroller") do task.spawn(function() local pts={} for _,s in m:GetAttribute("Route"):split("|") do local v=s:split(",") pts[#pts+1]=Vector3.new(tonumber(v[1]),tonumber(v[2]),tonumber(v[3])) end local y=m:GetPivot().Position.Y local sp=m:GetAttribute("Pace") local k,pos=2,pts[1] local dir=(pts[2]-pts[1]).Unit local tr,going local home=m:GetPivot()
		Run.Heartbeat:Connect(function(dt) local _,_,r=parts() if not r or inMenu() or (r.Position-pos).Magnitude>150 then if going then going=false if tr then tr:Stop(.2) end end return end tr=tr or clip(m,507777826,Enum.AnimationPriority.Action3,true)
			local to=pts[k]-pos to=Vector3.new(to.X,0,to.Z) if to.Magnitude<.4 then k=k%#pts+1 return end local want_=to.Unit local ahead=r.Position-pos ahead=Vector3.new(ahead.X,0,ahead.Z) local blocked=ahead.Magnitude<4.2 and ahead.Unit:Dot(want_)>.3 and math.abs(r.Position.Y-y)<5
			if blocked==(going==true) then going=not blocked if tr then if going then tr:Play(.2,1,sp/7.4) else tr:Stop(.25) end end end dir=(dir+(want_-dir)*math.min(1,dt*6)) dir=dir.Magnitude>.05 and dir.Unit or want_ if going then pos+=want_*math.min(to.Magnitude,sp*dt) end local p=Vector3.new(pos.X,y,pos.Z) m:PivotTo(CFrame.lookAt(p,p+dir)) end) end) end
	-- now and then somebody standing about waves, points, laughs
	task.spawn(function() local folk={} for _,m in school.People:GetChildren() do local n=m.Name if m:GetAttribute("Anim") and not m:GetAttribute("Anim"):find("2506281703") and not m:HasTag("Stroller") and (n:find("^College student") or n:find("^Stall") or n:find("^Rival") or n:find("^Ground crew") or n=="Hall porter" or n=="Professor" or n=="Astronomer" or n=="Recruiter" or n:find("^Gallery") or n:find("^Suit tech") or n=="Crew chief") then folk[#folk+1]=m end end
		local G={507770239,507770453,507770818,507770677,507770239} local rng=Random.new() while task.wait(rng:NextNumber(.7,1.7)) do local _,_,r=parts() if r and not inMenu() then local near={} for _,m in folk do if (m:GetPivot().Position-r.Position).Magnitude<55 then near[#near+1]=m end end local m=near[#near>0 and rng:NextInteger(1,#near) or 1] if m and not m:GetAttribute("Busy") then m:SetAttribute("Busy",true) local t=clip(m,G[rng:NextInteger(1,#G)],Enum.AnimationPriority.Action2,false) if t then t:Play(.3,.9,.85) task.delay(rng:NextNumber(1.8,3),function() t:Stop(.4) task.wait(.5) t:Destroy() m:SetAttribute("Busy",nil) end) end end end end end)
	-- Match the entrance leaves at the far end, behind the existing lock shutter.
	-- Each pair senses its own threshold, including the approach from the stairs.
	do
		local groups={}
		local gate=school.Observatory["Dome door"]
		local function register(m,exit)
			local key=exit and "out" or "in"
			local group=groups[key]
			if not group then
				local hiss=Instance.new("Sound")
				hiss.SoundId="rbxassetid://133363036718624" hiss.Volume=.12 hiss.PlaybackSpeed=.5
				hiss.Parent=m.PrimaryPart
				group={leaves={},mid=Vector3.zero,hiss=hiss,u=0,on=false,exit=exit}
				groups[key]=group
			end
			local pos=m.PrimaryPart.Position
			local off=m:GetAttribute("Offset")
			group.mid=Vector3.new(gate.Position.X,pos.Y,pos.Z)
			table.insert(group.leaves,{model=m,base=m:GetPivot(),offset=off})
		end
		for _,m in Tags:GetTagged("SlideDoor") do
			local leaf=m:Clone()
			register(m,false)
			leaf:RemoveTag("SlideDoor")
			leaf.Name="Observatory exit"
			leaf:PivotTo(m:GetPivot()+Vector3.new(0,0,gate.Position.Z-.8-m.PrimaryPart.Position.Z))
			leaf.Parent=gate.Parent
			register(leaf,true)
		end
		Run.Heartbeat:Connect(function(dt)
			local _,_,r=parts()
			if not r then return end
			for _,group in groups do
				local d=(r.Position-group.mid).Magnitude
				local on=(not group.exit or not gate.CanCollide) and d<(group.on and 15 or 12)
				if on~=group.on then group.on=on group.hiss:Play() end
				local u=math.clamp(group.u+(on and dt or -dt)/.5,0,1)
				if u~=group.u then
					group.u=u
					local k=u*u*(3-2*u)
					for _,leaf in group.leaves do leaf.model:PivotTo(leaf.base+leaf.offset*k) end
				end
			end
		end)
	end

	for i,p in Tags:GetTagged("PaperPlane") do local W=Color3.fromRGB(248,246,238) local ps={} for _,s in {-1,1} do local w=Instance.new("WedgePart") w.Anchored=true w.CanCollide=false w.CanQuery=false w.CanTouch=false w.CastShadow=false w.Material=Enum.Material.SmoothPlastic w.Color=s<0 and W or Color3.fromRGB(226,226,222) w.Size=Vector3.new(.04,.62,1.5) w.Parent=workspace ps[#ps+1]={w,CFrame.Angles(0,0,s*1.25)*CFrame.new(0,-.31,0)*CFrame.Angles(0,0,math.pi)} end local c0=p.Position local t=i*2.1
		Run.Heartbeat:Connect(function(dt) local _,_,r=parts() if not r or (r.Position-c0).Magnitude>110 then return end t+=dt local a=t*(.5+i*.06)*(i%2==0 and -1 or 1) local R=9+i*1.6 local function at(b) return c0+Vector3.new(math.cos(b)*R,math.sin(b*2+i)*1.4,math.sin(b)*R*.8) end local q=at(a) local cf=CFrame.lookAt(q,at(a+(i%2==0 and -.05 or .05)))*CFrame.Angles(0,0,i%2==0 and -.5 or .5) for _,k in ps do k[1].CFrame=cf*k[2] end end) end
end

do local dp=school:FindFirstChild("Dive pool") local gl={} for _,d in dp and dp:GetDescendants() or {} do if d.Name=="Observation glass" or d.Name=="Control room glass" then gl[#gl+1]=d end end local was=false
	Run.Heartbeat:Connect(function() local p=cam.CFrame.Position local on=stage()>=19 and stage()<=21 and p.Y<-.2 and math.abs(p.X-2200)<34 and p.Z<-940 and p.Z>-1080 if on~=was then was=on for _,d in gl do d.LocalTransparencyModifier=on and 1 or 0 end end end) end

_G.J11={UI=UI,say=say,parts=parts,stage=stage,inMenu=inMenu,chips=chips,gui=gui,black=black,freeze=function(b) frozen=b if b then slideT=0 hold=nil end end,idle=function() return not busy and not limp end,low=function() return low end}
