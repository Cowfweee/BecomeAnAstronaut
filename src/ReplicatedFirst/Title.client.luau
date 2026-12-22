-- Title screen and stage select. Everything here is local to the player looking at it.
-- To add a stage: give it a row in STAGES here and an entry in STAGE_START in SchoolServer.
local PLANET="rbxassetid://120523852472532"
local STAGES={
	{n="1",name="THE SCHOOL",line="Get to the bus.",parts="10 checkpoints"},
	{n="2",name="COLLEGE",line="Ten years later.",parts="5 checkpoints"},
	{n="3",name="TRAINING",line="Earn your seat.",parts="8 checkpoints"},
	{n="4",name="THE MISSION",line="Earth to Jupiter.",parts="7 checkpoints"},
	{n="5",name="JUPITER",line="Get the radio to the summit.",parts="6 checkpoints"},
}
local Players,Run,Tween,UIS=game:GetService("Players"),game:GetService("RunService"),game:GetService("TweenService"),game:GetService("UserInputService")
local RF,Light,SG,GS,SS=game:GetService("ReplicatedFirst"),game:GetService("Lighting"),game:GetService("StarterGui"),game:GetService("GuiService"),game:GetService("SoundService")
local PPS,Content=game:GetService("ProximityPromptService"),game:GetService("ContentProvider")
local player=Players.LocalPlayer player:SetAttribute("InMenu",true)
local V,C,A,V2,rgb=Vector3.new,CFrame.new,CFrame.Angles,Vector2.new,Color3.fromRGB
local CREAM,ORANGE,INK,MUTE=rgb(247,238,219),rgb(242,150,62),rgb(8,9,18),rgb(172,168,168)
local WIDE,BOLD,MED=Enum.Font.FredokaOne,Enum.Font.FredokaOne,Enum.Font.GothamBold
local NAVY,GREEN,YELLOW=rgb(24,30,66),rgb(74,190,84),rgb(255,208,70)
---------------------------------------------------------------- interface kit
local function mk(class,props,parent) local o=Instance.new(class) for k,v in props do o[k]=v end o.Parent=parent return o end
local function tw(o,t,p,style) local w=Tween:Create(o,TweenInfo.new(t,style or Enum.EasingStyle.Quint,Enum.EasingDirection.Out),p) w:Play() return w end
local gui=mk("ScreenGui",{Name="Title",IgnoreGuiInset=true,ResetOnSpawn=false,DisplayOrder=100,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},player:WaitForChild("PlayerGui"))
local shade=mk("Frame",{Size=UDim2.fromScale(1,1),BackgroundColor3=INK,BorderSizePixel=0,ZIndex=1},gui)
local side=mk("Frame",{Size=UDim2.fromScale(.72,1),BackgroundColor3=INK,BorderSizePixel=0,ZIndex=2},gui)
mk("UIGradient",{Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.35),NumberSequenceKeypoint.new(.45,.7),NumberSequenceKeypoint.new(1,1)})},side)
local stageView=mk("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ZIndex=3},gui)
local scale=mk("UIScale",{},stageView)
local over=mk("Frame",{Size=UDim2.fromScale(1,1),BackgroundColor3=INK,BorderSizePixel=0,ZIndex=20},gui) -- loading, and the cut between menu and game
local overScale
local cam=workspace.CurrentCamera
local function fit() local v=workspace.CurrentCamera.ViewportSize local s=math.clamp(math.min(v.X/1280,v.Y/720),.42,2) scale.Scale=s stageView.Size=UDim2.fromScale(1/s,1/s) if overScale then overScale.Scale=s end end
local function text(p,t,font,size,col,pos,o) local l=mk("TextLabel",{BackgroundTransparency=1,Text=t,Font=font,TextSize=size,TextColor3=col,Position=pos,Size=UDim2.fromOffset(620,size*1.25),TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center},p) for k,v in o or {} do l[k]=v end return l end
-- chunky lettering: dark block behind, thick outline, then a face striped like the planet
local function bands(l) l.TextColor3=Color3.new(1,1,1) local K=ColorSequenceKeypoint.new mk("UIGradient",{Rotation=90,Color=ColorSequence.new({K(0,rgb(255,246,226)),K(.30,rgb(255,232,190)),K(.34,rgb(240,140,62)),K(.47,rgb(226,108,48)),K(.51,rgb(255,240,210)),K(.60,rgb(255,232,190)),K(.64,rgb(232,120,56)),K(.74,rgb(244,158,86)),K(1,rgb(255,214,150))})},l) end
local function chunky(p,t,size,pos,face,o) local box=mk("Frame",{BackgroundTransparency=1,Position=pos,Size=UDim2.fromOffset(700,size*1.2)},p) for k,v in o or {} do box[k]=v end
	for i=5,0,-1 do local l=mk("TextLabel",{BackgroundTransparency=1,Text=t,Font=WIDE,TextSize=size,TextColor3=i==0 and (face or Color3.new(1,1,1)) or NAVY,Position=UDim2.fromOffset(0,i*size*.018),Size=UDim2.fromScale(1,1),TextXAlignment=(o and o.AnchorPoint) and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,ZIndex=10-i},box) mk("UIStroke",{Thickness=size*.055,Color=NAVY,LineJoinMode=Enum.LineJoinMode.Round},l) if i==0 and not face then bands(l) end end return box end
---------------------------------------------------------------- loading card
local load=mk("Frame",{AnchorPoint=V2(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(520,120),BackgroundTransparency=1,ZIndex=21},over) overScale=mk("UIScale",{},load) fit()
local lt=text(load,"JUPITER 2011",WIDE,48,CREAM,UDim2.new(0,0,0,0),{Size=UDim2.new(1,0,0,60),TextXAlignment=Enum.TextXAlignment.Center,ZIndex=22}) bands(lt)
local track=mk("Frame",{AnchorPoint=V2(.5,0),Position=UDim2.new(.5,0,0,82),Size=UDim2.fromOffset(300,14),BackgroundColor3=rgb(44,48,84),BorderSizePixel=0,ZIndex=22},load)
mk("UICorner",{CornerRadius=UDim.new(1,0)},track) local bar=mk("Frame",{Size=UDim2.fromScale(0,1),BackgroundColor3=ORANGE,BorderSizePixel=0,ZIndex=23},track) mk("UICorner",{CornerRadius=UDim.new(1,0)},bar)
tw(bar,1.2,{Size=UDim2.fromScale(.35,1)}) pcall(function() RF:RemoveDefaultLoadingScreen() end)
if not game:IsLoaded() then game.Loaded:Wait() end
local planet=mk("ImageLabel",{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Image=PLANET})
tw(bar,1,{Size=UDim2.fromScale(.7,1)}) local RS=game:GetService("ReplicatedStorage") local Assets,Info,Planet,Suit=RS:WaitForChild("Assets",20),require(RS:WaitForChild("MeshInfo")),require(RS:WaitForChild("Planet")),require(RS:WaitForChild("Suit"))
-- wait for every layer of the planet, so nobody sees it arrive blurry
local want={planet} for _,d in Assets:GetChildren() do if d.Name:sub(1,1)=="J" or d.Name:sub(1,4)=="Moon" or d.Name:sub(1,4)=="Suit" then want[#want+1]=d end end pcall(function() Content:PreloadAsync(want) end)
local school=workspace:WaitForChild("School") cam=workspace.CurrentCamera cam:GetPropertyChangedSignal("ViewportSize"):Connect(fit) fit()
---------------------------------------------------------------- the space set: a black box far above the map
local HOME=V(0,14000,0)
local set=mk("Folder",{Name="Title set"},workspace)
local Mood=require(RS:WaitForChild("Mood"))
local inSpace=false local view,viewT="space",0 local dip local crew5 local hide5={} local going=false
local function lighting(space)
	inSpace=space
	if space then Mood.set("space") elseif view==4 then Mood.set("space") elseif view==5 then Mood.set("storm") else Mood.stage(view==1 and 0 or type(view)=="number" and 11 or player:GetAttribute("Stage") or 0) end
end
lighting(true)
-- turn the whole set so the real sun shines in from camera left, where the painted planet is lit from
local sun,wantL=Light:GetSunDirection(),V(-.80,.34,.50).Unit
local ax=wantL:Cross(sun) local F=C(HOME)*(ax.Magnitude>1e-4 and CFrame.fromAxisAngle(ax.Unit,math.acos(math.clamp(wantL:Dot(sun),-1,1))) or C())
local function prop(size,cf,col,mat,shape,parent) return mk("Part",{Anchored=true,CanCollide=false,CanQuery=false,CanTouch=false,CastShadow=false,Size=size,CFrame=F*cf,Color=col,Material=mat or Enum.Material.SmoothPlastic,Shape=shape or Enum.PartType.Block,TopSurface=0,BottomSurface=0},parent or set) end
local rng=Random.new(2011) local stars={}
for i=1,260 do local z=-rng:NextNumber(560,860) local s=rng:NextNumber()^4*2+.55 stars[i]={prop(V(s,s,s),C(rng:NextNumber(-.82,.82)*-z,rng:NextNumber(-.46,.46)*-z,z),i%7==0 and rgb(255,214,170) or i%5==0 and rgb(176,204,255) or rgb(255,255,255),Enum.Material.Neon,Enum.PartType.Ball),rng:NextNumber(0,6),rng:NextNumber(.5,1.6)} end
local PC,PR=V(98,6,-430),128
local disc=prop(V(1,1,.2)*1,C(PC+V(0,0,-30)),INK) disc.Size=V(PR*2/.86*1.035,PR*2/.86*1.035,.2) disc.Transparency=1 local dg=mk("SurfaceGui",{Face=Enum.NormalId.Back,SizingMode=Enum.SurfaceGuiSizingMode.FixedSize,CanvasSize=V2(1024,1024),LightInfluence=0,MaxDistance=5000},disc) planet.Parent=dg -- only its glow shows, round the edge
local layers=Planet.build(set,PR,Info,Assets,{spot=-.38}) local TILT=C(PC)*A(.06,0,-.16)
local function moon(n,k) local q=Info[n] local p=Assets:FindFirstChild(n):Clone() p.Anchored=true p.CanCollide=false p.CanQuery=false p.CastShadow=false p.Size=V(q[1],q[2],q[3])*k p.Material=Enum.Material.SmoothPlastic p.Color=Color3.new(1,1,1) p.Parent=set return p end
local io,europa=moon("MoonIo",8),moon("MoonGanymede",11.5)
-- what fell out of the backpack
local junk={}
local function item(pos,spin,list) local m=mk("Folder",{Name="Drifting"},set) local ps={} for i,q in list do ps[i]={prop(q[1],C(),q[3],q[4],q[5],m),q[2]} end junk[#junk+1]={p=pos,s=spin,ps=ps,o=rng:NextNumber(0,6)} end
local W,F_=Enum.Material.Wood,Enum.Material.Fabric local CY,BALL=Enum.PartType.Cylinder,Enum.PartType.Ball
item(V(11.2,-4.2,-30),V(.13,.2,.06),{{V(2.6,3.1,1.3),C(),rgb(196,64,52),F_},{V(2.1,1.5,.5),C(0,-.5,-.85),rgb(168,50,42),F_},{V(2.65,.14,1.36),C(0,.75,0),rgb(242,196,92)},{V(.35,2.5,.2),C(-.75,0,.75),rgb(60,40,40),F_},{V(.35,2.5,.2),C(.75,0,.75),rgb(60,40,40),F_},{V(.8,.2,.3),C(0,1.65,0),rgb(60,40,40),F_}})
item(V(3.4,-5.6,-27),V(.22,-.1,.16),{{V(1.7,.12,2.2),C(0,.2,0),rgb(47,107,116)},{V(1.7,.12,2.2),C(0,-.2,0),rgb(47,107,116)},{V(1.6,.3,2.08),C(.04,0,0),rgb(244,236,214)},{V(.12,.5,2.2),C(-.85,0,0),rgb(38,88,96)}})
item(V(14.5,1.6,-36),V(.3,.14,-.2),{{V(2.2,.26,.26),C(),rgb(242,186,60),nil,CY},{V(.3,.27,.27),C(-1.2,0,0),rgb(190,190,196),Enum.Material.Metal,CY},{V(.28,.26,.26),C(-1.45,0,0),rgb(226,120,120),nil,CY},{V(.3,.14,.14),C(1.2,0,0),rgb(228,196,150),W,CY}})
item(V(1.2,5.2,-33),V(-.16,.12,.25),{{V(1.1,1.1,1.1),C(),rgb(196,48,44),nil,BALL},{V(.4,.09,.09),C(0,.62,0)*A(0,0,1.4),rgb(94,66,44),W,CY},{V(.42,.08,.24),C(.24,.66,0)*A(0,0,.3),rgb(94,150,62)}})
-- you, in a helmet
local me,helmet,joints
local function avatar()
	local c=player.Character or player.CharacterAdded:Wait() local t0=os.clock() while not player:HasAppearanceLoaded() and os.clock()-t0<6 do task.wait(.1) end
	if not c:FindFirstChild("HumanoidRootPart") or not c:FindFirstChild("Head") then return end
	local was=c.Archivable c.Archivable=true local m=c:Clone() c.Archivable=was if not m then return end
	for _,d in m:GetDescendants() do if d:IsA("LuaSourceContainer") or d:IsA("ForceField") or d:IsA("Sound") or d:IsA("Tool") then d:Destroy() elseif d:IsA("BasePart") then d.CanCollide=false d.CanQuery=false d.CanTouch=false end end
	local h=m:FindFirstChildOfClass("Humanoid") h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None h.HealthDisplayType=Enum.HumanoidHealthDisplayType.AlwaysOff h.PlatformStand=true h.EvaluateStateMachine=false
	m.Name="Title avatar" m.HumanoidRootPart.Anchored=true joints={}
	for _,d in m:GetDescendants() do if d:IsA("Motor6D") or d:IsA("AnimationConstraint") then joints[d.Name]=d end end
	m.Parent=set if me then me:Destroy() end me=m
	pcall(Suit.wear,m,{name=player.DisplayName:upper():sub(1,10),bright=.7})
end
---------------------------------------------------------------- cameras: one per stage, drifting slowly
local mouse=V2()
local band=school:FindFirstChild("School name band",true)
local function shot(dt)
	if crew5 then local on=view==5 and not going if on~=crew5:GetAttribute("On") then crew5:SetAttribute("On",on) crew5.Parent=on and workspace or RS for _,m in hide5 do for _,d in m:GetDescendants() do if d:IsA("BasePart") then d.LocalTransparencyModifier=on and 1 or 0 elseif d:IsA("ProximityPrompt") then end end end end end
	local t=os.clock() local sz=cam.ViewportSize local m=UIS:GetMouseLocation() local q=UIS.MouseEnabled and V2(math.clamp(m.X/sz.X*2-1,-1,1),math.clamp(m.Y/sz.Y*2-1,-1,1)) or V2(math.sin(t*.2)*.5,math.cos(t*.17)*.4) mouse=mouse:Lerp(q,math.min(1,dt*3)) viewT+=dt
	local k=1-math.exp(-viewT*.12) -- eases outward and never quite stops
	if view=="space" then return F*C(mouse.X*1.4,-mouse.Y*.8,0)*A(-mouse.Y*.012,-mouse.X*.02,0),40
	elseif view==1 and band then local cf=band.CFrame local from=cf*C(26-7*k,7-2*k,-60+8*k) local at=cf*C(11-2*k,-5,0) return CFrame.lookAt(from.Position,at.Position)*A(-mouse.Y*.012,-mouse.X*.02,0),52
	elseif view==2 then local o=V(620,0,-460) return CFrame.lookAt(o+V(-9+3*k,12-k,13-5*k),o+V(-13+2*k,8.6,-60))*A(-mouse.Y*.012,-mouse.X*.02,0),60 end
	local function pm(n,k,par) local p,r=Info.make(Assets,n,k) p.Anchored=true p.Parent=par return p,r end
	if view==4 then if not dip then local f=mk("Folder",{Name="Title ship"},workspace) dip={f=f,o=HOME+V(0,5000,0)} dip.l={} local p,r=pm("OCore",13,f) dip.l[1]={p,r} p,r=pm("ORing",13,f) dip.l[2]={p,r,true} dip.e={} for i=0,31 do local p_,r_=pm("EH"..i,1500,f) dip.e[i+1]={p_,r_} end end local cf=C(dip.o)*A(.1,.7,.12) for _,q in dip.l do q[1].CFrame=cf*(q[3] and A(0,0,t*.12) or C())*q[2] end for _,q in dip.e do q[1].CFrame=C(dip.o+V(-900,-1500,-2100))*A(.4,2+t*.004,0)*q[2] end return CFrame.lookAt(dip.o+V(-190+20*k,60,250-20*k),dip.o+V(-95,10,0))*A(-mouse.Y*.012,-mouse.X*.02,0),55 end
	if view==5 then local o=V(0,0,14000) if not crew5 and workspace:FindFirstChild("School") then crew5=mk("Folder",{Name="Title crew"},workspace) local sc=workspace.School local js=sc:FindFirstChild("Jupiter surface") local rp=RaycastParams.new() rp.FilterType=Enum.RaycastFilterType.Include rp.FilterDescendantsInstances={workspace.Terrain} local function gy(x,z) local h=workspace:Raycast(o+V(x,60,z),V(0,-120,0),rp) return h and h.Position.Y or 0 end
		for _,m in sc.People:GetChildren() do if m:HasTag("Squad") then hide5[#hide5+1]=m end end if js then for _,n in {"Lifeboat model"} do local m=js:FindFirstChild(n) if m then hide5[#hide5+1]=m end end end
		local src={} for _,m in hide5 do local w=m:GetAttribute("Who") if w then src[w]=m end end for i,q in {{"Joe",-13,22,.5},{"Speed",-7.6,18,.15},{"Joe",-1.4,20.4,-.1},{"Jynxzi",5,23.6,-.5}} do local m=src[q[1]] if m then m=m:Clone() for _,tg in m:GetTags() do m:RemoveTag(tg) end for _,d in m:GetDescendants() do if d:IsA("BasePart") then d.CanCollide=false d.Anchored=d.Name=="HumanoidRootPart" end end local h=m:FindFirstChildOfClass("Humanoid") if h then h.EvaluateStateMachine=false end m:PivotTo(C(o+V(q[2],gy(q[2],q[3])+(m:GetAttribute("Stand") or 3),q[3]))*A(0,q[4]+math.pi,0)) m.Parent=crew5 local an=h and h:FindFirstChildOfClass("Animator") if an then local a=Instance.new("Animation") a.AnimationId="http://www.roblox.com/asset/?id=507766388" local tr=an:LoadAnimation(a) tr.Looped=true tr:Play() tr.TimePosition=i*.7 end end end
		do local l=mk("Part",{Anchored=true,CanCollide=false,CanQuery=false,Transparency=1,Size=V(1,1,1),Position=o+V(-6,12,38)},crew5) mk("SpotLight",{Face=Enum.NormalId.Front,Angle=110,Range=60,Brightness=3.2,Color=Color3.fromRGB(255,226,196)},l) l.CFrame=CFrame.lookAt(l.Position,o+V(-4,3,16)) end for i,q in {{"AmmoCrate",2.2,-16.5,19,.4},{"AmmoCrate",2.2,-17.6,23.2,1.4},{"AmmoCrate",1.8,9.6,21,-.5},{"Uplink20",1.5,12,27,-.6}} do local p,r=pm(q[1],q[2],crew5) p.CFrame=C(o+V(q[3],gy(q[3],q[4])-.05,q[4]))*A(0,q[5],0)*r end end
		return CFrame.lookAt(o+V(-6+6*k,9.5-k,56-8*k),o+V(-12,9,0))*A(-mouse.Y*.012,-mouse.X*.02,0),58 end
	if view==3 then local o=V(2200,0,-460) return CFrame.lookAt(o+V(-10+4*k,13-k,40-8*k),o+V(2,11,-30))*A(-mouse.Y*.012,-mouse.X*.02,0),62 end
	return F,40
end
local function draw(dt)
	if player:GetAttribute("InMenu")==false then return end
	local cf,fov=shot(dt) cam.CameraType=Enum.CameraType.Scriptable cam.CFrame=cf cam.FieldOfView=fov cam.Focus=cf*C(0,0,-30)
	if not inSpace then return end
	local t=os.clock()
	for i,s in stars do if i%3==0 then s[1].Transparency=.35+.35*math.sin(t*s[3]+s[2]) end end
	Planet.step(layers,F*TILT,.045)
	local a=t*.07+2.4 io.CFrame=F*C(PC+V(math.cos(a)*215,math.sin(a)*-26+8,math.sin(a)*170))*A(.1,-a+t*.02,0) local b=t*.041+.6 europa.CFrame=F*C(PC+V(math.cos(b)*285,math.sin(b)*38-10,math.sin(b)*215))*A(-.1,-b,0)
	for _,j in junk do local base=F*C(j.p+V(math.sin(t*.21+j.o)*.5,math.sin(t*.33+j.o)*.6,0))*A(t*j.s.X+j.o,t*j.s.Y,t*j.s.Z) for _,q in j.ps do q[1].CFrame=base*q[2] end end
	if me and me.Parent and me:FindFirstChild("HumanoidRootPart") then
		me.HumanoidRootPart.CFrame=F*C(8.2+math.sin(t*.23)*.35,-1+math.sin(t*.41)*.5,-25)*A(.16+math.sin(t*.31)*.12,math.pi-.42+math.sin(t*.19)*.28,-.26+math.sin(t*.27)*.12)
	end
end
Run:BindToRenderStep("TitleCamera",Enum.RenderPriority.Camera.Value+20,draw)
-- floating, not standing to attention
Run.PreSimulation:Connect(function() if not (inSpace and joints) then return end local t=os.clock() local s,c=math.sin(t*.7),math.sin(t*.53+1)
	for n,r in {LeftShoulder=A(.5+.12*s,0,-.75-.1*c),RightShoulder=A(1.1+.14*c,0,.6+.12*s),LeftElbow=A(.55+.1*c,0,0),RightElbow=A(.5+.1*s,0,0),LeftHip=A(.55+.1*c,0,-.12),RightHip=A(.12+.12*s,0,.14),LeftKnee=A(-.85+.1*s,0,0),RightKnee=A(-.45+.1*c,0,0),Neck=A(.08*s,.1*c,0)} do local j=joints[n] if j then j.Transform=r end end end)
---------------------------------------------------------------- sounds
local tick_=mk("Sound",{SoundId="rbxasset://sounds/electronicpingshort.wav",Volume=.12},SS)
local function ping(p,v) tick_.PlaybackSpeed=p tick_.Volume=v or .12 tick_:Play() end
---------------------------------------------------------------- pages
local function page() return mk("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=false,ZIndex=4},stageView) end
local title,pick=page(),page()
local open_
local function show(p) if open_==p then return end local old=open_ open_=p
	if old then tw(old,.22,{Position=UDim2.fromOffset(-760,0)},Enum.EasingStyle.Quad,Enum.EasingDirection.In) task.delay(.22,function() if open_~=old then old.Visible=false end end) task.wait(.16) end
	p.Visible=true p.Position=UDim2.fromOffset(-760,0) tw(p,.55,{Position=UDim2.new()},Enum.EasingStyle.Back)
end
local function button(p,t,size,pos,solid,click)
	local col=solid and GREEN or rgb(70,96,190) local lip=mk("Frame",{Size=size,Position=pos,BackgroundColor3=col:Lerp(Color3.new(),.42),BorderSizePixel=0},p) mk("UICorner",{CornerRadius=UDim.new(0,16)},lip) mk("UIStroke",{Thickness=4,Color=NAVY},lip)
	local b=mk("TextButton",{Text=t,Font=BOLD,TextSize=solid and 34 or 20,TextColor3=Color3.new(1,1,1),BackgroundColor3=col,AutoButtonColor=false,Size=UDim2.new(1,0,1,-8),BorderSizePixel=0},lip) mk("UICorner",{CornerRadius=UDim.new(0,16)},b) mk("UIStroke",{Thickness=2.5,Color=col:Lerp(Color3.new(),.6),ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual},b)
	local s=mk("UIScale",{},lip) local function tint(c) tw(b,.15,{BackgroundColor3=c}) tw(lip,.15,{BackgroundColor3=c:Lerp(Color3.new(),.42)}) end b:SetAttribute("Col",col) b:GetAttributeChangedSignal("Col"):Connect(function() tint(b:GetAttribute("Col")) end)
	local function hot(on) local c=b:GetAttribute("Col") tint(on and c:Lerp(Color3.new(1,1,1),.16) or c) tw(s,.22,{Scale=on and 1.05 or 1},Enum.EasingStyle.Back) if on then ping(1.5,.05) end end
	b.MouseEnter:Connect(function() hot(true) end) b.MouseLeave:Connect(function() hot(false) b.Position=UDim2.new() end) b.SelectionGained:Connect(function() hot(true) end) b.SelectionLost:Connect(function() hot(false) end) b.MouseButton1Down:Connect(function() b.Position=UDim2.fromOffset(0,6) end) b.MouseButton1Up:Connect(function() b.Position=UDim2.new() end)
	b.Activated:Connect(function() ping(1.9,.14) click(b) end) return b
end
-- title page
mk("ImageLabel",{BackgroundTransparency=1,Image="rbxassetid://123426066087469",ImageRectSize=V2(975,390),Size=UDim2.fromOffset(650,260),Position=UDim2.new(0,66,.5,-246)},title)
---------------------------------------------------------------- stage rows
local chosen,rows=1,{}
local start
local function unlocked(i) return not STAGES[i].soon and i<=(player:GetAttribute("Unlocked") or 1) end
local cutting=0
local function look(v) if view==v then return end cutting+=1 local id=cutting tw(shade,.22,{BackgroundTransparency=0},Enum.EasingStyle.Sine) task.delay(.24,function() if id~=cutting then return end view=v viewT=0 lighting(type(v)~="number") tw(shade,.6,{BackgroundTransparency=1},Enum.EasingStyle.Sine) end) end
local function paint() for i,r in rows do local on,ok=i==chosen,unlocked(i) tw(r.b,.2,{BackgroundColor3=on and rgb(64,92,196) or ok and rgb(40,52,112) or rgb(44,46,64)}) tw(r.st,.2,{Color=on and YELLOW or NAVY}) tw(r.sc,.25,{Scale=on and 1.03 or 1},Enum.EasingStyle.Back) r.edge.BackgroundColor3=ok and ({rgb(226,96,72),rgb(242,150,62),rgb(72,170,190),rgb(120,96,220)})[i] or rgb(84,86,104) r.name.TextColor3=ok and Color3.new(1,1,1) or rgb(170,172,188)
		r.tag.Text=STAGES[i].soon and "COMING SOON" or ok and STAGES[i].parts or "LOCKED" r.tag.TextColor3=ok and rgb(206,214,246) or rgb(150,152,170) end
	if start then local ok=unlocked(chosen) start.Text=ok and "START" or STAGES[chosen].soon and "COMING SOON" or "FINISH STAGE "..(chosen-1).." FIRST" start:SetAttribute("Col",ok and GREEN or rgb(92,94,112)) start:SetAttribute("Dead",not ok) start.TextSize=ok and 34 or 24 end end
local function choose(i) chosen=i paint() look(STAGES[i].soon and "space" or i) end
chunky(pick,"PICK A STAGE",50,UDim2.new(0,80,.5,-326),Color3.new(1,1,1))
for i,s in STAGES do
	local b=mk("TextButton",{Text="",AutoButtonColor=false,BackgroundColor3=rgb(40,52,112),BorderSizePixel=0,Position=UDim2.new(0,80,.5,-254+(i-1)*97),Size=UDim2.fromOffset(500,78)},pick) mk("UICorner",{CornerRadius=UDim.new(0,18)},b)
	local r={b=b} rows[i]=r r.st=mk("UIStroke",{Thickness=4,Color=NAVY,ApplyStrokeMode=Enum.ApplyStrokeMode.Border},b) r.sc=mk("UIScale",{},b) r.edge=mk("Frame",{BackgroundColor3=ORANGE,BorderSizePixel=0,AnchorPoint=V2(.5,.5),Position=UDim2.new(0,49,.5,0),Size=UDim2.fromOffset(62,62)},b) mk("UICorner",{CornerRadius=UDim.new(0,16)},r.edge) mk("UIStroke",{Thickness=3,Color=NAVY},r.edge)
	r.num=text(r.edge,s.n,WIDE,48,Color3.new(1,1,1),UDim2.new(),{Size=UDim2.fromScale(1,1),TextXAlignment=Enum.TextXAlignment.Center}) mk("UIStroke",{Thickness=3,Color=NAVY},r.num)
	r.name=text(b,s.name,BOLD,30,CREAM,UDim2.fromOffset(102,10),{Size=UDim2.fromOffset(250,34)}) mk("UIStroke",{Thickness=2.5,Color=NAVY},r.name) text(b,s.line,MED,16,rgb(206,214,246),UDim2.fromOffset(103,44),{Size=UDim2.fromOffset(250,24)})
	r.tag=text(b,"",MED,14,MUTE,UDim2.new(1,-166,0,0),{Size=UDim2.new(0,148,1,0),TextXAlignment=Enum.TextXAlignment.Right})
	b.Activated:Connect(function() ping(1.7,.12) choose(i) end) b.SelectionGained:Connect(function() choose(i) end)
	b.MouseEnter:Connect(function() if chosen~=i then ping(1.5,.05) tw(r.sc,.2,{Scale=1.02},Enum.EasingStyle.Back) end end) b.MouseLeave:Connect(function() if chosen~=i then tw(r.sc,.2,{Scale=1}) end end)
end
---------------------------------------------------------------- in and out of the game
local menuBtn local quiet=false local working=false
local function controls(on) pcall(function() local c=require(player.PlayerScripts:WaitForChild("PlayerModule",5)):GetControls() if on then c:Enable() else c:Disable() end end) end
local function core(on) for _=1,8 do if pcall(function() SG:SetCoreGuiEnabled(Enum.CoreGuiType.All,on) end) then break end task.wait(.2) end end
local remote=game:GetService("ReplicatedStorage"):WaitForChild("PickStage",20)
local function enter(i)
	if working or not unlocked(i) or not remote then return end working=true ping(1.2,.2)
	load.Visible=false tw(over,.4,{BackgroundTransparency=0},Enum.EasingStyle.Sine) task.wait(.45)
	-- the stand-ins for stage 5 have to be gone, and the real crew back, before you get there
	going=true if crew5 and crew5:GetAttribute("On") then crew5:SetAttribute("On",false) crew5.Parent=RS for _,m in hide5 do for _,d in m:GetDescendants() do if d:IsA("BasePart") then d.LocalTransparencyModifier=0 end end end end
	local old=player.Character remote:FireServer(i)
	local n=text(over,"STAGE "..i,MED,18,ORANGE,UDim2.new(.5,0,.5,-46),{AnchorPoint=V2(.5,.5),Size=UDim2.fromOffset(700,30),TextXAlignment=Enum.TextXAlignment.Center,ZIndex=22,TextTransparency=1}) local t=text(over,STAGES[i].name,WIDE,46,CREAM,UDim2.new(.5,0,.5,0),{AnchorPoint=V2(.5,.5),Size=UDim2.fromOffset(1000,60),TextXAlignment=Enum.TextXAlignment.Center,ZIndex=22,TextTransparency=1}) local l=text(over,STAGES[i].line,MED,20,MUTE,UDim2.new(.5,0,.5,50),{AnchorPoint=V2(.5,.5),Size=UDim2.fromOffset(700,30),TextXAlignment=Enum.TextXAlignment.Center,ZIndex=22,TextTransparency=1})
	for _,q in {n,t,l} do tw(q,.5,{TextTransparency=0}) end local t0=os.clock()
	local c,r repeat task.wait() c=player.Character r=c and c~=old and c:FindFirstChild("HumanoidRootPart") until (r and r:GetAttribute("Placed")) or (r and c:GetAttribute("Placed")) or os.clock()-t0>8
	task.wait(math.max(.3,1.7-(os.clock()-t0)))
	view="space" lighting(false) stageView.Visible=false side.Visible=false shade.BackgroundTransparency=1 set.Parent=nil
	player:SetAttribute("InMenu",false) c=player.Character r=c and c:FindFirstChild("HumanoidRootPart") local h=c and c:FindFirstChildOfClass("Humanoid")
	cam.CameraType=Enum.CameraType.Custom cam.FieldOfView=70 if h then cam.CameraSubject=h end
	if r then r.Anchored=false local cf=r.CFrame cam.CFrame=CFrame.lookAt(cf.Position-cf.LookVector*(i==4 and 7.4 or 11)+V(0,i==4 and 4.1 or 5,0),cf.Position+V(0,1.5,0)) end
	PPS.Enabled=true controls(true) core(true) menuBtn.Visible=true GS.SelectedObject=nil
	for _,q in {n,t,l} do tw(q,.4,{TextTransparency=1}) end tw(over,.7,{BackgroundTransparency=1},Enum.EasingStyle.Sine) task.wait(.7) for _,q in {n,t,l} do q:Destroy() end working=false
end
local function leave()
	if working then return end working=true menuBtn.Visible=false controls(false) tw(over,.35,{BackgroundTransparency=0},Enum.EasingStyle.Sine) task.wait(.4)
	local c=player.Character local r=c and c:FindFirstChild("HumanoidRootPart") if r then r.Anchored=true c:PivotTo(F*C(0,0,60)) end -- out of shot
	player:SetAttribute("InMenu",true) PPS.Enabled=false core(false) set.Parent=workspace stageView.Visible=true side.Visible=true
	local s=player:GetAttribute("Stage") or 0 chosen=s>=31 and 5 or s>=24 and 4 or s>=16 and 3 or s>=11 and 2 or 1 going=false view=chosen viewT=0 lighting(false) paint() show(pick) task.wait(.25) tw(over,.6,{BackgroundTransparency=1},Enum.EasingStyle.Sine) working=false
end
button(title,"PLAY",UDim2.fromOffset(310,84),UDim2.new(0,84,.5,44),true,function() show(pick) choose(chosen) if UIS.GamepadEnabled and not UIS.MouseEnabled then GS.SelectedObject=rows[chosen].b end end)
button(title,"MUSIC ON",UDim2.fromOffset(172,52),UDim2.new(0,84,.5,146),false,function(b) quiet=not quiet player:SetAttribute("MusicOff",quiet) b.Text=quiet and "MUSIC OFF" or "MUSIC ON" end)
local dev=text(title,"",MED,14,MUTE,UDim2.new(0,87,1,-52)) local function note() dev.Text=player:GetAttribute("DevUnlock") and "Early build. Every finished stage is unlocked." or "" end note() player:GetAttributeChangedSignal("DevUnlock"):Connect(note)
start=button(pick,"START",UDim2.fromOffset(330,74),UDim2.new(0,250,.5,240),true,function() if not start:GetAttribute("Dead") then enter(chosen) end end)
start.MouseEnter:Connect(paint) start.MouseLeave:Connect(paint)
button(pick,"BACK",UDim2.fromOffset(156,74),UDim2.new(0,80,.5,240),false,function() show(title) look("space") end)
player:GetAttributeChangedSignal("Unlocked"):Connect(paint) paint()
-- small way back to the menu, beside Roblox's own buttons
local hud=mk("ScreenGui",{Name="MenuButton",ResetOnSpawn=false,DisplayOrder=60,ScreenInsets=Enum.ScreenInsets.TopbarSafeInsets},player.PlayerGui)
menuBtn=mk("TextButton",{Visible=false,Text="MENU",Font=BOLD,TextSize=15,TextColor3=Color3.new(1,1,1),BackgroundColor3=rgb(18,18,21),BackgroundTransparency=.08,AutoButtonColor=true,AnchorPoint=V2(0,.5),Position=UDim2.new(0,8,.5,0),Size=UDim2.fromOffset(78,44),BorderSizePixel=0},hud) mk("UICorner",{CornerRadius=UDim.new(1,0)},menuBtn) menuBtn.Activated:Connect(leave) player:GetAttributeChangedSignal("ToMenu"):Connect(function() if player:GetAttribute("ToMenu") then player:SetAttribute("ToMenu",nil) leave() end end)
---------------------------------------------------------------- curtain up
PPS.Enabled=false task.spawn(core,false) task.spawn(controls,false) task.spawn(function() pcall(avatar) end)
tw(bar,.5,{Size=UDim2.fromScale(1,1)}) task.wait(.9) shade.BackgroundTransparency=1 tw(over,1.1,{BackgroundTransparency=1},Enum.EasingStyle.Sine) for _,d in load:GetDescendants() do if d:IsA("TextLabel") then tw(d,.4,{TextTransparency=1}) elseif d:IsA("Frame") then tw(d,.4,{BackgroundTransparency=1}) end end
task.wait(.35) show(title)
