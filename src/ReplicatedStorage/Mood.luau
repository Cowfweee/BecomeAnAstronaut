-- the light: school is an ordinary afternoon, everything after it happens at sunset, and the title is out in space
local Light=game:GetService("Lighting") local rgb=Color3.fromRGB
local M={} local now
local function keep(o,ks) local t={} for _,k in ks do t[k]=o[k] end return {o,t} end
local air=Light:FindFirstChildOfClass("Atmosphere") local clouds=workspace.Terrain:FindFirstChildOfClass("Clouds") local sky=Light:FindFirstChildOfClass("Sky") local rays=Light:FindFirstChildOfClass("SunRaysEffect") local cc=Light:FindFirstChildOfClass("ColorCorrectionEffect")
local day={keep(Light,{"ClockTime","GeographicLatitude","Brightness","Ambient","OutdoorAmbient","EnvironmentDiffuseScale","EnvironmentSpecularScale","ExposureCompensation","ColorShift_Top"})}
if air then day[#day+1]=keep(air,{"Density","Offset","Color","Decay","Glare","Haze"}) end
if clouds then day[#day+1]=keep(clouds,{"Cover","Density","Color","Enabled"}) end
if rays then day[#day+1]=keep(rays,{"Intensity","Spread","Enabled"}) end
if cc then day[#day+1]=keep(cc,{"Contrast","Saturation","TintColor"}) end
if sky then day[#day+1]=keep(sky,{"SkyboxBk","SkyboxDn","SkyboxFt","SkyboxLf","SkyboxRt","SkyboxUp","CelestialBodiesShown","StarCount","SunAngularSize","MoonAngularSize"}) end
local function put(o,t) if o then for k,v in t do o[k]=v end end end
local SKY={space={Ft=104997906257898,Bk=133968408581721,Lf=89150296258007,Rt=139096864901630,Up=93646855720096,Dn=73719017232519},storm={Ft=138337204556228,Bk=140446720183052,Lf=136099328226444,Rt=121570805577932,Up=75900106475053,Dn=131027134315904},spot={Ft=114606951435586,Bk=72173647039228,Lf=114225281858692,Rt=138043774393635,Up=71622111592803,Dn=82028971917840}}
local function stars() local a=game:GetService("ReplicatedStorage"):FindFirstChild("Assets") local f={CelestialBodiesShown=true,StarCount=0,SunAngularSize=7,MoonAngularSize=0} for i,k in {"Ft","Bk","Lf","Rt","Up","Dn"} do local q=a and a:FindFirstChild("IM_star"..i%3) if q then f["Skybox"..k]=q.TextureID end end put(sky,f) pcall(function() sky.SkyboxOrientation=Vector3.zero end) end
local function box(n) local f={CelestialBodiesShown=false,StarCount=0} if n=="tops" then local a=game:GetService("ReplicatedStorage"):FindFirstChild("Assets") for _,k in {"Ft","Bk","Lf","Rt","Up","Dn"} do local q=a and a:FindFirstChild("IM_tp"..k) if q then f["Skybox"..k]=q.TextureID end end else for k,v in SKY[n] do f["Skybox"..k]="rbxassetid://"..v end end put(sky,f) pcall(function() sky.SkyboxOrientation=Vector3.zero end) end
-- out here nothing below should ever show: the old landscape is a long way down, and it goes dark
local FOG={"FogStart","FogEnd","FogColor"} day[#day+1]=keep(Light,FOG)
function M.turn(deg) if sky then pcall(function() sky.SkyboxOrientation=Vector3.new(0,0,deg) end) end end
function M.set(n) if n==now then return end now=n
 for _,q in day do put(q[1],q[2]) end
 if n=="dusk" then
  put(Light,{ClockTime=17.62,Brightness=3,Ambient=rgb(88,79,90),OutdoorAmbient=rgb(168,140,143),ColorShift_Top=rgb(70,26,0),ExposureCompensation=-.02})
  put(air,{Density=.3,Offset=.12,Color=rgb(255,196,150),Decay=rgb(214,110,92),Glare=.55,Haze=1.5})
  put(clouds,{Cover=.62,Density=.42,Color=rgb(255,206,186)}) put(rays,{Intensity=.11,Spread=.85}) put(cc,{Saturation=.04,TintColor=rgb(255,246,238)}) put(sky,{SunAngularSize=17})
 elseif n=="space" or n=="ship" or n=="europa" then
  put(Light,{ClockTime=8,GeographicLatitude=62,Brightness=2.7,Ambient=rgb(40,43,58),OutdoorAmbient=rgb(40,43,58),EnvironmentDiffuseScale=0,EnvironmentSpecularScale=.1,ExposureCompensation=0})
  put(air,{Density=0,Haze=0,Glare=0,Offset=0}) put(clouds,{Enabled=false}) put(rays,{Enabled=false}) put(cc,{Saturation=0,Contrast=.05,TintColor=rgb(255,255,255)})
  stars() if n=="ship" then put(Light,{Ambient=rgb(84,86,98),OutdoorAmbient=rgb(84,86,98),Brightness=1.2}) elseif n=="europa" then put(Light,{GeographicLatitude=20,ClockTime=8.4,Ambient=rgb(58,66,92),OutdoorAmbient=rgb(58,66,92),Brightness=1.9,EnvironmentSpecularScale=0}) end
 elseif n=="tops" then -- over the cloud tops, low sun, a whole planet of weather underneath
  put(Light,{ClockTime=8,GeographicLatitude=0,Brightness=2.6,Ambient=rgb(86,66,60),OutdoorAmbient=rgb(104,80,70),ColorShift_Top=rgb(60,30,6),EnvironmentDiffuseScale=.1,EnvironmentSpecularScale=.2,ExposureCompensation=0})
  put(air,{Density=0,Haze=0,Glare=0,Offset=0}) put(clouds,{Enabled=false}) put(rays,{Enabled=false}) put(cc,{Saturation=.02,Contrast=.08,TintColor=rgb(255,246,238)}) box("tops")
 elseif n=="storm" then -- under the clouds: one low tear of light in the west, and not much else
  put(Light,{ClockTime=17.1,GeographicLatitude=20,Brightness=2.1,Ambient=rgb(150,122,108),OutdoorAmbient=rgb(192,154,130),ColorShift_Top=rgb(60,26,4),EnvironmentDiffuseScale=.2,EnvironmentSpecularScale=.2,ExposureCompensation=.25})
  put(air,{Density=.42,Offset=.05,Color=rgb(140,90,62),Decay=rgb(70,40,30),Glare=.3,Haze=2.2}) put(clouds,{Enabled=false}) put(rays,{Enabled=false}) put(cc,{Saturation=-.04,Contrast=.1,TintColor=rgb(255,240,226)}) box("storm")
 elseif n=="spot" then
  put(Light,{ClockTime=9.2,GeographicLatitude=0,Brightness=2.4,Ambient=rgb(96,66,62),OutdoorAmbient=rgb(132,92,84),ColorShift_Top=rgb(50,16,0),EnvironmentDiffuseScale=.2,EnvironmentSpecularScale=.3,ExposureCompensation=.05})
  put(air,{Density=.3,Offset=0,Color=rgb(156,66,40),Decay=rgb(150,60,36),Glare=0,Haze=0}) put(clouds,{Enabled=false}) put(rays,{Enabled=false}) put(cc,{Saturation=.05,Contrast=.08,TintColor=rgb(255,240,232)}) box("spot")
 end end
function M.dim() now="dim" put(Light,{Ambient=rgb(20,23,38),OutdoorAmbient=rgb(20,23,38),Brightness=.12}) end
function M.stage(s) M.set(s>=11 and "dusk" or "day") end
return M
