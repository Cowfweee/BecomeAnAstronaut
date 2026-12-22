-- Jupiter: one seamless painted sphere in eight pieces that all turn together, so there is never a line across it.
local C,A,pi=CFrame.new,CFrame.Angles,math.pi
local M={}
function M.build(parent,R,Info,Assets,o)
 o=o or {} local list={}
 for i=0,7 do local n="JH"..i local src,q=Assets:FindFirstChild(n),Info[n] if src and q then local p=src:Clone() p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false p.Size=Vector3.new(q[1],q[2],q[3])*R p.Material=Enum.Material.Sand p.Color=Color3.new(1,1,1) p.Parent=parent list[#list+1]={p,C(q[4]*R,q[5]*R,q[6]*R)*A(0,pi,0)} end end
 list.s0=o.spot or 0 return list
end
-- speed: radians a second at the equator
function M.step(list,centre,speed) local t=os.clock()*speed if list.t0==nil then list.t0=t end t-=list.t0 local c=centre*A(0,t+list.s0,0) for _,q in ipairs(list) do q[1].CFrame=c*q[2] end end
return M
