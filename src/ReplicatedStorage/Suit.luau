-- An Apollo-style pressure suit, modelled in pieces and stretched onto whoever is wearing it.
local RS=game:GetService("ReplicatedStorage")
local V,C,A,pi=Vector3.new,CFrame.new,CFrame.Angles,math.pi
local rgb=Color3.fromRGB
-- every piece is hung on the bone it belongs to: the two joints of the limb say where it goes, which way it leans and how long it is
local function pieces(p) local t={{p.."Torso","UpperTorso"},{p.."Hips","LowerTorso"}} for _,s in {"Left","Right"} do for _,k in {"UpperArm","LowerArm","Glove","UpperLeg","LowerLeg","Boot"} do t[#t+1]={p..k,s..(k=="Glove" and "Hand" or k=="Boot" and "Foot" or k),s:sub(1,1)} end end return t end
local BONE={UpperArm={"Shoulder","Elbow",.394,-.334},LowerArm={"Elbow","Wrist",.259,-.501},UpperLeg={"Hip","Knee",.421,-.401},LowerLeg={"Knee","Ankle",.379,-.547}}
local function joint(l,n) local a=l:FindFirstChild(n.."RigAttachment") return a and a.Position end
local function fit(char,l) -- returns where a piece sits in limb space, and its scale
 local ut=char:FindFirstChild("UpperTorso") local block=ut and ut.Size.X>1.85 and l.Size.X>.95 -- the square people: slimmer sleeves, tucked in against the body
 local z,n=l.Size,l.Name local side=n:sub(1,4)=="Left" and "Left" or "Right" local k=n:gsub("^Left",""):gsub("^Right","")
 if n=="UpperTorso" then local kx=z.X/2 return C(),V(kx,z.Y/1.6,math.min(z.Z,kx*1.25)) elseif n=="LowerTorso" then local kx=z.X/2 local kz=math.min(z.Z,kx*1.1) return C(),V(kx*.97,(kx+kz)/2,kz) end
 local b=BONE[k] if b then local a,e=joint(l,side..b[1]),joint(l,side..b[2]) local up=char:FindFirstChild(side.."Upper"..k:sub(6)) or l local w=math.min(up.Size.X,up.Size.Z) if not a or not e then return C(),V(w,z.Y/1.17,w) end
  if math.abs(a.X-e.X)>.42*z.X then a=V(e.X,a.Y,a.Z) end if block then local arm=k:find("Arm") local x=arm and (side=="Left" and .20 or -.20) or 0 a=V(x,a.Y,0) e=V(x,e.Y,0) w=arm and w*.72 or w*.90 end local d=a-e local sy=d.Magnitude/(b[3]-b[4]) local Y=d.Unit local X=Y:Cross(V(0,0,1)).Unit return CFrame.fromMatrix(e-Y*(b[4]*sy),X,Y,X:Cross(Y)),V(w,sy,w) end
 if k=="Hand" then local w=math.min(z.X,z.Z) local a=joint(l,side.."Wrist") or V(0,z.Y/2-.02,0) if block then return C(side=="Left" and .20 or -.20,a.Y-.02,0),V(.8,.8,.8) end return C(a.X*.85,a.Y-.10*w,a.Z*.8),V(w,w,w) end
 local w=z.X*1.05 local a=joint(l,side.."Ankle") or V() return C(a.X*.5,-z.Y/2+.32*w,a.Z*.66),V(w,w,w)
end
local M={}
local function flag(p,face)
 local g=Instance.new("SurfaceGui") g.Face=face g.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize g.CanvasSize=Vector2.new(247,130) g.Parent=p
 local function fr(x,y,w,h,c) local f=Instance.new("Frame") f.BorderSizePixel=0 f.BackgroundColor3=c f.Position=UDim2.fromScale(x,y) f.Size=UDim2.fromScale(w,h) f.Parent=g return f end
 for i=0,12 do fr(0,i/13,1,1/13+.002,i%2==0 and rgb(178,34,52) or rgb(255,255,255)) end
 fr(0,0,.4,7/13,rgb(41,51,92)) for r=0,8 do local n=r%2==0 and 6 or 5 for k=0,n-1 do local t=Instance.new("TextLabel") t.BackgroundTransparency=1 t.Text="★" t.TextScaled=true t.TextColor3=Color3.new(1,1,1) t.Font=Enum.Font.SourceSans t.AnchorPoint=Vector2.new(.5,.5) t.Size=UDim2.fromScale(.052,.07) t.Position=UDim2.fromScale(((r%2==0 and .5 or 1)+k)/6*.4,(r+.8)/9.6*7/13) t.Parent=g end end
 -- an embroidered patch, not a white block: navy edges, the flag on both faces so it shows whichever way the part sits
 local opp={[Enum.NormalId.Front]=Enum.NormalId.Back,[Enum.NormalId.Back]=Enum.NormalId.Front,[Enum.NormalId.Left]=Enum.NormalId.Right,[Enum.NormalId.Right]=Enum.NormalId.Left,[Enum.NormalId.Top]=Enum.NormalId.Bottom,[Enum.NormalId.Bottom]=Enum.NormalId.Top} local g2=g:Clone() g2.Face=opp[face] g2.Parent=p p.Color=rgb(41,51,92) p.Material=Enum.Material.Fabric p.Size=Vector3.new(p.Size.X,p.Size.Y,math.min(p.Size.Z,.03))
 return g
end
M.flag=flag
-- o.colour/o.material: cast the whole thing in one metal, for statues. o.bright 0..1 lifts the cloth for dark scenes
function M.wear(char,o)
 o=o or {} local cloth=rgb(214,214,214):Lerp(Color3.new(1,1,1),o.bright or 0) local info=o.info or require(RS:WaitForChild("MeshInfo")) local Assets=RS:WaitForChild("Assets")
 for _,n in {"Spacesuit","Flightsuit","Jet pack","Wardrobe"} do local old=char:FindFirstChild(n) if old then old:Destroy() end end
 local head,torso=char:FindFirstChild("Head"),char:FindFirstChild("UpperTorso") if not head or not torso then return end
 local f=Instance.new("Model") f.Name="Spacesuit"
 local function fix(p,limb,rel) p.Anchored=false p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Massless=true p.CFrame=limb.CFrame*rel p.Parent=f local w=Instance.new("Weld") w.Part0=limb w.Part1=p w.C0=rel w.Parent=p if o.colour then p.Color=o.colour p.Material=o.material if p:IsA("MeshPart") then p.TextureID="" end if p.Transparency>.5 then p.Transparency=0 end end return p end
 M.bare(char) local function mesh(n,limb,cf,s) if not limb then return end if info.GR[n] then local p,rel=info.make(Assets,n,s) p.Name=n if o.colour then for _,d in info.all(p) do local sa=d:FindFirstChildOfClass("SurfaceAppearance") if sa then sa:Destroy() end d.TextureID="" d.Color=o.colour d.Material=o.material end end return fix(p,limb,cf*rel) end local a=Assets:FindFirstChild(n) local q=info[n] if not a then return end local p=a:Clone() p.Size=V(q[1]*s.X,q[2]*s.Y,q[3]*s.Z) p.Color=cloth p.Material=Enum.Material.SmoothPlastic p.Transparency=0 return fix(p,limb,cf*C(q[4]*s.X,q[5]*s.Y,q[6]*s.Z)*A(0,pi,0)) end
 local function part(limb,cf,size,col,mat,shape) if not limb then return end local p=Instance.new("Part") p.TopSurface=0 p.BottomSurface=0 p.Size=size p.Color=col p.Material=mat or Enum.Material.SmoothPlastic if shape then p.Shape=shape end return fix(p,limb,cf) end
 for _,q in pieces("S3") do local l=char:FindFirstChild(q[2]) if l then local cf,k=fit(char,l) local l0=l if q[2]:find("Hand") then local la=char:FindFirstChild(q[2]:gsub("Hand","LowerArm")) local n=(q[2]:gsub("Hand","")).."WristRigAttachment" local a1,a2=la and la:FindFirstChild(n),l:FindFirstChild(n) if a1 and a2 then cf=a1.CFrame*a2.CFrame:Inverse()*cf l=la end end mesh((info[q[1]] or info.GR[q[1]]) and q[1] or q[1]..(q[3] or ""),l,cf,k) end end
 -- nothing of the clothes underneath may poke through the suit
 for _,n in {"UpperTorso","LowerTorso","LeftUpperArm","RightUpperArm","LeftLowerArm","RightLowerArm","LeftHand","RightHand","LeftUpperLeg","RightUpperLeg","LeftLowerLeg","RightLowerLeg","LeftFoot","RightFoot"} do local l=char:FindFirstChild(n) if l then l.Transparency=1 end end
 for _,d in char:GetDescendants() do if d:IsA("WrapLayer") and d.Parent:IsA("BasePart") then d.Parent.Transparency=1 end end
 local ts=torso.Size local kx,ky=ts.X/2,ts.Y/1.6 local kz=math.min(ts.Z,kx*1.25)
 -- flag on the left shoulder, crew patch on the right, name over the heart
 local la,ra=char:FindFirstChild("LeftUpperArm"),char:FindFirstChild("RightUpperArm")
 if la then local cf,k=fit(char,la) local w=k.X cf=cf*C(0,.17*k.Y,0) local p=part(la,cf*C(-w*.60,0,0)*A(0,pi/2,0)*A(-.06,0,0),V(w*.60,w*.32,.05),rgb(255,255,255)) if not o.colour then flag(p,Enum.NormalId.Front) end end
 if ra then local cf,k=fit(char,ra) local w=k.X cf=cf*C(w*.585,.17*k.Y,0)*A(0,0,.06) part(ra,cf,V(.05,w*.46,w*.46),rgb(30,40,82),nil,Enum.PartType.Cylinder) part(ra,cf*C(.02,0,0),V(.05,w*.30,w*.30),rgb(236,160,76),nil,Enum.PartType.Cylinder) part(ra,cf*C(.035,0,0)*A(.5,0,0),V(.05,w*.05,w*.52),rgb(246,240,226)) end
 local np=part(torso,C(0,.665*ky,-.625*kz),V(.74*kx,.15*ky,.05),rgb(30,36,60)) if not o.colour then local g=Instance.new("SurfaceGui") g.Face=Enum.NormalId.Front g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=110 g.Parent=np local t=Instance.new("TextLabel") t.Size=UDim2.fromScale(1,1) t.BackgroundTransparency=1 t.TextScaled=true t.Font=Enum.Font.GothamBold t.TextColor3=rgb(246,211,107) t.Text=o.name or "CREW" t.Parent=g end
 -- the gloves hang palm-in, a touch wider than the sleeve so the cuffs never flicker; the collar ring sits on the neck, not in the face
 for _,g in f:GetChildren() do if g.Name=="S3GloveL" or g.Name=="S3GloveR" then local w=g:FindFirstChildOfClass("Weld") if w then w.C0=w.C0*A(0,g.Name=="S3GloveL" and -pi/2 or pi/2,0) end g.Size=V(g.Size.X*1.06,g.Size.Y,g.Size.Z*1.06) end end
 do local st=f:FindFirstChild("S3Torso") local ring=st and st:FindFirstChild("S3Torso__metal_8E969C") local tw=st and st:FindFirstChildOfClass("Weld") local rw=ring and ring:FindFirstChildOfClass("Weld") local na,nb=torso:FindFirstChild("NeckRigAttachment"),head:FindFirstChild("NeckRigAttachment") if tw and rw and na and nb then local top=(tw.C0*rw.C0).Y+ring.Size.Y/2 local chin=na.Position.Y-nb.Position.Y-head.Size.Y/2 local d=math.clamp(top-chin-.03,0,.6) if d>0 then tw.C0=C(0,-d,0)*tw.C0 local pw=np and np:FindFirstChildOfClass("Weld") if pw then pw.C0=C(0,-d,0)*pw.C0 end end end end
 -- hood, gold sun visor pushed up, and the clear bubble inside
 local r=math.max(head.Size.X,head.Size.Y,head.Size.Z)*(o.helmet or .635)
 mesh("S3Helmet",head,C(0,.03,0),V(r,r,r)) local vz=mesh("S3Visor",head,C(0,.03,0),V(r,r,r)) if vz then vz.Reflectance=.12 end
 local gl=part(head,C(0,.03,0),V(2.02,2.02,2.02)*r,rgb(196,220,244),nil,Enum.PartType.Ball) gl.Transparency=.88 gl.Reflectance=.05 if o.colour then gl.Transparency=.05 gl.Reflectance=.1 end
 f.Parent=char return f
end
-- everyday clothes by chapter. kind: kid, student, fatigues, jump
local function hexc(h) return Color3.fromHex(h) end
function M.strip(char) for _,n in {"Spacesuit","Flightsuit","Jet pack","Wardrobe"} do local old=char:FindFirstChild(n) if old then old:Destroy() end end for _,n in {"UpperTorso","LowerTorso","LeftUpperArm","RightUpperArm","LeftLowerArm","RightLowerArm","LeftHand","RightHand","LeftUpperLeg","RightUpperLeg","LeftLowerLeg","RightLowerLeg","LeftFoot","RightFoot"} do local l=char:FindFirstChild(n) if l and l:IsA("BasePart") then l.Transparency=0 for _,t in l:GetChildren() do if t.Name=="Camo" then t:Destroy() end end end end end
-- the heads of the three who fly with you: one solid head of hair each, and a face drawn flat
function M.crewHead(char,name) name=name:upper() local info=require(RS:WaitForChild("MeshInfo")) local Assets=RS:WaitForChild("Assets") local n=({JOE="HairJoe",JYNXZI="HairJynxzi",SPEED="HairSpeed"})[name] local hd=char:FindFirstChild("Head") if not n or not hd then return end
 for _,q in char:GetChildren() do if q.Name=="Hair" then q:Destroy() end end local p,rel=info.make(Assets,n,V(1.03,1.02,1.03)) p.Name="Hair" p.Anchored=false p.Massless=true p.CFrame=hd.CFrame*rel p.Parent=char local w=Instance.new("Weld") w.Part0=hd w.Part1=p w.C0=rel w.Parent=p
 local dh=char:FindFirstChild("Drawn head") local dc=dh and dh:FindFirstChild("Expression") local im=Assets:FindFirstChild("IM_Face"..({JOE="Joe",JYNXZI="Jynxzi",SPEED="Speed"})[name]) if dc and im then dc.Transparency=0 dc.Texture=im.TextureID end end
-- Flight deck coveralls. Embroidery lives on the cloth, with no rigid sleeve plaques.
local function flightDeck(char,name)
 local torso=char:FindFirstChild("UpperTorso")
 if not torso then return end
 local function hex(s) return Color3.fromHex(s) end
 local function make(k,p,a)
  local obj=Instance.new(k)
  for key,v in a do obj[key]=v end
  obj.Parent=p return obj
 end
 local kit=make("Model",char,{Name="Wardrobe"})
 local function stitch(limb,face,w,h)
  return make("SurfaceGui",kit,{Adornee=limb,Face=face,CanvasSize=Vector2.new(w,h),SizingMode=Enum.SurfaceGuiSizingMode.FixedSize,LightInfluence=.48,MaxDistance=85,ZOffset=.009})
 end
 local function panel(g,x,y,w,h,c,r,angle)
  local f=make("Frame",g,{BorderSizePixel=0,BackgroundColor3=hex(c),Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),Rotation=angle or 0})
  if r then make("UICorner",f,{CornerRadius=UDim.new(0,r)}) end
  return f
 end
 local function fitting(limb,cf,size,color,shape)
  local p=make("Part",kit,{Name="Detail",Size=size,Color=hex(color),Material=Enum.Material.SmoothPlastic,CanCollide=false,CanTouch=false,CanQuery=false,CastShadow=false,Massless=true,CFrame=limb.CFrame*cf,Shape=shape or Enum.PartType.Block})
  make("Weld",p,{Part0=limb,Part1=p,C0=cf})
 end
 local bc=char:FindFirstChildOfClass("BodyColors") if bc then bc:Destroy() end
 for _,limb in char:GetChildren() do
  if limb:IsA("BasePart") then
   local n=limb.Name
   local col=n:find("Foot$") and "182332" or n:find("Leg$") and "294566" or n=="LowerTorso" and "20344D" or n:find("LowerArm$") and "305276" or (n:find("UpperArm$") or n=="UpperTorso") and "385E88"
   if col then
    limb.Color=hex(col) limb.Material=Enum.Material.SmoothPlastic
    if limb:IsA("MeshPart") then limb.TextureID="" end
   end
  end
 end
 local skin=(char:FindFirstChild("Drawn head") or char.Head).Color
 for _,side in {"Left","Right"} do
  local hand=char:FindFirstChild(side.."Hand")
  if hand then hand.Color=skin end
 end
 local g=stitch(torso,Enum.NormalId.Front,400,320)
 local dark,trim,ink,thread="172F4A","577597","101F33","E6E8E3"
 -- Folded collar, recessed central zip, pocket welts and seam tape.
 panel(g,193,48,14,262,dark,3)
 panel(g,198,55,4,251,"93A6B8")
 panel(g,195,66,10,21,"C3CDD1",3)
 for _,s in {-1,1} do
  panel(g,200+s*41-44,23,88,28,dark,5,-s*32)
  panel(g,200+s*43-43,19,86,20,"41668B",4,-s*32)
  panel(g,200+s*104-65,161,130,85,"2B4B70",8)
  panel(g,200+s*104-65,161,130,9,dark,3,-s*5)
  panel(g,200+s*104-63,170,126,3,trim,1,-s*5)
  panel(g,200+s*151-4,163,8,14,"B3BFC6",2)
 end
 local tape=panel(g,26,95,147,48,"8FA4B0",6)
 panel(tape,2,2,143,44,ink,5)
 make("TextLabel",tape,{Position=UDim2.fromOffset(5,4),Size=UDim2.fromOffset(137,40),Text=name,TextScaled=true,Font=Enum.Font.GothamBold,BackgroundTransparency=1,TextColor3=hex(thread)})
 -- Wing insignia above the name tape.
 for _,s in {-1,1} do for i=0,2 do
  local len=42-i*9
  panel(g,99+s*(10+len/2)-len/2,58+i*7,len,5,"DDB978",2,-s*9)
 end end
 panel(g,88,57,23,23,"DDB978",12)
 panel(g,94,63,11,11,ink,6)
 -- Embroidered US flag on the opposite breast, inset from the shoulder seam.
 local flag=panel(g,243,75,119,68,ink,5)
 for i=0,12 do panel(flag,5,5+i*4.45,109,4.65,i%2==0 and "B84D51" or thread) end
 panel(flag,5,5,45,32,"233E6C")
 for j=0,4 do for i=0,5-j%2 do panel(flag,8+7*i+(j%2)*3,8+6*j,3,3,thread,2) end end
 local back=stitch(torso,Enum.NormalId.Back,400,320)
 panel(back,32,66,336,5,dark,2)
 panel(back,32,71,336,3,trim,1)
 for _,s in {-1,1} do panel(back,198+s*120,81,5,178,dark,2,s*5) end
 local waist=char.LowerTorso
 local belt=stitch(waist,Enum.NormalId.Front,400,100)
 panel(belt,10,15,380,48,ink,4)
 panel(belt,167,12,66,53,"8797A5",6)
 panel(belt,174,19,52,39,dark,4)
 panel(belt,190,27,20,23,"687B8A",3)
 if name~="CASE" then
  M.crewHead(char,name)
 end
 return kit
end
function M.crewDress(char,name)
 for _,p in char:GetChildren() do
  if p.Name=="Outfit" then
   local w=p:FindFirstChildOfClass("WeldConstraint")
   if w and w.Part0~=char.Head then p:Destroy() end
  end
 end
 return flightDeck(char,name)
end

function M.dress(char,kind,o) o=o or {} M.strip(char) local info=o.info or require(RS:WaitForChild("MeshInfo")) local Assets=RS:WaitForChild("Assets") local ut,lt,hd=char:FindFirstChild("UpperTorso"),char:FindFirstChild("LowerTorso"),char:FindFirstChild("Head") if not ut or not hd then return end if kind=="jump" then
 M.bare(char,true)
 for _,d in char:GetDescendants() do
  if d:IsA("WrapLayer") and d.Parent:IsA("BasePart") then d.Parent.Transparency=1 end
 end
 for _,d in char:GetChildren() do
  if d:IsA("Accessory") then
   local h=d:FindFirstChild("Handle")
   if h and h:FindFirstChild("HairAttachment") then h.Transparency=0 end
   if h and (h:FindFirstChild("FaceFrontAttachment") or h:FindFirstChild("FaceCenterAttachment")) then h.Transparency=0 end
  end
 end
 return flightDeck(char,"CASE")
end
local f=Instance.new("Model") f.Name="Wardrobe" local ts=ut.Size
 local function fix(p,limb,rel) p.Anchored=false p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Massless=true p.CFrame=limb.CFrame*rel p.Parent=f local w=Instance.new("Weld") w.Part0=limb w.Part1=p w.C0=rel w.Parent=p return p end
 local function part(limb,cf,size,col,shape,mat) if not limb then return end local p=Instance.new("Part") p.TopSurface=0 p.BottomSurface=0 p.Size=size p.Color=hexc(col) p.Material=mat or Enum.Material.SmoothPlastic if shape then p.Shape=shape end return fix(p,limb,cf) end local CY=Enum.PartType.Cylinder
 local function mesh(n,limb,cf,k,col) local a,q=Assets:FindFirstChild(n),info[n] if not a or not q then return end local p=a:Clone() p.Size=V(q[1]*k,q[2]*k,q[3]*k) p.Color=hexc(col) local sa=p:FindFirstChildOfClass("SurfaceAppearance") if sa then sa.Color=hexc(col) end p.Material=Enum.Material.SmoothPlastic p.Transparency=0 return fix(p,limb,cf*C(q[4]*k,q[5]*k,q[6]*k)*A(0,pi,0)) end
 local function patch(limb,cf,d) part(limb,cf*A(0,pi/2,0),V(.05,d,d),"15182A",CY) part(limb,cf*C(0,0,.03)*A(0,pi/2,0),V(.05,d*.78,d*.78),"D9A06A",CY) part(limb,cf*C(0,d*.08,.06),V(d*.74,d*.10,.03),"A5623C") part(limb,cf*C(0,-d*.14,.06),V(d*.70,d*.07,.03),"F0DEC0") part(limb,cf*C(d*.14,-d*.04,.07)*A(0,pi/2,0),V(.04,d*.18,d*.18),"B8442C",CY) end
 if kind=="kid" or kind=="student" then local k=kind=="kid" and .86 or 1.0 k*=ts.X/2 mesh("Backpack",ut,C(0,.02*ts.Y,ts.Z/2),k,kind=="kid" and "D8483A" or "3D5FA8") patch(ut,C(0,kind=="kid" and -.05 or .02,ts.Z/2+(kind=="kid" and .80 or .95)*ts.X/2),kind=="kid" and .5 or .62)
 elseif kind=="fatigues" or kind=="jump" then M.bare(char,kind=="jump") for _,d in char:GetChildren() do if kind=="jump" and d:IsA("Accessory") then local h=d:FindFirstChild("Handle") local a_=h and h:FindFirstChildWhichIsA("Attachment") if a_ and a_.Name:find("^Hair") then h.Transparency=0 end end end for _,d in char:GetDescendants() do if d:IsA("WrapLayer") and d.Parent:IsA("BasePart") then d.Parent.Transparency=1 end end local bc=char:FindFirstChildOfClass("BodyColors") local c=kind=="jump" and "2C4A86" or "8B8568"
  local L={"UpperTorso","LowerTorso","LeftUpperArm","RightUpperArm","LeftLowerArm","RightLowerArm","LeftUpperLeg","RightUpperLeg","LeftLowerLeg","RightLowerLeg"} if bc then bc:Destroy() end for _,n in L do local l=char:FindFirstChild(n) if l then l.Color=hexc(c) if l:IsA("MeshPart") then l.TextureID="" end l.Material=kind=="jump" and Enum.Material.SmoothPlastic or Enum.Material.Fabric if kind=="fatigues" and o.camo then for _,fc in Enum.NormalId:GetEnumItems() do local t=Instance.new("Texture") t.Name="Camo" t.Texture=o.camo t.Face=fc t.StudsPerTileU=2.6 t.StudsPerTileV=2.6 t.OffsetStudsU=#n*.7 t.Parent=l end end end end for _,n in {"LeftFoot","RightFoot"} do local l=char:FindFirstChild(n) if l then l.Color=hexc(kind=="jump" and "23292E" or "6B5136") end end
  part(lt,C(0,.05,0),V(lt.Size.X+.07,.2,lt.Size.Z+.07),kind=="jump" and "23292E" or "4A4434") part(lt,C(0,.05,-lt.Size.Z/2-.06),V(.3,.24,.06),"C9CDD0",nil,Enum.Material.Metal)
  if kind=="jump" then part(ut,C(0,0,-ts.Z/2-.02),V(.07,ts.Y*.96,.04),"C9CDD0") part(ut,C(0,ts.Y/2-.02,0),V(ts.X*.62,.16,ts.Z+.06),"F2A23B") patch(ut,C(.44,.34,-ts.Z/2)*A(0,pi,0),.46) for _,s in {"Left","Right"} do local b=char:FindFirstChild(s.."LowerArm") if b then part(b,C(0,-b.Size.Y/2+.1,0),V(b.Size.X+.04,.14,b.Size.Z+.04),"F2A23B") end end local la=char:FindFirstChild("LeftUpperArm") if la then M.flag(part(la,C(-la.Size.X/2-.02,.1,0)*A(0,pi/2,0),V(la.Size.Z*.8,la.Size.Z*.42,.04),"FFFFFF"),Enum.NormalId.Front) end
  else for _,s in {-1,1} do part(ut,C(s*.46,.2,-ts.Z/2-.04),V(.56,.54,.08),"7F7A5E") part(ut,C(s*.46,.46,-ts.Z/2-.05),V(.58,.14,.1),"6A664E") end local r=math.max(hd.Size.X,hd.Size.Z) part(hd,C(0,hd.Size.Y*.44,0)*A(0,0,pi/2),V(.46,r*1.12,r*1.12),"77724F",CY,Enum.Material.Fabric) part(hd,C(0,hd.Size.Y*.44+.24,0)*A(0,0,pi/2),V(.06,r*1.04,r*1.04),"6A664E",CY,Enum.Material.Fabric) part(hd,C(0,hd.Size.Y*.28,-r*.66)*A(.16,0,0),V(r*.86,.07,r*.5),"6A664E",nil,Enum.Material.Fabric) end end
 local np=(kind=="fatigues" or kind=="jump") and part(ut,C(-.42,.64*ts.Y/1.6*.6,-ts.Z/2-.09),V(.6,.16,.03),kind=="jump" and "F4F1E6" or "2E2C22") if np then local g=Instance.new("SurfaceGui") g.Face=Enum.NormalId.Front g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=120 g.Parent=np local t=Instance.new("TextLabel") t.Size=UDim2.fromScale(1,1) t.BackgroundTransparency=1 t.TextScaled=true t.Font=Enum.Font.GothamBlack t.TextColor3=hexc(kind=="jump" and "27345C" or "D8D2B0") t.Text="CASE" t.Parent=g end
 f.Parent=char return f end
-- what you came in stays out of the way: shirt, trousers, bags, lanyards and hats. your face stays yours
function M.bare(char,hair) for _,d in char:GetChildren() do if d:IsA("Shirt") or d:IsA("Pants") or d:IsA("ShirtGraphic") then d:Destroy() elseif d:IsA("Accessory") then local h=d:FindFirstChild("Handle") local at=h and h:FindFirstChildWhichIsA("Attachment") if h and not (at and (at.Name:find("^Face") or hair and at.Name:find("^Hair"))) then h.Transparency=1 end end end end
-- flying suit: g-suit over the legs, parachute harness, life vest, gloves, boots, and a helmet with the visor up and the mask hanging
function M.flight(char,o)
 o=o or {} local info=o.info or require(RS:WaitForChild("MeshInfo")) local Assets=RS:WaitForChild("Assets") for _,n in {"Spacesuit","Flightsuit","Wardrobe"} do local old=char:FindFirstChild(n) if old then old:Destroy() end end local torso,head=char:FindFirstChild("UpperTorso"),char:FindFirstChild("Head") if not torso or not head then return end
 M.bare(char) for _,d in char:GetDescendants() do if d:IsA("WrapLayer") and d.Parent:IsA("BasePart") then d.Parent.Transparency=1 end end
 local f=Instance.new("Model") f.Name="Flightsuit" local function fix(p,limb,rel) p.Anchored=false p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Massless=true p.CFrame=limb.CFrame*rel p.Parent=f local w=Instance.new("Weld") w.Part0=limb w.Part1=p w.C0=rel w.Parent=p return p end
 local function mesh(n,limb,cf,s) local a,q=Assets:FindFirstChild(n),info[n] if not a or not q then return end local p=a:Clone() p.Size=V(q[1]*s.X,q[2]*s.Y,q[3]*s.Z) p.Color=Color3.new(1,1,1) p.Material=Enum.Material.SmoothPlastic p.Transparency=0 return fix(p,limb,cf*C(q[4]*s.X,q[5]*s.Y,q[6]*s.Z)*A(0,pi,0)) end
 local function part(limb,cf,size,col,shape) local p=Instance.new("Part") p.TopSurface=0 p.BottomSurface=0 p.Size=size p.Color=col p.Material=Enum.Material.SmoothPlastic if shape then p.Shape=shape end return fix(p,limb,cf) end
 for _,q in pieces("F3") do local l=char:FindFirstChild(q[2]) if l then local cf,k=fit(char,l) local l0=l if q[2]:find("Hand") then local la=char:FindFirstChild(q[2]:gsub("Hand","LowerArm")) local n=(q[2]:gsub("Hand","")).."WristRigAttachment" local a1,a2=la and la:FindFirstChild(n),l:FindFirstChild(n) if a1 and a2 then cf=a1.CFrame*a2.CFrame:Inverse()*cf l=la end end mesh((info[q[1]] or info.GR[q[1]]) and q[1] or q[1]..(q[3] or ""),l,cf,k) l0.Transparency=1 end end
 local _,tk=fit(char,torso) local kx,ky,kz=tk.X,tk.Y,tk.Z
 -- name tape on one side, squadron patch on the other, flag on the shoulder
 local np=part(torso,C(.47*kx,.60*ky,-.585*kz)*A(.10,-.22,0),V(.44*kx,.13*ky,.04),rgb(30,32,38)) local g=Instance.new("SurfaceGui") g.Face=Enum.NormalId.Front g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud g.PixelsPerStud=140 g.Parent=np local tx=Instance.new("TextLabel") tx.Size=UDim2.fromScale(1,1) tx.BackgroundTransparency=1 tx.TextScaled=true tx.Font=Enum.Font.GothamBold tx.TextColor3=rgb(246,211,107) tx.Text=o.name or "PILOT" tx.Parent=g
 local la,ra=char:FindFirstChild("LeftUpperArm"),char:FindFirstChild("RightUpperArm") if la then local cf,k=fit(char,la) flag(part(la,cf*C(-k.X*.485,.17*k.Y,0)*A(0,pi/2,0)*A(-.05,0,0),V(k.X*.52,k.X*.28,.04),rgb(255,255,255)),Enum.NormalId.Front) end
 if ra then local cf,k=fit(char,ra) cf=cf*C(k.X*.475,.22*k.Y,0)*A(0,0,.05) part(ra,cf,V(.05,k.X*.40,k.X*.40),rgb(27,37,82),Enum.PartType.Cylinder) part(ra,cf*C(.02,0,0),V(.05,k.X*.27,k.X*.27),rgb(226,161,58),Enum.PartType.Cylinder) end
 if o.helmet~=false then local r=math.max(head.Size.X,head.Size.Y,head.Size.Z)*.5 mesh("F3Helmet",head,C(),V(r,r,r)) end
 f.Parent=char return f
end
-- the pack you pick up in the gravity hall: rides on the suit's own life support
function M.pack(char,o) o=o or {} local info=o.info or require(RS:WaitForChild("MeshInfo")) local torso,a=char:FindFirstChild("UpperTorso"),RS:WaitForChild("Assets"):FindFirstChild("JetPack2") local old=char:FindFirstChild("Jet pack") if old then old:Destroy() end if not torso or not a or o.off then return end
 local _,s=fit(char,torso) local q=info.JetPack2 local m=Instance.new("Model") m.Name="Jet pack" local p=a:Clone() p.Size=V(q[1]*s.X,q[2]*s.Y,q[3]*s.Z) p.Color=Color3.new(1,1,1) p.Material=Enum.Material.SmoothPlastic p.Transparency=0 p.Anchored=false p.CanCollide=false p.CanTouch=false p.CanQuery=false p.Massless=true local rel=C(q[4]*s.X,q[5]*s.Y,q[6]*s.Z)*A(0,pi,0) p.CFrame=torso.CFrame*rel local w=Instance.new("Weld") w.Part0=torso w.Part1=p w.C0=rel w.Parent=p p.Parent=m
 for _,x in {-1,1} do local at=Instance.new("Attachment") at.Name="Nozzle" at.Position=(rel:Inverse()*C(x*1.16*s.X,-1.34*s.Y,1.56*s.Z)).Position at.Orientation=V(0,0,0) at.Parent=p end m.Parent=char return m end
return M
