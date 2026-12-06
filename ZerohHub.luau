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
'TweenService')local j={'#251A35','#2C223C','#514160','#FFF2F6','#C4B4D0',
'#FFB0C8'}local k={Aurora={'#24233D','#242A40','#434C69','#F3F4FF','#B1BCD8',
'#C4B9FF'},Green={'#1A271E','#1D2B22','#3C5142','#EEF6ED','#B0C2B2','#BCEB94'},
Black={'#101010','#161616','#333333','#F3F3F3','#B0B0B0','#E6E6E6'}}pcall(
function()local l=b:JSONDecode(readfile('ZeroH-settings-'..tostring(c.
LocalPlayer.UserId)..'.json'))local m=l.hub and l.hub.themeName j=k[m]or j end)
local l={}for m,n in ipairs(j)do l[m]=Color3.fromHex(n)end local function m(n,o,
p)local q=Instance.new(n)for r,s in pairs(p)do q[r]=s end q.Parent=o return q
end local function n(o,p)m('UICorner',o,{CornerRadius=UDim.new(0,p)})end local o
=m('Frame',h,{Name='ZeroH Key Screen',Size=UDim2.fromOffset(520,500),AnchorPoint
=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),BackgroundColor3=l[1],
BorderSizePixel=0,Active=true,ZIndex=50})n(o,22)o.ClipsDescendants=true m(
'UIStroke',o,{Color=l[3],Transparency=0.15})m('UIGradient',o,{Color=
ColorSequence.new(l[1]:Lerp(l[2],0.55),l[1]),Rotation=105})local p=m('UIScale',o
,{Scale=1})local function q()local r=o.Parent.AbsoluteSize p.Scale=math.min(1,
math.max(0.4,(r.X-28)/520),math.max(0.4,(r.Y-28)/500))end h:
GetPropertyChangedSignal('AbsoluteSize'):Connect(q)task.defer(q)local function r
(s,t,u,v,w,x)return m('TextLabel',o,{Name=s,Text=t,Position=UDim2.fromOffset(30,
u),Size=UDim2.new(1,-60,0,v),BackgroundTransparency=1,TextColor3=x or l[4],
TextSize=w,FontFace=Font.fromEnum(Enum.Font.GothamMedium),TextWrapped=true,
TextXAlignment=Enum.TextXAlignment.Center})end local s=m('Frame',o,{Name=
'Sunset atmosphere',Position=UDim2.fromOffset(0,0),Size=UDim2.new(1,0,0,205),
BackgroundColor3=l[6],BackgroundTransparency=0.88,BorderSizePixel=0})m(
'UIGradient',s,{Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,
0.1),NumberSequenceKeypoint.new(1,1)}),Rotation=90})for t=1,3 do local u=m(
'Frame',s,{Name='Halo '..t,Size=UDim2.fromOffset(190+t*80,190+t*80),AnchorPoint=
Vector2.new(0.5,0.5),Position=UDim2.new(0.5,0,0,106),BackgroundTransparency=1})
n(u,250)m('UIStroke',u,{Color=l[6],Thickness=1,Transparency=0.86+t*0.03})end for
t=1,5 do m('Frame',s,{Name='Horizon line '..t,Position=UDim2.new(0,0,0,150+t*9),
Size=UDim2.new(1,0,0,1),BackgroundColor3=l[6],BackgroundTransparency=0.92,
BorderSizePixel=0})end r('Brand','ZEROH  /  ACCESS',22,20,11,l[5])local t=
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
m('UIGradient',I,{Color=ColorSequence.new(l[6]:Lerp(Color3.new(1,1,1),0.2),l[6])
,Rotation=25})m('UIStroke',I,{Color=l[6],Thickness=1,Transparency=0.2})end if
not G then m('UIStroke',I,{Color=l[3],Transparency=0.25})end I.MouseEnter:
Connect(function()A(I,{BackgroundTransparency=0.15})end)I.MouseLeave:Connect(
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
return u or''end function f:SetTheme(L)local M={L.panel,L.surface,L.border,L.ink
,L.muted,L.accent}local N=o:GetDescendants()table.insert(N,o)if self.shield then
table.insert(N,self.shield)end for O,P in ipairs(N)do for Q,R in ipairs(l)do if
P:IsA('GuiObject')and P.BackgroundColor3==R then P.BackgroundColor3=M[Q]end if(P
:IsA('TextLabel')or P:IsA('TextButton')or P:IsA('TextBox'))and P.TextColor3==R
then P.TextColor3=M[Q]end if P:IsA('UIStroke')and P.Color==R then P.Color=M[Q]
end end end for O,P in ipairs(M)do l[O]=P end end function f:Attach(L,M)self.hub
=L local N=Instance.new('Frame')N.Name='Key access shield'N.Size=UDim2.
fromScale(1,1)N.BackgroundColor3=o.BackgroundColor3 N.BackgroundTransparency=
0.04 N.Active=true N.ZIndex=50 N.Parent=M self.shield=N o.Parent=N o.Position=
UDim2.new(0.5,0,0.5,0)M:GetPropertyChangedSignal('AbsoluteSize'):Connect(q)task.
defer(q)local O=Instance.new('TextButton')O.Name='Access remaining'O.Size=UDim2.
fromOffset(155,22)O.Position=UDim2.new(0.5,-77,0,38)O.BackgroundTransparency=1 O
.TextColor3=Color3.fromRGB(240,196,222)O.Font=Enum.Font.GothamMedium O.TextSize=
11 O.Parent=M O.Activated:Connect(function()F(a.myKeys)O.Text=
'Renewal link copied'end)self.badge=O L.Destroying:Connect(function()self:
Destroy()end)end function f:Destroy()if self.closed then return end self.closed=
true G:close()if self.hub and self.hub.Parent then local L=self.hub:
FindFirstChild('Cleanup connected tools')if L then pcall(function()L:Invoke()end
)end self.hub:Destroy()end h:Destroy()if self.shield and self.shield.Parent then
self.shield:Destroy()end if o.Parent then o:Destroy()end if d.ZeroHAccessSession
==self then d.ZeroHAccessSession=nil end end d.ZeroHAccessSession=f G:restore()
if G:view().hasRememberedKey then task.spawn(function()G:validate(nil,true)end)
end task.spawn(function()while not f.closed do G:tick()local L=G:view()I(L)if f.
shield then f.shield.Visible=o.Visible end if f.badge then f.badge.Text=L.
allowed and(L.kind=='lifetime'and'Lifetime access'or string.format(
'%s \u{b7} %dh %02dm',L.kind,math.floor((L.remainingMs or 0)/3600000),math.
floor((L.remainingMs or 0)/60000)%60))or'Renew access'end task.wait(1)end end)
while not f.closed and not G:view().allowed do task.wait(0.1)end return f end)()
if a.closed then return end local b=game:GetService('Players')local c=game:
GetService('UserInputService')local d=game:GetService('GuiService')local e=game:
GetService('TweenService')local f=game:GetService('RunService')local g=game:
GetService('TeleportService')local h=getfenv().STATE local i=b.LocalPlayer if
not i then warn('Zeroh Script Hub needs a Roblox client with a local player.')
return end local j=i:WaitForChild('PlayerGui')local k='ZerohScriptHub'local l=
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
z local A={}A[10776692342]=function(B)assert(game.GameId==10776692342,
'Join Snipe For Animals to use these controls.')local C=game:GetService(
'ReplicatedStorage')local D=game:GetService('CollectionService')local E=C:
WaitForChild('Shared',10)local F=C:WaitForChild('Remotes',10)local G=i.
PlayerScripts:WaitForChild('Client',10)assert(E and F and G,
'Waiting for Snipe For Animals modules')local function H(I,J)local K=I:
WaitForChild(J,10)assert(K and K:IsA('ModuleScript'),J..' module unavailable')
return require(K::any)end local I=H(E,'Eggs')local J=H(E,'Herd')local K=H(E,
'ScopeReach')local L=H(E,'GunShop')local M=H(E,'AfkStation')local N=H(E,'Farm')
local O=H(G,'Inventory')local P=H(G,'Scope')local Q=H(G,'Travel')local R=H(G,
'ShotCutscene')local S=H(G,'ScreenFade')local T=H(G,'Takeover')local U:any={
active=true,status='Ready',shots=0,catches=0,boosts=0,purchases=0,sold=0}local V
=H(E,'Quests')local W,X=os.clock(),i:GetAttribute('ScopePoints')or 0 local Y,Z,_
=nil,nil,0 local aa={}local ab,ac,ad={},{},{}local ae,af local ag,ah='Train',os.
clock()local ai=false local aj,ak,al,am,an,ao=0,0,0,0,0,0 local ap,aq,ar local
as,at,au=0,0,0 local av,aw=0,false local ax,ay=nil,0 local az,aA=nil,nil local
aB,aC,aD=nil,nil,0 local aE,aF=false,false local aG=Instance.new('ScreenGui')aG.
Name='ZeroHAnimalSniperOverlay'aG:SetAttribute('UiRole','Always')aG.ResetOnSpawn
=false aG.DisplayOrder=60 aG.Parent=j local aH=Instance.new('TextLabel')aH.Name=
'Automation status'aH.Position=UDim2.new(0.5,-260,0,8)aH.Size=UDim2.fromOffset(
520,44)aH.BackgroundColor3=Color3.fromRGB(21,23,39)aH.BackgroundTransparency=
0.15 aH.TextColor3=Color3.fromRGB(241,243,255)aH.Font=Enum.Font.GothamMedium aH.
TextSize=14 aH.TextWrapped=true aH.Parent=aG local function aI(aJ,aK)local aL=aJ
:Connect(aK)table.insert(ab,aL)end local function aJ()local aK=i:GetAttribute(V.
Attribute)local aL,aM=pcall(function()return game:GetService('HttpService'):
JSONDecode(aK or'')end)Y=aL and type(aM)=='table'and aM or nil if Z and Y and Y.
Day==Z.day and(Y.Claimed or 0)>=Z.index then U.rewards=(U.rewards or 0)+1 Z=nil
end end local function aK()table.clear(aa)for aL in string.gmatch(i:
GetAttribute('UnlockedAnimals')or'','[^,]+')do aa[aL]=true end end aJ()aK()aI(i:
GetAttributeChangedSignal(V.Attribute),aJ)aI(i:GetAttributeChangedSignal(
'UnlockedAnimals'),aK)function U.resetStats()W,X=os.clock(),i:GetAttribute(
'ScopePoints')or 0 U.shots,U.catches,U.boosts,U.purchases,U.sold,U.rewards=0,0,0
,0,0,0 end local function aL()if not B.autoRewards or os.clock()<_ then return
end _=os.clock()+2 if Z then if os.clock()-Z.at<8 then return end Z=nil _=os.
clock()+15 return end local aM=F:FindFirstChild('Bounty')if not aM or not aM:
IsA('RemoteEvent')or not Y or type(Y.Slots)~='table'then return end if(i:
GetAttribute('ReachStage')or 0)<V.UnlockStage then return end local aN=0 for aO,
aP in ipairs(Y.Slots)do if type(aP.Got)=='number'and type(aP.Goal)=='number'and
aP.Got>=aP.Goal then aN+=1 end end local aO=(Y.Claimed or 0)+1 if aO>aN or not V
.Rewards[aO]then return end Z={day=Y.Day,index=aO,at=os.clock()}aM:FireServer(
'Reward',aO)end aI(c.InputBegan,function(aM)if aM.UserInputType==Enum.
UserInputType.MouseButton1 or aM.KeyCode==Enum.KeyCode.ButtonR2 then au=os.
clock()+1.25 end end)local function aM()if aB and aC then return true end if os.
clock()<aD then return false end aD=os.clock()+5 if type(filtergc)~='function'
then return false end local aN=G:FindFirstChild('Hunt')for aO,aP in ipairs({
'fire','aim'})do for aQ,aR in ipairs(filtergc('function',{Name=aP},false))do
local aS,aT=pcall(getfenv,aR)if aS and aT.script==aN then if aP=='fire'then aB=
aR else aC=aR end break end end end return aB~=nil and aC~=nil end local 
function aN(aO)local aP={tostring(aO.MaxEquipped or 0)}local aQ={}for aR,aS in
ipairs(aO.Pets or{})do table.insert(aQ,table.concat({tostring(aS.Id),tostring(aS
.Cash),tostring(aS.Boost),tostring(aS.NoSell),tostring(aS.Equipped)},':'))end
table.sort(aQ)table.insert(aP,table.concat(aQ,','))local aR={}for aS,aT in
ipairs(aO.Equipped or{})do table.insert(aR,tostring(aT))end table.sort(aR)table.
insert(aP,table.concat(aR,','))return table.concat(aP,'|')end aI(F.EggState.
OnClientEvent,function(aO)if type(aO)~='table'then return end local aP=aN(aO)if
az then aA=aP az=nil elseif aA~=aP then aA=nil end end)aI(F.HerdSpawn.
OnClientEvent,function(aO)if type(aO)=='table'and aO.Id then ac[aO.Id]=aO end
end)aI(F.HerdKill.OnClientEvent,function(aO,aP)ac[aO]=nil ad[aO]=nil local aQ=aO
==aq if aQ then aq=nil end if aP==i.UserId then if aQ then U.catches+=1 end at=
os.clock()+0.5 an=0 end end)local function aO()local aP=workspace:
FindFirstChild('AfkStations')return aP and aP:FindFirstChild(tostring(i.UserId))
end local function aP()local aQ=i.Character local aR=aQ and aQ:
FindFirstChildOfClass('Humanoid')if not aR or aR.Health<=0 then return nil end
return aQ:FindFirstChild('HumanoidRootPart')end local function aQ(aR)if os.
clock()-aj<2 then return false end aj=os.clock()Q.free()if not U.active then
return false end return Q.stand(aR)end local function aR()local aS=aO()local aT=
aS and aS:GetAttribute('Origin')return typeof(aT)=='CFrame'and aT or nil end
local function aS()local aT=workspace:FindFirstChild('Stages')local aU=nil if
not aT then return nil end for aV,aW in ipairs(aT:GetChildren())do local aX=
tonumber(aW.Name:match('^Stage(%d+)$'))local aY=aW:GetAttribute('LaneZ')local aZ
=B.zone=='Best reachable'or B.zone==aW:GetAttribute('StageName')if aX and aZ and
K.isOpen(aW)and type(aY)=='number'and K.canShoot(i,aY)then if not aU or aX>aU
then aU=aX end end end return aU end local function aT(aU)if af or os.clock()<am
then return end am=os.clock()+3 af=task.spawn(function()local aV,aW=pcall(
function()return F.HerdList:InvokeServer(aU)end)if U.active and aV and type(aW)
=='table'then for aX,aY in ipairs(aW)do if aY.Id then ac[aY.Id]=aY end end end
af=nil end)end local function aU(aV)local aW,aX,aY local aZ=workspace:
GetServerTimeNow()for a_,a0 in pairs(ac)do local a1=J.pose(a0,aZ)if not a1 then
ac[a_]=nil ad[a_]=nil elseif a0.Stage==aV and(ad[a_]or 0)<=os.clock()and K.
canShoot(i,a1.Position.Z)then local a2=I.petCash(a0.Name)local a3=J.catchOdds(a0
.Name)local a4=not aW if aW then if B.priority=='Uncaught species'and aa[a0.Name
]~=aa[aW.Name]then a4=not aa[a0.Name]elseif B.priority=='Rarest'then a4=a3>aY or
(a3==aY and a2>aX)else a4=a2>aX or(a2==aX and a3>aY)end end if a2>=B.
minimumIncome and a4 then aW,aX,aY=a0,a2,a3 end end end return aW,aX,aY end U.
bestTarget=aU local function aV()local aW=L.owned(i)local aX for aY in pairs(aW)
do local aZ=L.ById[aY]if aZ and(not aX or aZ.Price>aX.Price)then aX=aZ end end
return aX end local function aW()local aX=O.state local aY for aZ,a_ in ipairs(
aX.Pets or{})do if a_.Animal and not a_.NoSell and not a_.Boost and not a_.
Equipped and not table.find(aX.Equipped or{},a_.Id)then local a0=a_.Cash or I.
petCash(a_.Animal)if not aY or a0<(aY.Cash or I.petCash(aY.Animal))then aY=a_
end end end local aZ=#(aX.Pets or{})==0 or aA==aN(aX)return aZ,aY end local 
function aX()if os.clock()<an then return end an=os.clock()+(B.autoSell and 1 or
4)if az and os.clock()-az>3 then az=nil end if B.autoEquip or B.autoSell then if
not aW()and not az then az=os.clock()O.send('EquipBest')end end if B.
autoEquipGun then local aY=aV()if aY and i:GetAttribute('GunId')~=aY.Id then F.
GunShopEquip:FireServer(aY.Id)end end end local function aY()if ax then local aZ
=false for a_,a0 in ipairs(O.state.Pets or{})do if a0.Id==ax.id then aZ=true
break end end if not aZ then U.sold+=1 ax=nil ay=os.clock()+0.8 elseif os.clock(
)<ax.deadline then U.status='Waiting for sale confirmation'return true else ax=
nil ay=os.clock()+10 U.status='Sale was not confirmed'return true end end if not
B.autoSell or os.clock()<ay then return false end local aZ,a_=aW()if not aZ then
return false end if not a_ then return false end if a_.NoSell or a_.Boost or a_.
Equipped or table.find(O.state.Equipped or{},a_.Id)then return false end ax={id=
a_.Id,deadline=os.clock()+3}aG:SetAttribute('LastSaleId',a_.Id)O.send('Sell',a_.
Id)U.status='Selling unequipped '..tostring(a_.Animal)return true end local 
function aZ(a_)local a0=math.max((i:GetAttribute('Money')or 0)-B.reserve,0)if a_
=='Dummy'and B.autoBuyDummy then local a1=i:GetAttribute('AfkTargetLevel')or 0
local a2=M.Levels[a1+1]if a2 and a2.Price<=a0 then return{kind=a_,price=a2.Price
,before=a1,cf=aR(),remote=F.AfkUpgrade}end elseif a_=='Slots'and B.autoBuySlots
then local a1=i:GetAttribute('FarmLevel')or 1 local a2=N.Prices[a1+1]local a3=N.
plotOf(i.UserId)local a4=a3 and a3:GetAttribute('Area')if a2 and a2<=a0 and
typeof(a4)=='CFrame'then return{kind=a_,price=a2,before=a1,cf=a4,remote=F.
FarmUpgrade}end elseif a_=='Gun'and B.autoBuyGun then local a1=L.owned(i)local
a2=aV()local a3 for a4,a5 in pairs(L.ById)do if not a1[a5.Id]and a5.Price<=a0
and(not a2 or a5.Price>a2.Price)and(not a3 or a5.Price>a3.Price)then a3=a5 end
end local a4=D:GetTagged('GunShopPad')local a5=a4[1]if a3 and a5 and a5:IsA(
'BasePart')then return{kind=a_,price=a3.Price,id=a3.Id,cf=a5.CFrame,remote=F.
GunShopBuy}end end return nil end local function a_()local a0=os.clock()if ap
then local a1=ap.kind=='Gun'and L.owned(i)[ap.id]or ap.kind=='Dummy'and(i:
GetAttribute('AfkTargetLevel')or 0)>ap.before or ap.kind=='Slots'and(i:
GetAttribute('FarmLevel')or 1)>ap.before if a1 then U.purchases+=1 ap=nil an=0
elseif a0<ap.untilTime then U.status='Waiting for purchase confirmation'return
true else U.status='Purchase was not confirmed'ap=nil ao=a0+10 end end if a0<ao
or R.isPlaying()or S.isBlack()or(T.active()and not i:GetAttribute('AfkTraining')
and not P.isActive())or a0<at or aq then return false end ao=a0+3 local a1=B.
upgradeOrder=='Gun first'and{'Gun','Dummy','Slots'}or B.upgradeOrder==
'Slots first'and{'Slots','Dummy','Gun'}or{'Dummy','Gun','Slots'}for a2,a3 in
ipairs(a1)do local a4=aZ(a3)if a4 and a4.cf then if not aQ(a4.cf)then return
false end task.wait(0.25)if not U.active then return true end a4.untilTime=os.
clock()+3 ap=a4 if a4.id then a4.remote:FireServer(a4.id)else a4.remote:
FireServer()end U.status='Buying '..a3..' with cash'return true end end return
false end local function a0()if P.isActive()then P.exit()end if not i:
GetAttribute('AfkTraining')then local a1=aR()if not a1 then U.status=
'Waiting for your training station'return end if aQ(a1)then aF=true end U.status
='Entering training'return end U.status='Training on '..tostring((M.Levels[i:
GetAttribute('AfkTargetLevel')or 1]or{}).Name or'dummy')end local function a1()
if i:GetAttribute('AfkTraining')then F.AfkLeave:FireServer()U.status=
'Leaving training'task.wait(0.5)return end if not P.isActive()then if os.clock()
<as then U.status='Waiting for normal scope entry'return end local a2=D:
GetTagged('ScopeZone')[1]if not a2 or not a2:IsA('BasePart')then U.status=
'Waiting for shooting line'return end local a3=a2:GetAttribute('ScopeFacing')if
typeof(a3)~='Vector3'then a3=a2.CFrame.LookVector end a3=Vector3.new(a3.X,0,a3.Z
)if a3.Magnitude<0.001 then U.status='Waiting for shooting direction'return end
a3=a3.Unit local a4=a2.Position+Vector3.new(0,a2.Size.Y/2,0)if i:GetAttribute(
'OnScopeLine')then if not aQ(CFrame.lookAt(a4-a3*(a2.Size.Z/2+5),a4+a3))then
return end task.wait(0.4)if not U.active then return end Q.stand(CFrame.lookAt(
a4,a4+a3))aE=true as=os.clock()+5 elseif aQ(CFrame.lookAt(a4,a4+a3))then aE=true
as=os.clock()+5 end U.status='Entering shooting line'return end local a2=aS()
local a3=I.MaxPets or I.BagHolds if type(a3)=='number'and#O.state.Pets>=a3 then
U.status='Animal inventory is full'return end if not a2 then U.status=
'Selected zone is out of range'return end U.zone=a2 aT(a2)if R.isPlaying()then U
.status='Catch animation'return end if os.clock()<au then U.status=
'Manual shooting'return end if aq and os.clock()<ar then U.status=
'Waiting for catch result'return end aq=nil local a4,a5=aU(a2)if not a4 then U.
status='Waiting for a suitable animal'return end U.target,U.targetIncome=a4.Name
,a5 U.status='Target '..a4.Name..' / base $'..tostring(a5)..'/s'if os.clock()<al
then return end local a6=J.pose(a4,workspace:GetServerTimeNow())if not a6 then
return end if not aM()then U.status='Auto snipe needs native callback access'
return end local a7=workspace:FindFirstChild('HerdView')local a8 for a9,ba in
ipairs(a7 and a7:GetChildren()or{})do if ba:IsA('Model')and ba:GetAttribute(
'HerdId')==a4.Id then a8=ba break end end if not a8 then U.status=
'Waiting for target model'return end local a9=a8:FindFirstChild('Hitbox')local
ba=a9 and a9:IsA('BasePart')and a9.Position or a8:GetPivot().Position local bb=
workspace.CurrentCamera if not bb or(ba-bb.CFrame.Position).Magnitude<0.01 then
return end local bc=bb.CFrame local bd=CFrame.lookAt(bc.Position,ba)bb.CFrame=bd
local be,bf=pcall(function()local be=aC(bb)if be and be:GetAttribute('HerdId')==
a4.Id then aB()return true end return false end)if bb.CFrame==bd then bb.CFrame=
bc end if not be then error(bf)end if not bf then ad[a4.Id]=os.clock()+1 U.
status='Waiting for a clear shot'return end at=os.clock()+1 U.shots+=1 al=os.
clock()+math.max(B.shotInterval,J.ShotCooldown+0.05)ad[a4.Id]=os.clock()+8 aq,ar
=a4.Id,os.clock()+5 end local function a2()local a3=j:FindFirstChild(
'AfkStation')local a4=a3 and a3:FindFirstChild('Tap')local a5=a4 and a4:
FindFirstChild('Button')if not a3 or not a3.Enabled or not a5 or not a5:IsA(
'GuiButton')or not a5.Visible or not a5.Active then return end ak=os.clock()+0.5
if type(filtergc)=='function'and type(debug.getupvalues)=='function'then for a6,
a7 in ipairs(filtergc('function',{Name='tapped'},false))do if getfenv(a7).script
==G:FindFirstChild('AfkStation')then local a8=false for a9,ba in pairs(debug.
getupvalues(a7))do if type(ba)=='function'and debug.info(ba,'n')=='finish'then
for bb,bc in pairs(debug.getupvalues(ba))do if bc==a5 then a8=true end end end
end if a8 then a7()U.boosts+=1 ak=os.clock()+M.Boost.Cooldown+0.1 return end end
end end if type(getconnections)~='function'then U.status=
'Auto boost requires button callback access'return end for a6,a7 in ipairs(
getconnections(a5.Activated))do local a8=a7.Function if type(a8)=='function'then
local a9,ba=pcall(getfenv,a8)if a9 and ba.script==G:FindFirstChild('AfkStation')
then a8()U.boosts+=1 ak=os.clock()+M.Boost.Cooldown+0.1 return end end end end
local a3,a4=nil,0 local a5,a6=nil,0 local function a7()if not B.fastCatches or(
not B.autoSnipe and not B.autoTrain)or os.clock()<av then return end av=os.
clock()+0.8 if type(filtergc)=='function'and type(debug.getprotos)=='function'
and type(debug.getconstants)=='function'and type(debug.getupvalues)=='function'
then local a8,a9=pcall(function()if os.clock()>=a4 then a4=os.clock()+3 local a8
={}for a9,ba in ipairs({'clickToContinue','offerSkip'})do for bb,bc in ipairs(
filtergc('function',{Name=ba},false))do if getfenv(bc).script==G:FindFirstChild(
'ShotCutscene')then for bd,be in ipairs(debug.getprotos(bc))do local bf=debug.
getconstants(be)if table.find(bf,'KeyCode')and table.find(bf,'MouseButton1')then
table.insert(a8,{line=debug.info(be,'l'),skip=ba=='offerSkip'})end end end end
end a3=#a8>0 and a8 or nil end local a8=false for a9,ba in ipairs(a3 or{})do for
bb,bc in ipairs(filtergc('function',{StartLine=ba.line},false))do if getfenv(bc)
.script==G:FindFirstChild('ShotCutscene')then local bd=debug.getupvalues(bc)
local be,bf,bg=false,nil,nil for bh,bi in pairs(bd)do if ba.skip then if type(bi
)=='table'and typeof(bi.prompt)=='Instance'and bi.prompt.Parent and not bi.cover
then be,bf=true,bi end elseif bi==false then be,bg=true,bh end end if be then
local bh=pcall(bc,{KeyCode=Enum.KeyCode.Space,UserInputType=Enum.UserInputType.
Keyboard},false)local bi=bh and(ba.skip and bf and bf.cover~=nil or not ba.skip
and bg~=nil and debug.getupvalues(bc)[bg]==true)if bi then U.skipState=ba.skip
and'Skip requested'or'Continue requested'end a8=bi or a8 end end end end return
a8 end)if a8 and a9 then U.continues=(U.continues or 0)+1 a6=os.clock()if not a5
or os.clock()-a5<6 then return end end end if type(keypress)~='function'or type(
keyrelease)~='function'then return end if type(isrbxactive)=='function'and not
isrbxactive()then return end if c:GetFocusedTextBox()then return end if not R.
isPlaying()then return end keypress(32)U.skipState=
'Retrying native continue input'U.skipFallbacks=(U.skipFallbacks or 0)+1 aw=true
task.wait(0.04)keyrelease(32)aw=false end local a8=game:GetService('Lighting')
local a9,ba=false,false local bb,bc,bd={},{},1 local function be()for bf,bg in
pairs(bb)do for bh,bi in pairs(bg)do pcall(function()if bf[bh]==bi.applied then
bf[bh]=bi.original end end)end end table.clear(bb)bc,bd={},1 end local function 
bf(bg,bh,bi)local bj,bk=pcall(function()return bg[bh]end)if not bj or bk==bi
then return end if pcall(function()bg[bh]=bi end)then bb[bg]=bb[bg]or{}bb[bg][bh
]={original=bk,applied=bi}end end local function bg(bh)if bh:IsA(
'ParticleEmitter')or bh:IsA('Trail')or bh:IsA('Beam')or bh:IsA('PostEffect')then
bf(bh,'Enabled',false)elseif bh:IsA('BasePart')then bf(bh,'CastShadow',false)end
end local function bh(bi)if a9 then bg(bi)end end aI(workspace.DescendantAdded,
bh)aI(a8.DescendantAdded,bh)aI(workspace.DescendantRemoving,function(bi)bb[bi]=
nil end)aI(a8.DescendantRemoving,function(bi)bb[bi]=nil end)local function bi()
if B.fpsBoost~=a9 then a9=B.fpsBoost if a9 then bf(a8,'GlobalShadows',false)bc=
workspace:GetDescendants()for bj,bk in ipairs(a8:GetDescendants())do table.
insert(bc,bk)end bd=1 else be()end end if a9 then for bj=1,500 do local bk=bc[bd
]if not bk then break end bc[bd]=false bd+=1 if bk.Parent then bg(bk)end end if
bd>#bc then bc,bd={},1 end end if B.disable3D~=ba then local bj=pcall(function()
f:Set3dRenderingEnabled(not B.disable3D)end)if bj then ba=B.disable3D else B.
disable3D=false end end aG:SetAttribute('FPSBoost',a9)aG:SetAttribute(
'RenderingDisabled',ba)end local function bj()bi()if not i:GetAttribute(
'DataLoaded')or not aP()then U.status='Waiting for character and data'return end
if i:GetAttribute('AfkTraining')and B.autoBoost and os.clock()>=ak then a2()end
if R.isPlaying()then if not a5 then a5=os.clock()a6=os.clock()U.skipState=
'Waiting for skip or continue prompt'end a7()else a5=nil end if os.clock()<au
and P.isActive()then U.status='Manual shooting'return end if R.isPlaying()or S.
isBlack()or(T.active()and not i:GetAttribute('AfkTraining')and not P.isActive())
or os.clock()<at then U.status=R.isPlaying()and(U.skipState or'Catch animation')
or'Waiting for the game to return control'return end aX()aL()if aY()then return
end if a_()then return end if B.autoTrain and B.autoSnipe then local bk=ag==
'Train'and B.trainSeconds or B.snipeSeconds local bl=ag=='Train'and i:
GetAttribute('AfkTraining')or ag=='Snipe'and P.isActive()if not ai and bl then
ai=true ah=os.clock()end if ai and os.clock()-ah>=bk then ag=ag=='Train'and
'Snipe'or'Train'ai=false end elseif B.autoSnipe then ag='Snipe'ai=false elseif B
.autoTrain then ag='Train'ai=false else U.status='Ready'aE=false if aF and i:
GetAttribute('AfkTraining')then F.AfkLeave:FireServer()aF=false end return end
if ag=='Train'then a0()else a1()end end function U.cleanup()if not U.active then
return end U.active=false if ba then pcall(function()f:Set3dRenderingEnabled(
true)end)end be()if aw and type(keyrelease)=='function'then pcall(keyrelease,32)
aw=false end for bk,bl in ipairs(ab)do bl:Disconnect()end if ae and coroutine.
status(ae)~='dead'then task.cancel(ae)end if af and coroutine.status(af)~='dead'
then task.cancel(af)end aE=false if aF and i:GetAttribute('AfkTraining')then
pcall(function()F.AfkLeave:FireServer()end)end aG:Destroy()end local bk=Instance
.new('BindableFunction')bk.Name='Cleanup connected tools'bk.OnInvoke=U.cleanup
bk.Parent=aG local bl=h if bl and type(bl.onCleanup)=='function'then bl.
onCleanup(U.cleanup)end ae=task.spawn(function()while U.active do local bm,bn=
pcall(bj)if not bm then U.status='Retrying / '..tostring(bn)warn(
'ZeroH Animal Sniper: '..tostring(bn))task.wait(3)end if U.active then aG:
SetAttribute('AutoTrain',B.autoTrain)aG:SetAttribute('Phase',ag)aG:SetAttribute(
'AutoSnipe',B.autoSnipe)aG:SetAttribute('FastCatches',B.fastCatches)aG:
SetAttribute('Continues',U.continues or 0)aG:SetAttribute('SkipFallbacks',U.
skipFallbacks or 0)aG:SetAttribute('CatchSeconds',a5 and os.clock()-a5 or 0)aG:
SetAttribute('SkipIdleSeconds',a5 and os.clock()-a6 or 0)aG:SetAttribute(
'SkipState',U.skipState or'')aG:SetAttribute('Status',U.status)aG:SetAttribute(
'Shots',U.shots)aG:SetAttribute('Catches',U.catches)aG:SetAttribute('Boosts',U.
boosts)aG:SetAttribute('Purchases',U.purchases)aG:SetAttribute('Sold',U.sold)
local bo=math.max((os.clock()-W)/60,1/60)local bp=math.max((i:GetAttribute(
'ScopePoints')or X)-X,0)aG:SetAttribute('Rewards',U.rewards or 0)aG:
SetAttribute('SessionPoints',bp)aG:SetAttribute('CatchesPerMinute',U.catches/bo)
aG:SetAttribute('Target',U.target or'')aG:SetAttribute('TargetPriority',B.
priority)aH.Text=B.sessionStats and string.format(
[[%s
%d catches / %d sold / +%d points / %.1f catches per minute]],U.status,U.
catches,U.sold,bp,U.catches/bo)or U.status aH.Visible=B.showHUD end task.wait(
0.2)end end)return U end A[10770730129]=function(aa)local ab=(function()return
function(ab)if not ab.playing or not ab.grounded or ab.busy then return nil,
'Waiting for control'end if not ab.opponentHasBall or ab.unsafeOwnGoal then
return nil,'No safe opponent challenge'end if ab.ballHeight>ab.maxHeight then
return nil,'Ball above tackling reach'end if ab.pokeEnabled and ab.pokeReady and
ab.pokeDistance<=ab.pokeRange and ab.facingDot>=0.2 then return'poke',
'Reachable ball; prefer a poke'end if not ab.slideEnabled or not ab.slideReady
then return nil,'Waiting for an opening'end if ab.speed<9 or ab.distance<3 or ab
.distance>12 then return nil,'Slide range or speed unsuitable'end if ab.slideDot
<0.93 or ab.lateralError>2.4 then return nil,'Slide would miss the ball'end if
ab.fromBehind or ab.teammateInLane then return nil,'Unsafe tackle line'end if ab
.interceptDistance>3 then return nil,'Ball is leaving the slide path'end return
'slide','Aligned interception with a clear lane'end end)()local ac=(function()
local ac={}function ac.canRejoin(ad)if not ad.known then return false,
'Team availability is not ready; staying in the match'end if ad.capacity~=nil
and ad.count>=ad.capacity then return false,ad.capacity==0 and
'Teams are locked; staying in the match'or
'Your team is full; staying in the match'end if ad.keeper and(not ad.keeperJoin
or(ad.keeperTaken and not ad.alreadyKeeper))then return false,
"Your team's goalkeeper slot is unavailable"end local ae=ad.count-(ad.inMatch
and 1 or 0)if not ad.keeper and ad.even and ae-ad.otherCount>=ad.gap then return
false,'Team balance would block your return; staying in the match'end return
true end function ac.dribble(ad)if not ad.ownsBall or not ad.ready or ad.busy or
ad.cooling then return nil,'Waiting for control'end if not ad.threat or ad.time>
0.7 or ad.miss>(ad.maxMiss or 3.8)then return nil,'No approaching tackle'end if
ad.left<3 and ad.right<3 then return nil,'No clear escape lane'end local ae=ad.
left>ad.right and'Left'or'Right'return{kind='Flick',dir=ae},ad.sliding and
'Evading an incoming slide'or'Moving away from pressure'end function ac.keeper(
ad)if not ad.ready or ad.manual or ad.busy or ad.ownsBall then return nil,
'Waiting for control'end if not ad.threat or ad.time<=0 or ad.time>1.6 then
return nil,'Covering the shooting angle'end if ad.time>ad.lead then return nil,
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
local ae={}function ae.pop(af,ag,ah)local ai=af>=0.75 and math.min(af,40)or 0
local aj=42 local ak=math.sqrt(ai*ai+aj*aj)local al=math.clamp((ak-ag)/math.max(
ah-ag,0.001),0,1)local am=ag+(ah-ag)*al return{horizontal=ai,vertical=aj,launch=
math.atan2(aj,ai),charge=al,pace=math.min(1,ak/am)}end function ae.allowed(af)if
not af.active or not af.allowed then return false,'Validate your ZeroH key'end
if not af.outfield then return false,'Join as an outfield player'end if af.
typing then return false,'Finish typing first'end if af.busy or af.cooling then
return false,'Let the current setup finish'end if not af.possession and not af.
ownFreeBall then return false,'Get possession first'end if af.rainbow and not af
.possession then return false,'Rainbow needs possession'end if af.rainbow and af
.speed<10 then return false,'Move with the ball before a rainbow'end return true
end function ae.chain(af)if af.interrupted then return'stop','Setup interrupted'
end if af.finish then return'ready','Ready for a finish'end if af.expired or af.
touches>=4 then return'stop','Setup limit reached; take control'end if af.busy
or af.cooling then return'wait'end if af.possession then return af.rainbow and
'rainbow'or'lob'end if af.ownFreeBall and af.near then return'pop'end return
'wait'end return ae end)()local af=(function()return function(af,ag,ah,ai,aj)
local ak=game:GetService('Players').LocalPlayer local al=game:GetService(
'UserInputService')local am=game.ReplicatedStorage.Shared.Game local an=ak.
PlayerScripts.Client.Game local ao=require(am.Kick)local ap=require(an.BallView)
local aq=require(an.DribbleClient)local ar=require(an.SkillMoves.Playback)local
as=require(an.MannequinClient)local at={status='Ready',busy=false,chain=false,
touches=0,lobs=0,rainbows=0,holdUntil=0}local au,av=0,0 local aw=0 local ax,ay,
az,aA,aB local aC local aD,aE,aF,aG local function aH(aI)return Vector3.new(aI.X
,0,aI.Z)end local function aI(aJ)return aJ and(aJ:FindFirstChild('Root')or aJ.
PrimaryPart)end local function aJ()local aK=ak.Character local aL=aI(aK)local aM
=ap.getBall()local aN=aK and aK:GetAttribute('DribbleId')local aO=aM and type(aN
)=='number'and aN~=0 and aM:GetAttribute('Possessor')==aN local aP=aM and aM:
GetAttribute('Possessor')local aQ,aR,aS=ap.freeSim()local aT=aM and aP==0 and aS
and aS.by==aN return aK,aL,aM,aO,aT end local function aK(aL)local aM=type(
getthreadidentity)=='function'and getthreadidentity()or nil if aM and type(
setthreadidentity)=='function'then setthreadidentity(2)end local aN=table.pack(
pcall(aL))if aM and type(setthreadidentity)=='function'then setthreadidentity(aM
)end if not aN[1]then af.lastSetupError=tostring(aN[2])return false,
'Setup unavailable; try again'end return table.unpack(aN,2,aN.n)end local 
function aL(aM)if aG==aM and aD and aE and aF then return end aG=aM aD=ai(
'planKick',aM)aE=ai('planFree',aM)aF=ai('begin',aM)end local function aM(aN)at.
busy=false ay=nil at.status=aN or'Ready'end function at.cancel(aN)aw+=1 at.
checking=false at.chain=false at.holdUntil=os.clock()+2 aM(aN or'Setup stopped')
end function at.blocksFinishes()return at.busy or at.chain or os.clock()<at.
holdUntil end local function aN(aO,aP,aR)local aS=aH(aP.AssemblyLinearVelocity)
local aT=aH(aP.CFrame.LookVector)local aU=aR and aS.Magnitude or 11.6 if aS.
Magnitude>=0.75 then aT=aS.Unit end if aT.Magnitude<0.01 then aT=Vector3.new(0,0
,-1)end aT=aT.Unit local aV=ao.Strike.speedFor(aO.family,0,false)local aW=ao.
Strike.speedFor(aO.family,1,false)local aX=ae.pop(aU,aV,aW)local aY=table.clone(
aO)aY.aim={kind='Loft',dir=aT,launch=aX.launch,loft=1}aY.charge=aX.charge aY.
pace=aX.pace aY.curve=0 aY.straight=true aY.exact=false aY.errorScale=0 aY.
maxLaunch=nil return aY,aX end function at.solve(aO)if ay~='contact'or not af.
active or not ah:IsAllowed()or not ax or ak.Character~=ax or os.clock()-az>2
then return end local aP=aI(ax)if not aP or type(aO)~='table'or not aO.family or
not aO.aim or aO.family.header or aO.family.bicycle or aO.family.dive or typeof(
aO.from)~='Vector3'or not aC or aH(aO.from-aC).Magnitude>12 then return end
local aR,aS=aN(aO,aP,at.chain)local aT=aj.solve(aR)aT.spin=Vector3.zero at.
lastLaunch={horizontal=aS.horizontal,vertical=aS.vertical,following=at.chain,
direction=aR.aim.dir,family=aO.family.name}return aT end local function aO(aP)
local aR,aS,aT,aU,aV=aJ()if not aS or not aT or(not aU and not(aP and aV))then
return false,'Get possession first'end aL(aS)if not aF or not aD or not aE then
return false,"Waiting for the game's contact controls"end local aW=aR:
FindFirstChild('ControllerManager')local aX=aW and aH(aW.MovingDirection)or
Vector3.zero if aX.Magnitude<0.1 then aX=aH(aS.CFrame.LookVector)end if aX.
Magnitude<0.1 then return false,'Choose a direction first'end aX=aX.Unit local
aY=CFrame.lookAt(aS.Position,aS.Position+aX*0.3+Vector3.yAxis)local aZ=workspace
:GetServerTimeNow()local a_ if aU then local a0=aq.kickState()if a0 then a_=aD({
intent='Lob',charge=0,view=aY},a0,aZ,0.016)end elseif aP then a_=aE({intent=
'Lob',charge=0,view=aY,maxLead=0.7,families={'VolleyPass','VolleyPush','Volley',
'SideVolley'}},aZ,0.016)end if not a_ then return false,
'No reachable lob contact yet'end if a_.family.header or a_.family.bicycle or a_
.family.dive then return false,'Wait for a foot contact'end local a0={family=a_.
family,charge=0,foot=a_.plan.leg,from=a_.plan.ball,groundY=ap.groundBallY(a_.
plan.ball),P=ao.Flight.params(aT),rng=Random.new(42)}a0=aN(a0,aS,at.chain)a_.aim
=a0.aim a_.charge=a0.charge a_.pick.straight=true a_.pick.exact=false a_.pick.
errorScale=0 a_.pick.maxLaunch=nil a_.paceAs=a0.pace<0.999 and a0.pace or false
local a1=aj.solve(a0)a1.spin=Vector3.zero local a2=ao.Flight.simulate(a0.from,a1
.vel,a1.spin,0,a0.P,a0.groundY,3)local a3=0 local a4,a5 for a6=2,a2.n do local
a7=a2.pos[a6].Y-(a0.groundY-0.84)a3=math.max(a3,a7)if not a4 and a2.vel[a6].Y<0
and a7<=9.6 and a7>=8 then a4=(a6-1)*ao.Flight.STEP a5=a2.pos[a6]end end if not
a4 or a3>31 or a3<9 then return false,'No controlled self-lob path'end local a6=
aH(a5-a_.plan.ball).Magnitude local a7=aH(aS.AssemblyLinearVelocity).Magnitude*
a4 if a6>(at.chain and math.max(25,a7+6)or 25)then return false,
'The lob would travel too far'end if not af.active or not ah:IsAllowed()or ak.
Character~=aR then return false,'Setup cancelled'end at.prediction={height=a3,
dropTime=a4,distance=a6,position=a5,flightTime=a2.landT or 2}ax=aR aB=aT:
GetAttribute('KickFlight')aA=a_.plan.t aC=a_.plan.ball az=os.clock()ay='contact'
at.busy=true at.holdUntil=os.clock()+math.max(2.5,(a_.plan.t-aZ)+at.prediction.
flightTime+0.5)at.status='Soft lob: preparing contact'aF(a_)return true end
local function aP(aR)local aS,aT,aU,aV,aW=aJ()local aX=aS and as.getAnimator(aS)
local aY=require(an.KickClient)local aZ=ar.busy()or aY.cancellable()or not aX or
(aX.body and aX.body.active)or(aS and aS:GetAttribute('BodyState')~='Animated')
local a_,a0=ae.allowed({active=af.active,allowed=ah:IsAllowed(),outfield=aS and
aS:GetAttribute('Role')=='Outfield'and aS:GetAttribute('Team')~=nil,typing=al:
GetFocusedTextBox()~=nil,busy=aZ,cooling=os.clock()<au,possession=aV,ownFreeBall
=(aR=='pop'or aR=='lob')and aW,rainbow=aR=='rainbow',speed=aT and aH(aT.
AssemblyLinearVelocity).Magnitude or 0})if not a_ then return false,a0 end if aR
=='rainbow'then local a1=ar.request({kind='Rainbow',dir='Up'},aH(aT.
AssemblyLinearVelocity).Magnitude)if not a1 then return false,
'Rainbow is not ready; move with the ball'end ax=aS ay='rainbow'az=os.clock()at.
busy=true at.holdUntil=os.clock()+3 at.status='Rainbow started'at.rainbows+=1
else local a1,a2=aO(aR=='pop'or aW)if not a1 then return false,a2 end end at.
touches+=1 au=os.clock()+1 return true end function at.run(aR)if aR=='chain'and
at.chain then at.cancel('Chain setup stopped')return true end if at.busy then at
.status='Let the current setup finish'return false end aw+=1 local aS=aw ay=nil
at.busy=true at.checking=true local aT=ah:Guard()if aS~=aw or not af.active then
return false end if not aT then at.checking=false aM('Validate your ZeroH key')
return false end local aU,aV=aK(function()if aR=='chain'then local aU,aV,aW,aX,
aY=aJ()if not aU or aU:GetAttribute('Role')~='Outfield'or(not aX and not aY)then
return false,'Get possession to begin a chain'end at.chain=true at.touches=0 at.
deadline=os.clock()+12 ax=aU at.status='Chain setup ready'at.holdUntil=os.clock(
)+12 return true end at.touches=0 local aU,aV=aP(aR)if not aU and aR=='lob'and(
aV=='No reachable lob contact yet'or aV=='Let the current setup finish')then
local aW,aX,aY,aZ,a_=aJ()if aX and(aZ or a_)and aW:GetAttribute('Role')==
'Outfield'then ax=aW ay='queued'at.requestUntil=os.clock()+1.4 at.status=
'Lob queued; waiting for a foot contact'return true end end return aU,aV end)at.
checking=false if not ay then at.busy=false end if not aU then aM(aV or
'Setup unavailable')end return aU end local function aR(aS,aT)aL(aS)if not aE
then return end local aU=workspace:GetServerTimeNow()local aV=aE({intent='Shoot'
,charge=1,maxLead=0.65,families={'Bicycle','SideVolley','Volley','DivingHeader',
'JumpHeader','Header'}},aU,0.016)if not aV or aV.plan.t-aU>0.8 or aV.plan.t-aU<
0.08 then return end return aj.finishReady(aV)and aV.family.label or nil end
local function aS()if not at.busy and not at.chain then if ay=='airborne'and os.
clock()>=at.holdUntil then aM('Ready')end return end local aT,aU,aV,aW,aX=aJ()if
not af.active or not ah:IsAllowed()or aT~=ax or not aU or not aV or aT:
GetAttribute('Role')~='Outfield'or not aT:GetAttribute('Team')or af.cycling then
at.cancel('Setup interrupted')return end if ay=='queued'then if os.clock()>at.
requestUntil or(not aW and not aX)then aM(
'No reachable lob contact; get close to your ball')else local aY,aZ=aP('lob')if
not aY then at.status='Lob queued: '..(aZ or'waiting for contact')end end elseif
ay=='contact'then local aY=ao.Flight.decode(aV:GetAttribute('KickFlight'))if aV:
GetAttribute('KickFlight')~=aB and aY and aY.by==aT:GetAttribute('DribbleId')and
aY.t>=aA-0.2 then at.lobs+=1 at.status=
'Soft lob up; run underneath and choose your finish'ay='airborne'at.busy=false
at.accepted=aY elseif os.clock()-az>2 then aM(
'The lob did not release; retry with possession')end elseif ay=='rainbow'then if
os.clock()-az>0.3 and not ar.busy()then at.busy=false ay='airborne'at.status=
'Rainbow finished; choose your contact'elseif os.clock()-az>3 then aM(
'Rainbow recovery complete')end end if not at.chain then return end local aY=not
aW and not aX and aV:GetAttribute('Possessor')~=0 local aZ if not at.busy and aX
then aZ=aR(aU,aV)end local a_=ag.chainSetupStyle or'Mixed'local a0=a_=='Rainbow'
or(a_=='Mixed'and aH(aU.AssemblyLinearVelocity).Magnitude>=10)local a1,a2=ae.
chain({interrupted=aY,finish=aZ~=nil,expired=os.clock()>at.deadline,touches=at.
touches,busy=at.busy or ar.busy(),cooling=os.clock()<au,possession=aW,
ownFreeBall=aX,near=aH(aV.Position-aU.Position).Magnitude<22,rainbow=a0})if a1==
'ready'then at.cancel('Ready for '..aZ..' - press Shoot')at.holdUntil=os.clock()
+3 elseif a1=='stop'then at.cancel(a2)elseif a1~='wait'then local a3,a4=aP(a1)if
not a3 then at.status=a4 or'Waiting for a reachable setup'au=os.clock()+0.3 end
end end function at.tick()if at.checking then return end if os.clock()<av then
return end av=os.clock()+0.1 local aT,aU=aK(function()aS()return true end)if not
aT then at.cancel(aU)end end function at.feedback()local aT=at.prediction local
aU=at.status..'\n\nChain  '..(at.chain and'On'or'Off')..' / '..at.touches..
' touches'if aT then aU..=string.format(
[[


Lob height  %.1f studs
Return in  %.1f s
Forward  %.1f studs]],aT.height,aT
.dropTime,aT.distance)end if af.autoplay then aU..='\n\nDribble: '..af.autoplay.
dribbleStatus end if ag.autoTricks then aU..='\nTricks: '..(af.trickStatus or
'Waiting')end return aU end function at.cleanup()aw+=1 at.checking=false at.
chain=false at.busy=false ay=nil at.holdUntil=0 end return at end end)()local ag
=(function()return function(ag,ah,ai)local aj=game:GetService('Players')local ak
=game:GetService('RunService')local al=game:GetService('UserInputService')local
am=game:GetService('CollectionService')local an=aj.LocalPlayer local ao=game.
ReplicatedStorage.Shared.Game local ap=an.PlayerScripts.Client.Game local aq=
require(ap.MannequinClient)local ar=require(ap.BallView)local as=require(ap.
DribbleClient)local at=require(ao.KeeperRules)local au=require(ao.GoalLine)local
av=require(ao.Kick)local aw=require(ao.SkillMoves)local ax=require(ap.SkillMoves
.Playback)local ay=require(ao.MannequinAnimation.PokeLegs)local az=require(ao.
KeeperDives)local aA=require(ap.GameCamera)local aB={keeperStatus='Off',
dribbleStatus='Off',dives=0,moves=0}local aC,aD,aE,aF local aG,aH=0,0 local aI
local aJ=setmetatable({},{__mode='k'})local aK=setmetatable({},{__mode='k'})
local aL,aM=0,0 local aN=0 local aO='ZeroH Soccer keeper movement'local function 
aP(aR)return Vector3.new(aR.X,0,aR.Z)end local function aR(aS)return aS and(aS:
FindFirstChild('Root')or aS.PrimaryPart)end local function aS(aT,aU)local aV=aT
and aT:GetAttribute('DribbleId')return aU and type(aV)=='number'and aV~=0 and aU
:GetAttribute('Possessor')==aV or false end local function aT()local aU=an.
PlayerScripts:FindFirstChild('Mannequin')local aV=aU and aU:FindFirstChild(
'Move')if aV then local aW,aX=pcall(function()return aV:GetState()end)if aW and
typeof(aX)=='Vector2'and aX.Magnitude>0.12 then return true end end return al:
GetFocusedTextBox()~=nil end local function aU(aV,aW)for aX,aY in pairs(debug.
getupvalues(aV))do if type(aY)=='function'and debug.info(aY,'n')==aW then return
aY end end end local function aV(aW,aX,aY)if aW=='Jump'then return aq.
keeperJump()end local aZ=aU(aq.keeperDiveTo,'stickDive')local a_=aZ and aU(aZ,
'keeperKeyDive')if not a_ then return false end for a0,a1 in pairs(debug.
getupvalues(a_))do if type(a1)=='function'then return a1(aW,aX,aY)end end return
false end function aB.canRejoin(aW,aX)local aY=workspace:FindFirstChild('Lobby')
local aZ=an.Character local a_=aY and aY:GetAttribute(aW)local a0=aY and aY:
GetAttribute(aW=='Red'and'Blue'or'Red')local a1=aY and aY:GetAttribute('TeamCap'
)return ac.canRejoin({known=type(a_)=='number'and type(a0)=='number',count=a_,
otherCount=a0,capacity=type(a1)=='number'and a1 or nil,even=aY and aY:
GetAttribute('TeamsEven')==true,gap=math.max(1,tonumber(aY and aY:GetAttribute(
'TeamsEvenGap'))or 1),inMatch=aZ and aZ:GetAttribute('Team')==aW,keeper=aX,
keeperJoin=aY and aY:GetAttribute('TeamsKeeperJoin')==true,keeperTaken=aY and aY
:GetAttribute(aW..'Keeper')==true,alreadyKeeper=aZ and aZ:GetAttribute('Role')==
'Goalkeeper'})end local function aW(aX)local aY=at.ownSide(aX:GetAttribute(
'Team'))if not aY then return end for aZ,a_ in ipairs(au.goals())do if a_.side==
aY then return a_ end end end local function aX(aY,aZ,a_)for a0=2,aY.n do local
a1,a2=aY.pos[a0-1],aY.pos[a0]if(a1.X-aZ)*a_<=0 and(a2.X-aZ)*a_>0 then local a3=(
aZ-a1.X)/(a2.X-a1.X)return a1:Lerp(a2,a3),(a0-2+a3)*av.Flight.STEP end end end
local function aY()aC=nil if not ah.autoKeeper then aL=0 aB.keeperStatus='Off'
return end local aZ=an.Character local a_=aR(aZ)if not a_ or aZ:GetAttribute(
'Role')~='Goalkeeper'then aB.keeperStatus='Join as goalkeeper'return end local
a0=ar.getBall()local a1=aW(aZ)if not a0 or not a1 then aB.keeperStatus=
'Waiting for the pitch'return end if aS(aZ,a0)or aq.keeperBusy()then aB.
keeperStatus='Holding the ball'return end local a2=aT()local a3=aq.getAnimator(
aZ)if aZ:GetAttribute('BodyState')~='Animated'or not a3 or(a3.body and a3.body.
active)then aB.keeperStatus='Recovering'return end local a4,a5=ar.freeState()if
typeof(a4)~='Vector3'then a4=a0.Position end a5=typeof(a5)=='Vector3'and a5 or
Vector3.zero local a6=ar.groundBallY(a4)-0.84 local a7=math.clamp(math.abs(a4.X-
a1.lineX)*0.055,4,9)local a8=a1.lineX-a1.side*a7 local a9=math.max(5,math.abs(a4
.X-a1.lineX))local ba=a1.z+math.clamp((a4.Z-a1.z)*a7/a9,-a1.halfWidth*0.78,a1.
halfWidth*0.78)local bb=aP(a4-a_.Position).Magnitude if bb<=6.5 and a4.Y-a6<3
and os.clock()>=aH and aq.keeperReady()then local bc=a0:GetAttribute('Possessor'
)local bd=false for be,bf in ipairs(am:GetTagged('MannequinCharacter'))do if
type(bc)=='number'and bc~=0 and bf:GetAttribute('DribbleId')==bc and bf:
GetAttribute('Team')~=aZ:GetAttribute('Team')and bf:GetAttribute('Role')~=
'Goalkeeper'then bd=true break end end if ag.active and ah.autoKeeper and ac.
smother({ready=true,opponent=bd,distance=bb,height=a4.Y-a6,cooling=false})and
type(aq.smother)=='function'then local be=aP(a4-a_.Position)if be.Magnitude>0.05
then aq.smother(aZ,be.Unit)aH=os.clock()+0.2 if a3.body and a3.body.active then
aB.dives+=1 aH=os.clock()+0.75 aB.keeperStatus='Close-range smother'return end
end end end local bc,bd,be local bf=ar.freeSim()local bg=a0:GetAttribute(
'Possessor')==0 and bf~=nil if bg and a5.X*a1.side>2 then be=av.Flight.simulate(
bf.pos,bf.vel,bf.spin,0,av.Flight.params(a0),ar.groundBallY(a4),2)local bh=aX(be
,a1.lineX,a1.side)if bh and math.abs(bh.Z-a1.z)<a1.halfWidth+0.84 and bh.Y-a6<a1
.height+0.84 then bc,bd=aX(be,a8,a1.side)if not bc then bc,bd=aX(be,a_.Position.
X,a1.side)end if not bc then bc,bd=aX(be,a1.lineX,a1.side)end end end if bc then
ba=math.clamp(bc.Z,a1.z-a1.halfWidth+1,a1.z+a1.halfWidth-1)end aC=Vector3.new(a8
,a_.Position.Y,ba)aD=os.clock()aB.target=aC aB.predictedPoint=bc aB.flightTime=
bd if a2 then aC=nil end local bh=bc and bc.Y-a6 or 0 local bi=bc and bc.Z-a_.
Position.Z or 0 local bj=bh<2.8 and'Low'or bh>6.5 and'High'or'Mid'local bk=az.
track(bj)local bl=math.clamp(bk and bk.touch or 0.45,0.25,0.8)if math.abs(bi)<3
then bl=math.min(bl,0.28)end local bm=a0:GetAttribute('KickFlight')local bn,bo=
ac.keeper({ready=aq.keeperReady(),manual=false,busy=os.clock()<aH or(bm~=nil and
bm==aI),ownsBall=false,threat=bc~=nil,time=bd or 0,lead=bl,lateral=bi,height=bh}
)aB.keeperStatus=a2 and not bc and'Manual position; automatic saves ready'or bo
if not bn or not ag.active or not ah.autoKeeper or not ai:IsAllowed()then return
end local bp=aP(bc-a_.Position)local B=Vector3.new(-a1.side,0,0)if bp.Magnitude<
0.1 then bp=B end local C=a3.body and a3.body.active local D=aV(bn,bp.Unit,B)
local E=D==true or(not C and a3.body and a3.body.active)if E then aB.dives+=1 aI
=bm aH=os.clock()+0.75 aB.keeperStatus=bn..' save attempt'aC=nil else aH=os.
clock()+0.2 end end local function aZ(a_)local a0={}local a1=a_:GetAttribute(
'Team')for a2,a3 in ipairs(am:GetTagged('MannequinCharacter'))do local a4=aR(a3)
if a3~=a_ and a4 and a3:GetAttribute('Team')and a3:GetAttribute('Team')~=a1 then
local a5=os.clock()local a6=aK[a4]local a7=aP(a4.AssemblyLinearVelocity)if a6
and a5-a6.at>=0.08 then local a8=aP(a4.Position-a6.position)/(a5-a6.at)if a8.
Magnitude>40 then a8=a8.Unit*40 end if a7.Magnitude<1 then a7=a8 end end aK[a4]=
{at=a5,position=a4.Position}table.insert(a0,{model=a3,root=a4,velocity=a7})end
end return a0 end local function a_(a0,a1,a2,a3)local a4,a5=aw.forGesture(a1,a2>
aw.SPRINT_SPEED)a4=a4 and aw.forSpeed(a4,a2)if a4 and aA.isLocked()then a4=aw.
forLock(a4)end local a6=a4 and aw.track(a4)if not a6 then return 0 end local a7=
aw.side(a6,a5)local a8=aw.rootAt(a6,a7,0)local a9=20 local ba=a0.Position local
bb=workspace:FindFirstChild('Field_Roblox')local bc=bb and bb:FindFirstChild(
'FieldLines')local bd=RaycastParams.new()bd.FilterType=Enum.RaycastFilterType.
Exclude local be={an.Character}for bf,bg in ipairs(a3)do table.insert(be,bg.
model)end local bf=ar.getBall()if bf then table.insert(be,bf)end bd.
FilterDescendantsInstances=be for bg,bh in ipairs({0.18,0.3,0.45,0.6})do local
bi=aw.rootAt(a6,a7,math.min(bh,a6.duration))-a8 local bj=a0.CFrame:
VectorToWorldSpace(bi)local bk=ba+bj if bc and bc:IsA('BasePart')then local bl=
bc.CFrame:PointToObjectSpace(bk)if math.abs(bl.X)>bc.Size.X*0.5-2 or math.abs(bl
.Z)>bc.Size.Z*0.5-2 then return 0 end end if bj.Magnitude>0.3 and workspace:
Raycast(ba,bj,bd)then return 0 end for bl,bm in ipairs(a3)do a9=math.min(a9,aP(
bk-(bm.root.Position+bm.velocity*bh)).Magnitude)end end return a9 end local 
function a0()if not ah.autoDribble then aM=0 aB.dribbleStatus='Off'return end if
ag.selfSetup and ag.selfSetup.blocksFinishes()then aB.dribbleStatus=
'Self setup in progress'return end local a1=an.Character local a2=aR(a1)local a3
=ar.getBall()if not a2 or not aS(a1,a3)or a1:GetAttribute('Role')=='Goalkeeper'
then aB.dribbleStatus='Waiting for possession'return end aB.possessionSamples=(
aB.possessionSamples or 0)+1 if ax.busy()or os.clock()<aG or al:
IsMouseButtonPressed(Enum.UserInputType.MouseButton1)then aB.dribbleStatus=
'Letting the current action finish'return end local a4=aq.getAnimator(a1)if not
a4 or a1:GetAttribute('BodyState')~='Animated'or not as.kickState()then return
end local a5=aP(a2.AssemblyLinearVelocity).Magnitude aB.speed=a5 if a5<aw.
MIN_SPEED then aB.dribbleStatus='Move with the ball to evade'return end local a6
=aZ(a1)aB.nearestOpponent=nil local a7,a8 for a9,ba in ipairs(a6)do local bb=aP(
ba.root.Position-a3.Position)local bc=ba.velocity-aP(a2.AssemblyLinearVelocity)
local bd=bb.Magnitude local be=bd>0.01 and-bb.Unit:Dot(bc)or 0 local bf=bc.
Magnitude>0.1 and math.clamp(-bb:Dot(bc)/bc:Dot(bc),0,0.7)or 0.7 local bg=(bb+bc
*bf).Magnitude local bh=aq.getAnimator(ba.model)local bi=ba.model:GetAttribute(
'BodyState')local bj=bi=='Slide'or bi=='Sliding'or(bh and bh.body and bh.body.
active and bh.body.mode=='Slide')local bk=bh and ay.active(bh)if bk then bf=0.14
bg=(bb+bc*bf).Magnitude end local bl=bj or bk or(be>4 and bd<15)if not aB.
nearestOpponent or bd<aB.nearestOpponent.distance then aB.nearestOpponent={
distance=bd,closing=be,time=bf,miss=bg}end local bm=bj and 3.8 or 6.5 if bl and
bd<(bj and 18 or 16)and(be>1 or bk)and bg<bm and(not aJ[ba.model]or os.clock()-
aJ[ba.model]>2)and(not a8 or bf<a8)then a7=ba a8=bf a7.miss=bg a7.sliding=bj a7.
maxMiss=bm end end if not a7 then aB.dribbleStatus='No approaching tackle'return
end aB.threatsSeen=(aB.threatsSeen or 0)+1 local a9={}for ba,bb in ipairs({
'Left','Right'})do local bc for bd,be in ipairs({'Flick','Hold','Elastico'})do
local bf={kind=be,dir=bb}local bg=a_(a2,bf,a5,a6)if not bc or bg>bc.score then
bc={gesture=bf,score=bg}end end a9[bb]=bc end local ba,bb=a9.Left.score,a9.Right
.score aB.lastEscape={left=ba,right=bb,time=a8,sliding=a7.sliding}local bc,bd=ac
.dribble({ownsBall=true,ready=true,busy=false,cooling=false,threat=true,time=a8,
miss=a7.miss,maxMiss=a7.maxMiss,left=ba,right=bb,sliding=a7.sliding})aB.
dribbleStatus=bd if not bc or not ag.active or not ah.autoDribble or not ai:
IsAllowed()then return end bc=a9[bc.dir].gesture local be=ax.request(bc,a5)aG=os
.clock()+0.4 if be then aB.moves+=1 aJ[a7.model]=os.clock()aG=os.clock()+1.1 aB.
dribbleStatus=bd..' / '..be end end function aB.step()if not ag.active or not ai
:IsAllowed()or ag.cycling or al:GetFocusedTextBox()then aC=nil return end local
a1=type(getthreadidentity)=='function'and getthreadidentity()or nil if a1 and
type(setthreadidentity)=='function'then setthreadidentity(2)end if aM<3 or not
ah.autoDribble then local a2,a3=pcall(a0)if not a2 then aM+=1 ag.
lastAutomationError=tostring(a3)aB.dribbleStatus=
'Dribble paused; toggle off and on to retry'end end if a1 and type(
setthreadidentity)=='function'then setthreadidentity(a1)end end function aB.
fastStep(a1)aN+=a1 if aN<0.04 then return end aN=0 if not ag.active or not ai:
IsAllowed()or ag.cycling or al:GetFocusedTextBox()then aC=nil return end if aL>=
3 and ah.autoKeeper then return end local a2=type(getthreadidentity)=='function'
and getthreadidentity()or nil if a2 and type(setthreadidentity)=='function'then
setthreadidentity(2)end local a3,a4=pcall(aY)if a2 and type(setthreadidentity)==
'function'then setthreadidentity(a2)end if not a3 then aL+=1 aC=nil ag.
lastAutomationError=tostring(a4)aB.keeperStatus=
'Keeper paused; toggle off and on to retry'end end local function a1()if aE and
aE.Parent and aE.MovingDirection==aF then aE.MovingDirection=Vector3.zero end aE
,aF=nil,nil end ak:BindToRenderStep(aO,Enum.RenderPriority.Input.Value+7,
function()if not aC or not ah.autoKeeper or not ag.active or os.clock()-(aD or 0
)>0.3 or aT()or not ai:IsAllowed()then a1()return end local a2=an.Character
local a3=aR(a2)local a4=a2 and a2:FindFirstChild('ControllerManager')if not a3
or not a4 or a2:GetAttribute('Role')~='Goalkeeper'or a2:GetAttribute('BodyState'
)~='Animated'then a1()return end local a5=aP(aC-a3.Position)local a6=a5.
Magnitude>0.65 and a5.Unit*math.clamp(a5.Magnitude/3,0.2,1)or Vector3.zero if aq
.limitMove then a6=aq.limitMove(a2,a6)end local a7=at.ownSide(a2:GetAttribute(
'Team'))a4.MovingDirection=a6 a4.FacingDirection=Vector3.new(-a7,0,0)aE,aF=a4,a6
end)function aB.feedback(a2)if a2=='Keeper'then return string.format(
[[%s

Save attempts  %d

Manual movement controls positioning; saves stay automatic.

Recovery stays native.]]
,aB.keeperStatus,aB.dives)end return string.format(
[[%s

Evasive moves  %d

One response per threat; native skill recovery.

Z/C: side chop
X: cutback (sprint: knock-on)
XX: rainbow]]
,aB.dribbleStatus,aB.moves)end function aB.cleanup()aC=nil ak:
UnbindFromRenderStep(aO)a1()end return aB end end)()assert(game.GameId==
10770730129,'Join the real Ragdoll Soccer first.')local ah=game:GetService(
'Players')local ai=game:GetService('UserInputService')local aj=game:GetService(
'RunService')local ak=ah.LocalPlayer local al=game:GetService(
'ReplicatedStorage'):WaitForChild('Shared')local am=al:WaitForChild('Game')local
an=ak.PlayerScripts:WaitForChild('Client'):WaitForChild('Game')local ao=an:
WaitForChild('KickClient')local ap=require(am.Kick)local aq=require(am.Dribble).
Rules.BALL_RADIUS local ar=require(am.Dribble).Rules local as=require(am.
MannequinAnimation.PokeLegs)local at=require(an.MannequinClient)local au=game:
GetService('CollectionService')local av=require(al.Net)local aw=require(am.
MatchLink)local ax=require(an.BallView)local ay=getgenv()if ay.
ZeroHRealSoccerControl then ay.ZeroHRealSoccerControl.cleanup()end local az={
active=true,status='Ready',candidates=0,assisted=0,cycleStatus='Ready'}ay.
ZeroHRealSoccerControl=az local aA={}local aB local aC local aD,aE,aF local aG={
}local aH,aI=nil,0 local aJ,aK=0,nil local aL,aM,aN local aO=false local aP,aR={
},0 local aS=setmetatable({},{__mode='k'})local function aT(aU)local aV=os.
clock()local aW=aS[aU]if not aW then aW={at=aV,position=aU.Position,velocity=aU.
AssemblyLinearVelocity}aS[aU]=aW elseif aV-aW.at>=0.08 then local aX=(aU.
Position-aW.position)/(aV-aW.at)if aX.Magnitude>40 then aX=aX.Unit*40 end aW.
position=aU.Position aW.at=aV aW.velocity=aW.velocity:Lerp(aX,0.65)end local aX=
aU.AssemblyLinearVelocity return aX.Magnitude>1 and aX or aW.velocity end local 
function aU(aV)for aW,aX in ipairs(filtergc('function',{Name=aV},false))do local
aY,aZ=pcall(getfenv,aX)if aY and aZ.script==ao then return aX end end end
assert(type(hookfunction)=='function'and type(filtergc)=='function',
'This executor cannot bind the shot assist.')local aV=ay.ZeroHRealSoccerHooks
local aW=aV and aV.clientScript==ao and aV.target or assert(aU('aimNow'),
"Waiting for the game's aiming controls.")local aX=assert(aU('attackedMouths'),
"Waiting for the game's goal geometry.")if not aV or aV.target~=aW then aV={
target=aW,clientScript=ao}ay.ZeroHRealSoccerHooks=aV aV.aim=hookfunction(aW,
function(...)local aY=aV.aim(...)local aZ=aV.handler if aZ and aZ.active then
local a_,a0=pcall(aZ.aim,aY,...)if a_ and a0 then return a0 end end return aY
end)aV.solve=hookfunction(ap.Strike.solve,function(aY)local aZ=aV.handler if aZ
and aZ.active then local a_,a0=pcall(aZ.solve,aY)if a_ and a0 then return a0 end
end return aV.solve(aY)end)end aV.handler=az if not aV.press then aV.
releaseTarget=assert(aU('release'),"Waiting for the game's charging controls.")
aV.pressTarget=assert(aU('press'),"Waiting for the game's shooting controls.")aV
.press=hookfunction(aV.pressTarget,function(aY,...)local aZ=table.pack(aV.press(
aY,...))local a_=aV.handler if a_ and a_.active then pcall(a_.fullCharge,aY)end
return table.unpack(aZ,1,aZ.n)end)end function az.fullCharge(aY)if aY=='Shoot'
and aC and(aC.chain or aC.busy)then aC.cancel('Manual shot: setup stopped')end
if not aa.silentGoal or aY~='Shoot'or not a:IsAllowed()or not az.inShootingRange
or not az.inShootingRange()then return end for aZ,a_ in pairs(debug.getupvalues(
aV.releaseTarget))do if type(a_)=='table'and a_.intent=='Shoot'and type(a_.since
)=='number'then a_.since=os.clock()-ap.Rules.Charge.FullTime-0.01 az.
fullPowerShots=(az.fullPowerShots or 0)+1 return end end end local function aY()
local aZ=ak.Character local a_=aZ and aZ:GetAttribute('Team')return(a_=='Red'or
a_=='Blue')and a_ or nil end local function aZ(a_)local a0=ak.Character if not
a0 or not aY()then return nil end local a1,a2 for a3,a4 in ipairs(aX(a0))do
local a5=(Vector3.new(a4.x,a_.Y,a4.z)-a_).Magnitude if a5>3 and a5<=aa.shotRange
and(not a2 or a5<a2)then a1,a2=a4,a5 end end return a1 end function az.
inShootingRange()local a_=ak.Character local a0=a_ and(a_:FindFirstChild('Root')
or a_:FindFirstChild('HumanoidRootPart')or a_.PrimaryPart)return a0 and aZ(a0.
Position)~=nil or false end local a_ local function a0()if a_ then a_.folder:
Destroy()a_=nil end end function az.updateRange()local a1=ak.Character local a2=
a1 and(a1:FindFirstChild('Root')or a1:FindFirstChild('HumanoidRootPart')or a1.
PrimaryPart)if not aa.silentGoal or not aa.showRange or not aY()or not a2 then
a0()az.rangeState=nil return end local a3,a4 for a5,a6 in ipairs(aX(a1))do local
a7=(Vector3.new(a6.x,a2.Position.Y,a6.z)-a2.Position).Magnitude if not a4 or a7<
a4 then a3,a4=a6,a7 end end if not a3 then a0()az.rangeState=nil return end
local a5=aa.shotRange local a6=a4>3 and a4<=a5 az.rangeState={distance=a4,radius
=a5,inside=a6}if not a_ then local a7=Instance.new('Folder')a7.Name=
'ZeroH shooting range'a7.Parent=workspace a_={folder=a7,segments={}}for a8=1,72
do local a9=Instance.new('Part')a9.Name='Range boundary'a9.Anchored=true a9.
CanCollide=false a9.CanTouch=false a9.CanQuery=false a9.CastShadow=false a9.
Material=Enum.Material.Neon a9.Transparency=0.32 a9.Parent=a7 table.insert(a_.
segments,a9)end local a8=Instance.new('Part')a8.Name='Range label'a8.Anchored=
true a8.CanCollide=false a8.CanTouch=false a8.CanQuery=false a8.Transparency=1
a8.Size=Vector3.one a8.Parent=a7 local a9=Instance.new('BillboardGui')a9.Size=
UDim2.fromOffset(236,44)a9.StudsOffset=Vector3.new(0,2.2,0)a9.AlwaysOnTop=true
a9.MaxDistance=500 a9.Parent=a8 local ba=Instance.new('TextLabel')ba.Size=UDim2.
fromScale(1,1)ba.BackgroundColor3=Color3.fromRGB(18,19,32)ba.
BackgroundTransparency=0.16 ba.TextSize=12 ba.Font=Enum.Font.GothamMedium ba.
TextWrapped=true ba.Parent=a9 local bb=Instance.new('UICorner')bb.CornerRadius=
UDim.new(0,9)bb.Parent=ba a_.marker=a8 a_.label=ba end local a7=Vector3.new(a3.x
,a3.ground+0.12,a3.z)local a8=a6 and Color3.fromRGB(130,230,185)or Color3.
fromRGB(192,174,255)if a_.center~=a7 or a_.radius~=a5 then for a9,ba in ipairs(
a_.segments)do local bb=(a9-1)/72*math.pi*2 local bc=a9/72*math.pi*2 local bd=a7
+Vector3.new(math.cos(bb)*a5,0,math.sin(bb)*a5)local be=a7+Vector3.new(math.cos(
bc)*a5,0,math.sin(bc)*a5)ba.Size=Vector3.new(0.18,0.08,(be-bd).Magnitude+0.04)ba
.CFrame=CFrame.lookAt((bd+be)*0.5,be)end a_.center=a7 a_.radius=a5 end if a_.
color~=a8 then for a9,ba in ipairs(a_.segments)do ba.Color=a8 end a_.label.
TextColor3=a8 a_.color=a8 end local a9=Vector3.new(a2.Position.X-a7.X,0,a2.
Position.Z-a7.Z)if a9.Magnitude>0.01 then a_.marker.Position=a7+a9.Unit*a5 end
a_.label.Text=string.format('%s  /  %d studs\n%s',a6 and'IN SHOOTING RANGE'or
'SHOOTING RANGE',a5,a6 and'Instant full power ready'or string.format(
'%.0f studs outside',math.max(0,a4-a5)))end local function a1(a2)local a3={}
local a4=aY()for a5,a6 in ipairs(ah:GetPlayers())do local a7=a6.Character local
a8=a7 and(a7:FindFirstChild('Root')or a7:FindFirstChild('HumanoidRootPart')or a7
.PrimaryPart)if a6~=ak and a8 and a7:GetAttribute('Team')and a7:GetAttribute(
'Team')~=a4 then table.insert(a3,a8)end end if os.clock()>=aR then table.clear(
aP)aR=os.clock()+1 for a5,a6 in ipairs(workspace:GetDescendants())do if a6:IsA(
'Model')and(a6.Name:lower():find('goalie')or a6:GetAttribute('Goalkeeper')==true
or a6:GetAttribute('AIKeeperAct')~=nil or a6:GetAttribute('Role')=='Goalkeeper')
then local a7=a6:FindFirstChild('Root')or a6:FindFirstChild('HumanoidRootPart')
or a6.PrimaryPart if a7 then table.insert(aP,a7)end end end end for a5,a6 in
ipairs(aP)do if a6.Parent and math.abs(a6.Position.X-a2.x)<35 then table.insert(
a3,a6)end end return a3 end local function a2(a3,a4,a5)return Vector3.new(a3.x+
a3.out*1.2,a3.ground+a5,a3.z+a4*math.max(1,a3.halfWidth-1.5))end local function 
a3(a4)local a5=aa.automatic and 86 or(aa.targetHeight or 72)return math.clamp((
a4.top-a4.ground)*a5/100,2,a4.top-a4.ground-1.5)end local function a4(a5,a6)
local a7=Vector3.new(a6.X-a5.X,0,a6.Z-a5.Z)if a7.Magnitude<0.01 then return nil
end return{kind='Point',point=a6,dir=a7.Unit,atGoal=true,distance=a7.Magnitude}
end function az.aim(a5,a6,a7)az.aimCalls=(az.aimCalls or 0)+1 az.lastIntent=a6
if not aa.silentGoal or a6~='Shoot'or typeof(a7)~='Vector3'then return nil end
local a8=aZ(a7)if not a8 then return nil end local a9=a7.Z>a8.z and-1 or 1 if aa
.automatic or aa.avoidKeeper then local ba,bb for bc,bd in ipairs(a1(a8))do
local be=math.abs(bd.Position.X-a8.x)if not bb or be<bb then ba,bb=bd,be end end
if ba and bb<35 then a9=ba.Position.Z>a8.z and-1 or 1 end end local ba=a2(a8,a9,
a3(a8))az.aimTarget=ba local bb=aG[#aG]if bb and(bb.point-ba).Magnitude<0.05
then bb.at=os.clock()else table.insert(aG,{point=ba,at=os.clock()})if#aG>8 then
table.remove(aG,1)end end az.status="Aiming at the opponent's goal"return a4(a7,
ba)end local function a5(a6,a7,a8)local a9=table.clone(a6)a9.aim=a4(a6.from,a7)
a9.curve=a8 a9.straight=true if aa.automatic or aa.precision then a9.errorScale=
0 end return a9 end local function a6(a7,a8,a9)local ba=ap.Flight.simulate(a7.
from,a8.vel,a8.spin,0,a7.P,a7.groundY,4)local bb=aq local bc=a9.x+a9.out*bb
local bd,be,bf for bg=2,ba.n do local bh,bi=ba.pos[bg-1],ba.pos[bg]if(bh.X-bc)*
a9.out<=0 and(bi.X-bc)*a9.out>0 then local bj=(bc-bh.X)/(bi.X-bh.X)bd=bh:Lerp(bi
,bj)be=(bg-2+bj)*ap.Flight.STEP bf=bg break end end if not bd or bd.Y<a9.ground+
bb or bd.Y>a9.top-bb or math.abs(bd.Z-a9.z)>a9.halfWidth-bb then return nil end
local bg=math.huge local bh=ad.tight(a9,a7.from)if bh then local bi=bb+(a9.top-
a9.ground)/40.8+0.2 for bj=2,bf do local bk=ba.pos[bj-1]local bl=bj==bf and bd
or ba.pos[bj]if math.min(math.abs(bk.X-a9.x),math.abs(bl.X-a9.x))<bi or(bk.X-a9.
x)*(bl.X-a9.x)<=0 then bg=math.min(bg,ad.frameMargin(bk,bl,a9,bb))end end if bg<
0.12 then return nil end end local bi,bj=20,20 if aa.automatic or aa.avoidKeeper
then for bk,bl in ipairs(a1(a9))do local bm=aT(bl)local bn=bl.Position+bm*math.
min(be,0.45)local bo=bl.Parent local bp=bo and(bo:GetAttribute('Role')==
'Goalkeeper'or bo:GetAttribute('AIKeeperAct')~=nil or bo:GetAttribute(
'Goalkeeper')==true or bo.Name:lower():find('goalie'))if bp and math.abs(bl.
Position.X-a9.x)<40 then local B=Vector3.new(bn.X,math.clamp(bd.Y,bn.Y-2.8,bn.Y+
3.2),bn.Z)local C=2+math.clamp((be-0.18)*7,0,9)bj=math.min(bj,(bd-B).Magnitude-C
)end bi=math.min(bi,(bd-bn).Magnitude)for B=2,math.min(ba.n,math.ceil(be/ap.
Flight.STEP)),6 do local C=(B-1)*ap.Flight.STEP local D=bl.Position+bm*math.min(
C,0.45)local E=ba.pos[B]local F=Vector3.new(D.X,math.clamp(E.Y,D.Y-2.2,D.Y+2.3),
D.Z)bi=math.min(bi,(E-F).Magnitude)if bh and bp then local G=Vector3.new(D.X,
math.clamp(E.Y,D.Y-2.8,D.Y+3.2),D.Z)local H=2+math.clamp((C-0.18)*7,0,9)bj=math.
min(bj,(E-G).Magnitude-H)end end end if bi<aq+1.25 then return nil end end
return bd,be,bi,ba,bj,bg end function az.evaluate(a7,a8,a9)local ba=aZ(a7.from)
if not ba or a7.family.header or a7.family.bicycle or a7.family.dive then return
nil end local bb=aa.automatic local bc=bb and ad.tight(ba,a7.from)local bd=(
Vector3.new(ba.x,a7.from.Y,ba.z)-a7.from).Magnitude>=75 local be=a7.from.Z-ba.z
local bf=bb and math.abs(be)>ba.halfWidth*0.6 local bg=be>0 and-1 or 1 local bh=
math.min(70,ap.Rules.Server.MaxSpin-5)local bi=bb and bh or math.clamp(aa.
curveStrength,0,bh)local bj=(bb or aa.autoCurve)and{0,-bi*0.5,bi*0.5,-bi*0.75,bi
*0.75,-bi,bi}or{0}local bk=bb and{0.86,0.65,0.18}or{(aa.targetHeight or 72)/100}
local bl={-1,1,0}if bc then bj={0,-bi*0.25,bi*0.25,-bi*0.5,bi*0.5,-bi,bi}bk={
0.86,0.65,0.35}bl={bg,bg*0.75,bg*0.35,-bg,-bg*0.75,0}end if a9 then bj=(bb or aa
.autoCurve)and{0,-bi*0.5,bi*0.5,-bi,bi}or{0}bk={bb and 0.86 or bk[1]}bl={-1,1}if
bc then bj={0,-bi*0.5,bi*0.5,-bi,bi}bk={0.82,0.5}bl={bg,bg*0.65,-bg,0}end end
local bm,bn local bo={}for bp,B in ipairs(bj)do for C,D in ipairs(bk)do for E,F
in ipairs(bl)do if not az.active then return nil end local G=a2(ba,F,math.clamp(
(ba.top-ba.ground)*D,2,ba.top-ba.ground-1.5))local H=a5(a7,G,B)local I,J=pcall(
aV.solve,H)if I and J and J.vel.Magnitude>0.1 then local K,L,M,N,O,P=a6(H,J,ba)
az.candidates+=1 if K then local Q=(K.Y-ba.ground)/(ba.top-ba.ground)local R=not
N.landT or N.landT>=L-0.025 local S=N.rollAt and math.max(0,L-N.rollAt)or 0
local T=bb and math.min(M,10)*0.35-L*4 or M-L*1.5-math.abs(B)*0.008 if bb and O<
20 then T+=math.clamp(O,-6,12)*0.45 end if bb and bd and O<20 and B==0 then T-=
1.4 end if bb and Q>=0.8 then T+=0.6 end if bc then T+=math.min(P,1.25)*0.35 end
if bb and bd then T-=S*5+(R and 0 or 0.9)if R and Q>=0.65 then T+=0.35 end end
local U=0 if bf then local V=math.clamp(math.floor(L*0.5/ap.Flight.STEP)+1,1,N.n
)local W=N.pos[V]local X=math.clamp((W.X-a7.from.X)/(K.X-a7.from.X),0,1)local Y=
a7.from.Z+(K.Z-a7.from.Z)*X U=(Y-W.Z)*math.sign(be)if math.sign(F)==bg then T+=
bc and 0.45 or 1.15 end T+=math.clamp(U,-4,4)*(bc and 0.04 or 0.12)end local V={
target=G,curve=B,point=K,time=L,clearance=M,score=T,path=N,from=a7.from,family=
a7.family.name,charge=a7.charge,created=os.clock(),height=Q,requestedHeight=D,
airborne=R,rollingTime=S,side=F,farCorner=math.sign(F)==bg,bend=U,keeperMargin=O
,tightAngle=bc,frameMargin=P}table.insert(bo,V)if not bm or T>bm.score then bm=V
end if B~=0 and(not bn or T>bn.score)then bn=V end end end end if a8 then task.
wait()end end end if bb and bm then if bc then bm.created=os.clock()return bm
end local bp,B for C,D in ipairs(bo)do if D.curve~=0 and D.height>=0.65 and D.
score>=bm.score-0.4 and D.clearance>=math.min(6,bm.clearance-1.2)and D.time<=bm.
time+math.min(0.12,bm.time*0.1+0.03)then local E=D.score+math.abs(D.curve)/math.
max(bi,1)*0.06 if not bp or E>bp.rank then bp={plan=D,rank=E}end end if math.
abs(D.curve)>=bi*0.95 and D.score>=bm.score-0.7 and(not bd or not bm.airborne or
D.airborne)and D.clearance>=math.min(6,bm.clearance-1.5)and D.time<=bm.time+math
.min(0.2,bm.time*0.15+0.04)then local E=D.score+(D.height>=0.65 and 0.15 or 0)if
not B or E>B.rank then B={plan=D,rank=E}end end end local C=B and B.plan or bp
and bp.plan or bm C.created=os.clock()return C end if aa.preferCurve and bn and
bm and bn.score>=bm.score-2.5 and bn.clearance>=math.min(4,bm.clearance)and bn.
time<=bm.time+0.3 then return bn end if bm then bm.created=os.clock()end return
bm end local function a7(a8,a9)local ba=aZ(a9.from)local bb=aa.automatic and ba
and ad.tight(ba,a9.from)or false return a8 and a8.family==a9.family.name and
math.abs(a8.charge-a9.charge)<0.08 and(a8.from-a9.from).Magnitude<5 and os.
clock()-a8.created<0.5 and(a8.tightAngle or false)==bb end function az.solve(a8)
if aC then local a9=aC.solve(a8)if a9 then return a9 end end az.solveCalls=(az.
solveCalls or 0)+1 az.lastAimKind=type(a8)=='table'and type(a8.aim)=='table'and
a8.aim.kind or'Unknown'if not aa.silentGoal or not az.aimTarget or type(a8)~=
'table'or type(a8.aim)~='table'or typeof(a8.aim.point)~='Vector3'then return nil
end local a9=false for ba,bb in ipairs(aG)do if os.clock()-bb.at<4 and(a8.aim.
point-bb.point).Magnitude<0.05 then a9=true break end end if not a9 then return
nil end aD=table.clone(a8)local ba=false if not a7(aE,a8)and(not az.lastSeed or
os.clock()-az.lastSeed>0.25)then az.lastSeed=os.clock()aE=az.evaluate(a8,false,
true)ba=true end if a7(aE,a8)then local bb=aZ(a8.from)if not bb then return nil
end local bc=a5(a8,aE.target,aE.curve)local bd=aV.solve(bc)local be=a6(bc,bd,bb)
if be then az.lastPlan=aE az.assisted+=1 az.status='Goal path selected'return bd
end end local bb if not ba and(not az.lastFallback or os.clock()-az.lastFallback
>0.12)then az.lastFallback=os.clock()bb=az.evaluate(a8,false,true)end if bb then
az.lastPlan=bb return aV.solve(a5(a8,bb.target,bb.curve))end return aV.solve(a5(
a8,a8.aim.point,0))end local a8=aw.route(av:RemoteEvent('ReturnLobby'))local a9=
av:RemoteEvent('LobbyChooseTeam')function az.cycleLobby(ba)if not az.active or
az.cycling or os.clock()<aI then return false end if not a:Guard()then return
false end local bb=aY()or aH if not bb then az.cycleStatus='Join a team first'
return false end if workspace:GetAttribute('ClubMatch')==true then az.
cycleStatus='Team cycling is unavailable in club matches'return false end local
bc=ak.Character local bd=ba==true local be=bd and'Goalkeeper'or'Outfield'local
bf,bg=aB.canRejoin(bb,bd)if not bf then az.cycleStatus=bg return false end if aC
then aC.cancel('Returned to lobby')end az.cycling=true aI=os.clock()+3 local bh=
pcall(function()if aY()then az.cycleStatus='Returning to lobby'a8:FireServer()
local bh=os.clock()+6 repeat task.wait(0.05)until not az.active or not aY()or os
.clock()>=bh if not az.active or aY()then az.cycleStatus=
'The server did not return you to the lobby'return end end if not az.active then
return end az.cycleStatus='Rejoining '..bb a9:FireServer(bb,bd and'Keeper'or nil
)local bh=os.clock()+5 repeat task.wait(0.05)until not az.active or(aY()==bb and
ak.Character and ak.Character:GetAttribute('Role')==be)or os.clock()>=bh local
bi=ak.Character and ak.Character:GetAttribute('Role')==be az.cycleStatus=aY()==
bb and bi and('Rejoined '..bb..(bd and' as goalkeeper'or' as outfield player'))
or bd and'Goalkeeper slot unavailable or join timed out'or
'Team join was refused or timed out'end)az.cycling=false if not bh then az.
cycleStatus='Lobby request failed'end return aY()==bb and ak.Character and ak.
Character:GetAttribute('Role')==be end local ba={team='cycleKey',goalie=
'goalieCycleKey',lob='selfLobKey',rainbow='rainbowKey',chain='chainSetupKey'}
function az.captureKey(bb)aO=ba[bb]and bb or'team'az.binding=aO az.cycleStatus=
'Press a key. Escape cancels.'end function az.handleInput(bb,bc)if not az.active
or ai:GetFocusedTextBox()then return end if aO then if bb.KeyCode==Enum.KeyCode.
Escape then aO=false az.binding=false return end if bb.KeyCode~=Enum.KeyCode.
Unknown and not bb.KeyCode.Name:find('Shift')and not bb.KeyCode.Name:find(
'Control')and not bb.KeyCode.Name:find('Alt')then local bd=ba[aO]for be,bf in
pairs(ba)do if bf~=bd and bb.KeyCode.Name==aa[bf]then az.cycleStatus=
'Choose a different key for each shortcut'return end end aa[bd]=bb.KeyCode.Name
aO=false az.binding=false az.cycleStatus='Shortcut set to '..aa[bd]end return
end if not bc then if bb.KeyCode.Name==aa.selfLobKey then task.spawn(az.setup,
'lob')elseif bb.KeyCode.Name==aa.rainbowKey then task.spawn(az.setup,'rainbow')
elseif bb.KeyCode.Name==aa.chainSetupKey then task.spawn(az.setup,'chain')elseif
aa.cycleEnabled then if bb.KeyCode.Name==aa.cycleKey then task.spawn(az.
cycleLobby)elseif bb.KeyCode.Name==aa.goalieCycleKey then task.spawn(az.
cycleLobby,true)end end end end table.insert(aA,ai.InputBegan:Connect(az.
handleInput))local bb=0 local bc=0 local function bd(be)return Vector3.new(be.X,
0,be.Z)end local function be(bf)return bf and(bf:FindFirstChild('Root')or bf:
FindFirstChild('HumanoidRootPart')or bf.PrimaryPart)end local function bf(bg,bh)
for bi,bj in ipairs(filtergc('function',{Name=bg},false))do local bk,bl=pcall(
getfenv,bj)if bk and bl.script==ao then for bm,bn in pairs(debug.getupvalues(bj)
)do if bn==bh then return bj end end end end end local function bg(bh)local bi=
aZ(bh.plan.ball)if not bi then return false end if not bh.aim then local bj=bh.
plan.ball.Z>bi.z and-1 or 1 bh.aim=a4(bh.plan.ball,a2(bi,bj,a3(bi)))end local bj
={family=bh.family,charge=1,foot=bh.plan.leg,from=bh.plan.ball,groundY=ax.
groundBallY(bh.plan.ball),aim=bh.aim,P=ap.Flight.params(ax.getBall()),exact=bh.
pick.exact,straight=bh.pick.straight,errorScale=0,rng=Random.new(42),maxLaunch=
bh.pick.maxLaunch}local bk=aV.solve(bj)return a6(bj,bk,bi)~=nil end aC=af(az,aa,
a,bf,{solve=aV.solve,finishReady=bg})az.selfSetup=aC function az.setup(bh)return
aC.run(bh)end function az.trickStep()if not aa.autoTricks then az.trickStatus=
'Off'return end if aC.blocksFinishes()then az.trickStatus=
'Self setup: manual finish'return end if os.clock()<aJ then return end aJ=os.
clock()+0.3 local bh=ak.Character local bi=be(bh)local bj=ax.getBall()if not bi
or not bj or bh:GetAttribute('Role')=='Goalkeeper'or not aY()then az.trickStatus
='Waiting for an outfield ball'return end if not az.inShootingRange()or bj:
GetAttribute('Possessor')~=0 then az.trickStatus=
'Waiting for a loose ball in range'return end if(bj.Position-bi.Position).
Magnitude>28 then az.trickStatus='Ball is out of contact range'return end local
bk=at.getAnimator(bh)local bl=require(an.KickClient)if not bk or bh:
GetAttribute('BodyState')~='Animated'or bl.cancellable()or(bk.body and bk.body.
active)or require(an.SkillMoves.Playback).busy()or ai:IsMouseButtonPressed(Enum.
UserInputType.MouseButton1)then return end for bm,bn in pairs(debug.getupvalues(
aV.releaseTarget))do if type(bn)=='table'and bn.intent and(bn.button or bn.
untilT)then return end end local bm=bj:GetAttribute('KickFlight')if bm==aK then
az.trickStatus='One finish attempt per ball'return end if aL~=bi then aL=bi aM=
bf('planFree',bi)aN=bf('begin',bi)end if not aM or not aN then az.trickStatus=
'Waiting for contact controls'return end local bn=workspace:GetServerTimeNow()
local bo=aM({intent='Shoot',charge=1,maxLead=0.8,families={'Bicycle',
'SideVolley','Volley','DivingHeader','JumpHeader','RunningHeader','Header'}},bn,
0.016)if not bo then az.trickStatus='No suitable trick contact'return end local
bp=aZ(bo.plan.ball)if not bp then return end if not bo.aim then local B=bi.
Position.Z>bp.z and-1 or 1 bo.aim=a4(bo.plan.ball,a2(bp,B,a3(bp)))end local B={
family=bo.family,charge=1,foot=bo.plan.leg,from=bo.plan.ball,groundY=ax.
groundBallY(bo.plan.ball),aim=bo.aim,P=ap.Flight.params(bj),exact=bo.pick.exact,
straight=bo.pick.straight,errorScale=0,rng=Random.new(42),maxLaunch=bo.pick.
maxLaunch}local C=aV.solve(B)local D=a6(B,C,bp)local E=ac.trick({enabled=true,
ready=true,inRange=true,freeBall=true,busy=false,repeated=false,nearBall=true,
predictedGoal=D~=nil,contactTime=bo.plan.t-bn})if not E then az.trickStatus=
'No safe trick goal path'return end if not az.active or not aa.autoTricks or az.
cycling or not a:IsAllowed()then return end aN(bo)az.trickAttempts=(az.
trickAttempts or 0)+1 az.lastTrickFamily=bo.family.name az.trickStatus=
'Attempting '..bo.family.label aK=bm aJ=os.clock()+1.5 end aB=ag(az,aa,a)az.
autoplay=aB function az.defenseStep()if not az.active or not a:IsAllowed()or os.
clock()<bc or not(aa.autoPoke or aa.autoSlide)or ai:GetFocusedTextBox()or az.
cycling then return end local bh=ak.Character local bi=be(bh)local bj=ax.
getBall()local bk=aY()if not bi or not bj or not bk then az.defenseStatus=
'Waiting for the match'return end local bl=bj:GetAttribute(ar.ATTR_POSSESSOR)
local bm if type(bl)=='number'and bl~=0 then for bn,bo in ipairs(au:GetTagged(
'MannequinCharacter'))do if bo:IsA('Model')and bo:GetAttribute(ar.
ATTR_CHARACTER_ID)==bl then bm=bo break end end end if not bm or bm==bh or bm:
GetAttribute('Team')==bk then az.defenseStatus='No opponent possession'return
end if bm:GetAttribute('Role')=='Goalkeeper'then az.defenseStatus=
'Keeper possession'return end local bn=be(bm)if not bn then return end local bo,
bp=ax.freeState()bo=typeof(bo)=='Vector3'and bo or bj.Position bp=typeof(bp)==
'Vector3'and bp or Vector3.zero local B=bd(bo-bi.Position)local C=B.Magnitude if
C<0.05 then return end local D=bd(bi.CFrame.LookVector).Unit local E=bd(bi.
AssemblyLinearVelocity)local F=E.Magnitude local G=F>3 and E.Unit or D local H=
bo+bd(bp)*as.CONTACT local I=bd(H-bi.Position)local J=I.Magnitude>0.01 and I.
Unit:Dot(D)or 1 local K=bi:FindFirstChild('GroundSensor')local L=at.getAnimator(
bh)local M=L and(L.kick or(L.kickS and not L.kickS.done)or as.active(L)or(L.body
and L.body.active))local N=math.clamp(F*1.05,9,32)local O=math.clamp(C/N,0.08,
0.45)local P=bo+bd(bp)*O local Q=bi.Position+G*N*O local R=false for S,T in
ipairs(ah:GetPlayers())do local U=T.Character local V=be(U)if T~=ak and V and U:
GetAttribute('Team')==bk then local W=bd(V.Position-bi.Position)local X=W:Dot(G)
if X>0 and X<C+2 and(W-G*X).Magnitude<2.5 then R=true break end end end local S=
aX(bh)[1]local T=false if S then for U,V in ipairs(au:GetTagged(
'SoccerGoalFrame'))do if V:IsA('BasePart')and math.abs(V.Position.X-S.x)>100
then local W=bd(V.Position-bi.Position)if W.Magnitude<18 and W.Magnitude>0.01
and D:Dot(W.Unit)>0.65 then T=true end end end end local U=workspace:
GetServerTimeNow()local V=tonumber(ak:GetAttribute('PokeReadyAt'))or 0 local W=
tonumber(ak:GetAttribute('SlideReadyAt'))or 0 local X=bd(bn.CFrame.LookVector)
local Y={playing=bh:GetAttribute('BodyState')=='Animated'and bh:GetAttribute(
'Role')~='Goalkeeper',grounded=K and K.SensedPart~=nil,busy=M and true or false,
opponentHasBall=true,unsafeOwnGoal=T,ballHeight=bo.Y-(ax.groundBallY(bo)-aq),
maxHeight=as.MAX_HEIGHT,pokeEnabled=aa.autoPoke,pokeReady=U>=V,pokeDistance=I.
Magnitude,pokeRange=as.MAX_REACH,facingDot=J,slideEnabled=aa.autoSlide,
slideReady=U>=W,speed=F,distance=C,slideDot=B.Unit:Dot(G),lateralError=(B-G*B:
Dot(G)).Magnitude,fromBehind=X.Magnitude>0.01 and X.Unit:Dot(B.Unit)>0.8,
teammateInLane=R,interceptDistance=bd(P-Q).Magnitude}local Z,_=ab(Y)az.
defenseStatus=_ az.lastDefenseState=Y if not Z then return end local bq=ak.
PlayerScripts local br=bq:FindFirstChild(Z=='poke'and'Poke'or'Mannequin')local
bs=br and br:FindFirstChild(Z=='poke'and'Poke'or'Slide')if not bs or not br.
Enabled or type(firesignal)~='function'then return end bc=os.clock()+0.3 local
bt=Z=='poke'and V or W firesignal(bs.Pressed)local bu=tonumber(ak:GetAttribute(Z
=='poke'and'PokeReadyAt'or'SlideReadyAt'))or 0 if bu>bt then bc=os.clock()+0.45
if Z=='poke'then az.pokes=(az.pokes or 0)+1 else az.slides=(az.slides or 0)+1
end az.defenseStatus=Z=='poke'and'Poke started'or'Slide tackle started'end end
table.insert(aA,aj.Heartbeat:Connect(function(bh)aB.fastStep(bh)bb+=bh if bb<0.1
then return end bb=0 aH=aY()or aH az.updateRange()aC.tick()aB.step()if not az.
cycling and a:IsAllowed()and not ai:GetFocusedTextBox()then local bi=type(
getthreadidentity)=='function'and getthreadidentity()or nil if bi and type(
setthreadidentity)=='function'then setthreadidentity(2)end local bj,bk=pcall(az.
trickStep)if bi and type(setthreadidentity)=='function'then setthreadidentity(bi
)end if not bj then az.trickStatus='Trick contact unavailable'az.lastTrickError=
tostring(bk)aJ=os.clock()+2 end end az.defenseStep()if aD and not aF then local
bi=aD aD=nil aF=true task.spawn(function()local bj,bk=pcall(az.evaluate,bi,true)
if az.active then if bj and bk then aE=bk elseif bj then az.status=
'No safe predicted goal path'else az.status='Trajectory calculation unavailable'
end end aF=false end)end end))function az.feedback()local bh=az.lastPlan or aE
if not bh then return az.status..'\n\nTap Shoot to plan its trajectory.'..(aa.
autoTricks and'\n\nTricks: '..(az.trickStatus or'Waiting')or'')end return string
.format(
[[Curve  %+.0f / 70

Flight  %.2f s - %s

Goal height  %.0f%%

Clearance  %.1f studs

Candidates  %d]]
,bh.curve,bh.time,bh.airborne and'airborne'or'bounce / roll',bh.height*100,bh.
clearance,az.candidates)end function az.defenseFeedback()return string.format(
[[%s

Pokes started  %d

Slides started  %d

Native cooldowns and possession checks stay active.]]
,az.defenseStatus or'Waiting for an opening',az.pokes or 0,az.slides or 0)end
function az.cleanup()if not az.active then return end az.active=false a0()aB.
cleanup()aC.cleanup()aD,aE=nil,nil if aV.handler==az then aV.handler=nil end for
bh,bi in ipairs(aA)do bi:Disconnect()end if ay.ZeroHRealSoccerControl==az then
ay.ZeroHRealSoccerControl=nil end end return az end A[10773229738]=function()
local aa=getgenv()local ab=h or getfenv().STATE local ac={}if aa.ZeroHAutoGreen
then for ad,ae in ipairs({'enabled','usePercentage','percentage','autoBlock',
'autoSteal','stealInterval','defenseRange','preserveFakes','jumpersOnly',
'showHUD','timingOffset','autoDribble','dribbleInterval'})do ac[ae]=aa.
ZeroHAutoGreen[ae]end end if aa.ZeroHAutoGreen and aa.ZeroHAutoGreen.cleanup
then aa.ZeroHAutoGreen.cleanup()end assert(game.PlaceId==134954408729617,
'ZeroH Hub: join Basketball Duels')local ad={enabled=false,usePercentage=false,
percentage=100,assisted=0,shots=0,autoBlock=false,autoSteal=false,stealInterval=
0.85,defenseRange=6,preserveFakes=true,jumpersOnly=false,showHUD=true,
timingOffset=0,autoDribble=false,dribbleInterval=0.65,blocks=0,steals=0,graded=0
,greens=0,history={}}for ae,af in pairs(ac)do ad[ae]=af end aa.ZeroHAutoGreen=ad
local ae,af={},{}local ag,ah=true,nil local ai,aj=nil,nil local ak=nil local al=
1/60 local function am(an,ao)local ap=an:Connect(ao)table.insert(ae,ap)return ap
end local function an(ao,ap,aq)local ar=ao[ap]if ab and ab.override then ab.
override(ao,ap,aq)else ao[ap]=aq end table.insert(af,function()if ao[ap]==aq
then ao[ap]=ar end end)end function ad.cleanup()if not ag then return end ag=
false ad.enabled=false ad.active=false for ao,ap in ipairs(ae)do ap:Disconnect()
end for ao=#af,1,-1 do af[ao]()end if ah then ah:Destroy()end if aa.
ZeroHAutoGreen==ad then aa.ZeroHAutoGreen=nil end end if ab and ab.onCleanup
then ab.onCleanup(ad.cleanup)end local ao=game:GetService('ReplicatedStorage'):
WaitForChild('Iso',10)assert(ao,'Basketball Duels modules unavailable')local ap=
require(ao:FindFirstChild('Input')::any)local aq=require(ao:FindFirstChild('FX')
::any)local ar=require(ao:FindFirstChild('Sim')::any)local as=require(ao:
FindFirstChild('Config')::any)local at=Random.new()local function au()local av,
aw,ax,ay=pcall(function()local av=debug.getupvalue(ap.verbs.shootDown,1)if type(
av)~='function'then return nil end local aw=debug.getupvalue(av,1)local ax=debug
.getupvalue(av,3)if type(aw)~='table'or type(aw.players)~='table'or type(ax)~=
'number'then return nil end return aw,aw.players[ax],ax end)if av and aw and ax
and type(ax.x)=='number'and type(ax.y)=='number'then return aw,ax,ay end return
nil end ad.context=au local av,aw=-math.huge,-math.huge local function ax(ay,az,
aA,aB)if not az or az.phase~='live'or aA.out or aA.fall or(aA.stumble or 0)>0.2
then return end if(aA.z or 0)>0.1 or(aA.jumpT or-1)>=0 then return end local aC=
az.ball local aD=aC and aC.state=='held'and az.players[aC.owner]if not aD or aD.
team==aA.team or aD.out then return end local aE,aF=aD.x-aA.x,aD.y-aA.y local aG
=math.sqrt(aE*aE+aF*aF)if aG>ad.defenseRange then return end local aH=aD.gather
local aI,aJ=false,false for aK,aL in ipairs(ay.actions)do aI=aI or aL.t=='jump'
aJ=aJ or aL.t=='tap'end if ad.autoBlock and aH and type(aH.fill)=='number'and aH
.fill>0 and(aH.t or 0)/aH.fill>=0.45 and aB-av>=0.75 and az.time-(aA.landT or-9)
>=0.4 and not aI then table.insert(ay.actions,{t='jump'})av=aB ad.blocks=ad.
blocks+1 elseif ad.autoSteal and not aH and(aA.reachCd or 0)<=0 and not aJ and(
aC.secure or 0)<=0 and aB-aw>=ad.stealInterval then table.insert(ay.actions,{t=
'tap'})aw=aB ad.steals=ad.steals+1 end end ad.defend=ax local ay=-math.huge
local function az(aA,aB,aC,aD)if not ad.autoDribble or not aB or not aC or aB.
phase~='live'then return end if not aB.ball or aB.ball.state~='held'or aB.ball.
owner~=aC.idx then return end if aC.out or aC.fall or aC.gather or aC.move or(aC
.stumble or 0)>0 or(aC.z or 0)>0.1 or(aC.jumpT or-1)>=0 or(aC.moveCd or 0)>0
then return end if ap.holding()or aD-ay<ad.dribbleInterval then return end if#aA
.actions>0 then return end table.insert(aA.actions,{t='cross',b=1,gap=aD-ay<=1
and aD-ay or nil})ay=aD end ad.dribble=az local aA=ar.previewGather an(ar,
'previewGather',function(aB,aC,...)local aD=aA(aB,aC,...)if ai and aD and type(
aD.fill)=='number'then ai.fill=aD.fill ai.team=aC.team ai.gather=aD end return
aD end)local aB=aq.meter an(aq,'meter',function(aC,aD,aE,...)local aF,aG,aH=au()
if aE and aC and aC.gather and aG and(aC.idx or aC.team)==aH then aj={p=aC,at=os
.clock()}end return aB(aC,aD,aE,...)end)local aC=aq.flash an(aq,'flash',function
(aD,...)local aE,aF,aG=au()if aD and aG and(aD.pi or aD.team)==aG then local aH=
os.clock()local aI=ad.history[1]local aJ=aI and aH-aI.at<0.65 if aJ then if aI.
grade=='GREEN'then ad.greens=ad.greens-1 end else ad.graded=ad.graded+1 end if
aD.grade=='GREEN'then ad.greens=ad.greens+1 end local aK={grade=tostring(aD.
grade or'?'),ms=aD.ms,at=aJ and aI.at or aH}if aJ then ad.history[1]=aK else
table.insert(ad.history,1,aK)end if#ad.history>6 then table.remove(ad.history)
end ad.lastResult=aK end return aC(aD,...)end)local aD=ap.poll an(ap,'poll',
function(...)local aF=aD(...)if not ag then return aF end local aG=os.clock()if
ak then al=math.clamp(aG-ak,1/240,0.1)end ak=aG local aH,aI,aJ=au()ax(aF,aH,aI,
aG)az(aF,aH,aI,aG)local aK=nil for aL,aM in ipairs(aF.actions)do if aM.t==
'holdStart'then aj=nil ad.shots=ad.shots+1 ai={at=aM.at or aG,selected=ad.
enabled and(not ad.usePercentage or at:NextNumber(0,100)<ad.percentage),released
=false}elseif aM.t=='holdEnd'then aK=aM end end local aL=ai if not aL then
return aF end if not ad.enabled or(aH and aH.phase~='live')then aL.selected=
false end if aL.released then for aM=#aF.actions,1,-1 do if aF.actions[aM].t==
'holdEnd'then table.remove(aF.actions,aM)end end if aG-aL.at>2 then ai=nil end
return aF end if not aL.selected then if aK then ai=nil end return aF end local
aM=aj and aG-aj.at<0.15 and aj.p local aN=(aI and aI.gather)or(aM and aM.gather)
or aL.gather if ad.jumpersOnly and aN and(aN.layup or(aN.fin and aN.fin~=
'jumper'))then aL.selected=false if aK then ai=nil end return aF end if aN and
aN.oop then aL.selected=false return aF end if ad.preserveFakes and aK and(
tonumber(aK.held)or aG-aL.at)<0.16 then ai=nil return aF end local aO=aL.fill or
(aN and aN.fill)local aP=type(aO)=='number'and math.clamp(aO*as.FE+ad.
timingOffset/1000,0,aO*1.3)if not aP then if aK or aG-aL.at>1.8 then ai=nil end
return aF end for aR=#aF.actions,1,-1 do if aF.actions[aR].t=='holdEnd'then
table.remove(aF.actions,aR)end end local aR=aG-aL.at local aS=math.min(al*0.5,
0.012)if aR+aS>=aP or aR>1.8 then ap.verbs.shootUp()aL.released=true ad.assisted
=ad.assisted+1 ad.lastRelease={held=aP,fill=aO,at=aG,elapsed=aR,previewFill=aL.
fill}local aT=aJ or(aI and aI.team)or aL.team if aT then aq.shown={team=aT,t=aP,
at=aG}end aL.releaseAction={t='holdEnd',held=aP}aL.target=aP table.insert(aF.
actions,aL.releaseAction)end return aF end)local aF,aG=pcall(function()local aF=
game:GetService('ReplicatedStorage'):FindFirstChild('Packages')assert(aF,
'Game packages unavailable')local aG=require(aF:FindFirstChild('Core')::any)
return aG.GetService('S_DuelGame').DuelIn end)if aF and type(aG)=='table'and
type(aG.Fire)=='function'then local aH=aG.Fire an(aG,'Fire',function(aI,aJ,aK,aL
,...)if ag and ai and ai.released and ai.releaseAction then for aM,aN in ipairs(
aL or{})do if aN==ai.releaseAction and aN.t=='holdEnd'then aN.held=ai.target ad.
lastRelease.sentHeld=aN.held ad.lastRelease.sentAt=os.clock()end end end return
aH(aI,aJ,aK,aL,...)end)end ad.active=true function ad.disableAll()ad.enabled=
false ad.autoBlock=false ad.autoSteal=false ad.autoDribble=false if ai then ai.
selected=false end end function ad.resetStats()ad.assisted=0 ad.shots=0 ad.
blocks=0 ad.steals=0 ad.greens=0 ad.graded=0 ad.history={}ad.lastResult=nil end
function ad.feedback()local aH,aI=au()local aJ={}if aH and aI and aH.phase==
'live'then local aK,aL,aM,aN,aO=pcall(ar.greenWindow,aH,aI)if aK and type(aL)==
'number'and type(aM)=='number'and type(aN)=='number'then table.insert(aJ,string.
format('Range: %.1f ft  /  Contest: %.0f%%',aN,aM*100))local aP=aI.gather if aP
and type(aP.fill)=='number'then local aR=math.clamp(aP.fill*as.FE+ad.
timingOffset/1000,0,aP.fill*1.3)table.insert(aJ,string.format(
'Target: %d ms  /  Window: +/- %d ms',aR*1000,aL*aP.fill*1000))else table.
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
ah)return Color3.fromHex(ah)end local ah={palettes={['Vice Sunset']={panel=
'#251A35',deep='#161327',surface='#2C223C',border='#514160',ink='#FFF2F6',muted=
'#C4B4D0',accent='#FFB0C8',selected='#4D2D4C',sidebar='#21192F'},Aurora={panel=
'#24233D',deep='#111525',surface='#242A40',border='#434C69',ink='#F3F4FF',muted=
'#B1BCD8',accent='#C4B9FF',selected='#39334F',sidebar='#181D31'},Green={panel=
'#1A271E',deep='#0E1510',surface='#1D2B22',border='#3C5142',ink='#EEF6ED',muted=
'#B0C2B2',accent='#BCEB94',selected='#2D4026',sidebar='#17201A'},Black={panel=
'#101010',deep='#050505',surface='#161616',border='#333333',ink='#F3F3F3',muted=
'#B0B0B0',accent='#E6E6E6',selected='#292929',sidebar='#101010'}},utilities={
antiIdle=false,infiniteJump=false},connections={},metadataStatus=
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
aw or av()or{}au(aj,ax.hub)local ay={['Game library']=true,['Universal scripts']
=true,Overview=true,Favorites=true,Universal=true,['Basketball Duels']=true,[
'Throw Food Tools']=true,['Mining tools']=true,Editor=true,Settings=true,[
'Session tools']=true,['Ragdoll Soccer']=true,['Snipe For Animals']=true}if not
ay[aj.page]then aj.page='Game library'end if aj.appearance~='Glass'and aj.
appearance~='Solid'then aj.appearance='Glass'end if aj.reopen~='Last page'and aj
.reopen~='Game library'and aj.reopen~='Overview'then aj.reopen='Last page'end if
aj.sort=='Popular'then aj.sort='Most plays'end if not table.find({'Most plays',
'Name A-Z','Favorites first'},aj.sort)then aj.sort='Most plays'end if not ah.
palettes[aj.themeName]then aj.themeName='Vice Sunset'end for az,aA in pairs(ah.
palettes[aj.themeName])do ai[az]=ag(aA)end if not table.find(ae,aj.genre)then aj
.genre='All genres'end if not table.find({'8','16','24','32'},aj.universal.
walkSpeed)then aj.universal.walkSpeed='16'end if not table.find({'25','50','75',
'100'},aj.universal.jumpPower)then aj.universal.jumpPower='50'end if type(ax.hub
)=='table'then local az=ax.hub if type(az.favorites)=='table'then for aA,aB in
pairs(az.favorites)do if type(aA)=='string'and aA:match('^%d+$')and type(aB)==
'boolean'then aj.favorites[aA]=aB end end end if type(az.draft)=='table'and
type(az.draft.saved)=='string'then aj.draft.saved=az.draft.saved end end local
az={autoTrain=false,autoBoost=false,autoSnipe=false,autoBuyDummy=false,
autoBuyGun=false,autoBuySlots=false,autoEquip=false,autoEquipGun=false,autoSell=
false,showHUD=true,fastCatches=true,fpsBoost=false,disable3D=false,autoRewards=
false,sessionStats=true,priority='Income',zone='Best reachable',upgradeOrder=
'Dummy first',trainSeconds=30,snipeSeconds=30,shotInterval=0.35,minimumIncome=0,
reserve=0}au(az,ax.animals)for aA,aB in pairs({trainSeconds={5,300},snipeSeconds
={5,300},shotInterval={0.35,5},minimumIncome={0,1e30},reserve={0,1e30}})do az[aA
]=math.clamp(az[aA],aB[1],aB[2])end if not table.find({'Income','Rarest',
'Uncaught species'},az.priority)then az.priority='Income'end if not table.find({
'Dummy first','Gun first','Slots first'},az.upgradeOrder)then az.upgradeOrder=
'Dummy first'end local aA={silentGoal=false,automatic=true,precision=true,
autoCurve=true,avoidKeeper=true,preferCurve=true,shotRange=220,curveStrength=35,
targetHeight=72,cycleEnabled=true,cycleKey='F6',goalieCycleKey='F7',selfLobKey=
'F8',rainbowKey='F9',chainSetupKey='F10',chainSetupStyle='Mixed',autoPoke=false,
autoSlide=false,showRange=true,autoKeeper=false,autoDribble=false,autoTricks=
false}au(aA,ax.soccer)aA.shotRange=math.clamp(tonumber(aA.shotRange)or 220,20,
300)aA.curveStrength=math.clamp(tonumber(aA.curveStrength)or 35,0,70)aA.
targetHeight=math.clamp(tonumber(aA.targetHeight)or 72,25,85)local aB,aC=pcall(
function()return Enum.KeyCode[aA.cycleKey]end)if not aB or not aC or aC==Enum.
KeyCode.Unknown then aA.cycleKey='F6'end local aD,aF=pcall(function()return Enum
.KeyCode[aA.goalieCycleKey]end)if not aD or not aF or aF==Enum.KeyCode.Unknown
or aA.goalieCycleKey==aA.cycleKey then aA.goalieCycleKey=aA.cycleKey=='F7'and
'F8'or'F7'end local aG={[aA.cycleKey]=true,[aA.goalieCycleKey]=true}for aH,aI in
ipairs({'selfLobKey','rainbowKey','chainSetupKey'})do local aJ,aK=pcall(function
()return Enum.KeyCode[aA[aI] ]end)if not aJ or not aK or aK==Enum.KeyCode.
Unknown or aG[aA[aI] ]then for aL,aM in ipairs({'F8','F9','F10','F11','F12','F5'
,'F4'})do if not aG[aM]then aA[aI]=aM break end end end aG[aA[aI] ]=true end if
not table.find({'Mixed','Lob','Rainbow'},aA.chainSetupStyle)then aA.
chainSetupStyle='Mixed'end local aH={enabled=false,usePercentage=false,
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
return aM end local function aM(aN,aO,aP,aR)aJ('UIGradient',aN,{Color=
ColorSequence.new(aO,aP),Rotation=aR})end local function aN(aO,aP,aR)return aJ(
'Frame',aO,{Name=aP,BorderSizePixel=0,BackgroundColor3=aR or Color3.new(1,1,1),
BackgroundTransparency=aR and 0 or 1})end local function aO(aP,aR,aS,aT,aU)
return aJ('TextLabel',aP,{Name=aR,BackgroundTransparency=1,Text=aR,TextColor3=aU
or ai.ink,FontFace=Font.fromEnum(aT or Enum.Font.GothamMedium),TextSize=aS,
TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd})
end local function aP(aR,aS,aT,aU,aV,aW)local aX=aT=='On'or aT=='Off'local aY=
aL(aJ('TextButton',aR,{Name=aS,Text=aX and''or aT,TextColor3=aV and ai.deep or
ai.ink,FontFace=Font.fromEnum(Enum.Font.GothamMedium),TextSize=12,TextTruncate=
Enum.TextTruncate.AtEnd,AutoButtonColor=false,BackgroundColor3=aV and ai.accent
or ai.surface,BorderSizePixel=0}),12,not aW and not aX and ai.border or nil)aY.
Activated:Connect(function(...)if a:IsAllowed()then task.spawn(aU,...)end end)
local aZ=(aW or aX)and 1 or 0 aY.BackgroundTransparency=aZ if aX then aY:
SetAttribute('ToggleState',aT=='On')local a_=aL(aN(aY,'Switch track',aT=='On'and
ai.accent or ai.border),12)a_.Size=UDim2.fromOffset(38,24)a_.AnchorPoint=Vector2
.new(0.5,0.5)a_.Position=UDim2.fromScale(0.5,0.5)local a0=aL(aN(a_,'Thumb',aT==
'On'and ai.deep or ai.ink),9)a0.Size=UDim2.fromOffset(18,18)a0.Position=UDim2.
fromOffset(aT=='On'and 19 or 3,3)end if aS:match('^Reset')or aS:match('^Disable'
)or aS:match('^Unload')then aJ('UISizeConstraint',aY,{MaxSize=Vector2.new(200,48
)})end aY.MouseEnter:Connect(function()if not aX then aK(aY,0.14,{
BackgroundTransparency=aW and 0.7 or 0,BackgroundColor3=(aV and ai.accent or ai.
surface):Lerp(ai.ink,0.05)})end end)aY.MouseLeave:Connect(function()if not aX
then aK(aY,0.18,{BackgroundTransparency=aZ,BackgroundColor3=aV and ai.accent or
ai.surface})end end)return aY end local function aR(aS,aT,aU,aV,aW)aS.Position=
UDim2.fromOffset(aT,aU)aS.Size=UDim2.fromOffset(aV,aW)return aS end local aS={
studio={{3,6,10,2,17,6,17,14,10,18,3,14,3,6,10,10,17,6},{10,10,10,18}},arena={{
10,2,18,10,10,18,2,10,10,2},{10,7,13,10,10,13,7,10,10,7}},speedway={{3,15,12,5},
{8,16,17,6},{2,10,6,6}},harbor={{2,8,6,10,10,8,14,10,18,8},{2,13,6,15,10,13,14,
15,18,13}},up={{6,12,10,8,14,12}},down={{6,8,10,12,14,8}},check={{4,10,8,14,16,6
}},play={{6,4,15,10,6,16,6,4}},search={{11,12,16,17}},home={{2,9,10,2,18,9},{4,8
,4,17,16,17,16,8},{8,17,8,12,12,12,12,17}},library={{3,4,8,4,8,9,3,9,3,4},{12,4,
17,4,17,9,12,9,12,4},{3,12,8,12,8,17,3,17,3,12},{12,12,17,12,17,17,12,17,12,12}}
,sliders={{4,3,4,8},{4,11,4,17},{1,9,7,9},{10,3,10,11},{10,14,10,17},{7,12,13,12
},{16,3,16,6},{16,9,16,17},{13,7,19,7}},editor={{6,5,2,10,6,15},{14,5,18,10,14,
15},{12,3,8,17}},settings={{10,2,17,6,17,14,10,18,3,14,3,6,10,2},{10,7,13,10,10,
13,7,10,10,7}},menu={{3,5,17,5},{3,10,17,10},{3,15,17,15}},back={{13,4,7,10,13,
16}},hide={{4,10,16,10}},star={{10,2,12.5,7,18,8,14,12,15,18,10,15,5,18,6,12,2,8
,7.5,7,10,2}},key={{3,7,6,4,10,4,13,7,13,10,10,13,6,13,3,10,3,7},{12,12,18,18,18
,15},{16,16,16,13}}}local function aT(aU,aV,aW,aX,aY)local aZ=aR(aN(aU,aV..
' icon'),aW,aX,20,20)for a_,a0 in ipairs(aS[aV])do for a1=1,#a0-2,2 do local a2,
a3,a4,a5=a0[a1],a0[a1+1],a0[a1+2],a0[a1+3]local a6=Vector2.new(a4-a2,a5-a3).
Magnitude local a7=aN(aZ,'Stroke',aY or ai.accent)a7.AnchorPoint=Vector2.new(0.5
,0.5)aR(a7,(a2+a4)/2,(a3+a5)/2,a6+1,1.5)a7.Rotation=math.deg(math.atan2(a5-a3,a4
-a2))end end if aV=='search'then aL(aR(aN(aZ,'Lens'),3,3,10,10),5,ai.accent)end
return aZ end local function aU(aV)if type(aV)~='number'then return
'Plays unavailable'end if aV>=1e9 then return('%.1fB plays'):format(aV/1e9)end
if aV>=1e6 then return('%.1fM plays'):format(aV/1e6)end if aV>=1e3 then return(
'%.1fK plays'):format(aV/1e3)end return('%d plays'):format(aV)end local function 
aV(aW,aX,aY,aZ)local a_=aL(aN(aW,'Profile icon',Color3.new(1,1,1)),10)aR(a_,aY,
aZ,42,42)aM(a_,ag(aX.color),ai.selected,45)aT(a_,aS[aX.id]and aX.id or'studio',
11,11)if aX.universeId or aX.iconAssetId then aL(aJ('ImageLabel',a_,{Name=
'Game artwork',BackgroundTransparency=1,Image=aX.universeId and(
'rbxthumb://type=GameIcon&id='..tostring(aX.universeId)..'&w=150&h=150')or(
'rbxassetid://'..tostring(aX.iconAssetId)),Size=UDim2.fromScale(1,1),ScaleType=
Enum.ScaleType.Crop}),10)end return a_ end local function aW(aX,aY)return aJ(
'UIListLayout',aX,{SortOrder=Enum.SortOrder.LayoutOrder,Padding=UDim.new(0,aY)})
end local function aX(aY,aZ)aJ('UIPadding',aY,{PaddingTop=UDim.new(0,aZ),
PaddingBottom=UDim.new(0,aZ),PaddingLeft=UDim.new(0,aZ),PaddingRight=UDim.new(0,
aZ)})end local function aY(aZ,a_)return aJ('ScrollingFrame',aZ,{Name=a_,
BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=UDim2.fromOffset(0,0),
AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollingDirection=Enum.
ScrollingDirection.Y,VerticalScrollBarInset=Enum.ScrollBarInset.Always,
ScrollBarThickness=4,ScrollBarImageColor3=ag('#586B9A')})end local aZ=aJ(
'ScreenGui',j,{Name=k,ResetOnSpawn=false,ScreenInsets=Enum.ScreenInsets.
CoreUISafeInsets,SafeAreaCompatibility=Enum.SafeAreaCompatibility.None,
DisplayOrder=100,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})if game.GameId==
10776692342 then aZ:SetAttribute('UiRole','Always')end local a_=h if a_ and
type(a_.onCleanup)=='function'then a_.onCleanup(function()if aZ.Parent then aZ:
Destroy()end end)end aZ:SetAttribute('CatalogCount',n)local a0=aJ(
'BindableFunction',aZ,{Name='Cleanup connected tools'})a0.OnInvoke=function(a1)
aZ:SetAttribute('AnimalSniperLoaded',false)aZ:SetAttribute('SoccerLoaded',false)
aZ:SetAttribute('BasketballLoaded',false)if ah.stopFood then ah.stopFood()end if
a1 and ah.resetUtilities then ah.resetUtilities()elseif ah.cleanup then ah.
cleanup()end aq()if y then y.cleanup()y=nil end if z then z.cleanup()z=nil end
if v then v.cleanup()v=nil end end local function a1()return aZ.Parent==j end
local a2=aN(aZ,'Safe area')a2.Size=UDim2.fromScale(1,1)local a3=aL(aN(a2,
'Glass hub',Color3.new(1,1,1)),26,ai.border)a3.Active=true a3.Visible=false a3.
ClipsDescendants=true a3.AnchorPoint=Vector2.new(0.5,0.5)a3.Position=UDim2.
fromScale(0.5,0.5)aM(a3,ai.panel,ai.deep,55)local a4=type(ax.window)=='table'and
ax.window or{}local a5=Vector2.new(at(a4.x)and math.clamp(a4.x,-10000,10000)or 0
,at(a4.y)and math.clamp(a4.y,-10000,10000)or 0)local a6,a7,a8 local function a9(
ba)local bb=a2.AbsoluteSize local bc=6 local bd=math.max(0,(bb.X-a3.Size.X.
Offset)*0.5-bc)local be=math.max(0,(bb.Y-a3.Size.Y.Offset)*0.5-bc)a5=Vector2.
new(math.clamp(ba.X,-bd,bd),math.clamp(ba.Y,-be,be))a3.Position=UDim2.new(0.5,a5
.X,0.5,a5.Y)end local ba=aN(a3,'Header')ba.ZIndex=2 local bb=aN(ba,
'Window drag area')bb.Active=true local bc=aL(aJ('TextButton',a3,{Name=
'Dismiss navigation',Text='',AutoButtonColor=false,Selectable=false,
BackgroundColor3=ag('#080910'),BackgroundTransparency=0.42,BorderSizePixel=0,
Size=UDim2.fromScale(1,1),ZIndex=3,Visible=false}),20)local bd=aL(aN(a3,
'Sidebar',ai.sidebar),20)bd.ZIndex=4 bd.Active=true local be=aN(bd,
'Square inner edge',ai.sidebar)be.Position=UDim2.fromOffset(20,0)be.Size=UDim2.
new(1,-20,1,0)local bf=aY(bd,'Navigation')bf.ScrollBarThickness=2 bf.
AutomaticCanvasSize=Enum.AutomaticSize.None local bg=aY(a3,'Page content')local
bh=aJ('Frame',a3,{Name='Page transition',BackgroundTransparency=1,
BorderSizePixel=0})bg.Parent=bh local bi=aJ('UIScale',a3,{Scale=1})local bj=aL(
aO(bd,'Z',22,Enum.Font.GothamBold,ag('#181B3B')),10)bj.BackgroundTransparency=0
bj.BackgroundColor3=Color3.new(1,1,1)bj.TextXAlignment=Enum.TextXAlignment.
Center aM(bj,ag('#FFD0B5'),ag('#BAA5F5'),45)local bk=aO(bd,'Zeroh Script Hub',14
,Enum.Font.GothamBold)local bl=aO(bb,'Game library',24,Enum.Font.GothamBold)
local bm=aN(a3,'Header divider',ai.border)bm.ZIndex=2 local bn=aN(bd,
'Navigation divider',ai.border)local bo=aN(a3,'Dialog layer',ag('#080B16'))bo.
Size=UDim2.fromScale(1,1)bo.ZIndex=5 bo.BackgroundTransparency=0.26 bo.Active=
true bo.Visible=false local function bp()bo.Visible=false bo:ClearAllChildren()
end local function bq(br,bs,bt,bu)bp()local B=aL(aY(bo,'Dialog'),14,ai.border)B.
BackgroundTransparency=0 B.BackgroundColor3=ai.surface B.AnchorPoint=Vector2.
new(0.5,0.5)B.Position=UDim2.fromScale(0.5,0.5)local C=bu and bu.link local D=bu
and bu.action local E=bu and bu.secondaryAction local F=math.min(376,a3.
AbsoluteSize.X-24)local G=(C or D)and F<260 local H=G and 260 or((C or D)and 218
or(bt and 216 or 176))if E then H+=56 end B.Size=UDim2.fromOffset(F,math.min(H,
a3.AbsoluteSize.Y-24))aX(B,16)aW(B,12)local I=aO(B,br,19,Enum.Font.GothamBold)I.
Size=UDim2.new(1,0,0,24)if bt then local J=aO(B,bt,13,Enum.Font.GothamMedium,ai.
accent)J.Size=UDim2.new(1,0,0,18)J.LayoutOrder=1 end local J=aO(B,bs,14,Enum.
Font.GothamMedium,ai.muted)J.Size=UDim2.new(1,0,0,20)J.AutomaticSize=Enum.
AutomaticSize.Y J.TextWrapped=true J.TextTruncate=Enum.TextTruncate.None J.
LayoutOrder=2 local K=aN(B,'Dialog actions')K.Size=UDim2.new(1,0,0,G and 96 or
44)K.LayoutOrder=4 local L if C then local M=aL(aJ('TextBox',B,{Name=
'Channel URL',Text=C,TextEditable=false,ClearTextOnFocus=false,TextXAlignment=
Enum.TextXAlignment.Left,TextSize=13,FontFace=Font.fromEnum(Enum.Font.
GothamMedium),TextColor3=ai.ink,BackgroundColor3=ai.deep,Size=UDim2.new(1,0,0,42
),LayoutOrder=3}),8,ai.border)aJ('UIPadding',M,{PaddingLeft=UDim.new(0,9),
PaddingRight=UDim.new(0,9)})L=aP(K,'Select link','Select link',function()M:
CaptureFocus()M.CursorPosition=#C+1 M.SelectionStart=1 end,true)elseif D then L=
aP(K,D.label,D.label,function()D.activate(L,J)end,true)end if L then L.Size=
UDim2.new(1,G and 0 or-74,0,44)L.TextSize=12 end local M=aP(K,'Close dialog',bu
and bu.cancelLabel or'Close',bp,not L)M.Size=L and not G and UDim2.fromOffset(66
,44)or UDim2.new(1,0,0,44)M.AnchorPoint=Vector2.new(1,0)M.Position=UDim2.new(1,0
,0,G and 52 or 0)if E then local N N=aP(B,E.label,E.label,function()E.activate(N
,J)end)N.Size=UDim2.new(1,0,0,44)N.LayoutOrder=5 end bo.Visible=true if c.
PreferredInput==Enum.PreferredInput.Gamepad then d.SelectedObject=L or M end end
local br local bs local bt local bu local B local C=false local function D(E)
return{label='Teleport to game',activate=function(F,G)if C then return end C=
true F.Text='Opening Roblox...'local H=pcall(function()g:Teleport(E.placeId,i)
end)C=false if a1()and F:IsDescendantOf(aZ)then F.Text='Teleport to game'if not
H then G.Text="Roblox couldn't open the join prompt. Try again."G.TextColor3=ai.
accent end end end}end local function E(F)local G=u(F)local H=F.genre..' / '..
aU(F.visits)if F~=ab then bq('Teleport to '..F.name..'?',
'Leave this experience and join '..F.name..'?',H..' / '..G,{action=D(F),
cancelLabel='Cancel'})return end local I=ah.canLaunch and ah.canLaunch(F)bq(F.
name,I and'Your game controls open in this ZeroH workspace.'or(G=='Supported'and
'Saved-script match. No bundled launcher is available.'or
'No game-specific script is available yet.'),H..' / '..G,I and{action={label=
'Open game controls',activate=function()ah.launchGame(F,false)end}}or nil)end
local F='https://www.youtube.com/@zeroh.scripts'local G=
'rbxasset://textures/ui/LuaApp/ExternalSite/youtube.png'local H=aP(bf,
'YouTube channel','',function()bq('Zeroh Scripts on YouTube',
'Copy the link and open it in your browser.',nil,{link=F})end,false,true)local I
=aR(aN(H,'YouTube icon'),11,11,22,22)local J=aL(aR(aN(I,'Play fallback',ag(
'#FF0033')),0,3,22,16),5)aT(J,'play',1,-2,ag('#FFFFFF'))aJ('ImageLabel',I,{Name=
'YouTube logo',Image=G,BackgroundTransparency=1,Size=UDim2.fromScale(1,1),
ScaleType=Enum.ScaleType.Fit})aR(aO(H,'YouTube',13,nil,ai.ink),42,0,105,44)local
K local L=aP(ba,'Hide hub','',function()K(false)end)aT(L,'hide',12,12)local M=
aP(a2,'Open hub','Open Zeroh Hub',function()K(true)end,true)M.AnchorPoint=
Vector2.new(1,0)M.Position=UDim2.new(1,-12,0,10)M.Size=UDim2.fromOffset(138,44)M
.Visible=false local N local O local P=false local Q=false local R={}local S
local function T(U)local V=Q Q=P and U bc.Visible=Q bd.Visible=not P or Q if V~=
Q and c.PreferredInput==Enum.PreferredInput.Gamepad then d.SelectedObject=Q and
R[aj.page]or(P and S or R[aj.page])end end S=aP(ba,'Open navigation','',function
()bf.CanvasPosition=Vector2.zero T(true)end)aT(S,'menu',12,12)local U=aP(bd,
'Close navigation','',function()T(false)end,false,true)aT(U,'back',12,12)bc.
Activated:Connect(function()T(false)end)local V={{'Game library','library',
'Library'},{'Game controls','sliders','Game tools'},{'Startup','sliders',
'Startup'},{'Universal scripts','key','Universal'},{'More','menu','More'}}local
W=aO(bf,'BROWSE',10,Enum.Font.GothamBold,ai.muted)local X=aO(bf,'TOOLS',10,Enum.
Font.GothamBold,ai.muted)local Y=aO(bd,'Right Shift to hide',11,nil,ai.muted)for
Z,_ in ipairs(V)do local bv=_[1]local bw=aP(bf,bv,'',function()T(false)if bv==
'More'then ah.openMore()return end if bv=='Game controls'then if ab and ah.
canLaunch(ab)then ah.navigate(ab.universeId==10776692342 and'Snipe For Animals'
or ab.universeId==10770730129 and'Ragdoll Soccer'or ab.universeId==10773229738
and'Basketball Duels'or ab==o and'Mining tools'or'Throw Food For Animals')else
bq('Game tools','This experience does not have a bundled game script yet.')end
return end if aj.page==bv then return end aj.page=bv O=nil N(true)end,false,true
)R[bv]=bw local bx=aL(aN(bw,'Selection',ai.selected),9)bx.Size=UDim2.fromScale(1
,1)bx.BackgroundTransparency=0.12 aL(aR(aN(bx,'Accent',ai.accent),24,50,40,2),1)
aT(bw,_[2],34,7,ai.muted)aR(aO(bw,_[3],11,Enum.Font.GothamMedium),4,29,84,18)end
local function bv()a3.BackgroundTransparency=0 end local function bw(bx,Z,_,by)
local bz=aN(bx,Z)bz.Size=UDim2.new(1,0,0,_)bz.LayoutOrder=by return bz end bj.
Parent=ba bk.Parent=ba bk.Text='ZEROH'bk.Font=Enum.Font.GothamBold aJ(
'ImageLabel',bj,{Name='ZH logo',Image=a:Logo(),Size=UDim2.fromScale(1,1),
BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit})ah.themeButton=aP(ba,
'Choose theme',aj.themeName,function()ah.openThemes()end)ah.themeButton.TextSize
=11 function ah.navigate(bx)bp()aj.page=bx O=nil N(true)end function ah.sheet(bx
,by)bp()local bz=aL(aY(bo,bx),20,ai.border)bz.BackgroundColor3=ai.surface bz.
BackgroundTransparency=0 bz.AnchorPoint=Vector2.new(0.5,0.5)bz.Position=UDim2.
fromScale(0.5,0.5)bz.Size=UDim2.fromOffset(math.min(360,a3.AbsoluteSize.X-24),
math.min(100+#by*54,a3.AbsoluteSize.Y-28))aX(bz,18)aW(bz,10)local Z=aO(bz,bx,20,
Enum.Font.GothamBold)Z.Size=UDim2.new(1,0,0,32)for _,bA in ipairs(by)do local bB
=aP(bz,bA.name,bA.name,bA.action)bB.Size=UDim2.new(1,0,0,44)bB.LayoutOrder=_ end
local bA=aP(bz,'Close menu','Close',bp)bA.Size=UDim2.new(1,0,0,40)bA.LayoutOrder
=#by+1 bo.Visible=true end function ah.openThemes()local bx={}for by,bz in
ipairs({'Vice Sunset','Aurora','Green','Black'})do table.insert(bx,{name=bz,
action=function()aj.themeName=bz for bA,bB in pairs(ah.palettes[bz])do ai[bA]=
ag(bB)end bp()N(false)aq()end})end ah.sheet('Choose your theme',bx)end function
ah.openMore()ah.sheet('More in ZeroH',{{name='Settings',action=function()ah.
navigate('Settings')end},{name='Favorites',action=function()ah.navigate(
'Favorites')end},{name='Overview',action=function()ah.navigate('Overview')end},{
name='Draft editor',action=function()ah.navigate('Editor')end},{name=
'Session tools',action=function()ah.navigate('Session tools')end},{name=
'YouTube channel',action=function()bq('Zeroh Scripts','Copy the channel link.',
nil,{link=F})end}})end function ah.canLaunch(bx)return bx and(A[bx.universeId]~=
nil or bx.id=='10766972131'or bx==o)end function ah.unloadedPage(bx,by,bz)local
bA=aL(bw(bx,'Script unloaded',130,1),14,ai.border)bA.BackgroundColor3=ai.surface
aR(aO(bA,bz..' is unloaded',18,Enum.Font.GothamBold),16,16,by-32,26)aR(aO(bA,
'Choose Execute in the library to start a new session.',12,nil,ai.muted),16,46,
by-32,24)aR(aP(bA,'Back to library','Library',function()ah.navigate(
'Game library')end),16,82,100,34)end function ah.launchGame(bx,by)if bx.
universeId==10776692342 then return bt(by)end if bx.universeId==10770730129 then
return bu(by)end if bx.universeId==10773229738 then return B(by)end if bx.id==
'10766972131'then bs()elseif bx==o then br()else error(
'No bundled launcher for this experience')end K(true,true)end function ah.
activeTab()if aj.page=='Startup'then return'Startup'end if aj.page==
'Game library'or aj.page=='Favorites'or aj.page=='Overview'then return
'Game library'end if aj.page=='Universal scripts'or aj.page=='Universal'or aj.
page=='Session tools'then return'Universal scripts'end if aj.page=='Settings'or
aj.page=='Editor'then return'More'end return'Game controls'end function ah.
heading(bx,by)local bz=bw(bx,'Dock page heading',44,0)local bA=aO(bz,aj.page==
'Game library'and'YOUR NEXT SESSION'or'GAME CONTROLS',10,Enum.Font.GothamBold,ai
.accent)aR(bA,0,0,by,16)local bB=aO(bz,aj.page=='Game library'and'Library'or aj.
page,by<450 and 23 or 28,Enum.Font.GothamBold)aR(bB,0,16,by,30)end function ah.
recolor()a3.BackgroundColor3=Color3.new(1,1,1)local bx=a3:FindFirstChildOfClass(
'UIGradient')if bx then bx.Color=ColorSequence.new(ai.panel,ai.deep)bx.Rotation=
35 end local by=a3:FindFirstChildOfClass('UIStroke')if by then by.Color=ai.
border end bd.BackgroundColor3=ai.surface local bz=bd:FindFirstChildOfClass(
'UIStroke')if bz then bz.Color=ai.border end bj.BackgroundColor3=ai.accent bj.
TextColor3=ai.deep local bA=bj:FindFirstChildOfClass('UIGradient')if bA then bA.
Enabled=false end bk.TextColor3=ai.ink bm.BackgroundColor3=ai.border ah.
themeButton.Text=aj.themeName ah.themeButton.BackgroundColor3=ai.surface ah.
themeButton.TextColor3=ai.ink local bB=ah.themeButton:FindFirstChildOfClass(
'UIStroke')if bB then bB.Color=ai.border end bg.ScrollBarImageColor3=ai.accent
aZ:SetAttribute('Layout','Studio')aZ:SetAttribute('Theme',aj.themeName)end ah.
scriptEntries={{id='infinite-yield',name='Infinite Yield',description=
'Command console from the official EdgeIY project.',kind='Community / v6.5',icon
='editor'},{id='movement',name='ZeroH Movement Tools',description=
'Walk speed, jump power and infinite jump controls.',kind='Built in',icon=
'sliders'},{id='anti-idle',name='ZeroH Anti-idle',description=
'Toggle idle prevention for this session.',kind='Built in',icon='key'},{id=
'session',name='ZeroH Session Tools',description=
'Camera FOV, place link, rejoin and respawn.',kind='Built in',icon='settings'}}
function ah.humanoid()return i.Character and i.Character:FindFirstChildOfClass(
'Humanoid')end function ah.applyMovement(bx,by)local bz=ah.humanoid()assert(bz,
'Wait for your character to spawn.')ah.originalHumanoids=ah.originalHumanoids or
{}if not ah.originalHumanoids[bz]then ah.originalHumanoids[bz]={walk=bz.
WalkSpeed,jump=bz.JumpPower,height=bz.JumpHeight}end if bx=='walkSpeed'then bz.
WalkSpeed=by elseif bz.UseJumpPower then bz.JumpPower=by else bz.JumpHeight=by*
by/(2*workspace.Gravity)end end function ah.antiIdle(bx)ah.utilities.antiIdle=bx
if ah.idleConnection then ah.idleConnection:Disconnect()ah.idleConnection=nil
end if bx then ah.idleConnection=i.Idled:Connect(function()local by=game:
GetService('VirtualUser')pcall(function()by:CaptureController()by:Button2Down(
Vector2.zero,workspace.CurrentCamera.CFrame)task.wait(0.1)by:Button2Up(Vector2.
zero,workspace.CurrentCamera.CFrame)end)end)end end function ah.cleanup()if ah.
cleaned then return end ah.cleaned=true if ah.idleConnection then ah.
idleConnection:Disconnect()end for bx,by in ipairs(ah.connections)do by:
Disconnect()end for bx,by in pairs(ah.originalHumanoids or{})do if bx.Parent
then bx.WalkSpeed=by.walk bx.JumpPower=by.jump bx.JumpHeight=by.height end end
if ah.originalCamera and ah.originalCamera.Parent then ah.originalCamera.
FieldOfView=ah.originalFov end end function ah.resetUtilities()ah.utilities.
antiIdle=false ah.utilities.infiniteJump=false if ah.idleConnection then ah.
idleConnection:Disconnect()ah.idleConnection=nil end for bx,by in pairs(ah.
originalHumanoids or{})do if bx.Parent then bx.WalkSpeed=by.walk bx.JumpPower=by
.jump bx.JumpHeight=by.height end end if ah.originalCamera and ah.originalCamera
.Parent then ah.originalCamera.FieldOfView=ah.originalFov end end table.insert(
ah.connections,c.JumpRequest:Connect(function()local bx=ah.humanoid()if ah.
utilities.infiniteJump and bx then bx:ChangeState(Enum.HumanoidStateType.Jumping
)end end))function ah.launchUniversal(bx,by)if not a:Guard()then return end if
ah.universalStatus[bx.id]=='Loading'then return end ah.universalStatus[bx.id]=
'Loading'by.Text='Loading...'task.spawn(function()local bz,bA=pcall(function()if
bx.id=='infinite-yield'then local bz=game:HttpGet(
[[https://raw.githubusercontent.com/EdgeIY/infiniteyield/1ae716151b1e79c0314a5b24de3c212ede253f73/source]]
,true)local bA,bB=loadstring(bz)assert(bA,bB)assert(a:IsAllowed(),
'Validate your ZeroH key before execution.')bA()elseif bx.id=='movement'then aj.
page='Universal'elseif bx.id=='session'then aj.page='Session tools'elseif bx.id
=='anti-idle'then ah.antiIdle(not ah.utilities.antiIdle)end end)if not a1()then
return end ah.universalStatus[bx.id]=bz and'Ready'or'Retry'if not bz then by.
Text='Retry'bq(bx.name,'Could not load this script.',tostring(bA))return end M.
Text='Open ZeroH Hub'M.Size=UDim2.fromOffset(150,44)bp()N(false)K(true,true)end)
end function ah.universalSection(bx,by,bz)local bA=bw(bx,
'Universal scripts section',0,bz)bA.AutomaticSize=Enum.AutomaticSize.Y aW(bA,12)
local bB=bw(bA,'Universal scripts heading',53,0)aR(aO(bB,'UNIVERSAL SCRIPTS',19,
Enum.Font.GothamBold),0,0,by,27)aR(aO(bB,
'Useful tools that work across experiences.',12,nil,ai.muted),0,31,by,20)for Z,_
in ipairs(ah.scriptEntries)do local bC=by<450 local bD=aL(bw(bA,_.name,bC and
146 or 104,Z),16,ai.border)bD.BackgroundColor3=ai.surface bD.
BackgroundTransparency=0 aT(bD,_.icon,16,18,ai.accent)local bE=aO(bD,_.name,14,
Enum.Font.GothamBold)bE.TextWrapped=true bE.TextTruncate=Enum.TextTruncate.None
aR(bE,48,10,by-160,bC and 44 or 26)local bF=aO(bD,_.description,12,nil,ai.muted)
bF.TextWrapped=true bF.TextTruncate=Enum.TextTruncate.None aR(bF,16,bC and 90 or
48,bC and by-32 or by-132,bC and 44 or 38)aR(aO(bD,_.kind,10,nil,ai.accent),bC
and 16 or 48,bC and 66 or 32,bC and by-32 or by-160,17)local bG bG=aP(bD,
'Execute '.._.name,ah.universalStatus[_.id]=='Retry'and'Retry'or'Execute',
function()ah.launchUniversal(_,bG)end,true)aR(bG,by-104,bC and 14 or 30,88,44)bD
:SetAttribute('ScriptId',_.id)end return bA end local function bx(by)local bz={}
local bA=string.lower(aj.query:match('^%s*(.-)%s*$'))for bB,bC in ipairs(m)do
local bD=by and aj.favorites[bC.id]or(not by and((bC==ab)or((aj.genre==
'All genres'or aj.genre==bC.genre)and string.find(string.lower(bC.name..' '..bC.
genre),bA,1,true)~=nil)))if bD then table.insert(bz,bC)end end table.sort(bz,
function(bB,bC)if bB==bC then return false end if bB==ab then return true end if
bC==ab then return false end if aj.sort=='Name A-Z'then return bB.name<bC.name
end if aj.sort=='Favorites first'and(aj.favorites[bB.id]==true)~=(aj.favorites[
bC.id]==true)then return aj.favorites[bB.id]==true end local bD,bE=bB.visits or-
1,bC.visits or-1 return bD==bE and bB.name<bC.name or bD>bE end)return bz end
local function by(bz,bA,bB,bC)bz:ClearAllChildren()aW(bz,12)local bD=bx(bC)local
bE=bw(bz,'Results heading',24,0)aR(aO(bE,('%d experiences / most plays'):format(
#bD),12,Enum.Font.GothamMedium,ai.muted),0,0,bA,24)if#bD==0 then local bF=bw(bz,
'Empty results',44,1)aR(aO(bF,'No matching experiences.',13,nil,ai.muted),0,0,bA
,40)return end local bF=bA<600 local bG=bD[1]==ab and bD[1]or nil local Z=bw(bz,
'Dock game browser',bF and 560 or 300,1)local _=bF and bA or math.floor(bA*0.33)
local bH=bG and not bF and _+24 or 0 local bI=bG and bF and 280 or 0 if bG then
local bJ=aL(aN(Z,bG.name,ai.surface),20,ai.border)aR(bJ,0,0,_,bF and 270 or 300)
bJ:SetAttribute('Rank',1)bJ:SetAttribute('CurrentGame',true)bJ:SetAttribute(
'SupportStatus',u(bG))bJ:SetAttribute('TotalPlays',bG.visits)aR(aO(bJ,
'CURRENT EXPERIENCE',10,Enum.Font.GothamBold,ai.accent),20,17,_-40,18)local bK=
aV(bJ,bG,20,48)bK.Size=UDim2.fromOffset(bF and 80 or 96,bF and 80 or 96)local bL
=bF and 135 or 148 local bM=aO(bJ,bG.name,bF and 17 or 18,Enum.Font.GothamBold)
bM.TextWrapped=true aR(bM,20,bL,_-40,bF and 36 or 38)aR(aO(bJ,aU(bG.visits),12,
nil,ai.muted),20,bL+(bF and 40 or 42),_-40,20)local bN=aO(bJ,u(bG)==
'Unsupported'and'Unsupported'or'Supported',11,Enum.Font.GothamMedium,ai.accent)
aR(bN,20,bF and 202 or 216,_-40,20)local bO=aP(bJ,'Execute script','Execute',
function()local bO,bP=pcall(ah.launchGame,bG,true)if not bO then bq('Game tools'
,'Could not load controls.',tostring(bP))end end,true)local bP=ah.canLaunch(bG)
bO.Active=bP bO.Interactable=bP bO.Selectable=bP bO.BackgroundColor3=bP and ai.
accent or ai.deep bO.TextColor3=bP and ai.deep or ai.muted bO.
BackgroundTransparency=0 aR(bO,20,bF and 229 or 248,_-40,38)end local bJ=aY(Z,
'Ranked games scroll')local bK=bA-bH aR(bJ,bH,bI,bK,bF and 280 or 300)bJ.Active=
true bJ.ScrollingEnabled=true bJ.ScrollBarThickness=4 bJ.ScrollBarImageColor3=ai
.accent aW(bJ,0)local bL=0 for bM,bN in ipairs(bD)do if bN~=bG then bL+=1 local
bO=bw(bJ,bN.name,70,bL)bO:SetAttribute('Rank',bL+(bG and 1 or 0))bO:
SetAttribute('CurrentGame',false)bO:SetAttribute('SupportStatus',u(bN))bO:
SetAttribute('TotalPlays',bN.visits)local bP=aJ('TextButton',bO,{Name='View '..
bN.name,Text='',BackgroundTransparency=1,Size=UDim2.fromScale(1,1)})bP.Activated
:Connect(function()E(bN)end)aR(aO(bP,string.format('%02d',bL),10,nil,ai.muted),0
,18,22,25)local bQ=aV(bP,bN,28,16)bQ.Size=UDim2.fromOffset(46,46)local bR=aO(bP,
bN.name,13,Enum.Font.GothamBold)aR(bR,88,13,bK-120,23)aR(aO(bP,aU(bN.visits),11,
nil,ai.muted),88,40,bK-120,17)local bS=aO(bP,u(bN)=='Unsupported'and
'Unsupported'or'Supported',10,nil,u(bN)=='Unsupported'and ai.muted or ai.accent)
aR(bS,88,58,bK-120,15)aR(aO(bP,'>',15,nil,ai.accent),bK-26,25,18,25)aR(aN(bO,
'Divider',ai.border),0,69,bK-8,1)end end if bL==0 then local bM=bw(bJ,
'No other matches',70,1)aR(aO(bM,'No other matching games.',13,nil,ai.muted),4,
12,bK-8,40)end end local function bz(bA,bB,bC)local bD=bB<310 and 34 or 22 local
bE=bw(bA,'Page description',bD,1)local bF=aO(bE,bC,13,nil,ai.muted)bF.
TextWrapped=true bF.TextTruncate=Enum.TextTruncate.None bF.TextYAlignment=Enum.
TextYAlignment.Top aR(bF,0,0,bB,bD)end local function bA(bB,bC,bD)local bE=bw(bB
,'Featured profile',bD and 96 or 110,2)bE.BackgroundColor3=Color3.new(1,1,1)bE.
BackgroundTransparency=0 bE.ClipsDescendants=true aL(bE,14,ag('#586A9F'))aM(bE,
ag('#28366C'),ag('#182443'),14)for bF=1,3 do local bG=aL(aN(bE,'Glass ring'),160
)aR(bG,bC-170+17*bF,-112+13*bF,252-22*bF,252-22*bF)aJ('UIStroke',bG,{Color=ai.
accent,Transparency=0.81})end aR(aO(bE,'POPULAR GAME PREVIEW',10,Enum.Font.
GothamBold,ai.accent),13,bD and 22 or 26,150,17)aR(aO(bE,m[1].name,bD and 17 or
25,Enum.Font.GothamBold),13,bD and 39 or 45,bC-129,32)aR(aP(bE,
'View featured profile','View profile',function()E(m[1])end,true),bC-107,bD and
26 or 33,94,44)end local function bB(bC,bD,bE,bF,bG,bH)local bI=O==bD local bJ=
aR(aP(bC,bD..' dropdown','',function()O=O~=bD and bD or nil N(false)end,bI),bF,
bG,bH,44)aR(aO(bJ,bE,13,nil,bI and ai.accent or ai.ink),10,0,bH-35,44)aT(bJ,bI
and'up'or'down',bH-27,12)return bJ end local function bC(bD,bE,bF,bG,bH,bI)local
bJ=bw(bD,bE,#bF*44+(#bF-1)*4+14,bI)bJ.BackgroundColor3=ai.selected bJ.
BackgroundTransparency=0 aL(bJ,11,ag('#52618A'))aX(bJ,7)aW(bJ,4)for bK,bL in
ipairs(bF)do local bM=bL==bG local bN=aP(bJ,bL,'',function()bH(bL)O=nil N(false)
end,bM)bN.Size=UDim2.new(1,0,0,44)bN.LayoutOrder=bK local bO=aO(bN,bL,13,nil,bM
and ai.accent or ai.ink)bO.Position=UDim2.fromOffset(10,0)bO.Size=UDim2.new(1,-
44,1,0)if bM then local bP=aT(bN,'check',0,12)bP.Position=UDim2.new(1,-28,0,12)
end end end local function bD(bE,bF,bG)bz(bE,bF,
[[Current experience first. Other games are ordered by total plays.]])local bH=
bw(bE,'Library shortcuts',0,2)bH.Visible=false aR(aP(bH,
'Jump to universal scripts','Universal scripts below',function()local bI=bg:
FindFirstChild('Universal scripts section')if bI then local bJ=bI.
AbsolutePosition.Y-bg.AbsolutePosition.Y+bg.CanvasPosition.Y aK(bg,0.3,{
CanvasPosition=Vector2.new(0,math.max(0,bJ-12))})end end),0,0,math.min(bF,220),
38)local bI=bF<550 local bJ=bw(bE,'Search and dropdowns',bI and 96 or 44,3)local
bK=bI and bF or bF-276 local bL=aL(aJ('TextBox',bJ,{Name='Search games',Text=aj.
query,PlaceholderText='Search experiences',PlaceholderColor3=ai.muted,TextColor3
=ai.ink,FontFace=Font.fromEnum(Enum.Font.GothamMedium),TextSize=14,
TextXAlignment=Enum.TextXAlignment.Left,ClearTextOnFocus=false,BackgroundColor3=
ai.deep,BorderSizePixel=0}),11,ai.border)aR(bL,0,0,bK,44)aJ('UIPadding',bL,{
PaddingLeft=UDim.new(0,33),PaddingRight=UDim.new(0,12)})aT(bJ,'search',8,12)
local bM=bI and math.floor((bF-8)/2)or 128 bB(bJ,'Genre',aj.genre,bI and 0 or bF
-264,bI and 52 or 0,bM)bB(bJ,'Sort',aj.sort,bI and bM+8 or bF-128,bI and 52 or 0
,bI and bF-bM-8 or 128)if O=='Genre'then bC(bE,'Genre options',ae,aj.genre,
function(bN)aj.genre=bN end,4)elseif O=='Sort'then bC(bE,'Sort options',{
'Most plays','Name A-Z','Favorites first'},aj.sort,function(bN)aj.sort=bN end,4)
end local bN=bw(bE,'Game profiles',0,5)bN.AutomaticSize=Enum.AutomaticSize.Y by(
bN,bF,bG,false)bL:GetPropertyChangedSignal('Text'):Connect(function()aj.query=bL
.Text by(bN,bF,bG,false)end)local bO=bw(bE,'Catalog metadata',30,6)aR(aO(bO,ah.
metadataStatus,11,nil,ai.muted),0,0,bF,24)ah.universalSection(bE,bF,8)end local 
function bE(bF,bG,bH,bI,bJ,bK)local bL=bw(bF,bI,87,bH)bL.BackgroundColor3=ai.
surface bL.BackgroundTransparency=0 local bM=bF:GetAttribute('GroupedTools')if
bM then bL.BackgroundTransparency=1 aR(aN(bL,'Row divider',ai.border),0,86,bG,1)
else aL(bL,12,ai.border)end local bN=aR(aO(bL,bI,13,Enum.Font.GothamBold),12,9,
bG-bK-36,28)local bO=aO(bL,bJ,12,nil,ai.muted)bO.TextWrapped=true bO.
TextTruncate=Enum.TextTruncate.None aR(bO,12,41,bG-bK-28,34)return bL,bN,bO end
function ah.groupControls(bF,bG)local bH=aL(bw(bF,'Grouped game controls',0,2),
16,ai.border)bH.BackgroundColor3=ai.surface bH.AutomaticSize=Enum.AutomaticSize.
Y bH:SetAttribute('GroupedTools',true)aX(bH,16)aW(bH,0)return bH,bG-32 end local 
function bF(bG,bH)bz(bG,bH,'Appearance, startup, and script safety')local bI=bE(
bG,bH,2,'Dock layout',
[[Opaque surfaces keep the game from washing out the interface.]],127)aR(aP(bI,
'Choose palette',aj.themeName,ah.openThemes),bH-139,9,127,44)if O=='Appearance'
then bC(bG,'Appearance options',{'Glass','Solid'},aj.appearance,function(bJ)aj.
appearance=bJ bv()end,3)end local bJ=bE(bG,bH,4,'Reopen to',
'Choose the page to show when you reopen the hub.',127)bB(bJ,'Reopen',aj.reopen,
bH-139,9,127)if O=='Reopen'then bC(bG,'Reopen options',{'Last page',
'Game library','Overview'},aj.reopen,function(bK)aj.reopen=bK end,5)end bE(bG,bH
,6,'Settings autosave',ao,0)bE(bG,bH,7,'Script sources',
[[Built-in ZeroH tools and optional Infinite Yield from EdgeIY.]],0)local bK=bE(
bG,bH,8,'Interface theme','Applies to the dock, library and all game tools.',127
)aR(aP(bK,'Theme settings',aj.themeName,ah.openThemes),bH-139,9,127,44)end local 
function bG(bH,bI)bz(bH,bI,'Movement controls apply only when you change them.')
local bJ={{name='Walk Speed',key='walkSpeed',values={'8','16','24','32'},
description='Apply a local walking speed preset.'},{name='Jump Power',key=
'jumpPower',values={'25','50','75','100'},description=
'Apply a local jump preset.'}}for bK,bL in ipairs(bJ)do local bM=bE(bH,bI,bK*2,
bL.name,bL.description,100)bB(bM,bL.name,aj.universal[bL.key],bI-112,9,100)if O
==bL.name then bC(bH,bL.name..' options',bL.values,aj.universal[bL.key],function
(bN)local bO,bP=pcall(ah.applyMovement,bL.key,tonumber(bN))if bO then aj.
universal[bL.key]=bN else bq('Movement tools','Could not apply this value.',
tostring(bP))end end,bK*2+1)end end for bK,bL in ipairs({{key='infiniteJump',
name='Infinite Jump',description='Allow another jump whenever jump is pressed.'}
,{key='antiIdle',name='Anti-idle',description=
'Idle prevention remains off until enabled.'}})do local bM=bE(bH,bI,10+bK,bL.
name,bL.description,88)aR(aP(bM,bL.name..' toggle',ah.utilities[bL.key]and'On'or
'Off',function()if bL.key=='antiIdle'then ah.antiIdle(not ah.utilities.antiIdle)
else ah.utilities[bL.key]=not ah.utilities[bL.key]end N(false)end,ah.utilities[
bL.key]),bI-100,9,88,44)end local bK=bw(bH,'Reset movement',44,15)aR(aP(bK,
'Reset movement defaults','Reset movement defaults',function()local bL=ah.
humanoid()local bM=bL and ah.originalHumanoids and ah.originalHumanoids[bL]if bL
and bM then bL.WalkSpeed=bM.walk bL.JumpPower=bM.jump bL.JumpHeight=bM.height
end ah.utilities.infiniteJump=false N(false)end),0,0,bI,44)end function ah.
sessionPage(bH,bI)bz(bH,bI,'Camera controls and actions for this session.')local
bJ=bE(bH,bI,2,'Camera FOV','Choose a camera field of view.',100)local bK=
workspace.CurrentCamera local bL=bK and tostring(math.floor(bK.FieldOfView+0.5))
or'70'bB(bJ,'Camera FOV',bL,bI-112,9,100)if O=='Camera FOV'then bC(bH,
'Camera FOV options',{'60','70','80','90','100','110'},bL,function(bM)local bN=
workspace.CurrentCamera if bN then if not ah.originalCamera then ah.
originalCamera=bN ah.originalFov=bN.FieldOfView end bN.FieldOfView=tonumber(bM)
end end,3)end local function bM(bN,bO,bP)local bQ=bw(bH,bO,44,bN)aR(aP(bQ,bO,bO,
bP),0,0,bI,44)end bM(4,'Current game link',function()bq('Current experience',
'Select and copy the Roblox game link.',nil,{link=
'https://www.roblox.com/games/'..tostring(game.PlaceId)})end)bM(5,
'Rejoin experience',function()bq('Rejoin this experience?',
'This will leave your current server.',nil,{cancelLabel='Cancel',action={label=
'Rejoin',activate=function()g:Teleport(game.PlaceId,i)end}})end)bM(6,
'Respawn character',function()bq('Respawn your character?',
'Your current character will reset.',nil,{cancelLabel='Cancel',action={label=
'Respawn',activate=function()local bN=ah.humanoid()if bN then bN.Health=0 end
bp()end}})end)bM(7,'Reset camera FOV',function()if ah.originalCamera and ah.
originalCamera.Parent then ah.originalCamera.FieldOfView=ah.originalFov end N(
false)end)end bt=function(bH)if not a:Guard()then return end if not y or not y.
active then y=A[10776692342](az)end if not a:IsAllowed()then y.cleanup()y=nil
return end bp()aj.page='Snipe For Animals'O=nil aZ:SetAttribute(
'AnimalSniperLoaded',true)N(true)K(true,true)return y end local function bH(bI,
bJ)bz(bI,bJ,'Training and sniping alternate when both are enabled.')local bK=y
and y.active if not bK then ah.unloadedPage(bI,bJ,'Snipe For Animals')return end
bI,bJ=ah.groupControls(bI,bJ)local bL=bE(bI,bJ,1,'Snipe For Animals',y.status,
100)local bM=aP(bL,'Unload Animal Sniper','Unload',function()aq()y.cleanup()y=
nil aZ:SetAttribute('AnimalSniperLoaded',false)N(false)end,true)aR(bM,bJ-112,9,
100,44)for bN,bO in ipairs({{'autoTrain','Auto train',
'Enter your own dummy station and resume after respawns.'},{'autoBoost',
'Auto 2x click',
[[Click each training bonus target through its real button callback.]]},{
'autoSnipe','Auto snipe',
[[Use normal shots and pause for manual input and catch scenes.]]},{'autoEquip',
'Auto equip best pets',"Use the game's Equip Best action after a catch."},{
'autoSell','Auto sell unequipped',
[[Accept the server's Equip Best selection and sell unprotected unequipped pets.]]
},{'autoEquipGun','Auto equip best gun',
'Equip the strongest owned cash-shop gun.'},{'autoBuyDummy',
'Auto buy training dummy','Buy the next affordable dummy upgrade with cash.'},{
'autoBuyGun','Auto buy best gun','Buy the best affordable cash-shop gun.'},{
'autoBuySlots','Auto buy equip slots',
'Upgrade your farm to increase animal capacity.'},{'showHUD','Automation HUD',
'Show activity and target information.'},{'fastCatches','Fast catch scenes',
[[Use native skip and continue callbacks, with focused-key fallback.]]},{
'fpsBoost','FPS boost',
[[Reduce shadows and visual effects. Restore them on disable or unload.]]},{
'disable3D','Disable 3D rendering',
[[Hide the 3D scene while farming. UI stays available. Restore on unload.]]},{
'autoRewards','Auto claim daily rewards',
[[Claim completed bounty rewards in order and confirm the server result.]]},{
'sessionStats','Session statistics',
[[Show confirmed catches, sales, training gains and catches per minute.]]}})do
local bP=bO[1]local bQ=bE(bI,bJ,bN+1,bO[2],bO[3],88)local bR=aP(bQ,bP..' toggle'
,az[bP]and'On'or'Off',function()az[bP]=not az[bP]N(false)end,az[bP])aR(bR,bJ-100
,9,88,44)end local bN={'Best reachable'}local bO=workspace:FindFirstChild(
'Stages')if game.GameId==10776692342 and bO then local bP=bO:GetChildren()table.
sort(bP,function(bQ,bR)return(bQ:GetAttribute('StageIndex')or 0)<(bR:
GetAttribute('StageIndex')or 0)end)for bQ,bR in ipairs(bP)do local bS=bR:
GetAttribute('StageName')if type(bS)=='string'then table.insert(bN,bS)end end
end for bP,bQ in ipairs({{'priority','Target priority',{'Income','Rarest',
'Uncaught species'},
[[Uncaught species fills the index, then falls back to base income.]]},{'zone',
'Target zone',bN,'Unavailable zones wait until your range reaches them.'},{
'upgradeOrder','Upgrade priority',{'Dummy first','Gun first','Slots first'},
'Purchases are serialized and confirmed before continuing.'}})do local bR,bS,Z=
bQ[1],bQ[2],bQ[3]local _=17+bP*2 local bT=bE(bI,bJ,_,bS,bQ[4],140)bB(bT,
'Animal '..bR,az[bR],bJ-152,9,140)if O=='Animal '..bR then bC(bI,'Animal '..bR..
' options',Z,az[bR],function(bU)az[bR]=bU end,_+1)end end for bP,bQ in ipairs({{
'trainSeconds','Training phase seconds',5,300},{'snipeSeconds',
'Sniping phase seconds',5,300},{'shotInterval','Shot interval',0.35,5},{
'minimumIncome','Minimum base income',0,1e30},{'reserve','Cash reserve',0,1e30}}
)do local bR=bQ[1]local bS=bE(bI,bJ,24+bP,bQ[2],'Saved automatically',110)local
bT=aL(aJ('TextBox',bS,{Name='Animal '..bR..' value',Text=tostring(az[bR]),
ClearTextOnFocus=false,Font=Enum.Font.GothamMedium,TextSize=13,TextColor3=ai.ink
,BackgroundColor3=ai.deep}),9,ai.border)aR(bT,bJ-122,9,110,44)bT.FocusLost:
Connect(function()local bU=tonumber(bT.Text)if at(bU)then az[bR]=math.clamp(bU,
bQ[3],bQ[4])end bT.Text=tostring(az[bR])end)end local bP=bE(bI,bJ,30,
'Session counters',
[[Reset displayed statistics without changing your inventory or settings.]],100)
local bQ=aP(bP,'Reset animal session statistics','Reset',function()if y and y.
active then y.resetStats()end end,false)aR(bQ,bJ-112,9,100,44)end bu=function(bI
)if not a:Guard()then return end if not z or not z.active then z=A[10770730129](
aA)end if not a:IsAllowed()then z.cleanup()z=nil return end bp()aj.page=
'Ragdoll Soccer'O=nil aZ:SetAttribute('SoccerLoaded',true)N(true)K(true,true)
return z end local function bI(bJ,bK)bz(bJ,bK,
'Camera-independent aiming with real flight prediction.')if not z or not z.
active then ah.unloadedPage(bJ,bK,'Ragdoll Soccer')return end local bL=z local
bM=ah.soccerSection or'Shooting'if aA.automatic and bM=='Trajectory'then bM=
'Shooting'ah.soccerSection=bM end local bN=bw(bJ,'Soccer categories',44,2)aR(aN(
bN,'Category divider',ai.border),0,42,bK,1)local bO=aA.automatic and{'Shooting',
'Dribbling','Defense','Keeper','Session'}or{'Shooting','Trajectory','Dribbling',
'Defense','Keeper','Session'}local bP=math.min(100,bK/#bO)for bQ,bR in ipairs(bO
)do local bS=aP(bN,'Soccer '..bR,bR,function()ah.soccerSection=bR N(true)end,
false,true)aR(bS,(bQ-1)*bP,0,bP-6,40)bS.TextColor3=bM==bR and ai.accent or ai.
muted if bM==bR then aR(aN(bN,'Selected category',ai.accent),(bQ-1)*bP,41,bP-8,2
)end end local bQ=bK>=550 local bR=bQ and 184 or bK local bS=bQ and bK-bR-16 or
bK local bT=bw(bJ,'Soccer workspace',bM=='Shooting'and 520 or 450,3)local bU=aL(
aN(bT,'Grouped game controls',ai.surface),16,ai.border)aR(bU,0,0,bS,bM==
'Shooting'and 516 or 400)local Z=8 local function _(bV,bW)local bX=aN(bU,bV)aR(
bX,16,Z,bS-32,82)Z+=82 aR(aO(bX,bV,13,Enum.Font.GothamBold),0,7,bS-124,24)local
bY=aO(bX,bW,11,nil,ai.muted)aR(bY,0,34,bS-122,40)bY.TextWrapped=true aR(aN(bX,
'Divider',ai.border),0,81,bS-32,1)return bX,bY end local function bV(bW,bX,bY)
local bZ=_(bX,bY)aR(aP(bZ,'Soccer '..bW,aA[bW]and'On'or'Off',function()aA[bW]=
not aA[bW]N(false)end,aA[bW]),bS-106,8,64,40)end local function bW(bX,bY,bZ,b_,
b0)local b1=_(bY,bZ)local b2=aL(aJ('TextBox',b1,{Name='Soccer '..bX,Text=
tostring(aA[bX]),ClearTextOnFocus=false,BackgroundColor3=ai.deep,TextColor3=ai.
accent,FontFace=Font.fromEnum(Enum.Font.GothamMedium),TextSize=12}),8,ai.border)
aR(b2,bS-116,10,76,32)b2.FocusLost:Connect(function()aA[bX]=math.clamp(tonumber(
b2.Text)or aA[bX],b_,b0)b2.Text=tostring(aA[bX])end)end if bM=='Shooting'then
bV('silentGoal','Best scoring shot',
[[Choose the goal path, height and curve automatically. Instant power inside your range.]]
)bV('showRange','Show shooting range',
[[A pitch marker shows where instant full power and silent aim are active.]])bW(
'shotRange','Shooting range',
"Active distance from the opponent's goal, in studs.",20,300)bV('autoTricks',
'Smart auto tricks',
[[Attempt native bicycles, volleys and headers only with a safe contact and goal path.]]
)local bX=_('Shot settings',aA.automatic and
[[Automatic: prefer high curves; use quicker or safer alternatives when needed.]]
or'Manual: tune height, curve and range in Trajectory.')aR(aP(bX,
'Soccer settings mode',aA.automatic and'Automatic'or'Manual',function()aA.
automatic=not aA.automatic N(false)end),bS-130,8,94,36)if not aA.automatic then
bV('precision','Consistent contact','Reduce native spread on assisted shots.')
bV('preferCurve','Prefer curved shots',
'Use a curve when its predicted path is comparably safe.')bV('avoidKeeper',
'Keeper-aware targets','Compare reachable targets against opponents.')end elseif
bM=='Trajectory'then bV('autoCurve','Automatic curves',
'Compare straight, left and right curve trajectories.')bW('curveStrength',
'Maximum curve','Spin limit for candidate trajectories.',0,70)bW('targetHeight',
'Target height','Percentage of goal height to aim at.',25,85)elseif bM==
'Dribbling'then bV('autoDribble','Smart auto dribble',
[[Evade approaching tackles into a clear lane. Let each move finish.]])bV(
'autoTricks','Smart auto tricks',
[[Automatic native finishes. Pauses during self-setup so you can choose your own trick.]]
)ah.soccerSetupButtons={}for bX,bY in ipairs({{'lob','selfLobKey',
'Soft self-lob','High and slow, close enough to run underneath.'},{'rainbow',
'rainbowKey','Rainbow flick','One native rainbow while moving with possession.'}
,{'chain','chainSetupKey','Chain setup',
[[Keep-ups follow your movement speed; stand still for vertical pops.]]}})do
local bZ=_(bY[3],bY[4])local b_=aP(bZ,'Soccer setup bind '..bY[1],aA[bY[2] ],
function()bL.captureKey(bY[1])end)aR(b_,bS-116,8,76,36)ah.soccerSetupButtons[bY[
1] ]={button=b_,field=bY[2]}end local bX=_('Chain style',
[[Mixed uses a rainbow in possession and light taps for a loose ball.]])aR(aP(bX
,'Soccer chain style',aA.chainSetupStyle,function()local bY={'Mixed','Lob',
'Rainbow'}aA.chainSetupStyle=bY[(table.find(bY,aA.chainSetupStyle)or 1)%#bY+1]N(
false)end),bS-116,8,76,36)local bY=_('Prepare the ball',
'Use a key above or start one setup here.')for bZ,b_ in ipairs({{'lob','Lob'},{
'rainbow','Rainbow'},{'chain','Chain'}})do local b0=aP(bY,'Run soccer setup '..
b_[1],b_[2],function()bL.setup(b_[1])end)aR(b0,8+(bZ-1)*(bS-48)/3,78,(bS-64)/3,
32)if b_[1]=='chain'then ah.soccerSetupChain=b0 end end bY.Size=UDim2.new(1,-32,
0,120)local bZ=bY:FindFirstChild('Divider')if bZ then bZ.Position=UDim2.
fromOffset(0,119)end Z+=38 _('Native skill combinations',
[[Z/C: side chop. X: cutback; sprinting X: knock-on. XX: rainbow.]])elseif bM==
'Keeper'then bV('autoKeeper','Smart auto goalkeeper',
[[Cover shooting angles and time native saves. Only active as goalkeeper.]])_(
'Manual control',
[[Movement input takes over positioning. Automatic saves stay ready.]])elseif bM
=='Defense'then bV('autoPoke','Smart auto poke',
[[Challenge reachable opponent possession. Prefer a poke to a risky slide.]])bV(
'autoSlide','Smart slide tackle',
[[Intercept aligned runs with a clear lane. Avoid tackles from behind.]])else
bV('cycleEnabled','Lobby shortcuts',
'Rejoin the same team as an outfield player or goalkeeper.')local bX=_(
'Rejoin as normal player',
'Same team, outfield role. Click to bind; Escape cancels.')ah.soccerBindButton=
aP(bX,'Soccer lobby bind',aA.cycleKey,function()bL.captureKey()end)aR(ah.
soccerBindButton,bS-116,8,76,36)local bY=_('Rejoin as goalkeeper',
'Keep the same team and request its goalkeeper slot.')ah.soccerGoalieBindButton=
aP(bY,'Soccer goalie bind',aA.goalieCycleKey,function()bL.captureKey('goalie')
end)aR(ah.soccerGoalieBindButton,bS-116,8,76,36)local bZ=_('Goalkeeper rejoin',
'The server must have a goalkeeper slot available.')aR(aP(bZ,'Run goalie cycle',
'Run',function()bL.cycleLobby(true)end),bS-116,8,76,36)local b_,b0=_(
'Lobby cycle',bL.cycleStatus)ah.soccerCycleStatus=b0 aR(aP(b_,'Run lobby cycle',
'Run',function()bL.cycleLobby()end),bS-116,8,76,36)end bU.Size=UDim2.fromOffset(
bS,Z+8)local bX=aL(aN(bT,'Shot inspector',ai.deep),16,ai.border)aR(bX,bQ and bS+
16 or 0,bQ and 0 or bU.Size.Y.Offset+16,bR,340)local bY=bM=='Defense'or bM==
'Keeper'or bM=='Dribbling'aR(aO(bX,bY and'Live feedback'or'Shot feedback',13,
Enum.Font.GothamBold),16,18,bR-32,24)aR(aO(bX,bY and'LIVE DECISIONS'or
'PREDICTED FLIGHT',9,Enum.Font.GothamBold,ai.accent),16,46,bR-32,18)local bZ=bM
=='Defense'and bL.defenseFeedback()or bM=='Dribbling'and bL.selfSetup.feedback()
or bM=='Keeper'and bL.autoplay.feedback(bM)or bL.feedback()ah.soccerFeedback=aR(
aO(bX,bZ,11,nil,ai.muted),16,84,bR-32,220)ah.soccerFeedback.TextWrapped=true ah.
soccerFeedback.TextYAlignment=Enum.TextYAlignment.Top bT.Size=UDim2.new(1,0,0,bQ
and math.max(bU.Size.Y.Offset,340)or bU.Size.Y.Offset+356)local b_=bw(bJ,
'Soccer actions',40,4)aR(aP(b_,'Unload Ragdoll Soccer','Unload',function()aq()bL
.cleanup()z=nil aZ:SetAttribute('SoccerLoaded',false)N(false)end),0,0,110,36)end
B=function(bJ)if not a:Guard()then return end assert(game.PlaceId==
134954408729617,'Join Basketball Duels to use these controls.')if not v or not v
.active then v=A[10773229738]()for bK,bL in pairs(aH)do v[bK]=bL end end bp()aj.
page='Basketball Duels'if not a:IsAllowed()then v.cleanup()v=nil return end O=
nil aZ:SetAttribute('BasketballLoaded',true)M.Text='Open Basketball Duels'M.Size
=UDim2.fromOffset(190,44)N(true)K(true,true)return v end local function bJ(bK,bL
)bz(bK,bL,'Basketball Duels / Connected to your ZeroH workspace')if not v or not
v.active then ah.unloadedPage(bK,bL,'Basketball Duels')return end local bM=v
local bN=3 local bO=bw(bK,'Basketball categories',44,2)aR(aN(bO,
'Category divider',ai.border),0,42,bL,1)for bP,bQ in ipairs({'Shooting',
'Handling','Defense','Session'})do local bR=ah.section==bQ local bS=aP(bO,
'Basketball '..bQ,bQ,function()ah.section=bQ N(true)end,false,true)aR(bS,(bP-1)*
86,0,82,40)bS.TextColor3=bR and ai.accent or ai.muted bS.TextSize=12 if bR then
aR(aN(bO,'Active category underline',ai.accent),(bP-1)*86,41,80,2)end end local
bP=bL>=550 and bM.showHUD local bQ=bP and 184 or bL local bR=bP and bL-bQ-16 or
bL local bS=bw(bK,'Basketball workspace',430,3)local bT=aL(aN(bS,
'Grouped game controls',ai.surface),16,ai.border)bT.Size=UDim2.fromOffset(bR,0)
bT.AutomaticSize=Enum.AutomaticSize.Y aX(bT,18)aW(bT,0)local bU=0 local function 
bV(bW,bX,bY)bU+=1 local bZ=bR-36 local b_=bw(bT,bW,78,bU)local b0=aO(b_,bW,13,
Enum.Font.GothamBold,ai.ink)aR(b0,0,10,bZ-bY-8,24)local b1=aO(b_,bX,11,nil,ai.
muted)aR(b1,0,37,bZ-8,28)b1.TextWrapped=true aR(aN(b_,'Control divider',ai.
border),0,76,bZ,1)return b_,bZ end local function bW()end local function bX(bY,
bZ,b_)local b0,b1=bV(bZ,b_,88)local b2=b1 local Z=bM[bY]local _=aP(b0,bZ..
' toggle','',function()bM[bY]=not bM[bY]N(false)end,false,true)aR(_,b2-64,6,44,
44)_:SetAttribute('ToggleState',Z)local b3=aL(aN(_,'Switch track',Z and ai.
accent or ai.border),12)aR(b3,3,10,38,24)local b4=aL(aN(b3,'Thumb',Z and ai.deep
or ai.ink),9)aR(b4,Z and 19 or 3,3,18,18)end local function bY(bZ,b_,b0,b1,b2,b3
,b4)local Z,_=bV(b_,b0,90)local b5=_ Z.Size=UDim2.fromOffset(b5,110)Z:
FindFirstChild('Control divider').Position=UDim2.fromOffset(0,108)local b6=aL(
aJ('TextBox',Z,{Name=bZ..' value',Text='',ClearTextOnFocus=false,
BackgroundColor3=ai.deep,TextColor3=ai.accent,Font=Enum.Font.GothamMedium,
TextSize=13}),9,ai.border)aR(b6,b5-68,8,68,30)local b7=aL(aN(Z,bZ..' rail',ai.
border),3)aR(b7,0,83,b5,4)local b8=aL(aN(b7,'Fill',ai.accent),3)local b9=aL(aN(
b7,'Thumb',ai.ink),7)b9.Size=UDim2.fromOffset(14,14)b9.AnchorPoint=Vector2.new(
0.5,0.5)local ca=aJ('TextButton',b7,{Name=bZ..' slider',Text='',
BackgroundTransparency=1,Size=UDim2.new(1,20,0,24),Position=UDim2.fromOffset(-10
,-10)})local function cb(cc)cc=math.clamp(math.floor((cc-b1)/b3+0.5)*b3+b1,b1,b2
)bM[bZ]=cc if bZ=='percentage'then bM.usePercentage=cc<100 end local cd=(cc-b1)/
(b2-b1)b8.Size=UDim2.fromScale(cd,1)b9.Position=UDim2.fromScale(cd,0.5)b6.Text=(
b3<1 and string.format('%.2f',cc)or tostring(cc))..b4 end cb(bM[bZ])b6.FocusLost
:Connect(function()cb(tonumber((b6.Text:gsub('[^%d%.%-]','')))or bM[bZ])end)
local cc local function cd(ce)if b7.AbsoluteSize.X>0 then cb(b1+(ce-b7.
AbsolutePosition.X)/b7.AbsoluteSize.X*(b2-b1))end end ca.InputBegan:Connect(
function(ce)if ce.UserInputType==Enum.UserInputType.MouseButton1 or ce.
UserInputType==Enum.UserInputType.Touch then cc=ce cd(ce.Position.X)end end)
table.insert(x,c.InputChanged:Connect(function(ce)if cc and(ce==cc or ce.
UserInputType==Enum.UserInputType.MouseMovement)then cd(ce.Position.X)end end))
table.insert(x,c.InputEnded:Connect(function(ce)if ce==cc or ce.UserInputType==
Enum.UserInputType.MouseButton1 then cc=nil end end))end if ah.section==
'Shooting'then bW('SHOOTING')bX('enabled','Auto Green',
'Hold shoot; release at the green target.')bY('percentage','Green Chance',
'Chance of assisting each shot.',0,100,1,'%')bX('preserveFakes',
'Preserve Pump Fakes','Quick taps under 160 ms stay manual.')bY('timingOffset',
'Release Adjustment','Negative values release earlier.',-100,100,5,' ms')end if
ah.section=='Handling'then bW('BALL HANDLING')bX('autoDribble','Auto Dribble',
'Repeat crossovers; pause for shots and manual actions.')bY('dribbleInterval',
'Dribble Interval','Time between automatic crossovers.',0.35,1.5,0.05,' s')end
if ah.section=='Defense'then bW('DEFENSE')bX('autoBlock','Auto Block',
'Block nearby shot gathers.')bX('autoSteal','Auto Steal',
'Attempt steals near the opposing ball handler.')bY('defenseRange',
'Defense Distance','Range for defensive assistance.',2,8,0.5,' ft')bY(
'stealInterval','Steal Interval','Minimum time between steal attempts.',0.75,2,
0.05,' s')end if ah.section=='Session'then bW('SESSION')bX('jumpersOnly',
'Jump Shots Only','Keep layups and dunks under manual control.')bX('showHUD',
'Shot Feedback','Show timing, contest and recent releases here.')end if bM.
showHUD then local bZ=aL(aN(bS,'Shot feedback',ai.deep),16,ai.border)aR(bZ,bP
and bR+16 or 0,bP and 0 or 440,bQ,350)aR(aO(bZ,'Shot feedback',13,Enum.Font.
GothamBold),16,18,bQ-32,24)aR(aO(bZ,'LATEST SHOT',9,Enum.Font.GothamBold,ai.
muted),16,44,bQ-32,18)ah.shotGrade=aR(aO(bZ,bM.lastResult and tostring(bM.
lastResult.grade)or'Waiting',26,Enum.Font.GothamBold,ai.accent),16,82,bQ-32,40)
for b_=1,7 do local b0=aL(aN(bZ,'Timing segment '..b_,(b_==4 or b_==5)and ai.
accent or ai.border),3)aR(b0,16+(b_-1)*((bQ-32)/7),151,(bQ-44)/7,(b_==4 or b_==5
)and 20 or 12)end w=aR(aO(bZ,bM.feedback(),11,nil,ai.muted),16,190,bQ-32,142)w.
TextYAlignment=Enum.TextYAlignment.Top w.TextWrapped=true w.TextTruncate=Enum.
TextTruncate.None end local function bZ()if not bS.Parent then return end local
b_=bT.AbsoluteSize.Y bS.Size=UDim2.new(1,0,0,math.max(b_,bM.showHUD and(bP and
350 or b_+366)or 0))local b0=bS:FindFirstChild('Shot feedback')if b0 and not bP
then b0.Position=UDim2.fromOffset(0,b_+16)end end table.insert(x,bT:
GetPropertyChangedSignal('AbsoluteSize'):Connect(bZ))task.defer(bZ)local b_
local b0=0 local function b1(b2,b3)if not b_ then bN+=1 b_=bw(bK,
'Basketball actions',40,bN)end local b4={['Reset Session Stats']='Reset stats',[
'Disable All Automation']='Disable all',['Unload Basketball Duels']='Unload'}
local b5=math.min(126,math.floor((bL-16)/3))aR(aP(b_,b2,b4[b2]or b2,b3),b0*(b5+8
),0,b5,36)b0+=1 end b1('Reset Session Stats',function()bM.resetStats()N(false)
end)b1('Disable All Automation',function()bM.disableAll()N(false)end)b1(
'Unload Basketball Duels',function()aq()bM.cleanup()v=nil aZ:SetAttribute(
'BasketballLoaded',false)M.Text='Open Zeroh Hub'M.Size=UDim2.fromOffset(138,44)
N(false)end)end local bK=0 local bL=f.Heartbeat:Connect(function(bL)bK+=bL if bK
<0.2 then return end bK=0 if z and z.active then if ah.soccerFeedback and ah.
soccerFeedback.Parent then local bM=ah.soccerSection ah.soccerFeedback.Text=bM==
'Defense'and z.defenseFeedback()or bM=='Dribbling'and z.selfSetup.feedback()or
bM=='Keeper'and z.autoplay.feedback(bM)or z.feedback()end if ah.soccerBindButton
and ah.soccerBindButton.Parent then ah.soccerBindButton.Text=z.binding=='team'
and'Press key...'or aA.cycleKey end if ah.soccerGoalieBindButton and ah.
soccerGoalieBindButton.Parent then ah.soccerGoalieBindButton.Text=z.binding==
'goalie'and'Press key...'or aA.goalieCycleKey end for bM,bN in pairs(ah.
soccerSetupButtons or{})do if bN.button.Parent then bN.button.Text=z.binding==bM
and'Press key...'or aA[bN.field]end end if ah.soccerSetupChain and ah.
soccerSetupChain.Parent then ah.soccerSetupChain.Text=z.selfSetup.chain and
'Stop'or'Chain'end if ah.soccerCycleStatus and ah.soccerCycleStatus.Parent then
ah.soccerCycleStatus.Text=z.cycleStatus end end if v and v.active and w and w.
Parent and a3.Visible then w.Text=v.feedback()if ah.shotGrade and ah.shotGrade.
Parent then ah.shotGrade.Text=v.lastResult and tostring(v.lastResult.grade)or
'Waiting'end end end)local bM={enabled={equip=false,pull=false,throw=false},
message='Ready',busy=false}au(bM.enabled,ax.food)local bN='Game library'local bO
=120219252362013 local function bP(bQ,...)if bQ~='Training_Stop'and not a:
IsAllowed()then return false,'Validate your ZeroH key.'end if game.PlaceId~=bO
then return false,'Join Throw Food For Animals first'end local bR=game:
GetService('ReplicatedStorage'):FindFirstChild('Remotes')local bS=bR and bR:
FindFirstChild(bQ)if not bS or not bS:IsA('RemoteFunction')then return false,bQ
..' unavailable'end local bT,bU=pcall(bS.InvokeServer,bS,...)if not bT then
return false,tostring(bU)end if bU==false then return false,bQ..' rejected'end
return true,tostring(bU)end function ah.stopFood()for bQ in pairs(bM.enabled)do
bM.enabled[bQ]=false end bP('Training_Stop')end local function bQ()local bR=
workspace:FindFirstChild('Plots')if not bR then return nil end for bS,bT in
ipairs(bR:GetChildren())do if bT:GetAttribute('OwnerUserId')==i.UserId then
return bT end end return nil end local function bR()local bS=bQ()return bS and
bS:FindFirstChild('PullUpStand',true)end local function bS()local bT=bR()local
bU=i.Character and i.Character:FindFirstChild('HumanoidRootPart')local bV=bT and
bT:FindFirstChild('Main',true)if not bU or not bV or not bV:IsA('BasePart')then
return false,'Bar or character unavailable'end bU.CFrame=bV.CFrame*CFrame.new(0,
0,-4)return true,'Moved to your pull-up bar'end local function bT(bU)if bU==
'equip'then return bP('Plot_EquipBest')end if bU=='pull'then local bV,bW=bS()if
not bV then return bV,bW end return bP('Training_Start')end if bU=='throw'then
return bP('Throw_Start')end return false,'Unknown action'end local bU={{
'Auto Equip Best','equip','Refresh your best animals every 10 seconds.'},{
'Auto Pull-Ups','pull','Go to your bar and request training.'},{
'Auto Throw Food','throw','Request a food throw every 5 seconds.'}}bs=function()
if not a:Guard()then return end bp()bN=aj.page aj.page='Throw Food Tools'O=nil
N(true)end local function bV(bW,bX)bz(bW,bX,
[[Controls for Throw Food For Animals. Server responses appear below.]])local bY
=bw(bW,'Game actions',44,2)local bZ=aP(bY,'Back from tools','Back',function()bM.
enabled.pull=false bM.enabled.throw=false bP('Training_Stop')aj.page=bN N(true)
end)aR(bZ,0,0,68,44)local b_=aP(bY,'Stop training','Stop training',function()bM.
enabled.pull=false local b_,b0=bP('Training_Stop')bM.message=b_ and
'Training stop accepted'or b0 N(false)end)aR(b_,76,0,math.max(130,bX-76),44)
local b0=bw(bW,'Live status',114,3)b0.BackgroundColor3=ai.surface b0.
BackgroundTransparency=0 aL(b0,12,ai.border)local b1=aO(b0,'',13,Enum.Font.
GothamMedium,ai.ink)b1.TextWrapped=true b1.TextYAlignment=Enum.TextYAlignment.
Top aR(b1,12,9,bX-24,96)local function b2()local b3=i:FindFirstChild(
'leaderstats')local b4=b3 and b3:FindFirstChild('Throw Power')local b5=bQ()b1.
Text=string.format('Throw power: %s / Plot: %s\nBar: %s\n%s',b4 and tostring(b4.
Value)or'?',b5 and b5.Name or'none',bR()and tostring(bR():GetAttribute(
'StandName')or'found')or'none',bM.message)end for b3,b4 in ipairs(bU)do local b5
,b6,b7=table.unpack(b4)local b8,b9=bE(bW,bX,b3+3,b5,b7,58)b9.TextWrapped=true
local ca local function cb()local cc=bM.enabled[b6]ca.Text=cc and'On'or'Off'ca.
BackgroundColor3=cc and ai.selected or ai.surface ca.TextColor3=cc and ai.accent
or ai.ink end ca=aP(b8,b5..' toggle','',function()if game.PlaceId~=bO then bM.
message='Join Throw Food For Animals first'b2()return end bM.enabled[b6]=not bM.
enabled[b6]if bM.enabled[b6]then local cc,cd=bT(b6)bM.message=cc and(b5..
' requested')or cd if not cc then bM.enabled[b6]=false end elseif b6=='pull'then
local cc,cd=bP('Training_Stop')bM.message=cc and'Training stopped'or cd end cb()
b2()end)aR(ca,bX-70,9,58,44)cb()end b2()task.spawn(function()local b3=0 while
a1()and b0:IsDescendantOf(bg)and not M.Visible do task.wait(1)if not b0:
IsDescendantOf(bg)then break end b3+=1 if b3%5==0 and bM.enabled.throw then
local b4,b5=bT('throw')bM.message=b4 and'Throw requested'or b5 if not b4 then bM
.enabled.throw=false end end if b3%10==0 and bM.enabled.equip then local b4,b5=
bT('equip')bM.message=b4 and'Equip requested'or b5 if not b4 then bM.enabled.
equip=false end end if b3%10==0 and bM.enabled.pull then local b4,b5=bT('pull')
bM.message=b4 and'Training requested'or b5 if not b4 then bM.enabled.pull=false
end end b2()end end)end local bW='Game library'local bX={ore='',threshold='',
balance='',cost=''}au(bX,ax.mining)br=function()if not a:Guard()then return end
bp()bW=aj.page aj.page='Mining tools'O=nil N(true)end local function bY(bZ,b_)
local b0=bw(bZ,'Game actions',44,1)local b1=aP(b0,'Back to games','Back',
function()aj.page=bW N(true)end)aR(b1,0,0,68,44)local b2=aP(b0,
'Roblox game link','Game link',function()bq(o.name,
'Copy the link and open it in your browser.',nil,{link=p})end)aR(b2,76,0,b_-76,
44)local b3=bw(bZ,'Join Eternal Mining Incremental',44,2)local b4=ab==o local b5
=aP(b3,'Teleport to game',b4 and'Already in this game'or'Teleport to game',
function()if not b4 then bq(o.name,'Open the Roblox join prompt.',nil,{action=D(
o)})end end,true)b5.Size=UDim2.fromScale(1,1)b5.Interactable=not b4 b5.
Selectable=not b4 local function b6(b7,b8,b9,ca,cb)aR(aO(b7,b9,12,Enum.Font.
GothamMedium),12,ca,b_-24,18)local cc=aL(aJ('TextBox',b7,{Name=b9,Text=bX[b8],
PlaceholderText='Enter a number',PlaceholderColor3=ai.muted,ClearTextOnFocus=
false,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=ai.ink,Font=Enum.Font.
GothamMedium,TextSize=14,BackgroundColor3=ai.deep}),8,ai.border)aJ('UIPadding',
cc,{PaddingLeft=UDim.new(0,9),PaddingRight=UDim.new(0,9)})aR(cc,12,ca+20,b_-24,
36)cc:GetPropertyChangedSignal('Text'):Connect(function()bX[b8]=cc.Text cb()end)
end local function b7(b8,b9)local ca=tonumber((bX[b8]:gsub(',','')))if ca and ca
>=0 and ca<math.huge and(not b9 or ca%1==0)then return ca end end local function 
b8(b9,ca)local cb=bw(bZ,b9,221,ca)cb.BackgroundColor3=ai.surface cb.
BackgroundTransparency=0 aL(cb,12,ai.border)aR(aO(cb,b9,15,Enum.Font.GothamBold,
ai.accent),12,8,b_-24,26)local cc=aO(cb,'',13,nil,ai.muted)cc.TextWrapped=true
cc.TextTruncate=Enum.TextTruncate.None aR(cc,12,167,b_-24,44)return cb,cc end
local b9,ca=b8('Ore tracker and sell reminder',3)local function cb()local cc=b7(
'ore',true)local cd=b7('threshold',true)local ce=cc and cd and cd>0 and cc>=cd
ca.TextColor3=ce and ai.accent or ai.muted if not cc or not cd or cd<=0 then ca.
Text=[[Enter your ore total and a positive sell threshold (whole numbers).]]
elseif ce then ca.Text=('Time to sell. %.12g / %.12g ore.'):format(cc,cd)else ca
.Text=('%.12g / %.12g ore. %.12g to go.'):format(cc,cd,cd-cc)end end b6(b9,'ore'
,'Ore held',38,cb)b6(b9,'threshold','Remind me at (ore)',103,cb)cb()local cc,cd=
b8('Upgrade calculator',4)local function ce()local Z=b7('balance')local _=b7(
'cost')if not Z or not _ then cd.Text=
'Enter the balance and upgrade cost in the same currency.'elseif Z>=_ then cd.
Text=('Affordable. %.12g left after buying.'):format(Z-_)else cd.Text=(
'You need %.12g more.'):format(_-Z)end end b6(cc,'balance','Current balance',38,
ce)b6(cc,'cost','Upgrade cost',103,ce)ce()end local function bZ(b_,b0)bz(b_,b0,
'Write and save Luau drafts for this session.')local b1=bw(b_,'Editor surface',
252,2)b1.BackgroundColor3=ai.deep b1.BackgroundTransparency=0 aL(b1,12,ai.border
)local b2=aO(b1,'Luau draft',12,Enum.Font.GothamBold,ai.accent)aR(b2,12,6,b0-24,
28)local b3=aY(b1,'Draft scroll')aR(b3,7,37,b0-14,207)aW(b3,0)aX(b3,6)local b4=
aJ('TextBox',b3,{Name='Draft text',BackgroundTransparency=1,Font=Enum.Font.Code,
TextSize=14,TextColor3=ai.ink,PlaceholderText='-- Write a Luau draft',
PlaceholderColor3=ai.muted,ClearTextOnFocus=false,MultiLine=true,TextWrapped=
true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.
Top,AutomaticSize=Enum.AutomaticSize.Y,Size=UDim2.new(1,0,0,194),Text=aj.draft.
text})b4:GetPropertyChangedSignal('Text'):Connect(function()aj.draft.text=b4.
Text end)local b5=bw(b_,'Draft actions',44,3)local b6=bw(b_,'Draft status',34,4)
local b7=aO(b6,aj.draft.saved and'Draft snapshot saved; changes autosave.'or
'Draft changes save automatically.',12,nil,ai.muted)b7.TextWrapped=true b7.
TextTruncate=Enum.TextTruncate.None aR(b7,0,0,b0,34)local b8=7 local b9=math.
floor((b0-b8*2)/3)local ca=aP(b5,'Save draft','Save draft',function()aj.draft.
saved=b4.Text b7.Text='Draft snapshot saved; changes autosave.'end,true)local cb
=aP(b5,'Restore draft','Restore',function()if aj.draft.saved==nil then b7.Text=
'Save a draft before restoring.'return end b4.Text=aj.draft.saved b7.Text=
'Saved draft restored.'end)local cc=aP(b5,'Select draft text','Select text',
function()if b4.Text==''then b7.Text='Enter some text to select.'return end b4:
CaptureFocus()b4.CursorPosition=#b4.Text+1 b4.SelectionStart=1 b7.Text=
"Text selected. Use your device's Copy command."end)for cd,ce in ipairs({ca,cb,
cc})do aR(ce,(b9+b8)*(cd-1),0,b9,44)ce.TextSize=b0<255 and 11 or 13 end end
local function b_(b0,b1,b2)bA(b0,b1,b2)local b3=aP(b0,'Browse games',
'Browse games',function()aj.page='Game library'N(true)end,true)b3.Size=UDim2.
fromOffset(132,44)b3.LayoutOrder=4 end local function b0(b1,b2,b3)local b4=bw(b1
,'Saved game profiles',0,1)b4.AutomaticSize=Enum.AutomaticSize.Y by(b4,b2,b3,
true)end local function b1(b2)local b3=aL(aN(b2,'Sunset city',Color3.new(1,1,1))
,17,ag('#945A84'))b3.ClipsDescendants=true local b4=aJ('UIGradient',b3,{Color=
ColorSequence.new({ColorSequenceKeypoint.new(0,ag('#21183D')),
ColorSequenceKeypoint.new(0.48,ag('#633B75')),ColorSequenceKeypoint.new(0.78,ag(
'#CD6F88')),ColorSequenceKeypoint.new(1,ag('#EE9F86'))}),Rotation=90})b4.Name=
'Sunset gradient'local function b5(b6,b7,b8,b9,ca,cb)local cc=aL(aN(b3,b6,ag(b7)
),999)cc.AnchorPoint=Vector2.new(0.5,0.5)cc.Position=UDim2.fromScale(b8,b9)cc.
Size=UDim2.new(ca,0,ca,0)cc.BackgroundTransparency=1-cb aJ(
'UIAspectRatioConstraint',cc,{AspectRatio=1})return cc end b5('Sun haze',
'#FFD2AA',0.73,0.51,0.49,0.12)local b6=b5('Sun','#FFFFFF',0.73,0.51,0.38,1)aM(b6
,ag('#FFDAA8'),ag('#EE8F8B'),90)for b7,b8 in ipairs({{0.12,0.34},{0.39,0.28},{
0.56,0.35},{0.82,0.2},{0.92,0.32}})do local b9=aN(b3,'Sky light',ag('#FFE4D1'))
b9.Position=UDim2.fromScale(b8[1],b8[2])b9.Size=UDim2.fromOffset(2,2)b9.
BackgroundTransparency=0.38 end local b7=aN(b3,'Waterfront',Color3.new(1,1,1))b7
.Position=UDim2.fromScale(0,0.73)b7.Size=UDim2.fromScale(1,0.28)aM(b7,ag(
'#442948'),ag('#211B37'),90)local b8=aN(b3,'Horizon',ag('#FFAC95'))b8.Position=
UDim2.fromScale(0,0.73)b8.Size=UDim2.new(1,0,0,1)b8.BackgroundTransparency=0.45
for b9,ca in ipairs({{0.02,0.07,0.13},{0.1,0.1,0.22},{0.21,0.07,0.16},{0.29,0.11
,0.29},{0.41,0.06,0.19},{0.48,0.12,0.13},{0.61,0.08,0.22},{0.7,0.1,0.29},{0.81,
0.07,0.17},{0.89,0.09,0.24}})do local cb,cc,cd=unpack(ca)local ce=aN(b3,
'Building '..b9,ag(b9%2==0 and'#31213D'or'#422A4C'))ce.Position=UDim2.fromScale(
cb,0.73-cd)ce.Size=UDim2.fromScale(cc,cd)if b9%2==0 then local Z=aN(ce,'Roof',ce
.BackgroundColor3)Z.Position=UDim2.fromScale(0.22,-0.13)Z.Size=UDim2.fromScale(
0.56,0.15)end for Z=1,3 do local _=aN(ce,'Window',ag('#E9A28A'))_.Position=UDim2
.fromScale(0.24+(Z%2)*0.31,Z*0.21)_.Size=UDim2.new(0.22,0,0,2)_.
BackgroundTransparency=0.38 end end for b9=1,5 do local ca=aN(b3,
'Light reflection',ag('#F69E94'))ca.AnchorPoint=Vector2.new(0.5,0)ca.Position=
UDim2.fromScale(0.73+(b9%2)*0.05,0.75+b9*0.032)ca.Size=UDim2.new(0.22-b9*0.025,0
,0,1)ca.BackgroundTransparency=0.55+b9*0.07 end local b9=aL(aO(b3,'Z',19,Enum.
Font.GothamBold,ag('#341C41')),8)b9.BackgroundTransparency=0 b9.BackgroundColor3
=ag('#FFD0B5')b9.TextXAlignment=Enum.TextXAlignment.Center aR(b9,18,17,33,33)
local ca=aO(b3,'Zeroh Scripts',32,Enum.Font.GothamBold,ag('#FFF0E7'))ca.Position
=UDim2.fromOffset(18,57)ca.Size=UDim2.new(1,-36,0,42)if aj.themeName~=
'Vice Sunset'then b4.Color=ColorSequence.new(ai.deep,ai.selected)for cb,cc in
ipairs(b3:GetDescendants())do if cc:IsA('Frame')then cc.BackgroundColor3=cc.Name
=='Sun'and ai.accent or ai.selected elseif cc:IsA('UIGradient')then cc.Color=
ColorSequence.new(ai.deep,ai.selected)elseif cc:IsA('UIStroke')then cc.Color=ai.
border elseif cc:IsA('TextLabel')then cc.TextColor3=ai.ink end end b9.
BackgroundColor3=ai.accent b9.TextColor3=ai.deep ca.TextColor3=ai.ink end return
b3,ca end function ah.startupSurface(b2)local b3=aJ('ImageLabel',b2,{Name=
'Startup ZH logo',Image=a:Logo(),BackgroundTransparency=1,ScaleType=Enum.
ScaleType.Fit})local b4=aO(b2,'YOUR NEXT SESSION',10,Enum.Font.GothamBold,ai.
accent)local b5=aO(b2,'ZEROH',38,Enum.Font.GothamBold,ai.ink)local b6=aO(b2,
'Preparing your workspace',13,Enum.Font.GothamMedium,ai.muted)local b7=aO(b2,
'0%',11,Enum.Font.GothamMedium,ai.muted)for b8,b9 in ipairs({b4,b5,b6,b7})do b9.
TextXAlignment=Enum.TextXAlignment.Center end local b8=aL(aN(b2,
'Workspace loading track',ai.border),3)local b9=aL(aN(b8,
'Workspace loading progress',ai.accent),3)b9.Size=UDim2.fromScale(0,1)local 
function ca(cb,cc)local cd=math.max(20,math.floor(cc*0.15))local ce=math.min(320
,cb-40)aR(b3,cb/2-70,cd,140,95)aR(b4,0,cd+112,cb,20)aR(b5,0,cd+150,cb,48)aR(b6,0
,cd+218,cb,26)aR(b8,(cb-ce)/2,cd+266,ce,4)aR(b7,0,cd+286,cb,20)end return b6,b7,
b9,ca end function ah.startupPreview(b2,b3)local b4=bw(b2,
'Startup inside workspace',math.max(410,a3.Size.Y.Offset-120),1)local b5,b6,b7,
b8=ah.startupSurface(b4)b5.Text='Your workspace is ready'b6.Text='100%'b7.Size=
UDim2.fromScale(1,1)b8(b3,b4.Size.Y.Offset)end local function b2(b3,b4)ah.
loading=true ah.renderReady=false ah.iconReady=false task.spawn(function()local
b5=pcall(function()game:GetService('ContentProvider'):PreloadAsync({
'rbxthumb://type=GameIcon&id='..tostring(game.GameId)..'&w=150&h=150'})end)ah.
iconReady=true if aZ.Parent then aZ:SetAttribute('LoadingIconResult',b5 and
'Loaded'or'Fallback')end end)a3.Visible=true local b5=aJ('Frame',b3,{Name=
'Startup',BackgroundTransparency=1,BorderSizePixel=0,Active=true,ZIndex=9})local
b6,b7,b8,b9=ah.startupSurface(b5)local function ca()local cb=a3.Size.X.Offset
local cc=a3.Size.Y.Offset if cb<100 or cc<150 then return end local cd=ah.
sidebarWidth or(cb<620 and 108 or 148)b5.Position=UDim2.fromOffset(cd+20,80)b5.
Size=UDim2.fromOffset(cb-cd-40,cc-100)b9(b5.Size.X.Offset,b5.Size.Y.Offset)end
ah.fitLoading=ca local cb=os.clock()local cc=1 aZ:SetAttribute('LoadingStarted',
cb)aZ:SetAttribute('MinimumLoadingSeconds',cc)aZ:SetAttribute('LoadingState',
'Loading')aZ:SetAttribute('LoadingPlacement','Inside Dock window')local cd cd=f.
Heartbeat:Connect(function()if not a1()or not b5.Parent then cd:Disconnect()
return end local ce=os.clock()-cb local Z=game:IsLoaded()local _=(Z and 1 or 0)+
(ah.renderReady and 1 or 0)+(ah.iconReady and 1 or 0)local cf=_/3 b8.Size=UDim2.
fromScale(cf,1)b7.Text=string.format('%02d%%',math.floor(cf*100))b6.Text=not Z
and'Waiting for Roblox'or not ah.renderReady and'Building your workspace'or not
ah.iconReady and'Loading your game icon'or'Your workspace is ready'aZ:
SetAttribute('LoadingElapsed',ce)if ce>=cc and _==3 then cd:Disconnect()b8.Size=
UDim2.fromScale(1,1)ah.loading=false ah.fitLoading=nil aZ:SetAttribute(
'LoadingState','Transition')b4()end end)ca()return b5,ca,function()if cd then cd
:Disconnect()end ah.loading=false ah.fitLoading=nil end end local b3,b4 local b5
local b6 local b7=0 N=function(b8)if not a1()then return end local b9=a2.
AbsoluteSize if b9.X<250 or b9.Y<220 then return end local ca=math.min(1000,math
.floor(b9.X)-24)local cb=math.min(760,math.floor(b9.Y)-24)local cc=ca<620 local
cd=cc and 14 or 24 local ce=64 local cf=cc and 108 or 148 local Z=bg.
CanvasPosition b3,b4=b9.X,b9.Y a3.Size=UDim2.fromOffset(ca,cb)a9(a5)bv()ah.
recolor()a:SetTheme(ai)P=false Q=false bc.Visible=false bd.Visible=true be.
Visible=false bn.Visible=true bd.BackgroundColor3=ai.sidebar local _=bd:
FindFirstChildOfClass('UICorner')if _ then _.CornerRadius=UDim.new(0,0)end U.
Visible=false S.Visible=false H.Visible=false X.Visible=false W.Parent=bd W.Text
='WORKSPACE'W.Visible=true aR(W,14,18,cf-28,18)Y.Visible=true Y.TextSize=10 Y.
TextWrapped=true aR(Y,14,cb-ce-58,cf-28,40)aR(ba,0,0,ca,ce)aR(bj,22,14,44,36)bj.
Text=''bj.BackgroundTransparency=1 aR(bk,76,14,130,36)bk.TextSize=15 bk.Visible=
true bl.Visible=false aR(bb,220,0,math.max(0,ca-430),ce)aR(L,ca-58,13,40,40)aR(
ah.themeButton,ca-198,15,126,36)aR(bm,0,ce,ca,1)aR(bd,0,ce+1,cf,cb-ce-1)aR(bn,cf
-1,0,1,cb-ce)aR(bf,8,54,cf-16,cb-ce-120)bf.ScrollBarThickness=0 bf.
ScrollingEnabled=false bf.CanvasSize=UDim2.fromOffset(0,0)local cg=ah.loading
and'Startup'or ah.activeTab()for ch,ci in ipairs(V)do local cj=R[ci[1] ]aR(cj,0,
(ch-1)*48,cf-16,42)local ck=ci[1]==cg local cl=cj:FindFirstChild('Selection')cl.
Visible=ck cl.BackgroundColor3=ai.selected local cm=cl:FindFirstChild('Accent')
if cm then cm.Visible=false end local cn=cj:FindFirstChildOfClass('TextLabel')
aR(cn,36,0,cf-54,42)cn.TextXAlignment=Enum.TextXAlignment.Left cn.TextSize=cc
and 10 or 12 cn.TextColor3=ck and ai.accent or ai.muted local co=cj:
FindFirstChild(ci[2]..' icon')aR(co,10,12,18,18)for cp,cq in ipairs(co:
GetChildren())do cq.BackgroundColor3=ck and ai.accent or ai.muted end end ah.
sidebarWidth=cf local ch=UDim2.fromOffset(cf,ce+1)if b6 then b6:Cancel()end bh.
Position=ch bh.Size=UDim2.fromOffset(ca-cf,math.max(1,cb-ce-1))bg.Size=UDim2.
fromScale(1,1)bg.Active=true bg.ScrollingEnabled=true bg.ScrollBarThickness=6
local ci=b5~=aj.page local cj=ca-cf-cd*2-bg.ScrollBarThickness local ck=cj>=620
and 2 or 1 for cl,cm in ipairs(x)do cm:Disconnect()end table.clear(x)w=nil ah.
shotGrade=nil ah.soccerFeedback=nil ah.soccerBindButton=nil ah.
soccerGoalieBindButton=nil ah.soccerCycleStatus=nil ah.soccerSetupButtons=nil ah
.soccerSetupChain=nil bg:ClearAllChildren()aX(bg,cd)aW(bg,cc and 10 or 10)if aj.
page~='Startup'then ah.heading(bg,cj)end if aj.page=='Startup'then ah.
startupPreview(bg,cj)elseif aj.page=='Game library'then bD(bg,cj,ck)elseif aj.
page=='Overview'then b_(bg,cj,cc)elseif aj.page=='Favorites'then b0(bg,cj,ck)
elseif aj.page=='Snipe For Animals'then bH(bg,cj)elseif aj.page==
'Ragdoll Soccer'then bI(bg,cj)elseif aj.page=='Basketball Duels'then bJ(bg,cj)
elseif aj.page=='Universal scripts'then ah.universalSection(bg,cj,2)elseif aj.
page=='Universal'then bG(bg,cj)elseif aj.page=='Session tools'then ah.
sessionPage(bg,cj)elseif aj.page=='Mining tools'then bY(bg,cj)elseif aj.page==
'Throw Food Tools'then bV(bg,cj)elseif aj.page=='Editor'then bZ(bg,cj)else bF(bg
,cj)end bg.CanvasPosition=b8 and Vector2.zero or Z if ci then bh.Position=ch+
UDim2.fromOffset(14,0)b6=aK(bh,0.24,{Position=ch})end bh.Visible=not ah.loading
ah.themeButton.Interactable=not ah.loading for cl,cm in pairs(R)do cm.
Interactable=not ah.loading end if ah.fitLoading then ah.fitLoading()end b5=aj.
page aZ:SetAttribute('CurrentPage',aj.page)ah.renderReady=true end local b8,b9,
ca local cb=false K=function(cc,cd)if not a1()or b8 then return end a6=nil if cc
and not cd and not cb and aj.reopen~='Last page'then aj.page=aj.reopen end if cc
then cb=false else cb=aj.page~='Game library'and aj.page~='Settings'end O=nil T(
false)bp()aZ:SetAttribute('Minimized',not cc)b7+=1 local ce=b7 M.Visible=not cc
if cc then a3.Visible=true bi.Scale=0.96 N(true)aK(bi,0.42,{Scale=1})else aK(bi,
0.18,{Scale=0.96}).Completed:Once(function(cf)if cf==Enum.PlaybackState.
Completed and a1()and b7==ce then a3.Visible=false end end)end if c.
PreferredInput==Enum.PreferredInput.Gamepad then d.SelectedObject=cc and R[ah.
activeTab()]or M end end local cc=aJ('ScreenGui',j,{Name=l,Enabled=false,
ResetOnSpawn=false,ScreenInsets=Enum.ScreenInsets.None,ClipToDeviceSafeArea=
false,SafeAreaCompatibility=Enum.SafeAreaCompatibility.None,DisplayOrder=aZ.
DisplayOrder-1})local cd=aN(cc,'Sunset backdrop',Color3.new(1,1,1))cd.Size=UDim2
.fromScale(1,1)cd.BackgroundTransparency=0.28 aM(cd,ag('#382343'),ag('#10192C'),
32)b8,b9,ca=b2(a3,function()b8:Destroy()b8=nil aK(cd,0.6,{BackgroundTransparency
=1}).Completed:Once(function()cc:Destroy()end)aZ:SetAttribute('LoadingState',
'Ready')K(true)end)bb.InputBegan:Connect(function(ce)if a6 or not a1()or not a3.
Visible or M.Visible or bo.Visible or Q then return end if ce.UserInputType==
Enum.UserInputType.MouseButton1 or ce.UserInputType==Enum.UserInputType.Touch
then a6=ce a7=Vector2.new(ce.Position.X,ce.Position.Y)a8=a5 end end)local ce=c.
InputChanged:Connect(function(ce)if not a6 or not a1()then return end local cf=
a6.UserInputType==Enum.UserInputType.MouseButton1 if(cf and ce.UserInputType==
Enum.UserInputType.MouseMovement)or(not cf and ce==a6)then local cg=Vector2.new(
ce.Position.X,ce.Position.Y)a9(a8+cg-a7)end end)local cf=c.InputEnded:Connect(
function(cf)if a6 and(cf==a6 or(a6.UserInputType==Enum.UserInputType.
MouseButton1 and cf.UserInputType==Enum.UserInputType.MouseButton1))then a6=nil
end end)local cg=c.WindowFocusReleased:Connect(function()a6=nil end)local ch=c.
InputBegan:Connect(function(ch,ci)if not a1()or c:GetFocusedTextBox()then return
end if ch.KeyCode==Enum.KeyCode.RightShift then K(not a3.Visible)elseif ci then
return elseif ch.KeyCode==Enum.KeyCode.Escape and bo.Visible then bp()elseif ch.
KeyCode==Enum.KeyCode.Escape and Q then T(false)end end)local function ci()if v
then for cj in pairs(aH)do local ck=v[cj]if type(ck)==type(aH[cj])then aH[cj]=ck
end end end return{version=1,userId=i.UserId,hub=ar(aj),window={x=a5.X,y=a5.Y},
basketball=ar(aH),soccer=ar(aA),animals=ar(az),food=ar(bM.enabled),mining=ar(bX)
}end local cj local ck if ax.version==1 then local cl,cm=pcall(ak.JSONEncode,ak,
ax)if cl then ck=cm end end local cl=0 local cm=false aq=function()local cn=ci()
am[an]=ar(cn)if not ap or as(cn,cj)then return end local co,cp=pcall(ak.
JSONEncode,ak,cn)local cq,Z=false,cp if co then if ck then pcall(writefile,al..
'.bak',ck)end cq,Z=pcall(writefile,al,cp)end if cq then cj=cn ck=cp ao=
'All settings saved automatically'cl=os.clock()+0.75 else ao=
'Saved for this session; file save failed (retrying)'cl=os.clock()+5 if not cm
then cm=true warn('ZeroH settings could not be written: '..tostring(Z))end end
aZ:SetAttribute('SettingsSaveStatus',ao)end local cn=0 local co=f.Heartbeat:
Connect(function(co)cn+=co if cn<0.25 then return end cn=0 if not a1()then
return end am[an]=ci()if os.clock()>=cl then aq()end end)local cp=i.OnTeleport:
Connect(function()aq()end)aZ:SetAttribute('SettingsSaveStatus',ao)aZ.Destroying:
Connect(function()ah.cleanup()aq()if y then y.cleanup()y=nil end co:Disconnect()
cp:Disconnect()bL:Disconnect()for cq,Z in ipairs(x)do Z:Disconnect()end if z
then z.cleanup()z=nil end if v then v.cleanup()end ch:Disconnect()ce:Disconnect(
)cf:Disconnect()cg:Disconnect()ca()if cc.Parent then cc:Destroy()end end)a2:
GetPropertyChangedSignal('AbsoluteSize'):Connect(function()if not a1()then
return end if b8 then b9()end if a2.AbsoluteSize.X~=b3 or a2.AbsoluteSize.Y~=b4
then a6=nil bp()N(false)end end)task.defer(b9)a:Attach(aZ,a3)task.defer(N,true)
if ac then task.defer(function()local cq,Z=pcall(function()return game:
GetService('MarketplaceService'):GetProductInfoAsync(ab.placeId,Enum.InfoType.
Asset)end)if not cq or not a1()or type(Z.Name)~='string'or Z.Name==''then return
end ab.name=Z.Name if(aj.page=='Game library'or aj.page=='Favorites')and not c:
GetFocusedTextBox()then N(false)end end)end return{OpenAnimals=function()task.
spawn(function()while a1()and aZ:GetAttribute('LoadingState')~='Ready'do task.
wait()end if a1()then bt(true)end end)end,OpenSoccer=function()task.spawn(
function()while a1()and aZ:GetAttribute('LoadingState')~='Ready'do task.wait()
end if a1()then bu(true)end end)end,OpenBasketball=function()task.spawn(function
()while a1()and aZ:GetAttribute('LoadingState')~='Ready'do task.wait()end if a1(
)then local cq,Z=pcall(B,false)if not cq then bq('Basketball Duels',
'Could not load controls.',tostring(Z))end end end)end}