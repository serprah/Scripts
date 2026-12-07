-- ZeroH Hub build59: normal Key Access and cached teleport resume.
local body=[==========[
local a=(function()local a=(function()local a={}a.__index=a a.website=
'https://zeroh-auth.pages.dev/'a.myKeys='https://zeroh-auth.pages.dev/#my-keys'a
.endpoint=[[https://zeroh-auth-api.smvserprah.workers.dev/api/v1/validate]]a.
messages={locked='Enter your ZeroH key to continue.',missing=
'Paste the full key from My keys.',checking='Checking your key\u{2026}',accepted
='Key verified.',rejected=
[[This key could not be accepted. Check My keys for expiry or renewal. If it is already active on another installation, contact support.]]
,expired='Your access expired. Renew in My keys, then validate again.',rateLimit
='Too many requests. Wait for the retry timer.',offline=
[[The key service is temporarily unavailable. Try again in a moment.]],response=
[[The key service returned an unexpected response. Try again in a moment.]],
storage=
[[Saved access could not be read or updated. Check storage and try again.]],
remembered='Your key is saved. Select Validate to check it.',closed=
'This session has ended.'}local b=120000 local c=3000 local function d(e)return
type(e)=='string'and#e==36 and e:lower():match(
'^%x%x%x%x%x%x%x%x%-%x%x%x%x%-4%x%x%x%-[89ab]%x%x%x%-%x+$')~=nil end local 
function e(f)if type(f)~='string'or#f>128 then return nil end local g=f:match(
'^%s*(.-)%s*$')if#g~=64 or not g:match('^ZH%-%x+%-%x+$')then return nil end
local h,i=g:match('^ZH%-(%x+)%-(%x+)$')if#h~=12 or#i~=48 then return nil end
return g end local function f(g,h)if type(g)~='table'then return nil end for i,j
in pairs(g)do if type(i)=='string'and i:lower()==h then return j end end end
local function g(h,i,j)local k=f(i,'retry-after')if type(k)=='string'or type(k)
=='number'then local l=tostring(k):match('^%s*(%d+)%s*$')if l then return j+
tonumber(l)*1000 end if h.httpDate then local m,n=pcall(h.httpDate,k)if m and
type(n)=='number'then return math.max(j,n)end end end return j+60000 end
function a.new(h)return setmetatable({deps=h,status='locked',retryAt=0},a)end
function a:_notify()if self.deps.onChange then pcall(self.deps.onChange,self:
view())end end function a:_lock(h)local i=self.grant~=nil self.grant=nil self.
status=h if i and self.deps.onLock then pcall(self.deps.onLock,h)end end
function a:view()local h=self.deps.now()local i=self.grant local j=i and i.
expiresAt and math.max(0,i.expiresAt-h)local k=i~=nil and(j==nil or j>0)local l=
j==0 and'expired'or self.status return{status=l,message=a.messages[l],busy=self.
busy==true,allowed=k,kind=k and i.kind or nil,remainingMs=j,retrySeconds=math.
ceil(math.max(0,self.retryAt-h)/1000),hasRememberedKey=self.remembered~=nil,
storageWarning=self.storageWarning==true}end function a:_load()if self.
installationId then return end local h=self.deps.load()if h==nil then local i=
self.deps.uuid()assert(d(i))self.deps.save({installationId=i})self.
installationId=i return end assert(type(h)=='table'and d(h.installationId))self.
installationId=h.installationId self.remembered=e(h.key)end function a:_request(
h)local i,j=pcall(self.deps.post,a.endpoint,{key=h,installationId=self.
installationId})local k=self.deps.now()if not i or type(j)~='table'or type(j.
status)~='number'then return'offline',nil,k+c end if j.status==429 then return
'rateLimit',nil,g(self.deps,j.headers,k)end if j.status==403 then return
'rejected'end if j.status>=500 then return'offline',nil,k+c end if j.status==400
or j.status==413 or j.status==415 then return'rejected'end if j.status~=200 then
return'response',nil,k+c end local l=j.body if type(l)~='table'or l.valid~=true
then return'response',nil,k+c end if l.kind=='lifetime'and l.expiresAt==nil and
j.nullExpiry==true then return'accepted',{kind=l.kind}end local m=l.expiresAt if
(l.kind~='free'and l.kind~='premium')or type(m)~='number'or m~=m or m==math.huge
or m%1~=0 then return'response',nil,k+c end if m<=k then return'expired'end
return'accepted',{kind=l.kind,expiresAt=m}end function a:_validate(h,i,j)if self
.closed or self.busy or self.deps.now()<self.retryAt then return false end self.
busy=true self.status='checking'self:_notify()local k=pcall(function()self:
_load()end)if self.closed then return false end local l=e(h)if h==nil or h==''
then l=j and self.key or self.remembered or self.key end local m,n,o='storage',
nil,nil if k then if l then if self.key~=l then self:_lock('checking')end m,n,o=
self:_request(l)else m='missing'end end if self.closed then return false end
self.retryAt=o or 0 self.key=l if n then self.status=m self.grant=n self.
nextCheck=self.deps.now()+b else self.nextCheck=j and o and not self.usedRetry
and math.max(o,self.deps.now()+c)or nil self:_lock(m)end if not j and k then
local p=self.remembered if i==false then p=nil end if i==true and n then p=l end
if p~=self.remembered then local q=pcall(self.deps.save,{installationId=self.
installationId,key=p})self.storageWarning=not q if q then self.remembered=p end
end end self.busy=false if self.closed then return false end self:_notify()
return self:view().allowed end function a:validate(h,i)if self.closed or self.
busy or self.deps.now()<self.retryAt then return false end self.usedRetry=false
return self:_validate(h,i,false)end function a:restore()if self.closed or self.
busy or self.grant then return false end self.busy=true local h=pcall(function()
self:_load()end)self.busy=false if self.closed then return false end self.status
=not h and'storage'or self.remembered and'remembered'or'locked'self:_notify()
return h end function a:authorizeExecution()if self.busy or self.deps.now()<self
.retryAt or not self:view().allowed then return false end self.usedRetry=false
return self:_validate(self.key,nil,true)end function a:tick()if self.closed then
return end local h=self.deps.now()if self.grant and self.grant.expiresAt and
self.grant.expiresAt<=h then self:_lock('expired')self.nextCheck=nil self:
_notify()end if self.nextCheck and self.nextCheck<=h and not self.busy then self
.usedRetry=self.grant==nil self:_validate(self.key,nil,true)end end function a:
close()if self.closed then return end self.closed=true self.busy=false self.key=
nil self.remembered=nil self.nextCheck=nil self:_lock('closed')self:_notify()end
return a end)()local b=game:GetService('HttpService')local c=game:GetService(
'Players')local d=getgenv()if d.ZeroHAccessSession then d.ZeroHAccessSession:
Destroy()end local e=c.LocalPlayer:WaitForChild('PlayerGui'):FindFirstChild(
'ZerohScriptHub')if e then local f=e:FindFirstChild('Cleanup connected tools')if
f then pcall(function()f:Invoke()end)end e:Destroy()end local f={}local g=
'ZeroH-access-v1.json'local h=Instance.new('ScreenGui')h.Name='ZeroHKeyAccess'h.
ResetOnSpawn=false h.DisplayOrder=110 h.ZIndexBehavior=Enum.ZIndexBehavior.
Sibling h.Parent=c.LocalPlayer:WaitForChild('PlayerGui')local i=game:GetService(
'TweenService')local j={'#211A30','#29233B','#4C3D61','#FFF4FB','#C5B9D6',
'#FFB3D5'}local k={Aurora={'#211F38','#252A40','#434963','#F4F2FF','#B8C0DB',
'#C8B7FF'},Green={'#19251F','#202E25','#3D5343','#EFF8EC','#B7C9B9','#B6E889'},
Black={'#141416','#1C1D21','#373940','#F3F4F6','#B4B7C1','#E0E3EA'}}pcall(
function()local l=b:JSONDecode(readfile('ZeroH-settings-'..tostring(c.
LocalPlayer.UserId)..'.json'))local m=l.hub and l.hub.themeName j=k[m]or j end)
local l={}for m,n in ipairs(j)do local o=Color3.fromHex(n)local function p(q)
return q<=0.04045 and q/12.92 or((q+0.055)/1.055)^2.4 end l[m]=Color3.new(p(o.R)
,p(o.G),p(o.B))end local function m(n,o,p)local q=Instance.new(n)for r,s in
pairs(p)do q[r]=s end q.Parent=o return q end local function n(o,p)m('UICorner',
o,{CornerRadius=UDim.new(0,p)})end local o=m('Frame',h,{Name='ZeroH Key Screen',
Size=UDim2.fromOffset(520,500),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.
fromScale(0.5,0.5),BackgroundColor3=l[1],BorderSizePixel=0,Active=true,ZIndex=50
})n(o,22)o.ClipsDescendants=true m('UIStroke',o,{Color=l[3],Transparency=0.15})
m('UIGradient',o,{Color=ColorSequence.new(Color3.new(1,1,1),Color3.new(0.75,0.75
,0.75)),Rotation=105})local p=m('UIScale',o,{Scale=1})local function q()local r=
o.Parent.AbsoluteSize p.Scale=math.min(1,math.max(0.4,(r.X-28)/520),math.max(0.4
,(r.Y-28)/500))end h:GetPropertyChangedSignal('AbsoluteSize'):Connect(q)task.
defer(q)local function r(s,t,u,v,w,x)return m('TextLabel',o,{Name=s,Text=t,
Position=UDim2.fromOffset(30,u),Size=UDim2.new(1,-60,0,v),BackgroundTransparency
=1,TextColor3=x or l[4],TextSize=w,FontFace=Font.fromEnum(Enum.Font.GothamMedium
),TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Center})end local s=m(
'Frame',o,{Name='Sunset atmosphere',Position=UDim2.fromOffset(0,0),Size=UDim2.
new(1,0,0,205),BackgroundColor3=l[6],BackgroundTransparency=0.88,BorderSizePixel
=0})m('UIGradient',s,{Transparency=NumberSequence.new({NumberSequenceKeypoint.
new(0,0.1),NumberSequenceKeypoint.new(1,1)}),Rotation=90})for t=1,3 do local u=
m('Frame',s,{Name='Halo '..t,Size=UDim2.fromOffset(190+t*80,190+t*80),
AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0.5,0,0,106),
BackgroundTransparency=1})n(u,250)m('UIStroke',u,{Color=l[6],Thickness=1,
Transparency=0.86+t*0.03})end for t=1,5 do m('Frame',s,{Name='Horizon line '..t,
Position=UDim2.new(0,0,0,150+t*9),Size=UDim2.new(1,0,0,1),BackgroundColor3=l[6],
BackgroundTransparency=0.92,BorderSizePixel=0})end r('Brand','ZEROH  /  ACCESS',
22,20,11,l[5])local t=
[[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]]
local u pcall(function()local v=
[[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/]]local w={}
for x=1,#v do w[v:sub(x,x)]=x-1 end local x={}for y=1,#t,4 do local z,A,B,C=t:
sub(y,y),t:sub(y+1,y+1),t:sub(y+2,y+2),t:sub(y+3,y+3)local D=(w[z]or 0)*262144+(
w[A]or 0)*4096+(w[B]or 0)*64+(w[C]or 0)table.insert(x,string.char(math.floor(D/
65536)%256))if B~='='then table.insert(x,string.char(math.floor(D/256)%256))end
if C~='='then table.insert(x,string.char(D%256))end end local y=
'ZeroH-monogram-v1.png'writefile(y,table.concat(x))local z=getcustomasset or
getsynasset if z then u=z(y)end end)local v=m('ImageLabel',o,{Name='ZH logo',
Image=u or'',Size=UDim2.fromOffset(180,122),AnchorPoint=Vector2.new(0.5,0),
Position=UDim2.new(0.5,0,0,55),BackgroundTransparency=1,ScaleType=Enum.ScaleType
.Fit})if not u then local w=r('ZH wordmark','ZH',68,85,58,l[6])w.FontFace=Font.
fromEnum(Enum.Font.GothamBlack)end local w=r('Title','Unlock ZeroH.',184,42,34)w
.FontFace=Font.fromEnum(Enum.Font.GothamBold)local x=r('Status',
'One key. Your whole workspace.',236,44,13,l[5])local y=m('TextBox',o,{Name=
'Key input',PlaceholderText='Paste your ZeroH key',Text='',ClearTextOnFocus=
false,TextTruncate=Enum.TextTruncate.AtEnd,TextColor3=l[4],PlaceholderColor3=l[5
],BackgroundColor3=l[2],TextSize=14,FontFace=Font.fromEnum(Enum.Font.
GothamMedium),Size=UDim2.new(1,-88,0,52),Position=UDim2.fromOffset(44,302)})n(y,
14)local z=m('UIStroke',y,{Color=l[3],Transparency=0.2})local function A(B,C)i:
Create(B,TweenInfo.new(0.18,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),C):
Play()end y.Focused:Connect(function()A(z,{Color=l[6]})end)y.FocusLost:Connect(
function()A(z,{Color=l[3]})end)local B=m('Frame',o,{Name='Key actions',Size=
UDim2.new(1,-88,0,48),Position=UDim2.fromOffset(44,368),BackgroundTransparency=1
})local function C(D,E,F,G,H)local I=m('TextButton',B,{Name=D,Text=E,Size=UDim2.
new(0.5,-6,1,0),Position=UDim2.new(F and 0 or 0.5,F and 0 or 6,0,0),TextSize=13,
FontFace=Font.fromEnum(Enum.Font.GothamBold),TextColor3=G and l[1]or l[4],
BackgroundColor3=G and l[6]or l[2],AutoButtonColor=false,BorderSizePixel=0})n(I,
14)local J=m('UIScale',I,{Scale=1})I.MouseButton1Down:Connect(function()A(J,{
Scale=0.97})end)I.MouseButton1Up:Connect(function()A(J,{Scale=1})end)if G then
m('UIGradient',I,{Color=ColorSequence.new(Color3.new(1,1,1),Color3.new(0.88,0.88
,0.88)),Rotation=25})m('UIStroke',I,{Color=l[6],Thickness=1,Transparency=0.2})
end if not G then m('UIStroke',I,{Color=l[3],Transparency=0.25})end I.MouseEnter
:Connect(function()A(I,{BackgroundTransparency=0.15})end)I.MouseLeave:Connect(
function()A(I,{BackgroundTransparency=0})A(J,{Scale=1})end)I.Activated:Connect(
function(...)task.spawn(H,...)end)return I end local D=r('Link status',
'Remembered on this device.',435,18,11,l[5])local E=m('TextBox',o,{Name=
'Key website',Text=a.website,TextEditable=false,ClearTextOnFocus=false,
TextColor3=l[5],FontFace=Font.fromEnum(Enum.Font.Gotham),TextSize=11,
BackgroundTransparency=1,Size=UDim2.new(1,-60,0,20),Position=UDim2.fromOffset(30
,464),Visible=false})local function F(G)E.Text=G E.Visible=true if type(
setclipboard)=='function'and pcall(setclipboard,G)then D.Text=
'Link copied. Open it in your browser.'else D.Text=
'Copy the address below into your browser.'end end local G local H local 
function I(J)if f.closed then return end h:SetAttribute('AccessStatus',J.status)
h:SetAttribute('AccessAllowed',J.allowed)o.Visible=not J.allowed if f.shield
then f.shield.Visible=o.Visible end x.Text=J.message if J.storageWarning then x.
Text..=' Your key could not be saved.'end if H then H.Text=J.busy and
'Checking...'or J.retrySeconds>0 and'Wait '..J.retrySeconds..'s'or'Validate Key'
H.Interactable=not J.busy and J.retrySeconds==0 end if f.hub and f.hub.Parent
then f.hub:SetAttribute('AccessAllowed',J.allowed)f.hub:SetAttribute(
'AccessKind',J.kind)f.hub:SetAttribute('AccessRemainingSeconds',J.remainingMs
and math.ceil(J.remainingMs/1000))end end local J=request or http_request or(syn
and syn.request)local K=false G=a.new({now=function()return DateTime.now().
UnixTimestampMillis end,uuid=function()return b:GenerateGUID(false)end,load=
function()assert(type(readfile)=='function'and type(writefile)=='function'and
type(isfile)=='function')if not isfile(g)then return nil end return b:
JSONDecode(readfile(g))end,save=function(L)local M=b:JSONEncode(L)writefile(g,M)
assert(readfile(g)==M)end,post=function(L,M)assert(type(J)=='function')assert(
not K)K=true local N,O=false,nil task.spawn(function()local P,Q=pcall(J,{Url=L,
Method='POST',Headers={['Content-Type']='application/json'},Body=b:JSONEncode(M)
,Timeout=12})if P then O=Q end h:SetAttribute('ValidationHttpStatus',P and type(
Q)=='table'and Q.StatusCode or 0)h:SetAttribute('ValidationTransportCompleted',
true)K=false N=true end)local P=os.clock()+13 repeat task.wait(0.05)until N or f
.closed or os.clock()>=P assert(N and type(O)=='table')local Q if type(O.Body)==
'string'and#O.Body<=4096 then local R,S=pcall(b.JSONDecode,b,O.Body)if R then Q=
S end end return{status=O.StatusCode,body=Q,headers=O.Headers,nullExpiry=type(O.
Body)=='string'and O.Body:match('"expiresAt"%s*:%s*null%s*[,}]')~=nil}end,
httpDate=function(L)local M={Jan=1,Feb=2,Mar=3,Apr=4,May=5,Jun=6,Jul=7,Aug=8,Sep
=9,Oct=10,Nov=11,Dec=12}local N,O,P,Q,R,S=tostring(L):match(
'^%a+, (%d%d) (%a%a%a) (%d%d%d%d) (%d%d):(%d%d):(%d%d) GMT$')if N and M[O]then
return DateTime.fromUniversalTime(tonumber(P),M[O],tonumber(N),tonumber(Q),
tonumber(R),tonumber(S)).UnixTimestampMillis end end,onChange=I,onLock=function(
)if f.hub and f.hub.Parent then local L=f.hub:FindFirstChild(
'Cleanup connected tools')if L then pcall(function()L:Invoke(true)end)end local
M=f.hub:FindFirstChild('Safe area')local N=M and M:FindFirstChild('Glass hub')if
N then N.Visible=true end end end})H=C('Validate','Validate Key',true,true,
function()local L=y.Text y.Text=''G:validate(L,true)end)C('Get Key','Get Key',
false,false,function()F(a.website)end)function f:Guard()local L=G:
authorizeExecution()I(G:view())return L and not self.closed end function f:
IsAllowed()return not self.closed and G:view().allowed end function f:Logo()
return u or''end function f:SetTheme(L)if self.badge then self.badge.TextColor3=
L.muted end local M={L.panel,L.surface,L.border,L.ink,L.muted,L.accent}local N=o
:GetDescendants()table.insert(N,o)if self.shield then table.insert(N,self.shield
)end for O,P in ipairs(N)do for Q,R in ipairs(l)do if P:IsA('GuiObject')and P.
BackgroundColor3==R then P.BackgroundColor3=M[Q]end if(P:IsA('TextLabel')or P:
IsA('TextButton')or P:IsA('TextBox'))and P.TextColor3==R then P.TextColor3=M[Q]
end if P:IsA('UIStroke')and P.Color==R then P.Color=M[Q]end end end for O,P in
ipairs(M)do l[O]=P end end function f:Attach(L,M)self.hub=L local N=Instance.
new('Frame')N.Name='Key access shield'N.Size=UDim2.fromScale(1,1)N.
BackgroundColor3=o.BackgroundColor3 N.BackgroundTransparency=0.04 N.Active=true
N.ZIndex=50 N.Parent=M self.shield=N o.Parent=N o.Position=UDim2.new(0.5,0,0.5,0
)M:GetPropertyChangedSignal('AbsoluteSize'):Connect(q)task.defer(q)local O=
Instance.new('TextButton')O.Name='Access remaining'O.Size=UDim2.fromOffset(155,
22)O.Position=UDim2.new(0.5,-77,0,38)O.BackgroundTransparency=1 O.TextColor3=
Color3.fromRGB(240,196,222)O.Font=Enum.Font.GothamMedium O.TextSize=11 O.Parent=
M O.Activated:Connect(function()F(a.myKeys)O.Text='Renewal link copied'end)self.
badge=O L.Destroying:Connect(function()self:Destroy()end)end function f:Destroy(
)if self.closed then return end self.closed=true G:close()if self.hub and self.
hub.Parent then local L=self.hub:FindFirstChild('Cleanup connected tools')if L
then pcall(function()L:Invoke()end)end self.hub:Destroy()end h:Destroy()if self.
shield and self.shield.Parent then self.shield:Destroy()end if o.Parent then o:
Destroy()end if d.ZeroHAccessSession==self then d.ZeroHAccessSession=nil end end
d.ZeroHAccessSession=f G:restore()if G:view().hasRememberedKey then task.spawn(
function()G:validate(nil,true)end)end task.spawn(function()while not f.closed do
G:tick()local L=G:view()I(L)if f.shield then f.shield.Visible=o.Visible end if f
.badge then f.badge.Text=L.allowed and(L.kind=='lifetime'and'Lifetime access'or
string.format('%s \u{b7} %dh %02dm',L.kind,math.floor((L.remainingMs or 0)/
3600000),math.floor((L.remainingMs or 0)/60000)%60))or'Renew access'end task.
wait(1)end end)while not f.closed and not G:view().allowed do task.wait(0.1)end
return f end)()if a.closed then return end local b=game:GetService('Players')
local c=game:GetService('UserInputService')local d=game:GetService('GuiService')
local e=game:GetService('TweenService')local f=game:GetService('RunService')
local g=game:GetService('TeleportService')local h=getfenv().STATE local i=b.
LocalPlayer if not i then warn(
'Zeroh Script Hub needs a Roblox client with a local player.')return end local j
=i:WaitForChild('PlayerGui')local k='ZerohScriptHub'local l=
'ZerohStartupBackdrop'for m,n in ipairs(j:GetChildren())do if n:IsA('ScreenGui')
and(n.Name==k or n.Name==l or n.Name=='ZeroHAnimalSniperOverlay')then local o=n:
FindFirstChild('Cleanup connected tools')if o and o:IsA('BindableFunction')then
pcall(function()o:Invoke()end)end n:Destroy()end end local m={{id='10563114921',
universeId=10563114921,placeId=107778070777162,name='Steal An Egg',genre=
'Simulation',players=582338,color='#384E83'},{id='994732206',universeId=
994732206,placeId=2753915549,name='Blox Fruits',genre='RPG',players=189324,color
='#4E3B7F'},{id='1686885941',universeId=1686885941,placeId=4924922222,name=
'Brookhaven RP',genre='Roleplay',players=169696,color='#286176'},{id='383310974'
,universeId=383310974,placeId=920587237,name='[] Adopt Me!',genre='Roleplay',
players=159348,color='#3A536F'},{id='10766972131',universeId=10766972131,placeId
=120219252362013,name='Throw Food For Animals',genre='Simulation',players=140472
,color='#384E83'},{id='7326934954',universeId=7326934954,placeId=79546208627805,
name='99 Nights in the Forest',genre='Survival',players=131679,color='#4E3B7F'},
{id='7660436108',universeId=7660436108,placeId=107573139811370,name=
'[ANNI P2] Anime Crusaders X',genre='Strategy',players=101963,color='#286176'},{
id='6035872082',universeId=6035872082,placeId=17625359962,name='[] RIVALS',genre
='Shooter',players=95175,color='#3A536F'},{id='3317771874',universeId=3317771874
,placeId=8737899170,name='[TURKEY] Pet Simulator 99!',genre='Simulation',players
=94551,color='#384E83'},{id='6701277882',universeId=6701277882,placeId=
121864768012064,name='[UPD] Fish It!',genre='Simulation',players=68139,color=
'#4E3B7F'},{id='3183403065',universeId=3183403065,placeId=8304191830,name=
'[UPD 21.5] Anime Adventures',genre='Strategy',players=66043,color='#286176'},{
id='66654135',universeId=66654135,placeId=142823291,name='Murder Mystery 2',
genre='Survival',players=62926,color='#3A536F'},{id='5569032992',universeId=
5569032992,placeId=16116270224,name="Dandy's World [1.0]",genre='Survival',
players=58181,color='#384E83'},{id='5750914919',universeId=5750914919,placeId=
16732694052,name='Fisch [FISCHGIVING]',genre='Simulation',players=52971,color=
'#4E3B7F'},{id='10765288803',universeId=10765288803,placeId=114326934417838,name
='Break and Steal an Egg',genre='Simulation',players=52573,color='#286176'},{id=
'10773618503',universeId=10773618503,placeId=101277003916102,name=
'Hyper Realistic Ragdoll',genre='Simulation',players=46902,color='#3A536F'},{id=
'10778869268',universeId=10778869268,placeId=98487757108234,name=
'The Great Build',genre='Entertainment',players=46304,color='#384E83'},{id=
'10629695169',universeId=10629695169,placeId=72858262610964,name=
'Tap Simulator REBORN',genre='Simulation',players=45863,color='#4E3B7F'},{id=
'601130232',universeId=601130232,placeId=1537690962,name='Bee Swarm Simulator',
genre='Simulation',players=44598,color='#286176'},{id='3508322461',universeId=
3508322461,placeId=9391468976,name='[] Jujutsu Shenanigans',genre='Action',
players=44499,color='#3A536F'},{id='2711375305',universeId=2711375305,placeId=
7041939546,name='Catalog Avatar Creator',genre='Shopping',players=38596,color=
'#384E83'},{id='5361032378',universeId=5361032378,placeId=15532962292,name=
"Sol's RNG [ Part 2 ]",genre='Simulation',players=37746,color='#4E3B7F'},{id=
'4658598196',universeId=4658598196,placeId=13379208636,name=
'Attack on Titan Revolution',genre='RPG',players=35071,color='#286176'},{id=
'6739698191',universeId=6739698191,placeId=93978595733734,name=
'[WEEK 4 x BUTCHER] Violence District',genre='Survival',players=34556,color=
'#3A536F'},{id='5203828273',universeId=5203828273,placeId=15101393044,name=
'[SALE] Dress To Impress',genre='Roleplay',players=33408,color='#384E83'},{id=
'10775182046',universeId=10775182046,placeId=129081220403721,name='Throw a Seed'
,genre='Simulation',players=30051,color='#4E3B7F'},{id='3647333358',universeId=
3647333358,placeId=9872472334,name='[] Evade',genre='Survival',players=29632,
color='#286176'},{id='3808081382',universeId=3808081382,placeId=10449761463,name
='[HALLOWEEN] The Strongest Battlegrounds',genre='Action',players=28366,color=
'#3A536F'},{id='1451439645',universeId=1451439645,placeId=4520749081,name=
'[UPD 11 PART 1] King Legacy',genre='RPG',players=28347,color='#384E83'},{id=
'7529591378',universeId=7529591378,placeId=80681221431821,name=
'[THANKSGIVING] Practical Basketball',genre='Sports & Racing',players=27221,
color='#4E3B7F'},{id='6331902150',universeId=6331902150,placeId=18687417158,name
='Forsaken',genre='Survival',players=25190,color='#286176'},{id='10774784939',
universeId=10774784939,placeId=128749725449995,name=
'[] Shoot Arrows For Animals!',genre='Simulation',players=24707,color='#3A536F'}
,{id='10772066587',universeId=10772066587,placeId=91246277860636,name=
'NIGHT WITH OPAH',genre='Survival',players=24126,color='#384E83'},{id=
'4778845442',universeId=4778845442,placeId=13775256536,name=
'[UTS 3.0] Toilet Tower Defense',genre='Strategy',players=23907,color='#4E3B7F'}
,{id='10774071683',universeId=10774071683,placeId=90296841634441,name=
'[] Fish For Sea Animals',genre='Simulation',players=23520,color='#286176'},{id=
'10770526777',universeId=10770526777,placeId=95105291546154,name=
'100 Miles Down the River',genre='Survival',players=23427,color='#3A536F'},{id=
'6931042565',universeId=6931042565,placeId=73956553001240,name=
'[UPD] Volleyball Legends',genre='Sports & Racing',players=22589,color='#384E83'
},{id='2668101271',universeId=2668101271,placeId=6961824067,name=
'Fling Things and People',genre='Simulation',players=21775,color='#4E3B7F'},{id=
'7709344486',universeId=7709344486,placeId=109983668079237,name=
'[] Steal a Brainrot',genre='Simulation',players=21695,color='#286176'},{id=
'10770604649',universeId=10770604649,placeId=83784149502814,name=
'BloxNG [CRASH PHYSICS]',genre='Simulation',players=19851,color='#3A536F'},{id=
'10770730129',universeId=10770730129,placeId=106931373443671,name=
'Ragdoll Soccer',genre='Sports & Racing',players=19091,color='#384E83'},{id=
'4839802560',universeId=4839802560,placeId=13967668166,name=
'LifeTogether RP [ STEPS]',genre='Roleplay',players=18837,color='#4E3B7F'},{id=
'1202096104',universeId=1202096104,placeId=3351674303,name=
'Driving Empire [NEW LIMITED ]',genre='Simulation',players=18605,color='#286176'
},{id='8172250815',universeId=8172250815,placeId=128828638194450,name=
'[UPD 1] STAND OUT',genre='RPG',players=18381,color='#3A536F'},{id='10773416193'
,universeId=10773416193,placeId=78884249003161,name='Voxel Wars',genre='Shooter'
,players=18369,color='#384E83'},{id='10768905764',universeId=10768905764,placeId
=80392427444524,name='Build Your World!',genre='Simulation',players=18325,color=
'#4E3B7F'},{id='10155360168',universeId=10155360168,placeId=126987974021910,name
='Illegal Soccer',genre='Sports & Racing',players=17067,color='#286176'},{id=
'10701622575',universeId=10701622575,placeId=133151378618377,name=
'Steal an Anime Pack',genre='Simulation',players=17008,color='#3A536F'},{id=
'10774051115',universeId=10774051115,placeId=126221718321318,name=
'Clean The Ballpit!',genre='Simulation',players=16215,color='#384E83'},{id=
'8178086002',universeId=8178086002,placeId=117713779364528,name=
'[UPD] Lethal Ape Experience',genre='Survival',players=15932,color='#4E3B7F'},{
id='10774303559',universeId=10774303559,placeId=107192230357786,name=
'Fish for Secret Animals!',genre='Simulation',players=15746,color='#286176'},{id
='10762636904',universeId=10762636904,placeId=132929771812494,name=
'[UPD] Cameraman Tower Defense',genre='Strategy',players=15720,color='#3A536F'},
{id='3240075297',universeId=3240075297,placeId=8481844229,name='Berry Avenue RP'
,genre='Roleplay',players=15364,color='#384E83'},{id='703124385',universeId=
703124385,placeId=1962086868,name='Tower of Hell',genre='Obby & Platformer',
players=15204,color='#4E3B7F'},{id='7436755782',universeId=7436755782,placeId=
126884695634066,name='[] Grow a Garden',genre='Simulation',players=14383,color=
'#286176'},{id='9167377564',universeId=9167377564,placeId=70411440483149,name=
'100 Days at Sea',genre='Survival',players=14242,color='#3A536F'},{id=
'2619619496',universeId=2619619496,placeId=6872265039,name=
'[Cornucopia] BedWars',genre='Action',players=13972,color='#384E83'},{id=
'1831550657',universeId=1831550657,placeId=5233782396,name=
'Creatures of Sonaria Survive Kaiju Animals',genre='Roleplay',players=13955,
color='#4E3B7F'},{id='7671049560',universeId=7671049560,placeId=76558904092080,
name='The Forge [x]',genre='RPG',players=13856,color='#286176'},{id='5995470825'
,universeId=5995470825,placeId=17516596118,name='[THANKSGIVING] Hypershot',genre
='Shooter',players=13728,color='#3A536F'},{id='10769851460',universeId=
10769851460,placeId=83048653078891,name='[HEISTS] Criminal Simulator',genre=
'Simulation',players=13717,color='#384E83'},{id='10769671316',universeId=
10769671316,placeId=77900175935766,name='[ BOSS] Survive Your Ideas',genre=
'Survival',players=13491,color='#4E3B7F'},{id='10773149360',universeId=
10773149360,placeId=73547227876007,name='Half Punch',genre='Action',players=
13401,color='#286176'},{id='10772281976',universeId=10772281976,placeId=
76870565041704,name='[THROWING DISC!] Unstable SMP FFA',genre='Action',players=
13317,color='#3A536F'},{id='10764627709',universeId=10764627709,placeId=
107535308163741,name='[] Huss Valley',genre='Action',players=13165,color=
'#384E83'},{id='10771421858',universeId=10771421858,placeId=119958473240233,name
='DONT SPLASH',genre='Obby & Platformer',players=12513,color='#4E3B7F'},{id=
'7089588429',universeId=7089588429,placeId=131378148336503,name=
'(TOWING x LIMITED UPDATE ) Drag Drive Simulator',genre='Simulation',players=
12316,color='#286176'},{id='10775759810',universeId=10775759810,placeId=
131424283721618,name='Cast For Fish!',genre='Simulation',players=11919,color=
'#3A536F'},{id='10774759040',universeId=10774759040,placeId=106267220422944,name
='Warnetopia: Internet Cafe',genre='Simulation',players=11899,color='#384E83'},{
id='10740316645',universeId=10740316645,placeId=79389059854988,name=
'My Anime Mine',genre='Simulation',players=11575,color='#4E3B7F'},{id=
'10773487349',universeId=10773487349,placeId=123969755970816,name=
'[] Ant Evolution',genre='Survival',players=11571,color='#286176'},{id=
'10773971368',universeId=10773971368,placeId=129516203408961,name=
'[] Barber Empire',genre='Simulation',players=11419,color='#3A536F'},{id=
'10771053183',universeId=10771053183,placeId=93898234979111,name=
'[] Net a Fish!',genre='Simulation',players=11398,color='#384E83'},{id=
'4777817887',universeId=4777817887,placeId=13772394625,name='Blade Ball',genre=
'Action',players=11031,color='#4E3B7F'},{id='9469309118',universeId=9469309118,
placeId=113450637321433,name='Build a Bakery',genre='Simulation',players=10769,
color='#286176'},{id='574085635',universeId=574085635,placeId=1445389341,name=
'Escape Da Cave!',genre='Obby & Platformer',players=10702,color='#3A536F'},{id=
'9978329815',universeId=9978329815,placeId=74188431054457,name=
'Mukbang Game [Testing]!',genre='Roleplay',players=10544,color='#384E83'},{id=
'5595353122',universeId=5595353122,placeId=16205713724,name=
'[UPD + ] Project Slayers 2',genre='RPG',players=10307,color='#4E3B7F'},{id=
'10775016983',universeId=10775016983,placeId=137036044759831,name=
"Mechs vs Kaiju's Ragdoll | [MAJOR UPDATE]",genre='Action',players=10251,color=
'#286176'},{id='10774810800',universeId=10774810800,placeId=124780003623150,name
='Realistic Ragdoll MMA',genre='Action',players=10179,color='#3A536F'},{id=
'2936053166',universeId=2936053166,placeId=7554888362,name='[] Squid Game X',
genre='Party & Casual',players=10096,color='#384E83'},{id='10771533429',
universeId=10771533429,placeId=93349291960708,name='Stay the Night',genre=
'Survival',players=9992,color='#4E3B7F'},{id='10769941703',universeId=
10769941703,placeId=134117451433332,name='13 Days to Escape [ALPHA]',genre=
'Survival',players=9951,color='#286176'},{id='7018190066',universeId=7018190066,
placeId=116495829188952,name='Dead Rails',genre='Adventure',players=9887,color=
'#3A536F'},{id='10771881861',universeId=10771881861,placeId=108901361810209,name
='FERAL Animal Survival',genre='Roleplay',players=9650,color='#384E83'},{id=
'9584852943',universeId=9584852943,placeId=95082159892680,name=
'+1 Speed Keyboard Escape | Candy & Chocolate',genre='Simulation',players=9576,
color='#4E3B7F'},{id='4342047058',universeId=4342047058,placeId=12334109280,name
='[UPDATE] Guts & Blackpowder',genre='Shooter',players=9472,color='#286176'},{id
='10775160561',universeId=10775160561,placeId=76275796126573,name=
'My Little Pony Card Opening',genre='Simulation',players=9468,color='#3A536F'},{
id='1176784616',universeId=1176784616,placeId=3260590327,name=
'Tower Defense Simulator',genre='Strategy',players=9303,color='#384E83'},{id=
'10222476236',universeId=10222476236,placeId=97577741629233,name=
'Catalog Avatar Runway',genre='Roleplay',players=9269,color='#4E3B7F'},{id=
'10733617110',universeId=10733617110,placeId=93660722909304,name=
'[BE THE MONSTER] Fatal Baboons',genre='Survival',players=9212,color='#286176'},
{id='7554119808',universeId=7554119808,placeId=75387700043737,name='My Avatar!',
genre='Shopping',players=9208,color='#3A536F'},{id='10774497765',universeId=
10774497765,placeId=135753683017288,name='[] Throw a Friend for Monsters',genre=
'Simulation',players=9059,color='#384E83'},{id='10638886777',universeId=
10638886777,placeId=80959592833753,name='[] Stack A Butter Squishy [ASMR]',genre
='Simulation',players=8995,color='#4E3B7F'},{id='10004244222',universeId=
10004244222,placeId=89469502395769,name='[] Kick a Lucky Block',genre=
'Simulation',players=8873,color='#286176'},{id='6765805766',universeId=
6765805766,placeId=104715542330896,name='BlockSpin',genre='Action',players=8854,
color='#3A536F'},{id='9796898051',universeId=9796898051,placeId=101906032112547,
name='[] Drill to Earths Core',genre='Adventure',players=8824,color='#384E83'},{
id='3310460039',universeId=3310460039,placeId=8712817601,name=
"BARRY'S PRISON RUN! (OBBY)",genre='Obby & Platformer',players=8718,color=
'#4E3B7F'},{id='88070565',universeId=88070565,placeId=185655149,name=
'[] Welcome to Bloxburg',genre='Town and City',players=8727,color='#286176'},{id
='65241',universeId=65241,placeId=189707,name='Natural Disaster Survival',genre=
'Other',players=4655,color='#3A536F'}}local n=#m local o={id='10776342404',
universeId=10776342404,placeId=132307073778878,name='Eternal Mining Incremental'
,genre='Simulation',players=1531,color='#3E5970'}local p=
'https://www.roblox.com/games/'..o.placeId..'/Eternal-Mining-Incremental'local q
={{id='10776692342',universeId=10776692342,placeId=134649509355224,name=
'Snipe For Animals',genre='Simulation',players=0,color='#286176'},{id=
'10770730129',universeId=10770730129,placeId=106931373443671,name=
'Ragdoll Soccer',genre='Sports & Racing',players=0,color='#55405D'},{id=
'10773229738',universeId=10773229738,placeId=134954408729617,name=
'Basketball Duels',genre='Sports & Racing',players=0,color='#55405D'},{id=
'10765771014',universeId=10765771014,placeId=140004623583233,name=
'Magic Ascension',genre='RPG',players=4,color='#4E3B7F'},{id='10626746750',
universeId=10626746750,placeId=110434609045277,name='The Creator-God Sim',genre=
'Simulation',players=21,color='#286176'},{id='10495391267',universeId=
10495391267,placeId=110527353762049,name='Roblox Stock Exchange 2',genre=
'Simulation',players=238,color='#3A536F'},{id='10741302505',universeId=
10741302505,placeId=133363783004873,name='Collect And Flex!',genre='Simulation',
players=59,color='#4E3B7F'},{id='10268960646',universeId=10268960646,placeId=
93844268955707,name='Untitled Wheelie Game',genre='Simulation',players=555,color
='#384E83'}}local r={}local s={}for t,u in ipairs(m)do r[u.universeId]=true end
for t,u in ipairs(q)do s[u.universeId]='Supported'if not r[u.universeId]then
table.insert(m,u)r[u.universeId]=true end end for t,u in ipairs(m)do if u.
universeId==o.universeId then o.players=u.players m[t]=o break end end if not r[
o.universeId]then table.insert(m,o)end s[o.universeId]='Companion'local t={
Companion={detail='Mining companion available',ink='#AFF1CF',fill='#23443D'},
Unsupported={detail='Game unsupported',ink='#F5B7B8',fill='#432D3A'},Supported={
detail='Game supported',ink='#AFF1CF',fill='#23443D'},['Coming soon']={detail=
'Game support coming soon',ink='#FFDA9F',fill='#493B31'}}local function u(v)
return s[v.universeId]or'Unsupported'end local v local w local x={}local y local
z local A local B={}B[10776692342]=function(C)assert(game.GameId==10776692342,
'Join Snipe For Animals to use these controls.')local D=game:GetService(
'ReplicatedStorage')local E=game:GetService('CollectionService')local F=D:
WaitForChild('Shared',10)local G=D:WaitForChild('Remotes',10)local H=i.
PlayerScripts:WaitForChild('Client',10)assert(F and G and H,
'Waiting for Snipe For Animals modules')local function I(J,K)local L=J:
WaitForChild(K,10)assert(L and L:IsA('ModuleScript'),K..' module unavailable')
return require(L::any)end local J=I(F,'Eggs')local K=I(F,'Herd')local L=I(F,
'ScopeReach')local M=I(F,'GunShop')local N=I(F,'AfkStation')local O=I(F,'Farm')
local P=I(H,'Inventory')local Q=I(H,'Scope')local R=I(H,'Travel')local S=I(H,
'ShotCutscene')local T=I(H,'ScreenFade')local U=I(H,'Takeover')local V:any={
active=true,status='Ready',shots=0,catches=0,boosts=0,purchases=0,sold=0}local W
=I(F,'Quests')local X,Y=os.clock(),i:GetAttribute('ScopePoints')or 0 local Z,_,
aa=nil,nil,0 local ab={}local ac,ad,ae={},{},{}local af,ag local ah,ai='Train',
os.clock()local aj=false local ak,al,am,an,ao,ap=0,0,0,0,0,0 local aq,ar,as
local at,au,av=0,0,0 local aw,ax=0,false local ay,az=nil,0 local aA,aB=nil,nil
local aC,aD,aE,aF=nil,nil,nil,0 local aG,aH,aI={},{},{}local aJ,aK=false,false V
.mothShots,V.mothCatches,V.mothShards=0,0,0 V.mothStatus='Off'local aL,aM=false,
false local aN=Instance.new('ScreenGui')aN.Name='ZeroHAnimalSniperOverlay'aN:
SetAttribute('UiRole','Always')aN.ResetOnSpawn=false aN.DisplayOrder=60 aN.
Parent=j local aO=Instance.new('TextLabel')aO.Name='Automation status'aO.
Position=UDim2.new(0.5,-260,0,8)aO.Size=UDim2.fromOffset(520,44)aO.
BackgroundColor3=Color3.fromRGB(21,23,39)aO.BackgroundTransparency=0.15 aO.
TextColor3=Color3.fromRGB(241,243,255)aO.Font=Enum.Font.GothamMedium aO.TextSize
=14 aO.TextWrapped=true aO.Parent=aN local aP=Instance.new('UICorner')aP.
CornerRadius=UDim.new(0,12)aP.Parent=aO local aQ=Instance.new('UIStroke')aQ.
Transparency=0.25 aQ.Parent=aO function V.applyTheme(aR)aO.BackgroundColor3=aR.
deep aO.TextColor3=aR.ink aQ.Color=aR.border aO.BackgroundTransparency=0.08 end
local function aR(aS,aT)local aU=aS:Connect(aT)table.insert(ac,aU)end local 
function aS()local aT=i:GetAttribute(W.Attribute)local aU,aV=pcall(function()
return game:GetService('HttpService'):JSONDecode(aT or'')end)Z=aU and type(aV)==
'table'and aV or nil if _ and Z and Z.Day==_.day and(Z.Claimed or 0)>=_.index
then V.rewards=(V.rewards or 0)+1 _=nil end end local function aT()table.clear(
ab)for aU in string.gmatch(i:GetAttribute('UnlockedAnimals')or'','[^,]+')do ab[
aU]=true end end aS()aT()aR(i:GetAttributeChangedSignal(W.Attribute),aS)aR(i:
GetAttributeChangedSignal('UnlockedAnimals'),aT)function V.resetStats()X,Y=os.
clock(),i:GetAttribute('ScopePoints')or 0 V.shots,V.catches,V.boosts,V.purchases
,V.sold,V.rewards=0,0,0,0,0,0 V.mothShots,V.mothCatches,V.mothShards=0,0,0 end
local function aU()if not C.autoRewards or os.clock()<aa then return end aa=os.
clock()+2 if _ then if os.clock()-_.at<8 then return end _=nil aa=os.clock()+15
return end local aV=G:FindFirstChild('Bounty')if not aV or not aV:IsA(
'RemoteEvent')or not Z or type(Z.Slots)~='table'then return end if(i:
GetAttribute('ReachStage')or 0)<W.UnlockStage then return end local aW=0 for aX,
aY in ipairs(Z.Slots)do if type(aY.Got)=='number'and type(aY.Goal)=='number'and
aY.Got>=aY.Goal then aW+=1 end end local aX=(Z.Claimed or 0)+1 if aX>aW or not W
.Rewards[aX]then return end _={day=Z.Day,index=aX,at=os.clock()}aV:FireServer(
'Reward',aX)end aR(c.InputBegan,function(aV)if aV.UserInputType==Enum.
UserInputType.MouseButton1 or aV.KeyCode==Enum.KeyCode.ButtonR2 then av=os.
clock()+1.25 end end)local function aV()if aC and aD and(not C.autoIceMoths or
aE)then return true end if os.clock()<aF then return false end aF=os.clock()+5
if type(filtergc)~='function'then return false end local aW=H:FindFirstChild(
'Hunt')for aX,aY in ipairs({'fire','aim','targetUnder'})do for aZ,a_ in ipairs(
filtergc('function',{Name=aY},false))do local a0,a1=pcall(getfenv,a_)if a0 and
a1.script==aW then if aY=='fire'then aC=a_ elseif aY=='aim'then aD=a_ else aE=a_
end break end end end return aC~=nil and aD~=nil and(not C.autoIceMoths or aE~=
nil)end local function aW(aX)local aY={tostring(aX.MaxEquipped or 0)}local aZ={}
for a_,a0 in ipairs(aX.Pets or{})do table.insert(aZ,table.concat({tostring(a0.Id
),tostring(a0.Cash),tostring(a0.Boost),tostring(a0.NoSell),tostring(a0.Equipped)
},':'))end table.sort(aZ)table.insert(aY,table.concat(aZ,','))local a_={}for a0,
a1 in ipairs(aX.Equipped or{})do table.insert(a_,tostring(a1))end table.sort(a_)
table.insert(aY,table.concat(a_,','))return table.concat(aY,'|')end aR(G.
EggState.OnClientEvent,function(aX)if type(aX)~='table'then return end local aY=
aW(aX)if aA then aB=aY aA=nil elseif aB~=aY then aB=nil end end)aR(G.HerdSpawn.
OnClientEvent,function(aX)if type(aX)=='table'and aX.Id then ad[aX.Id]=aX end
end)aR(G.HerdKill.OnClientEvent,function(aX,aY)ad[aX]=nil ae[aX]=nil local aZ=aX
==ar if aZ then ar=nil end if aY==i.UserId then if aZ then V.catches+=1 end au=
os.clock()+0.5 ao=0 end end)local function aX()local aY=workspace:
FindFirstChild('AfkStations')return aY and aY:FindFirstChild(tostring(i.UserId))
end local function aY()local aZ=i.Character local a_=aZ and aZ:
FindFirstChildOfClass('Humanoid')if not a_ or a_.Health<=0 then return nil end
return aZ:FindFirstChild('HumanoidRootPart')end local function aZ(a_)if os.
clock()-ak<2 then return false end ak=os.clock()R.free()if not V.active then
return false end return R.stand(a_)end local function a_()local a0=aX()local a1=
a0 and a0:GetAttribute('Origin')return typeof(a1)=='CFrame'and a1 or nil end
local function a0()local a1=workspace:FindFirstChild('Stages')local a2=nil if
not a1 then return nil end for a3,a4 in ipairs(a1:GetChildren())do local a5=
tonumber(a4.Name:match('^Stage(%d+)$'))local a6=a4:GetAttribute('LaneZ')local a7
=C.zone=='Best reachable'or C.zone==a4:GetAttribute('StageName')if a5 and a7 and
L.isOpen(a4)and type(a6)=='number'and L.canShoot(i,a6)then if not a2 or a5>a2
then a2=a5 end end end return a2 end local function a1(a2)if ag or os.clock()<an
then return end an=os.clock()+3 ag=task.spawn(function()local a3,a4=pcall(
function()return G.HerdList:InvokeServer(a2)end)if V.active and a3 and type(a4)
=='table'then for a5,a6 in ipairs(a4)do if a6.Id then ad[a6.Id]=a6 end end end
ag=nil end)end local function a2(a3)local a4,a5,a6 local a7=workspace:
GetServerTimeNow()for a8,a9 in pairs(ad)do local ba=K.pose(a9,a7)if not ba then
ad[a8]=nil ae[a8]=nil elseif a9.Stage==a3 and(ae[a8]or 0)<=os.clock()and L.
canShoot(i,ba.Position.Z)then local bb=J.petCash(a9.Name)local bc=K.catchOdds(a9
.Name)local bd=not a4 if a4 then if C.priority=='Uncaught species'and ab[a9.Name
]~=ab[a4.Name]then bd=not ab[a9.Name]elseif C.priority=='Rarest'then bd=bc>a6 or
(bc==a6 and bb>a5)else bd=bb>a5 or(bb==a5 and bc>a6)end end if bb>=C.
minimumIncome and bd then a4,a5,a6=a9,bb,bc end end end return a4,a5,a6 end V.
bestTarget=a2 local function a3()local a4=M.owned(i)local a5 for a6 in pairs(a4)
do local a7=M.ById[a6]if a7 and(not a5 or a7.Price>a5.Price)then a5=a7 end end
return a5 end local function a4()local a5=P.state local a6 for a7,a8 in ipairs(
a5.Pets or{})do if a8.Animal and not a8.NoSell and not a8.Boost and not a8.
Equipped and not table.find(a5.Equipped or{},a8.Id)then local a9=a8.Cash or J.
petCash(a8.Animal)if not a6 or a9<(a6.Cash or J.petCash(a6.Animal))then a6=a8
end end end local a7=#(a5.Pets or{})==0 or aB==aW(a5)return a7,a6 end local 
function a5()if os.clock()<ao then return end ao=os.clock()+(C.autoSell and 1 or
4)if aA and os.clock()-aA>3 then aA=nil end if C.autoEquip or C.autoSell then if
not a4()and not aA then aA=os.clock()P.send('EquipBest')end end if C.
autoEquipGun then local a6=a3()if a6 and i:GetAttribute('GunId')~=a6.Id then G.
GunShopEquip:FireServer(a6.Id)end end end local function a6()if ay then local a7
=false for a8,a9 in ipairs(P.state.Pets or{})do if a9.Id==ay.id then a7=true
break end end if not a7 then V.sold+=1 ay=nil az=os.clock()+0.8 elseif os.clock(
)<ay.deadline then V.status='Waiting for sale confirmation'return true else ay=
nil az=os.clock()+10 V.status='Sale was not confirmed'return true end end if not
C.autoSell or os.clock()<az then return false end local a7,a8=a4()if not a7 then
return false end if not a8 then return false end if a8.NoSell or a8.Boost or a8.
Equipped or table.find(P.state.Equipped or{},a8.Id)then return false end ay={id=
a8.Id,deadline=os.clock()+3}aN:SetAttribute('LastSaleId',a8.Id)P.send('Sell',a8.
Id)V.status='Selling unequipped '..tostring(a8.Animal)return true end local 
function a7(a8)local a9=math.max((i:GetAttribute('Money')or 0)-C.reserve,0)if a8
=='Dummy'and C.autoBuyDummy then local ba=i:GetAttribute('AfkTargetLevel')or 0
local bb=N.Levels[ba+1]if bb and bb.Price<=a9 then return{kind=a8,price=bb.Price
,before=ba,cf=a_(),remote=G.AfkUpgrade}end elseif a8=='Slots'and C.autoBuySlots
then local ba=i:GetAttribute('FarmLevel')or 1 local bb=O.Prices[ba+1]local bc=O.
plotOf(i.UserId)local bd=bc and bc:GetAttribute('Area')if bb and bb<=a9 and
typeof(bd)=='CFrame'then return{kind=a8,price=bb,before=ba,cf=bd,remote=G.
FarmUpgrade}end elseif a8=='Gun'and C.autoBuyGun then local ba=M.owned(i)local
bb=a3()local bc for bd,be in pairs(M.ById)do if not ba[be.Id]and be.Price<=a9
and(not bb or be.Price>bb.Price)and(not bc or be.Price>bc.Price)then bc=be end
end local bd=E:GetTagged('GunShopPad')local be=bd[1]if bc and be and be:IsA(
'BasePart')then return{kind=a8,price=bc.Price,id=bc.Id,cf=be.CFrame,remote=G.
GunShopBuy}end end return nil end local function a8()local a9=os.clock()if aq
then local ba=aq.kind=='Gun'and M.owned(i)[aq.id]or aq.kind=='Dummy'and(i:
GetAttribute('AfkTargetLevel')or 0)>aq.before or aq.kind=='Slots'and(i:
GetAttribute('FarmLevel')or 1)>aq.before if ba then V.purchases+=1 aq=nil ao=0
elseif a9<aq.untilTime then V.status='Waiting for purchase confirmation'return
true else V.status='Purchase was not confirmed'aq=nil ap=a9+10 end end if a9<ap
or S.isPlaying()or T.isBlack()or(U.active()and not i:GetAttribute('AfkTraining')
and not Q.isActive())or a9<au or ar then return false end ap=a9+3 local ba=C.
upgradeOrder=='Gun first'and{'Gun','Dummy','Slots'}or C.upgradeOrder==
'Slots first'and{'Slots','Dummy','Gun'}or{'Dummy','Gun','Slots'}for bb,bc in
ipairs(ba)do local bd=a7(bc)if bd and bd.cf then if not aZ(bd.cf)then return
false end task.wait(0.25)if not V.active then return true end bd.untilTime=os.
clock()+3 aq=bd if bd.id then bd.remote:FireServer(bd.id)else bd.remote:
FireServer()end V.status='Buying '..bc..' with cash'return true end end return
false end local function a9()if Q.isActive()then Q.exit()end if not i:
GetAttribute('AfkTraining')then local ba=a_()if not ba then V.status=
'Waiting for your training station'return end if aZ(ba)then aM=true end V.status
='Entering training'return end V.status='Training on '..tostring((N.Levels[i:
GetAttribute('AfkTargetLevel')or 1]or{}).Name or'dummy')end local function ba()
if i:GetAttribute('AfkTraining')then G.AfkLeave:FireServer()V.status=
'Leaving training'task.wait(0.5)return end if not Q.isActive()then if os.clock()
<at then V.status='Waiting for normal scope entry'return end local bb=E:
GetTagged('ScopeZone')[1]if not bb or not bb:IsA('BasePart')then V.status=
'Waiting for shooting line'return end local bc=bb:GetAttribute('ScopeFacing')if
typeof(bc)~='Vector3'then bc=bb.CFrame.LookVector end bc=Vector3.new(bc.X,0,bc.Z
)if bc.Magnitude<0.001 then V.status='Waiting for shooting direction'return end
bc=bc.Unit local bd=bb.Position+Vector3.new(0,bb.Size.Y/2,0)if i:GetAttribute(
'OnScopeLine')then if not aZ(CFrame.lookAt(bd-bc*(bb.Size.Z/2+5),bd+bc))then
return end task.wait(0.4)if not V.active then return end R.stand(CFrame.lookAt(
bd,bd+bc))aL=true at=os.clock()+5 elseif aZ(CFrame.lookAt(bd,bd+bc))then aL=true
at=os.clock()+5 end V.status='Entering shooting line'return end return true end
local function bb(bc)if bc:IsA('BasePart')and bc.Name=='FrostFlyerHit'and type(
bc:GetAttribute('FlyerId'))=='number'then aG[bc]=true end end for bc,bd in
ipairs(E:GetTagged('ShotTarget'))do bb(bd)end aR(E:GetInstanceAddedSignal(
'ShotTarget'),bb)aR(E:GetInstanceRemovedSignal('ShotTarget'),function(bc)aG[bc],
aH[bc]=nil,nil end)aR(D:GetAttributeChangedSignal('FrostWeatherPlan'),function()
aK=false end)local bc=G:FindFirstChild('FrostFlyerCaught')if bc and bc:IsA(
'RemoteEvent')then aR(bc.OnClientEvent,function(bd)if not V.active or type(bd)~=
'table'or type(bd.id)~='number'then return end local be=aI[bd.id]local bf=be~=
nil and os.clock()-be<10 aI[bd.id]=nil if bf then V.mothCatches+=1 V.mothShards
+=math.max(0,tonumber(bd.amount)or 0)end if bd.capped==true then aK=true end end
)end local function bd()if not C.autoIceMoths then V.mothStatus='Off'return
false end if aK then V.mothStatus='Blizzard shard cap reached'return false end
local be=workspace.CurrentCamera local bf,bg,bh local bi=os.clock()for bj,bk in
pairs(aI)do if bi-bk>=10 then aI[bj]=nil end end for bj in pairs(aG)do if bj.
Parent and bj:IsDescendantOf(workspace)and bj.CanQuery and L.canShoot(i,bj.
Position.Z)then local bk=be and(bj.Position-be.CFrame.Position).Magnitude or 0
local bl=bi>=(aH[bj]or 0)if not bf or(bl and not bh)or(bl==bh and bk<bg)then bf,
bg,bh=bj,bk,bl end end end if not bf then V.mothStatus=
'Waiting for reachable ice moths'return false end V.mothStatus=
'Tracking ice moths'if not ba()then return true end if Q.inScene()then V.
mothStatus='Waiting for catch scene'return true end if bi<am or bi<(aH[bf]or 0)
then return true end if not aV()then V.mothStatus=
'Native firing callback unavailable'return true end be=workspace.CurrentCamera
if not be or(bf.Position-be.CFrame.Position).Magnitude<0.01 then return true end
local bj=be.CFrame local bk=CFrame.lookAt(bj.Position,bf.Position)be.CFrame=bk
local bl,bm=pcall(function()local bl,bm=aE(be)local bn,bo=aD(be)if bl~=bf or not
bm or not L.canShoot(i,bm.Z)then return false end if bn and bo and(bo-bj.
Position).Magnitude<(bm-bj.Position).Magnitude then return false end aI[bf:
GetAttribute('FlyerId')]=bi aC()return true end)if be.CFrame==bk then be.CFrame=
bj end if not bl or not bm then aH[bf]=bi+0.5 V.mothStatus=bl and
'Waiting for a clear moth shot'or'Moth shot interrupted; retrying'return true
end V.mothShots+=1 V.mothStatus='Shooting ice moths'V.status=V.mothStatus am=bi+
math.max(0.35,tonumber(bf:GetAttribute('ShotGap'))or(K.ShotCooldown+0.05))aH[bf]
=bi+0.8 return true end local function be()if not ba()then return end local bf=
a0()local bg=J.MaxPets or J.BagHolds if type(bg)=='number'and#P.state.Pets>=bg
then V.status='Animal inventory is full'return end if not bf then V.status=
'Selected zone is out of range'return end V.zone=bf a1(bf)if S.isPlaying()then V
.status='Catch animation'return end if os.clock()<av then V.status=
'Manual shooting'return end if ar and os.clock()<as then V.status=
'Waiting for catch result'return end ar=nil local bh,bi=a2(bf)if not bh then V.
status='Waiting for a suitable animal'return end V.target,V.targetIncome=bh.Name
,bi V.status='Target '..bh.Name..' / base $'..tostring(bi)..'/s'if os.clock()<am
then return end local bj=K.pose(bh,workspace:GetServerTimeNow())if not bj then
return end if not aV()then V.status='Auto snipe needs native callback access'
return end local bk=workspace:FindFirstChild('HerdView')local bl for bm,bn in
ipairs(bk and bk:GetChildren()or{})do if bn:IsA('Model')and bn:GetAttribute(
'HerdId')==bh.Id then bl=bn break end end if not bl then V.status=
'Waiting for target model'return end local bm=bl:FindFirstChild('Hitbox')local
bn=bm and bm:IsA('BasePart')and bm.Position or bl:GetPivot().Position local bo=
workspace.CurrentCamera if not bo or(bn-bo.CFrame.Position).Magnitude<0.01 then
return end local bp=bo.CFrame local bq=CFrame.lookAt(bp.Position,bn)bo.CFrame=bq
local br,bs=pcall(function()local br=aD(bo)if br and br:GetAttribute('HerdId')==
bh.Id then aC()return true end return false end)if bo.CFrame==bq then bo.CFrame=
bp end if not br then error(bs)end if not bs then ae[bh.Id]=os.clock()+1 V.
status='Waiting for a clear shot'return end au=os.clock()+1 V.shots+=1 am=os.
clock()+math.max(C.shotInterval,K.ShotCooldown+0.05)ae[bh.Id]=os.clock()+8 ar,as
=bh.Id,os.clock()+5 end local function bf()local bg=j:FindFirstChild(
'AfkStation')local bh=bg and bg:FindFirstChild('Tap')local bi=bh and bh:
FindFirstChild('Button')if not bg or not bg.Enabled or not bi or not bi:IsA(
'GuiButton')or not bi.Visible or not bi.Active then return end al=os.clock()+0.5
if type(filtergc)=='function'and type(debug.getupvalues)=='function'then for bj,
bk in ipairs(filtergc('function',{Name='tapped'},false))do if getfenv(bk).script
==H:FindFirstChild('AfkStation')then local bl=false for bm,bn in pairs(debug.
getupvalues(bk))do if type(bn)=='function'and debug.info(bn,'n')=='finish'then
for bo,bp in pairs(debug.getupvalues(bn))do if bp==bi then bl=true end end end
end if bl then bk()V.boosts+=1 al=os.clock()+N.Boost.Cooldown+0.1 return end end
end end if type(getconnections)~='function'then V.status=
'Auto boost requires button callback access'return end for bj,bk in ipairs(
getconnections(bi.Activated))do local bl=bk.Function if type(bl)=='function'then
local bm,bn=pcall(getfenv,bl)if bm and bn.script==H:FindFirstChild('AfkStation')
then bl()V.boosts+=1 al=os.clock()+N.Boost.Cooldown+0.1 return end end end end
local bg,bh=nil,0 local bi,bj=nil,0 local function bk()if not C.fastCatches or(
not C.autoSnipe and not C.autoTrain)or os.clock()<aw then return end aw=os.
clock()+0.8 if type(filtergc)=='function'and type(debug.getprotos)=='function'
and type(debug.getconstants)=='function'and type(debug.getupvalues)=='function'
then local bl,bm=pcall(function()if os.clock()>=bh then bh=os.clock()+3 local bl
={}for bm,bn in ipairs({'clickToContinue','offerSkip'})do for bo,bp in ipairs(
filtergc('function',{Name=bn},false))do if getfenv(bp).script==H:FindFirstChild(
'ShotCutscene')then for bq,br in ipairs(debug.getprotos(bp))do local bs=debug.
getconstants(br)if table.find(bs,'KeyCode')and table.find(bs,'MouseButton1')then
table.insert(bl,{line=debug.info(br,'l'),skip=bn=='offerSkip'})end end end end
end bg=#bl>0 and bl or nil end local bl=false for bm,bn in ipairs(bg or{})do for
bo,bp in ipairs(filtergc('function',{StartLine=bn.line},false))do if getfenv(bp)
.script==H:FindFirstChild('ShotCutscene')then local bq=debug.getupvalues(bp)
local br,bs,bt=false,nil,nil for bu,bv in pairs(bq)do if bn.skip then if type(bv
)=='table'and typeof(bv.prompt)=='Instance'and bv.prompt.Parent and not bv.cover
then br,bs=true,bv end elseif bv==false then br,bt=true,bu end end if br then
local bu=pcall(bp,{KeyCode=Enum.KeyCode.Space,UserInputType=Enum.UserInputType.
Keyboard},false)local bv=bu and(bn.skip and bs and bs.cover~=nil or not bn.skip
and bt~=nil and debug.getupvalues(bp)[bt]==true)if bv then V.skipState=bn.skip
and'Skip requested'or'Continue requested'end bl=bv or bl end end end end return
bl end)if bl and bm then V.continues=(V.continues or 0)+1 bj=os.clock()if not bi
or os.clock()-bi<6 then return end end end if type(keypress)~='function'or type(
keyrelease)~='function'then return end if type(isrbxactive)=='function'and not
isrbxactive()then return end if c:GetFocusedTextBox()then return end if not S.
isPlaying()then return end keypress(32)V.skipState=
'Retrying native continue input'V.skipFallbacks=(V.skipFallbacks or 0)+1 ax=true
task.wait(0.04)keyrelease(32)ax=false end local bl=game:GetService('Lighting')
local bm,bn=false,false local bo,bp,bq={},{},1 local function br()for bs,bt in
pairs(bo)do for bu,bv in pairs(bt)do pcall(function()if bs[bu]==bv.applied then
bs[bu]=bv.original end end)end end table.clear(bo)bp,bq={},1 end local function 
bs(bt,bu,bv)local bw,bx=pcall(function()return bt[bu]end)if not bw or bx==bv
then return end if pcall(function()bt[bu]=bv end)then bo[bt]=bo[bt]or{}bo[bt][bu
]={original=bx,applied=bv}end end local function bt(bu)if bu:IsA(
'ParticleEmitter')or bu:IsA('Trail')or bu:IsA('Beam')or bu:IsA('PostEffect')then
bs(bu,'Enabled',false)elseif bu:IsA('BasePart')then bs(bu,'CastShadow',false)end
end local function bu(bv)if bm then bt(bv)end end aR(workspace.DescendantAdded,
bu)aR(bl.DescendantAdded,bu)aR(workspace.DescendantRemoving,function(bv)bo[bv]=
nil end)aR(bl.DescendantRemoving,function(bv)bo[bv]=nil end)local function bv()
if C.fpsBoost~=bm then bm=C.fpsBoost if bm then bs(bl,'GlobalShadows',false)bp=
workspace:GetDescendants()for bw,bx in ipairs(bl:GetDescendants())do table.
insert(bp,bx)end bq=1 else br()end end if bm then for bw=1,500 do local bx=bp[bq
]if not bx then break end bp[bq]=false bq+=1 if bx.Parent then bt(bx)end end if
bq>#bp then bp,bq={},1 end end if C.disable3D~=bn then local bw=pcall(function()
f:Set3dRenderingEnabled(not C.disable3D)end)if bw then bn=C.disable3D else C.
disable3D=false end end aN:SetAttribute('FPSBoost',bm)aN:SetAttribute(
'RenderingDisabled',bn)end local function bw()bv()if not i:GetAttribute(
'DataLoaded')or not aY()then V.status='Waiting for character and data'return end
if i:GetAttribute('AfkTraining')and C.autoBoost and os.clock()>=al then bf()end
if S.isPlaying()then if not bi then bi=os.clock()bj=os.clock()V.skipState=
'Waiting for skip or continue prompt'end bk()else bi=nil end if os.clock()<av
and Q.isActive()then V.status='Manual shooting'return end if S.isPlaying()or T.
isBlack()or(U.active()and not i:GetAttribute('AfkTraining')and not Q.isActive())
or os.clock()<au then V.status=S.isPlaying()and(V.skipState or'Catch animation')
or'Waiting for the game to return control'return end local bx=bd()if bx then aJ=
true return end if aJ then aJ=false if not C.autoSnipe and Q.isActive()and aL
then Q.exit()aL=false end end a5()aU()if a6()then return end if a8()then return
end if C.autoTrain and C.autoSnipe then local by=ah=='Train'and C.trainSeconds
or C.snipeSeconds local bz=ah=='Train'and i:GetAttribute('AfkTraining')or ah==
'Snipe'and Q.isActive()if not aj and bz then aj=true ai=os.clock()end if aj and
os.clock()-ai>=by then ah=ah=='Train'and'Snipe'or'Train'aj=false end elseif C.
autoSnipe then ah='Snipe'aj=false elseif C.autoTrain then ah='Train'aj=false
else V.status='Ready'aL=false if aM and i:GetAttribute('AfkTraining')then G.
AfkLeave:FireServer()aM=false end return end if ah=='Train'then a9()else be()end
end function V.cleanup()if not V.active then return end V.active=false if bn
then pcall(function()f:Set3dRenderingEnabled(true)end)end br()if ax and type(
keyrelease)=='function'then pcall(keyrelease,32)ax=false end for bx,by in
ipairs(ac)do by:Disconnect()end if af and coroutine.status(af)~='dead'then task.
cancel(af)end if ag and coroutine.status(ag)~='dead'then task.cancel(ag)end aL=
false if aM and i:GetAttribute('AfkTraining')then pcall(function()G.AfkLeave:
FireServer()end)end aN:Destroy()end local bx=Instance.new('BindableFunction')bx.
Name='Cleanup connected tools'bx.OnInvoke=V.cleanup bx.Parent=aN local by=h if
by and type(by.onCleanup)=='function'then by.onCleanup(V.cleanup)end af=task.
spawn(function()while V.active do local bz,bA=pcall(bw)if not bz then V.status=
'Retrying / '..tostring(bA)warn('ZeroH Animal Sniper: '..tostring(bA))task.wait(
3)end if V.active then aN:SetAttribute('AutoTrain',C.autoTrain)aN:SetAttribute(
'Phase',ah)aN:SetAttribute('AutoSnipe',C.autoSnipe)aN:SetAttribute(
'AutoIceMoths',C.autoIceMoths)aN:SetAttribute('MothStatus',V.mothStatus)aN:
SetAttribute('MothShots',V.mothShots)aN:SetAttribute('MothCatches',V.mothCatches
)aN:SetAttribute('MothShards',V.mothShards)aN:SetAttribute('FastCatches',C.
fastCatches)aN:SetAttribute('Continues',V.continues or 0)aN:SetAttribute(
'SkipFallbacks',V.skipFallbacks or 0)aN:SetAttribute('CatchSeconds',bi and os.
clock()-bi or 0)aN:SetAttribute('SkipIdleSeconds',bi and os.clock()-bj or 0)aN:
SetAttribute('SkipState',V.skipState or'')aN:SetAttribute('Status',V.status)aN:
SetAttribute('Shots',V.shots)aN:SetAttribute('Catches',V.catches)aN:
SetAttribute('Boosts',V.boosts)aN:SetAttribute('Purchases',V.purchases)aN:
SetAttribute('Sold',V.sold)local bB=math.max((os.clock()-X)/60,1/60)local bC=
math.max((i:GetAttribute('ScopePoints')or Y)-Y,0)aN:SetAttribute('Rewards',V.
rewards or 0)aN:SetAttribute('SessionPoints',bC)aN:SetAttribute(
'CatchesPerMinute',V.catches/bB)aN:SetAttribute('Target',V.target or'')aN:
SetAttribute('TargetPriority',C.priority)aO.Text=C.sessionStats and string.
format([[%s
%d catches / %d sold / +%d points / %.1f catches per minute]],V.
status,V.catches,V.sold,bC,V.catches/bB)or V.status aO.Visible=C.showHUD end
task.wait(aJ and 0.05 or 0.2)end end)return V end B[10770730129]=function(aa)
local ab=(function()return function(ab)if not ab.playing or not ab.grounded or
ab.busy then return nil,'Waiting for control'end if not ab.opponentHasBall or ab
.unsafeOwnGoal then return nil,'No safe opponent challenge'end if ab.ballHeight>
ab.maxHeight then return nil,'Ball above tackling reach'end if ab.pokeEnabled
and ab.pokeReady and ab.pokeDistance<=ab.pokeRange and ab.facingDot>=(ab.
minimumPokeDot or 0.42)and type(ab.nativePokeDistance)=='number'and ab.
nativePokeDistance<=ab.nativePokeRange and ab.nativePokeDot>=ab.minimumPokeDot
and ab.escapePokeDistance<=ab.pokeRange then return'poke',
'Native target and contact window are reachable'end if not ab.slideEnabled or
not ab.slideReady then return nil,'Waiting for an opening'end if ab.speed<9 or
ab.distance<3 or ab.distance>12 then return nil,
'Slide range or speed unsuitable'end if ab.slideDot<0.93 or ab.lateralError>2.4
then return nil,'Slide would miss the ball'end if ab.fromBehind or ab.
teammateInLane then return nil,'Unsafe tackle line'end if ab.interceptDistance>3
then return nil,'Ball is leaving the slide path'end return'slide',
'Aligned interception with a clear lane'end end)()local ac=(function()local ac={
}function ac.pokeContact(ad)local ae=ad.x+(ad.ballX-ad.playerX)*ad.time local af
=ad.z+(ad.ballZ-ad.playerZ)*ad.time local ag=math.sqrt(ae*ae+af*af)return ag,ag>
0.01 and(ae*ad.forwardX+af*ad.forwardZ)/ag or 1 end function ac.escapeClearance(
ad,ae,af,ag)if af>ag then return ad end return math.min(ad,ae)end function ac.
canRejoin(ad)if not ad.known then return false,
'Team availability is not ready; staying in the match'end if ad.capacity~=nil
and ad.count>=ad.capacity then return false,ad.capacity==0 and
'Teams are locked; staying in the match'or
'Your team is full; staying in the match'end if ad.keeper and(not ad.keeperJoin
or(ad.keeperTaken and not ad.alreadyKeeper))then return false,
"Your team's goalkeeper slot is unavailable"end local ae=ad.count-(ad.inMatch
and 1 or 0)if not ad.keeper and ad.even and ae-ad.otherCount>=ad.gap then return
false,'Team balance would block your return; staying in the match'end return
true end function ac.dribbleThreat(ad)local ae=ad.poking and 0.55 or ad.sliding
and 0.8 or 0.9 local af=ad.sliding and 3.8 or 6.5 local ag=ad.poking and 16 or
math.clamp(ad.closing*(ae+0.1),16,36)local ah=ad.sliding or ad.poking or ad.
closing>4 return ah and ad.distance<ag and(ad.closing>1 or ad.poking)and ad.time
<=ae and ad.miss<af,ae,af end function ac.dribble(ad)if not ad.ownsBall or not
ad.ready or ad.busy or ad.cooling then return nil,'Waiting for control'end if
not ad.threat or ad.time>math.min(ad.horizon or 0.7,0.9)or ad.miss>(ad.maxMiss
or 3.8)then return nil,'No approaching tackle'end if ad.left<3 and ad.right<3
then return nil,'No clear escape lane'end local ae=ad.left>ad.right and'Left'or
'Right'return{kind='Flick',dir=ae},ad.sliding and'Evading an incoming slide'or
'Moving away from pressure'end function ac.keeper(ad)if not ad.ready or ad.
manual or ad.busy or ad.ownsBall then return nil,'Waiting for control'end if not
ad.threat or ad.time<=0 or ad.time>1.6 then return nil,
'Covering the shooting angle'end if ad.time>ad.lead then return nil,
'Tracking the incoming shot'end if math.abs(ad.lateral)<1.5 and ad.height>6.5
then return'Jump','High central shot'end if ad.height<2.8 then return math.abs(
ad.lateral)<2.2 and'Smother'or'Low','Low shot interception'end return ad.height>
6.5 and'High'or'Mid','Timed dive toward the predicted ball'end function ac.
smother(ad)return ad.ready and ad.opponent and ad.distance<=6.5 and ad.height<3
and not ad.cooling end function ac.trick(ad)return ad.enabled and ad.ready and
ad.inRange and ad.freeBall and not ad.busy and not ad.repeated and ad.nearBall
and ad.predictedGoal and ad.contactTime>=0.08 and ad.contactTime<=0.8 end return
ac end)()local ad=(function()local ad={}function ad.tight(ae,af)local ag=(ae.x-
af.X)*ae.out local ah=math.abs(af.Z-ae.z)return ag>=0 and ag<=100 and ah>=ae.
halfWidth*0.9 and(ag<=28 or ah>=ag*0.9)end function ad.segmentDistance(ae,af,ag,
ah)local ai,aj,ak=af.X-ae.X,af.Y-ae.Y,af.Z-ae.Z local al,am,an=ah.X-ag.X,ah.Y-ag
.Y,ah.Z-ag.Z local ao,ap,aq=ae.X-ag.X,ae.Y-ag.Y,ae.Z-ag.Z local ar=ai*ai+aj*aj+
ak*ak local as=ai*al+aj*am+ak*an local at=al*al+am*am+an*an local au=ai*ao+aj*ap
+ak*aq local av=al*ao+am*ap+an*aq local aw,ax=0,0 if ar<1e-9 and at<1e-9 then
return math.sqrt(ao*ao+ap*ap+aq*aq)end if ar<1e-9 then ax=math.clamp(av/at,0,1)
elseif at<1e-9 then aw=math.clamp(-au/ar,0,1)else local ay=ar*at-as*as aw=ay>
1e-9 and math.clamp((as*av-at*au)/ay,0,1)or 0 ax=(as*aw+av)/at if ax<0 then ax=0
aw=math.clamp(-au/ar,0,1)elseif ax>1 then ax=1 aw=math.clamp((as-au)/ar,0,1)end
end local ay,az,aA=ao+ai*aw-al*ax,ap+aj*aw-am*ax,aq+ak*aw-an*ax return math.
sqrt(ay*ay+az*az+aA*aA)end function ad.frameMargin(ae,af,ag,ah)local ai=(ag.top-
ag.ground)/40.8 local aj=ag.ground local ak=ag.top+ai local al,am=ag.z-ag.
halfWidth-ai,ag.z+ag.halfWidth+ai local an={X=ag.x,Y=aj,Z=al}local ao={X=ag.x,Y=
ak,Z=al}local ap={X=ag.x,Y=aj,Z=am}local aq={X=ag.x,Y=ak,Z=am}return math.min(ad
.segmentDistance(ae,af,an,ao),ad.segmentDistance(ae,af,ap,aq),ad.
segmentDistance(ae,af,ao,aq))-ah-ai end return ad end)()local ae=(function()
local ae={}local af={}af.__index=af local function ag(ah,ai,aj)return math.
clamp(ah,ai,aj)end function ae.direction(ah,ai,aj)if ah==ai then return nil end
if aj then ah,ai=ai,ah end return ah and'Left'or'Right'end function ae.
matchesDirection(ah,ai)if not ah then return true end if type(ai)~='number'or ai
~=ai then return false end return ah=='Left'and ai>=0 or ah=='Right'and ai<=0
end function ae.directedCurves(ah,ai,aj,ak)if not ai then return ah end aj=math.
clamp(aj,0,70)if aj==0 then return{0}end local al=ai=='Left'and 1 or-1 if ak
then return{al*aj}end return{al*aj,al*aj*0.65,al*aj*0.35}end function ae.new(ah)
return setmetatable({draw=ah,serial=0},af)end function af:clear()self.profile=
nil self.serial+=1 end function af:context(ah,ai,aj)if not self.profile then
self.serial+=1 self.profile={id=self.serial,curve=self.draw(),sign=self.draw()<
0.5 and-1 or 1,side=(self.draw()-0.5)*0.18,height=self.draw(),noise=self.draw(),
locked=false}end local ak=self.profile ah=ag(math.floor(ag(ah,-1,1)*8+0.5)/8,-1,
1)ai=ag(math.floor(ag(ai,0.3,0.86)*10+0.5)/10,0.3,0.86)local al=ak.curve<0.06
and 0 or ak.sign*(ak.curve<0.2 and 0.65 or 1)aj=aj or 100 local am=ak.height<0.3
and(0.3+ak.height/0.3*0.14)or ak.height<0.8 and(0.44+(ak.height-0.3)/0.5*0.23)or
(0.67+(ak.height-0.8)/0.2*0.17)local an=aj>=75 and 0.4 or 0.3 local ao=ag(am*
0.75+ai*0.25,an,0.84)local ap=aj<=65 and'C'or aj<75 and'M'or'L'return{key=string
.format('%d:%.3f:%.3f:%s',ak.id,ah,ai,ap),profile=ak.id,distance=aj,mouseSide=ah
,mouseHeight=ai,side=ag(ah+ak.side,-1,1),height=ao,curve=al,noise=ak.noise,
previous=self.previous}end function af:begin()if self.profile and self.profile.
locked then self:clear()end if self.profile then self.profile.locked=true end
end function af:lock()if self.profile then self.profile.locked=true end end
function af:finish(ah,ai)if not self.profile or not(self.profile.locked or ai)
then return false end if ah then self.previous={side=ah.side,height=ah.height,
curve=ah.curve}end self:clear()return true end function ae.points(ah,ai,aj)local
ak={}local function al(am,an)am=ag(am,-1,1)an=ag(an,ai and 0.4 or 0.3,0.86)for
ao,ap in ipairs(ak)do if math.abs(ap.side-am)<0.015 and math.abs(ap.height-an)<
0.015 then return end end ak[#ak+1]={side=am,height=an}end al(ah.side,ah.height)
al(ah.mouseSide,ah.mouseHeight)al(-1,0.86)al(1,0.86)al(ah.mouseSide,0.56)if not
aj then al(ah.side-0.2,ah.height)al(ah.side+0.2,ah.height)al(ah.side,ah.height-
0.16)al(ah.side,ah.height+0.16)for am,an in ipairs(ai and{0.4,0.58,0.76}or{0.32,
0.5,0.7})do for ao,ap in ipairs({ah.mouseSide,-1,1,0})do al(ap,an)end end end
return ak end function ae.choose(ah,ai,aj,ak)local al,am={},nil for an,ao in
ipairs(ah)do if ao.airborne and(ao.rollingTime or 0)<=0.001 then al[#al+1]=ao if
not am or ao.score>am.score then am=ao end end end if not am then return nil end
local an=false for ao,ap in ipairs(al)do if(ap.keeperMargin or 20)<12 then an=
true break end end local ao=an and 0.65 or 1.2 local ap,aq=-math.huge,math.huge
for ar,as in ipairs(al)do if as.score>=am.score-ao then ap=math.max(ap,as.
keeperMargin or 20)aq=math.min(aq,as.time)end end local ar,as={},math.huge local 
function at(au)return 2*(au.side-ai.mouseSide)^2+0.18*(au.height-ai.mouseHeight)
^2 end for au,av in ipairs(al)do local aw=av.keeperMargin or 20 local ax=ap>=0
and aw>=math.min(6,ap)or ap<0 and aw>=ap-0.35 if ax and av.score>=am.score-ao
and av.clearance>=math.min(4,am.clearance-1)and av.time<=aq+(aj and 0.22 or 0.16
)then ar[#ar+1]=av as=math.min(as,at(av))end end if#ar==0 then return am end
local au,av for aw,ax in ipairs(ar)do local ay=at(ax)if ay<=as+0.12 then local
az=ax.curve/math.max(1,ak)local aA=(math.sin(ai.noise*12.9898+ax.side*78.233+ax.
height*37.719+ax.curve*0.11)*43758.5453)%1 local aB=ai.previous local aC=aB and
math.abs(aB.side-ax.side)<0.08 and math.abs(aB.height-ax.height)<0.08 and math.
abs(aB.curve-ax.curve)<5 and 0.24 or 0 local aD=math.min(math.abs(ax.visibleBend
or 0)/3,1)local aE=math.abs(math.abs(az)-math.abs(ai.curve))local aF=az*ai.curve
>0 and 0.06 or 0 local aG=ax.score*0.18-ay*2-aE*1.15+aD*0.7+aF-math.abs(ax.
height-ai.height)*1.5+aA*0.16-aC if not au or aG>av then au,av=ax,aG end end end
return au or am end function ae.inZone(ah,ai,aj)return ah==true and type(ai)==
'number'and ai>3 and ai<=(aj or 220)end return ae end)()local af=(function()
local af={}af.__index=af local ag={'family','charge','foot','from','groundY',
'curve','straight','exact','maxLaunch','pace','errorScale'}local ah={'kind',
'point','dir','loft','launch','rise','distance'}local ai={'gravity','airDrag',
'curve','bounce','friction','roll','rollDrag'}local function aj(ak)local al={}
for am,an in ipairs(ag)do al[#al+1]=ak[an]==nil and false or ak[an]end for am,an
in ipairs(ah)do local ao=ak.aim and ak.aim[an]al[#al+1]=ao==nil and false or ao
end for am,an in ipairs(ai)do local ao=ak.P and ak.P[an]al[#al+1]=ao==nil and
false or ao end return al end local function ak(al,am)for an=1,#al do if al[an]
~=am[an]then return false end end return true end function af.new(al,am)return
setmetatable({clock=al,capacity=am or 128,entries={},hits=0,misses=0},af)end
function af:solve(al,am)if al.errorScale~=0 and not al.exact then return am(al)
end local an=aj(al)local ao=self.clock()for ap=#self.entries,1,-1 do local aq=
self.entries[ap]if ao-aq.at<=0.75 and ak(an,aq.key)then self.hits+=1 if al.rng
then for ar=1,4 do al.rng:NextNumber()end end return table.clone(aq.value)end
end self.misses+=1 local ap=am(al)if ap then self.entries[#self.entries+1]={key=
an,value=table.clone(ap),at=ao}if#self.entries>self.capacity then table.remove(
self.entries,1)end end return ap end function af:clear()table.clear(self.entries
)end return af end)()local ag=(function()local ag={}ag.__index=ag function ag.
new(ah,ai,aj)return setmetatable({clock=ah,pause=ai,limit=aj or 0.001,scopes=
setmetatable({},{__mode='k'}),generation=0,yields=0},ag)end function ag:enter()
local ah=coroutine.running()local ai=self.scopes[ah]self.scopes[ah]={at=self.
clock(),generation=self.generation}return ai end function ag:leave(ah)self.
scopes[coroutine.running()]=ah end function ag:checkpoint()local ah=self.scopes[
coroutine.running()]if ah and ah.generation~=self.generation then error(
'Shot search reset',0)end if ah and self.clock()-ah.at>=self.limit then self.
yields+=1 self.pause()if ah.generation~=self.generation then error(
'Shot search reset',0)end ah.at=self.clock()end end function ag:invalidate()self
.generation+=1 end return ag end)()local ah=(function()local ah={SEGMENTS=24}
function ah.sample(ai,aj,ak,al)if not ai or not ai.pos or not ai.n or ai.n<2 or
not aj or aj<=0 then return end local am=math.clamp(math.ceil(aj/ak)+1,2,ai.n)
local an=math.min(ah.SEGMENTS,am-1)local ao=table.create(an+1)for ap=0,an-1 do
local aq=math.clamp(math.floor(ap/an*aj/ak)+1,1,am)ao[ap+1]=ai.pos[aq]end ao[an+
1]=al or ai.pos[am]return ao end function ah.new(ai,aj)local ak=Instance.new(
'Folder')ak.Name='ZeroH shot trajectory'ak.Parent=ai local al={}local function 
am(an)local ao=Instance.new('Part')ao.Name=an ao.Anchored=true ao.CanCollide=
false ao.CanTouch=false ao.CanQuery=false ao.CastShadow=false ao.Material=Enum.
Material.Neon ao.Color=aj ao.Transparency=1 ao.Parent=ak return ao end for an=1,
ah.SEGMENTS do al[an]=am('Arc')end local an=am('Finish')an.Shape=Enum.PartType.
Ball an.Size=Vector3.new(0.6,0.6,0.6)local ao={folder=ak,draws=0,visible=false,
created=ah.SEGMENTS+2}local ap,aq,ar=nil,0,false local as local at,au,av local 
function aw(ax)for ay,az in ipairs(al)do local aA,aB=ax[ay],ax[ay+1]local aC=aA
and aB and(aB-aA).Magnitude or 0 if aC>0.005 then az.Size=Vector3.new(0.12,0.12,
aC)az.CFrame=CFrame.lookAt((aA+aB)*0.5,aB)az.Transparency=0.22 else az.
Transparency=1 end end an.Position=ax[#ax]an.Transparency=0.1 ao.draws+=1 end
function ao.hide()if ar or not ao.visible then return end for ax,ay in ipairs(al
)do ay.Transparency=1 end an.Transparency=1 ao.visible=false ao.moving=false ao.
plan=nil ap=nil at=nil au=nil end function ao.step(ax,ay,az,aA,aB)if ar then
return end if not az or not ay or#ay<2 then ao.hide()return end local aC=aB and
ao.plan and(aB.target~=ao.plan.target or aB.curve~=ao.plan.curve or aB.family~=
ao.plan.family)local aD=aA~=as or aC if not aD and(ax<aq or ao.visible and ay==
ap)then return end as=aA ao.plan=aB aq=ax+0.03 ap=ay at=ay av=0 if not ao.
visible or aD then au=table.clone(ay)ao.visible=true ao.moving=false aw(au)else
if#au~=#ay then local aE=au au=table.create(#ay)for aF=1,#ay do au[aF]=aE[math.
floor((aF-1)/(#ay-1)*(#aE-1))+1]end end ao.moving=true end end function ao.
render(ax)if ar or not ao.visible or not ao.moving then return end ax=math.
clamp(ax or 1/60,0,0.1)av+=ax local ay=1-math.exp(-ax*45)local az=0 for aA,aB in
ipairs(at)do au[aA]=au[aA]:Lerp(aB,ay)az=math.max(az,(aB-au[aA]).Magnitude)end
if az<0.01 or av>0.18 then for aA,aB in ipairs(at)do au[aA]=aB end ao.moving=
false end aw(au)end function ao.cleanup()if ar then return end ao.hide()ar=true
ak:Destroy()table.clear(al)ap=nil at=nil au=nil end return ao end function ah.
native(ai)local aj={nativeRenderer=true,visible=false,draws=0,created=0}local ak
,al,am=false,nil,0 local an,ao function aj.hide()if ak or not aj.visible then
return end ai.hide()aj.visible=false aj.plan=nil al=nil an=nil ao=nil end
function aj.step(ap,aq,ar,as,at)if ak then return end if not ar or not aq or#aq<
2 or not at or not at.previewVel or not at.previewSpin then aj.hide()return end
if aq~=al then an=table.create(#aq)for au,av in ipairs(aq)do an[au]=av-aq[1]end
ao={from=aq[1],vel=at.previewVel,spin=at.previewSpin,follow=true,turn=false}al=
aq am=0 end if ap<am then return end ai.show(ao,an)am=ap+0.05 aj.visible=true aj
.plan=at aj.draws+=1 end local ap=aj.step local aq aj.step=function(ar,as,at,au,
av)if at and aj.visible and au~=aq then aj.hide()end aq=au return ap(ar,as,at,au
,av)end function aj.render()end function aj.cleanup()if ak then return end aj.
hide()ak=true end return aj end return ah end)()local ai=(function()return
function(ai,aj,ak)local al={roots={},watchers={},connections={},active=true}
local function am(an)return an.Name:lower():find('goalie')or an:GetAttribute(
'Goalkeeper')==true or an:GetAttribute('AIKeeperAct')~=nil or an:GetAttribute(
'Role')=='Goalkeeper'end local function an(ao)local ap=al.watchers[ao]if not ap
then return end if ap.root then al.roots[ap.root]=nil end if ap.rootConnection
then ap.rootConnection:Disconnect()end for aq,ar in ipairs(ap.connections)do ar:
Disconnect()end al.watchers[ao]=nil end local function ao(ap)if not al.active or
not ap:IsA('Model')then return end if not ap:IsDescendantOf(ai)then an(ap)return
end local aq=ap:FindFirstChild('Root')or ap:FindFirstChild('HumanoidRootPart')or
ap.PrimaryPart local ar=al.watchers[ap]if not aq and not ar and not am(ap)then
return end if not ar then ar={connections={}}al.watchers[ap]=ar local function 
as()if not ap:IsDescendantOf(ai)then an(ap)return end local at=ar.root~=nil and
not not am(ap)if ar.included~=at then if ar.root then al.roots[ar.root]=at and
true or nil end ar.included=at end end for at,au in ipairs({'Role','Goalkeeper',
'AIKeeperAct'})do ar.connections[#ar.connections+1]=ap:
GetAttributeChangedSignal(au):Connect(as)end ar.connections[#ar.connections+1]=
ap:GetPropertyChangedSignal('Name'):Connect(as)ar.connections[#ar.connections+1]
=ap.AncestryChanged:Connect(as)ar.connections[#ar.connections+1]=ap:
GetPropertyChangedSignal('PrimaryPart'):Connect(function()ao(ap)end)end if ar.
root~=aq then if ar.root then al.roots[ar.root]=nil end if ar.rootConnection
then ar.rootConnection:Disconnect()ar.rootConnection=nil end ar.root=aq ar.
included=nil if aq then ar.rootConnection=aq.AncestryChanged:Connect(function()
ao(ap)end)end end local as=aq~=nil and not not am(ap)if aq then al.roots[aq]=as
and true or nil end ar.included=as end al.connections[#al.connections+1]=ai.
DescendantAdded:Connect(function(ap)if ap:IsA('Model')then ao(ap)elseif(ap.Name
=='Root'or ap.Name=='HumanoidRootPart')and ap.Parent then ao(ap.Parent)end end)
al.connections[#al.connections+1]=ai.DescendantRemoving:Connect(function(ap)if
ap:IsA('Model')then an(ap)elseif al.roots[ap]then al.roots[ap]=nil end end)al.
connections[#al.connections+1]=aj:GetInstanceAddedSignal('MannequinCharacter'):
Connect(ao)for ap,aq in ipairs(aj:GetTagged('MannequinCharacter'))do ao(aq)end
ak.spawn(function()local ap=os.clock()for aq,ar in ipairs(ai:GetDescendants())do
if not al.active then return end if ar:IsA('Model')then ao(ar)end if os.clock()-
ap>0.0015 then ak.wait()ap=os.clock()end end end)function al:getRoots()local ap=
{}for aq in pairs(self.roots)do if aq.Parent then ap[#ap+1]=aq else self.roots[
aq]=nil end end return ap end function al:cleanup()self.active=false for ap,aq
in ipairs(self.connections)do aq:Disconnect()end for ap in pairs(self.watchers)
do an(ap)end table.clear(self.roots)end return al end end)()local aj=(function()
local aj={}function aj.headerWindows(ak,al,am,an)local ao={}local ap,aq for ar=
ak,al+1e-7,1/60 do local as=am(ar)if as>=6.9 and as<=(an or 11.8)then ap=ap or
ar aq=ar elseif ap then ao[#ao+1]={ap,aq}ap=nil end end if ap then ao[#ao+1]={ap
,aq}end return ao end function aj.headerVertical(ak,al,am,an)al=type(al)==
'number'and al>0 and al or 46 local ao=12+math.clamp(am or 0,0,40)*0.04 local ap
=math.sqrt(2*al*math.max(0,ao-ak))if an then local aq=(30+math.clamp(am or 0,0,
40)*0.22)*math.sqrt(al/46)ap=math.max(ap,math.sqrt(math.max(0,aq*aq-2*al*math.
max(0,ak-0.84))))end return math.clamp(ap,an and 30 or 8,an and 38 or 24)end
function aj.nativeLobHeader(ak,al)return ak>=20 and al>=10 end function aj.
headerTarget(ak,al)return math.min(ak,math.max(8,al))end function aj.carry(ak,al
,am,an)if ak<0.75 then return 0 end local ao=an and ak or math.min(ak,math.max(0
,al)+2.5)local ap=am>2 and(2-am)/1.25 or am<-0.5 and(-0.5-am)/1.25 or 0 return
math.clamp(ao+math.clamp(ap,-3,3),0,40)end function aj.headerApproach(ak,al,am,
an)local ao=math.sqrt(am*am+an*an)if ao<=12 then return true end local ap=math.
sqrt(ak*ak+al*al)local aq=(ak*am+al*an)/ao return ap>0.01 and aq>=ao*0.6 and aq/
ap>=0.7 end function aj.airTurn(ak)return ak.moving and ak.ballMoving and ak.
near and ak.height>=2.5 and ak.height<=13 and ak.directionDot<math.cos(math.rad(
20))end function aj.sprintSpeed(ak,al)return ak>18 and math.max(18,ak-90*math.
clamp(al or 1/60,0.001,0.05))or ak end function aj.bicycleMotion(ak,al,am,an)
local ao=math.sqrt(ak*ak+al*al)if ao<0.75 then return 0,0 end if ao>8 then ak=ak
*8/ao al=al*8/ao end local ap=math.sqrt(am*am+an*an)if ap>0.001 then am/=ap an/=
ap local aq=ak*am+al*an if aq>0 then ak-=am*aq al-=an*aq end end if ak*ak+al*al<
0.75*0.75 then return 0,0 end return ak,al end function aj.bicycleIntercept(ak,
al,am,an)if type(ak)~='number'or type(al)~='number'or type(am)~='number'or type(
an)~='number'or ak~=ak or al~=al or am~=am or an~=an or am<0.16 or am>1.45 or an
<=0 or an>20 then return end if ak*ak+al*al>an*an*am*am+1e-8 then return end
return ak/am,al/am end function aj.pop(ak,al,am,an)local ao=ak>=0.75 and math.
min(ak,40)or 0 local ap=math.clamp(an or 42,12,42)local aq=math.sqrt(ao*ao+ap*ap
)local ar=math.clamp((aq-al)/math.max(am-al,0.001),0,1)local as=al+(am-al)*ar
return{horizontal=ao,vertical=ap,launch=math.atan2(ap,ao),charge=ar,pace=math.
min(1,aq/as)}end function aj.allowed(ak)if not ak.active or not ak.allowed then
return false,'Validate your ZeroH key'end if not ak.outfield then return false,
'Join as an outfield player'end if ak.typing then return false,
'Finish typing first'end if ak.busy or ak.cooling then return false,
'Let the current setup finish'end if not ak.possession and not ak.ownFreeBall
then return false,'Get possession first'end if ak.rainbow and not ak.possession
then return false,'Rainbow needs possession'end if ak.rainbow and ak.speed<10
then return false,'Move with the ball before a rainbow'end return true end
function aj.bicycle(ak)if ak.interrupted then return'stop','Bicycle interrupted'
end if ak.confirmed then return'done','Bicycle released'end if ak.expired then
return'stop','No reachable bicycle contact; try closer to goal'end if ak.
finishing or not ak.lobReady or ak.busy then return'wait'end if ak.contact and
ak.safeGoal and ak.lead>=0.16 and ak.lead<=1.45 then return'finish'end return
'wait'end function aj.lobReady(ak)return ak.mine and ak.vertical>=(ak.
minVertical or 28)and ak.age>=0.14 and ak.age<=1.5 and ak.height>=5 and ak.
rising end function aj.chain(ak)if ak.interrupted then return'stop',
'Setup interrupted'end if ak.finish and ak.stopForFinish then return'ready',
'Ready for a finish'end if ak.expired then return'stop',
'Setup limit reached; take control'end if ak.busy or ak.cooling then return
'wait'end if ak.possession then return ak.rainbow and'rainbow'or'lob'end if ak.
ownFreeBall and ak.near then return'pop'end return'wait'end return aj end)()
local ak=(function()return function(ak,al,am,an,ao)local ap=game:GetService(
'Players').LocalPlayer local aq=game:GetService('UserInputService')local ar=game
.ReplicatedStorage.Shared.Game local as=ap.PlayerScripts.Client.Game local at=
require(ar.Kick)local au=require(ar.BallSim)local av=require(as.BallView)local
aw=require(as.DribbleClient)local ax=require(as.SkillMoves.Playback)local ay=
require(as.MannequinClient)local az={status='Ready',busy=false,chain=false,
bicycle=false,touches=0,lobs=0,rainbows=0,bicycles=0,holdUntil=0}local aA,aB=0,0
local aC=0 local aD,aE,aF,aG,aH local aI,aJ,aK,aL,aM,aN,aO local aP local aQ,aR,
aS,aT,aU local aV,aW,aX,aY,aZ,a_ local a0,a1,a2 local a3=0 local a4 local a5=18
local a6,a7 local a8 local function a9()local ba=a8 a8=nil if ba and ba.Parent
then pcall(function()ba:Fire(false)end)end end local function ba()if a6 and a6.
Parent then a6.Enabled=a7 if a7 and aq:IsKeyDown(Enum.KeyCode.LeftShift)and(not
ao.controlsReady or ao.controlsReady())then local bb=a6 local bc=pcall(function(
)bb:Fire(true)end)if bc then a8=bb end end end a6=nil a7=nil end local function 
bb()a9()local bc=ap.PlayerScripts:FindFirstChild('Mannequin')local bd=bc and bc:
FindFirstChild('Sprint')if bd and bd:IsA('InputAction')then a6=bd a7=bd.Enabled
bd.Enabled=false end end local function bc(bd)return Vector3.new(bd.X,0,bd.Z)end
local function bd(be)local bf=ap.PlayerScripts:FindFirstChild('Mannequin')local
bg=bf and bf:FindFirstChild('Move')local bh=workspace.CurrentCamera if bg and bh
then local bi=bg:GetState()local bj,bk=bc(bh.CFrame.LookVector),bc(bh.CFrame.
RightVector)if bj.Magnitude>0.001 and bk.Magnitude>0.001 then local bl=bk.Unit*
bi.X+bj.Unit*bi.Y if bl.Magnitude<0.05 then return Vector3.zero end local bm=ap.
Character and ap.Character:FindFirstChild('ControllerManager')local bn=math.max(
bc(be.AssemblyLinearVelocity).Magnitude,bm and bm.BaseMoveSpeed or 0)if az.chain
and ao.moveSpeed and bi.Y>0.8 and math.abs(bi.X)<0.2 then local bo=ao.moveSpeed(
)if type(bo)=='number'and bo>0 and bo<math.huge then bn=bo end end return bl.
Unit*math.min(40,bn)end end return bc(be.AssemblyLinearVelocity)end local 
function be(bf)return bf and(bf:FindFirstChild('Root')or bf.PrimaryPart)end
local function bf()local bg=ap.Character local bh=be(bg)local bi=av.getBall()
local bj=bg and bg:GetAttribute('DribbleId')local bk=bi and type(bj)=='number'
and bj~=0 and bi:GetAttribute('Possessor')==bj local bl=bi and bi:GetAttribute(
'Possessor')local bm,bn,bo=av.freeSim()local bp=bi and(bl==0 or av.getSource()==
'released')and bo and bo.by==bj return bg,bh,bi,bk,bp end local function bg(bh,
bi,bj)local bk=bj and au.decode(bi:GetAttribute(au.ATTR))return bk and bk.by==bh
:GetAttribute('DribbleId')and bk.kind=='check'and bk.pos.Y-(av.groundBallY(bk.
pos)-0.84)>=5 and bk.vel.Y>-8 end local function bh(bi)local bj=type(
getthreadidentity)=='function'and getthreadidentity()or nil if bj and type(
setthreadidentity)=='function'then setthreadidentity(2)end local bk=table.pack(
pcall(bi))if bj and type(setthreadidentity)=='function'then setthreadidentity(bj
)end if not bk[1]then ak.lastSetupError=tostring(bk[2])return false,
'Setup unavailable; try again'end return table.unpack(bk,2,bk.n)end local 
function bi(bj)if aT==bj and aQ and aR and aS then return end aT=bj aQ=an(
'planKick',bj)aR=an('planFree',bj)aS=an('begin',bj)aU=an('cancel',bj)end local 
function bj(bk)az.busy=false aE=nil az.status=bk or'Ready'end local function bk(
)a0=nil a1=nil a2=nil az.guideIntercept=nil local bl,bn,bo,bp=aV,aW,aX,aZ local
bq,br=aY,a_ aV=nil aW=nil aX=nil aY=nil aZ=nil a_=nil local bs={}local function 
bt(bu,bv)if not pcall(bv)then bs[#bs+1]=bu end end if bl and bl.Parent then bt(
'movement',function()if bl.MovingDirection==bn then bl.MovingDirection=Vector3.
zero end end)bt('facing',function()if bq and bl.FacingDirection==bo then bl.
FacingDirection=bq end end)bt('speed',function()if br and bl.BaseMoveSpeed==bp
then bl.BaseMoveSpeed=br end end)end az.lastGuideReleaseError=#bs>0 and table.
concat(bs,', ')or nil return#bs==0 end function az.cancel(bl)local bn,bo,bp=aE,
aD,aM aC+=1 az.checking=false az.stabilizing=false az.lobMotion=nil az.
recovering=false az.comboHandoff=false az.headerContact=false az.headerWindow=
nil az.headerSearch=nil az.headerMotion=nil az.headerIntent=nil az.headerPending
=false az.headerFamily=nil az.chain=false az.chainLostAt=nil az.bicycle=false az
.holdUntil=os.clock()+2 az.findWindow=nil az.findRising=nil az.lobHandoff=false
bj(bl or'Setup stopped')local bq={}local function br(bs,bt)local bu,bv=pcall(bt)
if not bu or bv==false then bq[#bq+1]=bs end end br('native contact',function()
if aU and bo==ap.Character and(bn=='contact'or bn=='bicycleFinish')then for bs,
bt in pairs(debug.getupvalues(aU))do if type(bt)=='table'and bt.id==bp and bt.
plan and not bt.struck then return bh(function()aU(true)return true end)end end
end end)br('ball hold',function()if a3>workspace:GetServerTimeNow()then return
bh(function()aw.holdFree(0)return true end)end end)a3=0 br('guide',bk)br(
'sprint',ba)az.lastCancelReleaseError=#bq>0 and table.concat(bq,', ')or nil end
function az.blocksFinishes()return ak.extraActive or az.busy or az.chain or az.
bicycle or os.clock()<az.holdUntil end local function bl(bn)if not az.
headerContact then return bn==aP end local bo=at.Families[bn]return bo and bo.
header and not(bo.bicycle or bo.dive)end function az.afterStrike(bn,bo,bp,bq,br)
if aE=='bicycleFinish'and bq=='Bicycle'and aD==ap.Character and ak.active and am
:IsAllowed()then az.bicycleStrikeAt=os.clock()return end if aE~='contact'or aD~=
ap.Character or not ak.active or not am:IsAllowed()then return end if not bl(bq)
then return end if typeof(bo)~='Vector3'or bo.Y<((az.recovering or az.
headerContact)and 8 or 28)then return end a3=workspace:GetServerTimeNow()+0.85
aw.holdFree(a3)aJ=aJ or os.clock()az.nativeReleases=(az.nativeReleases or 0)+1
az.releasedVelocity=bo if az.headerPending and az.headerContact then az.
headerPending=false az.headerWindow=nil az.headerSearch=nil az.headerFamily=nil
end aB=0 if az.stabilizing then az.stabilizing=false bk()ba()end end local 
function bn(bo,bp,bq,br,bs)br=br or az.recovering if az.chain and az.
nativeHeaderLob and bo.family.header and not bo.family.bicycle and bd(bp).
Magnitude>0.1 then local bt=bd(bp)local bu=az.headerDirection or(bt.Magnitude>
0.1 and bt.Unit)or bc(bp.CFrame.LookVector).Unit local bv=table.clone(bo)bv.
charge=0.12 bv.pace=nil bv.curve=0 bv.aim={kind='Loft',loft=1,dir=bu,atGoal=
false}bv.straight=true bv.exact=false bv.errorScale=0 bv.maxLaunch=nil local bw=
ao.solve(bv)return bv,{horizontal=bc(bw.vel).Magnitude,vertical=bw.vel.Y}end
local bt=az.bicycle and(az.bicycleMotion or Vector3.zero)or az.lobMotion or bc(
bp.AssemblyLinearVelocity)if az.chain and br then bt=bd(bp)end if az.chain and
bo.family.header and az.headerMotion then local bu=bd(bp)bt=bu.Magnitude>0.1 and
bu.Unit*az.headerMotion.Magnitude or Vector3.zero elseif az.lobMotion and not az
.bicycle then local bu=bd(bp)bt=bu.Magnitude>0.1 and bu.Unit*az.lobMotion.
Magnitude or Vector3.zero end local bu=bc(bp.CFrame.LookVector)local bv=az.
bicycle and(az.bicycleMotion or Vector3.zero).Magnitude or(bq or az.lobMotion)
and bt.Magnitude or 11.6 if bt.Magnitude>=0.75 then bu=bt.Unit end if bu.
Magnitude<0.01 then bu=Vector3.new(0,0,-1)end bu=bu.Unit if not az.bicycle and
not bo.family.header and(az.lobMotion or bq and al.chainHeaders~=false)then
local bw=typeof(bp.Position)=='Vector3'and bc(bo.from-bp.Position)or Vector3.
zero local bx=bs or bp.AssemblyLinearVelocity bv=aj.carry(bv,bc(bx).Magnitude,bw
:Dot(bu),az.lobMotion~=nil)end local bw=at.Strike.speedFor(bo.family,0,false)
local bx=at.Strike.speedFor(bo.family,1,false)local by=az.bicycle and 30 or az.
lobVertical or 42 if bq and az.lastLaunch and bv>0.75 then local bz=az.
lastLaunch.direction if bz and bu.X*bz.X+bu.Z*bz.Z<0.5 then a4=34 end by=a4 or
by end if br then by=bo.family.header and a5 or 30 end if az.chain and bo.family
.header and not bo.family.bicycle then local bz=bo.groundY or av.groundBallY(bo.
from)by=aj.headerVertical(bo.from.Y-(bz-0.84),bo.P and bo.P.gravity,bv,false)bu=
bt.Magnitude>=0.75 and bt.Unit or az.headerDirection or bu elseif az.chain and
al.chainHeaders~=false then local bz=bo.groundY or av.groundBallY(bo.from)by=aj.
headerVertical(bo.from.Y-(bz-0.84),bo.P and bo.P.gravity,bv,true)end local bz=aj
.pop(bv,bw,bx,by)local bA=table.clone(bo)bA.aim={kind='Loft',dir=bu,launch=bz.
launch,loft=1}bA.charge=bz.charge bA.pace=bz.pace bA.curve=0 bA.straight=true bA
.exact=false bA.errorScale=0 bA.maxLaunch=nil return bA,bz end function az.solve
(bo)if aE=='bicycleFinish'and ak.active and am:IsAllowed()and aD==ap.Character
and type(bo)=='table'and bo.family and bo.family.bicycle then return ao.
bicycleSolve(bo,az.finishPlan)end if aE~='contact'or not ak.active or not am:
IsAllowed()or not aD or ap.Character~=aD then return end local bp=be(aD)if not
bp or type(bo)~='table'or not bo.family or not bo.aim or(bo.family.header and
not(az.recovering or az.headerContact))or bo.family.bicycle or bo.family.dive or
typeof(bo.from)~='Vector3'then return end local bq={Position=bp.Position,
AssemblyLinearVelocity=az.chain and bd(bp)or aN or bc(bp.AssemblyLinearVelocity)
,CFrame={LookVector=aO or bp.CFrame.LookVector}}local br,bs=bn(bo,bq,az.chain,
nil,bp.AssemblyLinearVelocity)local bt=ao.solve(br)bt.spin=Vector3.zero az.
lastLaunch={horizontal=bs.horizontal,vertical=bs.vertical,following=az.chain,
direction=br.aim.dir,family=bo.family.name}return bt end local function bo(bp,bq
)a4=nil az.headerContact=false az.headerMotion=nil az.headerIntent=nil az.
nativeHeaderLob=false az.headerPending=false az.headerFamily=nil az.headerWindow
=nil az.headerSearch=nil local br,bs,bt,bu,bv=bf()if not bs or not bt or(not bu
and not(bp and bv))then return false,'Get possession first'end bi(bs)if not aS
or not aQ or not aR then return false,"Waiting for the game's contact controls"
end local bw=br:FindFirstChild('ControllerManager')local bx=bw and bc(bw.
MovingDirection)or Vector3.zero if bx.Magnitude<0.1 then bx=bc(bs.CFrame.
LookVector)end if bx.Magnitude<0.1 then return false,'Choose a direction first'
end bx=bx.Unit local by=CFrame.lookAt(bs.Position,bs.Position+bx*0.3+Vector3.
yAxis)if az.bicycle and aK then by=CFrame.lookAt(bs.Position,bs.Position+bc(aK.
LookVector)*0.3+Vector3.yAxis)end local bz=workspace:GetServerTimeNow()local bA
if bu then local bB=aw.kickState()if bB then bA=aQ({intent='Lob',charge=0,view=
by},bB,bz,0.016)end elseif bp then if az.chain and al.chainHeaders~=false then
az.headerSearches=(az.headerSearches or 0)+1 local bB=bd(bs)local bC=bc(bs.
AssemblyLinearVelocity).Magnitude az.nativeHeaderLob=aj.nativeLobHeader(bC,bB.
Magnitude)local C=az.nativeHeaderLob and 1.45 or 1.05 az.headerIntent=bB az.
headerMotion=bB.Magnitude>0.1 and bB.Unit*math.min(bC,40)or Vector3.zero az.
headerDirection=az.headerMotion.Magnitude>0.1 and az.headerMotion.Unit or bx
local D=bB.Magnitude>0.1 and bB.Unit*aj.headerTarget(bB.Magnitude,bC)or Vector3.
zero az.headerWindow=C az.headerSearch={motion=az.headerMotion,direction=az.
headerDirection,target=D,vertical=a5,nativeLob=az.nativeHeaderLob}local E,F=
pcall(aR,{intent='Lob',charge=az.nativeHeaderLob and 0.12 or 0,view=by,maxLead=C
,families={'Header','RunningHeader','JumpHeader'}},bz,0.016)if E and F and F.
family.header and typeof(F.plan.vel)=='Vector3'then local G=bB.Magnitude>0.1 and
bB.Unit*bc(F.plan.vel).Magnitude or Vector3.zero if G.Magnitude>40 then G=G.Unit
*40 end if az.nativeHeaderLob then az.headerMotion=G elseif(G-az.headerMotion).
Magnitude>1 then az.headerMotion=G az.headerDirection=G.Magnitude>0.1 and G.Unit
or bx az.headerSearch={motion=G,direction=az.headerDirection,target=bB,vertical=
a5}E,F=pcall(aR,{intent='Lob',charge=0,view=by,maxLead=1.05,families={'Header',
'RunningHeader','JumpHeader'}},bz,0.016)end end az.headerWindow=nil az.
headerSearch=nil if not E then az.lastHeaderError=tostring(F)end if E and F and
F.family.header and not(F.family.bicycle or F.family.dive)and F.plan.t-bz<=C+
0.02 then bA=F az.headerPlans=(az.headerPlans or 0)+1 az.headerLaunchSpeed=az.
headerMotion.Magnitude end if not bA then az.headerMotion=nil local G,H=av.
freeState()if typeof(G)=='Vector3'then local I=G.Y-(av.groundBallY(G)-0.84)if I
>=at.Rules.Header.MinBallHeight or I>=2.5 and typeof(H)=='Vector3'and H.Y>0 then
return false,'Waiting for a reachable header'end end end end if not bA then bA=
aR({intent='Lob',charge=0,view=by,maxLead=0.7,families=bq and{'VolleyPush',
'VolleyPass','SideVolley','Volley','RunningHeader','Header'}or{'VolleyPass',
'VolleyPush','Volley','SideVolley'}},bz,0.016)end end if not bA then return
false,'No reachable lob contact yet'end if(bA.family.header and not(bq or az.
chain and al.chainHeaders~=false))or bA.family.bicycle or bA.family.dive then
return false,'Wait for a foot contact'end az.headerContact=bA.family.header==
true aN=bc(bs.AssemblyLinearVelocity)aO=bs.CFrame.LookVector if az.bicycle then
local bB=aK and aK.LookVector or bs.CFrame.LookVector local bC,C=aj.
bicycleMotion(aN.X,aN.Z,bB.X,bB.Z)az.bicycleMotion=Vector3.new(bC,0,C)aN=az.
bicycleMotion end local bB={family=bA.family,charge=0,foot=bA.plan.leg,from=bA.
plan.ball,groundY=av.groundBallY(bA.plan.ball),P=at.Flight.params(bt),rng=Random
.new(42)}bB=bn(bB,bs,az.chain,bq)bA.aim=bB.aim bA.charge=bB.charge bA.pick.
straight=true bA.pick.exact=false bA.pick.errorScale=0 bA.pick.maxLaunch=nil bA.
paceAs=(bB.pace or 1)<0.999 and bB.pace or false local bC=ao.solve(bB)bC.spin=
Vector3.zero local C=at.Flight.simulate(bB.from,bC.vel,bC.spin,0,bB.P,bB.groundY
,3)local D=0 local E,F for G=2,C.n do local H=C.pos[G].Y-(bB.groundY-0.84)D=math
.max(D,H)if not E and C.vel[G].Y<0 and H<=((bq or az.headerContact)and math.max(
8,bB.from.Y-bB.groundY)or 9.6)and H>=((bq or az.headerContact)and 2 or 8)then E=
(G-1)*at.Flight.STEP F=C.pos[G]end end if not E or D>31 or D<((bq or az.
headerContact)and 5 or 9)then return false,'No controlled self-lob path'end
local G=bc(F-bA.plan.ball).Magnitude local H=az.headerContact and az.
headerMotion or az.lobMotion or bc(bs.AssemblyLinearVelocity)local I=H.Magnitude
*E local J=(az.chain or az.bicycle or az.lobMotion)and math.max(25,I+6)or 25 az.
pathCheck={distance=G,maximum=J,speed=H.Magnitude,header=az.headerContact}if G>J
then return false,'The lob would travel too far'end if not ak.active or not am:
IsAllowed()or ap.Character~=br then return false,'Setup cancelled'end az.
prediction={height=D,dropTime=E,distance=G,position=F,flightTime=C.landT or 2}az
.recovering=bq==true aD=br aH=bt:GetAttribute('KickFlight')aG=bA.plan.t aI=bA.
plan.ball aM=bA.id aP=bA.family.name aF=os.clock()aE='contact'az.busy=true aJ=
nil if az.headerContact then az.headerPending=true az.headerFamily=bA.family.
name az.headerWindow=az.nativeHeaderLob and 1.45 or 1.05 az.headerSearch={motion
=az.headerMotion or bd(bs),direction=az.headerDirection or bx,target=az.
headerIntent or bd(bs),vertical=a5,nativeLob=az.nativeHeaderLob}end az.holdUntil
=os.clock()+math.max(2.5,(bA.plan.t-bz)+az.prediction.flightTime+0.5)az.status=
az.headerContact and'Chain: preparing a soft header'or bq and
'Air turn: preparing a corrective volley'or'Soft lob: preparing contact'aS(bA)a3
=math.max(bA.plan.t+0.85,workspace:GetServerTimeNow()+0.85)aw.holdFree(a3)return
true end local function bp(bq)local br,bs,bt,bu,bv=bf()local bw=br and ay.
getAnimator(br)local bx=require(as.KickClient)local by=ax.busy()or bx.
cancellable()or not bw or(bw.body and bw.body.active)or(br and br:GetAttribute(
'BodyState')~='Animated')local bz,bA=aj.allowed({active=ak.active,allowed=am:
IsAllowed(),outfield=br and br:GetAttribute('Role')=='Outfield'and br:
GetAttribute('Team')~=nil,typing=aq:GetFocusedTextBox()~=nil,busy=by,cooling=bq
~='recover'and os.clock()<aA,possession=bu,ownFreeBall=(bq=='pop'or bq=='lob'or
bq=='recover')and bv,rainbow=bq=='rainbow',speed=bs and bc(bs.
AssemblyLinearVelocity).Magnitude or 0})if not bz then return false,bA end az.
headerContact=false if bq=='rainbow'then local bB=ax.request({kind='Rainbow',dir
='Up'},bc(bs.AssemblyLinearVelocity).Magnitude)if not bB then return false,
'Rainbow is not ready; move with the ball'end aD=br aE='rainbow'aF=os.clock()az.
busy=true aG=nil az.holdUntil=os.clock()+3 az.status='Rainbow started'az.
rainbows+=1 az.lastRainbowAt=os.clock()else local bB,bC=bo(bq=='pop'or bv,bq==
'recover')if not bB then return false,bC end end az.touches+=1 local bB=aE==
'contact'and type(aG)=='number'and(az.headerContact or az.chain and al.
chainHeaders~=false)aA=os.clock()+(bB and math.max(0.18,aG-workspace:
GetServerTimeNow()+0.12)or az.chain and bq=='rainbow'and 0.25 or 1)return true
end function az.run(bq,br)if ao.controlsReady and not ao.controlsReady()then az.
cancel('Game controls paused; setup stopped')return false end if bq=='bicycle'
and az.bicycle then if br and br.keepRunning then az.status=
'Bicycle setup active; use Stop in the panel to end it'return true end az.
cancel('Self-bicycle stopped')return true end if az.checking then az.status=
'Validating access; please wait'return false end if bq~='bicycle'and az.bicycle
then az.cancel('Switching setup')end if bq=='bicycle'and(az.busy or az.chain)
then az.cancel('Starting self-bicycle')end if bq=='chain'and az.chain then az.
cancel('Chain setup stopped')return true end if az.busy or az.bicycle then az.
status='Let the current setup finish'return false end if az.chain then az.
cancel('Starting a new setup')end aC+=1 local bs=aC aE=nil az.busy=true az.
checking=true local bt,bu=pcall(function()return am:Guard()end)if bs~=aC or not
ak.active then return false end if not bt or not bu then az.checking=false bj(
'Validate your ZeroH key')return false end local bv,bw=bh(function()if ao.
controlsReady and not ao.controlsReady()then return false,'Game controls paused'
end az.lobMotion=nil az.stabilizing=false az.recovering=false az.lobVertical=br
and br.vertical or nil az.rainbowReleased=false az.lobHandoff=false if bq==
'chain'then local bv,bw,bx,by,bz=bf()if not bv or bv:GetAttribute('Role')~=
'Outfield'or(not by and not bz)then return false,
'Get possession to begin a chain'end az.chain=true az.chainLostAt=nil az.touches
=0 az.headerStreak=0 az.lastLaunch=nil az.deadline=nil aD=bv az.status=
'Chain setup ready'az.holdUntil=os.clock()+45 return true end if bq=='bicycle'
then local bv,bw,bx,by,bz=bf()if not bw or not bx or(not by and not(bz and bc(bx
.Position-bw.Position).Magnitude<=12))then return false,
'Get possession or move close to your ball to retry'end if bv:GetAttribute(
'Role')~='Outfield'then return false,'Join as an outfield player'end local bA,bB
=ao.bicycleView(bw)if not bA then return false,bB end aK=bA az.bicycle=true az.
bicycleDeadline=os.clock()+6 bb()az.finishPlan=nil az.bicycleStrikeAt=nil aD=bv
local bC=bv:FindFirstChild('ControllerManager')local C=bc(bw.
AssemblyLinearVelocity)if C.Magnitude<0.75 and bC and bC.MovingDirection.
Magnitude>0.2 then C=bc(bC.MovingDirection)*bC.BaseMoveSpeed end if C.Magnitude>
18 then C=C.Unit*18 end if C.Magnitude<0.75 then C=Vector3.zero end az.
bicycleMotion=C if bz and bx.Position.Y-av.groundBallY(bx.Position)>=5 then az.
rainbowReleased=bg(bv,bx,bz)and ax.busy()or false aE='airborne'az.busy=false az.
status='Using your airborne ball for the bicycle'return true end az.bicycleSetup
='lob'aE='queued'az.requestUntil=os.clock()+1.8 az.alignUntil=os.clock()+0.1 az.
touches=0 az.status='Aligning self-bicycle setup'return true end if bq=='lob'
then local bv,bw,bx,by,bz=bf()if bw and bx and(by or bz)and bv:GetAttribute(
'Role')=='Outfield'then aD=bv az.lobMotion=bd(bw)az.stabilizing=true bb()aE=
'queued'az.requestUntil=os.clock()+1.8 az.alignUntil=os.clock()+0.1 az.touches=0
az.status='Preparing moving self-lob'return true end end az.touches=0 local bv,
bw=bp(bq)if not bv and bq=='lob'and(bw=='No reachable lob contact yet'or bw==
'Let the current setup finish')then local bx,by,bz,bA,bB=bf()if by and(bA or bB)
and bx:GetAttribute('Role')=='Outfield'then aD=bx aE='queued'az.requestUntil=os.
clock()+1.4 az.status='Lob queued; waiting for a foot contact'return true end
end return bv,bw end)az.checking=false if not aE then az.busy=false end if not
bv then az.bicycle=false az.stabilizing=false ba()bj(bw or'Setup unavailable')
end return bv end local function bq(br,bs)bi(br)if not aR then return end local
bt=workspace:GetServerTimeNow()local bu=aR({intent='Shoot',charge=1,maxLead=0.65
,families={'Bicycle','SideVolley','Volley','DivingHeader','JumpHeader','Header'}
},bt,0.016)if not bu or bu.plan.t-bt>0.8 or bu.plan.t-bt<0.08 then return end
return ao.finishReady(bu)and bu.family.label or nil end local function br()if
not az.busy and not az.chain and not az.bicycle then if aE=='airborne'and os.
clock()>=az.holdUntil then bj('Ready')end return end local bs,bt,bu,bv,bw=bf()
local bx if not ak.active then bx='Controls unloaded'elseif not am:IsAllowed()
then bx='Validate your ZeroH key'elseif bs~=aD or not bt then bx=
'Character changed; restart your setup'elseif not bu then bx=
'Ball reset; restart with possession'elseif bs:GetAttribute('Role')~='Outfield'
then bx='Join as an outfield player'elseif az.chain and bs:GetAttribute(
'BodyState')~='Animated'then bx=
'Tackled; chain stopped - press your bind to restart'elseif not bs:GetAttribute(
'Team')or ak.cycling then bx='Team changed; restart your setup'end if bx then az
.lastInterruption=bx az.cancel(bx)return end if az.chain then local by=bu:
GetAttribute('Possessor')if not bv and type(by)=='number'and by~=0 then az.
cancel('Ball taken; chain stopped')return end local bz=bv or bw and bc(bu.
Position-bt.Position).Magnitude<22 and math.abs(bu.Position.Y-bt.Position.Y)<=36
if bz then az.chainLostAt=nil else local bA=os.clock()az.chainLostAt=az.
chainLostAt or bA if bA-az.chainLostAt>=1.5 then az.cancel(
'Ball lost; chain stopped')return end end end if aE=='queued'then if(az.bicycle
or az.stabilizing)and os.clock()>=(az.alignUntil or 0)and os.clock()<=az.
requestUntil and(bv or bw)then local by=bt.AssemblyLinearVelocity local bz=bc(by
)if bz.Magnitude>19 then bz=bz.Unit*18 bt.AssemblyLinearVelocity=Vector3.new(bz.
X,by.Y,bz.Z)end end if os.clock()>az.requestUntil or(not bv and not bw)then az.
cancel('No reachable lob contact; get close to your ball')elseif(az.bicycle or
az.stabilizing)and(os.clock()<(az.alignUntil or 0)or bc(bt.
AssemblyLinearVelocity).Magnitude>19)then az.status='Settling the setup stance'
else local by=az.bicycle and az.bicycleSetup or'lob'local bz,bA=bp(by)if not bz
and by=='rainbow'and bA=='Rainbow is not ready; move with the ball'then az.
bicycleSetup='lob'bz,bA=bp('lob')end if not bz then az.status='Lob queued: '..(
bA or'waiting for contact')end end elseif aE=='contact'then local by=az.chain
and az.headerContact if az.chain and(al.airRecovery or by)and not aJ and aG-
workspace:GetServerTimeNow()>(by and 0.12 or 0.18)then local bz=bd(bt)local bA=
by and az.headerIntent or aN local bB=not(az.headerContact and az.
nativeHeaderLob)and bA and bz.Magnitude>2 and bA.Magnitude>2 and bz.Unit:Dot(bA.
Unit)<(by and 0.98 or 0.35)local bC=by and bA and(bz.Magnitude>2)~=(bA.Magnitude
>2)if(bB or bC)and os.clock()>=(az.replanAt or 0)then local C=false if aU then
for D,E in pairs(debug.getupvalues(aU))do if type(E)=='table'and E.id==aM and E.
plan and not E.struck then aU(true)C=true break end end end if C then aE=
'airborne'az.busy=false az.recovering=false az.headerContact=false az.
headerPending=false az.headerFamily=nil az.headerWindow=nil az.headerSearch=nil
aA=os.clock()+(by and 0.04 or 0.08)az.replanAt=os.clock()+(by and 0.14 or 0.35)
az.replans=(az.replans or 0)+1 az.status='Chain: replanning after your turn'
return end end end local bz=at.Flight.decode(bu:GetAttribute('KickFlight'))if bu
:GetAttribute('KickFlight')~=aH and bz and bz.by==bs:GetAttribute('DribbleId')
and bl(bz.family)and bz.t>=aG-0.08 and bz.vel.Y>=((az.recovering or az.
headerContact)and 8 or 28)then local bA=au.decode(bu:GetAttribute(au.ATTR))local
bB=bA and bA.pos.Y-(av.groundBallY(bA.pos)-0.84)or 0 local bC=az.chain and al.
chainHeaders~=false local C=bA and(bA.kind=='check'or bC and bA.kind=='kick')and
bA.vel.Y>-8 if bC and bA and bA.by==bs:GetAttribute('DribbleId')and(bA.kind==
'check'or bA.kind=='kick')then local D,E=av.freeState()if typeof(D)=='Vector3'
and typeof(E)=='Vector3'then bB=D.Y-(av.groundBallY(D)-0.84)C=E.Y>-8 end end if
aj.lobReady({mine=aJ~=nil and bw and bA and bA.by==bs:GetAttribute('DribbleId'),
vertical=bz.vel.Y,minVertical=(az.recovering or az.headerContact)and 8 or 28,age
=aJ and os.clock()-aJ or 0,height=bB,rising=C})then if az.headerContact then az.
headers=(az.headers or 0)+1 az.headerStreak=(az.headerStreak or 0)+1 az.
bestHeaderStreak=math.max(az.bestHeaderStreak or 0,az.headerStreak)elseif az.
chain then az.headerStreak=0 end az.lobs+=1 az.status=az.bicycle and
'Lob confirmed; finding bicycle contact'or az.headerContact and
'Header up; chain follows your movement'or'Soft lob up; choose your finish'aE=
'airborne'az.busy=false az.accepted=bz if az.recovering then az.recoveries=(az.
recoveries or 0)+1 az.recovering=false end elseif aJ and os.clock()-aJ>1.2 then
az.cancel('Lob corrected or blocked before rising; no follow-up kick')end elseif
os.clock()-aF>2.5 then az.cancel(
'The lob did not release; retry with possession')end if aE=='contact'and os.
clock()-aF>3.5 then az.cancel('No confirmed lob release; retry with possession')
end elseif aE=='rainbow'then local by=(az.bicycle or az.comboHandoff)and bg(bs,
bu,bw)if by then az.rainbowReleased=true az.busy=false aE='airborne'az.status=
'Rainbow released; finding the first bicycle contact'elseif os.clock()-aF>0.3
and not ax.busy()then az.busy=false aE='airborne'az.status=
'Rainbow finished; choose your contact'elseif os.clock()-aF>3 then bj(
'Rainbow recovery complete')end end if az.bicycle then local by=at.Flight.
decode(bu:GetAttribute('KickFlight'))local bz=aE=='bicycleFinish'and az.
bicycleStrikeAt~=nil and bu:GetAttribute('KickFlight')~=aL and by and by.family
=='Bicycle'and by.by==bs:GetAttribute('DribbleId')and by.t>=aG-0.12 local bA=ay.
getAnimator(bs)local bB=(aE=='contact'or aE=='airborne')and aJ~=nil and bw and
az.releasedVelocity and az.releasedVelocity.Y>=28 local bC=aE=='contact'and bB
if bB and not az.lobHandoff and aU then for C,D in pairs(debug.getupvalues(aU))
do if type(D)=='table'and D.id==aM and D.struck==true then aU(false)a3=math.max(
a3,workspace:GetServerTimeNow()+0.85)aw.holdFree(a3)az.lobHandoff=true az.
lobHandoffs=(az.lobHandoffs or 0)+1 break end end end local C=aE=='airborne'or
bC local D=(az.busy and not bC)or(ax.busy()and not az.rainbowReleased)or
require(as.KickClient).cancellable()or not bA or(bA.body and bA.body.active)or
bs:GetAttribute('BodyState')~='Animated'local E,F az.bicycleWaiting={phase=aE,
busy=D,ownFree=bw==true}if C and bw and not D then bi(bt)local G=ao.bicycleView(
bt)if aR and G then bt.CFrame=CFrame.lookAt(bt.Position,bt.Position+bc(G.
LookVector))local H={}az.bicycleWhy=H local I=os.clock()for J,K in ipairs({true,
false})do az.findRising=K for L,M in ipairs({0.65,1,1.45})do az.findWindow=M E=
aR({intent='Shoot',charge=1,minLead=0.16,maxLead=M,view=G,families={'Bicycle'},
why=H},workspace:GetServerTimeNow(),0.016)F=E and ao.bicyclePlan(E)if F then
break end end if F then break end end az.findWindow=nil az.findRising=nil if not
F and ao.bicycleFallback then E=aR({intent='Shoot',charge=1,minLead=0.16,maxLead
=1.45,view=G,families={'Bicycle'}},workspace:GetServerTimeNow(),0.016)F=E and ao
.bicycleFallback(E)end az.planningSeconds=os.clock()-I end end local G,H=av.
freeState()local I=aE=='airborne'and H and H.Y<=0 and bu.Position.Y-av.
groundBallY(bu.Position)<4 local J,K=aj.bicycle({interrupted=not bv and not bw
and bu:GetAttribute('Possessor')~=0,confirmed=bz,expired=os.clock()>az.
bicycleDeadline,finishing=aE=='bicycleFinish',lobReady=C,busy=D,contact=E~=nil,
safeGoal=F~=nil,lead=E and E.plan.t-workspace:GetServerTimeNow()or 0})if I then
az.cancel('Missed bicycle contact; use your nearby ball to retry')elseif J==
'done'then az.bicycles+=1 az.cancel(K)elseif J=='stop'then az.cancel(K)elseif J
=='finish'then az.finishPlan=F E.aim={kind='Point',point=F.target,dir=bc(F.
target-E.plan.ball).Unit,atGoal=true}E.charge=1 E.pick.errorScale=0 E.pick.
straight=true E.pick.exact=false E.paceAs=false aE='bicycleFinish'aM=E.id aG=E.
plan.t aL=bu:GetAttribute('KickFlight')az.busy=false az.contactRising=E.plan.
ballVel and E.plan.ballVel.Y>0 or false az.contactLead=E.plan.t-workspace:
GetServerTimeNow()az.status=F.nativeFallback and
'Bicycle contact scheduled; native goal aim'or
'Bicycle contact scheduled; silent goal aim'az.bicycleAttempts=(az.
bicycleAttempts or 0)+1 bk()aS(E)end return end if not az.chain then return end
local by=not bv and not bw and bu:GetAttribute('Possessor')~=0 local bz if not
az.busy and bw then bz=bq(bt,bu)end local bA=al.chainSetupStyle or'Mixed'local
bB=bd(bt)local bC=az.lastLaunch and az.lastLaunch.direction local C=bC and bB.
Magnitude>=10 and(bB.Unit.X*bC.X+bB.Unit.Z*bC.Z)<0.35 local D=bA=='Rainbow'or(bA
=='Mixed'and(az.touches==0 or C and os.clock()-(az.lastRainbowAt or-10)>2.5)and
bB.Magnitude>=10)local E,F=aj.chain({interrupted=by,finish=bz~=nil,expired=az.
deadline~=nil and os.clock()>az.deadline,touches=az.touches,busy=az.busy or ax.
busy(),cooling=os.clock()<aA,possession=bv,ownFreeBall=bw,near=bc(bu.Position-bt
.Position).Magnitude<22,rainbow=D,stopForFinish=false})if E=='ready'then az.
cancel('Ready for '..bz..' - press Shoot')az.holdUntil=os.clock()+3 elseif E==
'stop'then az.cancel(F)elseif E~='wait'then local G,H=bp(E)if not G then az.
status=H or'Waiting for a reachable setup'aA=os.clock()+(al.chainHeaders~=false
and 0.12 or 0.3)end end if bz and not az.busy then az.status='Chain active; '..
bz..' available - Shoot to finish'end end function az.tick()if(az.busy or az.
chain or az.bicycle or az.checking)and ao.controlsReady and not ao.
controlsReady()then az.cancel('Game controls paused; setup stopped')return end
if a8 and not aq:IsKeyDown(Enum.KeyCode.LeftShift)then a9()end if az.checking
then return end if os.clock()<aB then return end aB=os.clock()+(az.bicycle and
0.02 or(az.chain or az.stabilizing)and 0.04 or 0.1)local bs,bt=bh(function()br()
return true end)if not bs then az.cancel(bt)end end function az.guide(bs)if not(
az.bicycle or az.stabilizing)or az.checking or aE=='bicycleFinish'or not ak.
active or not am:IsAllowed()then if aV then bk()end return end if ao.
controlsReady and not ao.controlsReady()then az.cancel(
'Game controls paused; setup stopped')return end local bt,bu,bv,bw,bx=bf()if bt
~=aD or not bu or not bv or bt:GetAttribute('Role')~='Outfield'then bk()return
end local by=bt:FindFirstChild('ControllerManager')local bz=az.bicycle and ao.
bicycleView(bu)if not by then return end if az.bicycle and not bz then az.
cancel('Setup left bicycle range; move in front of goal')return end if aV~=by
then bk()aV=by aY=by.FacingDirection a_=by.BaseMoveSpeed end aZ=math.min(a_ or
by.BaseMoveSpeed,18)by.BaseMoveSpeed=aZ local bA=az.bicycle and(aE=='airborne'or
aE=='contact'and aJ~=nil)and bx if not bA then local bB=bu.
AssemblyLinearVelocity local bC=bc(bB)local C=aj.sprintSpeed(bC.Magnitude,bs)if
bC.Magnitude>C then bC=bC.Unit*C bu.AssemblyLinearVelocity=Vector3.new(bC.X,bB.Y
,bC.Z)end return end local bB=bc(bz.LookVector).Unit local bC=(az.bicycleMotion
or Vector3.zero)/math.max(by.BaseMoveSpeed,1)if bA then local C,D,E=av.freeSim()
if C then if not a0 or E~=a2 or os.clock()>=(a1 or 0)then a0=at.Flight.simulate(
C.pos,C.vel,C.spin,C.t,at.Flight.params(bv),av.groundBallY(C.pos),1.5)a2=E a1=os
.clock()+0.05 az.guideForecasts=(az.guideForecasts or 0)+1 end az.guideIntercept
=nil for F=0.16,1.45,0.05 do local G=at.Flight.sample(a0,C.t+F)local H=G.Y-(av.
groundBallY(G)-0.84)if H<=11.5 and H>=8 then local I=G+bB*(at.Rules.Bicycle.
Reach*math.sin(at.Rules.Bicycle.Lean))-bB:Cross(Vector3.yAxis)*at.Rules.Bicycle.
HipSide local J=bc(I-bu.Position)local K,L=aj.bicycleIntercept(J.X,J.Z,F,math.
min(20,by.BaseMoveSpeed))if K then bC=Vector3.new(K,0,L)/math.max(by.
BaseMoveSpeed,1)az.guideIntercept={lead=F,distance=J.Magnitude,speed=math.sqrt(K
*K+L*L)}break end end end end end aW=bC aX=bB by.MovingDirection=bC by.
FacingDirection=bB if bA then local C=bC*math.min(by.BaseMoveSpeed,20)local D=bu
.AssemblyLinearVelocity local E=bc(D):Lerp(C,0.65)bu.AssemblyLinearVelocity=
Vector3.new(E.X,D.Y,E.Z)end end function az.recover()if not az.chain or az.busy
or az.bicycle or os.clock()<(az.recoveryAt or 0)then return false end az.
recoveryAt=os.clock()+0.6 az.recovering=true local bs,bt=bh(function()return bp(
'recover')end)if not bs then az.recovering=false az.status=bt or
'Waiting for a recovery touch'end return bs end function az.findBicycle(bs,bt)if
not az.findWindow then return bs(bt)end local bu=table.clone(bt)bu.maxLead=math.
min(bt.maxLead or 1.45,az.findWindow)if not az.findRising then return bs(bu)end
local bv,bw for bx=bu.minLead or 0.16,bu.maxLead,1/60 do local by,bz=bu.ballAt(
bu.now+bx)if bz.Y<=0 then break end local bA=by.Y-bu.pitchY if bA>=at.Rules.
Bicycle.MinBallHeight and bA<=at.Rules.Bicycle.MaxBallHeight then bv=bv or bx bw
=bx end end if not bv then return nil end bu.minLead=bv bu.maxLead=bw local bx=
bs(bu)if bx and bx.ballVel and bx.ballVel.Y>0 then return bx end return nil end
function az.findHeader(bs,bt)if not az.headerWindow then return bs(bt)end local
bu=table.clone(bt)bu.maxLead=math.min(bt.maxLead or 1.2,az.headerWindow)local bv
=az.headerSearch if bv and bv.nativeLob then local bw=bv.direction local bx if
az.headerPending and aD==ap.Character then local by=be(aD)local bz=by and bd(by)
if bz then bx=bz end if bz and bz.Magnitude>0.1 then bw=bz.Unit end end if bw
then bu.aimDir=bw bu.aimPoint=nil end local by=bs(bu)if not by and bu.canTurn~=
false then local bz=table.clone(bu)bz.canTurn=false by=bs(bz)end if by and bw
then az.headerDirection=bw if bx then az.headerIntent=bx end az.headerSearch=
table.clone(bv)az.headerSearch.direction=bw end return by end local bw if bv and
az.headerPending and aD==ap.Character then local bx=be(aD)if bx then bw=bd(bx)
local by=bw.Magnitude>0.1 and bw.Unit*bv.motion.Magnitude or Vector3.zero local
bz=bw.Magnitude>0.1 and bw.Unit*aj.headerTarget(bw.Magnitude,bc(bx.
AssemblyLinearVelocity).Magnitude)or Vector3.zero bv={motion=by,direction=bw.
Magnitude>0.1 and bw.Unit or bv.direction,target=bz,vertical=a5}end end if bv
then local bx=bv.motion.Magnitude bu.canTurn=false bu.aimDir=bv.direction bu.
aimPoint=nil bu.outLaunch=math.atan2(bv.vertical,bx)bu.outSpeed=math.sqrt(bx*bx+
bv.vertical*bv.vertical)if typeof(bv.target)=='Vector3'then bu.target=bv.target
bu.topSpeed=math.max(bu.topSpeed or 0,bv.target.Magnitude)end end local function 
bx(by)local bz=bs(by)local bA=bv and bv.target if bz and typeof(bA)=='Vector3'
and typeof(bz.vel)=='Vector3'and not aj.headerApproach(bz.vel.X,bz.vel.Z,bA.X,bA
.Z)then local bB=table.clone(by)bB.minLead=math.max(by.minLead or 0,bz.t-by.now+
1/30)bz=bB.minLead<=bB.maxLead and bs(bB)or nil if bz and typeof(bz.vel)==
'Vector3'and not aj.headerApproach(bz.vel.X,bz.vel.Z,bA.X,bA.Z)then bz=nil end
end return bz end local function by(bz,bA)if not bv or type(bz.ballAt)~=
'function'or type(bz.now)~='number'or type(bz.pitchY)~='number'then return bx(bz
)end local bB=aj.headerWindows(bz.minLead or 0.08,bz.maxLead or 1.05,function(bB
)local bC=bz.ballAt(bz.now+bB)return bC.Y-bz.pitchY end,bA)for bC,C in ipairs(bB
)do local D=table.clone(bz)D.minLead=C[1]D.maxLead=C[2]local E=bz.ballAt(bz.now+
(C[1]+C[2])*0.5)local F=bv.motion.Magnitude local G=aj.headerVertical(E.Y-bz.
pitchY,at.Flight.params(av.getBall()).gravity,F,false)D.outLaunch=math.atan2(G,F
)D.outSpeed=math.sqrt(F*F+G*G)local H=bx(D)if H then return H end end end local
bz=by(bu)if not bz and bv then local bA=table.clone(bu)bA.canTurn=true bz=by(bA)
end if not bz and bv and type(bu.ballAt)=='function'and type(bu.now)=='number'
and type(bu.pitchY)=='number'then bz=by(bu,13.6)if not bz then local bA=table.
clone(bu)bA.canTurn=true bz=by(bA,13.6)end end if bz and bw then az.headerMotion
=bv.motion az.headerDirection=bv.direction az.headerSearch=bv az.headerIntent=bw
end return bz end function az.feedback()local bs=az.prediction local bt=az.
status..'\n\nChain  '..(az.chain and'On'or'Off')..' / '..az.touches..' touches'
bt..='\nHeaders  '..(az.headers or 0)..' / Recoveries  '..(az.recoveries or 0)bt
..='\nIn a row  '..(az.chain and(az.headerStreak or 0)or 0)..' / Best  '..(az.
bestHeaderStreak or 0)if az.bicycle then bt..='\nSelf-bicycle  Active'end if bs
then bt..=string.format(
[[


Lob height  %.1f studs
Return in  %.1f s
Forward  %.1f studs]],bs.height,bs
.dropTime,bs.distance)end if ak.autoplay then bt..='\n\nDribble: '..ak.autoplay.
dribbleStatus end if al.autoTricks then bt..='\nTricks: '..(ak.trickStatus or
'Waiting')end if ak.trickExtras then bt..='\nFinish: '..(al.finishChoice or
'Auto')..'\n'..ak.trickExtras.status end return bt end function az.cleanup()az.
cancel('Setup unloaded')a9()az.holdUntil=0 end return az end end)()local al=(
function()return function(al,am,an,ao,ap)local aq={status='Ready',combo=false}
local ar=0 local function as()return ap.typing()or ap.controlsReady and not ap.
controlsReady()end local at,au,av,aw,ax local function ay(az)ar+=1 aq.combo=
false aq.planning=false al.extraActive=false aq.manualAerial=false aq.
aerialChoice=nil al.manualAerialActive=false al.pendingTrickPlan=nil al.
pendingBicycleAim=nil ao.comboHandoff=false at=nil aq.status=az or'Ready'end
function aq.cancel(az)if aw and not aq.struck then ap.cancelContact(aw)end if aq
.combo or aq.starting then ao.cancel(az)end aq.starting=false aw=nil ay(az)end
function aq.lobDown()if at or aq.combo or as()then return end at={at=ap.clock(),
actor=ap.character(),fired=false}aq.status=
'Tap for a quick pop; hold for a high setup'end function aq.lobUp()local az=at
at=nil if not az or az.fired or az.actor~=ap.character()or as()or not an:
IsAllowed()then return end local aA=ar ap.spawn(function()if aA==ar and al.
active and az.actor==ap.character()and not as()then ao.run('lob',{vertical=30})
end end)end function aq.flick()if aq.flickChecking then return false end if ap.
clock()<(aq.flickReady or 0)or ao.busy or ao.bicycle or ao.chain or aq.combo or
as()or ap.busy()then return false end aq.flickChecking=true local az=ap.
character()local aA=ar local aB,aC=pcall(function()return an:Guard()end)aq.
flickChecking=false if aA~=ar or not al.active or az~=ap.character()then return
false end if not aB or not aC then aq.status='Validate your ZeroH key'return
false end local aD=ap.context()if not aD or not aD.owns or not aD.outfield then
aq.status='Get possession as an outfield player'return false end if ao.busy or
ao.bicycle or ao.chain or aq.combo or ap.busy()or as()then aq.status=
'Wait for the current move'return false end if ap.clock()<(aq.flickReady or 0)
then return false end local aE=ap.moveInput()local aF=math.abs(aE.X)>math.abs(aE
.Y)and(aE.X<0 and'Left'or'Right')or(aE.Y<0 and'Down'or'Up')local aG,aH=pcall(ap.
flick,aF,aD.speed)aq.flickReady=ap.clock()+0.45 aq.status=aG and aH and(
'Native '..aH)or'Move is not ready; keep possession'return aG and aH~=nil end
local function az(aA,aB)if aq.combo or aq.starting then aq.cancel(
'Aerial combo stopped')return true end if aB and(ao.busy or ao.chain or ao.
bicycle)then aq.status='Finish or stop your current setup first'return false end
if as()then aq.status='Game controls paused'return false end aq.cancel(
'Starting aerial setup')aq.starting=true aq.manualAerial=aB al.
manualAerialActive=aB al.extraActive=aB local aC=ar local aD,aE=pcall(ao.run,aA)
if aC~=ar or not al.active then return false end aq.starting=false if not aD or
not aE then ay(ao.status or'Aerial setup unavailable')return false end ao.
comboHandoff=true al.extraActive=true aq.combo=true aq.struck=false aq.attempts=
0 aq.manualAerial=aB al.manualAerialActive=aB au=ap.character()av=ap.clock()+5
ax=0 aq.status=aB and'Setup started: choose Header or Volley'or
'Rainbow: waiting for the released ball'return true end function aq.startCombo()
return az('rainbow',false)end function aq.startAerial()if aq.manualAerial and aq
.combo then aq.cancel('Aerial combo stopped')return true end if not am.
aerialCombos then aq.status='Turn on aerial combinations'return false end return
az(am.aerialSetup=='Rainbow'and'rainbow'or'lob',true)end function aq.
chooseAerial(aA)if aA~='Header'and aA~='Volley'then return false end if not(aq.
combo or aq.starting)or not aq.manualAerial or aq.aerialChoice or aw or aq.
planning then return false end if as()or not an:IsAllowed()then aq.cancel(
'Aerial choice interrupted')return false end aq.aerialChoice={manual=true,finish
=aA,curveMode=am.aerialCurveMode or'Auto',strength=am.aerialCurveStrength or 55}
aq.status=aA..' selected: waiting for a legal airborne contact'return true end
function aq.aerialFeedback()local aA=aq.aerialChoice local aB=aq.status..
'\n\nSetup  '..(am.aerialSetup or'Lob')..'\nFinish  '..(aA and aA.finish or
'Your choice')..'\nCurve  '..(aA and aA.curveMode or am.aerialCurveMode or'Auto'
)..'\nStrength  '..tostring(aA and aA.strength or am.aerialCurveStrength or 55)
..'\n\nChoose one finish. Your normal movement stays in control.'if al.binding
then aB..='\n\n'..(al.cycleStatus or'Press a unique shortcut. Escape cancels.')
end return aB end function aq.afterStrike(aA,aB,aC,aD,aE)if aq.combo and aw and
aw.family.name==aD and(not ap.matchesStrike or ap.matchesStrike(aw,aA,aE))then
aq.struck=true aq.completed=(aq.completed or 0)+1 ao.cancel(
'Aerial finish released')aw=nil ay('Aerial finish released: '..aD)end end
function aq.tick()if not al.active then aq.cancel('Controls unloaded')return end
if as()then if aq.combo or aq.starting or at then aq.cancel(
'Game controls paused')end return end if at then if at.actor~=ap.character()or
as()or not an:IsAllowed()then at=nil elseif not at.fired and ap.clock()-at.at>=
0.28 then at.fired=true local aA=ar local aB=at.actor ap.spawn(function()if aA==
ar and al.active and aB==ap.character()and not as()then ao.run('lob',{vertical=
42})end end)end end if not aq.combo then if am.airRecovery and ao.chain and not
ao.busy and ap.clock()>=(aq.recoveryReady or 0)then aq.recoveryReady=ap.clock()+
0.2 local aA=ap.context()if aA and aA.ownFree and aA.outfield and ap.
needsRecovery(aA)then ap.recover()end end return end if aq.manualAerial and not
am.aerialCombos then aq.cancel('Aerial combinations disabled')return end if not
an:IsAllowed()or ap.character()~=au or al.cycling or as()then aq.cancel(
'Rainbow combo interrupted')return end local aA=ap.context()if not aA or not aA.
outfield or aA.enemyOwned then aq.cancel('Rainbow combo lost possession')return
end if ap.clock()>av then aq.cancel(
'No reachable finish; move under your ball and retry')return end if aq.
manualAerial and not aq.aerialChoice then return end if aw and ap.serverTime()>
aw.plan.t+0.45 then ap.cancelContact(aw)aw=nil al.pendingTrickPlan=nil al.
pendingBicycleAim=nil if aq.attempts>=3 then aq.cancel(
'Finish missed; press again with your nearby ball')return end ax=ap.clock()+0.12
aq.status='Contact missed; finding a fresh finish'end if aw or aq.planning or ao
.busy or not aA.ownFree or ap.clock()<ax or ap.readyFinish and not ap.
readyFinish()then return end aq.planning=true local aB=ar ax=ap.clock()+0.12
local aC=aq.aerialChoice ap.spawn(function()local aD,aE=pcall(ap.planFinish,aC)
if aB~=ar or not aq.combo or not al.active then return end aq.planning=false if
not aD or not aE then aq.status='Waiting for a reachable '..(aC and aC.finish or
am.finishChoice or'Auto')..' finish'return end if aC and not ap.
matchesAerialFamily(aC.finish,aE.family)then aq.status=
'Waiting for the selected '..aC.finish..' contact'return end local aF=ap.
context()if not an:IsAllowed()or ap.character()~=au or as()or not aF or not aF.
outfield or not aF.ownFree or aF.enemyOwned then aq.cancel(
'Rainbow combo interrupted')return end if aE.plan.t-ap.serverTime()<0.16 then aq
.status='Contact moved; finding a fresh finish'return end aw=aE aq.attempts+=1
aq.status='Aerial finish: '..aE.family.label local aG,aH=pcall(ap.beginContact,
aE)if not aG or aH==false then aq.cancel(
'Finish unavailable; retry with your nearby ball')end end)end function aq.
cleanup()aq.cancel('Controls unloaded')end return aq end end)()local am=(
function()local am={}function am.curves(an,ao,ap)ap=type(ap)=='number'and ap==ap
and ap or 0 local aq=math.clamp(ap-5,0,70)ao=tonumber(ao)or 55 if ao~=ao or ao==
math.huge or ao==-math.huge then ao=55 end local ar=math.clamp(ao,0,aq)if an==
'Straight'or ar==0 then return{0}end if an=='Left'then return{ar}end if an==
'Right'then return{-ar}end return{0,ar,-ar,ar*0.5,-ar*0.5}end function am.
matches(an,ao)if type(ao)~='table'then return false end if an=='Volley'then
return ao.name=='Volley'or ao.name=='SideVolley'end if an=='Header'then return
ao.header==true and ao.bicycle~=true end return false end return am end)()local
an=(function()return function(an,ao,ap)local aq=game:GetService('Players')local
ar=game:GetService('RunService')local as=game:GetService('UserInputService')
local at=game:GetService('CollectionService')local au=aq.LocalPlayer local av=
game.ReplicatedStorage.Shared.Game local aw=au.PlayerScripts.Client.Game local
ax=require(aw.MannequinClient)local ay=require(aw.BallView)local az=require(aw.
DribbleClient)local aA=require(av.KeeperRules)local aB=require(av.GoalLine)local
aC=require(av.Kick)local aD=require(av.SkillMoves)local aE=require(aw.SkillMoves
.Playback)local aF=require(av.MannequinAnimation.PokeLegs)local aG=require(av.
KeeperDives)local aH=require(aw.GameCamera)local aI={keeperStatus='Off',
dribbleStatus='Off',dives=0,moves=0}local aJ,aK,aL,aM,aN,aO local aP,aQ=0,0
local aR local aS=setmetatable({},{__mode='k'})local aT=setmetatable({},{__mode=
'k'})local aU,aV=0,0 local aW=0 local aX='ZeroH Soccer keeper movement'local 
function aY(aZ)return Vector3.new(aZ.X,0,aZ.Z)end local function aZ(a_)return a_
and(a_:FindFirstChild('Root')or a_.PrimaryPart)end local function a_(a0,a1)local
a2=a0 and a0:GetAttribute('DribbleId')return a1 and type(a2)=='number'and a2~=0
and a1:GetAttribute('Possessor')==a2 or false end local function a0()local a1=au
.PlayerScripts:FindFirstChild('Mannequin')local a2=a1 and a1:FindFirstChild(
'Move')if a2 then local a3,a4=pcall(function()return a2:GetState()end)if a3 and
typeof(a4)=='Vector2'and a4.Magnitude>0.12 then return true end end return as:
GetFocusedTextBox()~=nil end local function a1(a2,a3)for a4,a5 in pairs(debug.
getupvalues(a2))do if type(a5)=='function'and debug.info(a5,'n')==a3 then return
a5 end end end local function a2(a3,a4,a5)if a3=='Jump'then return ax.
keeperJump()end local a6=a1(ax.keeperDiveTo,'stickDive')local a7=a6 and a1(a6,
'keeperKeyDive')if not a7 then return false end for a8,a9 in pairs(debug.
getupvalues(a7))do if type(a9)=='function'then return a9(a3,a4,a5)end end return
false end function aI.canRejoin(a3,a4)local a5=workspace:FindFirstChild('Lobby')
local a6=au.Character local a7=a5 and a5:GetAttribute(a3)local a8=a5 and a5:
GetAttribute(a3=='Red'and'Blue'or'Red')local a9=a5 and a5:GetAttribute('TeamCap'
)return ac.canRejoin({known=type(a7)=='number'and type(a8)=='number',count=a7,
otherCount=a8,capacity=type(a9)=='number'and a9 or nil,even=a5 and a5:
GetAttribute('TeamsEven')==true,gap=math.max(1,tonumber(a5 and a5:GetAttribute(
'TeamsEvenGap'))or 1),inMatch=a6 and a6:GetAttribute('Team')==a3,keeper=a4,
keeperJoin=a5 and a5:GetAttribute('TeamsKeeperJoin')==true,keeperTaken=a5 and a5
:GetAttribute(a3..'Keeper')==true,alreadyKeeper=a6 and a6:GetAttribute('Role')==
'Goalkeeper'})end local function a3(a4)local a5=aA.ownSide(a4:GetAttribute(
'Team'))if not a5 then return end for a6,a7 in ipairs(aB.goals())do if a7.side==
a5 then return a7 end end end local function a4(a5,a6,a7)for a8=2,a5.n do local
a9,ba=a5.pos[a8-1],a5.pos[a8]if(a9.X-a6)*a7<=0 and(ba.X-a6)*a7>0 then local bb=(
a6-a9.X)/(ba.X-a9.X)return a9:Lerp(ba,bb),(a8-2+bb)*aC.Flight.STEP end end end
local function a5()aJ=nil if not ao.autoKeeper then aU=0 aI.keeperStatus='Off'
return end local a6=au.Character local a7=aZ(a6)if not a7 or a6:GetAttribute(
'Role')~='Goalkeeper'then aI.keeperStatus='Join as goalkeeper'return end local
a8=ay.getBall()local a9=a3(a6)if not a8 or not a9 then aI.keeperStatus=
'Waiting for the pitch'return end if a_(a6,a8)or ax.keeperBusy()then aI.
keeperStatus='Holding the ball'return end local ba=a0()local bb=ax.getAnimator(
a6)if a6:GetAttribute('BodyState')~='Animated'or not bb or(bb.body and bb.body.
active)then aI.keeperStatus='Recovering'return end local bc,bd=ay.freeState()if
typeof(bc)~='Vector3'then bc=a8.Position end bd=typeof(bd)=='Vector3'and bd or
Vector3.zero local be=ay.groundBallY(bc)-0.84 local bf=math.clamp(math.abs(bc.X-
a9.lineX)*0.055,4,9)local bg=a9.lineX-a9.side*bf local bh=math.max(5,math.abs(bc
.X-a9.lineX))local bi=a9.z+math.clamp((bc.Z-a9.z)*bf/bh,-a9.halfWidth*0.78,a9.
halfWidth*0.78)local bj=aY(bc-a7.Position).Magnitude if bj<=6.5 and bc.Y-be<3
and os.clock()>=aQ and ax.keeperReady()then local bk=a8:GetAttribute('Possessor'
)local bl=false for bn,bo in ipairs(at:GetTagged('MannequinCharacter'))do if
type(bk)=='number'and bk~=0 and bo:GetAttribute('DribbleId')==bk and bo:
GetAttribute('Team')~=a6:GetAttribute('Team')and bo:GetAttribute('Role')~=
'Goalkeeper'then bl=true break end end if an.active and ao.autoKeeper and ac.
smother({ready=true,opponent=bl,distance=bj,height=bc.Y-be,cooling=false})and
type(ax.smother)=='function'then local bn=aY(bc-a7.Position)if bn.Magnitude>0.05
then ax.smother(a6,bn.Unit)aQ=os.clock()+0.2 if bb.body and bb.body.active then
aI.dives+=1 aQ=os.clock()+0.75 aI.keeperStatus='Close-range smother'return end
end end end local bk,bl,bn local bo=ay.freeSim()local bp=a8:GetAttribute(
'Possessor')==0 and bo~=nil if bp and bd.X*a9.side>2 then bn=aC.Flight.simulate(
bo.pos,bo.vel,bo.spin,0,aC.Flight.params(a8),ay.groundBallY(bc),2)local bq=a4(bn
,a9.lineX,a9.side)if bq and math.abs(bq.Z-a9.z)<a9.halfWidth+0.84 and bq.Y-be<a9
.height+0.84 then bk,bl=a4(bn,bg,a9.side)if not bk then bk,bl=a4(bn,a7.Position.
X,a9.side)end if not bk then bk,bl=a4(bn,a9.lineX,a9.side)end end end if bk then
bi=math.clamp(bk.Z,a9.z-a9.halfWidth+1,a9.z+a9.halfWidth-1)end aJ=Vector3.new(bg
,a7.Position.Y,bi)aK=os.clock()aI.target=aJ aI.predictedPoint=bk aI.flightTime=
bl if ba then aJ=nil end local bq=bk and bk.Y-be or 0 local br=bk and bk.Z-a7.
Position.Z or 0 local bs=bq<2.8 and'Low'or bq>6.5 and'High'or'Mid'local bt=aG.
track(bs)local bu=math.clamp(bt and bt.touch or 0.45,0.25,0.8)if math.abs(br)<3
then bu=math.min(bu,0.28)end local bv=a8:GetAttribute('KickFlight')local bw,bx=
ac.keeper({ready=ax.keeperReady(),manual=false,busy=os.clock()<aQ or(bv~=nil and
bv==aR),ownsBall=false,threat=bk~=nil,time=bl or 0,lead=bu,lateral=br,height=bq}
)aI.keeperStatus=ba and not bk and'Manual position; automatic saves ready'or bx
if not bw or not an.active or not ao.autoKeeper or not ap:IsAllowed()then return
end local by=aY(bk-a7.Position)local bz=Vector3.new(-a9.side,0,0)if by.Magnitude
<0.1 then by=bz end local bA=bb.body and bb.body.active local bB=a2(bw,by.Unit,
bz)local bC=bB==true or(not bA and bb.body and bb.body.active)if bC then aI.
dives+=1 aR=bv aQ=os.clock()+0.75 aI.keeperStatus=bw..' save attempt'aJ=nil else
aQ=os.clock()+0.2 end end local function a6(a7)local a8={}local a9=a7:
GetAttribute('Team')for ba,bb in ipairs(at:GetTagged('MannequinCharacter'))do
local bc=aZ(bb)if bb~=a7 and bc and bb:GetAttribute('Team')and bb:GetAttribute(
'Team')~=a9 then local bd=os.clock()local be=aT[bc]local bf=aY(bc.
AssemblyLinearVelocity)if be and bd-be.at>=0.08 then local bg=aY(bc.Position-be.
position)/(bd-be.at)if bg.Magnitude>40 then bg=bg.Unit*40 end if bf.Magnitude<1
then bf=bg end end aT[bc]={at=bd,position=bc.Position}table.insert(a8,{model=bb,
root=bc,velocity=bf})end end return a8 end local function a7(a8,a9,ba,bb)local
bc,bd=aD.forGesture(a9,ba>aD.SPRINT_SPEED)bc=bc and aD.forSpeed(bc,ba)if bc and
aH.isLocked()then bc=aD.forLock(bc)end local be=bc and aD.track(bc)if not be
then return 0 end local bf=aD.side(be,bd)local bg=aD.rootAt(be,bf,0)local bh=20
local bi=a8.Position local bj=ay.getBall()local bk=bj and bj.Position local bl=
workspace:FindFirstChild('Field_Roblox')local bn=bl and bl:FindFirstChild(
'FieldLines')local bo=RaycastParams.new()bo.FilterType=Enum.RaycastFilterType.
Exclude local bp={au.Character}for bq,br in ipairs(bb)do table.insert(bp,br.
model)end if bj then table.insert(bp,bj)end bo.FilterDescendantsInstances=bp for
bq,br in ipairs({0.18,0.3,0.45,0.6})do local bs=aD.rootAt(be,bf,math.min(br,be.
duration))-bg local bt=a8.CFrame:VectorToWorldSpace(bs)local bu=bi+bt if bn and
bn:IsA('BasePart')then local bv=bn.CFrame:PointToObjectSpace(bu)if math.abs(bv.X
)>bn.Size.X*0.5-2 or math.abs(bv.Z)>bn.Size.Z*0.5-2 then return 0 end end if bt.
Magnitude>0.3 and workspace:Raycast(bi,bt,bo)then return 0 end for bv,bw in
ipairs(bb)do bh=math.min(bh,aY(bu-(bw.root.Position+bw.velocity*br)).Magnitude)
end end if bk and typeof(bf.ballIn)=='Vector3'then for bq,br in ipairs(bf.
touches or{})do local bs=br.t if type(bs)=='number'and bs>0 and bs<=0.7 and
typeof(br.at)=='Vector3'then local bt=bk+a8.CFrame:VectorToWorldSpace(br.at-bf.
ballIn)local bu=bi+a8.CFrame:VectorToWorldSpace(aD.rootAt(be,bf,bs)-bg)local bv=
bt.Y-(ay.groundBallY(bt)-0.84)for bw,bx in ipairs(bb)do local by=bx.root.
Position+bx.velocity*bs bh=math.min(bh,ac.escapeClearance(aY(bu-by).Magnitude,
aY(bt-by).Magnitude,bv,aF.MAX_HEIGHT))end end end end return bh end local 
function a8()if not ao.autoDribble then aV=0 aI.dribbleStatus='Off'return end if
an.selfSetup and an.selfSetup.blocksFinishes()then aI.dribbleStatus=
'Self setup in progress'return end local a9=au.Character local ba=aZ(a9)local bb
=ay.getBall()if not ba or not a_(a9,bb)or a9:GetAttribute('Role')=='Goalkeeper'
then aI.dribbleStatus='Waiting for possession'return end aI.possessionSamples=(
aI.possessionSamples or 0)+1 if aE.busy()or os.clock()<aP or as:
IsMouseButtonPressed(Enum.UserInputType.MouseButton1)then aI.dribbleStatus=
'Letting the current action finish'return end local bc=ax.getAnimator(a9)if not
bc or a9:GetAttribute('BodyState')~='Animated'or not az.kickState()then return
end local bd=aY(ba.AssemblyLinearVelocity).Magnitude aI.speed=bd if bd<aD.
MIN_SPEED then aI.dribbleStatus='Move with the ball to evade'return end local be
=a6(a9)aI.nearestOpponent=nil local bf,bg for bh,bi in ipairs(be)do local bj=aY(
bi.root.Position-bb.Position)local bk=bi.velocity-aY(ba.AssemblyLinearVelocity)
local bl=bj.Magnitude local bn=bl>0.01 and-bj.Unit:Dot(bk)or 0 local bo=bk.
Magnitude>0.1 and math.clamp(-bj:Dot(bk)/bk:Dot(bk),0,0.9)or 0.9 local bp=(bj+bk
*bo).Magnitude local bq=ax.getAnimator(bi.model)local br=bi.model:GetAttribute(
'BodyState')local bs=br=='Slide'or br=='Sliding'or(bq and bq.body and bq.body.
active and bq.body.mode=='Slide')local bt=bq and aF.active(bq)if bt then bo=0.14
bp=(bj+bk*bo).Magnitude end if not aI.nearestOpponent or bl<aI.nearestOpponent.
distance then aI.nearestOpponent={distance=bl,closing=bn,time=bo,miss=bp}end
local bu,bv,bw=ac.dribbleThreat({sliding=bs,poking=bt,closing=bn,distance=bl,
time=bo,miss=bp})if bu and(not aS[bi.model]or os.clock()-aS[bi.model]>2)and(not
bg or bo<bg)then bf=bi bg=bo bf.miss=bp bf.sliding=bs bf.maxMiss=bw bf.horizon=
bv end end if not bf then aI.dribbleStatus='No approaching tackle'return end aI.
threatsSeen=(aI.threatsSeen or 0)+1 local bh={}for bi,bj in ipairs({'Left',
'Right'})do local bk for bl,bn in ipairs({'Flick','Hold','Elastico'})do local bo
={kind=bn,dir=bj}local bp=a7(ba,bo,bd,be)if not bk or bp>bk.score then bk={
gesture=bo,score=bp}end end bh[bj]=bk end local bi,bj=bh.Left.score,bh.Right.
score aI.lastEscape={left=bi,right=bj,time=bg,sliding=bf.sliding}local bk,bl=ac.
dribble({ownsBall=true,ready=true,busy=false,cooling=false,threat=true,time=bg,
miss=bf.miss,maxMiss=bf.maxMiss,horizon=bf.horizon,left=bi,right=bj,sliding=bf.
sliding})aI.dribbleStatus=bl if not bk or not an.active or not ao.autoDribble or
not ap:IsAllowed()then return end bk=bh[bk.dir].gesture local bn=aE.request(bk,
bd)aP=os.clock()+0.4 if bn then aI.moves+=1 aS[bf.model]=os.clock()aP=os.clock()
+1.1 aI.dribbleStatus=bl..' / '..bn end end function aI.step()if not an.active
or not ap:IsAllowed()or an.cycling or as:GetFocusedTextBox()then aJ=nil return
end if an.controlsReady and not an.controlsReady()then aJ=nil aI.dribbleStatus=
'Game controls paused'return end local a9=type(getthreadidentity)=='function'and
getthreadidentity()or nil if a9 and type(setthreadidentity)=='function'then
setthreadidentity(2)end if aV<3 or not ao.autoDribble then local ba,bb=pcall(a8)
if not ba then aV+=1 an.lastAutomationError=tostring(bb)aI.dribbleStatus=
'Dribble paused; toggle off and on to retry'end end if a9 and type(
setthreadidentity)=='function'then setthreadidentity(a9)end end function aI.
fastStep(a9)aW+=a9 if aW<0.04 then return end aW=0 if not an.active or not ap:
IsAllowed()or an.cycling or as:GetFocusedTextBox()then aJ=nil return end if an.
controlsReady and not an.controlsReady()then aJ=nil aI.keeperStatus=
'Game controls paused'return end if aU>=3 and ao.autoKeeper then return end
local ba=type(getthreadidentity)=='function'and getthreadidentity()or nil if ba
and type(setthreadidentity)=='function'then setthreadidentity(2)end local bb,bc=
pcall(a5)if ba and type(setthreadidentity)=='function'then setthreadidentity(ba)
end if not bb then aU+=1 aJ=nil an.lastAutomationError=tostring(bc)aI.
keeperStatus='Keeper paused; toggle off and on to retry'end end local function 
a9()local ba,bb,bc,bd=aL,aM,aN,aO aL,aM,aN,aO=nil,nil,nil,nil if ba and ba.
Parent then pcall(function()if ba.MovingDirection==bb then ba.MovingDirection=
Vector3.zero end end)pcall(function()if bc and ba.FacingDirection==bc then ba.
FacingDirection=bd end end)end end function aI.releaseControls()aJ=nil a9()end
ar:BindToRenderStep(aX,Enum.RenderPriority.Input.Value+7,function()if not aJ or
not ao.autoKeeper or not an.active or os.clock()-(aK or 0)>0.3 or a0()or not ap:
IsAllowed()or an.controlsReady and not an.controlsReady()then a9()return end
local ba=au.Character local bb=aZ(ba)local bc=ba and ba:FindFirstChild(
'ControllerManager')if not bb or not bc or ba:GetAttribute('Role')~='Goalkeeper'
or ba:GetAttribute('BodyState')~='Animated'then a9()return end local bd=aY(aJ-bb
.Position)local be=bd.Magnitude>0.65 and bd.Unit*math.clamp(bd.Magnitude/3,0.2,1
)or Vector3.zero if ax.limitMove then be=ax.limitMove(ba,be)end local bf=aA.
ownSide(ba:GetAttribute('Team'))if aL~=bc then a9()aO=bc.FacingDirection end aN=
Vector3.new(-bf,0,0)bc.MovingDirection=be bc.FacingDirection=aN aL,aM=bc,be end)
function aI.feedback(ba)if ba=='Keeper'then return string.format(
[[%s

Save attempts  %d

Manual movement controls positioning; saves stay automatic.

Recovery stays native.]]
,aI.keeperStatus,aI.dives)end return string.format(
[[%s

Evasive moves  %d

One response per threat; native skill recovery.

Z/C: side chop
X: cutback (sprint: knock-on)
XX: rainbow]]
,aI.dribbleStatus,aI.moves)end function aI.cleanup()aJ=nil ar:
UnbindFromRenderStep(aX)a9()end return aI end end)()assert(game.GameId==
10770730129,'Join the real Ragdoll Soccer first.')local ao=game:GetService(
'Players')local ap=game:GetService('UserInputService')local aq=game:GetService(
'RunService')local ar=game:GetService('GuiService')local as=ao.LocalPlayer local
at=game:GetService('ReplicatedStorage'):WaitForChild('Shared')local au=at:
WaitForChild('Game')local av=as.PlayerScripts:WaitForChild('Client'):
WaitForChild('Game')local aw=av:WaitForChild('KickClient')local ax=require(au.
Kick)local ay=require(au.Dribble).Rules.BALL_RADIUS local az=require(au.Dribble)
.Rules local aA=require(au.MannequinAnimation.PokeLegs)local aB=require(av.
MannequinClient)local aC=game:GetService('CollectionService')local aD=require(at
.Net)local aE=require(au.MatchLink)local aF=require(av.BallView)local aG=
require(av.DribbleClient)local aH pcall(function()aH=require(av.Settings)end)
local aI=require(au.Dribble).BallPath local aJ=getgenv()if aJ.
ZeroHRealSoccerControl then aJ.ZeroHRealSoccerControl.cleanup()end local aK={
active=true,status='Ready',candidates=0,assisted=0,cycleStatus='Ready'}aK.
skillsRevision='2026-12-07-native-render-preview-59'aJ.ZeroHRealSoccerControl=aK
local aL={}function aK.controlsReady()local aM=as.PlayerScripts:FindFirstChild(
'Mannequin')local aN=aM and aM:FindFirstChild('Move')return aM~=nil and aN~=nil
and(not aM:IsA('InputContext')or aM.Enabled)and aN.Enabled and not ar.MenuIsOpen
and ap:GetFocusedTextBox()==nil end local aM=ai(workspace,aC,task)local aN=0
local aO local aP local aQ local aR,aS local aT,aU,aV local aW=af.new(os.clock,
128)local aX=ag.new(os.clock,task.wait,0.001)aK.shotBudget=aX local aY={}local
aZ local a_=Random.new()local a0=ae.new(function()return a_:NextNumber()end)
local function a1()aN+=1 aT=nil aU=nil table.clear(aY)aX:invalidate()end
function aK.setLegitMode(a2)aa.legitMode=a2==true a0:clear()a1()aK.lastPlan=nil
aK.status=a2 and'Legit mode: mouse-guided, keeper-aware shot variety'or
'Optimal scoring mode ready'end local function a2(a3,a4)if a3.preview then aK.
previewPlan=a3 end a3.complete=a4==true aY[#aY+1]=a3 if#aY>12 then table.remove(
aY,1)end end local a3={}local a4,a5=nil,0 local a6,a7=0,nil local a8,a9,ba local
bb=false local bc=setmetatable({},{__mode='k'})local function bd(be)local bf=os.
clock()local bg=bc[be]if not bg then bg={at=bf,position=be.Position,velocity=be.
AssemblyLinearVelocity}bc[be]=bg elseif bf-bg.at>=0.08 then local bh=(be.
Position-bg.position)/(bf-bg.at)if bh.Magnitude>40 then bh=bh.Unit*40 end bg.
position=be.Position bg.at=bf bg.velocity=bg.velocity:Lerp(bh,0.65)end local bh=
be.AssemblyLinearVelocity return bh.Magnitude>1 and bh or bg.velocity end local 
function be(bf)for bg,bh in ipairs(filtergc('function',{Name=bf},false))do local
bi,bj=pcall(getfenv,bh)if bi and bj.script==aw then return bh end end end
assert(type(hookfunction)=='function'and type(filtergc)=='function',
'This executor cannot bind the shot assist.')local bf=aJ.ZeroHRealSoccerHooks
local bg=bf and bf.clientScript==aw and bf.target or assert(be('aimNow'),
"Waiting for the game's aiming controls.")local bh=assert(be('attackedMouths'),
"Waiting for the game's goal geometry.")if not bf or bf.target~=bg then bf={
target=bg,clientScript=aw}aJ.ZeroHRealSoccerHooks=bf bf.aim=hookfunction(bg,
function(...)local bi=bf.aim(...)local bj=bf.handler if bj and bj.active then
local bk,bl=pcall(bj.aim,bi,...)if bk and bl then return bl end end return bi
end)bf.solve=hookfunction(ax.Strike.solve,function(bi)local bj=bf.handler if bj
and bj.active then local bk,bl=pcall(bj.solve,bi)if bk and bl then return bl end
end return bf.solve(bi)end)end bf.handler=aK function aK.shouldSuppressPreview()
return aK.active and aa.silentGoal and(aK.previewIntent or aK.lastIntent)==
'Shoot'and a:IsAllowed()and aK.inShootingRange and aK.inShootingRange()end local
bi=av:FindFirstChild('KickPreview')if bi then local bj=require(bi)if type(bj.due
)=='function'and type(bj.hide)=='function'and type(bj.show)=='function'then
local bk=bf.previewGate or{hidden=false}bf.previewGate=bk if bk.revision~=56
then local bl=hookfunction(bj.due,function(...)local bl=bf.handler if bl and bl.
shouldSuppressPreview and bl.shouldSuppressPreview()then if not bk.hidden then
bj.hide()bk.hidden=true end local bn=os.clock()if bl.wantsNativeTrajectory and
bl.wantsNativeTrajectory()and bn>=(bk.next or 0)then bk.next=bn+0.05 bl.
nativePreviewThread=coroutine.running()bl.nativePreviewAt=bn return true end
return false end bk.hidden=false return bk.original(...)end)bk.original=bk.
original or bl local bn=hookfunction(bj.show,function(...)local bn=bf.handler if
bn and bn.nativePreviewThread==coroutine.running()then bn.nativePreviewThread=
nil return end return bk.showOriginal(...)end)bk.showOriginal=bk.showOriginal or
bn bk.revision=56 end if not bk.traceOriginal then pcall(function()for bl,bn in
pairs(debug.getupvalues(bk.showOriginal))do if type(bn)=='function'and debug.
info(bn,'n')=='setStrike'then for bo,bp in pairs(debug.getupvalues(bn))do if
type(bp)=='function'and debug.info(bp,'n')=='trace'then bk.traceOriginal=
hookfunction(bp,function(bq,...)local br=bf.handler if br and br.active and br.
nativeRenderPacket==bq then return br.nativeRenderPoints,nil end return bk.
traceOriginal(bq,...)end)break end end end end end)end if bk.traceOriginal then
aZ=ah.native({hide=bj.hide,show=function(bl,bn)aK.nativeRenderPacket=bl aK.
nativeRenderPoints=bn local bo,bp=pcall(bk.showOriginal,bl)aK.nativeRenderPacket
=nil aK.nativeRenderPoints=nil if not bo then error(bp)end end})end end end aZ=
aZ or ah.new(workspace,Color3.fromRGB(192,174,255))aK.trajectoryPreview=aZ if
not bf.flightBudget then local bj={}bj.original=hookfunction(ax.Flight.simulate,
function(...)local bk=bf.handler if bk and bk.active and bk.shotBudget then bk.
shotBudget:checkpoint()end return bj.original(...)end)bf.flightBudget=bj end if
not bf.press then bf.releaseTarget=assert(be('release'),
"Waiting for the game's charging controls.")bf.pressTarget=assert(be('press'),
"Waiting for the game's shooting controls.")bf.press=hookfunction(bf.pressTarget
,function(bj,...)local bk=table.pack(bf.press(bj,...))local bl=bf.handler if bl
and bl.active then pcall(bl.fullCharge,bj)end return table.unpack(bk,1,bk.n)end)
end if not bf.releaseOriginal then bf.releaseOriginal=hookfunction(bf.
releaseTarget,function(...)local bj=bf.handler if bj and bj.active and bj.
enforceFullCharge then pcall(bj.enforceFullCharge)end return bf.releaseOriginal(
...)end)end function aK.fullCharge(bj)aK.nativeTrajectoryParameters=nil aK.
nativeTrajectoryAt=nil aK.previewPlan=nil aZ.hide()aK.previewIntent=bj aK.
previewHeld=bj=='Shoot'aK.previewUntil=nil aK.previewShot=nil aK.
releasedPreviewPlan=nil aK.releasedPreviewAt=nil aK.committedPreviewPlan=nil aK.
committedPreviewAt=nil if bj=='Shoot'and aK.beginLegitShot then aK.
beginLegitShot()end if bj=='Shoot'or bj=='Lob'then aK.pendingBicycleAim=nil aK.
pendingTrickPlan=nil if aQ then aQ.cancel('Manual shot')end if aP and(aP.chain
or aP.bicycle or aP.busy)then aP.cancel('Manual action: setup stopped')end end
if bj=='Shoot'then aK.chargingUntil=os.clock()+2 end if bj=='Shoot'then if aK.
updateTrajectory then aK.updateTrajectory()end return aK.enforceFullCharge()end
end function aK.enforceFullCharge()if not aa.silentGoal or not a:IsAllowed()or
not aK.inShootingRange or not aK.inShootingRange()then return end for bj,bk in
pairs(debug.getupvalues(bf.releaseOriginal or bf.releaseTarget))do if type(bk)==
'table'and bk.intent=='Shoot'and type(bk.since)=='number'then local bl=os.clock(
)if bk.since>bl-ax.Rules.Charge.FullTime then bk.since=bl-ax.Rules.Charge.
FullTime-0.01 aK.fullPowerShots=(aK.fullPowerShots or 0)+1 end return true end
end end local function bj()local bk=as.Character local bl=bk and bk:
GetAttribute('Team')return(bl=='Red'or bl=='Blue')and bl or nil end local 
function bk(bl)local bn=as.Character if not bn or not bj()then return nil end
local bo,bp for bq,br in ipairs(bh(bn))do local bs=(Vector3.new(br.x,bl.Y,br.z)-
bl).Magnitude if bs>3 and bs<=aa.shotRange and(not bp or bs<bp)then bo,bp=br,bs
end end return bo end function aK.inShootingRange()local bl=as.Character local
bn=bl and(bl:FindFirstChild('Root')or bl:FindFirstChild('HumanoidRootPart')or bl
.PrimaryPart)return bn and bk(bn.Position)~=nil or false end function aK.
legitActive(bl)local bn=aa.legitMode and bk(bl)return bn and ae.inZone(true,(
Vector3.new(bn.x,bl.Y,bn.z)-bl).Magnitude,aa.shotRange)or false end local bl
local function bn()if bl then bl.folder:Destroy()bl=nil end end function aK.
updateRange()local bo=as.Character local bp=bo and(bo:FindFirstChild('Root')or
bo:FindFirstChild('HumanoidRootPart')or bo.PrimaryPart)if not aa.silentGoal or
not aa.showRange or not bj()or not bp then bn()aK.rangeState=nil return end
local bq,br for bs,bt in ipairs(bh(bo))do local bu=(Vector3.new(bt.x,bp.Position
.Y,bt.z)-bp.Position).Magnitude if not br or bu<br then bq,br=bt,bu end end if
not bq then bn()aK.rangeState=nil return end local bs=aa.shotRange local bt=br>3
and br<=bs local bu=ae.inZone(aa.legitMode,br,bs)aK.rangeState={distance=br,
radius=bs,inside=bt,legitRadius=aa.legitMode and bs or nil,legitInside=bu}if not
bl then local bv=Instance.new('Folder')bv.Name='ZeroH shooting range'bv.Parent=
workspace bl={folder=bv,segments={}}for bw=1,72 do local bx=Instance.new('Part')
bx.Name='Range boundary'bx.Anchored=true bx.CanCollide=false bx.CanTouch=false
bx.CanQuery=false bx.CastShadow=false bx.Material=Enum.Material.Neon bx.
Transparency=0.32 bx.Parent=bv table.insert(bl.segments,bx)end local bw=Instance
.new('Part')bw.Name='Range label'bw.Anchored=true bw.CanCollide=false bw.
CanTouch=false bw.CanQuery=false bw.Transparency=1 bw.Size=Vector3.one bw.Parent
=bv local bx=Instance.new('BillboardGui')bx.Size=UDim2.fromOffset(236,44)bx.
StudsOffset=Vector3.new(0,2.2,0)bx.AlwaysOnTop=true bx.MaxDistance=500 bx.Parent
=bw local by=Instance.new('TextLabel')by.Size=UDim2.fromScale(1,1)by.
BackgroundColor3=Color3.fromRGB(18,19,32)by.BackgroundTransparency=0.16 by.
TextSize=12 by.Font=Enum.Font.GothamMedium by.TextWrapped=true by.Parent=bx
local bz=Instance.new('UICorner')bz.CornerRadius=UDim.new(0,9)bz.Parent=by bl.
marker=bw bl.label=by end local bv=Vector3.new(bq.x,bq.ground+0.12,bq.z)local bw
=aa.legitMode and Color3.fromRGB(192,174,255)or(bt and Color3.fromRGB(130,230,
185)or Color3.fromRGB(192,174,255))if bl.center~=bv or bl.radius~=bs then for bx
,by in ipairs(bl.segments)do local bz=(bx-1)/72*math.pi*2 local bA=bx/72*math.pi
*2 local bB=bv+Vector3.new(math.cos(bz)*bs,0,math.sin(bz)*bs)local bC=bv+Vector3
.new(math.cos(bA)*bs,0,math.sin(bA)*bs)by.Size=Vector3.new(0.18,0.08,(bC-bB).
Magnitude+0.04)by.CFrame=CFrame.lookAt((bB+bC)*0.5,bC)end bl.center=bv bl.radius
=bs end if bl.color~=bw then for bx,by in ipairs(bl.segments)do by.Color=bw end
bl.label.TextColor3=bw bl.color=bw end local bx=Vector3.new(bp.Position.X-bv.X,0
,bp.Position.Z-bv.Z)if bx.Magnitude>0.01 then bl.marker.Position=bv+bx.Unit*bs
end bl.label.Text=string.format('%s  /  %d studs\n%s',bt and'IN SHOOTING RANGE'
or'SHOOTING RANGE',bs,bt and'Instant full power ready'or string.format(
'%.0f studs outside',math.max(0,br-bs)))if aa.legitMode then bl.label.Text=
string.format('LEGIT SHOOTING RANGE  /  %d studs\n%s',bs,bu and
'Mouse-guided / keeper-aware variation'or'Outside shooting range')end end local 
function bo(bp)local bq={}local br={}local bs=bj()for bt,bu in ipairs(ao:
GetPlayers())do local bv=bu.Character local bw=bv and(bv:FindFirstChild('Root')
or bv:FindFirstChild('HumanoidRootPart')or bv.PrimaryPart)if bu~=as and bw and
bv:GetAttribute('Team')and bv:GetAttribute('Team')~=bs then table.insert(bq,bw)
br[bw]=true end end for bt,bu in ipairs(aM:getRoots())do if bu.Parent and not br
[bu]and math.abs(bu.Position.X-bp.x)<35 then table.insert(bq,bu)end end return
bq end local function bp(bq,br,bs)return Vector3.new(bq.x+bq.out*1.2,bq.ground+
bs,bq.z+br*math.max(1,bq.halfWidth-1.5))end function aK.curveDirection()if ap:
GetFocusedTextBox()or ar.MenuIsOpen then return nil end local bq=aH and type(aH.
get)=='function'and aH.get('InvertCurve')==true return ae.direction(ap:
IsKeyDown(Enum.KeyCode.Q),ap:IsKeyDown(Enum.KeyCode.E),bq)end function aK.
legitContext(bq,br)local bs,bt=0,0.55 local bu,bv=pcall(function()return as:
GetMouse().UnitRay end)if bu and bv and math.abs(bv.Direction.X)>0.001 then
local bw=(bq.x-bv.Origin.X)/bv.Direction.X if bw>0 then local bx=bv.Origin+bv.
Direction*bw bs=(bx.Z-bq.z)/math.max(1,bq.halfWidth-1.5)bt=(bx.Y-bq.ground)/math
.max(1,bq.top-bq.ground)end end br=br or(as.Character and as.Character:
FindFirstChild('Root')and as.Character.Root.Position)local bw=br and(Vector3.
new(bq.x,br.Y,bq.z)-br).Magnitude or 100 local bx=a0:context(bs,bt,bw)bx.key..=
':'..tostring(aa.legitCurveStrength or 70)..':'..(aK.curveDirection()or'Auto')
return bx end function aK.beginLegitShot()if not aa.legitMode or not aa.
silentGoal then return end local bq=as.Character and as.Character:
FindFirstChild('Root')local br=bq and bk(bq.Position)if not br or not aK.
legitActive(bq.Position)then return end local bs=a0.profile and a0.profile.id a0
:begin()local bt=aK.legitContext(br)a0:lock()if bs and bs~=bt.profile then a1()
end end local function bq(br)local bs=aa.automatic and 86 or(aa.targetHeight or
72)return math.clamp((br.top-br.ground)*bs/100,2,br.top-br.ground-1.5)end local 
function br(bs,bt)local bu=Vector3.new(bt.X-bs.X,0,bt.Z-bs.Z)if bu.Magnitude<
0.01 then return nil end return{kind='Point',point=bt,dir=bu.Unit,atGoal=true,
distance=bu.Magnitude}end function aK.aim(bs,bt,bu)aK.aimCalls=(aK.aimCalls or 0
)+1 aK.lastIntent=bt if not aa.silentGoal or bt~='Shoot'or typeof(bu)~='Vector3'
then return nil end local bv=bk(bu)if not bv then return nil end local bw=bu.Z>
bv.z and-1 or 1 if aa.automatic or aa.avoidKeeper then local bx,by for bz,bA in
ipairs(bo(bv))do local bB=math.abs(bA.Position.X-bv.x)if not by or bB<by then bx
,by=bA,bB end end if bx and by<35 then bw=bx.Position.Z>bv.z and-1 or 1 end end
local bx=aK.legitActive(bu)and aK.legitContext(bv,bu)local by=bx and bp(bv,bx.
mouseSide,(bv.top-bv.ground)*bx.height)or bp(bv,bw,bq(bv))aK.aimTarget=by local
bz=a3[#a3]if bz and(bz.point-by).Magnitude<0.05 then bz.at=os.clock()else table.
insert(a3,{point=by,at=os.clock()})if#a3>(aa.legitMode and 64 or 8)then table.
remove(a3,1)end end aK.status="Aiming at the opponent's goal"return br(bu,by)end
local function bs(bt,bu,bv)local bw=table.clone(bt)local bx=bt._legitActive if
bx==nil then bx=aK.legitActive(bt.from)end bw._legitActive=bx bw.aim=br(bt.from,
bu)bw.curve=bv bw.straight=true if aa.automatic or bx or aa.precision then bw.
errorScale=0 end return bw end local function bt(bu)return aW:solve(bu,bf.solve)
end local function bu(bv)local bw={}for bx,by in ipairs(bo(bv))do local bz=by.
Parent bw[#bw+1]={position=by.Position,velocity=bd(by),keeper=bz and(bz:
GetAttribute('Role')=='Goalkeeper'or bz:GetAttribute('AIKeeperAct')~=nil or bz:
GetAttribute('Goalkeeper')==true or bz.Name:lower():find('goalie'))}end return
bw end local function bv(bw,bx,by,bz,bA)local bB=ay local bC=by.x+by.out*bB
local C=(bC-bw.from.X)*by.out local D=C>0 and{from=bw.from,dir=Vector3.new(by.
out,0,0),dist=C+0.0001}or nil local E=ax.Flight.simulate(bw.from,bx.vel,bx.spin,
0,bw.P,bw.groundY,4,D)local F,G,H for I=2,E.n do local J,K=E.pos[I-1],E.pos[I]if
(J.X-bC)*by.out<=0 and(K.X-bC)*by.out>0 then local L=(bC-J.X)/(K.X-J.X)F=J:Lerp(
K,L)G=(I-2+L)*ax.Flight.STEP H=I break end end if not F or F.Y<by.ground+bB or F
.Y>by.top-bB or math.abs(F.Z-by.z)>by.halfWidth-bB then return nil end local I=
math.huge local J=ad.tight(by,bw.from)if J then local K=bB+(by.top-by.ground)/
40.8+0.2 for L=2,H do local M=E.pos[L-1]local N=L==H and F or E.pos[L]if math.
min(math.abs(M.X-by.x),math.abs(N.X-by.x))<K or(M.X-by.x)*(N.X-by.x)<=0 then I=
math.min(I,ad.frameMargin(M,N,by,bB))end end if I<0.12 then return nil end end
local K,L=20,20 if bz or aa.automatic or bw._legitActive or aa.avoidKeeper then
for M,N in ipairs(bA or bu(by))do local O,P,Q=N.position,N.velocity,N.keeper
local R=O+P*math.min(G,0.45)if Q and math.abs(O.X-by.x)<40 then local S=Vector3.
new(R.X,math.clamp(F.Y,R.Y-2.8,R.Y+3.2),R.Z)local T=2+math.clamp((G-0.18)*7,0,9)
L=math.min(L,(F-S).Magnitude-T)end K=math.min(K,(F-R).Magnitude)for S=2,math.
min(E.n,math.ceil(G/ax.Flight.STEP)),6 do local T=(S-1)*ax.Flight.STEP local U=O
+P*math.min(T,0.45)local V=E.pos[S]local W=Vector3.new(U.X,math.clamp(V.Y,U.Y-
2.2,U.Y+2.3),U.Z)K=math.min(K,(V-W).Magnitude)if Q and math.abs(V.X-U.X)<35 then
local X=Vector3.new(U.X,math.clamp(V.Y,U.Y-2.8,U.Y+3.2),U.Z)local Y=2+math.
clamp((T-0.18)*7,0,9)L=math.min(L,(V-X).Magnitude-Y)end end end if K<ay+1.25 and
not bz then return nil end end return F,G,K,E,L,I end function aK.evaluate(bw,bx
,by)local bz=aN local bA=bk(bw.from)if not bA or bw.family.header or bw.family.
bicycle or bw.family.dive then return nil end local bB=aK.legitActive(bw.from)
local bC=bB and aK.legitContext(bA,bw.from)if aa.legitMode then bw=table.clone(
bw)bw._legitActive=bB end local C=aa.automatic or bB local D=C and ad.tight(bA,
bw.from)local E=(Vector3.new(bA.x,bw.from.Y,bA.z)-bw.from).Magnitude>=75 local F
=bw.from.Z-bA.z local G=C and math.abs(F)>bA.halfWidth*0.6 local H=F>0 and-1 or
1 local I=math.min(70,ax.Rules.Server.MaxSpin-5)local J=bB and math.clamp(aa.
legitCurveStrength or I,0,I)or C and I or math.clamp(aa.curveStrength,0,I)local
K=(C or aa.autoCurve)and{0,-J*0.5,J*0.5,-J*0.75,J*0.75,-J,J}or{0}local L=C and{
0.86,0.65,0.18}or{(aa.targetHeight or 72)/100}local M={-1,1,0}if D then K={0,-J*
0.25,J*0.25,-J*0.5,J*0.5,-J,J}L={0.86,0.65,0.35}M={H,H*0.75,H*0.35,-H,-H*0.75,0}
end if by then K=(C or aa.autoCurve)and{0,-J*0.5,J*0.5,-J,J}or{0}L={C and 0.86
or L[1]}M={-1,1}if D then K={0,-J*0.5,J*0.5,-J,J}L={0.82,0.5}M={H,H*0.65,-H,0}
end end local N={}if bB then N=ae.points(bC,E,by)K=by and{0,-J,J}or{0,-J*0.35,J*
0.35,-J*0.65,J*0.65,-J,J}else for O,P in ipairs(L)do for Q,R in ipairs(M)do N[#N
+1]={side=R,height=P}end end end if bw.previewOnly then N={{side=bC and bC.side
or 0,height=bC and bC.height or L[1]}}K={0,-J,J}end local O=aK.curveDirection()K
=ae.directedCurves(K,O,J,by)local P,Q local R={}local S=(C or aa.avoidKeeper)and
bu(bA)or nil local T=os.clock()for U,V in ipairs(K)do if aK.curveDirection()~=O
then return nil end for W,X in ipairs(N)do local Y,Z=X.height,X.side if not aK.
active or bz~=aN then return nil end if bw.idleWarm and(ap:IsMouseButtonPressed(
Enum.UserInputType.MouseButton1)or aP and(aP.busy or aP.bicycle)or aK.
extraActive)then return nil end local _=bp(bA,Z,math.clamp((bA.top-bA.ground)*Y,
2,bA.top-bA.ground-1.5))local bD=bs(bw,_,V)local bE,bF=pcall(bt,bD)if bE and bF
and bF.vel.Magnitude>0.1 then local bG,bH,bI,bJ,bK,bL=bv(bD,bF,bA,nil,S)aK.
candidates+=1 if bG then local bM=(bG.Y-bA.ground)/(bA.top-bA.ground)local bN=
not bJ.landT or bJ.landT>=bH+(bB and 0.04 or-0.025)local bO=bJ.rollAt and math.
max(0,bH-bJ.rollAt)or 0 local bP=C and math.min(bI,10)*0.35-bH*4 or bI-bH*1.5-
math.abs(V)*0.008 if C and bK<20 then bP+=math.clamp(bK,-6,bB and 6 or 12)*0.45
end if C and not bB and E and bK<20 and V==0 then bP-=1.4 end if C and not bB
and bM>=0.8 then bP+=0.6 end if D then bP+=math.min(bL,1.25)*0.35 end if C and E
then bP-=bO*5+(bN and 0 or 0.9)if bN and bM>=0.65 then bP+=0.35 end end local bQ
,bR=0,0 if bB and V~=0 then local bS=Vector3.new(bG.X-bw.from.X,0,bG.Z-bw.from.Z
)if bS.Magnitude>0.01 then local bT=Vector3.new(-bS.Z,0,bS.X).Unit for bU,bV in
ipairs({0.25,0.5,0.75})do local bW=math.clamp(math.floor(bH*bV/ax.Flight.STEP)+1
,1,bJ.n)bR=math.max(bR,math.abs((bJ.pos[bW]-bw.from):Dot(bT)))end end end if G
then local bS=math.clamp(math.floor(bH*0.5/ax.Flight.STEP)+1,1,bJ.n)local bT=bJ.
pos[bS]local bU=math.clamp((bT.X-bw.from.X)/(bG.X-bw.from.X),0,1)local bV=bw.
from.Z+(bG.Z-bw.from.Z)*bU bQ=(bV-bT.Z)*math.sign(F)if not bB then if math.sign(
Z)==H then bP+=D and 0.45 or 1.15 end bP+=math.clamp(bQ,-4,4)*(D and 0.04 or
0.12)end end local bS={target=_,curve=V,point=bG,time=bH,clearance=bI,score=bP,
path=not bB and bJ or nil,from=bw.from,family=bw.family.name,preview=aa.
showTrajectory and ah.sample(bJ,bH,ax.Flight.STEP,bG)or nil,previewVel=bF.vel,
previewSpin=bF.spin,charge=bw.charge,created=os.clock(),height=bM,
requestedHeight=Y,airborne=bN,rollingTime=bO,side=Z,farCorner=math.sign(Z)==H,
bend=bQ,visibleBend=bR,keeperMargin=bK,tightAngle=D,frameMargin=bL,legit=bB,
legitKey=bC and bC.key,curveDirection=O}table.insert(R,bS)if not P or bP>P.score
then P=bS end if V~=0 and(not Q or bP>Q.score)then Q=bS end end end if bx and os
.clock()-T>=0.0015 then aX:checkpoint()T=os.clock()if S then S=bu(bA)end end end
end if bB then local bD=ae.choose(R,bC,E,J)if bD then bD.created=os.clock()end
return bD end if C and P then if D then P.created=os.clock()return P end local
bD,bE for bF,bG in ipairs(R)do if bG.curve~=0 and bG.height>=0.65 and bG.score>=
P.score-0.4 and bG.clearance>=math.min(6,P.clearance-1.2)and bG.time<=P.time+
math.min(0.12,P.time*0.1+0.03)then local bH=bG.score+math.abs(bG.curve)/math.
max(J,1)*0.06 if not bD or bH>bD.rank then bD={plan=bG,rank=bH}end end if math.
abs(bG.curve)>=J*0.95 and bG.score>=P.score-0.7 and(not E or not P.airborne or
bG.airborne)and bG.clearance>=math.min(6,P.clearance-1.5)and bG.time<=P.time+
math.min(0.2,P.time*0.15+0.04)then local bH=bG.score+(bG.height>=0.65 and 0.15
or 0)if not bE or bH>bE.rank then bE={plan=bG,rank=bH}end end end local bF=bE
and bE.plan or bD and bD.plan or P bF.created=os.clock()return bF end if aa.
preferCurve and Q and P and Q.score>=P.score-2.5 and Q.clearance>=math.min(4,P.
clearance)and Q.time<=P.time+0.3 then return Q end if P then P.created=os.clock(
)end return P end local bw=aK.evaluate function aK.evaluate(bx,by,bz)if not by
then return bw(bx,by,bz)end local bA=aN local bB=aX:enter()local bC=table.pack(
pcall(bw,bx,by,bz))aX:leave(bB)if bA~=aN or not aK.active then return nil end if
not bC[1]then error(bC[2])end return table.unpack(bC,2,bC.n)end local function 
bx(by,bz)local bA=bk(bz.from)local bB=aK.legitActive(bz.from)local bC=(aa.
automatic or bB)and bA and ad.tight(bA,bz.from)or false return by and by.family
==bz.family.name and by.curveDirection==aK.curveDirection()and ae.
matchesDirection(aK.curveDirection(),by.curve)and(by.legit or false)==bB and(not
bB or bA and by.legitKey==aK.legitContext(bA,bz.from).key)and math.abs(by.charge
-bz.charge)<0.08 and(by.from-bz.from).Magnitude<5 and os.clock()-by.created<0.5
and(by.tightAngle or false)==bC end local function by(bz)local bA for bB=#aY,1,-
1 do local bC=aY[bB]if bx(bC,bz)and(not bA or bC.complete and not bA.complete)
then bA=bC end end return bA end local function bz(bA,bB)if not aa.
showTrajectory or aK.previewShot or not a:IsAllowed()then return end local bC=aK
.committedPreviewAt and os.clock()-aK.committedPreviewAt<2.5 and aK.
committedPreviewPlan or aZ.visible and aZ.plan if not bC and aK.
releasedPreviewAt and os.clock()-aK.releasedPreviewAt<2.5 then bC=aK.
releasedPreviewPlan end if not bC or not bC.target or typeof(bC.target)~=
'Vector3'or bC.curveDirection~=bB or not ae.matchesDirection(bB,bC.curve)then
return end local bD=bk(bA.from)if not bD or math.abs(bC.target.X-bD.x)>3 then
return end local bE=bs(bA,bC.target,bC.curve)local bF=bt(bE)if not bF then
return end local bG,bH,bI,bJ,bK=bv(bE,bF,bD,true)local bL=table.clone(bC)bL.from
=bA.from bL.family=bA.family.name bL.charge=bA.charge bL.created=os.clock()bL.
displayCommitted=true aK.committedPreviewPlan=bL aK.committedPreviewAt=aK.
committedPreviewAt or os.clock()if bG then bL.point=bG bL.time=bH bL.clearance=
bI bL.keeperMargin=bK bL.height=(bG.Y-bD.ground)/(bD.top-bD.ground)bL.airborne=
not bJ.landT or bJ.landT>=bH bL.previewVel=bF.vel bL.previewSpin=bF.spin bL.
preview=ah.sample(bJ,bH,ax.Flight.STEP,bG)else aK.previewContactChanges=(aK.
previewContactChanges or 0)+1 end aK.lastPlan=bL aK.previewPlan=bL aK.assisted+=
1 aK.status=bG and'Displayed shot target retained'or
'Displayed target retained; contact changed'return bF end function aK.solve(bA)
if aK.nativePreviewThread==coroutine.running()and os.clock()-(aK.nativePreviewAt
or 0)<0.05 then if aK.captureTrajectoryParameters then aK.
captureTrajectoryParameters(bA)end return{vel=Vector3.zero,spin=Vector3.zero}end
if aP then local bB=aP.solve(bA)if bB then return bB end end local bB=aK.
pendingTrickPlan if bB and a:IsAllowed()and os.clock()-bB.created<2.5 and type(
bA)=='table'and bA.family and bA.family.name==bB.family and typeof(bA.from)==
'Vector3'and(bB.manualAerial or(bB.legit or false)==aK.legitActive(bA.from))and(
bA.from-bB.from).Magnitude<4 then aK.lastPlan=bB return bt(bs(bA,bB.target,bB.
curve))end local bC=aK.pendingBicycleAim if bC and a:IsAllowed()and os.clock()-
bC.created<2.5 and type(bA)=='table'and bA.family and bA.family.bicycle and
typeof(bA.from)=='Vector3'and(bA.from-bC.from).Magnitude<6 then return aS(bA,bC)
end aK.solveCalls=(aK.solveCalls or 0)+1 aK.lastAimKind=type(bA)=='table'and
type(bA.aim)=='table'and bA.aim.kind or'Unknown'if not aa.silentGoal or not aK.
aimTarget or type(bA)~='table'or type(bA.aim)~='table'or typeof(bA.aim.point)~=
'Vector3'then return nil end local bD=false for bE,bF in ipairs(a3)do if os.
clock()-bF.at<4 and(bA.aim.point-bF.point).Magnitude<0.05 then bD=true break end
end if not bD then return nil end local bE=aK.curveDirection()local bF=bz(bA,bE)
if bF then return bF end aU=by(bA)or(bx(aU,bA)and aU or nil)if not aU or not aU.
complete then aT=table.clone(bA)end local bG=false if not bx(aU,bA)and(not aK.
lastSeed or os.clock()-aK.lastSeed>0.25 or aK.lastSeedDirection~=bE)then aK.
lastSeed=os.clock()aK.lastSeedDirection=bE aU=aK.evaluate(bA,false,true)if aU
then a2(aU,false)end bG=true end if bx(aU,bA)then local bH=bk(bA.from)if not bH
then return nil end local bI=bs(bA,aU.target,aU.curve)local bJ=bt(bI)local bK,bL
,bM,bN,bO=bv(bI,bJ,bH)if bK and bO>=math.min(3,aU.keeperMargin or 20)then if aa.
showTrajectory then aU.previewVel=bJ.vel aU.previewSpin=bJ.spin aU.preview=ah.
sample(bN,bL,ax.Flight.STEP,bK)aK.previewPlan=aU end aK.lastPlan=aU aK.assisted
+=1 aK.status='Goal path selected'return bJ end end local bH if not bG and(not
aK.lastFallback or os.clock()-aK.lastFallback>0.12 or aK.lastFallbackDirection~=
bE)then aK.lastFallback=os.clock()aK.lastFallbackDirection=bE bH=aK.evaluate(bA,
false,true)end if bH then a2(bH,false)aK.lastPlan=bH return bt(bs(bA,bH.target,
bH.curve))end local bI=0 if bE then local bJ=math.min(70,ax.Rules.Server.MaxSpin
-5)local bK=aK.legitActive(bA.from)and math.min(aa.legitCurveStrength or bJ,bJ)
or aa.automatic and bJ or math.min(aa.curveStrength,bJ)bI=ae.directedCurves({0},
bE,bK,true)[1]end return bt(bs(bA,bA.aim.point,bI))end local bA=aE.route(aD:
RemoteEvent('ReturnLobby'))local bB=aD:RemoteEvent('LobbyChooseTeam')local bC=
false function aK.cycleLobby(bD)if not aK.active or aK.cycling or bC or os.
clock()<a5 then return false end local bE=as.Character bC=true local bF,bG=
pcall(function()return a:Guard()end)bC=false if not aK.active then return false
end if not bF or not bG or not a:IsAllowed()then aK.cycleStatus=
'Validate your ZeroH key'return false end if as.Character~=bE then aK.
cycleStatus='Character changed; retry shortcut'return false end local bH=bj()or
a4 if not bH then aK.cycleStatus='Join a team first'return false end if
workspace:GetAttribute('ClubMatch')==true then aK.cycleStatus=
'Team cycling is unavailable in club matches'return false end local bI=bD==true
local bJ=bI and'Goalkeeper'or'Outfield'local bK,bL=aO.canRejoin(bH,bI)if not bK
then aK.cycleStatus=bL return false end if aP then aP.cancel('Returned to lobby'
)end aK.cycling=true a5=os.clock()+3 local bM=false local bN=pcall(function()if
bj()then aK.cycleStatus='Returning to lobby'bA:FireServer()local bN=os.clock()+6
repeat task.wait(0.05)until not aK.active or not a:IsAllowed()or not bj()or os.
clock()>=bN if not aK.active or bj()then aK.cycleStatus=
'The server did not return you to the lobby'return end end if not aK.active or
not a:IsAllowed()then aK.cycleStatus='Lobby shortcut interrupted'return end aK.
cycleStatus='Rejoining '..bH bB:FireServer(bH,bI and'Keeper'or nil)local bN=os.
clock()+5 repeat task.wait(0.05)until not aK.active or not a:IsAllowed()or(bj()
==bH and as.Character and as.Character:GetAttribute('Role')==bJ)or os.clock()>=
bN if not aK.active or not a:IsAllowed()then aK.cycleStatus=
'Lobby shortcut interrupted'return end local bO=as.Character and as.Character:
GetAttribute('Role')==bJ bM=bj()==bH and bO==true aK.cycleStatus=bM and(
'Rejoined '..bH..(bI and' as goalkeeper'or' as outfield player'))or bI and
'Goalkeeper slot unavailable or join timed out'or
'Team join was refused or timed out'end)aK.cycling=false if not bN then aK.
cycleStatus='Lobby request failed'end return bN and bM end local bD={team=
'cycleKey',goalie='goalieCycleKey',lob='selfLobKey',rainbow='rainbowKey',chain=
'chainSetupKey',bicycle='bicycleKey',flick='flickKey',combo='comboKey',finish=
'finishKey',aerialStart='aerialStartKey',aerialHeader='aerialHeaderKey',
aerialVolley='aerialVolleyKey'}local bE={W=true,A=true,S=true,D=true,Up=true,
Down=true,Left=true,Right=true,Space=true,Z=true,X=true,C=true,Q=true,E=true,R=
true,G=true,V=true,P=true,Tab=true,Escape=true}function aK.cycleFinish()local bF
={'Auto','Bicycle','Volley','Header'}aa.finishChoice=bF[(table.find(bF,aa.
finishChoice)or 1)%#bF+1]aK.trickStatus='Finish preference: '..aa.finishChoice
end function aK.captureKey(bF)if aQ and aQ.manualAerial then aQ.cancel(
'Binding changed: aerial combo stopped')end bb=bD[bF]and bF or'team'aK.binding=
bb aK.cycleStatus='Press a key. Escape cancels.'end function aK.releaseControls(
bF,bG)local bH={}local function bI(bJ,bK)local bL=pcall(bK)if not bL then bH[#bH
+1]=bJ end end bI('aerial setup',function()if aQ then aQ.cancel(bF)end end)bI(
'self setup',function()if aP then aP.cancel(bF)end end)if bG then aa.autoKeeper=
false bI('keeper movement',function()if aO and aO.releaseControls then aO.
releaseControls()end end)end aK.pendingTrickPlan=nil aK.pendingBicycleAim=nil aK
.previewHeld=false aK.previewUntil=nil aK.previewShot=nil aK.releasedPreviewPlan
=nil aK.releasedPreviewAt=nil aK.committedPreviewPlan=nil aK.committedPreviewAt=
nil bI('trajectory',aZ.hide)aK.status=bF or'Character assists released'aK.
lastControlReleaseError=#bH>0 and table.concat(bH,', ')or nil end function aK.
handleInput(bF,bG)if not aK.active or ap:GetFocusedTextBox()then return end if
bb then if bF.KeyCode==Enum.KeyCode.Escape then bb=false aK.binding=false return
end if bF.KeyCode==Enum.KeyCode.R then aK.cycleStatus=
'R cancels kicks; choose another shortcut'return end if bF.KeyCode~=Enum.KeyCode
.Unknown and not bF.KeyCode.Name:find('Shift')and not bF.KeyCode.Name:find(
'Control')and not bF.KeyCode.Name:find('Alt')then local bH=bD[bb]if bb:sub(1,6)
=='aerial'and bE[bF.KeyCode.Name]then aK.cycleStatus=
"Choose a key outside the game's movement and skill controls"return end for bI,
bJ in pairs(bD)do if bJ~=bH and bF.KeyCode.Name==aa[bJ]then aK.cycleStatus=
'Choose a different key for each shortcut'return end end aa[bH]=bF.KeyCode.Name
bb=false aK.binding=false aK.cycleStatus='Shortcut set to '..aa[bH]end return
end if(bF.KeyCode==Enum.KeyCode.Q or bF.KeyCode==Enum.KeyCode.E)and aK.
previewHeld then aK.previewUrgent=true end if bF.KeyCode==Enum.KeyCode.R then aK
.releaseControls('Cancel kick: setup stopped')return end if not bG then if bF.
KeyCode.Name==aa.aerialStartKey then task.spawn(aQ.startAerial)return elseif bF.
KeyCode.Name==aa.aerialHeaderKey then aQ.chooseAerial('Header')return elseif bF.
KeyCode.Name==aa.aerialVolleyKey then aQ.chooseAerial('Volley')return end if aQ.
manualAerial then for bH,bI in pairs(bD)do if bH:sub(1,6)~='aerial'and bF.
KeyCode.Name==aa[bI]then aQ.cancel('Another shortcut: aerial combo stopped')
break end end end if bF.KeyCode.Name==aa.selfLobKey then if aa.tapHoldLob then
aQ.lobDown()else task.spawn(aK.setup,'lob')end elseif bF.KeyCode.Name==aa.
rainbowKey then task.spawn(aK.setup,'rainbow')elseif bF.KeyCode.Name==aa.
chainSetupKey then task.spawn(aK.setup,'chain')elseif bF.KeyCode.Name==aa.
bicycleKey then task.spawn(aK.setup,'bicycle',{keepRunning=true})elseif bF.
KeyCode.Name==aa.flickKey then task.spawn(aQ.flick)elseif bF.KeyCode.Name==aa.
comboKey then task.spawn(aQ.startCombo)elseif bF.KeyCode.Name==aa.finishKey then
aK.cycleFinish()elseif aa.cycleEnabled then if bF.KeyCode.Name==aa.cycleKey then
task.spawn(aK.cycleLobby)elseif bF.KeyCode.Name==aa.goalieCycleKey then task.
spawn(aK.cycleLobby,true)end end end end table.insert(aL,ap.InputBegan:Connect(
aK.handleInput))table.insert(aL,ap.InputEnded:Connect(function(bF)if(bF.KeyCode
==Enum.KeyCode.Q or bF.KeyCode==Enum.KeyCode.E)and aK.previewHeld then aK.
previewUrgent=true end if bF.UserInputType==Enum.UserInputType.MouseButton1 then
if aZ.visible then aK.releasedPreviewPlan=aZ.plan aK.releasedPreviewAt=os.clock(
)end aK.previewHeld=false if os.clock()>(aK.previewUntil or 0)then aZ.hide()end
end if aK.active and aQ and bF.KeyCode.Name==aa.selfLobKey and aa.tapHoldLob
then aQ.lobUp()end end))local bF=0 local bG=0 local function bH(bI)return
Vector3.new(bI.X,0,bI.Z)end local function bI(bJ)return bJ and(bJ:
FindFirstChild('Root')or bJ:FindFirstChild('HumanoidRootPart')or bJ.PrimaryPart)
end local bJ local function bK(bL,bM)local bN=aB.getAnimator(as.Character)if not
bJ or bJ.root~=bM or bJ.animator~=bN then bJ={root=bM,animator=bN,functions={}}
end if bJ.functions[bL]then return bJ.functions[bL]end for bO,bP in ipairs(
filtergc('function',{Name=bL},false))do local bQ,bR=pcall(getfenv,bP)if bQ and
bR.script==aw then for bS,bT in pairs(debug.getupvalues(bP))do if bT==bM or bN
and bT==bN then bJ.functions[bL]=bP return bP end end end end if bL=='cancel'and
bN then local bO=av:FindFirstChild('KickUI')local bP=bO and require(bO)local bQ,
bR=nil,0 if bP then for bS,bT in ipairs(getgc())do if type(bT)=='function'then
local bU,bV=pcall(getfenv,bT)if bU and bV.script==aw then local bW,C,D,E=false,
false,false,false for F,G in pairs(debug.getupvalues(bT))do bW=bW or G==bN C=C
or G==aG D=D or G==bP E=E or G==bM end if bW and C and D and not E then bQ=bT bR
+=1 end end end end end if bR==1 then bJ.functions[bL]=bQ aK.
nativeCancelAvailable=true return bQ end aK.nativeCancelAvailable=false end end
local function bL(bM)local bN=bk(bM.plan.ball)if not bN then return false end if
not bM.aim then local bO=bM.plan.ball.Z>bN.z and-1 or 1 bM.aim=br(bM.plan.ball,
bp(bN,bO,bq(bN)))end local bO={family=bM.family,charge=1,foot=bM.plan.leg,from=
bM.plan.ball,groundY=aF.groundBallY(bM.plan.ball),aim=bM.aim,P=ax.Flight.params(
aF.getBall()),exact=bM.pick.exact,straight=bM.pick.straight,errorScale=0,rng=
Random.new(42),maxLaunch=bM.pick.maxLaunch}local bP=bf.solve(bO)return bv(bO,bP,
bN)~=nil end local function bM(bN)local bO=bk(bN.Position)if not bO or not ax.
Bicycle.inZone(bN.Position,{bO})then return nil,
"Move closer to the opponent's goal"end local bP=bH(bN.Position-Vector3.new(bO.x
,bN.Position.Y,bO.z))if bP.Magnitude<0.01 then return nil,
'Move in front of the goal'end return CFrame.lookAt(bN.Position,bN.Position+bP.
Unit)end local function bN(bO,bP,bQ)local bR=aF.getBall()local bS=bR and bk(bO.
plan.ball)if not bS or not bO.family.bicycle then return end local bT={family=bO
.family,charge=1,foot=bO.plan.leg,from=bO.plan.ball,groundY=aF.groundBallY(bO.
plan.ball),P=ax.Flight.params(bR),exact=false,straight=true,errorScale=0,rng=
Random.new(42)}local bU for bV,bW in ipairs({0.85,0.55})do for C,D in ipairs({-1
,1,0})do local E=bp(bS,D,(bS.top-bS.ground)*bW)for F,G in ipairs(bP and{0}or{0,-
35,35,-70,70})do local H=bs(bT,E,G)H.errorScale=0 H.exact=false H.maxLaunch=nil
local I=bf.solve(H)local J,K,L,M,N=bv(H,I,bS,true)if J then local O=math.min(L,
10)*0.35-K*4+math.clamp(N,-6,12)*0.45-(M.landT and M.landT<K and 2 or 0)-math.
abs(G)*0.002 if not bU or O>bU.score then bU={target=E,curve=G,score=O,from=bT.
from,family=bO.family.name,point=J,time=K,created=os.clock()}end end if bQ then
aX:checkpoint()end end end end return bU end aR=function(bO,bP,bQ)if not bQ then
return bN(bO,bP,false)end local bR=aN local bS=aX:enter()local bT=table.pack(
pcall(bN,bO,bP,true))aX:leave(bS)if bR~=aN or not aK.active then return end if
not bT[1]then error(bT[2])end return bT[2]end aS=function(bO,bP)if not bP or not
bO.family.bicycle then return end local bQ=bs(bO,bP.target,bP.curve)bQ.charge=1
bQ.errorScale=0 bQ.exact=false bQ.maxLaunch=nil bQ.pace=nil return bf.solve(bQ)
end local function bO(bP,bQ)local bR=aF.getBall()local bS=bR and bk(bP.plan.ball
)if not bS or not am.matches(bQ.finish,bP.family)then return end local bT=aN
local bU=aX:enter()local bV,bW=pcall(function()local bV={family=bP.family,charge
=1,foot=bP.plan.leg,from=bP.plan.ball,groundY=aF.groundBallY(bP.plan.ball),P=ax.
Flight.params(bR),exact=false,straight=true,errorScale=0,maxLaunch=bP.pick.
maxLaunch,rng=Random.new(42),_legitActive=false}local bW=am.curves(bQ.curveMode,
bQ.strength,ax.Rules.Server.MaxSpin)local C for D,E in ipairs(bW)do for F,G in
ipairs({0.82,0.55})do for H,I in ipairs({-1,1,0})do if not aK.active or bT~=aN
then return end local J=bp(bS,I,(bS.top-bS.ground)*G)local K=bs(bV,J,E)local L=
bt(K)local M,N,O,P,Q=bv(K,L,bS,true)if M then local R=not P.landT or P.landT>=N
local S=math.min(O,10)*0.35-N*4+math.clamp(Q,-6,12)*0.45-(R and 0 or 2.5)if bQ.
curveMode=='Auto'and E~=0 then S+=0.25 end if not C or S>C.score then C={target=
J,curve=E,score=S,from=bV.from,family=bP.family.name,charge=1,created=os.clock()
,manualAerial=true,curveMode=bQ.curveMode,point=M,time=N}end end aX:checkpoint()
end end end return C end)aX:leave(bU)if not bV or bT~=aN or not aK.active then
return end return bW end local function bP(bQ,bR,bS,bT,bU,bV,bW,C)local D=bM(bU)
local E={{'Bicycle'},{'SideVolley','Volley'},{'DivingHeader','JumpHeader',
'RunningHeader','Header'}}for F,G in ipairs(E)do local H=C and C.finish or aa.
finishChoice or'Auto'local I=H=='Auto'or H==({'Bicycle','Volley','Header'})[F]if
I and(F~=1 or D)then local J=table.clone(bR)J.families=G if F==1 then J.view=D
end local K,L=pcall(bQ,J,bS,bT)if not K then L=nil end if L then if C then local
M=bO(L,C)if M then L.preparedShot=M L.aim=br(L.plan.ball,M.target)L.charge=1 L.
pick.errorScale=0 L.pick.straight=true L.pick.exact=false return L end else
local M if F==1 and aa.silentGoal then local N=aK.pendingBicycleAim if N and os.
clock()-N.created<0.3 and(N.from-L.plan.ball).Magnitude<2 then M=N else M=aR(L,
not bV or bW,bW)end if M then L.aim=br(L.plan.ball,M.target)if bW then L.
preparedBicycle=M else aK.pendingBicycleAim=M end end end if bW then if L.family
.bicycle then if M or not aa.silentGoal then return L end else local N=bk(L.plan
.ball)if N then L.aim=br(L.plan.ball,bp(N,L.plan.ball.Z>N.z and-1 or 1,bq(N)))
local O=false if L.family.header then O=bL(L)else local P={family=L.family,
charge=1,foot=L.plan.leg,from=L.plan.ball,groundY=aF.groundBallY(L.plan.ball),
aim=L.aim,P=ax.Flight.params(aF.getBall()),errorScale=0,straight=true,rng=Random
.new(42),exact=false}local Q=aK.evaluate(P,true,true)if Q then L.preparedShot=Q
L.aim=br(L.plan.ball,Q.target)O=true end end if O then L.charge=1 L.pick.
errorScale=0 L.pick.straight=true L.pick.exact=false return L end end end elseif
not bV or M or bL(L)then return L end end end end end end local bQ,bR=nil,0
local function bS()local bT=bI(as.Character)if bT==bQ or os.clock()<bR then
return end bR=os.clock()+2 local bU=bT and bK('planFree',bT)if not bU then
return end bf.freePlanners=bf.freePlanners or setmetatable({},{__mode='k'})if
not bf.freePlanners[bU]then local bV={root=bT}bV.original=hookfunction(bU,
function(bW,C,D)local E=bf.handler if E and E.active and E.prioritizeAirContact
then local F,G=pcall(E.prioritizeAirContact,bV.original,bW,C,D,bV.root)if F and
G then return G end end return bV.original(bW,C,D)end)bf.freePlanners[bU]=bV end
bQ=bT end function aK.prioritizeAirContact(bT,bU,bV,bW,C)if not aa.autoTricks or
not a:IsAllowed()or bI(as.Character)~=C or type(bU)~='table'or bU.intent~=
'Shoot'or bU.families or bU.ground or bU.noHeaders or ap:GetFocusedTextBox()or
aK.cycling or not aK.controlsReady()then return end local D=aF.getBall()if not D
or D:GetAttribute('Possessor')~=0 then return end local E,F=aF.freeState()local
G=D.Position.Y-aF.groundBallY(D.Position)>3 if not G and not(F and F.Y>6)then
return end return bP(bT,bU,bV,bW,C,false)end aP=ak(aK,aa,a,bK,{solve=bf.solve,
controlsReady=aK.controlsReady,moveSpeed=function()local bT=as.PlayerScripts:
FindFirstChild('Mannequin')local bU=bT and bT:FindFirstChild('Sprint')local bV=
bU and bU:GetState()==true or aB.keepSprint and aB.keepSprint()==true local bW=
require(au.MannequinAnimation).Tuning.Speed return bV and bW.Sprint or bW.Jog
end,finishReady=bL,bicycleView=bM,bicyclePlan=aR,bicycleSolve=aS,bicycleFallback
=function(bT)local bU=bT and bT.aim if not bT or not bT.family.bicycle or not bU
or bU.atGoal~=true or bU.kind~='Point'or typeof(bU.point)~='Vector3'then return
end return{target=bU.point,curve=0,nativeFallback=true,from=bT.plan.ball,family=
bT.family.name,created=os.clock()}end})aK.selfSetup=aP function aK.setup(bT,bU)
if aQ then aQ.cancel()end return aP.run(bT,bU)end function aK.afterSetupStrike(
...)aP.afterStrike(...)if aQ then aQ.afterStrike(...)end local bT,bU,bV,bW=...
local C=aK.lastPlan if C and C.preview and C.family==bW and typeof(bT)==
'Vector3'and(C.from-bT).Magnitude<5 and os.clock()-C.created<1 then aK.
previewUntil=os.clock()+0.4 aK.previewPlan=C aK.previewShot=C if aK.
updateTrajectory then aK.updateTrajectory()end end local D=C and C.legit and C.
family==bW and typeof(bT)=='Vector3'and(C.from-bT).Magnitude<5 if aa.legitMode
and not(C and C.manualAerial)and a0:finish(C,D)then a1()end end local function 
bT(bV)local bW=type(getthreadidentity)=='function'and getthreadidentity()or nil
if bW and type(setthreadidentity)=='function'then setthreadidentity(2)end local
C=table.pack(pcall(bV))if bW and type(setthreadidentity)=='function'then
setthreadidentity(bW)end if not C[1]then error(C[2])end return table.unpack(C,2,
C.n)end local function bV()local bW=as.Character local C=bI(bW)local D=aF.
getBall()if not C or not D then return end local E=bW:GetAttribute('DribbleId')
local F=D:GetAttribute('Possessor')local G,H,I=aF.freeSim()local J=(F==0 or aF.
getSource()=='released')and I and I.by==E return{root=C,ball=D,owns=E and E~=0
and F==E,ownFree=J==true,enemyOwned=F~=0 and F~=E and not J,outfield=bW:
GetAttribute('Role')=='Outfield'and bj()~=nil,speed=bH(C.AssemblyLinearVelocity)
.Magnitude}end local function bW()local C=as.PlayerScripts:FindFirstChild(
'Mannequin')local D=C and C:FindFirstChild('Move')return D and D:GetState()or
Vector2.zero end local function C()if not aK.controlsReady()or bb then return
false end local D=as.PlayerGui:FindFirstChild('GameUI')local E=D and D:
FindFirstChild('Practice')local F=E and E:FindFirstChild('Menu')for H,I in
ipairs({'Window','Shade'})do local J=F and F:FindFirstChild(I)local K=J~=nil
local L=false while J and J~=as.PlayerGui and K do if J:IsA('GuiObject')and not
J.Visible then K=false elseif J:IsA('ScreenGui')then L=true K=J.Enabled end J=J.
Parent end if K and L then return false end end return true end aQ=al(aK,aa,a,aP
,{clock=os.clock,serverTime=function()return workspace:GetServerTimeNow()end,
spawn=task.spawn,character=function()return as.Character end,typing=function()
return ap:GetFocusedTextBox()~=nil end,controlsReady=C,matchesAerialFamily=am.
matches,context=bV,moveInput=bW,busy=function()return require(av.SkillMoves.
Playback).busy()end,readyFinish=function()local D=as.Character local E=D and aB.
getAnimator(D)return D and D:GetAttribute('BodyState')=='Animated'and E and not(
E.body and E.body.active)and not require(av.KickClient).cancellable()end,
matchesStrike=function(D,E,F)return typeof(E)=='Vector3'and(E-D.plan.ball).
Magnitude<6 and type(F)=='number'and math.abs(F-D.plan.t)<0.35 end,flick=
function(D,E)return bT(function()return require(av.SkillMoves.Playback).request(
{kind='Flick',dir=D},E)end)end,needsRecovery=function(D)local E,F=aF.freeState()
if not E or not F then return false end local H=bW()local I=workspace.
CurrentCamera.CFrame local J=bH(I.RightVector)*H.X+bH(I.LookVector)*H.Y local K=
bH(F)return aj.airTurn({moving=J.Magnitude>0.2,ballMoving=K.Magnitude>2,height=E
.Y-(aF.groundBallY(E)-0.84),near=bH(E-D.root.Position).Magnitude<10,directionDot
=J.Magnitude>0.2 and K.Magnitude>2 and J.Unit:Dot(K.Unit)or 1})end,recover=
function()return aP.recover()end,cancelContact=function(D)aK.pendingTrickPlan=
nil local E=bI(as.Character)local F=E and bK('cancel',E)if F then for H,I in
pairs(debug.getupvalues(F))do if type(I)=='table'and I.id==D.id and I.plan and
not I.struck then bT(function()F(true)end)break end end end end,beginContact=
function(D)return bT(function()local E=bK('begin',bI(as.Character))assert(E,
'Contact controls unavailable')aK.pendingTrickPlan=D.preparedShot aK.
pendingBicycleAim=D.preparedBicycle E(D)end)end,planFinish=function(D)return bT(
function()local E=bI(as.Character)local F=E and bK('planFree',E)if not F then
return end return bP(F,{intent='Shoot',charge=1,maxLead=1},workspace:
GetServerTimeNow(),0.016,E,false,true,D)end)end})aK.trickExtras=aQ local D,E,F=
false,0,0.05 local function H()if aV or aT or D or os.clock()<E or not aa.
silentGoal or not a:IsAllowed()or ap:GetFocusedTextBox()or ap:
IsMouseButtonPressed(Enum.UserInputType.MouseButton1)or aP.busy or aP.bicycle or
aP.chain or aK.extraActive or not aK.inShootingRange()then return end local I=aG
.kickState()local J=bI(as.Character)if not I or not J then return end E=os.
clock()+0.2 D=true task.spawn(function()local K=os.clock()local L=aN local M=
pcall(function()bT(function()local M=bK('situation',J)if not M then return end
local N=aI.sample(I.seg,workspace:GetServerTimeNow()+0.25+math.min(F,0.2),I.P)
local O=aK.aim({},'Shoot',N)if not O then return end local P=aF.groundBallY(N)
local Q=ax.Select.pick(M('Shoot',O,1,2,bH(J.AssemblyLinearVelocity),N.Y,P,true))
if not Q or not Q.family or Q.family.header or Q.family.bicycle or Q.family.dive
then return end local R={family=Q.family,charge=1,foot=Q.foot or 2,from=N,
groundY=P,aim=O,P=ax.Flight.params(aF.getBall()),errorScale=0,straight=true,
exact=Q.exact,maxLaunch=Q.maxLaunch,rng=Random.new(42),idleWarm=true}local S=by(
R)if S and(S.complete or bH(J.AssemblyLinearVelocity).Magnitude>3)then return
end local T=not S local U=aK.evaluate(R,true,T)if U and aK.active and L==aN then
a2(U,not T)end end)end)if M then F=math.min(0.2,os.clock()-K)end aK.warmAttempts
=(aK.warmAttempts or 0)+1 aK.warmPlans=#aY aK.warmFailed=not M D=false end)end
local I,J=false,0 function aK.wantsNativeTrajectory()return aa.showTrajectory
and not aK.previewShot and ap:IsMouseButtonPressed(Enum.UserInputType.
MouseButton1)and not ap:GetFocusedTextBox()and not ar.MenuIsOpen and not(aP.busy
or aP.chain or aP.bicycle or aK.extraActive)end function aK.
captureTrajectoryParameters(K)if type(K)~='table'or not K.family or typeof(K.
from)~='Vector3'then return end if not aK.previewHeld then aK.fullCharge('Shoot'
)end aK.nativeTrajectoryParameters=table.clone(K)aK.nativeTrajectoryAt=os.clock(
)end function aK.refreshTrajectory()if I or os.clock()<J and not aK.
previewUrgent or not aa.showTrajectory or not aa.silentGoal or not aK.
previewHeld or aK.previewShot or not ap:IsMouseButtonPressed(Enum.UserInputType.
MouseButton1)or ap:GetFocusedTextBox()or ar.MenuIsOpen or not a:IsAllowed()or
not aK.inShootingRange()or aP.busy or aP.chain or aP.bicycle or aK.extraActive
then return end local K=bI(as.Character)local L=aK.nativeTrajectoryParameters if
not K or not L or os.clock()-(aK.nativeTrajectoryAt or 0)>0.25 then return end
local M=table.clone(L)M.rng=Random.new(42)M.errorScale=0 M.previewOnly=true
local N=aN local O=aK.curveDirection()I=true aK.previewUrgent=false J=os.clock()
+0.05 task.spawn(function()local P=os.clock()local function Q(R)if R and aK.
active and N==aN and aK.previewHeld and not aK.previewShot and a:IsAllowed()and
K==bI(as.Character)and R.curveDirection==aK.curveDirection()then aK.previewPlan=
R aK.previewGuideUpdates=(aK.previewGuideUpdates or 0)+1 aK.updateTrajectory()
end end local R,S=pcall(function()bT(function()if not aK.active or N~=aN or not
aK.previewHeld or aK.previewShot or O~=aK.curveDirection()then return end local
R local S=by(M)local T=aZ.plan if not S and T and T.family==M.family.name and T.
curveDirection==O and ae.matchesDirection(O,T.curve)then S=T end if S then local
U=bs(M,S.target,S.curve)local V=bt(U)local W,X,Y,Z,_=bv(U,V,bk(M.from),true)if W
then R=table.clone(S)R.from=M.from R.created=os.clock()R.keeperMargin=_ R.
clearance=Y R.previewVel=V.vel R.previewSpin=V.spin R.preview=ah.sample(Z,X,ax.
Flight.STEP,W)end end if not R then R=aK.evaluate(M,true,true)end Q(R)if not R
then M.previewOnly=nil R=aK.evaluate(M,true,true)Q(R)end if not R or(not S and(R
.keeperMargin or 20)<6)then M.previewOnly=nil local U=aK.evaluate(M,true,false)
if U and aK.active and N==aN then a2(U,true)Q(U)end end end)end)aK.
previewGuideMs=(os.clock()-P)*1000 aK.previewGuideFailed=not R aK.
previewGuideError=not R and tostring(S)or nil I=false end)end local function K(L
)a0:clear()aN+=1 aT=nil aU=nil table.clear(aY)aW:clear()aX:invalidate()aK.
pendingBicycleAim=nil aK.pendingTrickPlan=nil table.clear(a3)aK.lastPlan=nil aK.
aimTarget=nil aK.lastIntent=nil aK.previewIntent=nil aK.chargingUntil=nil aK.
previewHeld=false aK.previewPlan=nil aK.previewUntil=nil aK.previewShot=nil aK.
previewUrgent=false aK.releasedPreviewPlan=nil aK.releasedPreviewAt=nil aK.
committedPreviewPlan=nil aK.committedPreviewAt=nil aZ.hide()aK.
nativeTrajectoryParameters=nil aK.nativeTrajectoryAt=nil aK.nativePreviewThread=
nil aK.lastSeed=nil aK.lastFallback=nil aK.lastSeedDirection=nil aK.
lastFallbackDirection=nil bJ=nil aK.status='Ready for a new shot'L=type(L)==
'string'and L or'Game state reset; restart your setup'if aP then local M,N=
pcall(aP.cancel,L)if not M then aK.lastSetupError=tostring(N)end end if aQ then
local M,N=pcall(aQ.cancel,L)if not M then aK.lastTrickError=tostring(N)end end
end table.insert(aL,workspace:GetAttributeChangedSignal('GoalLineJudged'):
Connect(function()if workspace:GetAttribute('GoalLineJudged')==true then K(
'Goal scored; waiting for reset')end end))table.insert(aL,as.CharacterAdded:
Connect(function()K('Character changed; restart your setup')end))local L=aF.
getBall()function aK.findSetupBicycle(M,N)return aP.findBicycle(M,N)end if not
bf.bicycleFinder then local M={}M.original=hookfunction(ax.Bicycle.find,function
(N)local O=bf.handler if O and O.active and O.findSetupBicycle and O.selfSetup
and O.selfSetup.findWindow then return O.findSetupBicycle(M.original,N)end
return M.original(N)end)bf.bicycleFinder=M end if ax.Header and not bf.
headerFinder then local M={}M.original=hookfunction(ax.Header.find,function(N)
local O=bf.handler if O and O.active and O.selfSetup and O.selfSetup.
headerWindow then return O.selfSetup.findHeader(M.original,N)end return M.
original(N)end)bf.headerFinder=M end bf.setupStrikes=bf.setupStrikes or{}local M
=require(av.DribbleClient)for N,O in ipairs({'strike','strikeFree'})do if not bf
.setupStrikes[O]then local P={}P.original=hookfunction(M[O],function(...)local Q
=table.pack(P.original(...))local R=bf.handler if Q[1]and R and R.active and R.
afterSetupStrike then pcall(R.afterSetupStrike,...)end return table.unpack(Q,1,Q
.n)end)bf.setupStrikes[O]=P end end aq:BindToRenderStep('ZeroHSelfBicycleGuide',
Enum.RenderPriority.Input.Value+2,function(N)local O,P=pcall(aP.guide,N)if not O
then aK.lastSetupError=tostring(P)aP.cancel('Bicycle positioning unavailable')
end end)aq:BindToRenderStep('ZeroHFullShotCharge',Enum.RenderPriority.Input.
Value,function(N)aZ.render(N)if aK.chargingUntil and(os.clock()<aK.chargingUntil
or ap:IsMouseButtonPressed(Enum.UserInputType.MouseButton1))then local O=pcall(
aK.enforceFullCharge)if not O then aK.chargingUntil=nil end end end)function aK.
trickStep()if not aa.autoTricks then aK.trickStatus='Off'return end if not aK.
controlsReady()then aK.trickStatus='Game controls paused'return end if aP.
blocksFinishes()then aK.trickStatus='Self setup: manual finish'return end if os.
clock()<a6 then return end a6=os.clock()+0.3 local N=as.Character local O=bI(N)
local P=aF.getBall()if not O or not P or N:GetAttribute('Role')=='Goalkeeper'or
not bj()then aK.trickStatus='Waiting for an outfield ball'return end if not aK.
inShootingRange()or P:GetAttribute('Possessor')~=0 then aK.trickStatus=
'Waiting for a loose ball in range'return end if(P.Position-O.Position).
Magnitude>28 then aK.trickStatus='Ball is out of contact range'return end local
Q=aB.getAnimator(N)local R=require(av.KickClient)if not Q or N:GetAttribute(
'BodyState')~='Animated'or R.cancellable()or(Q.body and Q.body.active)or
require(av.SkillMoves.Playback).busy()or ap:IsMouseButtonPressed(Enum.
UserInputType.MouseButton1)then return end for S,T in pairs(debug.getupvalues(bf
.releaseOriginal or bf.releaseTarget))do if type(T)=='table'and T.intent and(T.
button or T.untilT)then return end end local S=P:GetAttribute('KickFlight')if S
==a7 then aK.trickStatus='One finish attempt per ball'return end if a8~=O then
a8=O a9=bK('planFree',O)ba=bK('begin',O)end if not a9 or not ba then aK.
trickStatus='Waiting for contact controls'return end local T=workspace:
GetServerTimeNow()local U=bP(a9,{intent='Shoot',charge=1,maxLead=0.8},T,0.016,O,
true)if not U then aK.trickStatus='No suitable trick contact'return end local V=
bk(U.plan.ball)if not V then return end if not U.aim then local W=O.Position.Z>V
.z and-1 or 1 U.aim=br(U.plan.ball,bp(V,W,bq(V)))end local W={family=U.family,
charge=1,foot=U.plan.leg,from=U.plan.ball,groundY=aF.groundBallY(U.plan.ball),
aim=U.aim,P=ax.Flight.params(P),exact=U.pick.exact,straight=U.pick.straight,
errorScale=0,rng=Random.new(42),maxLaunch=U.pick.maxLaunch}local X=bf.solve(W)
local Y=bv(W,X,V)local Z=ac.trick({enabled=true,ready=true,inRange=true,freeBall
=true,busy=false,repeated=false,nearBall=true,predictedGoal=Y~=nil,contactTime=U
.plan.t-T})if not Z then aK.trickStatus='No safe trick goal path'return end if
not aK.active or not aa.autoTricks or aK.cycling or not a:IsAllowed()then return
end ba(U)aK.trickAttempts=(aK.trickAttempts or 0)+1 aK.lastTrickFamily=U.family.
name aK.trickStatus='Attempting '..U.family.label a7=S a6=os.clock()+1.5 end aO=
an(aK,aa,a)aK.autoplay=aO function aK.defenseStep()if not aK.active or not a:
IsAllowed()or os.clock()<bG or not(aa.autoPoke or aa.autoSlide)or ap:
GetFocusedTextBox()or aK.cycling or not aK.controlsReady()then return end local
N=as.Character local O=bI(N)local P=aF.getBall()local Q=bj()if not O or not P or
not Q then aK.defenseStatus='Waiting for the match'return end local R=P:
GetAttribute(az.ATTR_POSSESSOR)local S if type(R)=='number'and R~=0 then for T,U
in ipairs(aC:GetTagged('MannequinCharacter'))do if U:IsA('Model')and U:
GetAttribute(az.ATTR_CHARACTER_ID)==R then S=U break end end end if not S or S==
N or S:GetAttribute('Team')==Q then aK.defenseStatus='No opponent possession'
return end if S:GetAttribute('Role')=='Goalkeeper'then aK.defenseStatus=
'Keeper possession'return end local T=bI(S)if not T then return end local U,V=aF
.freeState()U=typeof(U)=='Vector3'and U or P.Position V=typeof(V)=='Vector3'and
V or Vector3.zero local W=bH(U-O.Position)local X=W.Magnitude if X<0.05 then
return end local Y=bH(O.CFrame.LookVector).Unit local Z=bH(O.
AssemblyLinearVelocity)local _=Z.Magnitude local bX=_>3 and Z.Unit or Y local bY
=O:FindFirstChild('GroundSensor')local bZ=aB.getAnimator(N)local b_=O.Position
if bZ and typeof(bZ.visualOffset)=='Vector3'then b_+=bZ.visualOffset end local
b0=U-b_ local b1,b2=ac.pokeContact({x=b0.X,z=b0.Z,ballX=V.X,ballZ=V.Z,playerX=Z.
X*0.7,playerZ=Z.Z*0.7,time=aA.CONTACT,forwardX=Y.X,forwardZ=Y.Z})local b3=bH(U+
bH(V)*aA.CONTACT-b_)local b4=b3.Magnitude local b5=b4>0.01 and b3.Unit:Dot(Y)or
1 local b6=ac.pokeContact({x=b0.X,z=b0.Z,ballX=V.X,ballZ=V.Z,playerX=Z.X*0.7,
playerZ=Z.Z*0.7,time=aA.CONTACT+0.04,forwardX=Y.X,forwardZ=Y.Z})local b7=bZ and(
bZ.kick or(bZ.kickS and not bZ.kickS.done)or aA.active(bZ)or(bZ.body and bZ.body
.active))local b8=math.clamp(_*1.05,9,32)local b9=math.clamp(X/b8,0.08,0.45)
local ca=U+bH(V)*b9 local cb=O.Position+bX*b8*b9 local cc=false for cd,ce in
ipairs(ao:GetPlayers())do local cf=ce.Character local cg=bI(cf)if ce~=as and cg
and cf:GetAttribute('Team')==Q then local ch=bH(cg.Position-O.Position)local ci=
ch:Dot(bX)if ci>0 and ci<X+2 and(ch-bX*ci).Magnitude<2.5 then cc=true break end
end end local cd=bh(N)[1]local ce=false if cd then for cf,cg in ipairs(aC:
GetTagged('SoccerGoalFrame'))do if cg:IsA('BasePart')and math.abs(cg.Position.X-
cd.x)>100 then local ch=bH(cg.Position-O.Position)if ch.Magnitude<18 and ch.
Magnitude>0.01 and Y:Dot(ch.Unit)>0.65 then ce=true end end end end local cf=
workspace:GetServerTimeNow()local cg=tonumber(as:GetAttribute('PokeReadyAt'))or
0 local ch=tonumber(as:GetAttribute('SlideReadyAt'))or 0 local ci=bH(T.CFrame.
LookVector)local cj={playing=N:GetAttribute('BodyState')=='Animated'and N:
GetAttribute('Role')~='Goalkeeper',grounded=bY and bY.SensedPart~=nil,busy=b7
and true or false,opponentHasBall=true,unsafeOwnGoal=ce,ballHeight=U.Y-(aF.
groundBallY(U)-ay),maxHeight=aA.MAX_HEIGHT,pokeEnabled=aa.autoPoke,pokeReady=cf
>=cg,pokeDistance=b1,pokeRange=aA.MAX_REACH-0.6,facingDot=b2,minimumPokeDot=math
.cos(math.min(aA.MAX_TURN,math.rad(65))),nativePokeRange=aA.MAX_REACH-0.35,
nativePokeDistance=b4,nativePokeDot=b5,escapePokeDistance=b6,slideEnabled=aa.
autoSlide,slideReady=cf>=ch,speed=_,distance=X,slideDot=W.Unit:Dot(bX),
lateralError=(W-bX*W:Dot(bX)).Magnitude,fromBehind=ci.Magnitude>0.01 and ci.Unit
:Dot(W.Unit)>0.8,teammateInLane=cc,interceptDistance=bH(ca-cb).Magnitude}local
ck,cl=ab(cj)aK.defenseStatus=cl aK.lastDefenseState=cj if not ck then return end
local cm=as.PlayerScripts local cn=cm:FindFirstChild(ck=='poke'and'Poke'or
'Mannequin')local co=cn and cn:FindFirstChild(ck=='poke'and'Poke'or'Slide')if
not co or not cn.Enabled or type(firesignal)~='function'then return end bG=os.
clock()+0.3 local cp=ck=='poke'and cg or ch firesignal(co.Pressed)local cq=
tonumber(as:GetAttribute(ck=='poke'and'PokeReadyAt'or'SlideReadyAt'))or 0 if cq>
cp then bG=os.clock()+0.45 if ck=='poke'then aK.pokes=(aK.pokes or 0)+1 else aK.
slides=(aK.slides or 0)+1 end aK.defenseStatus=ck=='poke'and'Poke started'or
'Slide tackle started'end end function aK.updateTrajectory()local bX=aK.
previewPlan local bY=bI(as.Character)local bZ=aK.previewHeld and ap:
IsMouseButtonPressed(Enum.UserInputType.MouseButton1)local b_=bX and bX==aK.
previewShot and(bZ or os.clock()<(aK.previewUntil or 0))local b0=aa.
showTrajectory and aa.silentGoal and(bZ or b_)and not ap:GetFocusedTextBox()and
not ar.MenuIsOpen and a:IsAllowed()and bY and not(aP.busy or aP.chain or aP.
bicycle or aK.extraActive)and bX and bX.preview and(b_ or os.clock()-bX.created<
1.25)and(b_ or(bY.Position-bX.from).Magnitude<24)and(b_ or bX.curveDirection==aK
.curveDirection())and aK.inShootingRange()aZ.step(os.clock(),bX and bX.preview,
b0,bX and bX.curveDirection,bX)end table.insert(aL,aq.Heartbeat:Connect(function
(bX)aO.fastStep(bX)aP.tick()aQ.tick()aK.refreshTrajectory()bF+=bX if bF<0.1 then
return end bF=0 local bY=aF.getBall()if bY~=L then L=bY K(
'Ball reset; restart with possession')end bS()a4=bj()or a4 aK.updateRange()aO.
step()if not aK.cycling and a:IsAllowed()and not ap:GetFocusedTextBox()then
local bZ=type(getthreadidentity)=='function'and getthreadidentity()or nil if bZ
and type(setthreadidentity)=='function'then setthreadidentity(2)end local b_,b0=
pcall(aK.trickStep)if bZ and type(setthreadidentity)=='function'then
setthreadidentity(bZ)end if not b_ then aK.trickStatus=
'Trick contact unavailable'aK.lastTrickError=tostring(b0)a6=os.clock()+2 end end
aK.defenseStep()aK.updateTrajectory()H()if aT and not aV and not D then local bZ
=aT aT=nil if not aG.kickState()and not ap:IsMouseButtonPressed(Enum.
UserInputType.MouseButton1)then return end local b_=by(bZ)if b_ and b_.complete
then return end aV=true task.spawn(function()local b0,b1=pcall(aK.evaluate,bZ,
true)if aK.active then if b0 and b1 then a2(b1,true)elseif b0 then aK.status=
'No safe predicted goal path'else aK.status='Trajectory calculation unavailable'
end end aV=false end)end end))function aK.feedback()local bX=aK.lastPlan or aU
if bX and(type(bX.height)~='number'or type(bX.time)~='number'or type(bX.
clearance)~='number')then return aK.status..'\n\nAerial finish selected.'end if
not bX then return aK.status..'\n\nTap Shoot to plan its trajectory.'..(aa.
autoTricks and'\n\nTricks: '..(aK.trickStatus or'Waiting')or'')end return(bX.
curveDirection and('Curve direction: '..bX.curveDirection..'\n\n')or
'Smart curve direction\n\n')..(bX.legit and'Legit mode / mouse area\n\n'or'')..
string.format(
[[Curve  %+.0f / 70

Flight  %.2f s - %s

Goal height  %.0f%%

Clearance  %.1f studs

Candidates  %d]]
,bX.curve,bX.time,bX.airborne and'airborne'or'bounce / roll',bX.height*100,bX.
clearance,aK.candidates)end function aK.defenseFeedback()return string.format(
[[%s

Pokes started  %d

Slides started  %d

Native cooldowns and possession checks stay active.]]
,aK.defenseStatus or'Waiting for an opening',aK.pokes or 0,aK.slides or 0)end
function aK.cleanup()if not aK.active then return end aK.active=false local bX={
}local function bY(bZ,b_)local b0,b1=pcall(b_)if not b0 or b1==false then bX[#bX
+1]=bZ end end bY('trajectory',aZ.cleanup)bY('range',bn)bY('keeper',aO.cleanup)
bY('skills',aP.cleanup)bY('extras',aQ.cleanup)bY('opponents',function()aM:
cleanup()end)bY('budget',function()aX:invalidate()end)bY('bicycle render',
function()aq:UnbindFromRenderStep('ZeroHSelfBicycleGuide')end)bY('charge render'
,function()aq:UnbindFromRenderStep('ZeroHFullShotCharge')end)aT,aU=nil,nil table
.clear(aY)table.clear(a3)bY('cache',function()aW:clear()end)aK.pendingBicycleAim
=nil aK.pendingTrickPlan=nil aK.lastPlan=nil aK.aimTarget=nil aK.previewHeld=
false aK.previewPlan=nil aK.previewUntil=nil aK.previewShot=nil aK.
releasedPreviewPlan=nil aK.releasedPreviewAt=nil aK.committedPreviewPlan=nil aK.
committedPreviewAt=nil aK.chargingUntil=nil bb=false aK.binding=false bJ=nil a8=
nil a9=nil ba=nil if bf.handler==aK then bf.handler=nil end for bZ,b_ in ipairs(
aL)do bY('connection '..bZ,function()b_:Disconnect()end)end table.clear(aL)if aJ
.ZeroHRealSoccerControl==aK then aJ.ZeroHRealSoccerControl=nil end aK.
lastCleanupError=#bX>0 and table.concat(bX,', ')or nil aJ.ZeroHLastSoccerCleanup
={revision=aK.skillsRevision,failed=bX}return#bX==0 end return aK end B[
10773229738]=function()local aa=getgenv()local ab=h or getfenv().STATE local ac=
{}if aa.ZeroHAutoGreen then for ad,ae in ipairs({'enabled','usePercentage',
'percentage','autoBlock','autoSteal','stealInterval','defenseRange',
'preserveFakes','jumpersOnly','showHUD','timingOffset','autoDribble',
'dribbleInterval'})do ac[ae]=aa.ZeroHAutoGreen[ae]end end if aa.ZeroHAutoGreen
and aa.ZeroHAutoGreen.cleanup then aa.ZeroHAutoGreen.cleanup()end assert(game.
PlaceId==134954408729617,'ZeroH Hub: join Basketball Duels')local ad={enabled=
false,usePercentage=false,percentage=100,assisted=0,shots=0,autoBlock=false,
autoSteal=false,stealInterval=0.85,defenseRange=6,preserveFakes=true,jumpersOnly
=false,showHUD=true,timingOffset=0,autoDribble=false,dribbleInterval=0.65,blocks
=0,steals=0,graded=0,greens=0,history={}}for ae,af in pairs(ac)do ad[ae]=af end
aa.ZeroHAutoGreen=ad local ae,af={},{}local ag,ah=true,nil local ai,aj=nil,nil
local ak=nil local al=1/60 local function am(an,ao)local ap=an:Connect(ao)table.
insert(ae,ap)return ap end local function an(ao,ap,aq)local ar=ao[ap]if ab and
ab.override then ab.override(ao,ap,aq)else ao[ap]=aq end table.insert(af,
function()if ao[ap]==aq then ao[ap]=ar end end)end function ad.cleanup()if not
ag then return end ag=false ad.enabled=false ad.active=false for ao,ap in
ipairs(ae)do ap:Disconnect()end for ao=#af,1,-1 do af[ao]()end if ah then ah:
Destroy()end if aa.ZeroHAutoGreen==ad then aa.ZeroHAutoGreen=nil end end if ab
and ab.onCleanup then ab.onCleanup(ad.cleanup)end local ao=game:GetService(
'ReplicatedStorage'):WaitForChild('Iso',10)assert(ao,
'Basketball Duels modules unavailable')local ap=require(ao:FindFirstChild(
'Input')::any)local aq=require(ao:FindFirstChild('FX')::any)local ar=require(ao:
FindFirstChild('Sim')::any)local as=require(ao:FindFirstChild('Config')::any)
local at=Random.new()local function au()local av,aw,ax,ay=pcall(function()local
av=debug.getupvalue(ap.verbs.shootDown,1)if type(av)~='function'then return nil
end local aw=debug.getupvalue(av,1)local ax=debug.getupvalue(av,3)if type(aw)~=
'table'or type(aw.players)~='table'or type(ax)~='number'then return nil end
return aw,aw.players[ax],ax end)if av and aw and ax and type(ax.x)=='number'and
type(ax.y)=='number'then return aw,ax,ay end return nil end ad.context=au local
av,aw=-math.huge,-math.huge local function ax(ay,az,aA,aB)if not az or az.phase
~='live'or aA.out or aA.fall or(aA.stumble or 0)>0.2 then return end if(aA.z or
0)>0.1 or(aA.jumpT or-1)>=0 then return end local aC=az.ball local aD=aC and aC.
state=='held'and az.players[aC.owner]if not aD or aD.team==aA.team or aD.out
then return end local aE,aF=aD.x-aA.x,aD.y-aA.y local aG=math.sqrt(aE*aE+aF*aF)
if aG>ad.defenseRange then return end local aH=aD.gather local aI,aJ=false,false
for aK,aL in ipairs(ay.actions)do aI=aI or aL.t=='jump'aJ=aJ or aL.t=='tap'end
if ad.autoBlock and aH and type(aH.fill)=='number'and aH.fill>0 and(aH.t or 0)/
aH.fill>=0.45 and aB-av>=0.75 and az.time-(aA.landT or-9)>=0.4 and not aI then
table.insert(ay.actions,{t='jump'})av=aB ad.blocks=ad.blocks+1 elseif ad.
autoSteal and not aH and(aA.reachCd or 0)<=0 and not aJ and(aC.secure or 0)<=0
and aB-aw>=ad.stealInterval then table.insert(ay.actions,{t='tap'})aw=aB ad.
steals=ad.steals+1 end end ad.defend=ax local ay=-math.huge local function az(aA
,aB,aC,aD)if not ad.autoDribble or not aB or not aC or aB.phase~='live'then
return end if not aB.ball or aB.ball.state~='held'or aB.ball.owner~=aC.idx then
return end if aC.out or aC.fall or aC.gather or aC.move or(aC.stumble or 0)>0 or
(aC.z or 0)>0.1 or(aC.jumpT or-1)>=0 or(aC.moveCd or 0)>0 then return end if ap.
holding()or aD-ay<ad.dribbleInterval then return end if#aA.actions>0 then return
end table.insert(aA.actions,{t='cross',b=1,gap=aD-ay<=1 and aD-ay or nil})ay=aD
end ad.dribble=az local aA=ar.previewGather an(ar,'previewGather',function(aB,aC
,...)local aD=aA(aB,aC,...)if ai and aD and type(aD.fill)=='number'then ai.fill=
aD.fill ai.team=aC.team ai.gather=aD end return aD end)local aB=aq.meter an(aq,
'meter',function(aC,aD,aE,...)local aF,aG,aH=au()if aE and aC and aC.gather and
aG and(aC.idx or aC.team)==aH then aj={p=aC,at=os.clock()}end return aB(aC,aD,aE
,...)end)local aC=aq.flash an(aq,'flash',function(aD,...)local aE,aF,aG=au()if
aD and aG and(aD.pi or aD.team)==aG then local aH=os.clock()local aI=ad.history[
1]local aJ=aI and aH-aI.at<0.65 if aJ then if aI.grade=='GREEN'then ad.greens=ad
.greens-1 end else ad.graded=ad.graded+1 end if aD.grade=='GREEN'then ad.greens=
ad.greens+1 end local aK={grade=tostring(aD.grade or'?'),ms=aD.ms,at=aJ and aI.
at or aH}if aJ then ad.history[1]=aK else table.insert(ad.history,1,aK)end if#ad
.history>6 then table.remove(ad.history)end ad.lastResult=aK end return aC(aD,
...)end)local aD=ap.poll an(ap,'poll',function(...)local aF=aD(...)if not ag
then return aF end local aG=os.clock()if ak then al=math.clamp(aG-ak,1/240,0.1)
end ak=aG local aH,aI,aJ=au()ax(aF,aH,aI,aG)az(aF,aH,aI,aG)local aK=nil for aL,
aM in ipairs(aF.actions)do if aM.t=='holdStart'then aj=nil ad.shots=ad.shots+1
ai={at=aM.at or aG,selected=ad.enabled and(not ad.usePercentage or at:
NextNumber(0,100)<ad.percentage),released=false}elseif aM.t=='holdEnd'then aK=aM
end end local aL=ai if not aL then return aF end if not ad.enabled or(aH and aH.
phase~='live')then aL.selected=false end if aL.released then for aM=#aF.actions,
1,-1 do if aF.actions[aM].t=='holdEnd'then table.remove(aF.actions,aM)end end if
aG-aL.at>2 then ai=nil end return aF end if not aL.selected then if aK then ai=
nil end return aF end local aM=aj and aG-aj.at<0.15 and aj.p local aN=(aI and aI
.gather)or(aM and aM.gather)or aL.gather if ad.jumpersOnly and aN and(aN.layup
or(aN.fin and aN.fin~='jumper'))then aL.selected=false if aK then ai=nil end
return aF end if aN and aN.oop then aL.selected=false return aF end if ad.
preserveFakes and aK and(tonumber(aK.held)or aG-aL.at)<0.16 then ai=nil return
aF end local aO=aL.fill or(aN and aN.fill)local aP=type(aO)=='number'and math.
clamp(aO*as.FE+ad.timingOffset/1000,0,aO*1.3)if not aP then if aK or aG-aL.at>
1.8 then ai=nil end return aF end for aQ=#aF.actions,1,-1 do if aF.actions[aQ].t
=='holdEnd'then table.remove(aF.actions,aQ)end end local aQ=aG-aL.at local aR=
math.min(al*0.5,0.012)if aQ+aR>=aP or aQ>1.8 then ap.verbs.shootUp()aL.released=
true ad.assisted=ad.assisted+1 ad.lastRelease={held=aP,fill=aO,at=aG,elapsed=aQ,
previewFill=aL.fill}local aS=aJ or(aI and aI.team)or aL.team if aS then aq.shown
={team=aS,t=aP,at=aG}end aL.releaseAction={t='holdEnd',held=aP}aL.target=aP
table.insert(aF.actions,aL.releaseAction)end return aF end)local aF,aG=pcall(
function()local aF=game:GetService('ReplicatedStorage'):FindFirstChild(
'Packages')assert(aF,'Game packages unavailable')local aG=require(aF:
FindFirstChild('Core')::any)return aG.GetService('S_DuelGame').DuelIn end)if aF
and type(aG)=='table'and type(aG.Fire)=='function'then local aH=aG.Fire an(aG,
'Fire',function(aI,aJ,aK,aL,...)if ag and ai and ai.released and ai.
releaseAction then for aM,aN in ipairs(aL or{})do if aN==ai.releaseAction and aN
.t=='holdEnd'then aN.held=ai.target ad.lastRelease.sentHeld=aN.held ad.
lastRelease.sentAt=os.clock()end end end return aH(aI,aJ,aK,aL,...)end)end ad.
active=true function ad.disableAll()ad.enabled=false ad.autoBlock=false ad.
autoSteal=false ad.autoDribble=false if ai then ai.selected=false end end
function ad.resetStats()ad.assisted=0 ad.shots=0 ad.blocks=0 ad.steals=0 ad.
greens=0 ad.graded=0 ad.history={}ad.lastResult=nil end function ad.feedback()
local aH,aI=au()local aJ={}if aH and aI and aH.phase=='live'then local aK,aL,aM,
aN,aO=pcall(ar.greenWindow,aH,aI)if aK and type(aL)=='number'and type(aM)==
'number'and type(aN)=='number'then table.insert(aJ,string.format(
'Range: %.1f ft  /  Contest: %.0f%%',aN,aM*100))local aP=aI.gather if aP and
type(aP.fill)=='number'then local aQ=math.clamp(aP.fill*as.FE+ad.timingOffset/
1000,0,aP.fill*1.3)table.insert(aJ,string.format(
'Target: %d ms  /  Window: +/- %d ms',aQ*1000,aL*aP.fill*1000))else table.
insert(aJ,'Hold shoot to see the timing window')end if aO then table.insert(aJ,
'OUT OF RANGE')end else table.insert(aJ,'Shot info unavailable for this state')
end else table.insert(aJ,'Waiting for a live game')end table.insert(aJ,string.
format('Assists: %d  /  Greens: %d of %d',ad.assisted,ad.greens,ad.graded))table
.insert(aJ,string.format('Defense: %d blocks / %d steals',ad.blocks,ad.steals))
local aK={}for aL=1,math.min(3,#ad.history)do local aM=ad.history[aL]table.
insert(aK,aM.grade..(type(aM.ms)=='number'and string.format(' (%d ms)',aM.ms)or
''))end table.insert(aJ,#aK>0 and table.concat(aK,' / ')or
'No release feedback yet')return table.concat(aJ,'\n')end return ad end local 
function aa()if game.GameId>0 then for ab,ac in ipairs(m)do if ac.universeId==
game.GameId then return ac end end end if game.PlaceId>0 then for ab,ac in
ipairs(m)do if ac.placeId==game.PlaceId then return ac end end end end local ab=
aa()local ac=not ab and game.PlaceId>0 if ac then ab={id=game.GameId>0 and
tostring(game.GameId)or('place:'..tostring(game.PlaceId)),universeId=game.GameId
>0 and game.GameId or nil,placeId=game.PlaceId,name='Current game',genre='Other'
,color='#4E3B7F'}table.insert(m,ab)end local ad={[10563114921]=12515455924,[
994732206]=65822190802,[1686885941]=90054350567,[383310974]=45613149171,[
10766972131]=574182700,[7326934954]=30803114399,[7660436108]=178752691,[
6035872082]=19617631951,[3317771874]=2740354081,[6701277882]=4851720188,[
3183403065]=2722047365,[66654135]=32580758154,[5569032992]=8136314150,[
5750914919]=5209307575,[10765288803]=516909349,[10773618503]=144190355,[
10778869268]=36968887,[10629695169]=78934200,[601130232]=4733642072,[3508322461]
=8102319173,[2711375305]=8433446305,[5361032378]=2339679896,[4658598196]=
1271716847,[6739698191]=1789119063,[5203828273]=11438899718,[10775182046]=
46442919,[3647333358]=9569499573,[3808081382]=19752152750,[1451439645]=
4134503966,[7529591378]=180184429,[6331902150]=6013039915,[10774784939]=31004946
,[10772066587]=121076919,[4778845442]=6288732258,[10774071683]=20341556,[
10770526777]=52786630,[6931042565]=4223160990,[2668101271]=3803098605,[
7709344486]=74652670443,[10770604649]=73478023,[10770730129]=116126285,[
4839802560]=4181296331,[1202096104]=3494643783,[8172250815]=58126857,[
10773416193]=46309222,[0]=0,[10155360168]=394097999,[10701622575]=34838306,[
10774051115]=39533240,[8178086002]=219605822,[10774303559]=21399617,[10762636904
]=185228278,[3240075297]=9055920292,[703124385]=29555012277,[7436755782]=
36044155622,[9167377564]=467685936,[2619619496]=11884236299,[1831550657]=
2327879848,[7671049560]=1071058362,[5995470825]=1466409093,[10769851460]=
52590390,[10769671316]=211031906,[10773149360]=49221211,[0]=0,[10764627709]=
338764755,[10771421858]=397453239,[7089588429]=722167258,[10775759810]=14431198,
[10774759040]=7455025,[10740316645]=44915440,[10773487349]=30720002,[10773971368
]=21948436,[10771053183]=30253197,[4777817887]=6573720631,[9469309118]=12654420,
[574085635]=4813,[9978329815]=625437447,[5595353122]=166942395,[10775016983]=
27949068,[10774810800]=57959112,[2936053166]=2423298373,[10771533429]=22706913,[
10769941703]=61775434,[7018190066]=6690575618,[10771881861]=34538869,[9584852943
]=6769171329,[4342047058]=647335606,[10775160561]=13041669,[1176784616]=
5115384014,[10222476236]=108100009,[10733617110]=86841050,[7554119808]=546834904
,[10774497765]=15138532,[10638886777]=74077162,[10004244222]=1989805168,[
6765805766]=1371880063,[9796898051]=105459596,[3310460039]=4830646129,[88070565]
=10184438839,[65241]=4574156551,[10776342404]=587820,[10776692342]=25969916,[
10770730129]=117923617,[10773229738]=31375389,[10765771014]=12208,[10626746750]=
2243455,[10495391267]=10493784,[10741302505]=10261929,[10268960646]=50102328}for
ae,af in ipairs(m)do af.visits=ad[af.universeId]end local ae={'All genres'}local
af={}for ag,ah in ipairs(m)do ah.name=ah.name:gsub('^%[%s*%]%s*',''):gsub(
'%s*%[%s*%]$','')if not af[ah.genre]then af[ah.genre]=true table.insert(ae,ah.
genre)end end table.sort(ae,function(ag,ah)if ag=='All genres'then return true
end if ah=='All genres'then return false end return ag<ah end)local function ag(
ah)local ai=Color3.fromHex(ah)local function aj(ak)return ak<=0.04045 and ak/
12.92 or((ak+0.055)/1.055)^2.4 end return Color3.new(aj(ai.R),aj(ai.G),aj(ai.B))
end local ah={palettes={['Vice Sunset']={panel='#211A30',deep='#11121F',surface=
'#29233B',border='#4C3D61',ink='#FFF4FB',muted='#C5B9D6',accent='#FFB3D5',
selected='#422E4F',sidebar='#191625'},Aurora={panel='#211F38',deep='#101321',
surface='#252A40',border='#434963',ink='#F4F2FF',muted='#B8C0DB',accent=
'#C8B7FF',selected='#39324F',sidebar='#171A2B'},Green={panel='#19251F',deep=
'#0D1411',surface='#202E25',border='#3D5343',ink='#EFF8EC',muted='#B7C9B9',
accent='#B6E889',selected='#2D4028',sidebar='#141E18'},Black={panel='#141416',
deep='#08090B',surface='#1C1D21',border='#373940',ink='#F3F4F6',muted='#B4B7C1',
accent='#E0E3EA',selected='#2C2E35',sidebar='#111214'}},utilities={antiIdle=
false,infiniteJump=false},connections={},metadataStatus=
'Play counts updated 5 Dec 2026',universalStatus={},section='Shooting'}local ai=
{}for aj,ak in pairs(ah.palettes['Vice Sunset'])do ai[aj]=ag(ak)end local aj={
page='Game library',genre='All genres',sort='Most plays',themeName='Vice Sunset'
,query='',favorites={},appearance='Glass',reopen='Last page',universal={antiAfk=
true,walkSpeed='16',jumpPower='50',infiniteJump=false},draft={text='',saved=nil}
}local ak=game:GetService('HttpService')local al='ZeroH-settings-'..tostring(i.
UserId)..'.json'local am=_G if type(getgenv)=='function'then local an,ao=pcall(
getgenv)if an and type(ao)=='table'then am=ao end end local an='ZeroHSettings_'
..tostring(i.UserId)local ao='Session only (executor file API unavailable)'local
ap=type(writefile)=='function'and type(readfile)=='function'local aq=function()
end local function ar(as)if type(as)~='table'then return as end local at={}for
au,av in pairs(as)do at[au]=ar(av)end return at end local function as(at,au)if
type(at)~=type(au)then return false end if type(at)~='table'then return at==au
end for av,aw in pairs(at)do if not as(aw,au[av])then return false end end for
av in pairs(au)do if at[av]==nil then return false end end return true end local 
function at(au)return type(au)=='number'and au==au and math.abs(au)<math.huge
end local function au(av,aw)if type(aw)~='table'then return end for ax,ay in
pairs(av)do local az=aw[ax]if type(ay)=='table'then au(ay,az)elseif type(ay)==
type(az)and(type(az)~='number'or at(az))then av[ax]=az end end end local 
function av()if type(readfile)~='function'then return nil end for aw,ax in
ipairs({al,al..'.bak'})do local ay,az=pcall(readfile,ax)if ay and type(az)==
'string'then local aA,aB=pcall(ak.JSONDecode,ak,az)if aA and type(aB)=='table'
and aB.version==1 and aB.userId==i.UserId then return aB end end end end local
aw=am[an]local ax=type(aw)=='table'and aw.version==1 and aw.userId==i.UserId and
aw or av()or{}au(aj,ax.hub)if type(ax.utilities)=='table'then ah.utilities.
antiIdle=ax.utilities.antiIdle==true end if am.ZeroHAwayKeepAlive==true then ah.
utilities.antiIdle=true end local ay={['Game library']=true,['Universal scripts'
]=true,Overview=true,Favorites=true,Universal=true,['Basketball Duels']=true,[
'Throw Food Tools']=true,['Mining tools']=true,Themes=true,Editor=true,Settings=
true,['Session tools']=true,['Ragdoll Soccer']=true,['Snipe For Animals']=true}
if not ay[aj.page]then aj.page='Game library'end if aj.appearance~='Glass'and aj
.appearance~='Solid'then aj.appearance='Glass'end if aj.reopen~='Last page'and
aj.reopen~='Game library'and aj.reopen~='Overview'then aj.reopen='Last page'end
if aj.sort=='Popular'then aj.sort='Most plays'end if not table.find({
'Most plays','Name A-Z','Favorites first'},aj.sort)then aj.sort='Most plays'end
if not ah.palettes[aj.themeName]then aj.themeName='Vice Sunset'end for az,aA in
pairs(ah.palettes[aj.themeName])do ai[az]=ag(aA)end if not table.find(ae,aj.
genre)then aj.genre='All genres'end if not table.find({'8','16','24','32'},aj.
universal.walkSpeed)then aj.universal.walkSpeed='16'end if not table.find({'25',
'50','75','100'},aj.universal.jumpPower)then aj.universal.jumpPower='50'end if
type(ax.hub)=='table'then local az=ax.hub if type(az.favorites)=='table'then for
aA,aB in pairs(az.favorites)do if type(aA)=='string'and aA:match('^%d+$')and
type(aB)=='boolean'then aj.favorites[aA]=aB end end end if type(az.draft)==
'table'and type(az.draft.saved)=='string'then aj.draft.saved=az.draft.saved end
end local az={autoTrain=false,autoBoost=false,autoSnipe=false,autoIceMoths=false
,autoBuyDummy=false,autoBuyGun=false,autoBuySlots=false,autoEquip=false,
autoEquipGun=false,autoSell=false,showHUD=true,fastCatches=true,fpsBoost=false,
disable3D=false,autoRewards=false,sessionStats=true,priority='Income',zone=
'Best reachable',upgradeOrder='Dummy first',trainSeconds=30,snipeSeconds=30,
shotInterval=0.35,minimumIncome=0,reserve=0}au(az,ax.animals)for aA,aB in pairs(
{trainSeconds={5,300},snipeSeconds={5,300},shotInterval={0.35,5},minimumIncome={
0,1e30},reserve={0,1e30}})do az[aA]=math.clamp(az[aA],aB[1],aB[2])end if not
table.find({'Income','Rarest','Uncaught species'},az.priority)then az.priority=
'Income'end if not table.find({'Dummy first','Gun first','Slots first'},az.
upgradeOrder)then az.upgradeOrder='Dummy first'end local aA={silentGoal=false,
automatic=true,legitMode=false,legitCurveStrength=70,precision=true,autoCurve=
true,avoidKeeper=true,preferCurve=true,shotRange=220,curveStrength=35,
targetHeight=72,cycleEnabled=true,cycleKey='F6',goalieCycleKey='F7',selfLobKey=
'F8',rainbowKey='F9',chainSetupKey='F10',bicycleKey='F11',chainSetupStyle=
'Mixed',flickKey='F4',comboKey='F5',finishKey='F12',finishChoice='Auto',
tapHoldLob=true,airRecovery=false,chainHeaders=true,autoPoke=false,autoSlide=
false,showRange=true,showTrajectory=true,autoKeeper=false,autoDribble=false,
autoTricks=false,resumeOnTeleport=true,aerialCombos=false,aerialSetup='Lob',
aerialCurveMode='Auto',aerialCurveStrength=55,aerialStartKey='N',aerialHeaderKey
='F2',aerialVolleyKey='F3'}au(aA,ax.soccer)aA.legitMode=aA.legitMode==true aA.
legitCurveStrength=math.clamp(aA.legitCurveStrength,0,70)aA.shotRange=math.
clamp(tonumber(aA.shotRange)or 220,20,300)aA.curveStrength=math.clamp(tonumber(
aA.curveStrength)or 35,0,70)aA.targetHeight=math.clamp(tonumber(aA.targetHeight)
or 72,25,85)local aB,aC=pcall(function()return Enum.KeyCode[aA.cycleKey]end)if
not aB or not aC or aC==Enum.KeyCode.Unknown then aA.cycleKey='F6'end local aD,
aF=pcall(function()return Enum.KeyCode[aA.goalieCycleKey]end)if not aD or not aF
or aF==Enum.KeyCode.Unknown or aA.goalieCycleKey==aA.cycleKey then aA.
goalieCycleKey=aA.cycleKey=='F7'and'F8'or'F7'end local aG={[aA.cycleKey]=true,[
aA.goalieCycleKey]=true}for aH,aI in ipairs({'selfLobKey','rainbowKey',
'chainSetupKey','bicycleKey','flickKey','comboKey','finishKey','aerialStartKey',
'aerialHeaderKey','aerialVolleyKey'})do local aJ,aK=pcall(function()return Enum.
KeyCode[aA[aI] ]end)if not aJ or not aK or aK==Enum.KeyCode.Unknown or aG[aA[aI]
]then for aL,aM in ipairs({'F8','F9','F10','F11','F12','F5','F4','F3','F2','F1'}
)do if not aG[aM]then aA[aI]=aM break end end end aG[aA[aI] ]=true end if not
table.find({'Mixed','Lob','Rainbow'},aA.chainSetupStyle)then aA.chainSetupStyle=
'Mixed'end if not table.find({'Auto','Bicycle','Volley','Header'},aA.
finishChoice)then aA.finishChoice='Auto'end aA.aerialCombos=aA.aerialCombos==
true aA.aerialSetup=aA.aerialSetup=='Rainbow'and'Rainbow'or'Lob'if not table.
find({'Auto','Left','Right','Straight'},aA.aerialCurveMode)then aA.
aerialCurveMode='Auto'end aA.aerialCurveStrength=math.clamp(tonumber(aA.
aerialCurveStrength)or 55,0,70)local aH={enabled=false,usePercentage=false,
percentage=100,autoBlock=false,autoSteal=false,stealInterval=0.85,defenseRange=6
,preserveFakes=true,jumpersOnly=false,showHUD=true,timingOffset=0,autoDribble=
false,dribbleInterval=0.65}au(aH,ax.basketball)local aI={percentage={0,100},
stealInterval={0.75,2},defenseRange={2,8},timingOffset={-100,100},
dribbleInterval={0.35,1.5}}for aJ,aK in pairs(aI)do aH[aJ]=math.clamp(aH[aJ],aK[
1],aK[2])end if ap then ao='Autosave ready'end local function aJ(aK,aL,aM)local
aN=Instance.new(aK)for aO,aP in pairs(aM)do aN[aO]=aP end aN.Parent=aL return aN
end local function aK(aL,aM,aN,aO)local aP=e:Create(aL,TweenInfo.new(aM,aO or
Enum.EasingStyle.Quint,Enum.EasingDirection.Out),aN)aP:Play()return aP end local 
function aL(aM,aN,aO)aJ('UICorner',aM,{CornerRadius=UDim.new(0,aN)})if aO then
aJ('UIStroke',aM,{ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=aO})end
return aM end local function aM(aN,aO,aP,aQ)aJ('UIGradient',aN,{Color=
ColorSequence.new(aO,aP),Rotation=aQ})end local function aN(aO,aP,aQ)return aJ(
'Frame',aO,{Name=aP,BorderSizePixel=0,BackgroundColor3=aQ or Color3.new(1,1,1),
BackgroundTransparency=aQ and 0 or 1})end local function aO(aP,aQ,aR,aS,aT)
return aJ('TextLabel',aP,{Name=aQ,BackgroundTransparency=1,Text=aQ,TextColor3=aT
or ai.ink,FontFace=Font.fromEnum(aS or Enum.Font.GothamMedium),TextSize=aR,
TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd})
end local function aP(aQ,aR,aS,aT,aU,aV)local aW=aS=='On'or aS=='Off'local aX=
aL(aJ('TextButton',aQ,{Name=aR,Text=aW and''or aS,TextColor3=aU and ai.deep or
ai.ink,FontFace=Font.fromEnum(aU and Enum.Font.GothamBold or Enum.Font.
GothamMedium),TextSize=12,TextTruncate=Enum.TextTruncate.AtEnd,AutoButtonColor=
false,BackgroundColor3=aU and ai.accent or ai.surface,BorderSizePixel=0}),10,not
aV and not aW and(aU and ai.accent or ai.border)or nil)aX:SetAttribute(
'ZeroHControl',true)local aY=aX:FindFirstChildOfClass('UIStroke')if aY then aY.
Transparency=aU and 0.55 or 0.2 end if not aV and not aW then aJ('UIGradient',aX
,{Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(229,229,235)),
Rotation=90})end aX.Activated:Connect(function(...)if a:IsAllowed()then task.
spawn(aT,...)end end)local aZ=(aV or aW)and 1 or 0 aX.BackgroundTransparency=aZ
if aW then aX:SetAttribute('ToggleState',aS=='On')local a_=aL(aN(aX,
'Switch track',aS=='On'and ai.accent or ai.border),12)a_.Size=UDim2.fromOffset(
42,24)a_.AnchorPoint=Vector2.new(0.5,0.5)a_.Position=UDim2.fromScale(0.5,0.5)
local a0=aL(aN(a_,'Thumb',aS=='On'and ai.deep or ai.ink),9)a0.Size=UDim2.
fromOffset(18,18)a0.Position=UDim2.fromOffset(aS=='On'and 21 or 3,3)aX.
MouseEnter:Connect(function()aK(a_,0.14,{BackgroundColor3=(aS=='On'and ai.accent
or ai.border):Lerp(ai.ink,0.12)})end)aX.MouseLeave:Connect(function()aK(a_,0.18,
{BackgroundColor3=aS=='On'and ai.accent or ai.border})end)end if aR:match(
'^Reset')or aR:match('^Disable')or aR:match('^Unload')then aJ('UISizeConstraint'
,aX,{MaxSize=Vector2.new(200,48)})end aX.MouseEnter:Connect(function()if not aW
then aK(aX,0.14,{BackgroundTransparency=aV and 0.7 or 0,BackgroundColor3=(aU and
ai.accent or ai.surface):Lerp(ai.ink,0.05)})end if aY then aK(aY,0.14,{
Transparency=0})end end)aX.MouseLeave:Connect(function()if not aW then aK(aX,
0.18,{BackgroundTransparency=aZ,BackgroundColor3=aU and ai.accent or ai.surface}
)end if aY then aK(aY,0.18,{Transparency=aU and 0.55 or 0.2})end end)aX.
MouseButton1Down:Connect(function()if aX.Interactable and not aW then aK(aX,0.08
,{BackgroundColor3=(aU and ai.accent or ai.surface):Lerp(ai.deep,0.13)})end end)
aX.MouseButton1Up:Connect(function()if not aW then aK(aX,0.14,{BackgroundColor3=
aU and ai.accent or ai.surface})end end)return aX end local function aQ(aR,aS,aT
,aU,aV)aR.Position=UDim2.fromOffset(aS,aT)aR.Size=UDim2.fromOffset(aU,aV)return
aR end local aR={palette={{10,2,15,3,18,7,18,10,15,12,12,12,11,14,12,16,10,18,5,
17,2,13,2,7,5,3,10,2},{5,8,6,8},{9,5,10,5},{14,7,15,7}},studio={{3,6,10,2,17,6,
17,14,10,18,3,14,3,6,10,10,17,6},{10,10,10,18}},arena={{10,2,18,10,10,18,2,10,10
,2},{10,7,13,10,10,13,7,10,10,7}},speedway={{3,15,12,5},{8,16,17,6},{2,10,6,6}},
harbor={{2,8,6,10,10,8,14,10,18,8},{2,13,6,15,10,13,14,15,18,13}},up={{6,12,10,8
,14,12}},down={{6,8,10,12,14,8}},check={{4,10,8,14,16,6}},play={{6,4,15,10,6,16,
6,4}},search={{11,12,16,17}},home={{2,9,10,2,18,9},{4,8,4,17,16,17,16,8},{8,17,8
,12,12,12,12,17}},library={{3,4,8,4,8,9,3,9,3,4},{12,4,17,4,17,9,12,9,12,4},{3,
12,8,12,8,17,3,17,3,12},{12,12,17,12,17,17,12,17,12,12}},sliders={{4,3,4,8},{4,
11,4,17},{1,9,7,9},{10,3,10,11},{10,14,10,17},{7,12,13,12},{16,3,16,6},{16,9,16,
17},{13,7,19,7}},editor={{6,5,2,10,6,15},{14,5,18,10,14,15},{12,3,8,17}},
settings={{10,2,17,6,17,14,10,18,3,14,3,6,10,2},{10,7,13,10,10,13,7,10,10,7}},
menu={{3,5,17,5},{3,10,17,10},{3,15,17,15}},back={{13,4,7,10,13,16}},hide={{4,10
,16,10}},star={{10,2,12.5,7,18,8,14,12,15,18,10,15,5,18,6,12,2,8,7.5,7,10,2}},
key={{3,7,6,4,10,4,13,7,13,10,10,13,6,13,3,10,3,7},{12,12,18,18,18,15},{16,16,16
,13}}}local function aS(aT,aU,aV,aW,aX)local aY=aQ(aN(aT,aU..' icon'),aV,aW,20,
20)for aZ,a_ in ipairs(aR[aU])do for a0=1,#a_-2,2 do local a1,a2,a3,a4=a_[a0],a_
[a0+1],a_[a0+2],a_[a0+3]local a5=Vector2.new(a3-a1,a4-a2).Magnitude local a6=aN(
aY,'Stroke',aX or ai.accent)a6.AnchorPoint=Vector2.new(0.5,0.5)aQ(a6,(a1+a3)/2,(
a2+a4)/2,a5+1,1.5)a6.Rotation=math.deg(math.atan2(a4-a2,a3-a1))end end if aU==
'search'then aL(aQ(aN(aY,'Lens'),3,3,10,10),5,ai.accent)end return aY end local 
function aT(aU)if type(aU)~='number'then return'Plays unavailable'end if aU>=1e9
then return('%.1fB plays'):format(aU/1e9)end if aU>=1e6 then return(
'%.1fM plays'):format(aU/1e6)end if aU>=1e3 then return('%.1fK plays'):format(aU
/1e3)end return('%d plays'):format(aU)end local function aU(aV,aW,aX,aY)local aZ
=aL(aN(aV,'Profile icon',Color3.new(1,1,1)),10)aQ(aZ,aX,aY,42,42)aM(aZ,ag(aW.
color),ai.selected,45)aS(aZ,aR[aW.id]and aW.id or'studio',11,11)if aW.universeId
or aW.iconAssetId then aL(aJ('ImageLabel',aZ,{Name='Game artwork',
BackgroundTransparency=1,Image=aW.universeId and('rbxthumb://type=GameIcon&id='
..tostring(aW.universeId)..'&w=150&h=150')or('rbxassetid://'..tostring(aW.
iconAssetId)),Size=UDim2.fromScale(1,1),ScaleType=Enum.ScaleType.Crop}),10)end
return aZ end local function aV(aW,aX)return aJ('UIListLayout',aW,{SortOrder=
Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,aX)})end local function aW(aX,aY)
aJ('UIPadding',aX,{PaddingTop=UDim.new(0,aY),PaddingBottom=UDim.new(0,aY),
PaddingLeft=UDim.new(0,aY),PaddingRight=UDim.new(0,aY)})end local function aX(aY
,aZ)return aJ('ScrollingFrame',aY,{Name=aZ,BackgroundTransparency=1,
BorderSizePixel=0,CanvasSize=UDim2.fromOffset(0,0),AutomaticCanvasSize=Enum.
AutomaticSize.Y,ScrollingDirection=Enum.ScrollingDirection.Y,
VerticalScrollBarInset=Enum.ScrollBarInset.Always,ScrollBarThickness=4,
ScrollBarImageColor3=ag('#586B9A')})end local aY=aJ('ScreenGui',j,{Name=k,
ResetOnSpawn=false,ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets,
SafeAreaCompatibility=Enum.SafeAreaCompatibility.None,DisplayOrder=100,
ZIndexBehavior=Enum.ZIndexBehavior.Sibling})if game.GameId==10776692342 then aY:
SetAttribute('UiRole','Always')end local aZ=h if aZ and type(aZ.onCleanup)==
'function'then aZ.onCleanup(function()if aY.Parent then aY:Destroy()end end)end
aY:SetAttribute('CatalogCount',n)local a_=aJ('BindableFunction',aY,{Name=
'Cleanup connected tools'})a_.OnInvoke=function(a0)aY:SetAttribute(
'AnimalSniperLoaded',false)aY:SetAttribute('SoccerLoaded',false)aY:SetAttribute(
'BasketballLoaded',false)if ah.stopFood then ah.stopFood()end if a0 and ah.
resetUtilities then ah.resetUtilities()elseif ah.cleanup then ah.cleanup()end
aq()if y then y.cleanup()y=nil end if z then z.cleanup()z=nil end if v then v.
cleanup()v=nil end end local function a0()return aY.Parent==j end local a1=aN(aY
,'Safe area')a1.Size=UDim2.fromScale(1,1)local a2=aL(aN(a1,'Glass hub',Color3.
new(1,1,1)),26,ai.border)a2.Active=true a2.Visible=false a2.ClipsDescendants=
true a2.AnchorPoint=Vector2.new(0.5,0.5)a2.Position=UDim2.fromScale(0.5,0.5)aM(
a2,ai.panel,ai.deep,55)local a3=type(ax.window)=='table'and ax.window or{}local
a4=Vector2.new(at(a3.x)and math.clamp(a3.x,-10000,10000)or 0,at(a3.y)and math.
clamp(a3.y,-10000,10000)or 0)local a5,a6,a7 local function a8(a9)local ba=a1.
AbsoluteSize local bb=6 local bc=math.max(0,(ba.X-a2.Size.X.Offset)*0.5-bb)local
bd=math.max(0,(ba.Y-a2.Size.Y.Offset)*0.5-bb)a4=Vector2.new(math.clamp(a9.X,-bc,
bc),math.clamp(a9.Y,-bd,bd))a2.Position=UDim2.new(0.5,a4.X,0.5,a4.Y)end local a9
=aL(aN(a2,'Header',ai.sidebar),26)a9.ZIndex=2 ah.headerFill=aN(a9,
'Square header edge',ai.sidebar)ah.headerFill.Position=UDim2.new(0,0,1,-26)ah.
headerFill.Size=UDim2.new(1,0,0,26)local ba=aN(a9,'Window drag area')ba.Active=
true local bb=aL(aJ('TextButton',a2,{Name='Dismiss navigation',Text='',
AutoButtonColor=false,Selectable=false,BackgroundColor3=ag('#080910'),
BackgroundTransparency=0.42,BorderSizePixel=0,Size=UDim2.fromScale(1,1),ZIndex=3
,Visible=false}),20)local bc=aL(aN(a2,'Sidebar',ai.sidebar),20)bc.ZIndex=4 bc.
Active=true local bd=aN(bc,'Square inner edge',ai.sidebar)bd.Position=UDim2.
fromOffset(26,0)bd.Size=UDim2.new(1,-26,1,0)ah.sidebarTop=aQ(aN(bc,
'Square sidebar top',ai.sidebar),0,0,26,26)local be=aX(bc,'Navigation')be.
ScrollBarThickness=2 be.AutomaticCanvasSize=Enum.AutomaticSize.None local bf=aX(
a2,'Page content')local bg=aJ('Frame',a2,{Name='Page transition',
BackgroundTransparency=1,BorderSizePixel=0})bf.Parent=bg local bh=aJ('UIScale',
a2,{Scale=1})local bi=aL(aO(bc,'Z',22,Enum.Font.GothamBold,ag('#181B3B')),10)bi.
BackgroundTransparency=0 bi.BackgroundColor3=Color3.new(1,1,1)bi.TextXAlignment=
Enum.TextXAlignment.Center aM(bi,ag('#FFD0B5'),ag('#BAA5F5'),45)local bj=aO(bc,
'Zeroh Script Hub',14,Enum.Font.GothamBold)local bk=aO(ba,'Game library',24,Enum
.Font.GothamBold)local bl=aN(a2,'Header divider',ai.border)bl.ZIndex=2 local bn=
aN(bc,'Navigation divider',ai.border)local bo=aN(a2,'Dialog layer',ag('#080B16')
)bo.Size=UDim2.fromScale(1,1)bo.ZIndex=5 bo.BackgroundTransparency=0.26 bo.
Active=true bo.Visible=false local function bp()bo.Visible=false bo:
ClearAllChildren()end local function bq(br,bs,bt,bu)bp()local bv=aL(aX(bo,
'Dialog'),14,ai.border)bv.BackgroundTransparency=0 bv.BackgroundColor3=ai.
surface bv.AnchorPoint=Vector2.new(0.5,0.5)bv.Position=UDim2.fromScale(0.5,0.5)
local bw=bu and bu.link local bx=bu and bu.action local by=bu and bu.
secondaryAction local bz=math.min(376,a2.AbsoluteSize.X-24)local bA=(bw or bx)
and bz<260 local bB=bA and 260 or((bw or bx)and 218 or(bt and 216 or 176))if by
then bB+=56 end bv.Size=UDim2.fromOffset(bz,math.min(bB,a2.AbsoluteSize.Y-24))
aW(bv,16)aV(bv,12)local bC=aO(bv,br,19,Enum.Font.GothamBold)bC.Size=UDim2.new(1,
0,0,24)if bt then local bD=aO(bv,bt,13,Enum.Font.GothamMedium,ai.accent)bD.Size=
UDim2.new(1,0,0,18)bD.LayoutOrder=1 end local bD=aO(bv,bs,14,Enum.Font.
GothamMedium,ai.muted)bD.Size=UDim2.new(1,0,0,20)bD.AutomaticSize=Enum.
AutomaticSize.Y bD.TextWrapped=true bD.TextTruncate=Enum.TextTruncate.None bD.
LayoutOrder=2 local bE=aN(bv,'Dialog actions')bE.Size=UDim2.new(1,0,0,bA and 96
or 44)bE.LayoutOrder=4 local bF if bw then local bG=aL(aJ('TextBox',bv,{Name=
'Channel URL',Text=bw,TextEditable=false,ClearTextOnFocus=false,TextXAlignment=
Enum.TextXAlignment.Left,TextSize=13,FontFace=Font.fromEnum(Enum.Font.
GothamMedium),TextColor3=ai.ink,BackgroundColor3=ai.deep,Size=UDim2.new(1,0,0,42
),LayoutOrder=3}),8,ai.border)aJ('UIPadding',bG,{PaddingLeft=UDim.new(0,9),
PaddingRight=UDim.new(0,9)})bF=aP(bE,'Select link','Select link',function()bG:
CaptureFocus()bG.CursorPosition=#bw+1 bG.SelectionStart=1 end,true)elseif bx
then bF=aP(bE,bx.label,bx.label,function()bx.activate(bF,bD)end,true)end if bF
then bF.Size=UDim2.new(1,bA and 0 or-74,0,44)bF.TextSize=12 end local bG=aP(bE,
'Close dialog',bu and bu.cancelLabel or'Close',bp,not bF)bG.Size=bF and not bA
and UDim2.fromOffset(66,44)or UDim2.new(1,0,0,44)bG.AnchorPoint=Vector2.new(1,0)
bG.Position=UDim2.new(1,0,0,bA and 52 or 0)if by then local bH bH=aP(bv,by.label
,by.label,function()by.activate(bH,bD)end)bH.Size=UDim2.new(1,0,0,44)bH.
LayoutOrder=5 end bo.Visible=true if c.PreferredInput==Enum.PreferredInput.
Gamepad then d.SelectedObject=bF or bG end end local br local bs local bt local
bu local bv local bw=false local function bx(by)return{label='Teleport to game',
activate=function(bz,bA)if bw then return end bw=true bz.Text=
'Opening Roblox...'local bB=pcall(function()g:Teleport(by.placeId,i)end)bw=false
if a0()and bz:IsDescendantOf(aY)then bz.Text='Teleport to game'if not bB then bA
.Text="Roblox couldn't open the join prompt. Try again."bA.TextColor3=ai.accent
end end end}end local function by(bz)local bA=u(bz)local bB=bz.genre..' / '..aT(
bz.visits)if bz~=ab then bq('Teleport to '..bz.name..'?',
'Leave this experience and join '..bz.name..'?',bB..' / '..bA,{action=bx(bz),
cancelLabel='Cancel'})return end local bC=ah.canLaunch and ah.canLaunch(bz)bq(bz
.name,bC and'Your game controls open in this ZeroH workspace.'or(bA=='Supported'
and'Saved-script match. No bundled launcher is available.'or
'No game-specific script is available yet.'),bB..' / '..bA,bC and{action={label=
'Open game controls',activate=function()ah.launchGame(bz,false)end}}or nil)end
local bz='https://www.youtube.com/@zeroh.scripts'local bA=
'rbxasset://textures/ui/LuaApp/ExternalSite/youtube.png'local bB=aP(be,
'YouTube channel','',function()bq('Zeroh Scripts on YouTube',
'Copy the link and open it in your browser.',nil,{link=bz})end,false,true)local
bC=aQ(aN(bB,'YouTube icon'),11,11,22,22)local bD=aL(aQ(aN(bC,'Play fallback',ag(
'#FF0033')),0,3,22,16),5)aS(bD,'play',1,-2,ag('#FFFFFF'))aJ('ImageLabel',bC,{
Name='YouTube logo',Image=bA,BackgroundTransparency=1,Size=UDim2.fromScale(1,1),
ScaleType=Enum.ScaleType.Fit})aQ(aO(bB,'YouTube',13,nil,ai.ink),42,0,105,44)
local bE local bF=aP(a9,'Hide hub','',function()bE(false)end)aS(bF,'hide',12,12)
local bG=aP(a1,'Open hub','Open Zeroh Hub',function()bE(true)end,true)bG.
AnchorPoint=Vector2.new(1,0)bG.Position=UDim2.new(1,-12,0,10)bG.Size=UDim2.
fromOffset(138,44)bG.Visible=false local bH local bI local bJ=false local bK=
false local bL={}local bM local function bN(bO)local bP=bK bK=bJ and bO bb.
Visible=bK bc.Visible=not bJ or bK if bP~=bK and c.PreferredInput==Enum.
PreferredInput.Gamepad then d.SelectedObject=bK and bL[aj.page]or(bJ and bM or
bL[aj.page])end end bM=aP(a9,'Open navigation','',function()be.CanvasPosition=
Vector2.zero bN(true)end)aS(bM,'menu',12,12)local bO=aP(bc,'Close navigation',''
,function()bN(false)end,false,true)aS(bO,'back',12,12)bb.Activated:Connect(
function()bN(false)end)local bP={{'Game library','library','Library'},{
'Game controls','sliders','Game tools'},{'Universal scripts','key','Universal'},
{'Themes','palette','Themes'},{'More','menu','More'}}local bQ=aO(be,'BROWSE',10,
Enum.Font.GothamBold,ai.muted)local bR=aO(be,'TOOLS',10,Enum.Font.GothamBold,ai.
muted)local bS=aO(bc,'Right Shift to hide',11,nil,ai.muted)for bT,bV in ipairs(
bP)do local bW=bV[1]local bX=aP(be,bW,'',function()bN(false)if bW=='More'then ah
.openMore()return end if bW=='Game controls'then if ab and ah.canLaunch(ab)then
ah.navigate(ab.universeId==10776692342 and'Snipe For Animals'or ab.universeId==
10770730129 and'Ragdoll Soccer'or ab.universeId==10773229738 and
'Basketball Duels'or ab==o and'Mining tools'or'Throw Food For Animals')else bq(
'Game tools','This experience does not have a bundled game script yet.')end
return end if aj.page==bW then return end aj.page=bW bI=nil bH(true)end,false,
true)bL[bW]=bX local bY=aL(aN(bX,'Selection',ai.selected),9)bY.Size=UDim2.
fromScale(1,1)bY.BackgroundTransparency=0.12 aL(aQ(aN(bY,'Accent',ai.accent),24,
50,40,2),1)aS(bX,bV[2],34,7,ai.muted)aQ(aO(bX,bV[3],11,Enum.Font.GothamMedium),4
,29,84,18)end local function bT()a2.BackgroundTransparency=0 end local function 
bV(bW,bX,bY,bZ)local b_=aN(bW,bX)b_.Size=UDim2.new(1,0,0,bY)b_.LayoutOrder=bZ
return b_ end bi.Parent=a9 bj.Parent=a9 bj.Text='ZEROH'bj.Font=Enum.Font.
GothamBold aJ('ImageLabel',bi,{Name='ZH logo',Image=a:Logo(),Size=UDim2.
fromScale(1,1),BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit})ah.
themeButton=aP(a9,'Choose theme',aj.themeName,function()ah.openThemes()end)ah.
themeButton.TextSize=11 aJ('UIPadding',ah.themeButton,{PaddingLeft=UDim.new(0,22
),PaddingRight=UDim.new(0,8)})ah.themeSwatch=aL(aN(ah.themeButton,'Theme swatch'
,ai.accent),4)aQ(ah.themeSwatch,10,13,10,10)function ah.navigate(bW)bp()aj.page=
bW bI=nil bH(true)end function ah.sheet(bW,bX)bp()local bY=aL(aX(bo,bW),20,ai.
border)bY.BackgroundColor3=ai.surface bY.BackgroundTransparency=0 bY.AnchorPoint
=Vector2.new(0.5,0.5)bY.Position=UDim2.fromScale(0.5,0.5)bY.Size=UDim2.
fromOffset(math.min(360,a2.AbsoluteSize.X-24),math.min(100+#bX*54,a2.
AbsoluteSize.Y-28))aW(bY,18)aV(bY,10)local bZ=aO(bY,bW,20,Enum.Font.GothamBold)
bZ.Size=UDim2.new(1,0,0,32)for b_,b0 in ipairs(bX)do local b1=aP(bY,b0.name,b0.
name,b0.action)b1.Size=UDim2.new(1,0,0,44)b1.LayoutOrder=b_ end local b_=aP(bY,
'Close menu','Close',bp)b_.Size=UDim2.new(1,0,0,40)b_.LayoutOrder=#bX+1 bo.
Visible=true end function ah.openThemes()ah.navigate('Themes')end function ah.
applyTheme(bW)if not ah.palettes[bW]or bW==aj.themeName then return end aj.
themeName=bW for bX,bY in pairs(ah.palettes[bW])do ai[bX]=ag(bY)end bp()bH(false
)aq()end function ah.openMore()ah.sheet('More in ZeroH',{{name='Settings',action
=function()ah.navigate('Settings')end},{name='Favorites',action=function()ah.
navigate('Favorites')end},{name='Overview',action=function()ah.navigate(
'Overview')end},{name='Draft editor',action=function()ah.navigate('Editor')end},
{name='Session tools',action=function()ah.navigate('Session tools')end},{name=
'YouTube channel',action=function()bq('Zeroh Scripts','Copy the channel link.',
nil,{link=bz})end}})end function ah.canLaunch(bW)return bW and(B[bW.universeId]
~=nil or bW.id=='10766972131'or bW==o)end function ah.unloadedPage(bW,bX,bY)
local bZ=aL(bV(bW,'Script unloaded',130,1),14,ai.border)bZ.BackgroundColor3=ai.
surface aQ(aO(bZ,bY..' is unloaded',18,Enum.Font.GothamBold),16,16,bX-32,26)aQ(
aO(bZ,'Choose Execute in the library to start a new session.',12,nil,ai.muted),
16,46,bX-32,24)aQ(aP(bZ,'Back to library','Library',function()ah.navigate(
'Game library')end),16,82,100,34)end function ah.launchGame(bW,bX)if bW.
universeId==10776692342 then return bt(bX)end if bW.universeId==10770730129 then
return bu(bX)end if bW.universeId==10773229738 then return bv(bX)end if bW.id==
'10766972131'then bs()elseif bW==o then br()else error(
'No bundled launcher for this experience')end bE(true,true)end function ah.
activeTab()if aj.page=='Themes'then return'Themes'end if aj.page=='Game library'
or aj.page=='Favorites'or aj.page=='Overview'then return'Game library'end if aj.
page=='Universal scripts'or aj.page=='Universal'or aj.page=='Session tools'then
return'Universal scripts'end if aj.page=='Settings'or aj.page=='Editor'then
return'More'end return'Game controls'end function ah.heading(bW,bX)local bY=bV(
bW,'Dock page heading',44,0)local bZ=aj.page=='Themes'and'MAKE IT YOURS'or aj.
page=='Game library'and'YOUR NEXT SESSION'or aj.page=='Settings'and
'WORKSPACE PREFERENCES'or aj.page=='Universal scripts'and'EVERY EXPERIENCE'or
'GAME CONTROLS'local b_=aO(bY,bZ,10,Enum.Font.GothamBold,ai.accent)aQ(b_,0,0,bX,
16)local b0=aO(bY,aj.page=='Game library'and'Library'or aj.page,bX<450 and 23 or
28,Enum.Font.GothamBold)aQ(b0,0,16,bX,30)end function ah.recolor()a2.
BackgroundColor3=ai.panel local bW=a2:FindFirstChildOfClass('UIGradient')if bW
then bW.Color=ColorSequence.new(Color3.new(1,1,1),Color3.new(0.55,0.55,0.55))bW.
Rotation=35 end a9.BackgroundColor3=ai.sidebar a9.BackgroundTransparency=0 ah.
headerFill.BackgroundColor3=ai.sidebar bd.BackgroundColor3=ai.sidebar ah.
sidebarTop.BackgroundColor3=ai.sidebar local bX=a2:FindFirstChildOfClass(
'UIStroke')if bX then bX.Color=ai.border end bc.BackgroundColor3=ai.surface
local bY=bc:FindFirstChildOfClass('UIStroke')if bY then bY.Color=ai.border end
bi.BackgroundColor3=ai.accent bi.TextColor3=ai.deep local bZ=bi:
FindFirstChildOfClass('UIGradient')if bZ then bZ.Enabled=false end bj.TextColor3
=ai.ink bl.BackgroundColor3=ai.border ah.themeButton.Text=aj.themeName ah.
themeSwatch.BackgroundColor3=ai.accent ah.themeButton.BackgroundColor3=ai.
surface ah.themeButton.TextColor3=ai.ink local b_=ah.themeButton:
FindFirstChildOfClass('UIStroke')if b_ then b_.Color=ai.border end bf.
ScrollBarImageColor3=ai.accent aY:SetAttribute('Layout','Studio')aY:
SetAttribute('Theme',aj.themeName)if y and y.active and y.applyTheme then y.
applyTheme(ai)end end ah.scriptEntries={{id='infinite-yield',name=
'Infinite Yield',description='Command console from the official EdgeIY project.'
,kind='Community / v6.5',icon='editor'},{id='movement',name=
'ZeroH Movement Tools',description=
'Walk speed, jump power and infinite jump controls.',kind='Built in',icon=
'sliders'},{id='anti-idle',name='ZeroH Anti-idle',description=
'Toggle idle prevention for this session.',kind='Built in',icon='key'},{id=
'session',name='ZeroH Session Tools',description=
'Camera FOV, place link, rejoin and respawn.',kind='Built in',icon='settings'}}
function ah.humanoid()return i.Character and i.Character:FindFirstChildOfClass(
'Humanoid')end function ah.applyMovement(bW,bX)local bY=ah.humanoid()assert(bY,
'Wait for your character to spawn.')ah.originalHumanoids=ah.originalHumanoids or
{}if not ah.originalHumanoids[bY]then ah.originalHumanoids[bY]={walk=bY.
WalkSpeed,jump=bY.JumpPower,height=bY.JumpHeight}end if bW=='walkSpeed'then bY.
WalkSpeed=bX elseif bY.UseJumpPower then bY.JumpPower=bX else bY.JumpHeight=bX*
bX/(2*workspace.Gravity)end end function ah.releaseIdle(bW)if bW and bW~=ah.
idlePulse then return end local bX=ah.idleCamera ah.idleCamera=nil ah.idlePulse=
nil if bX then pcall(function()game:GetService('VirtualUser'):Button2Up(Vector2.
zero,bX)end)end end function ah.antiIdle(bW)if ah.cleaned then return end ah.
utilities.antiIdle=bW==true aY:SetAttribute('AntiIdleEnabled',ah.utilities.
antiIdle)if ah.idleConnection then ah.idleConnection:Disconnect()ah.
idleConnection=nil end ah.releaseIdle()if ah.utilities.antiIdle then ah.
idleConnection=i.Idled:Connect(function()if ah.cleaned or not ah.utilities.
antiIdle or ah.idleCamera then return end local bX=workspace.CurrentCamera if
not bX then return end local bY=game:GetService('VirtualUser')local bZ={}ah.
idlePulse=bZ ah.idleCamera=bX.CFrame local b_=pcall(function()bY:
CaptureController()bY:Button2Down(Vector2.zero,ah.idleCamera)end)if not b_ then
ah.releaseIdle()return end task.delay(0.1,function()ah.releaseIdle(bZ)end)end)
end end ah.antiIdle(ah.utilities.antiIdle)function ah.cleanup()if ah.cleaned
then return end ah.cleaned=true if ah.idleConnection then ah.idleConnection:
Disconnect()end ah.releaseIdle()for bW,bX in ipairs(ah.connections)do bX:
Disconnect()end for bW,bX in pairs(ah.originalHumanoids or{})do if bW.Parent
then bW.WalkSpeed=bX.walk bW.JumpPower=bX.jump bW.JumpHeight=bX.height end end
if ah.originalCamera and ah.originalCamera.Parent then ah.originalCamera.
FieldOfView=ah.originalFov end end function ah.resetUtilities()ah.antiIdle(false
)ah.utilities.infiniteJump=false if ah.idleConnection then ah.idleConnection:
Disconnect()ah.idleConnection=nil end for bW,bX in pairs(ah.originalHumanoids or
{})do if bW.Parent then bW.WalkSpeed=bX.walk bW.JumpPower=bX.jump bW.JumpHeight=
bX.height end end if ah.originalCamera and ah.originalCamera.Parent then ah.
originalCamera.FieldOfView=ah.originalFov end end table.insert(ah.connections,c.
JumpRequest:Connect(function()local bW=ah.humanoid()if ah.utilities.infiniteJump
and bW then bW:ChangeState(Enum.HumanoidStateType.Jumping)end end))function ah.
launchUniversal(bW,bX)if not a:Guard()then return end if ah.universalStatus[bW.
id]=='Loading'then return end ah.universalStatus[bW.id]='Loading'bX.Text=
'Loading...'task.spawn(function()local bY,bZ=pcall(function()if bW.id==
'infinite-yield'then local bY=game:HttpGet(
[[https://raw.githubusercontent.com/EdgeIY/infiniteyield/1ae716151b1e79c0314a5b24de3c212ede253f73/source]]
,true)local bZ,b_=loadstring(bY)assert(bZ,b_)assert(a:IsAllowed(),
'Validate your ZeroH key before execution.')bZ()elseif bW.id=='movement'then aj.
page='Universal'elseif bW.id=='session'then aj.page='Session tools'elseif bW.id
=='anti-idle'then ah.antiIdle(not ah.utilities.antiIdle)end end)if not a0()then
return end ah.universalStatus[bW.id]=bY and'Ready'or'Retry'if not bY then bX.
Text='Retry'bq(bW.name,'Could not load this script.',tostring(bZ))return end bG.
Text='Open ZeroH Hub'bG.Size=UDim2.fromOffset(150,44)bp()bH(false)bE(true,true)
end)end function ah.universalSection(bW,bX,bY)local bZ=bV(bW,
'Universal scripts section',0,bY)bZ.AutomaticSize=Enum.AutomaticSize.Y aV(bZ,12)
local b_=bV(bZ,'Universal scripts heading',53,0)aQ(aO(b_,'UNIVERSAL SCRIPTS',19,
Enum.Font.GothamBold),0,0,bX,27)aQ(aO(b_,
'Useful tools that work across experiences.',12,nil,ai.muted),0,31,bX,20)for b0,
b1 in ipairs(ah.scriptEntries)do local b2=bX<450 local b3=aL(bV(bZ,b1.name,b2
and 146 or 104,b0),16,ai.border)b3.BackgroundColor3=ai.surface b3.
BackgroundTransparency=0 aS(b3,b1.icon,16,18,ai.accent)local b4=aO(b3,b1.name,14
,Enum.Font.GothamBold)b4.TextWrapped=true b4.TextTruncate=Enum.TextTruncate.None
aQ(b4,48,10,bX-160,b2 and 44 or 26)local b5=aO(b3,b1.description,12,nil,ai.muted
)b5.TextWrapped=true b5.TextTruncate=Enum.TextTruncate.None aQ(b5,16,b2 and 90
or 48,b2 and bX-32 or bX-132,b2 and 44 or 38)aQ(aO(b3,b1.kind,10,nil,ai.accent),
b2 and 16 or 48,b2 and 66 or 32,b2 and bX-32 or bX-160,17)local b6 b6=aP(b3,
'Execute '..b1.name,ah.universalStatus[b1.id]=='Retry'and'Retry'or'Execute',
function()ah.launchUniversal(b1,b6)end,true)aQ(b6,bX-104,b2 and 14 or 30,88,44)
b3:SetAttribute('ScriptId',b1.id)end return bZ end local function bW(bX)local bY
={}local bZ=string.lower(aj.query:match('^%s*(.-)%s*$'))for b_,b0 in ipairs(m)do
local b1=bX and aj.favorites[b0.id]or(not bX and((b0==ab)or((aj.genre==
'All genres'or aj.genre==b0.genre)and string.find(string.lower(b0.name..' '..b0.
genre),bZ,1,true)~=nil)))if b1 then table.insert(bY,b0)end end table.sort(bY,
function(b_,b0)if b_==b0 then return false end if b_==ab then return true end if
b0==ab then return false end if aj.sort=='Name A-Z'then return b_.name<b0.name
end if aj.sort=='Favorites first'and(aj.favorites[b_.id]==true)~=(aj.favorites[
b0.id]==true)then return aj.favorites[b_.id]==true end local b1,b2=b_.visits or-
1,b0.visits or-1 return b1==b2 and b_.name<b0.name or b1>b2 end)return bY end
function ah.supportBadge(bX,bY,bZ,b_,b0)local b1=bY~='Unsupported'local b2=ag(b1
and'#91DCAF'or'#F5A4AD')local b3=aL(aN(bX,'Support badge',b2:Lerp(ai.deep,0.87))
,7,b2:Lerp(ai.deep,0.65))b3.ClipsDescendants=true b3:SetAttribute(
'SupportStatus',b1 and'Supported'or'Unsupported')aQ(b3,bZ,b_,math.max(44,math.
min(b0,b1 and 100 or 114)),22)aL(aQ(aN(b3,'Status dot',b2),8,8,5,5),3)local b4=
aO(b3,b1 and'Supported'or'Unsupported',10,Enum.Font.GothamMedium,b2)b4.Name=
'Support label'aQ(b4,19,0,b3.Size.X.Offset-25,22)return b3 end local function bX
(bY,bZ,b_,b0)bY:ClearAllChildren()aV(bY,12)local b1=bW(b0)local b2=bV(bY,
'Results heading',24,0)aQ(aO(b2,('%d experiences / most plays'):format(#b1),12,
Enum.Font.GothamMedium,ai.muted),0,0,bZ,24)if#b1==0 then local b3=bV(bY,
'Empty results',44,1)aQ(aO(b3,'No matching experiences.',13,nil,ai.muted),0,0,bZ
,40)return end local b3=bZ<600 local b4=b1[1]==ab and b1[1]or nil local b5=bV(bY
,'Dock game browser',b3 and 560 or 300,1)local b6=b3 and bZ or math.floor(bZ*
0.33)local b7=b4 and not b3 and b6+24 or 0 local b8=b4 and b3 and 280 or 0 if b4
then local b9=aL(aN(b5,b4.name,ai.surface),20,ai.border)aQ(b9,0,0,b6,b3 and 270
or 300)b9:SetAttribute('Rank',1)b9:SetAttribute('CurrentGame',true)b9:
SetAttribute('SupportStatus',u(b4))b9:SetAttribute('TotalPlays',b4.visits)aQ(aO(
b9,'CURRENT EXPERIENCE',10,Enum.Font.GothamBold,ai.accent),20,17,b6-40,18)local
ca=aU(b9,b4,20,48)ca.Size=UDim2.fromOffset(b3 and 80 or 96,b3 and 80 or 96)local
cb=b3 and 135 or 148 local cc=aO(b9,b4.name,b3 and 17 or 18,Enum.Font.GothamBold
)cc.TextWrapped=true aQ(cc,20,cb,b6-40,b3 and 36 or 38)aQ(aO(b9,aT(b4.visits),12
,nil,ai.muted),20,cb+(b3 and 40 or 42),b6-40,20)ah.supportBadge(b9,u(b4),20,b3
and 202 or 216,math.min(114,b6-40))local cd=aP(b9,'Execute script','Execute',
function()local cd,ce=pcall(ah.launchGame,b4,true)if not cd then bq('Game tools'
,'Could not load controls.',tostring(ce))end end,true)local ce=ah.canLaunch(b4)
cd.Active=ce cd.Interactable=ce cd.Selectable=ce cd.BackgroundColor3=ce and ai.
accent or ai.deep cd.TextColor3=ce and ai.deep or ai.muted cd.
BackgroundTransparency=0 aQ(cd,20,b3 and 229 or 248,b6-40,38)end local b9=aX(b5,
'Ranked games scroll')local ca=bZ-b7 aQ(b9,b7,b8,ca,b3 and 280 or 300)b9.Active=
true b9.ScrollingEnabled=true b9.ScrollBarThickness=4 b9.ScrollBarImageColor3=ai
.accent aV(b9,0)local cb=0 for cc,cd in ipairs(b1)do if cd~=b4 then cb+=1 local
ce=bV(b9,cd.name,84,cb)ce.ClipsDescendants=true ce:SetAttribute('Rank',cb+(b4
and 1 or 0))ce:SetAttribute('CurrentGame',false)ce:SetAttribute('SupportStatus',
u(cd))ce:SetAttribute('TotalPlays',cd.visits)local cf=aJ('TextButton',ce,{Name=
'View '..cd.name,Text='',BackgroundTransparency=1,Size=UDim2.fromScale(1,1)})cf.
Activated:Connect(function()by(cd)end)aQ(aO(cf,string.format('%02d',cb),10,nil,
ai.muted),0,18,22,25)local cg=aU(cf,cd,28,16)cg.Size=UDim2.fromOffset(46,46)
local ch=aO(cf,cd.name,13,Enum.Font.GothamBold)aQ(ch,88,9,ca-120,22)aQ(aO(cf,aT(
cd.visits),11,nil,ai.muted),88,32,ca-120,17)ah.supportBadge(cf,u(cd),88,55,math.
min(114,ca-120))aQ(aO(cf,'>',15,nil,ai.accent),ca-26,25,18,25)aQ(aN(ce,'Divider'
,ai.border),0,83,ca-8,1)end end if cb==0 then local cc=bV(b9,'No other matches',
70,1)aQ(aO(cc,'No other matching games.',13,nil,ai.muted),4,12,ca-8,40)end end
local function bY(bZ,b_,b0)local b1=b_<310 and 34 or 22 local b2=bV(bZ,
'Page description',b1,1)local b3=aO(b2,b0,13,nil,ai.muted)b3.TextWrapped=true b3
.TextTruncate=Enum.TextTruncate.None b3.TextYAlignment=Enum.TextYAlignment.Top
aQ(b3,0,0,b_,b1)end function ah.themePreview(bZ,b_,b0,b1,b2)local b3={}for b4,b5
in pairs(b0)do b3[b4]=ag(b5)end local b4=ag(b_=='Vice Sunset'and'#72DFE6'or b_==
'Aurora'and'#68DAD2'or b_=='Green'and'#5ACDA6'or'#737B90')local b5=aL(aQ(aN(bZ,
'Theme preview',b3.deep),12,12,b1-24,b2),11)b5.ClipsDescendants=true aM(b5,b3.
panel:Lerp(b3.accent,0.12),b3.deep,25)local b6,b7=b1-24,b2 if b_=='Vice Sunset'
then local b8=aL(aQ(aN(b5,'Vice sun',b3.accent),b6-91,14,59,59),30)b8.
BackgroundTransparency=0.2 for b9=1,5 do aQ(aN(b8,'Sunset band',b3.panel),0,30+
b9*5,59,2)end for b9=1,9 do local ca=12+(b9*13)%24 aQ(aN(b5,'Skyline',b3.deep:
Lerp(b4,0.1)),b6-151+b9*14,b7-18-ca,11,ca+18)end aQ(aN(b5,'Neon horizon',b4),0,
b7-26,b6,1).BackgroundTransparency=0.3 elseif b_=='Aurora'then for b8=1,3 do
local b9=aL(aQ(aN(b5,'Aurora ribbon',b8==2 and b4 or b3.accent),b6*0.35+b8*19,-
37+b8*18,b6*0.75,35),20)b9.Rotation=-27+b8*5 b9.BackgroundTransparency=0.8 aJ(
'UIGradient',b9,{Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1
),NumberSequenceKeypoint.new(0.5,0.15),NumberSequenceKeypoint.new(1,1)}),
Rotation=0})end for b8=1,8 do aL(aQ(aN(b5,'Aurora star',b3.ink),(b8*47)%(b6-8),7
+(b8*17)%52,2,2),1).BackgroundTransparency=0.6 end elseif b_=='Green'then for b8
=1,7 do local b9=aQ(aN(b5,'Forest grid',b4),b6*0.6+(b8-4)*21,b7-26,1,52)b9.
Rotation=(b8-4)*13 b9.BackgroundTransparency=0.86 end for b8=1,4 do aQ(aN(b5,
'Grid horizon',b4),0,b7-32+b8*9,b6,1).BackgroundTransparency=0.9 end aL(aQ(aN(b5
,'Green halo',b3.accent),b6-80,15,45,45),24).BackgroundTransparency=0.9 else for
b8=1,3 do local b9=aL(aQ(aN(b5,'Graphite contour'),b6-93-b8*14,3-b8*14,77+b8*28,
77+b8*28),90,b3.border)b9.Rotation=-20 end end local b8=aL(aQ(aN(b5,
'Mini workspace',b3.sidebar),12,14,math.min(195,b6-28),b7-28),7,b3.border)b8.
ClipsDescendants=true aQ(aN(b8,'Mini header',b3.surface),0,0,b8.Size.X.Offset,16
)local b9=aJ('ImageLabel',b8,{Name='Mini ZH',Image=a:Logo(),
BackgroundTransparency=1})aQ(b9,6,3,12,10)aQ(aN(b8,'Mini wordmark',b3.ink),24,7,
28,2)aQ(aN(b8,'Mini sidebar',b3.panel),0,16,38,b7-44)for ca=1,3 do local cb=aL(
aQ(aN(b8,'Mini navigation',ca==2 and b3.selected or b3.surface),5,23+(ca-1)*13,
27,7),2)cb.BackgroundTransparency=ca==2 and 0 or 0.6 end local ca=aL(aQ(aN(b8,
'Mini controls',b3.surface),46,25,math.max(55,b8.Size.X.Offset-97),b7-53),5,b3.
border)for cb=1,2 do aQ(aN(ca,'Mini label',b3.muted),6,9+(cb-1)*20,23,2)aL(aQ(
aN(ca,'Mini switch',cb==1 and b3.accent or b3.border),ca.Size.X.Offset-23,6+(cb-
1)*20,16,8),4)end local cb=aL(aQ(aN(b8,'Mini inspector',b3.deep),b8.Size.X.
Offset-44,25,36,b7-53),5,b3.border)for cc=1,3 do aQ(aN(cb,'Mini metric',cc==1
and b3.accent or b3.border),7,9+(cc-1)*12,22,3)end return b5 end function ah.
themesPage(bZ,b_)bY(bZ,b_,
[[One workspace. Four distinct moods. Applies to every ZeroH tool.]])local b0={{
name='Vice Sunset',caption='After-dark pink. Coastal cyan. Vice-inspired.',
edition='01 / VICE',extra='#72DFE6'},{name='Aurora',caption=
'Soft violet with luminous northern lights.',edition='02 / AURORA',extra=
'#68DAD2'},{name='Green',caption='Deep forest panels and electric lime accents.'
,edition='03 / FOREST',extra='#5ACDA6'},{name='Black',caption=
'Pure dark surfaces. Quiet silver details.',edition='04 / GRAPHITE',extra=
'#737B90'}}local b1=b_>=560 and 2 or 1 local b2=14 local b3=math.floor((b_-b2*(
b1-1))/b1)for b4=1,math.ceil(#b0/b1)do local b5=bV(bZ,'Theme collection '..b4,
236,b4+1)for b6=1,b1 do local b7=b0[(b4-1)*b1+b6]if b7 then local b8=ah.palettes
[b7.name]local b9=aj.themeName==b7.name local ca=aP(b5,'Apply '..b7.name,'',
function()ah.applyTheme(b7.name)end,false)aQ(ca,(b6-1)*(b3+b2),0,b3,236)ca:
SetAttribute('ThemeCard',b7.name)ca:SetAttribute('SelectedTheme',b9)ca.
ClipsDescendants=true local cb=ca:FindFirstChildOfClass('UIStroke')cb.Color=b9
and ai.accent or ai.border cb.Transparency=b9 and 0.1 or 0.3 ah.themePreview(ca,
b7.name,b8,b3,112)aQ(aO(ca,b7.edition,9,Enum.Font.GothamBold,ai.muted),16,137,b3
-110,14)aQ(aO(ca,b7.name,19,Enum.Font.GothamBold),16,154,b3-32,26)local cc=aO(ca
,b7.caption,11,nil,ai.muted)cc.TextWrapped=true cc.TextYAlignment=Enum.
TextYAlignment.Top aQ(cc,16,184,b3-32,29)for cd,ce in ipairs({b8.deep,b8.surface
,b8.accent,b7.extra})do aL(aQ(aN(ca,'Palette swatch '..cd,ag(ce)),16+(cd-1)*16,
216,10,5),3)end local cd=aL(aQ(aN(ca,b9 and'Active theme'or'Apply theme',b9 and
ai.selected or ai.deep),b3-91,135,75,23),7,b9 and ai.accent or ai.border)aQ(aO(
cd,b9 and'Selected'or'Apply',10,Enum.Font.GothamBold,b9 and ai.accent or ai.
muted),0,0,75,23).TextXAlignment=Enum.TextXAlignment.Center end end end local b4
=bV(bZ,'Shared theme note',32,10)local b5=aO(b4,
[[Your choice is saved across the library, startup, access screen and game tools.]]
,11,nil,ai.muted)b5.TextWrapped=true aQ(b5,0,0,b_,32)end local function bZ(b_,b0
,b1)local b2=bV(b_,'Featured profile',b1 and 96 or 110,2)b2.BackgroundColor3=
Color3.new(1,1,1)b2.BackgroundTransparency=0 b2.ClipsDescendants=true aL(b2,14,
ag('#586A9F'))aM(b2,ag('#28366C'),ag('#182443'),14)for b3=1,3 do local b4=aL(aN(
b2,'Glass ring'),160)aQ(b4,b0-170+17*b3,-112+13*b3,252-22*b3,252-22*b3)aJ(
'UIStroke',b4,{Color=ai.accent,Transparency=0.81})end aQ(aO(b2,
'POPULAR GAME PREVIEW',10,Enum.Font.GothamBold,ai.accent),13,b1 and 22 or 26,150
,17)aQ(aO(b2,m[1].name,b1 and 17 or 25,Enum.Font.GothamBold),13,b1 and 39 or 45,
b0-129,32)aQ(aP(b2,'View featured profile','View profile',function()by(m[1])end,
true),b0-107,b1 and 26 or 33,94,44)end local function b_(b0,b1,b2,b3,b4,b5)local
b6=bI==b1 local b7=aQ(aP(b0,b1..' dropdown','',function()bI=bI~=b1 and b1 or nil
bH(false)end,b6),b3,b4,b5,44)aQ(aO(b7,b2,13,nil,b6 and ai.accent or ai.ink),10,0
,b5-35,44)aS(b7,b6 and'up'or'down',b5-27,12)return b7 end local function b0(b1,
b2,b3,b4,b5,b6)local b7=bV(b1,b2,#b3*44+(#b3-1)*4+14,b6)b7.BackgroundColor3=ai.
selected b7.BackgroundTransparency=0 aL(b7,11,ag('#52618A'))aW(b7,7)aV(b7,4)for
b8,b9 in ipairs(b3)do local ca=b9==b4 local cb=aP(b7,b9,'',function()b5(b9)bI=
nil bH(false)end,ca)cb.Size=UDim2.new(1,0,0,44)cb.LayoutOrder=b8 local cc=aO(cb,
b9,13,nil,ca and ai.accent or ai.ink)cc.Position=UDim2.fromOffset(10,0)cc.Size=
UDim2.new(1,-44,1,0)if ca then local cd=aS(cb,'check',0,12)cd.Position=UDim2.
new(1,-28,0,12)end end end local function b1(b2,b3,b4)bY(b2,b3,
[[Current experience first. Other games are ordered by total plays.]])local b5=
bV(b2,'Library shortcuts',0,2)b5.Visible=false aQ(aP(b5,
'Jump to universal scripts','Universal scripts below',function()local b6=bf:
FindFirstChild('Universal scripts section')if b6 then local b7=b6.
AbsolutePosition.Y-bf.AbsolutePosition.Y+bf.CanvasPosition.Y aK(bf,0.3,{
CanvasPosition=Vector2.new(0,math.max(0,b7-12))})end end),0,0,math.min(b3,220),
38)local b6=b3<550 local b7=bV(b2,'Search and dropdowns',b6 and 96 or 44,3)local
b8=b6 and b3 or b3-276 local b9=aL(aJ('TextBox',b7,{Name='Search games',Text=aj.
query,PlaceholderText='Search experiences',PlaceholderColor3=ai.muted,TextColor3
=ai.ink,FontFace=Font.fromEnum(Enum.Font.GothamMedium),TextSize=14,
TextXAlignment=Enum.TextXAlignment.Left,ClearTextOnFocus=false,BackgroundColor3=
ai.deep,BorderSizePixel=0}),11,ai.border)aQ(b9,0,0,b8,44)aJ('UIPadding',b9,{
PaddingLeft=UDim.new(0,33),PaddingRight=UDim.new(0,12)})aS(b7,'search',8,12)
local ca=b6 and math.floor((b3-8)/2)or 128 b_(b7,'Genre',aj.genre,b6 and 0 or b3
-264,b6 and 52 or 0,ca)b_(b7,'Sort',aj.sort,b6 and ca+8 or b3-128,b6 and 52 or 0
,b6 and b3-ca-8 or 128)if bI=='Genre'then b0(b2,'Genre options',ae,aj.genre,
function(cb)aj.genre=cb end,4)elseif bI=='Sort'then b0(b2,'Sort options',{
'Most plays','Name A-Z','Favorites first'},aj.sort,function(cb)aj.sort=cb end,4)
end local cb=bV(b2,'Game profiles',0,5)cb.AutomaticSize=Enum.AutomaticSize.Y bX(
cb,b3,b4,false)b9:GetPropertyChangedSignal('Text'):Connect(function()aj.query=b9
.Text bX(cb,b3,b4,false)end)local cc=bV(b2,'Catalog metadata',30,6)aQ(aO(cc,ah.
metadataStatus,11,nil,ai.muted),0,0,b3,24)ah.universalSection(b2,b3,8)end local 
function b2(b3,b4,b5,b6,b7,b8)local b9=bV(b3,b6,76,b5)b9.BackgroundColor3=ai.
surface b9.BackgroundTransparency=0 local ca=b3:GetAttribute('GroupedTools')if
ca then b9.BackgroundTransparency=1 aQ(aN(b9,'Row divider',ai.border),0,75,b4,1)
.BackgroundTransparency=0.45 else aL(b9,12,ai.border)end local cb=ca and 4 or 14
local cc=aQ(aO(b9,b6,13,Enum.Font.GothamBold),cb,7,b4-b8-cb-20,25)local cd=aO(b9
,b7,11,nil,ai.muted)cd.TextWrapped=true cd.TextTruncate=Enum.TextTruncate.None
aQ(cd,cb,34,b4-b8-cb-20,32)return b9,cc,cd end function ah.groupControls(b3,b4)
local b5=aL(bV(b3,'Grouped game controls',0,2),16,ai.border)b5.BackgroundColor3=
ai.surface b5.BackgroundTransparency=0 b5.AutomaticSize=Enum.AutomaticSize.Y b5:
SetAttribute('GroupedTools',true)aW(b5,16)aV(b5,0)return b5,b4-32 end local 
function b3(b4,b5)bY(b4,b5,'Appearance, startup, and script safety')local b6=b2(
b4,b5,2,'Workspace appearance',
'Preview four complete colorways in the Themes workspace.',110)aQ(aP(b6,
'Open Themes settings','Themes',ah.openThemes),b5-122,9,110,40)local b7=b2(b4,b5
,4,'Reopen to','Choose the page to show when you reopen the hub.',127)b_(b7,
'Reopen',aj.reopen,b5-139,9,127)if bI=='Reopen'then b0(b4,'Reopen options',{
'Last page','Game library','Overview'},aj.reopen,function(b8)aj.reopen=b8 end,5)
end b2(b4,b5,6,'Settings autosave',ao,0)b2(b4,b5,7,'Script sources',
[[Built-in ZeroH tools and optional Infinite Yield from EdgeIY.]],0)end local 
function b4(b5,b6)bY(b5,b6,'Movement controls apply only when you change them.')
local b7={{name='Walk Speed',key='walkSpeed',values={'8','16','24','32'},
description='Apply a local walking speed preset.'},{name='Jump Power',key=
'jumpPower',values={'25','50','75','100'},description=
'Apply a local jump preset.'}}for b8,b9 in ipairs(b7)do local ca=b2(b5,b6,b8*2,
b9.name,b9.description,100)b_(ca,b9.name,aj.universal[b9.key],b6-112,9,100)if bI
==b9.name then b0(b5,b9.name..' options',b9.values,aj.universal[b9.key],function
(cb)local cc,cd=pcall(ah.applyMovement,b9.key,tonumber(cb))if cc then aj.
universal[b9.key]=cb else bq('Movement tools','Could not apply this value.',
tostring(cd))end end,b8*2+1)end end for b8,b9 in ipairs({{key='infiniteJump',
name='Infinite Jump',description='Allow another jump whenever jump is pressed.'}
,{key='antiIdle',name='Anti-idle',description=
[[Prevent idle disconnects. Your choice is saved across Hub launches.]]}})do
local ca=b2(b5,b6,10+b8,b9.name,b9.description,88)aQ(aP(ca,b9.name..' toggle',ah
.utilities[b9.key]and'On'or'Off',function()if b9.key=='antiIdle'then ah.
antiIdle(not ah.utilities.antiIdle)else ah.utilities[b9.key]=not ah.utilities[b9
.key]end bH(false)end,ah.utilities[b9.key]),b6-100,9,88,44)end local b8=bV(b5,
'Reset movement',44,15)aQ(aP(b8,'Reset movement defaults',
'Reset movement defaults',function()local b9=ah.humanoid()local ca=b9 and ah.
originalHumanoids and ah.originalHumanoids[b9]if b9 and ca then b9.WalkSpeed=ca.
walk b9.JumpPower=ca.jump b9.JumpHeight=ca.height end ah.utilities.infiniteJump=
false bH(false)end),0,0,b6,44)end function ah.sessionPage(b5,b6)bY(b5,b6,
'Camera controls and actions for this session.')local b7=b2(b5,b6,2,'Camera FOV'
,'Choose a camera field of view.',100)local b8=workspace.CurrentCamera local b9=
b8 and tostring(math.floor(b8.FieldOfView+0.5))or'70'b_(b7,'Camera FOV',b9,b6-
112,9,100)if bI=='Camera FOV'then b0(b5,'Camera FOV options',{'60','70','80',
'90','100','110'},b9,function(ca)local cb=workspace.CurrentCamera if cb then if
not ah.originalCamera then ah.originalCamera=cb ah.originalFov=cb.FieldOfView
end cb.FieldOfView=tonumber(ca)end end,3)end local function ca(cb,cc,cd)local ce
=bV(b5,cc,44,cb)aQ(aP(ce,cc,cc,cd),0,0,b6,44)end ca(4,'Current game link',
function()bq('Current experience','Select and copy the Roblox game link.',nil,{
link='https://www.roblox.com/games/'..tostring(game.PlaceId)})end)ca(5,
'Rejoin experience',function()bq('Rejoin this experience?',
'This will leave your current server.',nil,{cancelLabel='Cancel',action={label=
'Rejoin',activate=function()g:Teleport(game.PlaceId,i)end}})end)ca(6,
'Respawn character',function()bq('Respawn your character?',
'Your current character will reset.',nil,{cancelLabel='Cancel',action={label=
'Respawn',activate=function()local cb=ah.humanoid()if cb then cb.Health=0 end
bp()end}})end)ca(7,'Reset camera FOV',function()if ah.originalCamera and ah.
originalCamera.Parent then ah.originalCamera.FieldOfView=ah.originalFov end bH(
false)end)end bt=function(b5)if not a:Guard()then return end if not y or not y.
active then y=B[10776692342](az)end if not a:IsAllowed()then y.cleanup()y=nil
return end bp()aj.page='Snipe For Animals'bI=nil aY:SetAttribute(
'AnimalSniperLoaded',true)bH(true)bE(true,true)return y end local function b5(b6
,b7)bY(b6,b7,
[[Native training, hunting and Frost event tools in one workspace.]])if not y or
not y.active then ah.unloadedPage(b6,b7,'Snipe For Animals')return end local b8=
ah.animalSection or'Hunting'local b9=bV(b6,'Animal session actions',40,2)local
ca=aO(b9,y.status,12,nil,ai.muted)aQ(ca,0,0,b7-116,40)ah.animalSummary=ca aQ(aP(
b9,'Unload Animal Sniper','Unload',function()aq()y.cleanup()y=nil aY:
SetAttribute('AnimalSniperLoaded',false)bH(false)end),b7-100,2,100,36)local cb=
bV(b6,'Animal categories',42,3)aQ(aN(cb,'Category divider',ai.border),0,40,b7,1)
local cc={'Training','Hunting','Inventory','Session'}local cd=math.min(108,b7/#
cc)for ce,cf in ipairs(cc)do local cg=aP(cb,'Animals '..cf,cf,function()ah.
animalSection=cf bH(true)end,false,true)aQ(cg,(ce-1)*cd,0,cd-4,38)cg.TextColor3=
b8==cf and ai.accent or ai.muted cg.TextSize=b7<360 and 10 or 12 if b8==cf then
aQ(aN(cb,'Selected category',ai.accent),(ce-1)*cd,39,cd-12,2)end end local ce=b7
>=620 local cf=ce and b7-200 or b7 local cg=b6 local ch if ce then ch=bV(b6,
'Animals workspace',320,4)ch.AutomaticSize=Enum.AutomaticSize.Y cg=ch end local
ci,cj=ah.groupControls(cg,cf)ci.LayoutOrder=4 if ce then ci.Size=UDim2.
fromOffset(cf,0)end local ck=0 local function cl(cm,cn,co)ck+=1 local cp=b2(ci,
cj,ck,cn,co,68)aQ(aP(cp,cm..' toggle',az[cm]and'On'or'Off',function()az[cm]=not
az[cm]bH(false)end,az[cm]),cj-72,8,68,42)end local function cm(cn,co,cp,cq,C)ck
+=1 local D=b2(ci,cj,ck,co,cp,82)local E=aL(aJ('TextBox',D,{Name='Animal '..cn..
' value',Text=tostring(az[cn]),ClearTextOnFocus=false,Font=Enum.Font.
GothamMedium,TextSize=12,TextColor3=ai.ink,BackgroundColor3=ai.deep}),8,ai.
border)aQ(E,cj-86,10,82,36)E.FocusLost:Connect(function()local F=tonumber(E.Text
)if at(F)then az[cn]=math.clamp(F,cq,C)end E.Text=tostring(az[cn])end)end local 
function cn(co,cp,cq,C)ck+=2 local D=b2(ci,cj,ck,cp,cq,124)b_(D,'Animal '..co,az
[co],cj-124,8,124)if bI=='Animal '..co then b0(ci,'Animal '..co..' options',C,az
[co],function(E)az[co]=E end,ck+1)end end if b8=='Training'then cl('autoTrain',
'Auto train','Enter your own dummy station and resume after respawns.')cl(
'autoBoost','Auto 2x click',
'Use the live training bonus button when it is ready.')cm('trainSeconds',
'Training phase','Seconds per training phase when auto sniping is also on.',5,
300)elseif b8=='Hunting'then cl('autoSnipe','Auto snipe',
[[Normal animal shots, with manual input and catch-scene pauses.]])cl(
'autoIceMoths','Fast ice moths',
[[Prioritize reachable Frost moths; resume your normal activity afterward.]])cl(
'fastCatches','Fast catch scenes',
'Use available native skip and continue actions.')cn('priority',
'Target priority','Choose how normal animal targets are ranked.',{'Income',
'Rarest','Uncaught species'})local co={'Best reachable'}local cp=workspace:
FindFirstChild('Stages')if cp then local cq=cp:GetChildren()table.sort(cq,
function(C,D)return(C:GetAttribute('StageIndex')or 0)<(D:GetAttribute(
'StageIndex')or 0)end)for C,D in ipairs(cq)do local E=D:GetAttribute('StageName'
)if type(E)=='string'then table.insert(co,E)end end end cn('zone','Target zone',
'Zones wait until your range can reach them.',co)cm('snipeSeconds',
'Hunting phase','Seconds per hunting phase when auto training is also on.',5,300
)cm('shotInterval','Shot interval',
'Normal animal cadence. Frost uses its native cooldown.',0.35,5)cm(
'minimumIncome','Minimum income','Ignore normal animals below this base income.'
,0,1e30)elseif b8=='Inventory'then cl('autoEquip','Auto equip pets',
"Use the game's Equip Best action after a catch.")cl('autoSell',
'Sell unequipped',
[[Sell unprotected pets outside the server's Equip Best selection.]])cl(
'autoEquipGun','Auto equip gun','Equip your strongest owned cash-shop gun.')cl(
'autoBuyDummy','Upgrade dummy','Buy the next affordable cash training upgrade.')
cl('autoBuyGun','Upgrade gun','Buy the best affordable cash-shop gun.')cl(
'autoBuySlots','Upgrade slots','Increase animal capacity with cash.')cn(
'upgradeOrder','Upgrade priority',
'Purchases wait for confirmation before continuing.',{'Dummy first','Gun first',
'Slots first'})cm('reserve','Cash reserve',
'Keep this amount available before buying upgrades.',0,1e30)else cl('showHUD',
'Automation HUD','Keep session activity visible while the Hub is hidden.')cl(
'fpsBoost','FPS boost','Reduce effects and shadows; restore them when disabled.'
)cl('disable3D','Disable 3D',
'Keep the interface available while hiding the 3D scene.')cl('autoRewards',
'Daily rewards','Claim completed bounty rewards and confirm the result.')cl(
'sessionStats','Session statistics',
'Track confirmed catches, sales and point gains.')ck+=1 local co=b2(ci,cj,ck,
'Reset counters',
[[Reset this session's display without changing your inventory.]],82)aQ(aP(co,
'Reset animal session statistics','Reset',function()y.resetStats()end),cj-86,10,
82,36)end local co local cp=ce and 184 or b7 if ce then co=aN(ch,
'Animal feedback',ai.deep)aQ(co,cf+16,0,184,332)else co=bV(b6,'Animal feedback',
332,5)co.BackgroundColor3=ai.deep co.BackgroundTransparency=0 end aL(co,16,ai.
border)aQ(aO(co,'LIVE FEEDBACK',10,Enum.Font.GothamBold,ai.accent),16,17,cp-32,
18)aQ(aO(co,'Frost hunt',18,Enum.Font.GothamBold),16,43,cp-32,26)ah.
animalFeedback={}local cq=aO(co,y.mothStatus,11,nil,ai.muted)aQ(cq,16,78,cp-32,
42)cq.TextWrapped=true ah.animalFeedback.status=cq aQ(aN(co,'Inspector divider',
ai.border),16,133,cp-32,1)for C,D in ipairs({{'mothShots','Shots'},{
'mothCatches','Confirmed catches'},{'mothShards','Shards earned'}})do local E=
147+(C-1)*32 aQ(aO(co,D[2],10,nil,ai.muted),16,E,cp-76,20)local F=aO(co,
tostring(y[D[1] ]or 0),12,Enum.Font.GothamBold,ai.ink)aQ(F,cp-64,E,48,20)F.
TextXAlignment=Enum.TextXAlignment.Right ah.animalFeedback[D[1] ]=F end local C=
aO(co,
[[Reachable moths take priority. Your regular activity resumes afterward.]],10,
nil,ai.muted)C.TextWrapped=true C.TextYAlignment=Enum.TextYAlignment.Top aQ(C,16
,253,cp-32,60)end bu=function(b6)if not a:Guard()then return end if not z or not
z.active then z=B[10770730129](aA)end if not a:IsAllowed()then z.cleanup()z=nil
return end bp()aj.page='Ragdoll Soccer'bI=nil aY:SetAttribute('SoccerLoaded',
true)bH(true)bE(true,true)return z end local function b6(b7,b8)bY(b7,b8,
'Camera-independent aiming with real flight prediction.')if not z or not z.
active then ah.unloadedPage(b7,b8,'Ragdoll Soccer')return end local b9=z local
ca=ah.soccerSection or'Shooting'if(aA.automatic or aA.legitMode)and ca==
'Trajectory'then ca='Shooting'ah.soccerSection=ca end local cb=bV(b7,
'Soccer categories',44,2)aQ(aN(cb,'Category divider',ai.border),0,42,b8,1)local
cc=(aA.automatic or aA.legitMode)and{'Shooting','Aerial','Dribbling','Defense',
'Keeper','Session'}or{'Shooting','Trajectory','Aerial','Dribbling','Defense',
'Keeper','Session'}local cd=math.min(100,b8/#cc)for ce,cf in ipairs(cc)do local
cg=aP(cb,'Soccer '..cf,cf,function()ah.soccerSection=cf bH(true)end,false,true)
aQ(cg,(ce-1)*cd,0,cd-6,40)cg.TextColor3=ca==cf and ai.accent or ai.muted if ca==
cf then aQ(aN(cb,'Selected category',ai.accent),(ce-1)*cd,41,cd-8,2)end end
local ce=b8>=550 local cf=ce and 184 or b8 local cg=ce and b8-cf-16 or b8 local
ch=bV(b7,'Soccer workspace',ca=='Shooting'and 520 or 450,3)local ci=aL(aN(ch,
'Grouped game controls',ai.surface),16,ai.border)aQ(ci,0,0,cg,ca=='Shooting'and
516 or 400)local cj=8 local function ck(cl,cm)local cn=aN(ci,cl)aQ(cn,16,cj,cg-
32,82)cj+=82 aQ(aO(cn,cl,13,Enum.Font.GothamBold),0,7,cg-124,24)local co=aO(cn,
cm,11,nil,ai.muted)aQ(co,0,34,cg-122,40)co.TextWrapped=true aQ(aN(cn,'Divider',
ai.border),0,81,cg-32,1)return cn,co end local function cl(cm,cn,co)local cp=ck(
cn,co)aQ(aP(cp,'Soccer '..cm,aA[cm]and'On'or'Off',function()if cm=='legitMode'
then b9.setLegitMode(not aA.legitMode)else aA[cm]=not aA[cm]end if cm==
'resumeOnTeleport'and A then A.sync()end bH(false)end,aA[cm]),cg-106,8,64,40)end
local function cm(cn,co,cp,cq,C)local D=ck(co,cp)local E=aL(aJ('TextBox',D,{Name
='Soccer '..cn,Text=tostring(aA[cn]),ClearTextOnFocus=false,BackgroundColor3=ai.
deep,TextColor3=ai.accent,FontFace=Font.fromEnum(Enum.Font.GothamMedium),
TextSize=12}),8,ai.border)aQ(E,cg-116,10,76,32)E.FocusLost:Connect(function()aA[
cn]=math.clamp(tonumber(E.Text)or aA[cn],cq,C)E.Text=tostring(aA[cn])end)end
local function cn(co,cp,cq)local C,D=ck(cp,cq)D.Size=UDim2.fromOffset(cg-124,40)
C.Size=UDim2.new(1,-32,0,122)C:FindFirstChild('Divider').Position=UDim2.
fromOffset(0,121)cj+=40 local E=aL(aJ('TextBox',C,{Name='Soccer '..co,Text='',
ClearTextOnFocus=false,BackgroundColor3=ai.deep,TextColor3=ai.accent,Font=Enum.
Font.GothamMedium,TextSize=13}),8,ai.border)aQ(E,cg-108,8,68,32)local F=aL(aN(C,
co..' rail',ai.border),3)aQ(F,7,91,cg-54,4)local H=aL(aN(F,'Fill',ai.accent),3)
local I=aL(aN(F,'Thumb',ai.ink),7)I.Size=UDim2.fromOffset(14,14)I.AnchorPoint=
Vector2.new(0.5,0.5)local J=aJ('TextButton',F,{Name=co..' slider',Text='',
BackgroundTransparency=1,Size=UDim2.new(1,20,0,24),Position=UDim2.fromOffset(-10
,-10)})local function K(L)if not at(L)then L=aA[co]end L=math.clamp(math.floor(L
+0.5),0,70)aA[co]=L local M=L/70 H.Size=UDim2.fromScale(M,1)I.Position=UDim2.
fromScale(M,0.5)E.Text=tostring(L)end K(aA[co])E.FocusLost:Connect(function()K(
tonumber(E.Text))end)local L local function M(N)if F.AbsoluteSize.X>0 then K((N-
F.AbsolutePosition.X)/F.AbsoluteSize.X*70)end end J.InputBegan:Connect(function(
N)if N.UserInputType==Enum.UserInputType.MouseButton1 or N.UserInputType==Enum.
UserInputType.Touch then L=N M(N.Position.X)end end)table.insert(x,c.
InputChanged:Connect(function(N)if L and(N==L or L.UserInputType==Enum.
UserInputType.MouseButton1 and N.UserInputType==Enum.UserInputType.MouseMovement
)then M(N.Position.X)end end))table.insert(x,c.InputEnded:Connect(function(N)if
N==L or L and L.UserInputType==Enum.UserInputType.MouseButton1 and N.
UserInputType==Enum.UserInputType.MouseButton1 then L=nil end end))end if ca==
'Shooting'then cl('silentGoal','Best scoring shot',
'Q/E follows the game\u{2019}s curve inversion setting. No key: smart curve. Instant power inside your range.'
)cl('legitMode','Legit mode',
[[Mouse-guided shot variety across your range. Favors curves and adapts the target height to keeper coverage.]]
)if aA.legitMode then cn('legitCurveStrength','Preferred curve',
[[Favor this bend strength; adapt the direction and reduce it when scoring needs it.]]
)end cl('showTrajectory','Shot trajectory',
[[Validated live trajectory. Release follows the displayed target and bend.]])
cl('showRange','Show shooting range',
[[A pitch marker shows where instant full power and silent aim are active.]])cm(
'shotRange','Shooting range',
"Active distance from the opponent's goal, in studs.",20,300)cl('autoTricks',
'Smart auto tricks',
[[Attempt native bicycles, volleys and headers only with a safe contact and goal path.]]
)if not aA.legitMode then local co=ck('Shot settings',aA.automatic and
[[Automatic: prefer high curves; use quicker or safer alternatives when needed.]]
or'Manual: tune height, curve and range in Trajectory.')aQ(aP(co,
'Soccer settings mode',aA.automatic and'Automatic'or'Manual',function()aA.
automatic=not aA.automatic bH(false)end),cg-130,8,94,36)if not aA.automatic then
cl('precision','Consistent contact','Reduce native spread on assisted shots.')
cl('preferCurve','Prefer curved shots',
'Use a curve when its predicted path is comparably safe.')cl('avoidKeeper',
'Keeper-aware targets','Compare reachable targets against opponents.')end end
elseif ca=='Trajectory'then cl('autoCurve','Automatic curves',
'Compare straight, left and right curve trajectories.')cm('curveStrength',
'Maximum curve','Spin limit for candidate trajectories.',0,70)cm('targetHeight',
'Target height','Percentage of goal height to aim at.',25,85)elseif ca=='Aerial'
then cl('aerialCombos','Aerial combinations',
[[Set the ball up, then choose Header or Volley. Nothing finishes until you choose.]]
)local co,cp=ck('Choose your setup',
[[Use the existing self-lob or rainbow. Continue moving and positioning yourself normally.]]
)cp.Size=UDim2.fromOffset(cg-48,40)for cq,C in ipairs({'Lob','Rainbow'})do aQ(
aP(co,'Aerial setup '..C,C,function()if b9.trickExtras.manualAerial then b9.
trickExtras.cancel('Setup changed')end aA.aerialSetup=C bH(false)end,aA.
aerialSetup==C),(cq-1)*(cg-24)/2,80,(cg-40)/2,34)end co.Size=UDim2.new(1,-32,0,
126)co:FindFirstChild('Divider').Position=UDim2.fromOffset(0,125)cj+=44 local cq
,C=ck('Start / cancel setup',
[[Press this bind once to set up the ball; press it again to cancel the pending aerial finish.]]
)local D=aP(cq,'Soccer aerial start bind',aA.aerialStartKey,function()b9.
captureKey('aerialStart')end)aQ(D,cg-116,8,76,36)ah.soccerSetupButtons={
aerialStart={button=D,field='aerialStartKey'}}local E=aP(cq,
'Start aerial combination','Start / cancel',function()b9.trickExtras.
startAerial()end)aQ(E,0,80,150,34)cq.Size=UDim2.new(1,-32,0,126)cq:
FindFirstChild('Divider').Position=UDim2.fromOffset(0,125)cj+=44 local F,H=ck(
'Choose the airborne finish',
[[Choose Header or Volley during the setup. Your separate bicycle shortcut stays available.]]
)H.Size=UDim2.fromOffset(cg-48,40)for I,J in ipairs({{'Header','aerialHeader',
'aerialHeaderKey'},{'Volley','aerialVolley','aerialVolleyKey'}})do local K=(I-1)
*(cg-24)/2 aQ(aP(F,'Aerial finish '..J[1],J[1],function()b9.trickExtras.
chooseAerial(J[1])end),K,80,(cg-40)/2,34)local L=aP(F,'Soccer aerial bind '..J[2
],aA[J[3] ],function()b9.captureKey(J[2])end,false,true)aQ(L,K,119,(cg-40)/2,28)
ah.soccerSetupButtons[J[2] ]={button=L,field=J[3]}end F.Size=UDim2.new(1,-32,0,
158)F:FindFirstChild('Divider').Position=UDim2.fromOffset(0,157)cj+=76 local I,J
=ck('Shape the finish',
[[Left and Right bend relative to the outgoing shot. The preset locks when you choose the finish.]]
)J.Size=UDim2.fromOffset(cg-48,40)for K,L in ipairs({'Auto','Left','Right',
'Straight'})do aQ(aP(I,'Aerial curve '..L,L,function()aA.aerialCurveMode=L bH(
false)end,aA.aerialCurveMode==L),(K-1)*(cg-24)/4,80,(cg-56)/4,34)end I.Size=
UDim2.new(1,-32,0,126)I:FindFirstChild('Divider').Position=UDim2.fromOffset(0,
125)cj+=44 cn('aerialCurveStrength','Curve strength',
[[Auto uses this as its limit. Left and Right use the selected strength.]])ck(
'One chosen contact',
[[Keeps your chosen finish and curve. If no matching goal path exists, it waits briefly and returns control.]]
)elseif ca=='Dribbling'then cl('autoDribble','Smart auto dribble',
[[Evade approaching tackles into a clear lane. Let each move finish.]])cl(
'autoTricks','Smart auto tricks',
[[Eligible bicycle first, then volley, then header. Also prioritizes airborne Shoot contacts.]]
)cl('tapHoldLob','Tap / hold self-lob',
[[Tap your lob key for a quick pop; hold 0.28 seconds for the original high setup.]]
)cl('airRecovery','Air-turn recovery',
[[Replan airborne turns; header chains keep their heading height.]])cl(
'chainHeaders','Header-first kick-ups',
[[Prefer soft headers while airborne; use a foot touch when the ball is too low.]]
)ah.soccerSetupButtons={}for co,cp in ipairs({{'lob','selfLobKey',
'Soft self-lob','High and slow, close enough to run underneath.'},{'rainbow',
'rainbowKey','Rainbow flick','One native rainbow while moving with possession.'}
,{'chain','chainSetupKey','Chain kick-ups',
[[Press the bind again to stop midair. R cancels setups. Stops after the ball stays lost.]]
},{'flick','flickKey','Directional flick',
[[Hold A/D for a cut, S for a cutback, or W for a knock-on; then press this bind.]]
},{'combo','comboKey','Rainbow to finish',
[[One native rainbow, then the selected reachable finish. Press again to stop.]]
},{'finish','finishKey','Cycle finish choice',
[[Cycle Auto, Bicycle, Volley and Header for combos and auto tricks.]]}})do
local cq=ck(cp[3],cp[4])local C=aP(cq,'Soccer setup bind '..cp[1],aA[cp[2] ],
function()b9.captureKey(cp[1])end)aQ(C,cg-116,8,76,36)ah.soccerSetupButtons[cp[1
] ]={button=C,field=cp[2]}end local co=ck('Silent self-bicycle',
[[Quick loft into a rising bicycle; repeat binds keep it active. Use Stop here to cancel.]]
)local cp=aP(co,'Soccer setup bind bicycle',aA.bicycleKey,function()b9.
captureKey('bicycle')end)aQ(cp,cg-116,6,76,32)ah.soccerSetupButtons.bicycle={
button=cp,field='bicycleKey'}ah.soccerSetupBicycle=aP(co,
'Run soccer setup bicycle','Bicycle',function()b9.setup('bicycle')end)aQ(ah.
soccerSetupBicycle,cg-116,44,76,28)local cq=ck('Finish choice',
[[Auto prioritizes bicycle, volley, then header. Your B setup stays dedicated to bicycle.]]
)ah.soccerFinishChoice=aP(cq,'Soccer finish choice',aA.finishChoice,function()b9
.cycleFinish()bH(false)end)aQ(ah.soccerFinishChoice,cg-116,8,76,36)local C=ck(
'Chain style',
[[Mixed uses a rainbow in possession and light taps for a loose ball.]])aQ(aP(C,
'Soccer chain style',aA.chainSetupStyle,function()local D={'Mixed','Lob',
'Rainbow'}aA.chainSetupStyle=D[(table.find(D,aA.chainSetupStyle)or 1)%#D+1]bH(
false)end),cg-116,8,76,36)local D=ck('Prepare the ball',
'Use a key above or start one setup here.')for E,F in ipairs({{'lob','Lob'},{
'rainbow','Rainbow'},{'chain','Chain'}})do local H=aP(D,'Run soccer setup '..F[1
],F[2],function()b9.setup(F[1])end)aQ(H,8+(E-1)*(cg-48)/3,78,(cg-64)/3,32)if F[1
]=='chain'then ah.soccerSetupChain=H end end D.Size=UDim2.new(1,-32,0,120)local
E=D:FindFirstChild('Divider')if E then E.Position=UDim2.fromOffset(0,119)end cj
+=38 ck('Native skill combinations',
[[Z/C: side chop. X: cutback; sprinting X: knock-on. XX: rainbow.]])elseif ca==
'Keeper'then cl('autoKeeper','Smart auto goalkeeper',
[[Cover shooting angles and time native saves. Only active as goalkeeper.]])ck(
'Manual control',
[[Movement input takes over positioning. Automatic saves stay ready.]])elseif ca
=='Defense'then cl('autoPoke','Smart auto poke',
[[Challenge reachable opponent possession. Prefer a poke to a risky slide.]])cl(
'autoSlide','Smart slide tackle',
[[Intercept aligned runs with a clear lane. Avoid tackles from behind.]])else
cl('resumeOnTeleport','Resume after teleport',
[[Keep the Hub and Soccer tools through lobby and ranked-server changes.]])local
co,cp=ck('Teleport resume',A and A.status or'Preparing resume')local cq=ck(
'Release character controls',
[[Stop current setups and keeper positioning. Shooting stays enabled.]])aQ(aP(cq
,'Soccer release controls','Release',function()b9.releaseControls(
'Character assists released',true)bH(false)end),cg-116,8,76,36)cl('cycleEnabled'
,'Lobby shortcuts','Rejoin the same team as an outfield player or goalkeeper.')
local C=ck('Rejoin as normal player',
'Same team, outfield role. Click to bind; Escape cancels.')ah.soccerBindButton=
aP(C,'Soccer lobby bind',aA.cycleKey,function()b9.captureKey()end)aQ(ah.
soccerBindButton,cg-116,8,76,36)local D=ck('Rejoin as goalkeeper',
'Keep the same team and request its goalkeeper slot.')ah.soccerGoalieBindButton=
aP(D,'Soccer goalie bind',aA.goalieCycleKey,function()b9.captureKey('goalie')end
)aQ(ah.soccerGoalieBindButton,cg-116,8,76,36)local E=ck('Goalkeeper rejoin',
'The server must have a goalkeeper slot available.')aQ(aP(E,'Run goalie cycle',
'Run',function()b9.cycleLobby(true)end),cg-116,8,76,36)local F,H=ck(
'Lobby cycle',b9.cycleStatus)ah.soccerCycleStatus=H aQ(aP(F,'Run lobby cycle',
'Run',function()b9.cycleLobby()end),cg-116,8,76,36)end ci.Size=UDim2.fromOffset(
cg,cj+8)local co=aL(aN(ch,'Shot inspector',ai.deep),16,ai.border)aQ(co,ce and cg
+16 or 0,ce and 0 or ci.Size.Y.Offset+16,cf,340)local cp=ca=='Defense'or ca==
'Keeper'or ca=='Dribbling'or ca=='Aerial'aQ(aO(co,cp and'Live feedback'or
'Shot feedback',13,Enum.Font.GothamBold),16,18,cf-32,24)aQ(aO(co,cp and
'LIVE DECISIONS'or'PREDICTED FLIGHT',9,Enum.Font.GothamBold,ai.accent),16,46,cf-
32,18)local cq=ca=='Aerial'and b9.trickExtras.aerialFeedback()or ca=='Defense'
and b9.defenseFeedback()or ca=='Dribbling'and b9.selfSetup.feedback()or ca==
'Keeper'and b9.autoplay.feedback(ca)or b9.feedback()ah.soccerFeedback=aQ(aO(co,
cq,11,nil,ai.muted),16,84,cf-32,220)ah.soccerFeedback.TextWrapped=true ah.
soccerFeedback.TextYAlignment=Enum.TextYAlignment.Top ch.Size=UDim2.new(1,0,0,ce
and math.max(ci.Size.Y.Offset,340)or ci.Size.Y.Offset+356)local C=bV(b7,
'Soccer actions',40,4)aQ(aP(C,'Unload Ragdoll Soccer','Unload',function()aq()b9.
cleanup()z=nil aY:SetAttribute('SoccerLoaded',false)bH(false)end),0,0,110,36)end
bv=function(b7)if not a:Guard()then return end assert(game.PlaceId==
134954408729617,'Join Basketball Duels to use these controls.')if not v or not v
.active then v=B[10773229738]()for b8,b9 in pairs(aH)do v[b8]=b9 end end bp()aj.
page='Basketball Duels'if not a:IsAllowed()then v.cleanup()v=nil return end bI=
nil aY:SetAttribute('BasketballLoaded',true)bG.Text='Open Basketball Duels'bG.
Size=UDim2.fromOffset(190,44)bH(true)bE(true,true)return v end local function b7
(b8,b9)bY(b8,b9,'Basketball Duels / Connected to your ZeroH workspace')if not v
or not v.active then ah.unloadedPage(b8,b9,'Basketball Duels')return end local
ca=v local cb=3 local cc=bV(b8,'Basketball categories',44,2)aQ(aN(cc,
'Category divider',ai.border),0,42,b9,1)for cd,ce in ipairs({'Shooting',
'Handling','Defense','Session'})do local cf=ah.section==ce local cg=aP(cc,
'Basketball '..ce,ce,function()ah.section=ce bH(true)end,false,true)aQ(cg,(cd-1)
*86,0,82,40)cg.TextColor3=cf and ai.accent or ai.muted cg.TextSize=12 if cf then
aQ(aN(cc,'Active category underline',ai.accent),(cd-1)*86,41,80,2)end end local
cd=b9>=550 and ca.showHUD local ce=cd and 184 or b9 local cf=cd and b9-ce-16 or
b9 local cg=bV(b8,'Basketball workspace',430,3)local ch=aL(aN(cg,
'Grouped game controls',ai.surface),16,ai.border)ch.Size=UDim2.fromOffset(cf,0)
ch.AutomaticSize=Enum.AutomaticSize.Y aW(ch,18)aV(ch,0)local ci=0 local function 
cj(ck,cl,cm)ci+=1 local cn=cf-36 local co=bV(ch,ck,78,ci)local cp=aO(co,ck,13,
Enum.Font.GothamBold,ai.ink)aQ(cp,0,10,cn-cm-8,24)local cq=aO(co,cl,11,nil,ai.
muted)aQ(cq,0,37,cn-8,28)cq.TextWrapped=true aQ(aN(co,'Control divider',ai.
border),0,76,cn,1)return co,cn end local function ck()end local function cl(cm,
cn,co)local cp,cq=cj(cn,co,88)local C=cq local D=ca[cm]local E=aP(cp,cn..
' toggle','',function()ca[cm]=not ca[cm]bH(false)end,false,true)aQ(E,C-64,6,44,
44)E:SetAttribute('ToggleState',D)local F=aL(aN(E,'Switch track',D and ai.accent
or ai.border),12)aQ(F,3,10,38,24)local H=aL(aN(F,'Thumb',D and ai.deep or ai.ink
),9)aQ(H,D and 19 or 3,3,18,18)end local function cm(cn,co,cp,cq,C,D,E)local F,H
=cj(co,cp,90)local I=H F.Size=UDim2.fromOffset(I,110)F:FindFirstChild(
'Control divider').Position=UDim2.fromOffset(0,108)local J=aL(aJ('TextBox',F,{
Name=cn..' value',Text='',ClearTextOnFocus=false,BackgroundColor3=ai.deep,
TextColor3=ai.accent,Font=Enum.Font.GothamMedium,TextSize=13}),9,ai.border)aQ(J,
I-68,8,68,30)local K=aL(aN(F,cn..' rail',ai.border),3)aQ(K,0,83,I,4)local L=aL(
aN(K,'Fill',ai.accent),3)local M=aL(aN(K,'Thumb',ai.ink),7)M.Size=UDim2.
fromOffset(14,14)M.AnchorPoint=Vector2.new(0.5,0.5)local N=aJ('TextButton',K,{
Name=cn..' slider',Text='',BackgroundTransparency=1,Size=UDim2.new(1,20,0,24),
Position=UDim2.fromOffset(-10,-10)})local function O(P)P=math.clamp(math.floor((
P-cq)/D+0.5)*D+cq,cq,C)ca[cn]=P if cn=='percentage'then ca.usePercentage=P<100
end local Q=(P-cq)/(C-cq)L.Size=UDim2.fromScale(Q,1)M.Position=UDim2.fromScale(Q
,0.5)J.Text=(D<1 and string.format('%.2f',P)or tostring(P))..E end O(ca[cn])J.
FocusLost:Connect(function()O(tonumber((J.Text:gsub('[^%d%.%-]','')))or ca[cn])
end)local P local function Q(R)if K.AbsoluteSize.X>0 then O(cq+(R-K.
AbsolutePosition.X)/K.AbsoluteSize.X*(C-cq))end end N.InputBegan:Connect(
function(R)if R.UserInputType==Enum.UserInputType.MouseButton1 or R.
UserInputType==Enum.UserInputType.Touch then P=R Q(R.Position.X)end end)table.
insert(x,c.InputChanged:Connect(function(R)if P and(R==P or R.UserInputType==
Enum.UserInputType.MouseMovement)then Q(R.Position.X)end end))table.insert(x,c.
InputEnded:Connect(function(R)if R==P or R.UserInputType==Enum.UserInputType.
MouseButton1 then P=nil end end))end if ah.section=='Shooting'then ck('SHOOTING'
)cl('enabled','Auto Green','Hold shoot; release at the green target.')cm(
'percentage','Green Chance','Chance of assisting each shot.',0,100,1,'%')cl(
'preserveFakes','Preserve Pump Fakes','Quick taps under 160 ms stay manual.')cm(
'timingOffset','Release Adjustment','Negative values release earlier.',-100,100,
5,' ms')end if ah.section=='Handling'then ck('BALL HANDLING')cl('autoDribble',
'Auto Dribble','Repeat crossovers; pause for shots and manual actions.')cm(
'dribbleInterval','Dribble Interval','Time between automatic crossovers.',0.35,
1.5,0.05,' s')end if ah.section=='Defense'then ck('DEFENSE')cl('autoBlock',
'Auto Block','Block nearby shot gathers.')cl('autoSteal','Auto Steal',
'Attempt steals near the opposing ball handler.')cm('defenseRange',
'Defense Distance','Range for defensive assistance.',2,8,0.5,' ft')cm(
'stealInterval','Steal Interval','Minimum time between steal attempts.',0.75,2,
0.05,' s')end if ah.section=='Session'then ck('SESSION')cl('jumpersOnly',
'Jump Shots Only','Keep layups and dunks under manual control.')cl('showHUD',
'Shot Feedback','Show timing, contest and recent releases here.')end if ca.
showHUD then local cn=aL(aN(cg,'Shot feedback',ai.deep),16,ai.border)aQ(cn,cd
and cf+16 or 0,cd and 0 or 440,ce,350)aQ(aO(cn,'Shot feedback',13,Enum.Font.
GothamBold),16,18,ce-32,24)aQ(aO(cn,'LATEST SHOT',9,Enum.Font.GothamBold,ai.
muted),16,44,ce-32,18)ah.shotGrade=aQ(aO(cn,ca.lastResult and tostring(ca.
lastResult.grade)or'Waiting',26,Enum.Font.GothamBold,ai.accent),16,82,ce-32,40)
for co=1,7 do local cp=aL(aN(cn,'Timing segment '..co,(co==4 or co==5)and ai.
accent or ai.border),3)aQ(cp,16+(co-1)*((ce-32)/7),151,(ce-44)/7,(co==4 or co==5
)and 20 or 12)end w=aQ(aO(cn,ca.feedback(),11,nil,ai.muted),16,190,ce-32,142)w.
TextYAlignment=Enum.TextYAlignment.Top w.TextWrapped=true w.TextTruncate=Enum.
TextTruncate.None end local function cn()if not cg.Parent then return end local
co=ch.AbsoluteSize.Y cg.Size=UDim2.new(1,0,0,math.max(co,ca.showHUD and(cd and
350 or co+366)or 0))local cp=cg:FindFirstChild('Shot feedback')if cp and not cd
then cp.Position=UDim2.fromOffset(0,co+16)end end table.insert(x,ch:
GetPropertyChangedSignal('AbsoluteSize'):Connect(cn))task.defer(cn)local co
local cp=0 local function cq(C,D)if not co then cb+=1 co=bV(b8,
'Basketball actions',40,cb)end local E={['Reset Session Stats']='Reset stats',[
'Disable All Automation']='Disable all',['Unload Basketball Duels']='Unload'}
local F=math.min(126,math.floor((b9-16)/3))aQ(aP(co,C,E[C]or C,D),cp*(F+8),0,F,
36)cp+=1 end cq('Reset Session Stats',function()ca.resetStats()bH(false)end)cq(
'Disable All Automation',function()ca.disableAll()bH(false)end)cq(
'Unload Basketball Duels',function()aq()ca.cleanup()v=nil aY:SetAttribute(
'BasketballLoaded',false)bG.Text='Open Zeroh Hub'bG.Size=UDim2.fromOffset(138,44
)bH(false)end)end local b8=0 local b9=f.Heartbeat:Connect(function(b9)b8+=b9 if
b8<0.2 then return end b8=0 if y and y.active then if ah.animalSummary and ah.
animalSummary.Parent then ah.animalSummary.Text=y.status end if ah.
animalFeedback and ah.animalFeedback.status.Parent then ah.animalFeedback.status
.Text=y.mothStatus for ca,cb in ipairs({'mothShots','mothCatches','mothShards'})
do ah.animalFeedback[cb].Text=tostring(y[cb]or 0)end end end if z and z.active
then if ah.soccerFeedback and ah.soccerFeedback.Parent then local ca=ah.
soccerSection ah.soccerFeedback.Text=ca=='Aerial'and z.trickExtras.
aerialFeedback()or ca=='Defense'and z.defenseFeedback()or ca=='Dribbling'and z.
selfSetup.feedback()or ca=='Keeper'and z.autoplay.feedback(ca)or z.feedback()end
if ah.soccerBindButton and ah.soccerBindButton.Parent then ah.soccerBindButton.
Text=z.binding=='team'and'Press key...'or aA.cycleKey end if ah.
soccerGoalieBindButton and ah.soccerGoalieBindButton.Parent then ah.
soccerGoalieBindButton.Text=z.binding=='goalie'and'Press key...'or aA.
goalieCycleKey end for ca,cb in pairs(ah.soccerSetupButtons or{})do if cb.button
.Parent then cb.button.Text=z.binding==ca and'Press key...'or aA[cb.field]end
end if ah.soccerSetupChain and ah.soccerSetupChain.Parent then ah.
soccerSetupChain.Text=z.selfSetup.chain and'Stop'or'Chain'end if ah.
soccerSetupBicycle and ah.soccerSetupBicycle.Parent then ah.soccerSetupBicycle.
Text=z.selfSetup.bicycle and'Stop'or'Bicycle'end if ah.soccerFinishChoice and ah
.soccerFinishChoice.Parent then ah.soccerFinishChoice.Text=aA.finishChoice end
if ah.soccerCycleStatus and ah.soccerCycleStatus.Parent then ah.
soccerCycleStatus.Text=z.cycleStatus end end if v and v.active and w and w.
Parent and a2.Visible then w.Text=v.feedback()if ah.shotGrade and ah.shotGrade.
Parent then ah.shotGrade.Text=v.lastResult and tostring(v.lastResult.grade)or
'Waiting'end end end)local ca={enabled={equip=false,pull=false,throw=false},
message='Ready',busy=false}au(ca.enabled,ax.food)local cb='Game library'local cc
=120219252362013 local function cd(ce,...)if ce~='Training_Stop'and not a:
IsAllowed()then return false,'Validate your ZeroH key.'end if game.PlaceId~=cc
then return false,'Join Throw Food For Animals first'end local cf=game:
GetService('ReplicatedStorage'):FindFirstChild('Remotes')local cg=cf and cf:
FindFirstChild(ce)if not cg or not cg:IsA('RemoteFunction')then return false,ce
..' unavailable'end local ch,ci=pcall(cg.InvokeServer,cg,...)if not ch then
return false,tostring(ci)end if ci==false then return false,ce..' rejected'end
return true,tostring(ci)end function ah.stopFood()for ce in pairs(ca.enabled)do
ca.enabled[ce]=false end cd('Training_Stop')end local function ce()local cf=
workspace:FindFirstChild('Plots')if not cf then return nil end for cg,ch in
ipairs(cf:GetChildren())do if ch:GetAttribute('OwnerUserId')==i.UserId then
return ch end end return nil end local function cf()local cg=ce()return cg and
cg:FindFirstChild('PullUpStand',true)end local function cg()local ch=cf()local
ci=i.Character and i.Character:FindFirstChild('HumanoidRootPart')local cj=ch and
ch:FindFirstChild('Main',true)if not ci or not cj or not cj:IsA('BasePart')then
return false,'Bar or character unavailable'end ci.CFrame=cj.CFrame*CFrame.new(0,
0,-4)return true,'Moved to your pull-up bar'end local function ch(ci)if ci==
'equip'then return cd('Plot_EquipBest')end if ci=='pull'then local cj,ck=cg()if
not cj then return cj,ck end return cd('Training_Start')end if ci=='throw'then
return cd('Throw_Start')end return false,'Unknown action'end local ci={{
'Auto Equip Best','equip','Refresh your best animals every 10 seconds.'},{
'Auto Pull-Ups','pull','Go to your bar and request training.'},{
'Auto Throw Food','throw','Request a food throw every 5 seconds.'}}bs=function()
if not a:Guard()then return end bp()cb=aj.page aj.page='Throw Food Tools'bI=nil
bH(true)end local function cj(ck,cl)bY(ck,cl,
[[Controls for Throw Food For Animals. Server responses appear below.]])local cm
=bV(ck,'Game actions',44,2)local cn=aP(cm,'Back from tools','Back',function()ca.
enabled.pull=false ca.enabled.throw=false cd('Training_Stop')aj.page=cb bH(true)
end)aQ(cn,0,0,68,44)local co=aP(cm,'Stop training','Stop training',function()ca.
enabled.pull=false local co,cp=cd('Training_Stop')ca.message=co and
'Training stop accepted'or cp bH(false)end)aQ(co,76,0,math.max(130,cl-76),44)
local cp=bV(ck,'Live status',114,3)cp.BackgroundColor3=ai.surface cp.
BackgroundTransparency=0 aL(cp,12,ai.border)local cq=aO(cp,'',13,Enum.Font.
GothamMedium,ai.ink)cq.TextWrapped=true cq.TextYAlignment=Enum.TextYAlignment.
Top aQ(cq,12,9,cl-24,96)local function C()local D=i:FindFirstChild('leaderstats'
)local E=D and D:FindFirstChild('Throw Power')local F=ce()cq.Text=string.format(
'Throw power: %s / Plot: %s\nBar: %s\n%s',E and tostring(E.Value)or'?',F and F.
Name or'none',cf()and tostring(cf():GetAttribute('StandName')or'found')or'none',
ca.message)end for D,E in ipairs(ci)do local F,H,I=table.unpack(E)local J,K=b2(
ck,cl,D+3,F,I,58)K.TextWrapped=true local L local function M()local N=ca.enabled
[H]L.Text=N and'On'or'Off'L.BackgroundColor3=N and ai.selected or ai.surface L.
TextColor3=N and ai.accent or ai.ink end L=aP(J,F..' toggle','',function()if
game.PlaceId~=cc then ca.message='Join Throw Food For Animals first'C()return
end ca.enabled[H]=not ca.enabled[H]if ca.enabled[H]then local N,O=ch(H)ca.
message=N and(F..' requested')or O if not N then ca.enabled[H]=false end elseif
H=='pull'then local N,O=cd('Training_Stop')ca.message=N and'Training stopped'or
O end M()C()end)aQ(L,cl-70,9,58,44)M()end C()task.spawn(function()local D=0
while a0()and cp:IsDescendantOf(bf)and not bG.Visible do task.wait(1)if not cp:
IsDescendantOf(bf)then break end D+=1 if D%5==0 and ca.enabled.throw then local
E,F=ch('throw')ca.message=E and'Throw requested'or F if not E then ca.enabled.
throw=false end end if D%10==0 and ca.enabled.equip then local E,F=ch('equip')ca
.message=E and'Equip requested'or F if not E then ca.enabled.equip=false end end
if D%10==0 and ca.enabled.pull then local E,F=ch('pull')ca.message=E and
'Training requested'or F if not E then ca.enabled.pull=false end end C()end end)
end local ck='Game library'local cl={ore='',threshold='',balance='',cost=''}au(
cl,ax.mining)br=function()if not a:Guard()then return end bp()ck=aj.page aj.page
='Mining tools'bI=nil bH(true)end local function cm(cn,co)local cp=bV(cn,
'Game actions',44,1)local cq=aP(cp,'Back to games','Back',function()aj.page=ck
bH(true)end)aQ(cq,0,0,68,44)local C=aP(cp,'Roblox game link','Game link',
function()bq(o.name,'Copy the link and open it in your browser.',nil,{link=p})
end)aQ(C,76,0,co-76,44)local D=bV(cn,'Join Eternal Mining Incremental',44,2)
local E=ab==o local F=aP(D,'Teleport to game',E and'Already in this game'or
'Teleport to game',function()if not E then bq(o.name,
'Open the Roblox join prompt.',nil,{action=bx(o)})end end,true)F.Size=UDim2.
fromScale(1,1)F.Interactable=not E F.Selectable=not E local function H(I,J,K,L,M
)aQ(aO(I,K,12,Enum.Font.GothamMedium),12,L,co-24,18)local N=aL(aJ('TextBox',I,{
Name=K,Text=cl[J],PlaceholderText='Enter a number',PlaceholderColor3=ai.muted,
ClearTextOnFocus=false,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=ai.ink
,Font=Enum.Font.GothamMedium,TextSize=14,BackgroundColor3=ai.deep}),8,ai.border)
aJ('UIPadding',N,{PaddingLeft=UDim.new(0,9),PaddingRight=UDim.new(0,9)})aQ(N,12,
L+20,co-24,36)N:GetPropertyChangedSignal('Text'):Connect(function()cl[J]=N.Text
M()end)end local function I(J,K)local L=tonumber((cl[J]:gsub(',','')))if L and L
>=0 and L<math.huge and(not K or L%1==0)then return L end end local function J(K
,L)local M=bV(cn,K,221,L)M.BackgroundColor3=ai.surface M.BackgroundTransparency=
0 aL(M,12,ai.border)aQ(aO(M,K,15,Enum.Font.GothamBold,ai.accent),12,8,co-24,26)
local N=aO(M,'',13,nil,ai.muted)N.TextWrapped=true N.TextTruncate=Enum.
TextTruncate.None aQ(N,12,167,co-24,44)return M,N end local K,L=J(
'Ore tracker and sell reminder',3)local function M()local N=I('ore',true)local O
=I('threshold',true)local P=N and O and O>0 and N>=O L.TextColor3=P and ai.
accent or ai.muted if not N or not O or O<=0 then L.Text=
[[Enter your ore total and a positive sell threshold (whole numbers).]]elseif P
then L.Text=('Time to sell. %.12g / %.12g ore.'):format(N,O)else L.Text=(
'%.12g / %.12g ore. %.12g to go.'):format(N,O,O-N)end end H(K,'ore','Ore held',
38,M)H(K,'threshold','Remind me at (ore)',103,M)M()local N,O=J(
'Upgrade calculator',4)local function P()local Q=I('balance')local R=I('cost')if
not Q or not R then O.Text=
'Enter the balance and upgrade cost in the same currency.'elseif Q>=R then O.
Text=('Affordable. %.12g left after buying.'):format(Q-R)else O.Text=(
'You need %.12g more.'):format(R-Q)end end H(N,'balance','Current balance',38,P)
H(N,'cost','Upgrade cost',103,P)P()end local function cn(co,cp)bY(co,cp,
'Write and save Luau drafts for this session.')local cq=bV(co,'Editor surface',
252,2)cq.BackgroundColor3=ai.deep cq.BackgroundTransparency=0 aL(cq,12,ai.border
)local C=aO(cq,'Luau draft',12,Enum.Font.GothamBold,ai.accent)aQ(C,12,6,cp-24,28
)local D=aX(cq,'Draft scroll')aQ(D,7,37,cp-14,207)aV(D,0)aW(D,6)local E=aJ(
'TextBox',D,{Name='Draft text',BackgroundTransparency=1,Font=Enum.Font.Code,
TextSize=14,TextColor3=ai.ink,PlaceholderText='-- Write a Luau draft',
PlaceholderColor3=ai.muted,ClearTextOnFocus=false,MultiLine=true,TextWrapped=
true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.
Top,AutomaticSize=Enum.AutomaticSize.Y,Size=UDim2.new(1,0,0,194),Text=aj.draft.
text})E:GetPropertyChangedSignal('Text'):Connect(function()aj.draft.text=E.Text
end)local F=bV(co,'Draft actions',44,3)local H=bV(co,'Draft status',34,4)local I
=aO(H,aj.draft.saved and'Draft snapshot saved; changes autosave.'or
'Draft changes save automatically.',12,nil,ai.muted)I.TextWrapped=true I.
TextTruncate=Enum.TextTruncate.None aQ(I,0,0,cp,34)local J=7 local K=math.floor(
(cp-J*2)/3)local L=aP(F,'Save draft','Save draft',function()aj.draft.saved=E.
Text I.Text='Draft snapshot saved; changes autosave.'end,true)local M=aP(F,
'Restore draft','Restore',function()if aj.draft.saved==nil then I.Text=
'Save a draft before restoring.'return end E.Text=aj.draft.saved I.Text=
'Saved draft restored.'end)local N=aP(F,'Select draft text','Select text',
function()if E.Text==''then I.Text='Enter some text to select.'return end E:
CaptureFocus()E.CursorPosition=#E.Text+1 E.SelectionStart=1 I.Text=
"Text selected. Use your device's Copy command."end)for O,P in ipairs({L,M,N})do
aQ(P,(K+J)*(O-1),0,K,44)P.TextSize=cp<255 and 11 or 13 end end local function co
(cp,cq,C)bZ(cp,cq,C)local D=aP(cp,'Browse games','Browse games',function()aj.
page='Game library'bH(true)end,true)D.Size=UDim2.fromOffset(132,44)D.LayoutOrder
=4 end local function cp(cq,C,D)local E=bV(cq,'Saved game profiles',0,1)E.
AutomaticSize=Enum.AutomaticSize.Y bX(E,C,D,true)end local function cq(C)local D
=aL(aN(C,'Sunset city',Color3.new(1,1,1)),17,ag('#945A84'))D.ClipsDescendants=
true local E=aJ('UIGradient',D,{Color=ColorSequence.new({ColorSequenceKeypoint.
new(0,ag('#21183D')),ColorSequenceKeypoint.new(0.48,ag('#633B75')),
ColorSequenceKeypoint.new(0.78,ag('#CD6F88')),ColorSequenceKeypoint.new(1,ag(
'#EE9F86'))}),Rotation=90})E.Name='Sunset gradient'local function F(H,I,J,K,L,M)
local N=aL(aN(D,H,ag(I)),999)N.AnchorPoint=Vector2.new(0.5,0.5)N.Position=UDim2.
fromScale(J,K)N.Size=UDim2.new(L,0,L,0)N.BackgroundTransparency=1-M aJ(
'UIAspectRatioConstraint',N,{AspectRatio=1})return N end F('Sun haze','#FFD2AA',
0.73,0.51,0.49,0.12)local H=F('Sun','#FFFFFF',0.73,0.51,0.38,1)aM(H,ag('#FFDAA8'
),ag('#EE8F8B'),90)for I,J in ipairs({{0.12,0.34},{0.39,0.28},{0.56,0.35},{0.82,
0.2},{0.92,0.32}})do local K=aN(D,'Sky light',ag('#FFE4D1'))K.Position=UDim2.
fromScale(J[1],J[2])K.Size=UDim2.fromOffset(2,2)K.BackgroundTransparency=0.38
end local I=aN(D,'Waterfront',Color3.new(1,1,1))I.Position=UDim2.fromScale(0,
0.73)I.Size=UDim2.fromScale(1,0.28)aM(I,ag('#442948'),ag('#211B37'),90)local J=
aN(D,'Horizon',ag('#FFAC95'))J.Position=UDim2.fromScale(0,0.73)J.Size=UDim2.new(
1,0,0,1)J.BackgroundTransparency=0.45 for K,L in ipairs({{0.02,0.07,0.13},{0.1,
0.1,0.22},{0.21,0.07,0.16},{0.29,0.11,0.29},{0.41,0.06,0.19},{0.48,0.12,0.13},{
0.61,0.08,0.22},{0.7,0.1,0.29},{0.81,0.07,0.17},{0.89,0.09,0.24}})do local M,N,O
=unpack(L)local P=aN(D,'Building '..K,ag(K%2==0 and'#31213D'or'#422A4C'))P.
Position=UDim2.fromScale(M,0.73-O)P.Size=UDim2.fromScale(N,O)if K%2==0 then
local Q=aN(P,'Roof',P.BackgroundColor3)Q.Position=UDim2.fromScale(0.22,-0.13)Q.
Size=UDim2.fromScale(0.56,0.15)end for Q=1,3 do local R=aN(P,'Window',ag(
'#E9A28A'))R.Position=UDim2.fromScale(0.24+(Q%2)*0.31,Q*0.21)R.Size=UDim2.new(
0.22,0,0,2)R.BackgroundTransparency=0.38 end end for K=1,5 do local L=aN(D,
'Light reflection',ag('#F69E94'))L.AnchorPoint=Vector2.new(0.5,0)L.Position=
UDim2.fromScale(0.73+(K%2)*0.05,0.75+K*0.032)L.Size=UDim2.new(0.22-K*0.025,0,0,1
)L.BackgroundTransparency=0.55+K*0.07 end local K=aL(aO(D,'Z',19,Enum.Font.
GothamBold,ag('#341C41')),8)K.BackgroundTransparency=0 K.BackgroundColor3=ag(
'#FFD0B5')K.TextXAlignment=Enum.TextXAlignment.Center aQ(K,18,17,33,33)local L=
aO(D,'Zeroh Scripts',32,Enum.Font.GothamBold,ag('#FFF0E7'))L.Position=UDim2.
fromOffset(18,57)L.Size=UDim2.new(1,-36,0,42)if aj.themeName~='Vice Sunset'then
E.Color=ColorSequence.new(ai.deep,ai.selected)for M,N in ipairs(D:
GetDescendants())do if N:IsA('Frame')then N.BackgroundColor3=N.Name=='Sun'and ai
.accent or ai.selected elseif N:IsA('UIGradient')then N.Color=ColorSequence.new(
ai.deep,ai.selected)elseif N:IsA('UIStroke')then N.Color=ai.border elseif N:IsA(
'TextLabel')then N.TextColor3=ai.ink end end K.BackgroundColor3=ai.accent K.
TextColor3=ai.deep L.TextColor3=ai.ink end return D,L end function ah.
startupSurface(C)local D=aJ('ImageLabel',C,{Name='Startup ZH logo',Image=a:Logo(
),BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit})local E=aO(C,
'YOUR NEXT SESSION',10,Enum.Font.GothamBold,ai.accent)local F=aO(C,'ZEROH',38,
Enum.Font.GothamBold,ai.ink)local H=aO(C,'Preparing your workspace',13,Enum.Font
.GothamMedium,ai.muted)local I=aO(C,'0%',11,Enum.Font.GothamMedium,ai.muted)for
J,K in ipairs({E,F,H,I})do K.TextXAlignment=Enum.TextXAlignment.Center end local
J=aL(aN(C,'Workspace loading track',ai.border),3)local K=aL(aN(J,
'Workspace loading progress',ai.accent),3)K.Size=UDim2.fromScale(0,1)local 
function L(M,N)local O=math.max(20,math.floor(N*0.15))local P=math.min(320,M-40)
aQ(D,M/2-70,O,140,95)aQ(E,0,O+112,M,20)aQ(F,0,O+150,M,48)aQ(H,0,O+218,M,26)aQ(J,
(M-P)/2,O+266,P,4)aQ(I,0,O+286,M,20)end return H,I,K,L end local function C(D,E)
ah.loading=true ah.renderReady=false ah.iconReady=false task.spawn(function()
local F=pcall(function()game:GetService('ContentProvider'):PreloadAsync({
'rbxthumb://type=GameIcon&id='..tostring(game.GameId)..'&w=150&h=150'})end)ah.
iconReady=true if aY.Parent then aY:SetAttribute('LoadingIconResult',F and
'Loaded'or'Fallback')end end)a2.Visible=true local F=aJ('Frame',D,{Name=
'Startup',BackgroundTransparency=1,BorderSizePixel=0,Active=true,ZIndex=9})local
H,I,J,K=ah.startupSurface(F)local function L()local M=a2.Size.X.Offset local N=
a2.Size.Y.Offset if M<100 or N<150 then return end local O=ah.sidebarWidth or(M<
620 and 108 or 148)F.Position=UDim2.fromOffset(O+20,80)F.Size=UDim2.fromOffset(M
-O-40,N-100)K(F.Size.X.Offset,F.Size.Y.Offset)end ah.fitLoading=L local M=os.
clock()local N=1 aY:SetAttribute('LoadingStarted',M)aY:SetAttribute(
'MinimumLoadingSeconds',N)aY:SetAttribute('LoadingState','Loading')aY:
SetAttribute('LoadingPlacement','Inside Dock window')local O O=f.Heartbeat:
Connect(function()if not a0()or not F.Parent then O:Disconnect()return end local
P=os.clock()-M local Q=game:IsLoaded()local R=(Q and 1 or 0)+(ah.renderReady and
1 or 0)+(ah.iconReady and 1 or 0)local S=R/3 J.Size=UDim2.fromScale(S,1)I.Text=
string.format('%02d%%',math.floor(S*100))H.Text=not Q and'Waiting for Roblox'or
not ah.renderReady and'Building your workspace'or not ah.iconReady and
'Loading your game icon'or'Your workspace is ready'aY:SetAttribute(
'LoadingElapsed',P)if P>=N and R==3 then O:Disconnect()J.Size=UDim2.fromScale(1,
1)ah.loading=false ah.fitLoading=nil aY:SetAttribute('LoadingState','Transition'
)E()end end)L()return F,L,function()if O then O:Disconnect()end ah.loading=false
ah.fitLoading=nil end end local D,E local F local H local I=0 bH=function(J)if
not a0()then return end local K=a1.AbsoluteSize if K.X<250 or K.Y<220 then
return end local L=math.min(1000,math.floor(K.X)-24)local M=math.min(760,math.
floor(K.Y)-24)local N=L<620 local O=N and 14 or 24 local P=64 local Q=N and 108
or 148 local R=bf.CanvasPosition D,E=K.X,K.Y a2.Size=UDim2.fromOffset(L,M)a8(a4)
bT()ah.recolor()a:SetTheme(ai)bJ=false bK=false bb.Visible=false bc.Visible=true
bd.Visible=true bn.Visible=true bc.BackgroundColor3=ai.sidebar local S=bc:
FindFirstChildOfClass('UICorner')if S then S.CornerRadius=UDim.new(0,26)end bO.
Visible=false bM.Visible=false bB.Visible=false bR.Visible=false bQ.Parent=bc bQ
.Text='WORKSPACE'bQ.Visible=true aQ(bQ,14,18,Q-28,18)bS.Visible=true bS.TextSize
=10 bS.TextWrapped=true aQ(bS,14,M-P-58,Q-28,40)aQ(a9,0,0,L,P)aQ(bi,22,14,44,36)
bi.Text=''bi.BackgroundTransparency=1 aQ(bj,76,14,130,20)if not ah.brandSubtitle
then ah.brandSubtitle=aO(a9,'STUDIO WORKSPACE',9,Enum.Font.GothamMedium,ai.muted
)end ah.brandSubtitle.TextColor3=ai.muted aQ(ah.brandSubtitle,76,36,140,14)bj.
TextSize=15 bj.Visible=true bk.Visible=false aQ(ba,220,0,math.max(0,L-430),P)aQ(
bF,L-58,13,40,40)aQ(ah.themeButton,L-198,15,126,36)aQ(bl,0,P,L,1)aQ(bc,0,P+1,Q,M
-P-1)aQ(bn,Q-1,0,1,M-P)aQ(be,8,54,Q-16,M-P-120)be.ScrollBarThickness=2 be.
ScrollBarImageColor3=ai.border be.ScrollingEnabled=true be.CanvasSize=UDim2.
fromOffset(0,#bP*48)local T=not ah.loading and ah.activeTab()or nil for U,V in
ipairs(bP)do local W=bL[V[1] ]aQ(W,0,(U-1)*48,Q-16,42)local X=V[1]==T local Y=W:
FindFirstChild('Selection')Y.Visible=X Y.BackgroundColor3=ai.selected local Z=Y:
FindFirstChild('Accent')if Z then Z.Visible=false end local _=W:
FindFirstChildOfClass('TextLabel')aQ(_,36,0,Q-54,42)_.TextXAlignment=Enum.
TextXAlignment.Left _.TextSize=N and 10 or 12 _.TextColor3=X and ai.accent or ai
.muted local cr=W:FindFirstChild(V[2]..' icon')aQ(cr,10,12,18,18)for cs,ct in
ipairs(cr:GetChildren())do ct.BackgroundColor3=X and ai.accent or ai.muted end
end ah.sidebarWidth=Q local cr=UDim2.fromOffset(Q,P+1)if H then H:Cancel()end bg
.Position=cr bg.Size=UDim2.fromOffset(L-Q,math.max(1,M-P-1))bf.Size=UDim2.
fromScale(1,1)bf.Active=true bf.ScrollingEnabled=true bf.ScrollBarThickness=6
local cs=F~=aj.page local ct=L-Q-O*2-bf.ScrollBarThickness local U=ct>=620 and 2
or 1 for V,W in ipairs(x)do W:Disconnect()end table.clear(x)w=nil ah.shotGrade=
nil ah.animalSummary=nil ah.animalFeedback=nil ah.soccerFeedback=nil ah.
soccerBindButton=nil ah.soccerGoalieBindButton=nil ah.soccerCycleStatus=nil ah.
soccerSetupButtons=nil ah.soccerSetupChain=nil ah.soccerSetupBicycle=nil ah.
soccerFinishChoice=nil bf:ClearAllChildren()aW(bf,O)aV(bf,N and 10 or 10)ah.
heading(bf,ct)if aj.page=='Themes'then ah.themesPage(bf,ct)elseif aj.page==
'Game library'then b1(bf,ct,U)elseif aj.page=='Overview'then co(bf,ct,N)elseif
aj.page=='Favorites'then cp(bf,ct,U)elseif aj.page=='Snipe For Animals'then b5(
bf,ct)elseif aj.page=='Ragdoll Soccer'then b6(bf,ct)elseif aj.page==
'Basketball Duels'then b7(bf,ct)elseif aj.page=='Universal scripts'then ah.
universalSection(bf,ct,2)elseif aj.page=='Universal'then b4(bf,ct)elseif aj.page
=='Session tools'then ah.sessionPage(bf,ct)elseif aj.page=='Mining tools'then
cm(bf,ct)elseif aj.page=='Throw Food Tools'then cj(bf,ct)elseif aj.page==
'Editor'then cn(bf,ct)else b3(bf,ct)end bf.CanvasPosition=J and Vector2.zero or
R if cs then bg.Position=cr+UDim2.fromOffset(14,0)H=aK(bg,0.24,{Position=cr})end
bg.Visible=not ah.loading ah.themeButton.Interactable=not ah.loading for V,W in
pairs(bL)do W.Interactable=not ah.loading end if ah.fitLoading then ah.
fitLoading()end F=aj.page aY:SetAttribute('CurrentPage',aj.page)ah.renderReady=
true end local cr,cs,ct local J=false bE=function(K,L)if not a0()or cr then
return end a5=nil if K and not L and not J and aj.reopen~='Last page'then aj.
page=aj.reopen end if K then J=false else J=aj.page~='Game library'and aj.page~=
'Settings'end bI=nil bN(false)bp()aY:SetAttribute('Minimized',not K)I+=1 local M
=I bG.Visible=not K if K then a2.Visible=true bh.Scale=0.96 bH(true)aK(bh,0.42,{
Scale=1})else aK(bh,0.18,{Scale=0.96}).Completed:Once(function(N)if N==Enum.
PlaybackState.Completed and a0()and I==M then a2.Visible=false end end)end if c.
PreferredInput==Enum.PreferredInput.Gamepad then d.SelectedObject=K and bL[ah.
activeTab()]or bG end end local K=aJ('ScreenGui',j,{Name=l,Enabled=false,
ResetOnSpawn=false,ScreenInsets=Enum.ScreenInsets.None,ClipToDeviceSafeArea=
false,SafeAreaCompatibility=Enum.SafeAreaCompatibility.None,DisplayOrder=aY.
DisplayOrder-1})local L=aN(K,'Sunset backdrop',Color3.new(1,1,1))L.Size=UDim2.
fromScale(1,1)L.BackgroundTransparency=0.28 aM(L,ag('#382343'),ag('#10192C'),32)
cr,cs,ct=C(a2,function()cr:Destroy()cr=nil aK(L,0.6,{BackgroundTransparency=1}).
Completed:Once(function()K:Destroy()end)aY:SetAttribute('LoadingState','Ready')
bE(true)end)ba.InputBegan:Connect(function(M)if a5 or not a0()or not a2.Visible
or bG.Visible or bo.Visible or bK then return end if M.UserInputType==Enum.
UserInputType.MouseButton1 or M.UserInputType==Enum.UserInputType.Touch then a5=
M a6=Vector2.new(M.Position.X,M.Position.Y)a7=a4 end end)local M=c.InputChanged:
Connect(function(M)if not a5 or not a0()then return end local N=a5.UserInputType
==Enum.UserInputType.MouseButton1 if(N and M.UserInputType==Enum.UserInputType.
MouseMovement)or(not N and M==a5)then local O=Vector2.new(M.Position.X,M.
Position.Y)a8(a7+O-a6)end end)local N=c.InputEnded:Connect(function(N)if a5 and(
N==a5 or(a5.UserInputType==Enum.UserInputType.MouseButton1 and N.UserInputType==
Enum.UserInputType.MouseButton1))then a5=nil end end)local O=c.
WindowFocusReleased:Connect(function()a5=nil end)local P=c.InputBegan:Connect(
function(P,Q)if not a0()or c:GetFocusedTextBox()then return end if P.KeyCode==
Enum.KeyCode.RightShift then bE(not a2.Visible)elseif Q then return elseif P.
KeyCode==Enum.KeyCode.Escape and bo.Visible then bp()elseif P.KeyCode==Enum.
KeyCode.Escape and bK then bN(false)end end)local function Q()if v then for R in
pairs(aH)do local S=v[R]if type(S)==type(aH[R])then aH[R]=S end end end return{
version=1,userId=i.UserId,hub=ar(aj),window={x=a4.X,y=a4.Y},basketball=ar(aH),
soccer=ar(aA),animals=ar(az),utilities={antiIdle=ah.utilities.antiIdle},food=ar(
ca.enabled),mining=ar(cl)}end local R local S if ax.version==1 then local T,U=
pcall(ak.JSONEncode,ak,ax)if T then S=U end end local T=0 local U=false aq=
function()local V=Q()am[an]=ar(V)if not ap or as(V,R)then return end local W,X=
pcall(ak.JSONEncode,ak,V)local Y,Z=false,X if W then if S then pcall(writefile,
al..'.bak',S)end Y,Z=pcall(writefile,al,X)end if Y then R=V S=X ao=
'All settings saved automatically'T=os.clock()+0.75 else ao=
'Saved for this session; file save failed (retrying)'T=os.clock()+5 if not U
then U=true warn('ZeroH settings could not be written: '..tostring(Z))end end aY
:SetAttribute('SettingsSaveStatus',ao)end local V=0 local W=f.Heartbeat:Connect(
function(W)V+=W if V<0.25 then return end V=0 if not a0()then return end am[an]=
Q()if os.clock()>=T then aq()end end)local cu=(function()local X={revision=
'ZeroH-resume-55',codePath='ZeroH-Hub-resume.luau',statePath=
'ZeroH-Hub-resume.json'}function X.bootstrap()return string.format(
[[local env=type(getgenv)=="function"and getgenv()or _G
if env.ZeroHResumeBooting then return end
local H=game:GetService("HttpService")
local ok,state=pcall(function()return H:JSONDecode(readfile(%q))end)
if not ok or type(state)~="table"or state.enabled~=true then return end
local read,body=pcall(readfile,%q)
if not read or type(body)~="string"or #body~=state.bytes then return end
local factory=loadstring(body)
if type(factory)~="function"then return end
env.ZeroHResumeBooting=true
if not game:IsLoaded()then game.Loaded:Wait()end
local ran,api=pcall(factory)
if not ran then env.ZeroHResumeBooting=nil;warn("ZeroH could not resume; run your Hub loader again.");return end
if type(api)=="table"then
    if api.EnableTeleportResume then api.EnableTeleportResume(body)end
    if state.soccer and game.GameId==10770730129 and api.OpenSoccer then api.OpenSoccer()end
end
]]
,X.statePath,X.codePath)end function X.new(Y)local Z={ready=false,queued=false,
status='Resume cache not prepared'}local _=false local function cu(cv)local cw={
revision=X.revision,enabled=cv,soccer=Y.soccer(),bytes=Z.bytes}Y.write(X.
statePath,Y.encode(cw))end function Z.prepare(cv)if _ or type(cv)~='string'or#cv
<1000 or type(Y.queue)~='function'or type(Y.compile(cv))~='function'then Z.
status=type(Y.queue)=='function'and'Resume cache unavailable'or
'Executor cannot queue teleports'return false end local cw=pcall(function()Y.
write(X.codePath,cv)assert(Y.read(X.codePath)==cv,'cache readback failed')Z.
bytes=#cv cu(Y.enabled())end)Z.ready=cw Z.status=cw and
'Ready for lobby / server teleports'or'Resume storage unavailable'return cw end
function Z.sync()if _ or not Z.ready then return false end local cv=pcall(cu,Y.
enabled())if not cv then Z.status='Resume storage unavailable'end return cv end
function Z.teleport(cv)if _ then return false end if cv=='Failed'then Z.queued=
false Z.status='Teleport failed; resume stays ready'return false end if cv~=
'Started'and cv~='RequestedFromServer'and cv~='InProgress'then return false end
if Z.queued or not Y.enabled()or not Z.ready then return false end if not Z.
sync()then return false end local cw=pcall(Y.queue,X.bootstrap())Z.queued=cw Z.
status=cw and'Queued for the next server'or'Executor could not queue the Hub'
return cw end function Z.cleanup()if _ then return end if Z.ready and not Z.
queued then pcall(cu,false)end _=true end local cv,cw,cx=pcall(function()return
Y.read(X.codePath),Y.decode(Y.read(X.statePath))end)if cv and type(cw)=='string'
and#cw>1000 and type(cx)=='table'and cx.revision==X.revision and cx.bytes==#cw
and type(Y.compile(cw))=='function'then Z.bytes=#cw Z.ready=true Z.sync()end
return Z end return X end)()local cv=type(queue_on_teleport)=='function'and
queue_on_teleport or type(queueonteleport)=='function'and queueonteleport or
type(syn)=='table'and syn.queue_on_teleport A=cu.new({compile=loadstring,decode=
function(cw)return ak:JSONDecode(cw)end,read=function(cw)return readfile(cw)end,
write=function(cw,cx)return writefile(cw,cx)end,encode=function(cw)return ak:
JSONEncode(cw)end,queue=cv,enabled=function()return aA.resumeOnTeleport end,
soccer=function()return z~=nil and z.active end})aY:SetAttribute(
'TeleportResumeStatus',A.status)local cw=i.OnTeleport:Connect(function(cw)aq()A.
teleport(cw.Name)aY:SetAttribute('TeleportResumeStatus',A.status)end)aY:
SetAttribute('SettingsSaveStatus',ao)aY.Destroying:Connect(function()A.cleanup()
ah.cleanup()aq()if y then y.cleanup()y=nil end W:Disconnect()cw:Disconnect()b9:
Disconnect()for cx,X in ipairs(x)do X:Disconnect()end if z then z.cleanup()z=nil
end if v then v.cleanup()end P:Disconnect()M:Disconnect()N:Disconnect()O:
Disconnect()ct()if K.Parent then K:Destroy()end end)a1:GetPropertyChangedSignal(
'AbsoluteSize'):Connect(function()if not a0()then return end if cr then cs()end
if a1.AbsoluteSize.X~=D or a1.AbsoluteSize.Y~=E then a5=nil bp()bH(false)end end
)task.defer(cs)a:Attach(aY,a2)task.defer(bH,true)if ac then task.defer(function(
)local cx,X=pcall(function()return game:GetService('MarketplaceService'):
GetProductInfoAsync(ab.placeId,Enum.InfoType.Asset)end)if not cx or not a0()or
type(X.Name)~='string'or X.Name==''then return end ab.name=X.Name if(aj.page==
'Game library'or aj.page=='Favorites')and not c:GetFocusedTextBox()then bH(false
)end end)end return{EnableTeleportResume=function(cx)if not a0()then return
false end local X=A.prepare(cx)aY:SetAttribute('TeleportResumeStatus',A.status)
return X end,SetAntiIdle=function(cx)if a0()then ah.antiIdle(cx)aq()end end,
OpenAnimals=function()task.spawn(function()while a0()and aY:GetAttribute(
'LoadingState')~='Ready'do task.wait()end if a0()then bt(true)end end)end,
OpenSoccer=function()task.spawn(function()while a0()and aY:GetAttribute(
'LoadingState')~='Ready'do task.wait()end if a0()then bu(true)end end)end,
OpenBasketball=function()task.spawn(function()while a0()and aY:GetAttribute(
'LoadingState')~='Ready'do task.wait()end if a0()then local cx,X=pcall(bv,false)
if not cx then bq('Basketball Duels','Could not load controls.',tostring(X))end
end end)end}
]==========]
local api=assert(loadstring(body))()
if type(api)=="table"and type(api.EnableTeleportResume)=="function"then api.EnableTeleportResume(body)end
return api

