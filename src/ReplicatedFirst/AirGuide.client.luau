-- the air station (stage 18): one clear objective at a time, in the middle of the screen, and a marker over the place to go.
-- rifle range first, then a flight suit from the lockers, then the jet.
if not game:IsLoaded() then game.Loaded:Wait() end
local Players=game:GetService("Players") local RF=game:GetService("ReplicatedFirst") local Tween=game:GetService("TweenService")
local player=Players.LocalPlayer local INK=Color3.fromRGB(27,34,66) local GOLD=Color3.fromRGB(255,214,96)
local function inMenu() return player:GetAttribute("InMenu")~=false and RF:FindFirstChild("Title")~=nil end
local function mk(c,p,par) local i=Instance.new(c) for k,v in p do i[k]=v end i.Parent=par return i end
local gui=mk("ScreenGui",{Name="AirGuide",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=40},player:WaitForChild("PlayerGui"))
local function label(par,size,col,props) local t=mk("TextLabel",{BackgroundTransparency=1,Font=Enum.Font.FredokaOne,TextSize=size,TextColor3=col,Text="",AnchorPoint=Vector2.new(.5,.5),Size=UDim2.fromOffset(900,size+8)},par) for k,v in props or {} do t[k]=v end mk("UIStroke",{Thickness=math.max(3,size*.09),Color=INK,LineJoinMode=Enum.LineJoinMode.Round},t) return t end
-- the big card in the middle, then it shrinks to the top of the screen and stays there
local card=mk("Frame",{BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.38),Size=UDim2.fromOffset(900,130)},gui)
local kicker=label(card,26,GOLD,{Position=UDim2.new(.5,0,0,14),Text="OBJECTIVE"}) local head=label(card,64,Color3.new(1,1,1),{Position=UDim2.new(.5,0,0,64)}) local sub=label(card,26,Color3.new(1,1,1),{Position=UDim2.new(.5,0,0,114)})
local scale=mk("UIScale",{Scale=1},card)
-- the marker: an arrow and a name over the place, with how far it is
local mark=mk("BillboardGui",{Name="AirGuideMark",Size=UDim2.fromOffset(260,110),AlwaysOnTop=true,LightInfluence=0,MaxDistance=1e5,StudsOffsetWorldSpace=Vector3.new(0,9,0),ResetOnSpawn=false},gui)
local mname=label(mark,30,GOLD,{Position=UDim2.new(.5,0,0,18),Size=UDim2.fromOffset(260,36)}) local mdist=label(mark,20,Color3.new(1,1,1),{Position=UDim2.new(.5,0,0,46),Size=UDim2.fromOffset(260,24)}) local arrow=label(mark,46,GOLD,{Position=UDim2.new(.5,0,0,84),Size=UDim2.fromOffset(60,50),Text="▼"})
local anchor=mk("Part",{Name="AirGuideAnchor",Anchored=true,CanCollide=false,CanQuery=false,CanTouch=false,Transparency=1,Size=Vector3.new(.2,.2,.2)},workspace) mark.Adornee=anchor
local STEPS={
	{id="range",when=function() return not player:GetAttribute("Shot") end,head="RIFLE RANGE FIRST",sub="Pass the range next to this building. Then you get your flight suit and your jet.",name="RIFLE RANGE",at=function(st) local s=st:FindFirstChild("Range spot") return s and s.Position+Vector3.new(-1,0,0) end},
	{id="suit",when=function() return not player:GetAttribute("FlightOn") end,head="GET YOUR FLIGHT SUIT",sub="Range passed. Flight suits hang on the lockers in the ready room.",name="FLIGHT SUIT",at=function(st) local b for _,d in st:GetChildren() do if d.Name=="Flight suit prompt" then b=d break end end return b and b.Position+Vector3.new(0,-3,0) end},
	{id="jet",when=function() return true end,head="YOUR JET IS READY",sub="Walk to the jet on the flight line and climb in.",name="YOUR JET",at=function(st) local f=st:FindFirstChild("Flight prompt") return f and f.Position+Vector3.new(0,3,0) end},
}
local cur
local function show(step)
	head.Text=step.head sub.Text=step.sub mname.Text=step.name
	card.Visible=true card.Position=UDim2.fromScale(.5,.38) scale.Scale=.6 for _,t in {kicker,head,sub} do t.TextTransparency=1 t.UIStroke.Transparency=1 end
	Tween:Create(scale,TweenInfo.new(.35,Enum.EasingStyle.Back),{Scale=1}):Play() for _,t in {kicker,head,sub} do Tween:Create(t,TweenInfo.new(.3),{TextTransparency=0}):Play() Tween:Create(t.UIStroke,TweenInfo.new(.3),{Transparency=0}):Play() end
	local me=step task.delay(5,function() if cur==me then Tween:Create(card,TweenInfo.new(.6,Enum.EasingStyle.Quad),{Position=UDim2.fromScale(.5,.1)}):Play() Tween:Create(scale,TweenInfo.new(.6,Enum.EasingStyle.Quad),{Scale=.5}):Play() end end)
end
while true do
	local on=(player:GetAttribute("Stage")==18) and not inMenu()
	local st=on and workspace:FindFirstChild("School") and workspace.School:FindFirstChild("Air station")
	local step if st then for _,s in STEPS do if s.when() then step=s break end end end
	if step~=cur then cur=step if step then show(step) end end
	gui.Enabled=step~=nil
	if step then local p=step.at(st) if p then anchor.Position=p mark.Enabled=true local c=player.Character local r=c and c:FindFirstChild("HumanoidRootPart") local d=r and (r.Position-p).Magnitude or 0 mdist.Text=math.floor(d*.28+.5).." m" mark.Enabled=d>8 arrow.Position=UDim2.new(.5,0,0,84+math.sin(os.clock()*5)*5) else mark.Enabled=false end end
	task.wait(1/20)
end
