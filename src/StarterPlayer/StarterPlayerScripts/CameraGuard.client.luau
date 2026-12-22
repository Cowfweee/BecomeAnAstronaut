-- Keeps the follow camera out of scenery. Roblox's own camera only stops at solid parts, so it
-- used to slide into paintings, signs and ceiling lights. Large decorations are in the
-- CameraBlock collision group: queryable by this camera ray only, so nothing else changes.
local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local player = Players.LocalPlayer
local cam = workspace.CurrentCamera

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.CollisionGroup = "CameraRay"
params.RespectCanCollide = false

local RADIUS = 0.35 -- how close the lens may get to a surface
local GAP = 0.25

local function blocks(part)
	if part.Transparency > 0.25 or part.LocalTransparencyModifier > 0.25 then return false end
	local m = part:FindFirstAncestorOfClass("Model")
	while m do
		if m:FindFirstChildOfClass("Humanoid") then return false end
		m = m:FindFirstAncestorOfClass("Model")
	end
	return true
end

Run:BindToRenderStep("CameraGuard", Enum.RenderPriority.Camera.Value + 1, function()
	if cam.CameraType ~= Enum.CameraType.Custom then return end
	local char = player.Character
	if not char then return end
	local focus = cam.Focus.Position
	local offset = cam.CFrame.Position - focus
	local len = offset.Magnitude
	if len < 1 then return end -- first person
	local skip = { char }
	for _ = 1, 4 do
		params.FilterDescendantsInstances = skip
		local hit = workspace:Spherecast(focus, RADIUS, offset, params)
		if not hit then return end
		if blocks(hit.Instance) then
			local keep = math.max(0.5, hit.Distance - GAP)
			if keep < len then
				cam.CFrame = CFrame.new(focus + offset.Unit * keep) * cam.CFrame.Rotation
			end
			return
		end
		table.insert(skip, hit.Instance)
	end
end)
