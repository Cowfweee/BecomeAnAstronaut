-- the one rifle in the game: an M4 with a holographic sight. the rifle range and the Jupiter fights both use it.
-- Gun.mesh(parent,k) works like Flight's F.mesh: returns {p=root,rel=CFrame,put=function(cf),hide=function(bool)}.
-- the model's origin sits 0.335 below the sight line, barrel along -Z, so cf*CFrame.new(0,-.335,-.62) puts the sight in front of an eye at cf.
-- Gun.mag(o) is the magazine: 30 rounds, a spare pool (nil means endless), 1.35 s reloads.
local Gun={CLIP=30,RELOAD=1.35,RATE=.105,SIGHT=.335,GRIP=Vector3.new(0,-.30,.62),FORE=Vector3.new(0,-.05,-.75)}
local src=script:WaitForChild("Rifle")
function Gun.mesh(parent,k)
	local p=src:Clone() k=k or 1
	if k~=1 then local c0=p.CFrame for _,d in p:GetDescendants() do if d:IsA("BasePart") then local l=c0:ToObjectSpace(d.CFrame) d.Size*=k d.CFrame=c0*(CFrame.new(l.Position*k)*(l-l.Position)) end end p.Size*=k end
	p.Parent=parent or workspace
	local all={p} for _,d in p:GetDescendants() do if d:IsA("BasePart") then all[#all+1]=d end end
	return {p=p,rel=CFrame.identity,all=all,put=function(cf) p.CFrame=cf end,hide=function(h) for _,d in all do d.LocalTransparencyModifier=h and 1 or 0 end end}
end
function Gun.mag(o)
	o=o or {} local M={clip=o.clip or Gun.CLIP,spare=o.spare,reloading=nil,next=0}
	function M.canFire(now) return not M.reloading and M.clip>0 and now>=M.next end
	function M.fire(now) if not M.canFire(now) then return false end M.clip-=1 M.next=now+Gun.RATE return true end
	function M.reload(now) if M.reloading or M.clip>=Gun.CLIP or (M.spare and M.spare<=0) then return false end M.reloading=now+Gun.RELOAD return true end
	-- 0..1 through a reload, for the hand animation
	function M.phase(now) return M.reloading and math.clamp(1-(M.reloading-now)/Gun.RELOAD,0,1) or 0 end
	function M.update(now) if M.reloading and now>=M.reloading then local n=Gun.CLIP-M.clip if M.spare then n=math.min(n,M.spare) M.spare-=n end M.clip+=n M.reloading=nil return true end return false end
	function M.empty() return M.clip<=0 and (M.spare~=nil and M.spare<=0) end
	return M
end
return Gun
