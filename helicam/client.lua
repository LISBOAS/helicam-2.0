local V,N,f,fl=vector3,SendNUIMessage,string.format,math.floor
local A,cam,zoom,vm,lk,light,ops,myNet=false,nil,45.0,0,nil,false,{}
local tT,tS,cS,cT,cZ,cD,cE=0,0,"---","---",0,0,0
local VM,K,C={"EO DAY (COLOR)","NVG / LOW-LIGHT","IR: WHITE-HOT","IR: BLACK-HOT"},{75,69,22,246},{}
-- modelo = {frente, altura} da camera
for n,o in pairs{as350b3={3.2,-1.2},p3orionnn={9.5,-2.2},seahawko={3.2,-1.2},esquilooo={2.4,-1},as35o0={2.4,-1},polmavo={2.6,-1.1},buzzard2o={2.4,-.9},supervolitoo={2.8,-1.1},cargobobo={5.5,-2}}do C[GetHashKey(n)]={V(0,o[1],o[2]),n:upper()}end
RegisterNetEvent("flir:setOperator",function(n,o)ops[n]=o and o~=0 and o or nil end)
local function snd(s)PlaySoundFrontend(-1,s,"HUD_FRONTEND_DEFAULT_SOUNDSET",true)end
local function me()return GetPlayerServerId(PlayerId())end
local function kn(e)return fl(GetEntitySpeed(e)*1.94384).." KTS"end
local function hd(e)return f("%03d °T",fl(GetEntityHeading(e)%360))end
local function net(v)
if not v or not DoesEntityExist(v)then return end
if not NetworkGetEntityIsNetworked(v)then NetworkRegisterEntityAsNetworked(v)end
local n=NetworkGetNetworkIdFromEntity(v)return n and n>0 and n or nil end
local function busy(v)
local n=net(v)local o=n and ops[n]
if not o or o==me()then return false end
local p=GetPlayerFromServerId(o)
if p~=-1 and NetworkIsPlayerActive(p)and GetVehiclePedIsIn(GetPlayerPed(p),false)==v then return true end
ops[n]=nil return false end
local function claim(v,on)
local n=net(v)if not n then return end
local m=me()
if on then ops[n]=m myNet=n else if ops[n]==m then ops[n]=nil end if myNet==n then myNet=nil end end
TriggerServerEvent("flir:syncOperator",n,on and m)end
local function dir(r)local z,x=math.rad(r.z),math.rad(r.x)local c=math.abs(math.cos(x))return V(-math.sin(z)*c,math.cos(z)*c,math.sin(x))end
local function ray()
local c=GetCamCoord(cam)local e=c+dir(GetCamRot(cam,2))*1500.0
local _,h,p,_,ent=GetShapeTestResult(StartShapeTestRay(c.x,c.y,c.z,e.x,e.y,e.z,3,PlayerPedId(),0))
return h==1,p,ent end
local function st(c)local a,b=GetStreetNameAtCoord(c.x,c.y,c.z)a=GetStreetNameFromHashKey(a)b=b~=0 and GetStreetNameFromHashKey(b)or""return b~=""and a.." - "..b or a end
local function info(e)
local p=(GetVehicleNumberPlateText(e)or""):match("^%s*(.-)%s*$")
local m=GetEntityModel(e)local d=GetDisplayNameFromVehicleModel(m)local n
if d and d~=""and d~="CARNOTFOUND"then local l=GetLabelText(d)n=l~=""and l~="NULL"and l or d else n=C[m]and C[m][2]or tostring(m)end
return p~=""and p or"SEM PLACA",n:upper()end
local function lockUI(e)local p,n="---","---"if e then p,n=info(e)end N{v={tb=e and"block"or"none"},t={plate=p,hash=n,lk=e and"LOCK "..p or"LOCK NONE"}}end
local function unlock(s)
lk=nil
if cam and DoesCamExist(cam)then StopCamPointing(cam)local r=GetCamRot(cam,2)SetCamRot(cam,r.x,r.y,r.z,2)end
if s then snd("BACK")end lockUI()end
local function vision()SetNightvision(vm==1)SetSeethrough(vm>1)ClearTimecycleModifier()if vm==3 then SetTimecycleModifier("cinema")end snd("NAV_UP_DOWN")N{t={vm=VM[vm+1]}}end
local function toggle(v,on)
if on then
if busy(v)then snd("BACK")BeginTextCommandThefeedPost("STRING")AddTextComponentSubstringPlayerName("~w~A câmera já está em uso por outro tripulante.")return EndTextCommandThefeedPostTicker(false,true)end
claim(v,true)A=true
local o=C[GetEntityModel(v)][1]
cam=CreateCam("DEFAULT_SCRIPTED_CAMERA",true)
AttachCamToEntity(cam,v,o.x,o.y,o.z,true)SetCamRot(cam,-15.0,0.0,GetEntityHeading(v),2)SetCamFov(cam,zoom)
RenderScriptCams(true,true,400,true,true)DisplayRadar(false)
tT,tS,vm=0,0,0 N{v={c="block"}}vision()
else
A=false
if v and DoesEntityExist(v)then claim(v,false)elseif myNet then
local p=NetworkGetEntityFromNetworkId(myNet)
if p and DoesEntityExist(p)then claim(p,false)else ops[myNet]=nil myNet=nil end end
unlock()RenderScriptCams(false,true,400,true,true)
if cam and DoesCamExist(cam)then DestroyCam(cam,false)end
cam,zoom,light=nil,45.0,false
SetNightvision(false)SetSeethrough(false)ClearTimecycleModifier()DisplayRadar(true)N{v={c="none"}}
end end
CreateThread(function()while true do
local w,p=500,PlayerPedId()
if IsPedInAnyVehicle(p,false)then
local v=GetVehiclePedIsIn(p,false)
if C[GetEntityModel(v)]then
w=0
if A and busy(v)then toggle(v,false)end
if IsControlJustPressed(0,38)then toggle(v,not A)end
if A then
DisplayRadar(false)HideHudAndRadarThisFrame()
for _,k in ipairs(K)do DisableControlAction(0,k,true)end
if IsDisabledControlJustPressed(0,246)then vm=(vm+1)%4 vision()end
if IsControlJustPressed(0,47)then light=not light snd("SELECT")end
if IsDisabledControlJustPressed(0,22)then
if lk then unlock(true)else
local h,_,e=ray()
if h and DoesEntityExist(e)and IsEntityAVehicle(e)then lk=e snd("SELECT")lockUI(e)else snd("BACK")end end end
local d=IsControlPressed(0,39)and-1.5 or IsControlPressed(0,40)and 1.5
if d then zoom=math.max(4.0,math.min(85.0,zoom+d))SetCamFov(cam,zoom)end
local L,c=lk and DoesEntityExist(lk),GetCamCoord(cam)
if L then
local t=GetEntityCoords(lk)PointCamAtCoord(cam,t.x,t.y,t.z)
if #(c-t)>1500.0 then unlock()L=false end
else
if lk then unlock()end
local r=GetCamRot(cam,2)
SetCamRot(cam,math.max(-89.0,math.min(20.0,r.x-GetDisabledControlNormal(0,2)*2.5)),r.y,r.z-GetDisabledControlNormal(0,1)*2.5,2)end
if light then
local o,d=c-V(0,0,.5)
if L then d=GetEntityCoords(lk)-o local n=#d d=n>.001 and d/n or V(0,0,-1)else d=dir(GetCamRot(cam,2))end
DrawSpotLightWithShadow(o.x,o.y,o.z,d.x,d.y,d.z,255,255,255,450.0,8.0,1.0,18.0,50.0,1)end
local now,vc=GetGameTimer(),GetEntityCoords(v)
if now-tS>=180 then
tS=now local h,hc,he=ray()
cE,cD,cZ,cS,cT=h and he or 0,h and fl(#(vc-hc))or 0,h and fl(hc.z*3.28084)or 0,st(vc),h and st(hc)or"---"
if L then lockUI(lk)end end
if now-tT>=100 then
tT=now
local r,g=GetCamRot(cam,2),L and lk or cE~=0 and DoesEntityExist(cE)and IsEntityAVehicle(cE)and cE
local y=-r.z%360
N{s={st=f("translateX(%.1fpx)",120-fl(y)*2.4),ph=f("rotate(%.1fdeg)",r.x),yh=f("rotate(%.1fdeg)",y)},t={cs=cS,ts=cT,spd=kn(v),hdg=hd(v),alt=fl(vc.z*3.28084).." FT",tspd=g and kn(g)or"--- KTS",thdg=g and hd(g)or"--- °T",elv=cZ.." FT",slt=cD.." M",fov=fl(zoom).."°",ls=light and(L and"LIGHT LOCK"or"LIGHT ON")or"LIGHT OFF",cr=f("%03d°T",fl(y)),pv=fl(r.x+.5).."°",yv=fl(y+.5).."°",dt=f("%02d/%02d/%02d",GetClockDayOfMonth(),GetClockMonth()+1,GetClockYear()%100),tm=f("%02d:%02d:%02d Z",GetClockHours(),GetClockMinutes(),GetClockSeconds())}}end
end end
elseif A then toggle(nil,false)end
Wait(w)end end)
AddEventHandler("onResourceStop",function(r)if r==GetCurrentResourceName()and A then toggle(nil,false)end end)
RegisterCommand("ajustarflir",function(_,a)if A and cam then AttachCamToEntity(cam,GetVehiclePedIsIn(PlayerPedId(),false),tonumber(a[1])or 0.0,tonumber(a[2])or 9.5,tonumber(a[3])or-2.2,true)end end)
