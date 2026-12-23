-- Jupiter: one seamless painted sphere in eight pieces that all turn together, so there is never a line across it.
-- SmoothPlastic, not Sand: the bumpy materials read the pieces' tangents, which run wrong across the painted sphere,
-- and lit a dark stripe down one side with a second sunlit patch beyond it (it looked like two suns). Smooth plastic
-- has no bump map, so the only shading is the one sun.
local C,A,pi=CFrame.new,CFrame.Angles,math.pi
local Run,Light=game:GetService("RunService"),game:GetService("Lighting")
local V=Vector3.new
local M={}
local function new(cls,props,parent) local o=Instance.new(cls) for k,v in props do o[k]=v end o.Parent=parent return o end
function M.build(parent,R,Info,Assets,o)
 o=o or {} local list={}
 for i=0,7 do local n="JH"..i local src,q=Assets:FindFirstChild(n),Info[n] if src and q then local p=src:Clone() p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false p.Size=Vector3.new(q[1],q[2],q[3])*R p.Material=Enum.Material.SmoothPlastic p.Color=Color3.new(1,1,1) p.Parent=parent list[#list+1]={p,C(q[4]*R,q[5]*R,q[6]*R)*A(0,pi,0)} end end
 list.s0=o.spot or 0 return list
end
-- speed: radians a second at the equator
function M.step(list,centre,speed) local t=os.clock()*speed if list.t0==nil then list.t0=t end t-=list.t0 local c=centre*A(0,t+list.s0,0) for _,q in ipairs(list) do q[1].CFrame=c*q[2] end end
-- the glow round the planet's edge. It turns with the planet's tilt so it hugs the squashed outline, and it fades
-- on the night side, so there is only ever one sun lighting it. Takes a getter for the planet's CFrame (or position).
function M.halo(parent,R,col,get,flat,image)
 local p=new("Part",{Name="Halo",Anchored=true,CanCollide=false,CanQuery=false,CanTouch=false,CastShadow=false,Transparency=1,Size=V(10,10,.05)})
 local g=new("SurfaceGui",{Face=Enum.NormalId.Front,SizingMode=Enum.SurfaceGuiSizingMode.FixedSize,CanvasSize=Vector2.new(1024,1024),LightInfluence=0,MaxDistance=100000},p)
 local im=new("ImageLabel",{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Image=image or "",ImageColor3=col or Color3.new(1,1,1)},g)
 local gr=new("UIGradient",{},im)
 p.Parent=parent
 local cn cn=Run.RenderStepped:Connect(function()
  if not p.Parent then cn:Disconnect() return end
  local cam=workspace.CurrentCamera local x=get() local cf=typeof(x)=="CFrame" and x or CFrame.new(x)
  local o=cam.CFrame.Position local d=cf.Position-o local D=d.Magnitude if D<R*1.02 then g.Enabled=false return end g.Enabled=true
  local f=d.Unit local u=math.sqrt(1-(R/D)^2) local dist,rad=D*u*u,R*u local k=math.min(1,2000/(rad*2.5)) local s=rad*2.5*k
  local up=cf.UpVector up-=f*up:Dot(f) if up.Magnitude<1e-3 then up=cam.CFrame.UpVector end
  -- just behind the outline, so the planet's own edge covers the glow's inner rim
  p.Size=V(s,s*(flat or 1),.05) p.CFrame=CFrame.lookAt(o+f*(dist*k+R*.02*k),o,up.Unit)
  local sun=Light:GetSunDirection() local sp=sun-f*sun:Dot(f) local m=sp.Magnitude
  if m<.03 then gr.Enabled=false return end gr.Enabled=true
  local sx,sy=sp:Dot(-p.CFrame.RightVector),sp:Dot(-p.CFrame.UpVector)
  gr.Rotation=math.deg(math.atan2(-sy,-sx)) local e=math.min(1,m*1.6)
  gr.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.42,0),NumberSequenceKeypoint.new(.62,e),NumberSequenceKeypoint.new(1,e)})
 end) return p
end
return M
