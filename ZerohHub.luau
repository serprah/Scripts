-- ZeroH Hub mobile GUI60; normal ZeroH Key Access.
local body=[==========[
local a=(function()local a={LAUNCHER=56,THRESHOLD=7}function a.clamp(b,c,d,e,f,g
,h)h=h or 8 return math.clamp(b,math.min(h,math.max(0,f-d)),math.max(0,f-d-h)),
math.clamp(c,math.min(h,math.max(0,g-e)),math.max(0,g-e-h))end function a.layout
(b,c)local d=math.min(1000,math.max(240,b-24))local e=math.min(760,math.max(180,
c-24))local f=d<620 return{width=d,height=e,mobile=f,sidebar=f and math.min(220,
d-36)or 148,inset=f and 14 or 24,pageX=f and 0 or 148,header=64,dragWidth=math.
max(48,d-(f and 144 or 210))}end function a.categories(b,c)local d=math.max(1,
math.min(c,math.floor((b+6)/90)))return d,math.floor((b-(d-1)*6)/d),math.ceil(c/
d)*46 end function a.pointer(b)local c={}function c.begin(d,e,f,g)if c.id or(e~=
'MouseButton1'and e~='Touch')then return false end c.id=d c.kind=e c.x=f c.y=g c
.moved=false return true end function c.move(d,e,f,g)if not c.id or not(d==c.id
or c.kind=='MouseButton1'and e=='MouseMovement')then return end local h,i=f-c.x,
g-c.y if h*h+i*i>=a.THRESHOLD^2 then c.moved=true end if c.moved then return h,i
end end function c.finish(d,e)if not c.id or not(d==c.id or c.kind==
'MouseButton1'and e=='MouseButton1')then return false end if c.moved then c.
untilTap=b()+0.22 end c.id=nil return true end function c.cancel()if c.id then c
.untilTap=b()+0.22 end c.id=nil end function c.canTap()return(not c.id or not c.
moved)and b()>=(c.untilTap or 0)end return c end function a.bind(b)local c,d,e=b
.target,b.handle,b.input local f=a.pointer(os.clock)local g={}local h=false
local i local j={canTap=f.canTap}local k=b.scroll or(c:IsA('ScrollingFrame')and
c)local l local function m()local n=l l=nil if n~=nil then pcall(function()k.
ScrollingEnabled=n end)end end function j.cancel()f.cancel()m()end local 
function n(o,p)g[#g+1]=o:Connect(p)end local function o(p)if b.apply then b.
apply(p)else c.Position=p end end function j.fit()if h or not c.Parent then
return end if b.apply then b.apply(c.Position)return end local p=c.Parent local
q=c.AbsolutePosition-p.AbsolutePosition local r,s=a.clamp(q.X,q.Y,c.AbsoluteSize
.X,c.AbsoluteSize.Y,p.AbsoluteSize.X,p.AbsoluteSize.Y)local t=c.AnchorPoint o(
UDim2.fromOffset(r+c.AbsoluteSize.X*t.X,s+c.AbsoluteSize.Y*t.Y))end function j.
destroy()if h then return end h=true j.cancel()for p,q in ipairs(g)do q:
Disconnect()end table.clear(g)end d.Active=true n(d.InputBegan,function(p)if h
or b.enabled and not b.enabled()then return end if f.begin(p,p.UserInputType.
Name,p.Position.X,p.Position.Y)then i=c.Position if k then l=k.ScrollingEnabled
k.ScrollingEnabled=false end end end)n(e.InputChanged,function(p)if h or not f.
id then return end if b.enabled and not b.enabled()then j.cancel()return end
local q,r=f.move(p,p.UserInputType.Name,p.Position.X,p.Position.Y)if q then o(
UDim2.new(i.X.Scale,i.X.Offset+q,i.Y.Scale,i.Y.Offset+r))j.fit()end end)n(e.
InputEnded,function(p)if f.finish(p,p.UserInputType.Name)then m()end end)n(e.
WindowFocusReleased,j.cancel)n(c.Destroying,j.destroy)if c.Parent then n(c.
Parent:GetPropertyChangedSignal('AbsoluteSize'),function()j.cancel()j.fit()end)
end return j end return a end)()local b=(function()local b=(function()local b={}
b.__index=b b.website='https://zeroh-auth.pages.dev/'b.myKeys=
'https://zeroh-auth.pages.dev/#my-keys'b.endpoint=
[[https://zeroh-auth-api.smvserprah.workers.dev/api/v1/validate]]b.messages={
locked='Enter your ZeroH key to continue.',missing=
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
'This session has ended.'}local c=120000 local d=3000 local function e(f)return
type(f)=='string'and#f==36 and f:lower():match(
'^%x%x%x%x%x%x%x%x%-%x%x%x%x%-4%x%x%x%-[89ab]%x%x%x%-%x+$')~=nil end local 
function f(g)if type(g)~='string'or#g>128 then return nil end local h=g:match(
'^%s*(.-)%s*$')if#h~=64 or not h:match('^ZH%-%x+%-%x+$')then return nil end
local i,j=h:match('^ZH%-(%x+)%-(%x+)$')if#i~=12 or#j~=48 then return nil end
return h end local function g(h,i)if type(h)~='table'then return nil end for j,k
in pairs(h)do if type(j)=='string'and j:lower()==i then return k end end end
local function h(i,j,k)local l=g(j,'retry-after')if type(l)=='string'or type(l)
=='number'then local m=tostring(l):match('^%s*(%d+)%s*$')if m then return k+
tonumber(m)*1000 end if i.httpDate then local n,o=pcall(i.httpDate,l)if n and
type(o)=='number'then return math.max(k,o)end end end return k+60000 end
function b.new(i)return setmetatable({deps=i,status='locked',retryAt=0},b)end
function b:_notify()if self.deps.onChange then pcall(self.deps.onChange,self:
view())end end function b:_lock(i)local j=self.grant~=nil self.grant=nil self.
status=i if j and self.deps.onLock then pcall(self.deps.onLock,i)end end
function b:view()local i=self.deps.now()local j=self.grant local k=j and j.
expiresAt and math.max(0,j.expiresAt-i)local l=j~=nil and(k==nil or k>0)local m=
k==0 and'expired'or self.status return{status=m,message=b.messages[m],busy=self.
busy==true,allowed=l,kind=l and j.kind or nil,remainingMs=k,retrySeconds=math.
ceil(math.max(0,self.retryAt-i)/1000),hasRememberedKey=self.remembered~=nil,
storageWarning=self.storageWarning==true}end function b:_load()if self.
installationId then return end local i=self.deps.load()if i==nil then local j=
self.deps.uuid()assert(e(j))self.deps.save({installationId=j})self.
installationId=j return end assert(type(i)=='table'and e(i.installationId))self.
installationId=i.installationId self.remembered=f(i.key)end function b:_request(
i)local j,k=pcall(self.deps.post,b.endpoint,{key=i,installationId=self.
installationId})local l=self.deps.now()if not j or type(k)~='table'or type(k.
status)~='number'then return'offline',nil,l+d end if k.status==429 then return
'rateLimit',nil,h(self.deps,k.headers,l)end if k.status==403 then return
'rejected'end if k.status>=500 then return'offline',nil,l+d end if k.status==400
or k.status==413 or k.status==415 then return'rejected'end if k.status~=200 then
return'response',nil,l+d end local m=k.body if type(m)~='table'or m.valid~=true
then return'response',nil,l+d end if m.kind=='lifetime'and m.expiresAt==nil and
k.nullExpiry==true then return'accepted',{kind=m.kind}end local n=m.expiresAt if
(m.kind~='free'and m.kind~='premium')or type(n)~='number'or n~=n or n==math.huge
or n%1~=0 then return'response',nil,l+d end if n<=l then return'expired'end
return'accepted',{kind=m.kind,expiresAt=n}end function b:_validate(i,j,k)if self
.closed or self.busy or self.deps.now()<self.retryAt then return false end self.
busy=true self.status='checking'self:_notify()local l=pcall(function()self:
_load()end)if self.closed then return false end local m=f(i)if i==nil or i==''
then m=k and self.key or self.remembered or self.key end local n,o,p='storage',
nil,nil if l then if m then if self.key~=m then self:_lock('checking')end n,o,p=
self:_request(m)else n='missing'end end if self.closed then return false end
self.retryAt=p or 0 self.key=m if o then self.status=n self.grant=o self.
nextCheck=self.deps.now()+c else self.nextCheck=k and p and not self.usedRetry
and math.max(p,self.deps.now()+d)or nil self:_lock(n)end if not k and l then
local q=self.remembered if j==false then q=nil end if j==true and o then q=m end
if q~=self.remembered then local r=pcall(self.deps.save,{installationId=self.
installationId,key=q})self.storageWarning=not r if r then self.remembered=q end
end end self.busy=false if self.closed then return false end self:_notify()
return self:view().allowed end function b:validate(i,j)if self.closed or self.
busy or self.deps.now()<self.retryAt then return false end self.usedRetry=false
return self:_validate(i,j,false)end function b:restore()if self.closed or self.
busy or self.grant then return false end self.busy=true local i=pcall(function()
self:_load()end)self.busy=false if self.closed then return false end self.status
=not i and'storage'or self.remembered and'remembered'or'locked'self:_notify()
return i end function b:authorizeExecution()if self.busy or self.deps.now()<self
.retryAt or not self:view().allowed then return false end self.usedRetry=false
return self:_validate(self.key,nil,true)end function b:tick()if self.closed then
return end local i=self.deps.now()if self.grant and self.grant.expiresAt and
self.grant.expiresAt<=i then self:_lock('expired')self.nextCheck=nil self:
_notify()end if self.nextCheck and self.nextCheck<=i and not self.busy then self
.usedRetry=self.grant==nil self:_validate(self.key,nil,true)end end function b:
close()if self.closed then return end self.closed=true self.busy=false self.key=
nil self.remembered=nil self.nextCheck=nil self:_lock('closed')self:_notify()end
return b end)()local c=game:GetService('HttpService')local d=game:GetService(
'Players')local e=getgenv()if e.ZeroHAccessSession then e.ZeroHAccessSession:
Destroy()end local f=d.LocalPlayer:WaitForChild('PlayerGui'):FindFirstChild(
'ZerohScriptHub')if f then local g=f:FindFirstChild('Cleanup connected tools')if
g then pcall(function()g:Invoke()end)end f:Destroy()end local g={}local h=
'ZeroH-access-v1.json'local i=Instance.new('ScreenGui')i.Name='ZeroHKeyAccess'i.
ResetOnSpawn=false i.DisplayOrder=110 i.ZIndexBehavior=Enum.ZIndexBehavior.
Sibling i.Parent=d.LocalPlayer:WaitForChild('PlayerGui')local j=game:GetService(
'TweenService')local k={'#211A30','#29233B','#4C3D61','#FFF4FB','#C5B9D6',
'#FFB3D5'}local l={Aurora={'#211F38','#252A40','#434963','#F4F2FF','#B8C0DB',
'#C8B7FF'},Green={'#19251F','#202E25','#3D5343','#EFF8EC','#B7C9B9','#B6E889'},
Black={'#141416','#1C1D21','#373940','#F3F4F6','#B4B7C1','#E0E3EA'}}pcall(
function()local m=c:JSONDecode(readfile('ZeroH-settings-'..tostring(d.
LocalPlayer.UserId)..'.json'))local n=m.hub and m.hub.themeName k=l[n]or k end)
local m={}for n,o in ipairs(k)do local p=Color3.fromHex(o)local function q(r)
return r<=0.04045 and r/12.92 or((r+0.055)/1.055)^2.4 end m[n]=Color3.new(q(p.R)
,q(p.G),q(p.B))end local function n(o,p,q)local r=Instance.new(o)for s,t in
pairs(q)do r[s]=t end r.Parent=p return r end local function o(p,q)n('UICorner',
p,{CornerRadius=UDim.new(0,q)})end local p=n('Frame',i,{Name='Key safe area',
Size=UDim2.fromScale(1,1),BackgroundTransparency=1})local q=n('ScrollingFrame',p
,{CanvasSize=UDim2.fromOffset(0,500),ScrollBarThickness=4,ScrollingDirection=
Enum.ScrollingDirection.Y,Name='ZeroH Key Screen',Size=UDim2.fromOffset(520,500)
,AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),
BackgroundColor3=m[1],BorderSizePixel=0,Active=true,ZIndex=50})o(q,22)q.
ClipsDescendants=true n('UIStroke',q,{Color=m[3],Transparency=0.15})n(
'UIGradient',q,{Color=ColorSequence.new(Color3.new(1,1,1),Color3.new(0.75,0.75,
0.75)),Rotation=105})local r=n('UIScale',q,{Scale=1})local function s()local t=q
.Parent.AbsoluteSize r.Scale=1 q.Size=UDim2.fromOffset(math.min(520,math.max(220
,t.X-28)),math.min(500,math.max(160,t.Y-28)))end local t=n('Frame',q,{Name=
'Drag key access',BackgroundTransparency=1,Size=UDim2.new(1,0,0,180),ZIndex=65,
Active=true})local u=a.bind({target=q,handle=t,input=game:GetService(
'UserInputService')})i:GetPropertyChangedSignal('AbsoluteSize'):Connect(s)task.
defer(s)local function v(w,x,y,z,A,B)return n('TextLabel',q,{Name=w,Text=x,
Position=UDim2.fromOffset(30,y),Size=UDim2.new(1,-60,0,z),BackgroundTransparency
=1,TextColor3=B or m[4],TextSize=A,FontFace=Font.fromEnum(Enum.Font.GothamMedium
),TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Center})end local w=n(
'Frame',q,{Name='Sunset atmosphere',Position=UDim2.fromOffset(0,0),Size=UDim2.
new(1,0,0,205),BackgroundColor3=m[6],BackgroundTransparency=0.88,BorderSizePixel
=0})n('UIGradient',w,{Transparency=NumberSequence.new({NumberSequenceKeypoint.
new(0,0.1),NumberSequenceKeypoint.new(1,1)}),Rotation=90})for x=1,3 do local y=
n('Frame',w,{Name='Halo '..x,Size=UDim2.fromOffset(190+x*80,190+x*80),
AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0.5,0,0,106),
BackgroundTransparency=1})o(y,250)n('UIStroke',y,{Color=m[6],Thickness=1,
Transparency=0.86+x*0.03})end for x=1,5 do n('Frame',w,{Name='Horizon line '..x,
Position=UDim2.new(0,0,0,150+x*9),Size=UDim2.new(1,0,0,1),BackgroundColor3=m[6],
BackgroundTransparency=0.92,BorderSizePixel=0})end v('Brand','ZEROH  /  ACCESS',
22,20,11,m[5])local x=
[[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]]
local y pcall(function()local z=
[[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/]]local A={}
for B=1,#z do A[z:sub(B,B)]=B-1 end local B={}for C=1,#x,4 do local D,E,F,G=x:
sub(C,C),x:sub(C+1,C+1),x:sub(C+2,C+2),x:sub(C+3,C+3)local H=(A[D]or 0)*262144+(
A[E]or 0)*4096+(A[F]or 0)*64+(A[G]or 0)table.insert(B,string.char(math.floor(H/
65536)%256))if F~='='then table.insert(B,string.char(math.floor(H/256)%256))end
if G~='='then table.insert(B,string.char(H%256))end end local C=
'ZeroH-monogram-v1.png'writefile(C,table.concat(B))local D=getcustomasset or
getsynasset if D then y=D(C)end end)local z=n('ImageLabel',q,{Name='ZH logo',
Image=y or'',Size=UDim2.fromOffset(180,122),AnchorPoint=Vector2.new(0.5,0),
Position=UDim2.new(0.5,0,0,55),BackgroundTransparency=1,ScaleType=Enum.ScaleType
.Fit})if not y then local A=v('ZH wordmark','ZH',68,85,58,m[6])A.FontFace=Font.
fromEnum(Enum.Font.GothamBlack)end local A=v('Title','Unlock ZeroH.',184,42,34)A
.FontFace=Font.fromEnum(Enum.Font.GothamBold)local B=v('Status',
'One key. Your whole workspace.',236,44,13,m[5])local C=n('TextBox',q,{Name=
'Key input',PlaceholderText='Paste your ZeroH key',Text='',ClearTextOnFocus=
false,TextTruncate=Enum.TextTruncate.AtEnd,TextColor3=m[4],PlaceholderColor3=m[5
],BackgroundColor3=m[2],TextSize=14,FontFace=Font.fromEnum(Enum.Font.
GothamMedium),Size=UDim2.new(1,-88,0,52),Position=UDim2.fromOffset(44,302)})o(C,
14)local D=n('UIStroke',C,{Color=m[3],Transparency=0.2})local function E(F,G)j:
Create(F,TweenInfo.new(0.18,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),G):
Play()end C.Focused:Connect(function()E(D,{Color=m[6]})end)C.FocusLost:Connect(
function()E(D,{Color=m[3]})end)local F=n('Frame',q,{Name='Key actions',Size=
UDim2.new(1,-88,0,48),Position=UDim2.fromOffset(44,368),BackgroundTransparency=1
})local function G(H,I,J,K,L)local M=n('TextButton',F,{Name=H,Text=I,Size=UDim2.
new(0.5,-6,1,0),Position=UDim2.new(J and 0 or 0.5,J and 0 or 6,0,0),TextSize=13,
FontFace=Font.fromEnum(Enum.Font.GothamBold),TextColor3=K and m[1]or m[4],
BackgroundColor3=K and m[6]or m[2],AutoButtonColor=false,BorderSizePixel=0})o(M,
14)local N=n('UIScale',M,{Scale=1})M.MouseButton1Down:Connect(function()E(N,{
Scale=0.97})end)M.MouseButton1Up:Connect(function()E(N,{Scale=1})end)if K then
n('UIGradient',M,{Color=ColorSequence.new(Color3.new(1,1,1),Color3.new(0.88,0.88
,0.88)),Rotation=25})n('UIStroke',M,{Color=m[6],Thickness=1,Transparency=0.2})
end if not K then n('UIStroke',M,{Color=m[3],Transparency=0.25})end M.MouseEnter
:Connect(function()E(M,{BackgroundTransparency=0.15})end)M.MouseLeave:Connect(
function()E(M,{BackgroundTransparency=0})E(N,{Scale=1})end)M.Activated:Connect(
function(...)task.spawn(L,...)end)return M end local H=v('Link status',
'Remembered on this device.',435,18,11,m[5])local I=n('TextBox',q,{Name=
'Key website',Text=b.website,TextEditable=false,ClearTextOnFocus=false,
TextColor3=m[5],FontFace=Font.fromEnum(Enum.Font.Gotham),TextSize=11,
BackgroundTransparency=1,Size=UDim2.new(1,-60,0,20),Position=UDim2.fromOffset(30
,464),Visible=false})local function J(K)I.Text=K I.Visible=true if type(
setclipboard)=='function'and pcall(setclipboard,K)then H.Text=
'Link copied. Open it in your browser.'else H.Text=
'Copy the address below into your browser.'end end local K local L local 
function M(N)if g.closed then return end i:SetAttribute('AccessStatus',N.status)
i:SetAttribute('AccessAllowed',N.allowed)q.Visible=not N.allowed if g.shield
then g.shield.Visible=q.Visible end B.Text=N.message if N.storageWarning then B.
Text..=' Your key could not be saved.'end if L then L.Text=N.busy and
'Checking...'or N.retrySeconds>0 and'Wait '..N.retrySeconds..'s'or'Validate Key'
L.Interactable=not N.busy and N.retrySeconds==0 end if g.hub and g.hub.Parent
then g.hub:SetAttribute('AccessAllowed',N.allowed)g.hub:SetAttribute(
'AccessKind',N.kind)g.hub:SetAttribute('AccessRemainingSeconds',N.remainingMs
and math.ceil(N.remainingMs/1000))end end local N=request or http_request or(syn
and syn.request)local O=false K=b.new({now=function()return DateTime.now().
UnixTimestampMillis end,uuid=function()return c:GenerateGUID(false)end,load=
function()assert(type(readfile)=='function'and type(writefile)=='function'and
type(isfile)=='function')if not isfile(h)then return nil end return c:
JSONDecode(readfile(h))end,save=function(P)local Q=c:JSONEncode(P)writefile(h,Q)
assert(readfile(h)==Q)end,post=function(P,Q)assert(type(N)=='function')assert(
not O)O=true local R,S=false,nil task.spawn(function()local T,U=pcall(N,{Url=P,
Method='POST',Headers={['Content-Type']='application/json'},Body=c:JSONEncode(Q)
,Timeout=12})if T then S=U end i:SetAttribute('ValidationHttpStatus',T and type(
U)=='table'and U.StatusCode or 0)i:SetAttribute('ValidationTransportCompleted',
true)O=false R=true end)local T=os.clock()+13 repeat task.wait(0.05)until R or g
.closed or os.clock()>=T assert(R and type(S)=='table')local U if type(S.Body)==
'string'and#S.Body<=4096 then local V,W=pcall(c.JSONDecode,c,S.Body)if V then U=
W end end return{status=S.StatusCode,body=U,headers=S.Headers,nullExpiry=type(S.
Body)=='string'and S.Body:match('"expiresAt"%s*:%s*null%s*[,}]')~=nil}end,
httpDate=function(P)local Q={Jan=1,Feb=2,Mar=3,Apr=4,May=5,Jun=6,Jul=7,Aug=8,Sep
=9,Oct=10,Nov=11,Dec=12}local R,S,T,U,V,W=tostring(P):match(
'^%a+, (%d%d) (%a%a%a) (%d%d%d%d) (%d%d):(%d%d):(%d%d) GMT$')if R and Q[S]then
return DateTime.fromUniversalTime(tonumber(T),Q[S],tonumber(R),tonumber(U),
tonumber(V),tonumber(W)).UnixTimestampMillis end end,onChange=M,onLock=function(
)if g.hub and g.hub.Parent then local P=g.hub:FindFirstChild(
'Cleanup connected tools')if P then pcall(function()P:Invoke(true)end)end local
Q=g.hub:FindFirstChild('Safe area')local R=Q and Q:FindFirstChild('Glass hub')if
R then R.Visible=true end end end})L=G('Validate','Validate Key',true,true,
function()local P=C.Text C.Text=''K:validate(P,true)end)G('Get Key','Get Key',
false,false,function()J(b.website)end)function g:Guard()local P=K:
authorizeExecution()M(K:view())return P and not self.closed end function g:
IsAllowed()return not self.closed and K:view().allowed end function g:Logo()
return y or''end function g:SetTheme(P)if self.badge then self.badge.TextColor3=
P.muted end local Q={P.panel,P.surface,P.border,P.ink,P.muted,P.accent}local R=q
:GetDescendants()table.insert(R,q)if self.shield then table.insert(R,self.shield
)end for S,T in ipairs(R)do for U,V in ipairs(m)do if T:IsA('GuiObject')and T.
BackgroundColor3==V then T.BackgroundColor3=Q[U]end if(T:IsA('TextLabel')or T:
IsA('TextButton')or T:IsA('TextBox'))and T.TextColor3==V then T.TextColor3=Q[U]
end if T:IsA('UIStroke')and T.Color==V then T.Color=Q[U]end end end for S,T in
ipairs(Q)do m[S]=T end end function g:Attach(P,Q,R)self.hub=P local S=Instance.
new('Frame')S.Name='Key access shield'S.Size=UDim2.fromScale(1,1)S.
BackgroundColor3=q.BackgroundColor3 S.BackgroundTransparency=0.04 S.Active=true
S.ZIndex=50 S.Parent=Q self.shield=S q.Parent=S q.Position=UDim2.new(0.5,0,0.5,0
)u.destroy()u=a.bind({target=Q,handle=t,input=game:GetService('UserInputService'
),scroll=q,apply=R and R.apply,enabled=function()return q.Visible and not self.
closed end})Q:GetPropertyChangedSignal('AbsoluteSize'):Connect(s)task.defer(s)
local T=Instance.new('TextButton')T.Name='Access remaining'T.Size=UDim2.
fromOffset(155,22)T.Position=UDim2.new(0.5,-77,0,38)T.BackgroundTransparency=1 T
.TextColor3=Color3.fromRGB(240,196,222)T.Font=Enum.Font.GothamMedium T.TextSize=
11 T.Parent=Q T.Activated:Connect(function()J(b.myKeys)T.Text=
'Renewal link copied'end)self.badge=T P.Destroying:Connect(function()self:
Destroy()end)end function g:Destroy()if self.closed then return end self.closed=
true u.destroy()K:close()if self.hub and self.hub.Parent then local P=self.hub:
FindFirstChild('Cleanup connected tools')if P then pcall(function()P:Invoke()end
)end self.hub:Destroy()end i:Destroy()if self.shield and self.shield.Parent then
self.shield:Destroy()end if q.Parent then q:Destroy()end if e.ZeroHAccessSession
==self then e.ZeroHAccessSession=nil end end e.ZeroHAccessSession=g K:restore()
if K:view().hasRememberedKey then task.spawn(function()K:validate(nil,true)end)
end task.spawn(function()while not g.closed do K:tick()local P=K:view()M(P)if g.
shield then g.shield.Visible=q.Visible end if g.badge then g.badge.Text=P.
allowed and(P.kind=='lifetime'and'Lifetime access'or string.format(
'%s \u{b7} %dh %02dm',P.kind,math.floor((P.remainingMs or 0)/3600000),math.
floor((P.remainingMs or 0)/60000)%60))or'Renew access'end task.wait(1)end end)
while not g.closed and not K:view().allowed do task.wait(0.1)end return g end)()
if b.closed then return end local c=game:GetService('Players')local d=game:
GetService('UserInputService')local e=game:GetService('GuiService')local f=game:
GetService('TweenService')local g=game:GetService('RunService')local h=game:
GetService('TeleportService')local i=getfenv().STATE local j=c.LocalPlayer if
not j then warn('Zeroh Script Hub needs a Roblox client with a local player.')
return end local k=j:WaitForChild('PlayerGui')local l='ZerohScriptHub'local m=
'ZerohStartupBackdrop'for n,o in ipairs(k:GetChildren())do if o:IsA('ScreenGui')
and(o.Name==l or o.Name==m or o.Name=='ZeroHAnimalSniperOverlay')then local p=o:
FindFirstChild('Cleanup connected tools')if p and p:IsA('BindableFunction')then
pcall(function()p:Invoke()end)end o:Destroy()end end local n={{id='10563114921',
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
'Other',players=4655,color='#3A536F'}}local o=#n local p={id='10776342404',
universeId=10776342404,placeId=132307073778878,name='Eternal Mining Incremental'
,genre='Simulation',players=1531,color='#3E5970'}local q=
'https://www.roblox.com/games/'..p.placeId..'/Eternal-Mining-Incremental'local r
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
='#384E83'}}local s={}local t={}for u,v in ipairs(n)do s[v.universeId]=true end
for u,v in ipairs(r)do t[v.universeId]='Supported'if not s[v.universeId]then
table.insert(n,v)s[v.universeId]=true end end for u,v in ipairs(n)do if v.
universeId==p.universeId then p.players=v.players n[u]=p break end end if not s[
p.universeId]then table.insert(n,p)end t[p.universeId]='Companion'local u={
Companion={detail='Mining companion available',ink='#AFF1CF',fill='#23443D'},
Unsupported={detail='Game unsupported',ink='#F5B7B8',fill='#432D3A'},Supported={
detail='Game supported',ink='#AFF1CF',fill='#23443D'},['Coming soon']={detail=
'Game support coming soon',ink='#FFDA9F',fill='#493B31'}}local function v(w)
return t[w.universeId]or'Unsupported'end local w local x local y={}local z local
A local B local C={}C[10776692342]=function(D)assert(game.GameId==10776692342,
'Join Snipe For Animals to use these controls.')local E=game:GetService(
'ReplicatedStorage')local F=game:GetService('CollectionService')local G=E:
WaitForChild('Shared',10)local H=E:WaitForChild('Remotes',10)local I=j.
PlayerScripts:WaitForChild('Client',10)assert(G and H and I,
'Waiting for Snipe For Animals modules')local function J(K,L)local M=K:
WaitForChild(L,10)assert(M and M:IsA('ModuleScript'),L..' module unavailable')
return require(M::any)end local K=J(G,'Eggs')local L=J(G,'Herd')local M=J(G,
'ScopeReach')local N=J(G,'GunShop')local O=J(G,'AfkStation')local P=J(G,'Farm')
local Q=J(I,'Inventory')local R=J(I,'Scope')local S=J(I,'Travel')local T=J(I,
'ShotCutscene')local U=J(I,'ScreenFade')local V=J(I,'Takeover')local W:any={
active=true,status='Ready',shots=0,catches=0,boosts=0,purchases=0,sold=0}local X
=J(G,'Quests')local Y,Z=os.clock(),j:GetAttribute('ScopePoints')or 0 local _,aa,
ab=nil,nil,0 local ac={}local ad,ae,af={},{},{}local ag,ah local ai,aj='Train',
os.clock()local ak=false local al,am,an,ao,ap,aq=0,0,0,0,0,0 local ar,as,at
local au,av,aw=0,0,0 local ax,ay=0,false local az,aA=nil,0 local aB,aC=nil,nil
local aD,aE,aF,aG=nil,nil,nil,0 local aH,aI,aJ={},{},{}local aK,aL=false,false W
.mothShots,W.mothCatches,W.mothShards=0,0,0 W.mothStatus='Off'local aM,aN=false,
false local aO=Instance.new('ScreenGui')aO.Name='ZeroHAnimalSniperOverlay'aO:
SetAttribute('UiRole','Always')aO.ResetOnSpawn=false aO.DisplayOrder=60 aO.
Parent=k local aP=Instance.new('Frame')aP.Name='HUD safe area'aP.Size=UDim2.
fromScale(1,1)aP.BackgroundTransparency=1 aP.Parent=aO local aQ=Instance.new(
'TextLabel')aQ.Name='Automation status'aQ.Position=UDim2.new(0.5,-260,0,8)aQ.
Size=UDim2.fromOffset(520,44)aQ.BackgroundColor3=Color3.fromRGB(21,23,39)aQ.
BackgroundTransparency=0.15 aQ.TextColor3=Color3.fromRGB(241,243,255)aQ.Font=
Enum.Font.GothamMedium aQ.TextSize=14 aQ.TextWrapped=true aQ.Parent=aP local aR=
a.bind({target=aQ,handle=aQ,input=d})local function aS()aQ.Size=UDim2.
fromOffset(math.min(520,math.max(220,aP.AbsoluteSize.X-24)),52)aR.fit()end aP:
GetPropertyChangedSignal('AbsoluteSize'):Connect(aS)task.defer(aS)local aT=
Instance.new('UICorner')aT.CornerRadius=UDim.new(0,12)aT.Parent=aQ local aU=
Instance.new('UIStroke')aU.Transparency=0.25 aU.Parent=aQ function W.applyTheme(
aV)aQ.BackgroundColor3=aV.deep aQ.TextColor3=aV.ink aU.Color=aV.border aQ.
BackgroundTransparency=0.08 end local function aV(aW,aX)local aY=aW:Connect(aX)
table.insert(ad,aY)end local function aW()local aX=j:GetAttribute(X.Attribute)
local aY,aZ=pcall(function()return game:GetService('HttpService'):JSONDecode(aX
or'')end)_=aY and type(aZ)=='table'and aZ or nil if aa and _ and _.Day==aa.day
and(_.Claimed or 0)>=aa.index then W.rewards=(W.rewards or 0)+1 aa=nil end end
local function aX()table.clear(ac)for aY in string.gmatch(j:GetAttribute(
'UnlockedAnimals')or'','[^,]+')do ac[aY]=true end end aW()aX()aV(j:
GetAttributeChangedSignal(X.Attribute),aW)aV(j:GetAttributeChangedSignal(
'UnlockedAnimals'),aX)function W.resetStats()Y,Z=os.clock(),j:GetAttribute(
'ScopePoints')or 0 W.shots,W.catches,W.boosts,W.purchases,W.sold,W.rewards=0,0,0
,0,0,0 W.mothShots,W.mothCatches,W.mothShards=0,0,0 end local function aY()if
not D.autoRewards or os.clock()<ab then return end ab=os.clock()+2 if aa then if
os.clock()-aa.at<8 then return end aa=nil ab=os.clock()+15 return end local aZ=H
:FindFirstChild('Bounty')if not aZ or not aZ:IsA('RemoteEvent')or not _ or type(
_.Slots)~='table'then return end if(j:GetAttribute('ReachStage')or 0)<X.
UnlockStage then return end local a_=0 for a0,a1 in ipairs(_.Slots)do if type(a1
.Got)=='number'and type(a1.Goal)=='number'and a1.Got>=a1.Goal then a_+=1 end end
local a0=(_.Claimed or 0)+1 if a0>a_ or not X.Rewards[a0]then return end aa={day
=_.Day,index=a0,at=os.clock()}aZ:FireServer('Reward',a0)end aV(d.InputBegan,
function(aZ)if aZ.UserInputType==Enum.UserInputType.MouseButton1 or aZ.KeyCode==
Enum.KeyCode.ButtonR2 then aw=os.clock()+1.25 end end)local function aZ()if aD
and aE and(not D.autoIceMoths or aF)then return true end if os.clock()<aG then
return false end aG=os.clock()+5 if type(filtergc)~='function'then return false
end local a_=I:FindFirstChild('Hunt')for a0,a1 in ipairs({'fire','aim',
'targetUnder'})do for a2,a3 in ipairs(filtergc('function',{Name=a1},false))do
local a4,a5=pcall(getfenv,a3)if a4 and a5.script==a_ then if a1=='fire'then aD=
a3 elseif a1=='aim'then aE=a3 else aF=a3 end break end end end return aD~=nil
and aE~=nil and(not D.autoIceMoths or aF~=nil)end local function a_(a0)local a1=
{tostring(a0.MaxEquipped or 0)}local a2={}for a3,a4 in ipairs(a0.Pets or{})do
table.insert(a2,table.concat({tostring(a4.Id),tostring(a4.Cash),tostring(a4.
Boost),tostring(a4.NoSell),tostring(a4.Equipped)},':'))end table.sort(a2)table.
insert(a1,table.concat(a2,','))local a3={}for a4,a5 in ipairs(a0.Equipped or{})
do table.insert(a3,tostring(a5))end table.sort(a3)table.insert(a1,table.concat(
a3,','))return table.concat(a1,'|')end aV(H.EggState.OnClientEvent,function(a0)
if type(a0)~='table'then return end local a1=a_(a0)if aB then aC=a1 aB=nil
elseif aC~=a1 then aC=nil end end)aV(H.HerdSpawn.OnClientEvent,function(a0)if
type(a0)=='table'and a0.Id then ae[a0.Id]=a0 end end)aV(H.HerdKill.OnClientEvent
,function(a0,a1)ae[a0]=nil af[a0]=nil local a2=a0==as if a2 then as=nil end if
a1==j.UserId then if a2 then W.catches+=1 end av=os.clock()+0.5 ap=0 end end)
local function a0()local a1=workspace:FindFirstChild('AfkStations')return a1 and
a1:FindFirstChild(tostring(j.UserId))end local function a1()local a2=j.Character
local a3=a2 and a2:FindFirstChildOfClass('Humanoid')if not a3 or a3.Health<=0
then return nil end return a2:FindFirstChild('HumanoidRootPart')end local 
function a2(a3)if os.clock()-al<2 then return false end al=os.clock()S.free()if
not W.active then return false end return S.stand(a3)end local function a3()
local a4=a0()local a5=a4 and a4:GetAttribute('Origin')return typeof(a5)==
'CFrame'and a5 or nil end local function a4()local a5=workspace:FindFirstChild(
'Stages')local a6=nil if not a5 then return nil end for a7,a8 in ipairs(a5:
GetChildren())do local a9=tonumber(a8.Name:match('^Stage(%d+)$'))local ba=a8:
GetAttribute('LaneZ')local bb=D.zone=='Best reachable'or D.zone==a8:
GetAttribute('StageName')if a9 and bb and M.isOpen(a8)and type(ba)=='number'and
M.canShoot(j,ba)then if not a6 or a9>a6 then a6=a9 end end end return a6 end
local function a5(a6)if ah or os.clock()<ao then return end ao=os.clock()+3 ah=
task.spawn(function()local a7,a8=pcall(function()return H.HerdList:InvokeServer(
a6)end)if W.active and a7 and type(a8)=='table'then for a9,ba in ipairs(a8)do if
ba.Id then ae[ba.Id]=ba end end end ah=nil end)end local function a6(a7)local a8
,a9,ba local bb=workspace:GetServerTimeNow()for bc,bd in pairs(ae)do local be=L.
pose(bd,bb)if not be then ae[bc]=nil af[bc]=nil elseif bd.Stage==a7 and(af[bc]or
0)<=os.clock()and M.canShoot(j,be.Position.Z)then local bf=K.petCash(bd.Name)
local bg=L.catchOdds(bd.Name)local bh=not a8 if a8 then if D.priority==
'Uncaught species'and ac[bd.Name]~=ac[a8.Name]then bh=not ac[bd.Name]elseif D.
priority=='Rarest'then bh=bg>ba or(bg==ba and bf>a9)else bh=bf>a9 or(bf==a9 and
bg>ba)end end if bf>=D.minimumIncome and bh then a8,a9,ba=bd,bf,bg end end end
return a8,a9,ba end W.bestTarget=a6 local function a7()local a8=N.owned(j)local
a9 for ba in pairs(a8)do local bb=N.ById[ba]if bb and(not a9 or bb.Price>a9.
Price)then a9=bb end end return a9 end local function a8()local a9=Q.state local
ba for bb,bc in ipairs(a9.Pets or{})do if bc.Animal and not bc.NoSell and not bc
.Boost and not bc.Equipped and not table.find(a9.Equipped or{},bc.Id)then local
bd=bc.Cash or K.petCash(bc.Animal)if not ba or bd<(ba.Cash or K.petCash(ba.
Animal))then ba=bc end end end local bb=#(a9.Pets or{})==0 or aC==a_(a9)return
bb,ba end local function a9()if os.clock()<ap then return end ap=os.clock()+(D.
autoSell and 1 or 4)if aB and os.clock()-aB>3 then aB=nil end if D.autoEquip or
D.autoSell then if not a8()and not aB then aB=os.clock()Q.send('EquipBest')end
end if D.autoEquipGun then local ba=a7()if ba and j:GetAttribute('GunId')~=ba.Id
then H.GunShopEquip:FireServer(ba.Id)end end end local function ba()if az then
local bb=false for bc,bd in ipairs(Q.state.Pets or{})do if bd.Id==az.id then bb=
true break end end if not bb then W.sold+=1 az=nil aA=os.clock()+0.8 elseif os.
clock()<az.deadline then W.status='Waiting for sale confirmation'return true
else az=nil aA=os.clock()+10 W.status='Sale was not confirmed'return true end
end if not D.autoSell or os.clock()<aA then return false end local bb,bc=a8()if
not bb then return false end if not bc then return false end if bc.NoSell or bc.
Boost or bc.Equipped or table.find(Q.state.Equipped or{},bc.Id)then return false
end az={id=bc.Id,deadline=os.clock()+3}aO:SetAttribute('LastSaleId',bc.Id)Q.
send('Sell',bc.Id)W.status='Selling unequipped '..tostring(bc.Animal)return true
end local function bb(bc)local bd=math.max((j:GetAttribute('Money')or 0)-D.
reserve,0)if bc=='Dummy'and D.autoBuyDummy then local be=j:GetAttribute(
'AfkTargetLevel')or 0 local bf=O.Levels[be+1]if bf and bf.Price<=bd then return{
kind=bc,price=bf.Price,before=be,cf=a3(),remote=H.AfkUpgrade}end elseif bc==
'Slots'and D.autoBuySlots then local be=j:GetAttribute('FarmLevel')or 1 local bf
=P.Prices[be+1]local bg=P.plotOf(j.UserId)local bh=bg and bg:GetAttribute('Area'
)if bf and bf<=bd and typeof(bh)=='CFrame'then return{kind=bc,price=bf,before=be
,cf=bh,remote=H.FarmUpgrade}end elseif bc=='Gun'and D.autoBuyGun then local be=N
.owned(j)local bf=a7()local bg for bh,bi in pairs(N.ById)do if not be[bi.Id]and
bi.Price<=bd and(not bf or bi.Price>bf.Price)and(not bg or bi.Price>bg.Price)
then bg=bi end end local bh=F:GetTagged('GunShopPad')local bi=bh[1]if bg and bi
and bi:IsA('BasePart')then return{kind=bc,price=bg.Price,id=bg.Id,cf=bi.CFrame,
remote=H.GunShopBuy}end end return nil end local function bc()local bd=os.clock(
)if ar then local be=ar.kind=='Gun'and N.owned(j)[ar.id]or ar.kind=='Dummy'and(j
:GetAttribute('AfkTargetLevel')or 0)>ar.before or ar.kind=='Slots'and(j:
GetAttribute('FarmLevel')or 1)>ar.before if be then W.purchases+=1 ar=nil ap=0
elseif bd<ar.untilTime then W.status='Waiting for purchase confirmation'return
true else W.status='Purchase was not confirmed'ar=nil aq=bd+10 end end if bd<aq
or T.isPlaying()or U.isBlack()or(V.active()and not j:GetAttribute('AfkTraining')
and not R.isActive())or bd<av or as then return false end aq=bd+3 local be=D.
upgradeOrder=='Gun first'and{'Gun','Dummy','Slots'}or D.upgradeOrder==
'Slots first'and{'Slots','Dummy','Gun'}or{'Dummy','Gun','Slots'}for bf,bg in
ipairs(be)do local bh=bb(bg)if bh and bh.cf then if not a2(bh.cf)then return
false end task.wait(0.25)if not W.active then return true end bh.untilTime=os.
clock()+3 ar=bh if bh.id then bh.remote:FireServer(bh.id)else bh.remote:
FireServer()end W.status='Buying '..bg..' with cash'return true end end return
false end local function bd()if R.isActive()then R.exit()end if not j:
GetAttribute('AfkTraining')then local be=a3()if not be then W.status=
'Waiting for your training station'return end if a2(be)then aN=true end W.status
='Entering training'return end W.status='Training on '..tostring((O.Levels[j:
GetAttribute('AfkTargetLevel')or 1]or{}).Name or'dummy')end local function be()
if j:GetAttribute('AfkTraining')then H.AfkLeave:FireServer()W.status=
'Leaving training'task.wait(0.5)return end if not R.isActive()then if os.clock()
<au then W.status='Waiting for normal scope entry'return end local bf=F:
GetTagged('ScopeZone')[1]if not bf or not bf:IsA('BasePart')then W.status=
'Waiting for shooting line'return end local bg=bf:GetAttribute('ScopeFacing')if
typeof(bg)~='Vector3'then bg=bf.CFrame.LookVector end bg=Vector3.new(bg.X,0,bg.Z
)if bg.Magnitude<0.001 then W.status='Waiting for shooting direction'return end
bg=bg.Unit local bh=bf.Position+Vector3.new(0,bf.Size.Y/2,0)if j:GetAttribute(
'OnScopeLine')then if not a2(CFrame.lookAt(bh-bg*(bf.Size.Z/2+5),bh+bg))then
return end task.wait(0.4)if not W.active then return end S.stand(CFrame.lookAt(
bh,bh+bg))aM=true au=os.clock()+5 elseif a2(CFrame.lookAt(bh,bh+bg))then aM=true
au=os.clock()+5 end W.status='Entering shooting line'return end return true end
local function bf(bg)if bg:IsA('BasePart')and bg.Name=='FrostFlyerHit'and type(
bg:GetAttribute('FlyerId'))=='number'then aH[bg]=true end end for bg,bh in
ipairs(F:GetTagged('ShotTarget'))do bf(bh)end aV(F:GetInstanceAddedSignal(
'ShotTarget'),bf)aV(F:GetInstanceRemovedSignal('ShotTarget'),function(bg)aH[bg],
aI[bg]=nil,nil end)aV(E:GetAttributeChangedSignal('FrostWeatherPlan'),function()
aL=false end)local bg=H:FindFirstChild('FrostFlyerCaught')if bg and bg:IsA(
'RemoteEvent')then aV(bg.OnClientEvent,function(bh)if not W.active or type(bh)~=
'table'or type(bh.id)~='number'then return end local bi=aJ[bh.id]local bj=bi~=
nil and os.clock()-bi<10 aJ[bh.id]=nil if bj then W.mothCatches+=1 W.mothShards
+=math.max(0,tonumber(bh.amount)or 0)end if bh.capped==true then aL=true end end
)end local function bh()if not D.autoIceMoths then W.mothStatus='Off'return
false end if aL then W.mothStatus='Blizzard shard cap reached'return false end
local bi=workspace.CurrentCamera local bj,bk,bl local bm=os.clock()for bn,bo in
pairs(aJ)do if bm-bo>=10 then aJ[bn]=nil end end for bn in pairs(aH)do if bn.
Parent and bn:IsDescendantOf(workspace)and bn.CanQuery and M.canShoot(j,bn.
Position.Z)then local bo=bi and(bn.Position-bi.CFrame.Position).Magnitude or 0
local bp=bm>=(aI[bn]or 0)if not bj or(bp and not bl)or(bp==bl and bo<bk)then bj,
bk,bl=bn,bo,bp end end end if not bj then W.mothStatus=
'Waiting for reachable ice moths'return false end W.mothStatus=
'Tracking ice moths'if not be()then return true end if R.inScene()then W.
mothStatus='Waiting for catch scene'return true end if bm<an or bm<(aI[bj]or 0)
then return true end if not aZ()then W.mothStatus=
'Native firing callback unavailable'return true end bi=workspace.CurrentCamera
if not bi or(bj.Position-bi.CFrame.Position).Magnitude<0.01 then return true end
local bn=bi.CFrame local bo=CFrame.lookAt(bn.Position,bj.Position)bi.CFrame=bo
local bp,bq=pcall(function()local bp,bq=aF(bi)local br,bs=aE(bi)if bp~=bj or not
bq or not M.canShoot(j,bq.Z)then return false end if br and bs and(bs-bn.
Position).Magnitude<(bq-bn.Position).Magnitude then return false end aJ[bj:
GetAttribute('FlyerId')]=bm aD()return true end)if bi.CFrame==bo then bi.CFrame=
bn end if not bp or not bq then aI[bj]=bm+0.5 W.mothStatus=bp and
'Waiting for a clear moth shot'or'Moth shot interrupted; retrying'return true
end W.mothShots+=1 W.mothStatus='Shooting ice moths'W.status=W.mothStatus an=bm+
math.max(0.35,tonumber(bj:GetAttribute('ShotGap'))or(L.ShotCooldown+0.05))aI[bj]
=bm+0.8 return true end local function bi()if not be()then return end local bj=
a4()local bk=K.MaxPets or K.BagHolds if type(bk)=='number'and#Q.state.Pets>=bk
then W.status='Animal inventory is full'return end if not bj then W.status=
'Selected zone is out of range'return end W.zone=bj a5(bj)if T.isPlaying()then W
.status='Catch animation'return end if os.clock()<aw then W.status=
'Manual shooting'return end if as and os.clock()<at then W.status=
'Waiting for catch result'return end as=nil local bl,bm=a6(bj)if not bl then W.
status='Waiting for a suitable animal'return end W.target,W.targetIncome=bl.Name
,bm W.status='Target '..bl.Name..' / base $'..tostring(bm)..'/s'if os.clock()<an
then return end local bn=L.pose(bl,workspace:GetServerTimeNow())if not bn then
return end if not aZ()then W.status='Auto snipe needs native callback access'
return end local bo=workspace:FindFirstChild('HerdView')local bp for bq,br in
ipairs(bo and bo:GetChildren()or{})do if br:IsA('Model')and br:GetAttribute(
'HerdId')==bl.Id then bp=br break end end if not bp then W.status=
'Waiting for target model'return end local bq=bp:FindFirstChild('Hitbox')local
br=bq and bq:IsA('BasePart')and bq.Position or bp:GetPivot().Position local bs=
workspace.CurrentCamera if not bs or(br-bs.CFrame.Position).Magnitude<0.01 then
return end local bt=bs.CFrame local bu=CFrame.lookAt(bt.Position,br)bs.CFrame=bu
local bv,bw=pcall(function()local bv=aE(bs)if bv and bv:GetAttribute('HerdId')==
bl.Id then aD()return true end return false end)if bs.CFrame==bu then bs.CFrame=
bt end if not bv then error(bw)end if not bw then af[bl.Id]=os.clock()+1 W.
status='Waiting for a clear shot'return end av=os.clock()+1 W.shots+=1 an=os.
clock()+math.max(D.shotInterval,L.ShotCooldown+0.05)af[bl.Id]=os.clock()+8 as,at
=bl.Id,os.clock()+5 end local function bj()local bk=k:FindFirstChild(
'AfkStation')local bl=bk and bk:FindFirstChild('Tap')local bm=bl and bl:
FindFirstChild('Button')if not bk or not bk.Enabled or not bm or not bm:IsA(
'GuiButton')or not bm.Visible or not bm.Active then return end am=os.clock()+0.5
if type(filtergc)=='function'and type(debug.getupvalues)=='function'then for bn,
bo in ipairs(filtergc('function',{Name='tapped'},false))do if getfenv(bo).script
==I:FindFirstChild('AfkStation')then local bp=false for bq,br in pairs(debug.
getupvalues(bo))do if type(br)=='function'and debug.info(br,'n')=='finish'then
for bs,bt in pairs(debug.getupvalues(br))do if bt==bm then bp=true end end end
end if bp then bo()W.boosts+=1 am=os.clock()+O.Boost.Cooldown+0.1 return end end
end end if type(getconnections)~='function'then W.status=
'Auto boost requires button callback access'return end for bn,bo in ipairs(
getconnections(bm.Activated))do local bp=bo.Function if type(bp)=='function'then
local bq,br=pcall(getfenv,bp)if bq and br.script==I:FindFirstChild('AfkStation')
then bp()W.boosts+=1 am=os.clock()+O.Boost.Cooldown+0.1 return end end end end
local bk,bl=nil,0 local bm,bn=nil,0 local function bo()if not D.fastCatches or(
not D.autoSnipe and not D.autoTrain)or os.clock()<ax then return end ax=os.
clock()+0.8 if type(filtergc)=='function'and type(debug.getprotos)=='function'
and type(debug.getconstants)=='function'and type(debug.getupvalues)=='function'
then local bp,bq=pcall(function()if os.clock()>=bl then bl=os.clock()+3 local bp
={}for bq,br in ipairs({'clickToContinue','offerSkip'})do for bs,bt in ipairs(
filtergc('function',{Name=br},false))do if getfenv(bt).script==I:FindFirstChild(
'ShotCutscene')then for bu,bv in ipairs(debug.getprotos(bt))do local bw=debug.
getconstants(bv)if table.find(bw,'KeyCode')and table.find(bw,'MouseButton1')then
table.insert(bp,{line=debug.info(bv,'l'),skip=br=='offerSkip'})end end end end
end bk=#bp>0 and bp or nil end local bp=false for bq,br in ipairs(bk or{})do for
bs,bt in ipairs(filtergc('function',{StartLine=br.line},false))do if getfenv(bt)
.script==I:FindFirstChild('ShotCutscene')then local bu=debug.getupvalues(bt)
local bv,bw,bx=false,nil,nil for by,bz in pairs(bu)do if br.skip then if type(bz
)=='table'and typeof(bz.prompt)=='Instance'and bz.prompt.Parent and not bz.cover
then bv,bw=true,bz end elseif bz==false then bv,bx=true,by end end if bv then
local by=pcall(bt,{KeyCode=Enum.KeyCode.Space,UserInputType=Enum.UserInputType.
Keyboard},false)local bz=by and(br.skip and bw and bw.cover~=nil or not br.skip
and bx~=nil and debug.getupvalues(bt)[bx]==true)if bz then W.skipState=br.skip
and'Skip requested'or'Continue requested'end bp=bz or bp end end end end return
bp end)if bp and bq then W.continues=(W.continues or 0)+1 bn=os.clock()if not bm
or os.clock()-bm<6 then return end end end if type(keypress)~='function'or type(
keyrelease)~='function'then return end if type(isrbxactive)=='function'and not
isrbxactive()then return end if d:GetFocusedTextBox()then return end if not T.
isPlaying()then return end keypress(32)W.skipState=
'Retrying native continue input'W.skipFallbacks=(W.skipFallbacks or 0)+1 ay=true
task.wait(0.04)keyrelease(32)ay=false end local bp=game:GetService('Lighting')
local bq,br=false,false local bs,bt,bu={},{},1 local function bv()for bw,bx in
pairs(bs)do for by,bz in pairs(bx)do pcall(function()if bw[by]==bz.applied then
bw[by]=bz.original end end)end end table.clear(bs)bt,bu={},1 end local function 
bw(bx,by,bz)local bA,bB=pcall(function()return bx[by]end)if not bA or bB==bz
then return end if pcall(function()bx[by]=bz end)then bs[bx]=bs[bx]or{}bs[bx][by
]={original=bB,applied=bz}end end local function bx(by)if by:IsA(
'ParticleEmitter')or by:IsA('Trail')or by:IsA('Beam')or by:IsA('PostEffect')then
bw(by,'Enabled',false)elseif by:IsA('BasePart')then bw(by,'CastShadow',false)end
end local function by(bz)if bq then bx(bz)end end aV(workspace.DescendantAdded,
by)aV(bp.DescendantAdded,by)aV(workspace.DescendantRemoving,function(bz)bs[bz]=
nil end)aV(bp.DescendantRemoving,function(bz)bs[bz]=nil end)local function bz()
if D.fpsBoost~=bq then bq=D.fpsBoost if bq then bw(bp,'GlobalShadows',false)bt=
workspace:GetDescendants()for bA,bB in ipairs(bp:GetDescendants())do table.
insert(bt,bB)end bu=1 else bv()end end if bq then for bA=1,500 do local bB=bt[bu
]if not bB then break end bt[bu]=false bu+=1 if bB.Parent then bx(bB)end end if
bu>#bt then bt,bu={},1 end end if D.disable3D~=br then local bA=pcall(function()
g:Set3dRenderingEnabled(not D.disable3D)end)if bA then br=D.disable3D else D.
disable3D=false end end aO:SetAttribute('FPSBoost',bq)aO:SetAttribute(
'RenderingDisabled',br)end local function bA()bz()if not j:GetAttribute(
'DataLoaded')or not a1()then W.status='Waiting for character and data'return end
if j:GetAttribute('AfkTraining')and D.autoBoost and os.clock()>=am then bj()end
if T.isPlaying()then if not bm then bm=os.clock()bn=os.clock()W.skipState=
'Waiting for skip or continue prompt'end bo()else bm=nil end if os.clock()<aw
and R.isActive()then W.status='Manual shooting'return end if T.isPlaying()or U.
isBlack()or(V.active()and not j:GetAttribute('AfkTraining')and not R.isActive())
or os.clock()<av then W.status=T.isPlaying()and(W.skipState or'Catch animation')
or'Waiting for the game to return control'return end local bB=bh()if bB then aK=
true return end if aK then aK=false if not D.autoSnipe and R.isActive()and aM
then R.exit()aM=false end end a9()aY()if ba()then return end if bc()then return
end if D.autoTrain and D.autoSnipe then local bC=ai=='Train'and D.trainSeconds
or D.snipeSeconds local bD=ai=='Train'and j:GetAttribute('AfkTraining')or ai==
'Snipe'and R.isActive()if not ak and bD then ak=true aj=os.clock()end if ak and
os.clock()-aj>=bC then ai=ai=='Train'and'Snipe'or'Train'ak=false end elseif D.
autoSnipe then ai='Snipe'ak=false elseif D.autoTrain then ai='Train'ak=false
else W.status='Ready'aM=false if aN and j:GetAttribute('AfkTraining')then H.
AfkLeave:FireServer()aN=false end return end if ai=='Train'then bd()else bi()end
end function W.cleanup()if not W.active then return end W.active=false if br
then pcall(function()g:Set3dRenderingEnabled(true)end)end bv()if ay and type(
keyrelease)=='function'then pcall(keyrelease,32)ay=false end for bB,bC in
ipairs(ad)do bC:Disconnect()end if ag and coroutine.status(ag)~='dead'then task.
cancel(ag)end if ah and coroutine.status(ah)~='dead'then task.cancel(ah)end aM=
false if aN and j:GetAttribute('AfkTraining')then pcall(function()H.AfkLeave:
FireServer()end)end aO:Destroy()end local bB=Instance.new('BindableFunction')bB.
Name='Cleanup connected tools'bB.OnInvoke=W.cleanup bB.Parent=aO local bC=i if
bC and type(bC.onCleanup)=='function'then bC.onCleanup(W.cleanup)end ag=task.
spawn(function()while W.active do local bD,bE=pcall(bA)if not bD then W.status=
'Retrying / '..tostring(bE)warn('ZeroH Animal Sniper: '..tostring(bE))task.wait(
3)end if W.active then aO:SetAttribute('AutoTrain',D.autoTrain)aO:SetAttribute(
'Phase',ai)aO:SetAttribute('AutoSnipe',D.autoSnipe)aO:SetAttribute(
'AutoIceMoths',D.autoIceMoths)aO:SetAttribute('MothStatus',W.mothStatus)aO:
SetAttribute('MothShots',W.mothShots)aO:SetAttribute('MothCatches',W.mothCatches
)aO:SetAttribute('MothShards',W.mothShards)aO:SetAttribute('FastCatches',D.
fastCatches)aO:SetAttribute('Continues',W.continues or 0)aO:SetAttribute(
'SkipFallbacks',W.skipFallbacks or 0)aO:SetAttribute('CatchSeconds',bm and os.
clock()-bm or 0)aO:SetAttribute('SkipIdleSeconds',bm and os.clock()-bn or 0)aO:
SetAttribute('SkipState',W.skipState or'')aO:SetAttribute('Status',W.status)aO:
SetAttribute('Shots',W.shots)aO:SetAttribute('Catches',W.catches)aO:
SetAttribute('Boosts',W.boosts)aO:SetAttribute('Purchases',W.purchases)aO:
SetAttribute('Sold',W.sold)local bF=math.max((os.clock()-Y)/60,1/60)local bG=
math.max((j:GetAttribute('ScopePoints')or Z)-Z,0)aO:SetAttribute('Rewards',W.
rewards or 0)aO:SetAttribute('SessionPoints',bG)aO:SetAttribute(
'CatchesPerMinute',W.catches/bF)aO:SetAttribute('Target',W.target or'')aO:
SetAttribute('TargetPriority',D.priority)aQ.Text=D.sessionStats and string.
format([[%s
%d catches / %d sold / +%d points / %.1f catches per minute]],W.
status,W.catches,W.sold,bG,W.catches/bF)or W.status aQ.Visible=D.showHUD end
task.wait(aK and 0.05 or 0.2)end end)return W end C[10770730129]=function(aa)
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
Magnitude)local bD=az.nativeHeaderLob and 1.45 or 1.05 az.headerIntent=bB az.
headerMotion=bB.Magnitude>0.1 and bB.Unit*math.min(bC,40)or Vector3.zero az.
headerDirection=az.headerMotion.Magnitude>0.1 and az.headerMotion.Unit or bx
local bE=bB.Magnitude>0.1 and bB.Unit*aj.headerTarget(bB.Magnitude,bC)or Vector3
.zero az.headerWindow=bD az.headerSearch={motion=az.headerMotion,direction=az.
headerDirection,target=bE,vertical=a5,nativeLob=az.nativeHeaderLob}local bF,bG=
pcall(aR,{intent='Lob',charge=az.nativeHeaderLob and 0.12 or 0,view=by,maxLead=
bD,families={'Header','RunningHeader','JumpHeader'}},bz,0.016)if bF and bG and
bG.family.header and typeof(bG.plan.vel)=='Vector3'then local D=bB.Magnitude>0.1
and bB.Unit*bc(bG.plan.vel).Magnitude or Vector3.zero if D.Magnitude>40 then D=D
.Unit*40 end if az.nativeHeaderLob then az.headerMotion=D elseif(D-az.
headerMotion).Magnitude>1 then az.headerMotion=D az.headerDirection=D.Magnitude>
0.1 and D.Unit or bx az.headerSearch={motion=D,direction=az.headerDirection,
target=bB,vertical=a5}bF,bG=pcall(aR,{intent='Lob',charge=0,view=by,maxLead=1.05
,families={'Header','RunningHeader','JumpHeader'}},bz,0.016)end end az.
headerWindow=nil az.headerSearch=nil if not bF then az.lastHeaderError=tostring(
bG)end if bF and bG and bG.family.header and not(bG.family.bicycle or bG.family.
dive)and bG.plan.t-bz<=bD+0.02 then bA=bG az.headerPlans=(az.headerPlans or 0)+1
az.headerLaunchSpeed=az.headerMotion.Magnitude end if not bA then az.
headerMotion=nil local D,E=av.freeState()if typeof(D)=='Vector3'then local F=D.Y
-(av.groundBallY(D)-0.84)if F>=at.Rules.Header.MinBallHeight or F>=2.5 and
typeof(E)=='Vector3'and E.Y>0 then return false,'Waiting for a reachable header'
end end end end if not bA then bA=aR({intent='Lob',charge=0,view=by,maxLead=0.7,
families=bq and{'VolleyPush','VolleyPass','SideVolley','Volley','RunningHeader',
'Header'}or{'VolleyPass','VolleyPush','Volley','SideVolley'}},bz,0.016)end end
if not bA then return false,'No reachable lob contact yet'end if(bA.family.
header and not(bq or az.chain and al.chainHeaders~=false))or bA.family.bicycle
or bA.family.dive then return false,'Wait for a foot contact'end az.
headerContact=bA.family.header==true aN=bc(bs.AssemblyLinearVelocity)aO=bs.
CFrame.LookVector if az.bicycle then local bB=aK and aK.LookVector or bs.CFrame.
LookVector local bC,bD=aj.bicycleMotion(aN.X,aN.Z,bB.X,bB.Z)az.bicycleMotion=
Vector3.new(bC,0,bD)aN=az.bicycleMotion end local bB={family=bA.family,charge=0,
foot=bA.plan.leg,from=bA.plan.ball,groundY=av.groundBallY(bA.plan.ball),P=at.
Flight.params(bt),rng=Random.new(42)}bB=bn(bB,bs,az.chain,bq)bA.aim=bB.aim bA.
charge=bB.charge bA.pick.straight=true bA.pick.exact=false bA.pick.errorScale=0
bA.pick.maxLaunch=nil bA.paceAs=(bB.pace or 1)<0.999 and bB.pace or false local
bC=ao.solve(bB)bC.spin=Vector3.zero local bD=at.Flight.simulate(bB.from,bC.vel,
bC.spin,0,bB.P,bB.groundY,3)local bE=0 local bF,bG for D=2,bD.n do local E=bD.
pos[D].Y-(bB.groundY-0.84)bE=math.max(bE,E)if not bF and bD.vel[D].Y<0 and E<=((
bq or az.headerContact)and math.max(8,bB.from.Y-bB.groundY)or 9.6)and E>=((bq or
az.headerContact)and 2 or 8)then bF=(D-1)*at.Flight.STEP bG=bD.pos[D]end end if
not bF or bE>31 or bE<((bq or az.headerContact)and 5 or 9)then return false,
'No controlled self-lob path'end local D=bc(bG-bA.plan.ball).Magnitude local E=
az.headerContact and az.headerMotion or az.lobMotion or bc(bs.
AssemblyLinearVelocity)local F=E.Magnitude*bF local G=(az.chain or az.bicycle or
az.lobMotion)and math.max(25,F+6)or 25 az.pathCheck={distance=D,maximum=G,speed=
E.Magnitude,header=az.headerContact}if D>G then return false,
'The lob would travel too far'end if not ak.active or not am:IsAllowed()or ap.
Character~=br then return false,'Setup cancelled'end az.prediction={height=bE,
dropTime=bF,distance=D,position=bG,flightTime=bD.landT or 2}az.recovering=bq==
true aD=br aH=bt:GetAttribute('KickFlight')aG=bA.plan.t aI=bA.plan.ball aM=bA.id
aP=bA.family.name aF=os.clock()aE='contact'az.busy=true aJ=nil if az.
headerContact then az.headerPending=true az.headerFamily=bA.family.name az.
headerWindow=az.nativeHeaderLob and 1.45 or 1.05 az.headerSearch={motion=az.
headerMotion or bd(bs),direction=az.headerDirection or bx,target=az.headerIntent
or bd(bs),vertical=a5,nativeLob=az.nativeHeaderLob}end az.holdUntil=os.clock()+
math.max(2.5,(bA.plan.t-bz)+az.prediction.flightTime+0.5)az.status=az.
headerContact and'Chain: preparing a soft header'or bq and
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
local bC=bv:FindFirstChild('ControllerManager')local bD=bc(bw.
AssemblyLinearVelocity)if bD.Magnitude<0.75 and bC and bC.MovingDirection.
Magnitude>0.2 then bD=bc(bC.MovingDirection)*bC.BaseMoveSpeed end if bD.
Magnitude>18 then bD=bD.Unit*18 end if bD.Magnitude<0.75 then bD=Vector3.zero
end az.bicycleMotion=bD if bz and bx.Position.Y-av.groundBallY(bx.Position)>=5
then az.rainbowReleased=bg(bv,bx,bz)and ax.busy()or false aE='airborne'az.busy=
false az.status='Using your airborne ball for the bicycle'return true end az.
bicycleSetup='lob'aE='queued'az.requestUntil=os.clock()+1.8 az.alignUntil=os.
clock()+0.1 az.touches=0 az.status='Aligning self-bicycle setup'return true end
if bq=='lob'then local bv,bw,bx,by,bz=bf()if bw and bx and(by or bz)and bv:
GetAttribute('Role')=='Outfield'then aD=bv az.lobMotion=bd(bw)az.stabilizing=
true bb()aE='queued'az.requestUntil=os.clock()+1.8 az.alignUntil=os.clock()+0.1
az.touches=0 az.status='Preparing moving self-lob'return true end end az.touches
=0 local bv,bw=bp(bq)if not bv and bq=='lob'and(bw==
'No reachable lob contact yet'or bw=='Let the current setup finish')then local
bx,by,bz,bA,bB=bf()if by and(bA or bB)and bx:GetAttribute('Role')=='Outfield'
then aD=bx aE='queued'az.requestUntil=os.clock()+1.4 az.status=
'Lob queued; waiting for a foot contact'return true end end return bv,bw end)az.
checking=false if not aE then az.busy=false end if not bv then az.bicycle=false
az.stabilizing=false ba()bj(bw or'Setup unavailable')end return bv end local 
function bq(br,bs)bi(br)if not aR then return end local bt=workspace:
GetServerTimeNow()local bu=aR({intent='Shoot',charge=1,maxLead=0.65,families={
'Bicycle','SideVolley','Volley','DivingHeader','JumpHeader','Header'}},bt,0.016)
if not bu or bu.plan.t-bt>0.8 or bu.plan.t-bt<0.08 then return end return ao.
finishReady(bu)and bu.family.label or nil end local function br()if not az.busy
and not az.chain and not az.bicycle then if aE=='airborne'and os.clock()>=az.
holdUntil then bj('Ready')end return end local bs,bt,bu,bv,bw=bf()local bx if
not ak.active then bx='Controls unloaded'elseif not am:IsAllowed()then bx=
'Validate your ZeroH key'elseif bs~=aD or not bt then bx=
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
>2)if(bB or bC)and os.clock()>=(az.replanAt or 0)then local bD=false if aU then
for bE,bF in pairs(debug.getupvalues(aU))do if type(bF)=='table'and bF.id==aM
and bF.plan and not bF.struck then aU(true)bD=true break end end end if bD then
aE='airborne'az.busy=false az.recovering=false az.headerContact=false az.
headerPending=false az.headerFamily=nil az.headerWindow=nil az.headerSearch=nil
aA=os.clock()+(by and 0.04 or 0.08)az.replanAt=os.clock()+(by and 0.14 or 0.35)
az.replans=(az.replans or 0)+1 az.status='Chain: replanning after your turn'
return end end end local bz=at.Flight.decode(bu:GetAttribute('KickFlight'))if bu
:GetAttribute('KickFlight')~=aH and bz and bz.by==bs:GetAttribute('DribbleId')
and bl(bz.family)and bz.t>=aG-0.08 and bz.vel.Y>=((az.recovering or az.
headerContact)and 8 or 28)then local bA=au.decode(bu:GetAttribute(au.ATTR))local
bB=bA and bA.pos.Y-(av.groundBallY(bA.pos)-0.84)or 0 local bC=az.chain and al.
chainHeaders~=false local bD=bA and(bA.kind=='check'or bC and bA.kind=='kick')
and bA.vel.Y>-8 if bC and bA and bA.by==bs:GetAttribute('DribbleId')and(bA.kind
=='check'or bA.kind=='kick')then local bE,bF=av.freeState()if typeof(bE)==
'Vector3'and typeof(bF)=='Vector3'then bB=bE.Y-(av.groundBallY(bE)-0.84)bD=bF.Y>
-8 end end if aj.lobReady({mine=aJ~=nil and bw and bA and bA.by==bs:
GetAttribute('DribbleId'),vertical=bz.vel.Y,minVertical=(az.recovering or az.
headerContact)and 8 or 28,age=aJ and os.clock()-aJ or 0,height=bB,rising=bD})
then if az.headerContact then az.headers=(az.headers or 0)+1 az.headerStreak=(az
.headerStreak or 0)+1 az.bestHeaderStreak=math.max(az.bestHeaderStreak or 0,az.
headerStreak)elseif az.chain then az.headerStreak=0 end az.lobs+=1 az.status=az.
bicycle and'Lob confirmed; finding bicycle contact'or az.headerContact and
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
if bB and not az.lobHandoff and aU then for bD,bE in pairs(debug.getupvalues(aU)
)do if type(bE)=='table'and bE.id==aM and bE.struck==true then aU(false)a3=math.
max(a3,workspace:GetServerTimeNow()+0.85)aw.holdFree(a3)az.lobHandoff=true az.
lobHandoffs=(az.lobHandoffs or 0)+1 break end end end local bD=aE=='airborne'or
bC local bE=(az.busy and not bC)or(ax.busy()and not az.rainbowReleased)or
require(as.KickClient).cancellable()or not bA or(bA.body and bA.body.active)or
bs:GetAttribute('BodyState')~='Animated'local bF,bG az.bicycleWaiting={phase=aE,
busy=bE,ownFree=bw==true}if bD and bw and not bE then bi(bt)local D=ao.
bicycleView(bt)if aR and D then bt.CFrame=CFrame.lookAt(bt.Position,bt.Position+
bc(D.LookVector))local E={}az.bicycleWhy=E local F=os.clock()for G,H in ipairs({
true,false})do az.findRising=H for I,J in ipairs({0.65,1,1.45})do az.findWindow=
J bF=aR({intent='Shoot',charge=1,minLead=0.16,maxLead=J,view=D,families={
'Bicycle'},why=E},workspace:GetServerTimeNow(),0.016)bG=bF and ao.bicyclePlan(bF
)if bG then break end end if bG then break end end az.findWindow=nil az.
findRising=nil if not bG and ao.bicycleFallback then bF=aR({intent='Shoot',
charge=1,minLead=0.16,maxLead=1.45,view=D,families={'Bicycle'}},workspace:
GetServerTimeNow(),0.016)bG=bF and ao.bicycleFallback(bF)end az.planningSeconds=
os.clock()-F end end local D,E=av.freeState()local F=aE=='airborne'and E and E.Y
<=0 and bu.Position.Y-av.groundBallY(bu.Position)<4 local G,H=aj.bicycle({
interrupted=not bv and not bw and bu:GetAttribute('Possessor')~=0,confirmed=bz,
expired=os.clock()>az.bicycleDeadline,finishing=aE=='bicycleFinish',lobReady=bD,
busy=bE,contact=bF~=nil,safeGoal=bG~=nil,lead=bF and bF.plan.t-workspace:
GetServerTimeNow()or 0})if F then az.cancel(
'Missed bicycle contact; use your nearby ball to retry')elseif G=='done'then az.
bicycles+=1 az.cancel(H)elseif G=='stop'then az.cancel(H)elseif G=='finish'then
az.finishPlan=bG bF.aim={kind='Point',point=bG.target,dir=bc(bG.target-bF.plan.
ball).Unit,atGoal=true}bF.charge=1 bF.pick.errorScale=0 bF.pick.straight=true bF
.pick.exact=false bF.paceAs=false aE='bicycleFinish'aM=bF.id aG=bF.plan.t aL=bu:
GetAttribute('KickFlight')az.busy=false az.contactRising=bF.plan.ballVel and bF.
plan.ballVel.Y>0 or false az.contactLead=bF.plan.t-workspace:GetServerTimeNow()
az.status=bG.nativeFallback and'Bicycle contact scheduled; native goal aim'or
'Bicycle contact scheduled; silent goal aim'az.bicycleAttempts=(az.
bicycleAttempts or 0)+1 bk()aS(bF)end return end if not az.chain then return end
local by=not bv and not bw and bu:GetAttribute('Possessor')~=0 local bz if not
az.busy and bw then bz=bq(bt,bu)end local bA=al.chainSetupStyle or'Mixed'local
bB=bd(bt)local bC=az.lastLaunch and az.lastLaunch.direction local bD=bC and bB.
Magnitude>=10 and(bB.Unit.X*bC.X+bB.Unit.Z*bC.Z)<0.35 local bE=bA=='Rainbow'or(
bA=='Mixed'and(az.touches==0 or bD and os.clock()-(az.lastRainbowAt or-10)>2.5)
and bB.Magnitude>=10)local bF,bG=aj.chain({interrupted=by,finish=bz~=nil,expired
=az.deadline~=nil and os.clock()>az.deadline,touches=az.touches,busy=az.busy or
ax.busy(),cooling=os.clock()<aA,possession=bv,ownFreeBall=bw,near=bc(bu.Position
-bt.Position).Magnitude<22,rainbow=bE,stopForFinish=false})if bF=='ready'then az
.cancel('Ready for '..bz..' - press Shoot')az.holdUntil=os.clock()+3 elseif bF==
'stop'then az.cancel(bG)elseif bF~='wait'then local D,E=bp(bF)if not D then az.
status=E or'Waiting for a reachable setup'aA=os.clock()+(al.chainHeaders~=false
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
AssemblyLinearVelocity local bC=bc(bB)local bD=aj.sprintSpeed(bC.Magnitude,bs)if
bC.Magnitude>bD then bC=bC.Unit*bD bu.AssemblyLinearVelocity=Vector3.new(bC.X,bB
.Y,bC.Z)end return end local bB=bc(bz.LookVector).Unit local bC=(az.
bicycleMotion or Vector3.zero)/math.max(by.BaseMoveSpeed,1)if bA then local bD,
bE,bF=av.freeSim()if bD then if not a0 or bF~=a2 or os.clock()>=(a1 or 0)then a0
=at.Flight.simulate(bD.pos,bD.vel,bD.spin,bD.t,at.Flight.params(bv),av.
groundBallY(bD.pos),1.5)a2=bF a1=os.clock()+0.05 az.guideForecasts=(az.
guideForecasts or 0)+1 end az.guideIntercept=nil for bG=0.16,1.45,0.05 do local
D=at.Flight.sample(a0,bD.t+bG)local E=D.Y-(av.groundBallY(D)-0.84)if E<=11.5 and
E>=8 then local F=D+bB*(at.Rules.Bicycle.Reach*math.sin(at.Rules.Bicycle.Lean))-
bB:Cross(Vector3.yAxis)*at.Rules.Bicycle.HipSide local G=bc(F-bu.Position)local
H,I=aj.bicycleIntercept(G.X,G.Z,bG,math.min(20,by.BaseMoveSpeed))if H then bC=
Vector3.new(H,0,I)/math.max(by.BaseMoveSpeed,1)az.guideIntercept={lead=bG,
distance=G.Magnitude,speed=math.sqrt(H*H+I*I)}break end end end end end aW=bC aX
=bB by.MovingDirection=bC by.FacingDirection=bB if bA then local bD=bC*math.min(
by.BaseMoveSpeed,20)local bE=bu.AssemblyLinearVelocity local bF=bc(bE):Lerp(bD,
0.65)bu.AssemblyLinearVelocity=Vector3.new(bF.X,bE.Y,bF.Z)end end function az.
recover()if not az.chain or az.busy or az.bicycle or os.clock()<(az.recoveryAt
or 0)then return false end az.recoveryAt=os.clock()+0.6 az.recovering=true local
bs,bt=bh(function()return bp('recover')end)if not bs then az.recovering=false az
.status=bt or'Waiting for a recovery touch'end return bs end function az.
findBicycle(bs,bt)if not az.findWindow then return bs(bt)end local bu=table.
clone(bt)bu.maxLead=math.min(bt.maxLead or 1.45,az.findWindow)if not az.
findRising then return bs(bu)end local bv,bw for bx=bu.minLead or 0.16,bu.
maxLead,1/60 do local by,bz=bu.ballAt(bu.now+bx)if bz.Y<=0 then break end local
bA=by.Y-bu.pitchY if bA>=at.Rules.Bicycle.MinBallHeight and bA<=at.Rules.Bicycle
.MaxBallHeight then bv=bv or bx bw=bx end end if not bv then return nil end bu.
minLead=bv bu.maxLead=bw local bx=bs(bu)if bx and bx.ballVel and bx.ballVel.Y>0
then return bx end return nil end function az.findHeader(bs,bt)if not az.
headerWindow then return bs(bt)end local bu=table.clone(bt)bu.maxLead=math.min(
bt.maxLead or 1.2,az.headerWindow)local bv=az.headerSearch if bv and bv.
nativeLob then local bw=bv.direction local bx if az.headerPending and aD==ap.
Character then local by=be(aD)local bz=by and bd(by)if bz then bx=bz end if bz
and bz.Magnitude>0.1 then bw=bz.Unit end end if bw then bu.aimDir=bw bu.aimPoint
=nil end local by=bs(bu)if not by and bu.canTurn~=false then local bz=table.
clone(bu)bz.canTurn=false by=bs(bz)end if by and bw then az.headerDirection=bw
if bx then az.headerIntent=bx end az.headerSearch=table.clone(bv)az.headerSearch
.direction=bw end return by end local bw if bv and az.headerPending and aD==ap.
Character then local bx=be(aD)if bx then bw=bd(bx)local by=bw.Magnitude>0.1 and
bw.Unit*bv.motion.Magnitude or Vector3.zero local bz=bw.Magnitude>0.1 and bw.
Unit*aj.headerTarget(bw.Magnitude,bc(bx.AssemblyLinearVelocity).Magnitude)or
Vector3.zero bv={motion=by,direction=bw.Magnitude>0.1 and bw.Unit or bv.
direction,target=bz,vertical=a5}end end if bv then local bx=bv.motion.Magnitude
bu.canTurn=false bu.aimDir=bv.direction bu.aimPoint=nil bu.outLaunch=math.atan2(
bv.vertical,bx)bu.outSpeed=math.sqrt(bx*bx+bv.vertical*bv.vertical)if typeof(bv.
target)=='Vector3'then bu.target=bv.target bu.topSpeed=math.max(bu.topSpeed or 0
,bv.target.Magnitude)end end local function bx(by)local bz=bs(by)local bA=bv and
bv.target if bz and typeof(bA)=='Vector3'and typeof(bz.vel)=='Vector3'and not aj
.headerApproach(bz.vel.X,bz.vel.Z,bA.X,bA.Z)then local bB=table.clone(by)bB.
minLead=math.max(by.minLead or 0,bz.t-by.now+1/30)bz=bB.minLead<=bB.maxLead and
bs(bB)or nil if bz and typeof(bz.vel)=='Vector3'and not aj.headerApproach(bz.vel
.X,bz.vel.Z,bA.X,bA.Z)then bz=nil end end return bz end local function by(bz,bA)
if not bv or type(bz.ballAt)~='function'or type(bz.now)~='number'or type(bz.
pitchY)~='number'then return bx(bz)end local bB=aj.headerWindows(bz.minLead or
0.08,bz.maxLead or 1.05,function(bB)local bC=bz.ballAt(bz.now+bB)return bC.Y-bz.
pitchY end,bA)for bC,bD in ipairs(bB)do local bE=table.clone(bz)bE.minLead=bD[1]
bE.maxLead=bD[2]local bF=bz.ballAt(bz.now+(bD[1]+bD[2])*0.5)local bG=bv.motion.
Magnitude local D=aj.headerVertical(bF.Y-bz.pitchY,at.Flight.params(av.getBall()
).gravity,bG,false)bE.outLaunch=math.atan2(D,bG)bE.outSpeed=math.sqrt(bG*bG+D*D)
local E=bx(bE)if E then return E end end end local bz=by(bu)if not bz and bv
then local bA=table.clone(bu)bA.canTurn=true bz=by(bA)end if not bz and bv and
type(bu.ballAt)=='function'and type(bu.now)=='number'and type(bu.pitchY)==
'number'then bz=by(bu,13.6)if not bz then local bA=table.clone(bu)bA.canTurn=
true bz=by(bA,13.6)end end if bz and bw then az.headerMotion=bv.motion az.
headerDirection=bv.direction az.headerSearch=bv az.headerIntent=bw end return bz
end function az.feedback()local bs=az.prediction local bt=az.status..
'\n\nChain  '..(az.chain and'On'or'Off')..' / '..az.touches..' touches'bt..=
'\nHeaders  '..(az.headers or 0)..' / Recoveries  '..(az.recoveries or 0)bt..=
'\nIn a row  '..(az.chain and(az.headerStreak or 0)or 0)..' / Best  '..(az.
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
'Shoot'and b:IsAllowed()and aK.inShootingRange and aK.inShootingRange()end local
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
end function aK.enforceFullCharge()if not aa.silentGoal or not b:IsAllowed()or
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
local bD=(bC-bw.from.X)*by.out local bE=bD>0 and{from=bw.from,dir=Vector3.new(by
.out,0,0),dist=bD+0.0001}or nil local bF=ax.Flight.simulate(bw.from,bx.vel,bx.
spin,0,bw.P,bw.groundY,4,bE)local bG,D,E for F=2,bF.n do local G,H=bF.pos[F-1],
bF.pos[F]if(G.X-bC)*by.out<=0 and(H.X-bC)*by.out>0 then local I=(bC-G.X)/(H.X-G.
X)bG=G:Lerp(H,I)D=(F-2+I)*ax.Flight.STEP E=F break end end if not bG or bG.Y<by.
ground+bB or bG.Y>by.top-bB or math.abs(bG.Z-by.z)>by.halfWidth-bB then return
nil end local F=math.huge local G=ad.tight(by,bw.from)if G then local H=bB+(by.
top-by.ground)/40.8+0.2 for I=2,E do local J=bF.pos[I-1]local K=I==E and bG or
bF.pos[I]if math.min(math.abs(J.X-by.x),math.abs(K.X-by.x))<H or(J.X-by.x)*(K.X-
by.x)<=0 then F=math.min(F,ad.frameMargin(J,K,by,bB))end end if F<0.12 then
return nil end end local H,I=20,20 if bz or aa.automatic or bw._legitActive or
aa.avoidKeeper then for J,K in ipairs(bA or bu(by))do local L,M,N=K.position,K.
velocity,K.keeper local O=L+M*math.min(D,0.45)if N and math.abs(L.X-by.x)<40
then local P=Vector3.new(O.X,math.clamp(bG.Y,O.Y-2.8,O.Y+3.2),O.Z)local Q=2+math
.clamp((D-0.18)*7,0,9)I=math.min(I,(bG-P).Magnitude-Q)end H=math.min(H,(bG-O).
Magnitude)for P=2,math.min(bF.n,math.ceil(D/ax.Flight.STEP)),6 do local Q=(P-1)*
ax.Flight.STEP local R=L+M*math.min(Q,0.45)local S=bF.pos[P]local T=Vector3.new(
R.X,math.clamp(S.Y,R.Y-2.2,R.Y+2.3),R.Z)H=math.min(H,(S-T).Magnitude)if N and
math.abs(S.X-R.X)<35 then local U=Vector3.new(R.X,math.clamp(S.Y,R.Y-2.8,R.Y+3.2
),R.Z)local V=2+math.clamp((Q-0.18)*7,0,9)I=math.min(I,(S-U).Magnitude-V)end end
end if H<ay+1.25 and not bz then return nil end end return bG,D,H,bF,I,F end
function aK.evaluate(bw,bx,by)local bz=aN local bA=bk(bw.from)if not bA or bw.
family.header or bw.family.bicycle or bw.family.dive then return nil end local
bB=aK.legitActive(bw.from)local bC=bB and aK.legitContext(bA,bw.from)if aa.
legitMode then bw=table.clone(bw)bw._legitActive=bB end local bD=aa.automatic or
bB local bE=bD and ad.tight(bA,bw.from)local bF=(Vector3.new(bA.x,bw.from.Y,bA.z
)-bw.from).Magnitude>=75 local bG=bw.from.Z-bA.z local D=bD and math.abs(bG)>bA.
halfWidth*0.6 local E=bG>0 and-1 or 1 local F=math.min(70,ax.Rules.Server.
MaxSpin-5)local G=bB and math.clamp(aa.legitCurveStrength or F,0,F)or bD and F
or math.clamp(aa.curveStrength,0,F)local H=(bD or aa.autoCurve)and{0,-G*0.5,G*
0.5,-G*0.75,G*0.75,-G,G}or{0}local I=bD and{0.86,0.65,0.18}or{(aa.targetHeight
or 72)/100}local J={-1,1,0}if bE then H={0,-G*0.25,G*0.25,-G*0.5,G*0.5,-G,G}I={
0.86,0.65,0.35}J={E,E*0.75,E*0.35,-E,-E*0.75,0}end if by then H=(bD or aa.
autoCurve)and{0,-G*0.5,G*0.5,-G,G}or{0}I={bD and 0.86 or I[1]}J={-1,1}if bE then
H={0,-G*0.5,G*0.5,-G,G}I={0.82,0.5}J={E,E*0.65,-E,0}end end local K={}if bB then
K=ae.points(bC,bF,by)H=by and{0,-G,G}or{0,-G*0.35,G*0.35,-G*0.65,G*0.65,-G,G}
else for L,M in ipairs(I)do for N,O in ipairs(J)do K[#K+1]={side=O,height=M}end
end end if bw.previewOnly then K={{side=bC and bC.side or 0,height=bC and bC.
height or I[1]}}H={0,-G,G}end local L=aK.curveDirection()H=ae.directedCurves(H,L
,G,by)local M,N local O={}local P=(bD or aa.avoidKeeper)and bu(bA)or nil local Q
=os.clock()for R,S in ipairs(H)do if aK.curveDirection()~=L then return nil end
for T,U in ipairs(K)do local V,W=U.height,U.side if not aK.active or bz~=aN then
return nil end if bw.idleWarm and(ap:IsMouseButtonPressed(Enum.UserInputType.
MouseButton1)or aP and(aP.busy or aP.bicycle)or aK.extraActive)then return nil
end local X=bp(bA,W,math.clamp((bA.top-bA.ground)*V,2,bA.top-bA.ground-1.5))
local Y=bs(bw,X,S)local Z,_=pcall(bt,Y)if Z and _ and _.vel.Magnitude>0.1 then
local bH,bI,bJ,bK,bL,bM=bv(Y,_,bA,nil,P)aK.candidates+=1 if bH then local bN=(bH
.Y-bA.ground)/(bA.top-bA.ground)local bO=not bK.landT or bK.landT>=bI+(bB and
0.04 or-0.025)local bP=bK.rollAt and math.max(0,bI-bK.rollAt)or 0 local bQ=bD
and math.min(bJ,10)*0.35-bI*4 or bJ-bI*1.5-math.abs(S)*0.008 if bD and bL<20
then bQ+=math.clamp(bL,-6,bB and 6 or 12)*0.45 end if bD and not bB and bF and
bL<20 and S==0 then bQ-=1.4 end if bD and not bB and bN>=0.8 then bQ+=0.6 end if
bE then bQ+=math.min(bM,1.25)*0.35 end if bD and bF then bQ-=bP*5+(bO and 0 or
0.9)if bO and bN>=0.65 then bQ+=0.35 end end local bR,bS=0,0 if bB and S~=0 then
local bT=Vector3.new(bH.X-bw.from.X,0,bH.Z-bw.from.Z)if bT.Magnitude>0.01 then
local bU=Vector3.new(-bT.Z,0,bT.X).Unit for bV,bW in ipairs({0.25,0.5,0.75})do
local bX=math.clamp(math.floor(bI*bW/ax.Flight.STEP)+1,1,bK.n)bS=math.max(bS,
math.abs((bK.pos[bX]-bw.from):Dot(bU)))end end end if D then local bT=math.
clamp(math.floor(bI*0.5/ax.Flight.STEP)+1,1,bK.n)local bU=bK.pos[bT]local bV=
math.clamp((bU.X-bw.from.X)/(bH.X-bw.from.X),0,1)local bW=bw.from.Z+(bH.Z-bw.
from.Z)*bV bR=(bW-bU.Z)*math.sign(bG)if not bB then if math.sign(W)==E then bQ+=
bE and 0.45 or 1.15 end bQ+=math.clamp(bR,-4,4)*(bE and 0.04 or 0.12)end end
local bT={target=X,curve=S,point=bH,time=bI,clearance=bJ,score=bQ,path=not bB
and bK or nil,from=bw.from,family=bw.family.name,preview=aa.showTrajectory and
ah.sample(bK,bI,ax.Flight.STEP,bH)or nil,previewVel=_.vel,previewSpin=_.spin,
charge=bw.charge,created=os.clock(),height=bN,requestedHeight=V,airborne=bO,
rollingTime=bP,side=W,farCorner=math.sign(W)==E,bend=bR,visibleBend=bS,
keeperMargin=bL,tightAngle=bE,frameMargin=bM,legit=bB,legitKey=bC and bC.key,
curveDirection=L}table.insert(O,bT)if not M or bQ>M.score then M=bT end if S~=0
and(not N or bQ>N.score)then N=bT end end end if bx and os.clock()-Q>=0.0015
then aX:checkpoint()Q=os.clock()if P then P=bu(bA)end end end end if bB then
local bH=ae.choose(O,bC,bF,G)if bH then bH.created=os.clock()end return bH end
if bD and M then if bE then M.created=os.clock()return M end local bH,bI for bJ,
bK in ipairs(O)do if bK.curve~=0 and bK.height>=0.65 and bK.score>=M.score-0.4
and bK.clearance>=math.min(6,M.clearance-1.2)and bK.time<=M.time+math.min(0.12,M
.time*0.1+0.03)then local bL=bK.score+math.abs(bK.curve)/math.max(G,1)*0.06 if
not bH or bL>bH.rank then bH={plan=bK,rank=bL}end end if math.abs(bK.curve)>=G*
0.95 and bK.score>=M.score-0.7 and(not bF or not M.airborne or bK.airborne)and
bK.clearance>=math.min(6,M.clearance-1.5)and bK.time<=M.time+math.min(0.2,M.time
*0.15+0.04)then local bL=bK.score+(bK.height>=0.65 and 0.15 or 0)if not bI or bL
>bI.rank then bI={plan=bK,rank=bL}end end end local bJ=bI and bI.plan or bH and
bH.plan or M bJ.created=os.clock()return bJ end if aa.preferCurve and N and M
and N.score>=M.score-2.5 and N.clearance>=math.min(4,M.clearance)and N.time<=M.
time+0.3 then return N end if M then M.created=os.clock()end return M end local
bw=aK.evaluate function aK.evaluate(bx,by,bz)if not by then return bw(bx,by,bz)
end local bA=aN local bB=aX:enter()local bC=table.pack(pcall(bw,bx,by,bz))aX:
leave(bB)if bA~=aN or not aK.active then return nil end if not bC[1]then error(
bC[2])end return table.unpack(bC,2,bC.n)end local function bx(by,bz)local bA=bk(
bz.from)local bB=aK.legitActive(bz.from)local bC=(aa.automatic or bB)and bA and
ad.tight(bA,bz.from)or false return by and by.family==bz.family.name and by.
curveDirection==aK.curveDirection()and ae.matchesDirection(aK.curveDirection(),
by.curve)and(by.legit or false)==bB and(not bB or bA and by.legitKey==aK.
legitContext(bA,bz.from).key)and math.abs(by.charge-bz.charge)<0.08 and(by.from-
bz.from).Magnitude<5 and os.clock()-by.created<0.5 and(by.tightAngle or false)==
bC end local function by(bz)local bA for bB=#aY,1,-1 do local bC=aY[bB]if bx(bC,
bz)and(not bA or bC.complete and not bA.complete)then bA=bC end end return bA
end local function bz(bA,bB)if not aa.showTrajectory or aK.previewShot or not b:
IsAllowed()then return end local bC=aK.committedPreviewAt and os.clock()-aK.
committedPreviewAt<2.5 and aK.committedPreviewPlan or aZ.visible and aZ.plan if
not bC and aK.releasedPreviewAt and os.clock()-aK.releasedPreviewAt<2.5 then bC=
aK.releasedPreviewPlan end if not bC or not bC.target or typeof(bC.target)~=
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
pendingTrickPlan if bB and b:IsAllowed()and os.clock()-bB.created<2.5 and type(
bA)=='table'and bA.family and bA.family.name==bB.family and typeof(bA.from)==
'Vector3'and(bB.manualAerial or(bB.legit or false)==aK.legitActive(bA.from))and(
bA.from-bB.from).Magnitude<4 then aK.lastPlan=bB return bt(bs(bA,bB.target,bB.
curve))end local bC=aK.pendingBicycleAim if bC and b:IsAllowed()and os.clock()-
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
pcall(function()return b:Guard()end)bC=false if not aK.active then return false
end if not bF or not bG or not b:IsAllowed()then aK.cycleStatus=
'Validate your ZeroH key'return false end if as.Character~=bE then aK.
cycleStatus='Character changed; retry shortcut'return false end local bH=bj()or
a4 if not bH then aK.cycleStatus='Join a team first'return false end if
workspace:GetAttribute('ClubMatch')==true then aK.cycleStatus=
'Team cycling is unavailable in club matches'return false end local bI=bD==true
local bJ=bI and'Goalkeeper'or'Outfield'local bK,bL=aO.canRejoin(bH,bI)if not bK
then aK.cycleStatus=bL return false end if aP then aP.cancel('Returned to lobby'
)end aK.cycling=true a5=os.clock()+3 local bM=false local bN=pcall(function()if
bj()then aK.cycleStatus='Returning to lobby'bA:FireServer()local bN=os.clock()+6
repeat task.wait(0.05)until not aK.active or not b:IsAllowed()or not bj()or os.
clock()>=bN if not aK.active or bj()then aK.cycleStatus=
'The server did not return you to the lobby'return end end if not aK.active or
not b:IsAllowed()then aK.cycleStatus='Lobby shortcut interrupted'return end aK.
cycleStatus='Rejoining '..bH bB:FireServer(bH,bI and'Keeper'or nil)local bN=os.
clock()+5 repeat task.wait(0.05)until not aK.active or not b:IsAllowed()or(bj()
==bH and as.Character and as.Character:GetAttribute('Role')==bJ)or os.clock()>=
bN if not aK.active or not b:IsAllowed()then aK.cycleStatus=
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
local bU,bV=pcall(getfenv,bT)if bU and bV.script==aw then local bW,bX,D,E=false,
false,false,false for F,G in pairs(debug.getupvalues(bT))do bW=bW or G==bN bX=bX
or G==aG D=D or G==bP E=E or G==bM end if bW and bX and D and not E then bQ=bT
bR+=1 end end end end end if bR==1 then bJ.functions[bL]=bQ aK.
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
Random.new(42)}local bU for bV,bW in ipairs({0.85,0.55})do for bX,D in ipairs({-
1,1,0})do local E=bp(bS,D,(bS.top-bS.ground)*bW)for F,G in ipairs(bP and{0}or{0,
-35,35,-70,70})do local H=bs(bT,E,G)H.errorScale=0 H.exact=false H.maxLaunch=nil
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
bQ.strength,ax.Rules.Server.MaxSpin)local bX for D,E in ipairs(bW)do for F,G in
ipairs({0.82,0.55})do for H,I in ipairs({-1,1,0})do if not aK.active or bT~=aN
then return end local J=bp(bS,I,(bS.top-bS.ground)*G)local K=bs(bV,J,E)local L=
bt(K)local M,N,O,P,Q=bv(K,L,bS,true)if M then local R=not P.landT or P.landT>=N
local S=math.min(O,10)*0.35-N*4+math.clamp(Q,-6,12)*0.45-(R and 0 or 2.5)if bQ.
curveMode=='Auto'and E~=0 then S+=0.25 end if not bX or S>bX.score then bX={
target=J,curve=E,score=S,from=bV.from,family=bP.family.name,charge=1,created=os.
clock(),manualAerial=true,curveMode=bQ.curveMode,point=M,time=N}end end aX:
checkpoint()end end end return bX end)aX:leave(bU)if not bV or bT~=aN or not aK.
active then return end return bW end local function bP(bQ,bR,bS,bT,bU,bV,bW,bX)
local D=bM(bU)local E={{'Bicycle'},{'SideVolley','Volley'},{'DivingHeader',
'JumpHeader','RunningHeader','Header'}}for F,G in ipairs(E)do local H=bX and bX.
finish or aa.finishChoice or'Auto'local I=H=='Auto'or H==({'Bicycle','Volley',
'Header'})[F]if I and(F~=1 or D)then local J=table.clone(bR)J.families=G if F==1
then J.view=D end local K,L=pcall(bQ,J,bS,bT)if not K then L=nil end if L then
if bX then local M=bO(L,bX)if M then L.preparedShot=M L.aim=br(L.plan.ball,M.
target)L.charge=1 L.pick.errorScale=0 L.pick.straight=true L.pick.exact=false
return L end else local M if F==1 and aa.silentGoal then local N=aK.
pendingBicycleAim if N and os.clock()-N.created<0.3 and(N.from-L.plan.ball).
Magnitude<2 then M=N else M=aR(L,not bV or bW,bW)end if M then L.aim=br(L.plan.
ball,M.target)if bW then L.preparedBicycle=M else aK.pendingBicycleAim=M end end
end if bW then if L.family.bicycle then if M or not aa.silentGoal then return L
end else local N=bk(L.plan.ball)if N then L.aim=br(L.plan.ball,bp(N,L.plan.ball.
Z>N.z and-1 or 1,bq(N)))local O=false if L.family.header then O=bL(L)else local
P={family=L.family,charge=1,foot=L.plan.leg,from=L.plan.ball,groundY=aF.
groundBallY(L.plan.ball),aim=L.aim,P=ax.Flight.params(aF.getBall()),errorScale=0
,straight=true,rng=Random.new(42),exact=false}local Q=aK.evaluate(P,true,true)if
Q then L.preparedShot=Q L.aim=br(L.plan.ball,Q.target)O=true end end if O then L
.charge=1 L.pick.errorScale=0 L.pick.straight=true L.pick.exact=false return L
end end end elseif not bV or M or bL(L)then return L end end end end end end
local bQ,bR=nil,0 local function bS()local bT=bI(as.Character)if bT==bQ or os.
clock()<bR then return end bR=os.clock()+2 local bU=bT and bK('planFree',bT)if
not bU then return end bf.freePlanners=bf.freePlanners or setmetatable({},{
__mode='k'})if not bf.freePlanners[bU]then local bV={root=bT}bV.original=
hookfunction(bU,function(bW,bX,D)local E=bf.handler if E and E.active and E.
prioritizeAirContact then local F,G=pcall(E.prioritizeAirContact,bV.original,bW,
bX,D,bV.root)if F and G then return G end end return bV.original(bW,bX,D)end)bf.
freePlanners[bU]=bV end bQ=bT end function aK.prioritizeAirContact(bT,bU,bV,bW,
bX)if not aa.autoTricks or not b:IsAllowed()or bI(as.Character)~=bX or type(bU)
~='table'or bU.intent~='Shoot'or bU.families or bU.ground or bU.noHeaders or ap:
GetFocusedTextBox()or aK.cycling or not aK.controlsReady()then return end local
D=aF.getBall()if not D or D:GetAttribute('Possessor')~=0 then return end local E
,F=aF.freeState()local G=D.Position.Y-aF.groundBallY(D.Position)>3 if not G and
not(F and F.Y>6)then return end return bP(bT,bU,bV,bW,bX,false)end aP=ak(aK,aa,b
,bK,{solve=bf.solve,controlsReady=aK.controlsReady,moveSpeed=function()local bT=
as.PlayerScripts:FindFirstChild('Mannequin')local bU=bT and bT:FindFirstChild(
'Sprint')local bV=bU and bU:GetState()==true or aB.keepSprint and aB.keepSprint(
)==true local bW=require(au.MannequinAnimation).Tuning.Speed return bV and bW.
Sprint or bW.Jog end,finishReady=bL,bicycleView=bM,bicyclePlan=aR,bicycleSolve=
aS,bicycleFallback=function(bT)local bU=bT and bT.aim if not bT or not bT.family
.bicycle or not bU or bU.atGoal~=true or bU.kind~='Point'or typeof(bU.point)~=
'Vector3'then return end return{target=bU.point,curve=0,nativeFallback=true,from
=bT.plan.ball,family=bT.family.name,created=os.clock()}end})aK.selfSetup=aP
function aK.setup(bT,bU)if aQ then aQ.cancel()end return aP.run(bT,bU)end
function aK.afterSetupStrike(...)aP.afterStrike(...)if aQ then aQ.afterStrike(
...)end local bT,bU,bV,bW=...local bX=aK.lastPlan if bX and bX.preview and bX.
family==bW and typeof(bT)=='Vector3'and(bX.from-bT).Magnitude<5 and os.clock()-
bX.created<1 then aK.previewUntil=os.clock()+0.4 aK.previewPlan=bX aK.
previewShot=bX if aK.updateTrajectory then aK.updateTrajectory()end end local D=
bX and bX.legit and bX.family==bW and typeof(bT)=='Vector3'and(bX.from-bT).
Magnitude<5 if aa.legitMode and not(bX and bX.manualAerial)and a0:finish(bX,D)
then a1()end end local function bT(bV)local bW=type(getthreadidentity)==
'function'and getthreadidentity()or nil if bW and type(setthreadidentity)==
'function'then setthreadidentity(2)end local bX=table.pack(pcall(bV))if bW and
type(setthreadidentity)=='function'then setthreadidentity(bW)end if not bX[1]
then error(bX[2])end return table.unpack(bX,2,bX.n)end local function bV()local
bW=as.Character local bX=bI(bW)local D=aF.getBall()if not bX or not D then
return end local E=bW:GetAttribute('DribbleId')local F=D:GetAttribute(
'Possessor')local G,H,I=aF.freeSim()local J=(F==0 or aF.getSource()=='released')
and I and I.by==E return{root=bX,ball=D,owns=E and E~=0 and F==E,ownFree=J==true
,enemyOwned=F~=0 and F~=E and not J,outfield=bW:GetAttribute('Role')=='Outfield'
and bj()~=nil,speed=bH(bX.AssemblyLinearVelocity).Magnitude}end local function 
bW()local bX=as.PlayerScripts:FindFirstChild('Mannequin')local D=bX and bX:
FindFirstChild('Move')return D and D:GetState()or Vector2.zero end local 
function bX()if not aK.controlsReady()or bb then return false end local D=as.
PlayerGui:FindFirstChild('GameUI')local E=D and D:FindFirstChild('Practice')
local F=E and E:FindFirstChild('Menu')for H,I in ipairs({'Window','Shade'})do
local J=F and F:FindFirstChild(I)local K=J~=nil local L=false while J and J~=as.
PlayerGui and K do if J:IsA('GuiObject')and not J.Visible then K=false elseif J:
IsA('ScreenGui')then L=true K=J.Enabled end J=J.Parent end if K and L then
return false end end return true end aQ=al(aK,aa,b,aP,{clock=os.clock,serverTime
=function()return workspace:GetServerTimeNow()end,spawn=task.spawn,character=
function()return as.Character end,typing=function()return ap:GetFocusedTextBox()
~=nil end,controlsReady=bX,matchesAerialFamily=am.matches,context=bV,moveInput=
bW,busy=function()return require(av.SkillMoves.Playback).busy()end,readyFinish=
function()local D=as.Character local E=D and aB.getAnimator(D)return D and D:
GetAttribute('BodyState')=='Animated'and E and not(E.body and E.body.active)and
not require(av.KickClient).cancellable()end,matchesStrike=function(D,E,F)return
typeof(E)=='Vector3'and(E-D.plan.ball).Magnitude<6 and type(F)=='number'and math
.abs(F-D.plan.t)<0.35 end,flick=function(D,E)return bT(function()return require(
av.SkillMoves.Playback).request({kind='Flick',dir=D},E)end)end,needsRecovery=
function(D)local E,F=aF.freeState()if not E or not F then return false end local
H=bW()local I=workspace.CurrentCamera.CFrame local J=bH(I.RightVector)*H.X+bH(I.
LookVector)*H.Y local K=bH(F)return aj.airTurn({moving=J.Magnitude>0.2,
ballMoving=K.Magnitude>2,height=E.Y-(aF.groundBallY(E)-0.84),near=bH(E-D.root.
Position).Magnitude<10,directionDot=J.Magnitude>0.2 and K.Magnitude>2 and J.Unit
:Dot(K.Unit)or 1})end,recover=function()return aP.recover()end,cancelContact=
function(D)aK.pendingTrickPlan=nil local E=bI(as.Character)local F=E and bK(
'cancel',E)if F then for H,I in pairs(debug.getupvalues(F))do if type(I)==
'table'and I.id==D.id and I.plan and not I.struck then bT(function()F(true)end)
break end end end end,beginContact=function(D)return bT(function()local E=bK(
'begin',bI(as.Character))assert(E,'Contact controls unavailable')aK.
pendingTrickPlan=D.preparedShot aK.pendingBicycleAim=D.preparedBicycle E(D)end)
end,planFinish=function(D)return bT(function()local E=bI(as.Character)local F=E
and bK('planFree',E)if not F then return end return bP(F,{intent='Shoot',charge=
1,maxLead=1},workspace:GetServerTimeNow(),0.016,E,false,true,D)end)end})aK.
trickExtras=aQ local D,E,F=false,0,0.05 local function H()if aV or aT or D or os
.clock()<E or not aa.silentGoal or not b:IsAllowed()or ap:GetFocusedTextBox()or
ap:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)or aP.busy or aP.bicycle
or aP.chain or aK.extraActive or not aK.inShootingRange()then return end local I
=aG.kickState()local J=bI(as.Character)if not I or not J then return end E=os.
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
MouseButton1)or ap:GetFocusedTextBox()or ar.MenuIsOpen or not b:IsAllowed()or
not aK.inShootingRange()or aP.busy or aP.chain or aP.bicycle or aK.extraActive
then return end local K=bI(as.Character)local L=aK.nativeTrajectoryParameters if
not K or not L or os.clock()-(aK.nativeTrajectoryAt or 0)>0.25 then return end
local M=table.clone(L)M.rng=Random.new(42)M.errorScale=0 M.previewOnly=true
local N=aN local O=aK.curveDirection()I=true aK.previewUrgent=false J=os.clock()
+0.05 task.spawn(function()local P=os.clock()local function Q(R)if R and aK.
active and N==aN and aK.previewHeld and not aK.previewShot and b:IsAllowed()and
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
not aK.active or not aa.autoTricks or aK.cycling or not b:IsAllowed()then return
end ba(U)aK.trickAttempts=(aK.trickAttempts or 0)+1 aK.lastTrickFamily=U.family.
name aK.trickStatus='Attempting '..U.family.label a7=S a6=os.clock()+1.5 end aO=
an(aK,aa,b)aK.autoplay=aO function aK.defenseStep()if not aK.active or not b:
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
AssemblyLinearVelocity)local _=Z.Magnitude local bY=_>3 and Z.Unit or Y local bZ
=O:FindFirstChild('GroundSensor')local b_=aB.getAnimator(N)local b0=O.Position
if b_ and typeof(b_.visualOffset)=='Vector3'then b0+=b_.visualOffset end local
b1=U-b0 local b2,b3=ac.pokeContact({x=b1.X,z=b1.Z,ballX=V.X,ballZ=V.Z,playerX=Z.
X*0.7,playerZ=Z.Z*0.7,time=aA.CONTACT,forwardX=Y.X,forwardZ=Y.Z})local b4=bH(U+
bH(V)*aA.CONTACT-b0)local b5=b4.Magnitude local b6=b5>0.01 and b4.Unit:Dot(Y)or
1 local b7=ac.pokeContact({x=b1.X,z=b1.Z,ballX=V.X,ballZ=V.Z,playerX=Z.X*0.7,
playerZ=Z.Z*0.7,time=aA.CONTACT+0.04,forwardX=Y.X,forwardZ=Y.Z})local b8=b_ and(
b_.kick or(b_.kickS and not b_.kickS.done)or aA.active(b_)or(b_.body and b_.body
.active))local b9=math.clamp(_*1.05,9,32)local ca=math.clamp(X/b9,0.08,0.45)
local cb=U+bH(V)*ca local cc=O.Position+bY*b9*ca local cd=false for ce,cf in
ipairs(ao:GetPlayers())do local cg=cf.Character local ch=bI(cg)if cf~=as and ch
and cg:GetAttribute('Team')==Q then local ci=bH(ch.Position-O.Position)local cj=
ci:Dot(bY)if cj>0 and cj<X+2 and(ci-bY*cj).Magnitude<2.5 then cd=true break end
end end local ce=bh(N)[1]local cf=false if ce then for cg,ch in ipairs(aC:
GetTagged('SoccerGoalFrame'))do if ch:IsA('BasePart')and math.abs(ch.Position.X-
ce.x)>100 then local ci=bH(ch.Position-O.Position)if ci.Magnitude<18 and ci.
Magnitude>0.01 and Y:Dot(ci.Unit)>0.65 then cf=true end end end end local cg=
workspace:GetServerTimeNow()local ch=tonumber(as:GetAttribute('PokeReadyAt'))or
0 local ci=tonumber(as:GetAttribute('SlideReadyAt'))or 0 local cj=bH(T.CFrame.
LookVector)local ck={playing=N:GetAttribute('BodyState')=='Animated'and N:
GetAttribute('Role')~='Goalkeeper',grounded=bZ and bZ.SensedPart~=nil,busy=b8
and true or false,opponentHasBall=true,unsafeOwnGoal=cf,ballHeight=U.Y-(aF.
groundBallY(U)-ay),maxHeight=aA.MAX_HEIGHT,pokeEnabled=aa.autoPoke,pokeReady=cg
>=ch,pokeDistance=b2,pokeRange=aA.MAX_REACH-0.6,facingDot=b3,minimumPokeDot=math
.cos(math.min(aA.MAX_TURN,math.rad(65))),nativePokeRange=aA.MAX_REACH-0.35,
nativePokeDistance=b5,nativePokeDot=b6,escapePokeDistance=b7,slideEnabled=aa.
autoSlide,slideReady=cg>=ci,speed=_,distance=X,slideDot=W.Unit:Dot(bY),
lateralError=(W-bY*W:Dot(bY)).Magnitude,fromBehind=cj.Magnitude>0.01 and cj.Unit
:Dot(W.Unit)>0.8,teammateInLane=cd,interceptDistance=bH(cb-cc).Magnitude}local
cl,cm=ab(ck)aK.defenseStatus=cm aK.lastDefenseState=ck if not cl then return end
local cn=as.PlayerScripts local co=cn:FindFirstChild(cl=='poke'and'Poke'or
'Mannequin')local cp=co and co:FindFirstChild(cl=='poke'and'Poke'or'Slide')if
not cp or not co.Enabled or type(firesignal)~='function'then return end bG=os.
clock()+0.3 local cq=cl=='poke'and ch or ci firesignal(cp.Pressed)local cr=
tonumber(as:GetAttribute(cl=='poke'and'PokeReadyAt'or'SlideReadyAt'))or 0 if cr>
cq then bG=os.clock()+0.45 if cl=='poke'then aK.pokes=(aK.pokes or 0)+1 else aK.
slides=(aK.slides or 0)+1 end aK.defenseStatus=cl=='poke'and'Poke started'or
'Slide tackle started'end end function aK.updateTrajectory()local bY=aK.
previewPlan local bZ=bI(as.Character)local b_=aK.previewHeld and ap:
IsMouseButtonPressed(Enum.UserInputType.MouseButton1)local b0=bY and bY==aK.
previewShot and(b_ or os.clock()<(aK.previewUntil or 0))local b1=aa.
showTrajectory and aa.silentGoal and(b_ or b0)and not ap:GetFocusedTextBox()and
not ar.MenuIsOpen and b:IsAllowed()and bZ and not(aP.busy or aP.chain or aP.
bicycle or aK.extraActive)and bY and bY.preview and(b0 or os.clock()-bY.created<
1.25)and(b0 or(bZ.Position-bY.from).Magnitude<24)and(b0 or bY.curveDirection==aK
.curveDirection())and aK.inShootingRange()aZ.step(os.clock(),bY and bY.preview,
b1,bY and bY.curveDirection,bY)end table.insert(aL,aq.Heartbeat:Connect(function
(bY)aO.fastStep(bY)aP.tick()aQ.tick()aK.refreshTrajectory()bF+=bY if bF<0.1 then
return end bF=0 local bZ=aF.getBall()if bZ~=L then L=bZ K(
'Ball reset; restart with possession')end bS()a4=bj()or a4 aK.updateRange()aO.
step()if not aK.cycling and b:IsAllowed()and not ap:GetFocusedTextBox()then
local b_=type(getthreadidentity)=='function'and getthreadidentity()or nil if b_
and type(setthreadidentity)=='function'then setthreadidentity(2)end local b0,b1=
pcall(aK.trickStep)if b_ and type(setthreadidentity)=='function'then
setthreadidentity(b_)end if not b0 then aK.trickStatus=
'Trick contact unavailable'aK.lastTrickError=tostring(b1)a6=os.clock()+2 end end
aK.defenseStep()aK.updateTrajectory()H()if aT and not aV and not D then local b_
=aT aT=nil if not aG.kickState()and not ap:IsMouseButtonPressed(Enum.
UserInputType.MouseButton1)then return end local b0=by(b_)if b0 and b0.complete
then return end aV=true task.spawn(function()local b1,b2=pcall(aK.evaluate,b_,
true)if aK.active then if b1 and b2 then a2(b2,true)elseif b1 then aK.status=
'No safe predicted goal path'else aK.status='Trajectory calculation unavailable'
end end aV=false end)end end))function aK.feedback()local bY=aK.lastPlan or aU
if bY and(type(bY.height)~='number'or type(bY.time)~='number'or type(bY.
clearance)~='number')then return aK.status..'\n\nAerial finish selected.'end if
not bY then return aK.status..'\n\nTap Shoot to plan its trajectory.'..(aa.
autoTricks and'\n\nTricks: '..(aK.trickStatus or'Waiting')or'')end return(bY.
curveDirection and('Curve direction: '..bY.curveDirection..'\n\n')or
'Smart curve direction\n\n')..(bY.legit and'Legit mode / mouse area\n\n'or'')..
string.format(
[[Curve  %+.0f / 70

Flight  %.2f s - %s

Goal height  %.0f%%

Clearance  %.1f studs

Candidates  %d]]
,bY.curve,bY.time,bY.airborne and'airborne'or'bounce / roll',bY.height*100,bY.
clearance,aK.candidates)end function aK.defenseFeedback()return string.format(
[[%s

Pokes started  %d

Slides started  %d

Native cooldowns and possession checks stay active.]]
,aK.defenseStatus or'Waiting for an opening',aK.pokes or 0,aK.slides or 0)end
function aK.cleanup()if not aK.active then return end aK.active=false local bY={
}local function bZ(b_,b0)local b1,b2=pcall(b0)if not b1 or b2==false then bY[#bY
+1]=b_ end end bZ('trajectory',aZ.cleanup)bZ('range',bn)bZ('keeper',aO.cleanup)
bZ('skills',aP.cleanup)bZ('extras',aQ.cleanup)bZ('opponents',function()aM:
cleanup()end)bZ('budget',function()aX:invalidate()end)bZ('bicycle render',
function()aq:UnbindFromRenderStep('ZeroHSelfBicycleGuide')end)bZ('charge render'
,function()aq:UnbindFromRenderStep('ZeroHFullShotCharge')end)aT,aU=nil,nil table
.clear(aY)table.clear(a3)bZ('cache',function()aW:clear()end)aK.pendingBicycleAim
=nil aK.pendingTrickPlan=nil aK.lastPlan=nil aK.aimTarget=nil aK.previewHeld=
false aK.previewPlan=nil aK.previewUntil=nil aK.previewShot=nil aK.
releasedPreviewPlan=nil aK.releasedPreviewAt=nil aK.committedPreviewPlan=nil aK.
committedPreviewAt=nil aK.chargingUntil=nil bb=false aK.binding=false bJ=nil a8=
nil a9=nil ba=nil if bf.handler==aK then bf.handler=nil end for b_,b0 in ipairs(
aL)do bZ('connection '..b_,function()b0:Disconnect()end)end table.clear(aL)if aJ
.ZeroHRealSoccerControl==aK then aJ.ZeroHRealSoccerControl=nil end aK.
lastCleanupError=#bY>0 and table.concat(bY,', ')or nil aJ.ZeroHLastSoccerCleanup
={revision=aK.skillsRevision,failed=bY}return#bY==0 end return aK end C[
10773229738]=function()local aa=getgenv()local ab=i or getfenv().STATE local ac=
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
function aa()if game.GameId>0 then for ab,ac in ipairs(n)do if ac.universeId==
game.GameId then return ac end end end if game.PlaceId>0 then for ab,ac in
ipairs(n)do if ac.placeId==game.PlaceId then return ac end end end end local ab=
aa()local ac=not ab and game.PlaceId>0 if ac then ab={id=game.GameId>0 and
tostring(game.GameId)or('place:'..tostring(game.PlaceId)),universeId=game.GameId
>0 and game.GameId or nil,placeId=game.PlaceId,name='Current game',genre='Other'
,color='#4E3B7F'}table.insert(n,ab)end local ad={[10563114921]=12515455924,[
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
ae,af in ipairs(n)do af.visits=ad[af.universeId]end local ae={'All genres'}local
af={}for ag,ah in ipairs(n)do ah.name=ah.name:gsub('^%[%s*%]%s*',''):gsub(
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
}local ak=game:GetService('HttpService')local al='ZeroH-settings-'..tostring(j.
UserId)..'.json'local am=_G if type(getgenv)=='function'then local an,ao=pcall(
getgenv)if an and type(ao)=='table'then am=ao end end local an='ZeroHSettings_'
..tostring(j.UserId)local ao='Session only (executor file API unavailable)'local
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
and aB.version==1 and aB.userId==j.UserId then return aB end end end end local
aw=am[an]local ax=type(aw)=='table'and aw.version==1 and aw.userId==j.UserId and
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
end local function aK(aL,aM,aN,aO)local aP=f:Create(aL,TweenInfo.new(aM,aO or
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
Rotation=90})end aX.Activated:Connect(function(...)if b:IsAllowed()then task.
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
ScrollBarImageColor3=ag('#586B9A')})end local aY=aJ('ScreenGui',k,{Name=l,
ResetOnSpawn=false,ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets,
SafeAreaCompatibility=Enum.SafeAreaCompatibility.None,DisplayOrder=100,
ZIndexBehavior=Enum.ZIndexBehavior.Sibling})aY:SetAttribute('GuiRevision',
'2026-12-08-mobile-60')if game.GameId==10776692342 then aY:SetAttribute('UiRole'
,'Always')end local aZ=i if aZ and type(aZ.onCleanup)=='function'then aZ.
onCleanup(function()if aY.Parent then aY:Destroy()end end)end aY:SetAttribute(
'CatalogCount',o)local a_=aJ('BindableFunction',aY,{Name=
'Cleanup connected tools'})a_.OnInvoke=function(a0)aY:SetAttribute(
'AnimalSniperLoaded',false)aY:SetAttribute('SoccerLoaded',false)aY:SetAttribute(
'BasketballLoaded',false)if ah.stopFood then ah.stopFood()end if a0 and ah.
resetUtilities then ah.resetUtilities()elseif ah.cleanup then ah.cleanup()end
aq()if z then z.cleanup()z=nil end if A then A.cleanup()A=nil end if w then w.
cleanup()w=nil end end local function a0()return aY.Parent==k end local a1=aN(aY
,'Safe area')a1.Size=UDim2.fromScale(1,1)local a2=aL(aN(a1,'Glass hub',Color3.
new(1,1,1)),26,ai.border)a2.Active=true a2.Visible=false a2.ClipsDescendants=
true a2.AnchorPoint=Vector2.new(0.5,0.5)a2.Position=UDim2.fromScale(0.5,0.5)aM(
a2,ai.panel,ai.deep,55)local a3=type(ax.window)=='table'and ax.window or{}local
a4=Vector2.new(at(a3.x)and math.clamp(a3.x,-10000,10000)or 0,at(a3.y)and math.
clamp(a3.y,-10000,10000)or 0)local a5 local a6,a7 local function a8(a9)local ba=
a1.AbsoluteSize local bb=6 local bc=math.max(0,(ba.X-a2.Size.X.Offset)*0.5-bb)
local bd=math.max(0,(ba.Y-a2.Size.Y.Offset)*0.5-bb)a4=Vector2.new(math.clamp(a9.
X,-bc,bc),math.clamp(a9.Y,-bd,bd))a2.Position=UDim2.new(0.5,a4.X,0.5,a4.Y)end
local a9=aL(aN(a2,'Header',ai.sidebar),26)a9.ZIndex=2 ah.headerFill=aN(a9,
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
aW(bv,16)aV(bv,12)local bC=aO(bv,br,19,Enum.Font.GothamBold)a.bind({target=bv,
handle=bC,input=d})bC.Size=UDim2.new(1,0,0,24)if bt then local bD=aO(bv,bt,13,
Enum.Font.GothamMedium,ai.accent)bD.Size=UDim2.new(1,0,0,18)bD.LayoutOrder=1 end
local bD=aO(bv,bs,14,Enum.Font.GothamMedium,ai.muted)bD.Size=UDim2.new(1,0,0,20)
bD.AutomaticSize=Enum.AutomaticSize.Y bD.TextWrapped=true bD.TextTruncate=Enum.
TextTruncate.None bD.LayoutOrder=2 local bE=aN(bv,'Dialog actions')bE.Size=UDim2
.new(1,0,0,bA and 96 or 44)bE.LayoutOrder=4 local bF if bw then local bG=aL(aJ(
'TextBox',bv,{Name='Channel URL',Text=bw,TextEditable=false,ClearTextOnFocus=
false,TextXAlignment=Enum.TextXAlignment.Left,TextSize=13,FontFace=Font.
fromEnum(Enum.Font.GothamMedium),TextColor3=ai.ink,BackgroundColor3=ai.deep,Size
=UDim2.new(1,0,0,42),LayoutOrder=3}),8,ai.border)aJ('UIPadding',bG,{PaddingLeft=
UDim.new(0,9),PaddingRight=UDim.new(0,9)})bF=aP(bE,'Select link','Select link',
function()bG:CaptureFocus()bG.CursorPosition=#bw+1 bG.SelectionStart=1 end,true)
elseif bx then bF=aP(bE,bx.label,bx.label,function()bx.activate(bF,bD)end,true)
end if bF then bF.Size=UDim2.new(1,bA and 0 or-74,0,44)bF.TextSize=12 end local
bG=aP(bE,'Close dialog',bu and bu.cancelLabel or'Close',bp,not bF)bG.Size=bF and
not bA and UDim2.fromOffset(66,44)or UDim2.new(1,0,0,44)bG.AnchorPoint=Vector2.
new(1,0)bG.Position=UDim2.new(1,0,0,bA and 52 or 0)if by then local bH bH=aP(bv,
by.label,by.label,function()by.activate(bH,bD)end)bH.Size=UDim2.new(1,0,0,44)bH.
LayoutOrder=5 end bo.Visible=true if d.PreferredInput==Enum.PreferredInput.
Gamepad then e.SelectedObject=bF or bG end end local br local bs local bt local
bu local bv local bw=false local function bx(by)return{label='Teleport to game',
activate=function(bz,bA)if bw then return end bw=true bz.Text=
'Opening Roblox...'local bB=pcall(function()h:Teleport(by.placeId,j)end)bw=false
if a0()and bz:IsDescendantOf(aY)then bz.Text='Teleport to game'if not bB then bA
.Text="Roblox couldn't open the join prompt. Try again."bA.TextColor3=ai.accent
end end end}end local function by(bz)local bA=v(bz)local bB=bz.genre..' / '..aT(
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
local bG=aL(aJ('TextButton',a1,{Name='ZH toggle',Text='',AutoButtonColor=false,
BackgroundColor3=ai.surface,BorderSizePixel=0,Size=UDim2.fromOffset(56,56),
ZIndex=100,Visible=false}),16,ai.accent)bG:SetAttribute('AccessibleLabel',
'Toggle ZeroH Hub')local bH=aJ('ImageLabel',bG,{Name='ZH monogram',Image=b:Logo(
),BackgroundTransparency=1,Size=UDim2.new(1,-16,1,-16),Position=UDim2.
fromOffset(8,8),ScaleType=Enum.ScaleType.Fit,ZIndex=101})if bH.Image==''then
local bI=aO(bG,'ZH',19,Enum.Font.GothamBold,ai.accent)bI.Size=UDim2.fromScale(1,
1)bI.TextXAlignment=Enum.TextXAlignment.Center bI.ZIndex=101 end local bI=type(
ax.launcher)=='table'and ax.launcher or{}local bJ=false local function bK()local
bL=a1.AbsoluteSize if not bJ then local bM=at(bI.x)and bI.x or bL.X-72 local bN=
at(bI.y)and bI.y or math.min(110,bL.Y*0.25)bG.Position=UDim2.fromOffset(bM,bN)bJ
=true end if a7 then a7.fit()end end a7=a.bind({target=bG,handle=bG,input=d})bG.
Activated:Connect(function()if a7.canTap()then bE(aY:GetAttribute('Minimized')==
true,true)end end)local bL local bM local bN=false local bO=false local bP={}
local bQ local function bR(bS)local bT=bO bO=bN and bS bb.Visible=bO bc.Visible=
not bN or bO if bT~=bO and d.PreferredInput==Enum.PreferredInput.Gamepad then e.
SelectedObject=bO and bP[aj.page]or(bN and bQ or bP[aj.page])end end bQ=aP(a9,
'Open navigation','',function()be.CanvasPosition=Vector2.zero bR(true)end)aS(bQ,
'menu',12,12)local bS=aP(bc,'Close navigation','',function()bR(false)end,false,
true)aS(bS,'back',12,12)bb.Activated:Connect(function()bR(false)end)local bT={{
'Game library','library','Library'},{'Game controls','sliders','Game tools'},{
'Universal scripts','key','Universal'},{'Themes','palette','Themes'},{'More',
'menu','More'}}local bV=aO(be,'BROWSE',10,Enum.Font.GothamBold,ai.muted)local bW
=aO(be,'TOOLS',10,Enum.Font.GothamBold,ai.muted)local bX=aO(bc,
'Right Shift to hide',11,nil,ai.muted)for bY,bZ in ipairs(bT)do local b_=bZ[1]
local b0=aP(be,b_,'',function()bR(false)if b_=='More'then ah.openMore()return
end if b_=='Game controls'then if ab and ah.canLaunch(ab)then ah.navigate(ab.
universeId==10776692342 and'Snipe For Animals'or ab.universeId==10770730129 and
'Ragdoll Soccer'or ab.universeId==10773229738 and'Basketball Duels'or ab==p and
'Mining tools'or'Throw Food For Animals')else bq('Game tools',
'This experience does not have a bundled game script yet.')end return end if aj.
page==b_ then return end aj.page=b_ bM=nil bL(true)end,false,true)bP[b_]=b0
local b1=aL(aN(b0,'Selection',ai.selected),9)b1.Size=UDim2.fromScale(1,1)b1.
BackgroundTransparency=0.12 aL(aQ(aN(b1,'Accent',ai.accent),24,50,40,2),1)aS(b0,
bZ[2],34,7,ai.muted)aQ(aO(b0,bZ[3],11,Enum.Font.GothamMedium),4,29,84,18)end
local function bY()a2.BackgroundTransparency=0 end local function bZ(b_,b0,b1,b2
)local b3=aN(b_,b0)b3.Size=UDim2.new(1,0,0,b1)b3.LayoutOrder=b2 return b3 end bi
.Parent=ba bj.Parent=ba bj.Text='ZEROH'bj.Font=Enum.Font.GothamBold aJ(
'ImageLabel',bi,{Name='ZH logo',Image=b:Logo(),Size=UDim2.fromScale(1,1),
BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit})ah.themeButton=aP(a9,
'Choose theme',aj.themeName,function()ah.openThemes()end)ah.themeButton.TextSize
=11 aJ('UIPadding',ah.themeButton,{PaddingLeft=UDim.new(0,22),PaddingRight=UDim.
new(0,8)})ah.themeSwatch=aL(aN(ah.themeButton,'Theme swatch',ai.accent),4)aQ(ah.
themeSwatch,10,13,10,10)function ah.navigate(b_)bp()aj.page=b_ bM=nil bL(true)
end function ah.sheet(b_,b0)bp()local b1=aL(aX(bo,b_),20,ai.border)b1.
BackgroundColor3=ai.surface b1.BackgroundTransparency=0 b1.AnchorPoint=Vector2.
new(0.5,0.5)b1.Position=UDim2.fromScale(0.5,0.5)b1.Size=UDim2.fromOffset(math.
min(360,a2.AbsoluteSize.X-24),math.min(100+#b0*54,a2.AbsoluteSize.Y-28))aW(b1,18
)aV(b1,10)local b2=aO(b1,b_,20,Enum.Font.GothamBold)a.bind({target=b1,handle=b2,
input=d})b2.Size=UDim2.new(1,0,0,32)for b3,b4 in ipairs(b0)do local b5=aP(b1,b4.
name,b4.name,b4.action)b5.Size=UDim2.new(1,0,0,44)b5.LayoutOrder=b3 end local b3
=aP(b1,'Close menu','Close',bp)b3.Size=UDim2.new(1,0,0,40)b3.LayoutOrder=#b0+1
bo.Visible=true end function ah.openThemes()ah.navigate('Themes')end function ah
.applyTheme(b_)if not ah.palettes[b_]or b_==aj.themeName then return end aj.
themeName=b_ for b0,b1 in pairs(ah.palettes[b_])do ai[b0]=ag(b1)end bp()bL(false
)aq()end function ah.openMore()ah.sheet('More in ZeroH',{{name='Settings',action
=function()ah.navigate('Settings')end},{name='Favorites',action=function()ah.
navigate('Favorites')end},{name='Overview',action=function()ah.navigate(
'Overview')end},{name='Draft editor',action=function()ah.navigate('Editor')end},
{name='Session tools',action=function()ah.navigate('Session tools')end},{name=
'YouTube channel',action=function()bq('Zeroh Scripts','Copy the channel link.',
nil,{link=bz})end}})end function ah.canLaunch(b_)return b_ and(C[b_.universeId]
~=nil or b_.id=='10766972131'or b_==p)end function ah.unloadedPage(b_,b0,b1)
local b2=aL(bZ(b_,'Script unloaded',130,1),14,ai.border)b2.BackgroundColor3=ai.
surface aQ(aO(b2,b1..' is unloaded',18,Enum.Font.GothamBold),16,16,b0-32,26)aQ(
aO(b2,'Choose Execute in the library to start a new session.',12,nil,ai.muted),
16,46,b0-32,24)aQ(aP(b2,'Back to library','Library',function()ah.navigate(
'Game library')end),16,82,100,34)end function ah.launchGame(b_,b0)if b_.
universeId==10776692342 then return bt(b0)end if b_.universeId==10770730129 then
return bu(b0)end if b_.universeId==10773229738 then return bv(b0)end if b_.id==
'10766972131'then bs()elseif b_==p then br()else error(
'No bundled launcher for this experience')end bE(true,true)end function ah.
activeTab()if aj.page=='Themes'then return'Themes'end if aj.page=='Game library'
or aj.page=='Favorites'or aj.page=='Overview'then return'Game library'end if aj.
page=='Universal scripts'or aj.page=='Universal'or aj.page=='Session tools'then
return'Universal scripts'end if aj.page=='Settings'or aj.page=='Editor'then
return'More'end return'Game controls'end function ah.heading(b_,b0)local b1=bZ(
b_,'Dock page heading',44,0)local b2=aj.page=='Themes'and'MAKE IT YOURS'or aj.
page=='Game library'and'YOUR NEXT SESSION'or aj.page=='Settings'and
'WORKSPACE PREFERENCES'or aj.page=='Universal scripts'and'EVERY EXPERIENCE'or
'GAME CONTROLS'local b3=aO(b1,b2,10,Enum.Font.GothamBold,ai.accent)aQ(b3,0,0,b0,
16)local b4=aO(b1,aj.page=='Game library'and'Library'or aj.page,b0<450 and 23 or
28,Enum.Font.GothamBold)aQ(b4,0,16,b0,30)end function ah.recolor()a2.
BackgroundColor3=ai.panel local b_=a2:FindFirstChildOfClass('UIGradient')if b_
then b_.Color=ColorSequence.new(Color3.new(1,1,1),Color3.new(0.55,0.55,0.55))b_.
Rotation=35 end a9.BackgroundColor3=ai.sidebar a9.BackgroundTransparency=0 ah.
headerFill.BackgroundColor3=ai.sidebar bd.BackgroundColor3=ai.sidebar ah.
sidebarTop.BackgroundColor3=ai.sidebar local b0=a2:FindFirstChildOfClass(
'UIStroke')if b0 then b0.Color=ai.border end bc.BackgroundColor3=ai.surface
local b1=bc:FindFirstChildOfClass('UIStroke')if b1 then b1.Color=ai.border end
bi.BackgroundColor3=ai.accent bi.TextColor3=ai.deep local b2=bi:
FindFirstChildOfClass('UIGradient')if b2 then b2.Enabled=false end bj.TextColor3
=ai.ink bl.BackgroundColor3=ai.border ah.themeButton.Text=aj.themeName ah.
themeSwatch.BackgroundColor3=ai.accent ah.themeButton.BackgroundColor3=ai.
surface ah.themeButton.TextColor3=ai.ink local b3=ah.themeButton:
FindFirstChildOfClass('UIStroke')if b3 then b3.Color=ai.border end bf.
ScrollBarImageColor3=ai.accent aY:SetAttribute('Layout','Studio')aY:
SetAttribute('Theme',aj.themeName)if z and z.active and z.applyTheme then z.
applyTheme(ai)end end ah.scriptEntries={{id='infinite-yield',name=
'Infinite Yield',description='Command console from the official EdgeIY project.'
,kind='Community / v6.5',icon='editor'},{id='movement',name=
'ZeroH Movement Tools',description=
'Walk speed, jump power and infinite jump controls.',kind='Built in',icon=
'sliders'},{id='anti-idle',name='ZeroH Anti-idle',description=
'Toggle idle prevention for this session.',kind='Built in',icon='key'},{id=
'session',name='ZeroH Session Tools',description=
'Camera FOV, place link, rejoin and respawn.',kind='Built in',icon='settings'}}
function ah.humanoid()return j.Character and j.Character:FindFirstChildOfClass(
'Humanoid')end function ah.applyMovement(b_,b0)local b1=ah.humanoid()assert(b1,
'Wait for your character to spawn.')ah.originalHumanoids=ah.originalHumanoids or
{}if not ah.originalHumanoids[b1]then ah.originalHumanoids[b1]={walk=b1.
WalkSpeed,jump=b1.JumpPower,height=b1.JumpHeight}end if b_=='walkSpeed'then b1.
WalkSpeed=b0 elseif b1.UseJumpPower then b1.JumpPower=b0 else b1.JumpHeight=b0*
b0/(2*workspace.Gravity)end end function ah.releaseIdle(b_)if b_ and b_~=ah.
idlePulse then return end local b0=ah.idleCamera ah.idleCamera=nil ah.idlePulse=
nil if b0 then pcall(function()game:GetService('VirtualUser'):Button2Up(Vector2.
zero,b0)end)end end function ah.antiIdle(b_)if ah.cleaned then return end ah.
utilities.antiIdle=b_==true aY:SetAttribute('AntiIdleEnabled',ah.utilities.
antiIdle)if ah.idleConnection then ah.idleConnection:Disconnect()ah.
idleConnection=nil end ah.releaseIdle()if ah.utilities.antiIdle then ah.
idleConnection=j.Idled:Connect(function()if ah.cleaned or not ah.utilities.
antiIdle or ah.idleCamera then return end local b0=workspace.CurrentCamera if
not b0 then return end local b1=game:GetService('VirtualUser')local b2={}ah.
idlePulse=b2 ah.idleCamera=b0.CFrame local b3=pcall(function()b1:
CaptureController()b1:Button2Down(Vector2.zero,ah.idleCamera)end)if not b3 then
ah.releaseIdle()return end task.delay(0.1,function()ah.releaseIdle(b2)end)end)
end end ah.antiIdle(ah.utilities.antiIdle)function ah.cleanup()if ah.cleaned
then return end ah.cleaned=true if ah.idleConnection then ah.idleConnection:
Disconnect()end ah.releaseIdle()for b_,b0 in ipairs(ah.connections)do b0:
Disconnect()end for b_,b0 in pairs(ah.originalHumanoids or{})do if b_.Parent
then b_.WalkSpeed=b0.walk b_.JumpPower=b0.jump b_.JumpHeight=b0.height end end
if ah.originalCamera and ah.originalCamera.Parent then ah.originalCamera.
FieldOfView=ah.originalFov end end function ah.resetUtilities()ah.antiIdle(false
)ah.utilities.infiniteJump=false if ah.idleConnection then ah.idleConnection:
Disconnect()ah.idleConnection=nil end for b_,b0 in pairs(ah.originalHumanoids or
{})do if b_.Parent then b_.WalkSpeed=b0.walk b_.JumpPower=b0.jump b_.JumpHeight=
b0.height end end if ah.originalCamera and ah.originalCamera.Parent then ah.
originalCamera.FieldOfView=ah.originalFov end end table.insert(ah.connections,d.
JumpRequest:Connect(function()local b_=ah.humanoid()if ah.utilities.infiniteJump
and b_ then b_:ChangeState(Enum.HumanoidStateType.Jumping)end end))function ah.
launchUniversal(b_,b0)if not b:Guard()then return end if ah.universalStatus[b_.
id]=='Loading'then return end ah.universalStatus[b_.id]='Loading'b0.Text=
'Loading...'task.spawn(function()local b1,b2=pcall(function()if b_.id==
'infinite-yield'then local b1=game:HttpGet(
[[https://raw.githubusercontent.com/EdgeIY/infiniteyield/1ae716151b1e79c0314a5b24de3c212ede253f73/source]]
,true)local b2,b3=loadstring(b1)assert(b2,b3)assert(b:IsAllowed(),
'Validate your ZeroH key before execution.')b2()elseif b_.id=='movement'then aj.
page='Universal'elseif b_.id=='session'then aj.page='Session tools'elseif b_.id
=='anti-idle'then ah.antiIdle(not ah.utilities.antiIdle)end end)if not a0()then
return end ah.universalStatus[b_.id]=b1 and'Ready'or'Retry'if not b1 then b0.
Text='Retry'bq(b_.name,'Could not load this script.',tostring(b2))return end bG.
Text=''bG.Size=UDim2.fromOffset(56,56)bp()bL(false)bE(true,true)end)end function
ah.universalSection(b_,b0,b1)local b2=bZ(b_,'Universal scripts section',0,b1)b2.
AutomaticSize=Enum.AutomaticSize.Y aV(b2,12)local b3=bZ(b2,
'Universal scripts heading',53,0)aQ(aO(b3,'UNIVERSAL SCRIPTS',19,Enum.Font.
GothamBold),0,0,b0,27)aQ(aO(b3,'Useful tools that work across experiences.',12,
nil,ai.muted),0,31,b0,20)for b4,b5 in ipairs(ah.scriptEntries)do local b6=b0<450
local b7=aL(bZ(b2,b5.name,b6 and 146 or 104,b4),16,ai.border)b7.BackgroundColor3
=ai.surface b7.BackgroundTransparency=0 aS(b7,b5.icon,16,18,ai.accent)local b8=
aO(b7,b5.name,14,Enum.Font.GothamBold)b8.TextWrapped=true b8.TextTruncate=Enum.
TextTruncate.None aQ(b8,48,10,b0-160,b6 and 44 or 26)local b9=aO(b7,b5.
description,12,nil,ai.muted)b9.TextWrapped=true b9.TextTruncate=Enum.
TextTruncate.None aQ(b9,16,b6 and 90 or 48,b6 and b0-32 or b0-132,b6 and 44 or
38)aQ(aO(b7,b5.kind,10,nil,ai.accent),b6 and 16 or 48,b6 and 66 or 32,b6 and b0-
32 or b0-160,17)local ca ca=aP(b7,'Execute '..b5.name,ah.universalStatus[b5.id]
=='Retry'and'Retry'or'Execute',function()ah.launchUniversal(b5,ca)end,true)aQ(ca
,b0-104,b6 and 14 or 30,88,44)b7:SetAttribute('ScriptId',b5.id)end return b2 end
local function b_(b0)local b1={}local b2=string.lower(aj.query:match(
'^%s*(.-)%s*$'))for b3,b4 in ipairs(n)do local b5=b0 and aj.favorites[b4.id]or(
not b0 and((b4==ab)or((aj.genre=='All genres'or aj.genre==b4.genre)and string.
find(string.lower(b4.name..' '..b4.genre),b2,1,true)~=nil)))if b5 then table.
insert(b1,b4)end end table.sort(b1,function(b3,b4)if b3==b4 then return false
end if b3==ab then return true end if b4==ab then return false end if aj.sort==
'Name A-Z'then return b3.name<b4.name end if aj.sort=='Favorites first'and(aj.
favorites[b3.id]==true)~=(aj.favorites[b4.id]==true)then return aj.favorites[b3.
id]==true end local b5,b6=b3.visits or-1,b4.visits or-1 return b5==b6 and b3.
name<b4.name or b5>b6 end)return b1 end function ah.supportBadge(b0,b1,b2,b3,b4)
local b5=b1~='Unsupported'local b6=ag(b5 and'#91DCAF'or'#F5A4AD')local b7=aL(aN(
b0,'Support badge',b6:Lerp(ai.deep,0.87)),7,b6:Lerp(ai.deep,0.65))b7.
ClipsDescendants=true b7:SetAttribute('SupportStatus',b5 and'Supported'or
'Unsupported')aQ(b7,b2,b3,math.max(44,math.min(b4,b5 and 100 or 114)),22)aL(aQ(
aN(b7,'Status dot',b6),8,8,5,5),3)local b8=aO(b7,b5 and'Supported'or
'Unsupported',10,Enum.Font.GothamMedium,b6)b8.Name='Support label'aQ(b8,19,0,b7.
Size.X.Offset-25,22)return b7 end local function b0(b1,b2,b3,b4)b1:
ClearAllChildren()aV(b1,12)local b5=b_(b4)local b6=bZ(b1,'Results heading',24,0)
aQ(aO(b6,('%d experiences / most plays'):format(#b5),12,Enum.Font.GothamMedium,
ai.muted),0,0,b2,24)if#b5==0 then local b7=bZ(b1,'Empty results',44,1)aQ(aO(b7,
'No matching experiences.',13,nil,ai.muted),0,0,b2,40)return end local b7=b2<600
local b8=b5[1]==ab and b5[1]or nil local b9=bZ(b1,'Dock game browser',b7 and 560
or 300,1)local ca=b7 and b2 or math.floor(b2*0.33)local cb=b8 and not b7 and ca+
24 or 0 local cc=b8 and b7 and 280 or 0 if b8 then local cd=aL(aN(b9,b8.name,ai.
surface),20,ai.border)aQ(cd,0,0,ca,b7 and 270 or 300)cd:SetAttribute('Rank',1)cd
:SetAttribute('CurrentGame',true)cd:SetAttribute('SupportStatus',v(b8))cd:
SetAttribute('TotalPlays',b8.visits)aQ(aO(cd,'CURRENT EXPERIENCE',10,Enum.Font.
GothamBold,ai.accent),20,17,ca-40,18)local ce=aU(cd,b8,20,48)ce.Size=UDim2.
fromOffset(b7 and 80 or 96,b7 and 80 or 96)local cf=b7 and 135 or 148 local cg=
aO(cd,b8.name,b7 and 17 or 18,Enum.Font.GothamBold)cg.TextWrapped=true aQ(cg,20,
cf,ca-40,b7 and 36 or 38)aQ(aO(cd,aT(b8.visits),12,nil,ai.muted),20,cf+(b7 and
40 or 42),ca-40,20)ah.supportBadge(cd,v(b8),20,b7 and 202 or 216,math.min(114,ca
-40))local ch=aP(cd,'Execute script','Execute',function()local ch,ci=pcall(ah.
launchGame,b8,true)if not ch then bq('Game tools','Could not load controls.',
tostring(ci))end end,true)local ci=ah.canLaunch(b8)ch.Active=ci ch.Interactable=
ci ch.Selectable=ci ch.BackgroundColor3=ci and ai.accent or ai.deep ch.
TextColor3=ci and ai.deep or ai.muted ch.BackgroundTransparency=0 aQ(ch,20,b7
and 229 or 248,ca-40,38)end local cd=aX(b9,'Ranked games scroll')local ce=b2-cb
aQ(cd,cb,cc,ce,b7 and 280 or 300)cd.Active=true cd.ScrollingEnabled=true cd.
ScrollBarThickness=4 cd.ScrollBarImageColor3=ai.accent aV(cd,0)local cf=0 for cg
,ch in ipairs(b5)do if ch~=b8 then cf+=1 local ci=bZ(cd,ch.name,84,cf)ci.
ClipsDescendants=true ci:SetAttribute('Rank',cf+(b8 and 1 or 0))ci:SetAttribute(
'CurrentGame',false)ci:SetAttribute('SupportStatus',v(ch))ci:SetAttribute(
'TotalPlays',ch.visits)local cj=aJ('TextButton',ci,{Name='View '..ch.name,Text=
'',BackgroundTransparency=1,Size=UDim2.fromScale(1,1)})cj.Activated:Connect(
function()by(ch)end)aQ(aO(cj,string.format('%02d',cf),10,nil,ai.muted),0,18,22,
25)local ck=aU(cj,ch,28,16)ck.Size=UDim2.fromOffset(46,46)local cl=aO(cj,ch.name
,13,Enum.Font.GothamBold)aQ(cl,88,9,ce-120,22)aQ(aO(cj,aT(ch.visits),11,nil,ai.
muted),88,32,ce-120,17)ah.supportBadge(cj,v(ch),88,55,math.min(114,ce-120))aQ(
aO(cj,'>',15,nil,ai.accent),ce-26,25,18,25)aQ(aN(ci,'Divider',ai.border),0,83,ce
-8,1)end end if cf==0 then local cg=bZ(cd,'No other matches',70,1)aQ(aO(cg,
'No other matching games.',13,nil,ai.muted),4,12,ce-8,40)end end local function 
b1(b2,b3,b4)local b5=b3<310 and 34 or 22 local b6=bZ(b2,'Page description',b5,1)
local b7=aO(b6,b4,13,nil,ai.muted)b7.TextWrapped=true b7.TextTruncate=Enum.
TextTruncate.None b7.TextYAlignment=Enum.TextYAlignment.Top aQ(b7,0,0,b3,b5)end
function ah.themePreview(b2,b3,b4,b5,b6)local b7={}for b8,b9 in pairs(b4)do b7[
b8]=ag(b9)end local b8=ag(b3=='Vice Sunset'and'#72DFE6'or b3=='Aurora'and
'#68DAD2'or b3=='Green'and'#5ACDA6'or'#737B90')local b9=aL(aQ(aN(b2,
'Theme preview',b7.deep),12,12,b5-24,b6),11)b9.ClipsDescendants=true aM(b9,b7.
panel:Lerp(b7.accent,0.12),b7.deep,25)local ca,cb=b5-24,b6 if b3=='Vice Sunset'
then local cc=aL(aQ(aN(b9,'Vice sun',b7.accent),ca-91,14,59,59),30)cc.
BackgroundTransparency=0.2 for cd=1,5 do aQ(aN(cc,'Sunset band',b7.panel),0,30+
cd*5,59,2)end for cd=1,9 do local ce=12+(cd*13)%24 aQ(aN(b9,'Skyline',b7.deep:
Lerp(b8,0.1)),ca-151+cd*14,cb-18-ce,11,ce+18)end aQ(aN(b9,'Neon horizon',b8),0,
cb-26,ca,1).BackgroundTransparency=0.3 elseif b3=='Aurora'then for cc=1,3 do
local cd=aL(aQ(aN(b9,'Aurora ribbon',cc==2 and b8 or b7.accent),ca*0.35+cc*19,-
37+cc*18,ca*0.75,35),20)cd.Rotation=-27+cc*5 cd.BackgroundTransparency=0.8 aJ(
'UIGradient',cd,{Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1
),NumberSequenceKeypoint.new(0.5,0.15),NumberSequenceKeypoint.new(1,1)}),
Rotation=0})end for cc=1,8 do aL(aQ(aN(b9,'Aurora star',b7.ink),(cc*47)%(ca-8),7
+(cc*17)%52,2,2),1).BackgroundTransparency=0.6 end elseif b3=='Green'then for cc
=1,7 do local cd=aQ(aN(b9,'Forest grid',b8),ca*0.6+(cc-4)*21,cb-26,1,52)cd.
Rotation=(cc-4)*13 cd.BackgroundTransparency=0.86 end for cc=1,4 do aQ(aN(b9,
'Grid horizon',b8),0,cb-32+cc*9,ca,1).BackgroundTransparency=0.9 end aL(aQ(aN(b9
,'Green halo',b7.accent),ca-80,15,45,45),24).BackgroundTransparency=0.9 else for
cc=1,3 do local cd=aL(aQ(aN(b9,'Graphite contour'),ca-93-cc*14,3-cc*14,77+cc*28,
77+cc*28),90,b7.border)cd.Rotation=-20 end end local cc=aL(aQ(aN(b9,
'Mini workspace',b7.sidebar),12,14,math.min(195,ca-28),cb-28),7,b7.border)cc.
ClipsDescendants=true aQ(aN(cc,'Mini header',b7.surface),0,0,cc.Size.X.Offset,16
)local cd=aJ('ImageLabel',cc,{Name='Mini ZH',Image=b:Logo(),
BackgroundTransparency=1})aQ(cd,6,3,12,10)aQ(aN(cc,'Mini wordmark',b7.ink),24,7,
28,2)aQ(aN(cc,'Mini sidebar',b7.panel),0,16,38,cb-44)for ce=1,3 do local cf=aL(
aQ(aN(cc,'Mini navigation',ce==2 and b7.selected or b7.surface),5,23+(ce-1)*13,
27,7),2)cf.BackgroundTransparency=ce==2 and 0 or 0.6 end local ce=aL(aQ(aN(cc,
'Mini controls',b7.surface),46,25,math.max(55,cc.Size.X.Offset-97),cb-53),5,b7.
border)for cf=1,2 do aQ(aN(ce,'Mini label',b7.muted),6,9+(cf-1)*20,23,2)aL(aQ(
aN(ce,'Mini switch',cf==1 and b7.accent or b7.border),ce.Size.X.Offset-23,6+(cf-
1)*20,16,8),4)end local cf=aL(aQ(aN(cc,'Mini inspector',b7.deep),cc.Size.X.
Offset-44,25,36,cb-53),5,b7.border)for cg=1,3 do aQ(aN(cf,'Mini metric',cg==1
and b7.accent or b7.border),7,9+(cg-1)*12,22,3)end return b9 end function ah.
themesPage(b2,b3)b1(b2,b3,
[[One workspace. Four distinct moods. Applies to every ZeroH tool.]])local b4={{
name='Vice Sunset',caption='After-dark pink. Coastal cyan. Vice-inspired.',
edition='01 / VICE',extra='#72DFE6'},{name='Aurora',caption=
'Soft violet with luminous northern lights.',edition='02 / AURORA',extra=
'#68DAD2'},{name='Green',caption='Deep forest panels and electric lime accents.'
,edition='03 / FOREST',extra='#5ACDA6'},{name='Black',caption=
'Pure dark surfaces. Quiet silver details.',edition='04 / GRAPHITE',extra=
'#737B90'}}local b5=b3>=560 and 2 or 1 local b6=14 local b7=math.floor((b3-b6*(
b5-1))/b5)for b8=1,math.ceil(#b4/b5)do local b9=bZ(b2,'Theme collection '..b8,
236,b8+1)for ca=1,b5 do local cb=b4[(b8-1)*b5+ca]if cb then local cc=ah.palettes
[cb.name]local cd=aj.themeName==cb.name local ce=aP(b9,'Apply '..cb.name,'',
function()ah.applyTheme(cb.name)end,false)aQ(ce,(ca-1)*(b7+b6),0,b7,236)ce:
SetAttribute('ThemeCard',cb.name)ce:SetAttribute('SelectedTheme',cd)ce.
ClipsDescendants=true local cf=ce:FindFirstChildOfClass('UIStroke')cf.Color=cd
and ai.accent or ai.border cf.Transparency=cd and 0.1 or 0.3 ah.themePreview(ce,
cb.name,cc,b7,112)aQ(aO(ce,cb.edition,9,Enum.Font.GothamBold,ai.muted),16,137,b7
-110,14)aQ(aO(ce,cb.name,19,Enum.Font.GothamBold),16,154,b7-32,26)local cg=aO(ce
,cb.caption,11,nil,ai.muted)cg.TextWrapped=true cg.TextYAlignment=Enum.
TextYAlignment.Top aQ(cg,16,184,b7-32,29)for ch,ci in ipairs({cc.deep,cc.surface
,cc.accent,cb.extra})do aL(aQ(aN(ce,'Palette swatch '..ch,ag(ci)),16+(ch-1)*16,
216,10,5),3)end local ch=aL(aQ(aN(ce,cd and'Active theme'or'Apply theme',cd and
ai.selected or ai.deep),b7-91,135,75,23),7,cd and ai.accent or ai.border)aQ(aO(
ch,cd and'Selected'or'Apply',10,Enum.Font.GothamBold,cd and ai.accent or ai.
muted),0,0,75,23).TextXAlignment=Enum.TextXAlignment.Center end end end local b8
=bZ(b2,'Shared theme note',32,10)local b9=aO(b8,
[[Your choice is saved across the library, startup, access screen and game tools.]]
,11,nil,ai.muted)b9.TextWrapped=true aQ(b9,0,0,b3,32)end local function b2(b3,b4
,b5)local b6=bZ(b3,'Featured profile',b5 and 96 or 110,2)b6.BackgroundColor3=
Color3.new(1,1,1)b6.BackgroundTransparency=0 b6.ClipsDescendants=true aL(b6,14,
ag('#586A9F'))aM(b6,ag('#28366C'),ag('#182443'),14)for b7=1,3 do local b8=aL(aN(
b6,'Glass ring'),160)aQ(b8,b4-170+17*b7,-112+13*b7,252-22*b7,252-22*b7)aJ(
'UIStroke',b8,{Color=ai.accent,Transparency=0.81})end aQ(aO(b6,
'POPULAR GAME PREVIEW',10,Enum.Font.GothamBold,ai.accent),13,b5 and 22 or 26,150
,17)aQ(aO(b6,n[1].name,b5 and 17 or 25,Enum.Font.GothamBold),13,b5 and 39 or 45,
b4-129,32)aQ(aP(b6,'View featured profile','View profile',function()by(n[1])end,
true),b4-107,b5 and 26 or 33,94,44)end local function b3(b4,b5,b6,b7,b8,b9)local
ca=bM==b5 local cb=aQ(aP(b4,b5..' dropdown','',function()bM=bM~=b5 and b5 or nil
bL(false)end,ca),b7,b8,b9,44)aQ(aO(cb,b6,13,nil,ca and ai.accent or ai.ink),10,0
,b9-35,44)aS(cb,ca and'up'or'down',b9-27,12)return cb end local function b4(b5,
b6,b7,b8,b9,ca)local cb=bZ(b5,b6,#b7*44+(#b7-1)*4+14,ca)cb.BackgroundColor3=ai.
selected cb.BackgroundTransparency=0 aL(cb,11,ag('#52618A'))aW(cb,7)aV(cb,4)for
cc,cd in ipairs(b7)do local ce=cd==b8 local cf=aP(cb,cd,'',function()b9(cd)bM=
nil bL(false)end,ce)cf.Size=UDim2.new(1,0,0,44)cf.LayoutOrder=cc local cg=aO(cf,
cd,13,nil,ce and ai.accent or ai.ink)cg.Position=UDim2.fromOffset(10,0)cg.Size=
UDim2.new(1,-44,1,0)if ce then local ch=aS(cf,'check',0,12)ch.Position=UDim2.
new(1,-28,0,12)end end end local function b5(b6,b7,b8)b1(b6,b7,
[[Current experience first. Other games are ordered by total plays.]])local b9=
bZ(b6,'Library shortcuts',0,2)b9.Visible=false aQ(aP(b9,
'Jump to universal scripts','Universal scripts below',function()local ca=bf:
FindFirstChild('Universal scripts section')if ca then local cb=ca.
AbsolutePosition.Y-bf.AbsolutePosition.Y+bf.CanvasPosition.Y aK(bf,0.3,{
CanvasPosition=Vector2.new(0,math.max(0,cb-12))})end end),0,0,math.min(b7,220),
38)local ca=b7<550 local cb=bZ(b6,'Search and dropdowns',ca and 96 or 44,3)local
cc=ca and b7 or b7-276 local cd=aL(aJ('TextBox',cb,{Name='Search games',Text=aj.
query,PlaceholderText='Search experiences',PlaceholderColor3=ai.muted,TextColor3
=ai.ink,FontFace=Font.fromEnum(Enum.Font.GothamMedium),TextSize=14,
TextXAlignment=Enum.TextXAlignment.Left,ClearTextOnFocus=false,BackgroundColor3=
ai.deep,BorderSizePixel=0}),11,ai.border)aQ(cd,0,0,cc,44)aJ('UIPadding',cd,{
PaddingLeft=UDim.new(0,33),PaddingRight=UDim.new(0,12)})aS(cb,'search',8,12)
local ce=ca and math.floor((b7-8)/2)or 128 b3(cb,'Genre',aj.genre,ca and 0 or b7
-264,ca and 52 or 0,ce)b3(cb,'Sort',aj.sort,ca and ce+8 or b7-128,ca and 52 or 0
,ca and b7-ce-8 or 128)if bM=='Genre'then b4(b6,'Genre options',ae,aj.genre,
function(cf)aj.genre=cf end,4)elseif bM=='Sort'then b4(b6,'Sort options',{
'Most plays','Name A-Z','Favorites first'},aj.sort,function(cf)aj.sort=cf end,4)
end local cf=bZ(b6,'Game profiles',0,5)cf.AutomaticSize=Enum.AutomaticSize.Y b0(
cf,b7,b8,false)cd:GetPropertyChangedSignal('Text'):Connect(function()aj.query=cd
.Text b0(cf,b7,b8,false)end)local cg=bZ(b6,'Catalog metadata',30,6)aQ(aO(cg,ah.
metadataStatus,11,nil,ai.muted),0,0,b7,24)ah.universalSection(b6,b7,8)end local 
function b6(b7,b8,b9,ca,cb,cc)local cd=bZ(b7,ca,76,b9)cd.BackgroundColor3=ai.
surface cd.BackgroundTransparency=0 local ce=b7:GetAttribute('GroupedTools')if
ce then cd.BackgroundTransparency=1 aQ(aN(cd,'Row divider',ai.border),0,75,b8,1)
.BackgroundTransparency=0.45 else aL(cd,12,ai.border)end local cf=ce and 4 or 14
local cg=aQ(aO(cd,ca,13,Enum.Font.GothamBold),cf,7,b8-cc-cf-20,25)local ch=aO(cd
,cb,11,nil,ai.muted)ch.TextWrapped=true ch.TextTruncate=Enum.TextTruncate.None
aQ(ch,cf,34,b8-cc-cf-20,32)return cd,cg,ch end function ah.groupControls(b7,b8)
local b9=aL(bZ(b7,'Grouped game controls',0,2),16,ai.border)b9.BackgroundColor3=
ai.surface b9.BackgroundTransparency=0 b9.AutomaticSize=Enum.AutomaticSize.Y b9:
SetAttribute('GroupedTools',true)aW(b9,16)aV(b9,0)return b9,b8-32 end local 
function b7(b8,b9)b1(b8,b9,'Appearance, startup, and script safety')local ca=b6(
b8,b9,2,'Workspace appearance',
'Preview four complete colorways in the Themes workspace.',110)aQ(aP(ca,
'Open Themes settings','Themes',ah.openThemes),b9-122,9,110,40)local cb=b6(b8,b9
,4,'Reopen to','Choose the page to show when you reopen the hub.',127)b3(cb,
'Reopen',aj.reopen,b9-139,9,127)if bM=='Reopen'then b4(b8,'Reopen options',{
'Last page','Game library','Overview'},aj.reopen,function(cc)aj.reopen=cc end,5)
end b6(b8,b9,6,'Settings autosave',ao,0)b6(b8,b9,7,'Script sources',
[[Built-in ZeroH tools and optional Infinite Yield from EdgeIY.]],0)end local 
function b8(b9,ca)b1(b9,ca,'Movement controls apply only when you change them.')
local cb={{name='Walk Speed',key='walkSpeed',values={'8','16','24','32'},
description='Apply a local walking speed preset.'},{name='Jump Power',key=
'jumpPower',values={'25','50','75','100'},description=
'Apply a local jump preset.'}}for cc,cd in ipairs(cb)do local ce=b6(b9,ca,cc*2,
cd.name,cd.description,100)b3(ce,cd.name,aj.universal[cd.key],ca-112,9,100)if bM
==cd.name then b4(b9,cd.name..' options',cd.values,aj.universal[cd.key],function
(cf)local cg,ch=pcall(ah.applyMovement,cd.key,tonumber(cf))if cg then aj.
universal[cd.key]=cf else bq('Movement tools','Could not apply this value.',
tostring(ch))end end,cc*2+1)end end for cc,cd in ipairs({{key='infiniteJump',
name='Infinite Jump',description='Allow another jump whenever jump is pressed.'}
,{key='antiIdle',name='Anti-idle',description=
[[Prevent idle disconnects. Your choice is saved across Hub launches.]]}})do
local ce=b6(b9,ca,10+cc,cd.name,cd.description,88)aQ(aP(ce,cd.name..' toggle',ah
.utilities[cd.key]and'On'or'Off',function()if cd.key=='antiIdle'then ah.
antiIdle(not ah.utilities.antiIdle)else ah.utilities[cd.key]=not ah.utilities[cd
.key]end bL(false)end,ah.utilities[cd.key]),ca-100,9,88,44)end local cc=bZ(b9,
'Reset movement',44,15)aQ(aP(cc,'Reset movement defaults',
'Reset movement defaults',function()local cd=ah.humanoid()local ce=cd and ah.
originalHumanoids and ah.originalHumanoids[cd]if cd and ce then cd.WalkSpeed=ce.
walk cd.JumpPower=ce.jump cd.JumpHeight=ce.height end ah.utilities.infiniteJump=
false bL(false)end),0,0,ca,44)end function ah.sessionPage(b9,ca)b1(b9,ca,
'Camera controls and actions for this session.')local cb=b6(b9,ca,2,'Camera FOV'
,'Choose a camera field of view.',100)local cc=workspace.CurrentCamera local cd=
cc and tostring(math.floor(cc.FieldOfView+0.5))or'70'b3(cb,'Camera FOV',cd,ca-
112,9,100)if bM=='Camera FOV'then b4(b9,'Camera FOV options',{'60','70','80',
'90','100','110'},cd,function(ce)local cf=workspace.CurrentCamera if cf then if
not ah.originalCamera then ah.originalCamera=cf ah.originalFov=cf.FieldOfView
end cf.FieldOfView=tonumber(ce)end end,3)end local function ce(cf,cg,ch)local ci
=bZ(b9,cg,44,cf)aQ(aP(ci,cg,cg,ch),0,0,ca,44)end ce(4,'Current game link',
function()bq('Current experience','Select and copy the Roblox game link.',nil,{
link='https://www.roblox.com/games/'..tostring(game.PlaceId)})end)ce(5,
'Rejoin experience',function()bq('Rejoin this experience?',
'This will leave your current server.',nil,{cancelLabel='Cancel',action={label=
'Rejoin',activate=function()h:Teleport(game.PlaceId,j)end}})end)ce(6,
'Respawn character',function()bq('Respawn your character?',
'Your current character will reset.',nil,{cancelLabel='Cancel',action={label=
'Respawn',activate=function()local cf=ah.humanoid()if cf then cf.Health=0 end
bp()end}})end)ce(7,'Reset camera FOV',function()if ah.originalCamera and ah.
originalCamera.Parent then ah.originalCamera.FieldOfView=ah.originalFov end bL(
false)end)end bt=function(b9)if not b:Guard()then return end if not z or not z.
active then z=C[10776692342](az)end if not b:IsAllowed()then z.cleanup()z=nil
return end bp()aj.page='Snipe For Animals'bM=nil aY:SetAttribute(
'AnimalSniperLoaded',true)bL(true)bE(true,true)return z end local function b9(ca
,cb)b1(ca,cb,
[[Native training, hunting and Frost event tools in one workspace.]])if not z or
not z.active then ah.unloadedPage(ca,cb,'Snipe For Animals')return end local cc=
ah.animalSection or'Hunting'local cd=bZ(ca,'Animal session actions',40,2)local
ce=aO(cd,z.status,12,nil,ai.muted)aQ(ce,0,0,cb-116,40)ah.animalSummary=ce aQ(aP(
cd,'Unload Animal Sniper','Unload',function()aq()z.cleanup()z=nil aY:
SetAttribute('AnimalSniperLoaded',false)bL(false)end),cb-100,2,100,36)local cf={
'Training','Hunting','Inventory','Session'}local cg,ch,ci=a.categories(cb,#cf)
local cj=bZ(ca,'Animal categories',ci,3)for ck,cl in ipairs(cf)do local cm=aP(cj
,'Animals '..cl,cl,function()ah.animalSection=cl bL(true)end,false,true)local cn
=((ck-1)%cg)*(ch+6)local co=math.floor((ck-1)/cg)*46 aQ(cm,cn,co,ch,44)cm.
TextColor3=cc==cl and ai.accent or ai.muted cm.TextSize=cb<360 and 10 or 12 if
cc==cl then aQ(aN(cj,'Selected category',ai.accent),cn,co+42,ch,2)end end local
ck=cb>=620 local cl=ck and cb-200 or cb local cm=ca local cn if ck then cn=bZ(ca
,'Animals workspace',320,4)cn.AutomaticSize=Enum.AutomaticSize.Y cm=cn end local
co,cp=ah.groupControls(cm,cl)co.LayoutOrder=4 if ck then co.Size=UDim2.
fromOffset(cl,0)end local cq=0 local function cr(D,E,F)cq+=1 local H=b6(co,cp,cq
,E,F,68)aQ(aP(H,D..' toggle',az[D]and'On'or'Off',function()az[D]=not az[D]bL(
false)end,az[D]),cp-72,8,68,42)end local function D(E,F,H,I,J)cq+=1 local K=b6(
co,cp,cq,F,H,82)local L=aL(aJ('TextBox',K,{Name='Animal '..E..' value',Text=
tostring(az[E]),ClearTextOnFocus=false,Font=Enum.Font.GothamMedium,TextSize=12,
TextColor3=ai.ink,BackgroundColor3=ai.deep}),8,ai.border)aQ(L,cp-86,10,82,36)L.
FocusLost:Connect(function()local M=tonumber(L.Text)if at(M)then az[E]=math.
clamp(M,I,J)end L.Text=tostring(az[E])end)end local function E(F,H,I,J)cq+=2
local K=b6(co,cp,cq,H,I,124)b3(K,'Animal '..F,az[F],cp-124,8,124)if bM==
'Animal '..F then b4(co,'Animal '..F..' options',J,az[F],function(L)az[F]=L end,
cq+1)end end if cc=='Training'then cr('autoTrain','Auto train',
'Enter your own dummy station and resume after respawns.')cr('autoBoost',
'Auto 2x click','Use the live training bonus button when it is ready.')D(
'trainSeconds','Training phase',
'Seconds per training phase when auto sniping is also on.',5,300)elseif cc==
'Hunting'then cr('autoSnipe','Auto snipe',
[[Normal animal shots, with manual input and catch-scene pauses.]])cr(
'autoIceMoths','Fast ice moths',
[[Prioritize reachable Frost moths; resume your normal activity afterward.]])cr(
'fastCatches','Fast catch scenes',
'Use available native skip and continue actions.')E('priority','Target priority'
,'Choose how normal animal targets are ranked.',{'Income','Rarest',
'Uncaught species'})local F={'Best reachable'}local H=workspace:FindFirstChild(
'Stages')if H then local I=H:GetChildren()table.sort(I,function(J,K)return(J:
GetAttribute('StageIndex')or 0)<(K:GetAttribute('StageIndex')or 0)end)for J,K in
ipairs(I)do local L=K:GetAttribute('StageName')if type(L)=='string'then table.
insert(F,L)end end end E('zone','Target zone',
'Zones wait until your range can reach them.',F)D('snipeSeconds','Hunting phase'
,'Seconds per hunting phase when auto training is also on.',5,300)D(
'shotInterval','Shot interval',
'Normal animal cadence. Frost uses its native cooldown.',0.35,5)D(
'minimumIncome','Minimum income','Ignore normal animals below this base income.'
,0,1e30)elseif cc=='Inventory'then cr('autoEquip','Auto equip pets',
"Use the game's Equip Best action after a catch.")cr('autoSell',
'Sell unequipped',
[[Sell unprotected pets outside the server's Equip Best selection.]])cr(
'autoEquipGun','Auto equip gun','Equip your strongest owned cash-shop gun.')cr(
'autoBuyDummy','Upgrade dummy','Buy the next affordable cash training upgrade.')
cr('autoBuyGun','Upgrade gun','Buy the best affordable cash-shop gun.')cr(
'autoBuySlots','Upgrade slots','Increase animal capacity with cash.')E(
'upgradeOrder','Upgrade priority',
'Purchases wait for confirmation before continuing.',{'Dummy first','Gun first',
'Slots first'})D('reserve','Cash reserve',
'Keep this amount available before buying upgrades.',0,1e30)else cr('showHUD',
'Automation HUD','Keep session activity visible while the Hub is hidden.')cr(
'fpsBoost','FPS boost','Reduce effects and shadows; restore them when disabled.'
)cr('disable3D','Disable 3D',
'Keep the interface available while hiding the 3D scene.')cr('autoRewards',
'Daily rewards','Claim completed bounty rewards and confirm the result.')cr(
'sessionStats','Session statistics',
'Track confirmed catches, sales and point gains.')cq+=1 local F=b6(co,cp,cq,
'Reset counters',
[[Reset this session's display without changing your inventory.]],82)aQ(aP(F,
'Reset animal session statistics','Reset',function()z.resetStats()end),cp-86,10,
82,36)end local F local H=ck and 184 or cb if ck then F=aN(cn,'Animal feedback',
ai.deep)aQ(F,cl+16,0,184,332)else F=bZ(ca,'Animal feedback',332,5)F.
BackgroundColor3=ai.deep F.BackgroundTransparency=0 end aL(F,16,ai.border)aQ(aO(
F,'LIVE FEEDBACK',10,Enum.Font.GothamBold,ai.accent),16,17,H-32,18)aQ(aO(F,
'Frost hunt',18,Enum.Font.GothamBold),16,43,H-32,26)ah.animalFeedback={}local I=
aO(F,z.mothStatus,11,nil,ai.muted)aQ(I,16,78,H-32,42)I.TextWrapped=true ah.
animalFeedback.status=I aQ(aN(F,'Inspector divider',ai.border),16,133,H-32,1)for
J,K in ipairs({{'mothShots','Shots'},{'mothCatches','Confirmed catches'},{
'mothShards','Shards earned'}})do local L=147+(J-1)*32 aQ(aO(F,K[2],10,nil,ai.
muted),16,L,H-76,20)local M=aO(F,tostring(z[K[1] ]or 0),12,Enum.Font.GothamBold,
ai.ink)aQ(M,H-64,L,48,20)M.TextXAlignment=Enum.TextXAlignment.Right ah.
animalFeedback[K[1] ]=M end local J=aO(F,
[[Reachable moths take priority. Your regular activity resumes afterward.]],10,
nil,ai.muted)J.TextWrapped=true J.TextYAlignment=Enum.TextYAlignment.Top aQ(J,16
,253,H-32,60)end bu=function(ca)if not b:Guard()then return end if not A or not
A.active then A=C[10770730129](aA)end if not b:IsAllowed()then A.cleanup()A=nil
return end bp()aj.page='Ragdoll Soccer'bM=nil aY:SetAttribute('SoccerLoaded',
true)bL(true)bE(true,true)return A end local function ca(cb,cc)b1(cb,cc,
'Camera-independent aiming with real flight prediction.')if not A or not A.
active then ah.unloadedPage(cb,cc,'Ragdoll Soccer')return end local cd=A local
ce=ah.soccerSection or'Shooting'if(aA.automatic or aA.legitMode)and ce==
'Trajectory'then ce='Shooting'ah.soccerSection=ce end local cf=(aA.automatic or
aA.legitMode)and{'Shooting','Aerial','Dribbling','Defense','Keeper','Session'}or
{'Shooting','Trajectory','Aerial','Dribbling','Defense','Keeper','Session'}local
cg,ch,ci=a.categories(cc,#cf)local cj=bZ(cb,'Soccer categories',ci,2)for ck,cl
in ipairs(cf)do local cm=aP(cj,'Soccer '..cl,cl,function()ah.soccerSection=cl
bL(true)end,false,true)local cn=((ck-1)%cg)*(ch+6)local co=math.floor((ck-1)/cg)
*46 aQ(cm,cn,co,ch,44)cm.TextColor3=ce==cl and ai.accent or ai.muted if ce==cl
then aQ(aN(cm,'Selected category',ai.accent),0,42,ch,2)end end local ck=cc>=550
local cl=ck and 184 or cc local cm=ck and cc-cl-16 or cc local cn=bZ(cb,
'Soccer workspace',ce=='Shooting'and 520 or 450,3)local co=aL(aN(cn,
'Grouped game controls',ai.surface),16,ai.border)aQ(co,0,0,cm,ce=='Shooting'and
516 or 400)local cp=8 local function cq(cr,D)local E=aN(co,cr)aQ(E,16,cp,cm-32,
82)cp+=82 aQ(aO(E,cr,13,Enum.Font.GothamBold),0,7,cm-124,24)local F=aO(E,D,11,
nil,ai.muted)aQ(F,0,34,cm-122,40)F.TextWrapped=true aQ(aN(E,'Divider',ai.border)
,0,81,cm-32,1)return E,F end local function cr(D,E,F)local H=cq(E,F)aQ(aP(H,
'Soccer '..D,aA[D]and'On'or'Off',function()if D=='legitMode'then cd.
setLegitMode(not aA.legitMode)else aA[D]=not aA[D]end if D=='resumeOnTeleport'
and B then B.sync()end bL(false)end,aA[D]),cm-106,8,64,40)end local function D(E
,F,H,I,J)local K=cq(F,H)local L=aL(aJ('TextBox',K,{Name='Soccer '..E,Text=
tostring(aA[E]),ClearTextOnFocus=false,BackgroundColor3=ai.deep,TextColor3=ai.
accent,FontFace=Font.fromEnum(Enum.Font.GothamMedium),TextSize=12}),8,ai.border)
aQ(L,cm-116,10,76,32)L.FocusLost:Connect(function()aA[E]=math.clamp(tonumber(L.
Text)or aA[E],I,J)L.Text=tostring(aA[E])end)end local function E(F,H,I)local J,K
=cq(H,I)K.Size=UDim2.fromOffset(cm-124,40)J.Size=UDim2.new(1,-32,0,122)J:
FindFirstChild('Divider').Position=UDim2.fromOffset(0,121)cp+=40 local L=aL(aJ(
'TextBox',J,{Name='Soccer '..F,Text='',ClearTextOnFocus=false,BackgroundColor3=
ai.deep,TextColor3=ai.accent,Font=Enum.Font.GothamMedium,TextSize=13}),8,ai.
border)aQ(L,cm-108,8,68,32)local M=aL(aN(J,F..' rail',ai.border),3)aQ(M,7,91,cm-
54,4)local N=aL(aN(M,'Fill',ai.accent),3)local O=aL(aN(M,'Thumb',ai.ink),7)O.
Size=UDim2.fromOffset(14,14)O.AnchorPoint=Vector2.new(0.5,0.5)local P=aJ(
'TextButton',M,{Name=F..' slider',Text='',BackgroundTransparency=1,Size=UDim2.
new(1,20,0,24),Position=UDim2.fromOffset(-10,-10)})local function Q(R)if not at(
R)then R=aA[F]end R=math.clamp(math.floor(R+0.5),0,70)aA[F]=R local S=R/70 N.
Size=UDim2.fromScale(S,1)O.Position=UDim2.fromScale(S,0.5)L.Text=tostring(R)end
Q(aA[F])L.FocusLost:Connect(function()Q(tonumber(L.Text))end)local R local 
function S(T)if M.AbsoluteSize.X>0 then Q((T-M.AbsolutePosition.X)/M.
AbsoluteSize.X*70)end end P.InputBegan:Connect(function(T)if T.UserInputType==
Enum.UserInputType.MouseButton1 or T.UserInputType==Enum.UserInputType.Touch
then R=T S(T.Position.X)end end)table.insert(y,d.InputChanged:Connect(function(T
)if R and(T==R or R.UserInputType==Enum.UserInputType.MouseButton1 and T.
UserInputType==Enum.UserInputType.MouseMovement)then S(T.Position.X)end end))
table.insert(y,d.InputEnded:Connect(function(T)if T==R or R and R.UserInputType
==Enum.UserInputType.MouseButton1 and T.UserInputType==Enum.UserInputType.
MouseButton1 then R=nil end end))end if ce=='Shooting'then cr('silentGoal',
'Best scoring shot',
'Q/E follows the game\u{2019}s curve inversion setting. No key: smart curve. Instant power inside your range.'
)cr('legitMode','Legit mode',
[[Mouse-guided shot variety across your range. Favors curves and adapts the target height to keeper coverage.]]
)if aA.legitMode then E('legitCurveStrength','Preferred curve',
[[Favor this bend strength; adapt the direction and reduce it when scoring needs it.]]
)end cr('showTrajectory','Shot trajectory',
[[Validated live trajectory. Release follows the displayed target and bend.]])
cr('showRange','Show shooting range',
[[A pitch marker shows where instant full power and silent aim are active.]])D(
'shotRange','Shooting range',
"Active distance from the opponent's goal, in studs.",20,300)cr('autoTricks',
'Smart auto tricks',
[[Attempt native bicycles, volleys and headers only with a safe contact and goal path.]]
)if not aA.legitMode then local F=cq('Shot settings',aA.automatic and
[[Automatic: prefer high curves; use quicker or safer alternatives when needed.]]
or'Manual: tune height, curve and range in Trajectory.')aQ(aP(F,
'Soccer settings mode',aA.automatic and'Automatic'or'Manual',function()aA.
automatic=not aA.automatic bL(false)end),cm-130,8,94,36)if not aA.automatic then
cr('precision','Consistent contact','Reduce native spread on assisted shots.')
cr('preferCurve','Prefer curved shots',
'Use a curve when its predicted path is comparably safe.')cr('avoidKeeper',
'Keeper-aware targets','Compare reachable targets against opponents.')end end
elseif ce=='Trajectory'then cr('autoCurve','Automatic curves',
'Compare straight, left and right curve trajectories.')D('curveStrength',
'Maximum curve','Spin limit for candidate trajectories.',0,70)D('targetHeight',
'Target height','Percentage of goal height to aim at.',25,85)elseif ce=='Aerial'
then cr('aerialCombos','Aerial combinations',
[[Set the ball up, then choose Header or Volley. Nothing finishes until you choose.]]
)local F,H=cq('Choose your setup',
[[Use the existing self-lob or rainbow. Continue moving and positioning yourself normally.]]
)H.Size=UDim2.fromOffset(cm-48,40)for I,J in ipairs({'Lob','Rainbow'})do aQ(aP(F
,'Aerial setup '..J,J,function()if cd.trickExtras.manualAerial then cd.
trickExtras.cancel('Setup changed')end aA.aerialSetup=J bL(false)end,aA.
aerialSetup==J),(I-1)*(cm-24)/2,80,(cm-40)/2,44)end F.Size=UDim2.new(1,-32,0,126
)F:FindFirstChild('Divider').Position=UDim2.fromOffset(0,125)cp+=44 local I,J=
cq('Start / cancel setup',
[[Press this bind once to set up the ball; press it again to cancel the pending aerial finish.]]
)local K=aP(I,'Soccer aerial start bind',aA.aerialStartKey,function()cd.
captureKey('aerialStart')end)aQ(K,cm-116,8,76,36)ah.soccerSetupButtons={
aerialStart={button=K,field='aerialStartKey'}}local L=aP(I,
'Start aerial combination','Start / cancel',function()cd.trickExtras.
startAerial()end)aQ(L,0,80,150,44)I.Size=UDim2.new(1,-32,0,126)I:FindFirstChild(
'Divider').Position=UDim2.fromOffset(0,125)cp+=44 local M,N=cq(
'Choose the airborne finish',
[[Choose Header or Volley during the setup. Your separate bicycle shortcut stays available.]]
)N.Size=UDim2.fromOffset(cm-48,40)for O,P in ipairs({{'Header','aerialHeader',
'aerialHeaderKey'},{'Volley','aerialVolley','aerialVolleyKey'}})do local Q=(O-1)
*(cm-24)/2 aQ(aP(M,'Aerial finish '..P[1],P[1],function()cd.trickExtras.
chooseAerial(P[1])end),Q,80,(cm-40)/2,44)local R=aP(M,'Soccer aerial bind '..P[2
],aA[P[3] ],function()cd.captureKey(P[2])end,false,true)aQ(R,Q,119,(cm-40)/2,28)
ah.soccerSetupButtons[P[2] ]={button=R,field=P[3]}end M.Size=UDim2.new(1,-32,0,
158)M:FindFirstChild('Divider').Position=UDim2.fromOffset(0,157)cp+=76 local O,P
=cq('Shape the finish',
[[Left and Right bend relative to the outgoing shot. The preset locks when you choose the finish.]]
)P.Size=UDim2.fromOffset(cm-48,40)for Q,R in ipairs({'Auto','Left','Right',
'Straight'})do aQ(aP(O,'Aerial curve '..R,R,function()aA.aerialCurveMode=R bL(
false)end,aA.aerialCurveMode==R),(Q-1)*(cm-24)/4,80,(cm-56)/4,34)end O.Size=
UDim2.new(1,-32,0,126)O:FindFirstChild('Divider').Position=UDim2.fromOffset(0,
125)cp+=44 E('aerialCurveStrength','Curve strength',
[[Auto uses this as its limit. Left and Right use the selected strength.]])cq(
'One chosen contact',
[[Keeps your chosen finish and curve. If no matching goal path exists, it waits briefly and returns control.]]
)elseif ce=='Dribbling'then cr('autoDribble','Smart auto dribble',
[[Evade approaching tackles into a clear lane. Let each move finish.]])cr(
'autoTricks','Smart auto tricks',
[[Eligible bicycle first, then volley, then header. Also prioritizes airborne Shoot contacts.]]
)cr('tapHoldLob','Tap / hold self-lob',
[[Tap your lob key for a quick pop; hold 0.28 seconds for the original high setup.]]
)cr('airRecovery','Air-turn recovery',
[[Replan airborne turns; header chains keep their heading height.]])cr(
'chainHeaders','Header-first kick-ups',
[[Prefer soft headers while airborne; use a foot touch when the ball is too low.]]
)ah.soccerSetupButtons={}for F,H in ipairs({{'lob','selfLobKey','Soft self-lob',
'High and slow, close enough to run underneath.'},{'rainbow','rainbowKey',
'Rainbow flick','One native rainbow while moving with possession.'},{'chain',
'chainSetupKey','Chain kick-ups',
[[Press the bind again to stop midair. R cancels setups. Stops after the ball stays lost.]]
},{'flick','flickKey','Directional flick',
[[Hold A/D for a cut, S for a cutback, or W for a knock-on; then press this bind.]]
},{'combo','comboKey','Rainbow to finish',
[[One native rainbow, then the selected reachable finish. Press again to stop.]]
},{'finish','finishKey','Cycle finish choice',
[[Cycle Auto, Bicycle, Volley and Header for combos and auto tricks.]]}})do
local I=cq(H[3],H[4])local J=aP(I,'Soccer setup bind '..H[1],aA[H[2] ],function(
)cd.captureKey(H[1])end)aQ(J,cm-116,8,76,36)ah.soccerSetupButtons[H[1] ]={button
=J,field=H[2]}end local F=cq('Silent self-bicycle',
[[Quick loft into a rising bicycle; repeat binds keep it active. Use Stop here to cancel.]]
)local H=aP(F,'Soccer setup bind bicycle',aA.bicycleKey,function()cd.captureKey(
'bicycle')end)aQ(H,cm-116,6,76,32)ah.soccerSetupButtons.bicycle={button=H,field=
'bicycleKey'}ah.soccerSetupBicycle=aP(F,'Run soccer setup bicycle','Bicycle',
function()cd.setup('bicycle')end)aQ(ah.soccerSetupBicycle,cm-116,44,76,44)F.Size
=UDim2.new(1,-32,0,100)F:FindFirstChild('Divider').Position=UDim2.fromOffset(0,
99)cp+=18 local I=cq('Finish choice',
[[Auto prioritizes bicycle, volley, then header. Your B setup stays dedicated to bicycle.]]
)ah.soccerFinishChoice=aP(I,'Soccer finish choice',aA.finishChoice,function()cd.
cycleFinish()bL(false)end)aQ(ah.soccerFinishChoice,cm-116,8,76,36)local J=cq(
'Chain style',
[[Mixed uses a rainbow in possession and light taps for a loose ball.]])aQ(aP(J,
'Soccer chain style',aA.chainSetupStyle,function()local K={'Mixed','Lob',
'Rainbow'}aA.chainSetupStyle=K[(table.find(K,aA.chainSetupStyle)or 1)%#K+1]bL(
false)end),cm-116,8,76,36)local K=cq('Prepare the ball',
'Use a key above or start one setup here.')for L,M in ipairs({{'lob','Lob'},{
'rainbow','Rainbow'},{'chain','Chain'}})do local N=aP(K,'Run soccer setup '..M[1
],M[2],function()cd.setup(M[1])end)aQ(N,8+(L-1)*(cm-48)/3,78,(cm-64)/3,32)if M[1
]=='chain'then ah.soccerSetupChain=N end end K.Size=UDim2.new(1,-32,0,120)local
L=K:FindFirstChild('Divider')if L then L.Position=UDim2.fromOffset(0,119)end cp
+=38 cq('Native skill combinations',
[[Z/C: side chop. X: cutback; sprinting X: knock-on. XX: rainbow.]])elseif ce==
'Keeper'then cr('autoKeeper','Smart auto goalkeeper',
[[Cover shooting angles and time native saves. Only active as goalkeeper.]])cq(
'Manual control',
[[Movement input takes over positioning. Automatic saves stay ready.]])elseif ce
=='Defense'then cr('autoPoke','Smart auto poke',
[[Challenge reachable opponent possession. Prefer a poke to a risky slide.]])cr(
'autoSlide','Smart slide tackle',
[[Intercept aligned runs with a clear lane. Avoid tackles from behind.]])else
cr('resumeOnTeleport','Resume after teleport',
[[Keep the Hub and Soccer tools through lobby and ranked-server changes.]])local
F,H=cq('Teleport resume',B and B.status or'Preparing resume')local I=cq(
'Release character controls',
[[Stop current setups and keeper positioning. Shooting stays enabled.]])aQ(aP(I,
'Soccer release controls','Release',function()cd.releaseControls(
'Character assists released',true)bL(false)end),cm-116,8,76,36)cr('cycleEnabled'
,'Lobby shortcuts','Rejoin the same team as an outfield player or goalkeeper.')
local J=cq('Rejoin as normal player',
'Same team, outfield role. Click to bind; Escape cancels.')ah.soccerBindButton=
aP(J,'Soccer lobby bind',aA.cycleKey,function()cd.captureKey()end)aQ(ah.
soccerBindButton,cm-116,8,76,36)local K=cq('Rejoin as goalkeeper',
'Keep the same team and request its goalkeeper slot.')ah.soccerGoalieBindButton=
aP(K,'Soccer goalie bind',aA.goalieCycleKey,function()cd.captureKey('goalie')end
)aQ(ah.soccerGoalieBindButton,cm-116,8,76,36)local L=cq('Goalkeeper rejoin',
'The server must have a goalkeeper slot available.')aQ(aP(L,'Run goalie cycle',
'Run',function()cd.cycleLobby(true)end),cm-116,8,76,36)local M,N=cq(
'Lobby cycle',cd.cycleStatus)ah.soccerCycleStatus=N aQ(aP(M,'Run lobby cycle',
'Run',function()cd.cycleLobby()end),cm-116,8,76,36)end co.Size=UDim2.fromOffset(
cm,cp+8)local F=aL(aN(cn,'Shot inspector',ai.deep),16,ai.border)aQ(F,ck and cm+
16 or 0,ck and 0 or co.Size.Y.Offset+16,cl,340)local H=ce=='Defense'or ce==
'Keeper'or ce=='Dribbling'or ce=='Aerial'aQ(aO(F,H and'Live feedback'or
'Shot feedback',13,Enum.Font.GothamBold),16,18,cl-32,24)aQ(aO(F,H and
'LIVE DECISIONS'or'PREDICTED FLIGHT',9,Enum.Font.GothamBold,ai.accent),16,46,cl-
32,18)local I=ce=='Aerial'and cd.trickExtras.aerialFeedback()or ce=='Defense'and
cd.defenseFeedback()or ce=='Dribbling'and cd.selfSetup.feedback()or ce=='Keeper'
and cd.autoplay.feedback(ce)or cd.feedback()ah.soccerFeedback=aQ(aO(F,I,11,nil,
ai.muted),16,84,cl-32,220)ah.soccerFeedback.TextWrapped=true ah.soccerFeedback.
TextYAlignment=Enum.TextYAlignment.Top cn.Size=UDim2.new(1,0,0,ck and math.max(
co.Size.Y.Offset,340)or co.Size.Y.Offset+356)local J=bZ(cb,'Soccer actions',40,4
)aQ(aP(J,'Unload Ragdoll Soccer','Unload',function()aq()cd.cleanup()A=nil aY:
SetAttribute('SoccerLoaded',false)bL(false)end),0,0,110,36)end bv=function(cb)if
not b:Guard()then return end assert(game.PlaceId==134954408729617,
'Join Basketball Duels to use these controls.')if not w or not w.active then w=C
[10773229738]()for cc,cd in pairs(aH)do w[cc]=cd end end bp()aj.page=
'Basketball Duels'if not b:IsAllowed()then w.cleanup()w=nil return end bM=nil aY
:SetAttribute('BasketballLoaded',true)bG.Text='Open Basketball Duels'bG.Size=
UDim2.fromOffset(190,44)bL(true)bE(true,true)return w end local function cb(cc,
cd)b1(cc,cd,'Basketball Duels / Connected to your ZeroH workspace')if not w or
not w.active then ah.unloadedPage(cc,cd,'Basketball Duels')return end local ce=w
local cf=3 local cg,ch,ci=a.categories(cd,4)local cj=bZ(cc,
'Basketball categories',ci,2)for ck,cl in ipairs({'Shooting','Handling',
'Defense','Session'})do local cm=ah.section==cl local cn=aP(cj,'Basketball '..cl
,cl,function()ah.section=cl bL(true)end,false,true)local co=((ck-1)%cg)*(ch+6)
local cp=math.floor((ck-1)/cg)*46 aQ(cn,co,cp,ch,44)cn.TextColor3=cm and ai.
accent or ai.muted cn.TextSize=12 if cm then aQ(aN(cj,
'Active category underline',ai.accent),(ck-1)*86,41,80,2)end end local ck=cd>=
550 and ce.showHUD local cl=ck and 184 or cd local cm=ck and cd-cl-16 or cd
local cn=bZ(cc,'Basketball workspace',430,3)local co=aL(aN(cn,
'Grouped game controls',ai.surface),16,ai.border)co.Size=UDim2.fromOffset(cm,0)
co.AutomaticSize=Enum.AutomaticSize.Y aW(co,18)aV(co,0)local cp=0 local function 
cq(cr,D,E)cp+=1 local F=cm-36 local H=bZ(co,cr,78,cp)local I=aO(H,cr,13,Enum.
Font.GothamBold,ai.ink)aQ(I,0,10,F-E-8,24)local J=aO(H,D,11,nil,ai.muted)aQ(J,0,
37,F-8,28)J.TextWrapped=true aQ(aN(H,'Control divider',ai.border),0,76,F,1)
return H,F end local function cr()end local function D(E,F,H)local I,J=cq(F,H,88
)local K=J local L=ce[E]local M=aP(I,F..' toggle','',function()ce[E]=not ce[E]
bL(false)end,false,true)aQ(M,K-64,6,44,44)M:SetAttribute('ToggleState',L)local N
=aL(aN(M,'Switch track',L and ai.accent or ai.border),12)aQ(N,3,10,38,24)local O
=aL(aN(N,'Thumb',L and ai.deep or ai.ink),9)aQ(O,L and 19 or 3,3,18,18)end local 
function E(F,H,I,J,K,L,M)local N,O=cq(H,I,90)local P=O N.Size=UDim2.fromOffset(P
,110)N:FindFirstChild('Control divider').Position=UDim2.fromOffset(0,108)local Q
=aL(aJ('TextBox',N,{Name=F..' value',Text='',ClearTextOnFocus=false,
BackgroundColor3=ai.deep,TextColor3=ai.accent,Font=Enum.Font.GothamMedium,
TextSize=13}),9,ai.border)aQ(Q,P-68,8,68,30)local R=aL(aN(N,F..' rail',ai.border
),3)aQ(R,0,83,P,4)local S=aL(aN(R,'Fill',ai.accent),3)local T=aL(aN(R,'Thumb',ai
.ink),7)T.Size=UDim2.fromOffset(14,14)T.AnchorPoint=Vector2.new(0.5,0.5)local U=
aJ('TextButton',R,{Name=F..' slider',Text='',BackgroundTransparency=1,Size=UDim2
.new(1,20,0,44),Position=UDim2.fromOffset(-10,-20)})local function V(W)W=math.
clamp(math.floor((W-J)/L+0.5)*L+J,J,K)ce[F]=W if F=='percentage'then ce.
usePercentage=W<100 end local X=(W-J)/(K-J)S.Size=UDim2.fromScale(X,1)T.Position
=UDim2.fromScale(X,0.5)Q.Text=(L<1 and string.format('%.2f',W)or tostring(W))..M
end V(ce[F])Q.FocusLost:Connect(function()V(tonumber((Q.Text:gsub('[^%d%.%-]',''
)))or ce[F])end)local W local function X(Y)if R.AbsoluteSize.X>0 then V(J+(Y-R.
AbsolutePosition.X)/R.AbsoluteSize.X*(K-J))end end U.InputBegan:Connect(function
(Y)if Y.UserInputType==Enum.UserInputType.MouseButton1 or Y.UserInputType==Enum.
UserInputType.Touch then W=Y X(Y.Position.X)end end)table.insert(y,d.
InputChanged:Connect(function(Y)if W and(Y==W or Y.UserInputType==Enum.
UserInputType.MouseMovement)then X(Y.Position.X)end end))table.insert(y,d.
InputEnded:Connect(function(Y)if Y==W or Y.UserInputType==Enum.UserInputType.
MouseButton1 then W=nil end end))end if ah.section=='Shooting'then cr('SHOOTING'
)D('enabled','Auto Green','Hold shoot; release at the green target.')E(
'percentage','Green Chance','Chance of assisting each shot.',0,100,1,'%')D(
'preserveFakes','Preserve Pump Fakes','Quick taps under 160 ms stay manual.')E(
'timingOffset','Release Adjustment','Negative values release earlier.',-100,100,
5,' ms')end if ah.section=='Handling'then cr('BALL HANDLING')D('autoDribble',
'Auto Dribble','Repeat crossovers; pause for shots and manual actions.')E(
'dribbleInterval','Dribble Interval','Time between automatic crossovers.',0.35,
1.5,0.05,' s')end if ah.section=='Defense'then cr('DEFENSE')D('autoBlock',
'Auto Block','Block nearby shot gathers.')D('autoSteal','Auto Steal',
'Attempt steals near the opposing ball handler.')E('defenseRange',
'Defense Distance','Range for defensive assistance.',2,8,0.5,' ft')E(
'stealInterval','Steal Interval','Minimum time between steal attempts.',0.75,2,
0.05,' s')end if ah.section=='Session'then cr('SESSION')D('jumpersOnly',
'Jump Shots Only','Keep layups and dunks under manual control.')D('showHUD',
'Shot Feedback','Show timing, contest and recent releases here.')end if ce.
showHUD then local F=aL(aN(cn,'Shot feedback',ai.deep),16,ai.border)aQ(F,ck and
cm+16 or 0,ck and 0 or 440,cl,350)aQ(aO(F,'Shot feedback',13,Enum.Font.
GothamBold),16,18,cl-32,24)aQ(aO(F,'LATEST SHOT',9,Enum.Font.GothamBold,ai.muted
),16,44,cl-32,18)ah.shotGrade=aQ(aO(F,ce.lastResult and tostring(ce.lastResult.
grade)or'Waiting',26,Enum.Font.GothamBold,ai.accent),16,82,cl-32,40)for H=1,7 do
local I=aL(aN(F,'Timing segment '..H,(H==4 or H==5)and ai.accent or ai.border),3
)aQ(I,16+(H-1)*((cl-32)/7),151,(cl-44)/7,(H==4 or H==5)and 20 or 12)end x=aQ(aO(
F,ce.feedback(),11,nil,ai.muted),16,190,cl-32,142)x.TextYAlignment=Enum.
TextYAlignment.Top x.TextWrapped=true x.TextTruncate=Enum.TextTruncate.None end
local function F()if not cn.Parent then return end local H=co.AbsoluteSize.Y cn.
Size=UDim2.new(1,0,0,math.max(H,ce.showHUD and(ck and 350 or H+366)or 0))local I
=cn:FindFirstChild('Shot feedback')if I and not ck then I.Position=UDim2.
fromOffset(0,H+16)end end table.insert(y,co:GetPropertyChangedSignal(
'AbsoluteSize'):Connect(F))task.defer(F)local H local I=0 local function J(K,L)
if not H then cf+=1 H=bZ(cc,'Basketball actions',40,cf)end local M={[
'Reset Session Stats']='Reset stats',['Disable All Automation']='Disable all',[
'Unload Basketball Duels']='Unload'}local N=math.min(126,math.floor((cd-16)/3))
aQ(aP(H,K,M[K]or K,L),I*(N+8),0,N,36)I+=1 end J('Reset Session Stats',function()
ce.resetStats()bL(false)end)J('Disable All Automation',function()ce.disableAll()
bL(false)end)J('Unload Basketball Duels',function()aq()ce.cleanup()w=nil aY:
SetAttribute('BasketballLoaded',false)bG.Text=''bG.Size=UDim2.fromOffset(56,56)
bL(false)end)end local cc=0 local cd=g.Heartbeat:Connect(function(cd)cc+=cd if
cc<0.2 then return end cc=0 if z and z.active then if ah.animalSummary and ah.
animalSummary.Parent then ah.animalSummary.Text=z.status end if ah.
animalFeedback and ah.animalFeedback.status.Parent then ah.animalFeedback.status
.Text=z.mothStatus for ce,cf in ipairs({'mothShots','mothCatches','mothShards'})
do ah.animalFeedback[cf].Text=tostring(z[cf]or 0)end end end if A and A.active
then if ah.soccerFeedback and ah.soccerFeedback.Parent then local ce=ah.
soccerSection ah.soccerFeedback.Text=ce=='Aerial'and A.trickExtras.
aerialFeedback()or ce=='Defense'and A.defenseFeedback()or ce=='Dribbling'and A.
selfSetup.feedback()or ce=='Keeper'and A.autoplay.feedback(ce)or A.feedback()end
if ah.soccerBindButton and ah.soccerBindButton.Parent then ah.soccerBindButton.
Text=A.binding=='team'and'Press key...'or aA.cycleKey end if ah.
soccerGoalieBindButton and ah.soccerGoalieBindButton.Parent then ah.
soccerGoalieBindButton.Text=A.binding=='goalie'and'Press key...'or aA.
goalieCycleKey end for ce,cf in pairs(ah.soccerSetupButtons or{})do if cf.button
.Parent then cf.button.Text=A.binding==ce and'Press key...'or aA[cf.field]end
end if ah.soccerSetupChain and ah.soccerSetupChain.Parent then ah.
soccerSetupChain.Text=A.selfSetup.chain and'Stop'or'Chain'end if ah.
soccerSetupBicycle and ah.soccerSetupBicycle.Parent then ah.soccerSetupBicycle.
Text=A.selfSetup.bicycle and'Stop'or'Bicycle'end if ah.soccerFinishChoice and ah
.soccerFinishChoice.Parent then ah.soccerFinishChoice.Text=aA.finishChoice end
if ah.soccerCycleStatus and ah.soccerCycleStatus.Parent then ah.
soccerCycleStatus.Text=A.cycleStatus end end if w and w.active and x and x.
Parent and a2.Visible then x.Text=w.feedback()if ah.shotGrade and ah.shotGrade.
Parent then ah.shotGrade.Text=w.lastResult and tostring(w.lastResult.grade)or
'Waiting'end end end)local ce={enabled={equip=false,pull=false,throw=false},
message='Ready',busy=false}au(ce.enabled,ax.food)local cf='Game library'local cg
=120219252362013 local function ch(ci,...)if ci~='Training_Stop'and not b:
IsAllowed()then return false,'Validate your ZeroH key.'end if game.PlaceId~=cg
then return false,'Join Throw Food For Animals first'end local cj=game:
GetService('ReplicatedStorage'):FindFirstChild('Remotes')local ck=cj and cj:
FindFirstChild(ci)if not ck or not ck:IsA('RemoteFunction')then return false,ci
..' unavailable'end local cl,cm=pcall(ck.InvokeServer,ck,...)if not cl then
return false,tostring(cm)end if cm==false then return false,ci..' rejected'end
return true,tostring(cm)end function ah.stopFood()for ci in pairs(ce.enabled)do
ce.enabled[ci]=false end ch('Training_Stop')end local function ci()local cj=
workspace:FindFirstChild('Plots')if not cj then return nil end for ck,cl in
ipairs(cj:GetChildren())do if cl:GetAttribute('OwnerUserId')==j.UserId then
return cl end end return nil end local function cj()local ck=ci()return ck and
ck:FindFirstChild('PullUpStand',true)end local function ck()local cl=cj()local
cm=j.Character and j.Character:FindFirstChild('HumanoidRootPart')local cn=cl and
cl:FindFirstChild('Main',true)if not cm or not cn or not cn:IsA('BasePart')then
return false,'Bar or character unavailable'end cm.CFrame=cn.CFrame*CFrame.new(0,
0,-4)return true,'Moved to your pull-up bar'end local function cl(cm)if cm==
'equip'then return ch('Plot_EquipBest')end if cm=='pull'then local cn,co=ck()if
not cn then return cn,co end return ch('Training_Start')end if cm=='throw'then
return ch('Throw_Start')end return false,'Unknown action'end local cm={{
'Auto Equip Best','equip','Refresh your best animals every 10 seconds.'},{
'Auto Pull-Ups','pull','Go to your bar and request training.'},{
'Auto Throw Food','throw','Request a food throw every 5 seconds.'}}bs=function()
if not b:Guard()then return end bp()cf=aj.page aj.page='Throw Food Tools'bM=nil
bL(true)end local function cn(co,cp)b1(co,cp,
[[Controls for Throw Food For Animals. Server responses appear below.]])local cq
=bZ(co,'Game actions',44,2)local cr=aP(cq,'Back from tools','Back',function()ce.
enabled.pull=false ce.enabled.throw=false ch('Training_Stop')aj.page=cf bL(true)
end)aQ(cr,0,0,68,44)local D=aP(cq,'Stop training','Stop training',function()ce.
enabled.pull=false local D,E=ch('Training_Stop')ce.message=D and
'Training stop accepted'or E bL(false)end)aQ(D,76,0,math.max(130,cp-76),44)local
E=bZ(co,'Live status',114,3)E.BackgroundColor3=ai.surface E.
BackgroundTransparency=0 aL(E,12,ai.border)local F=aO(E,'',13,Enum.Font.
GothamMedium,ai.ink)F.TextWrapped=true F.TextYAlignment=Enum.TextYAlignment.Top
aQ(F,12,9,cp-24,96)local function H()local I=j:FindFirstChild('leaderstats')
local J=I and I:FindFirstChild('Throw Power')local K=ci()F.Text=string.format(
'Throw power: %s / Plot: %s\nBar: %s\n%s',J and tostring(J.Value)or'?',K and K.
Name or'none',cj()and tostring(cj():GetAttribute('StandName')or'found')or'none',
ce.message)end for I,J in ipairs(cm)do local K,L,M=table.unpack(J)local N,O=b6(
co,cp,I+3,K,M,58)O.TextWrapped=true local P local function Q()local R=ce.enabled
[L]P.Text=R and'On'or'Off'P.BackgroundColor3=R and ai.selected or ai.surface P.
TextColor3=R and ai.accent or ai.ink end P=aP(N,K..' toggle','',function()if
game.PlaceId~=cg then ce.message='Join Throw Food For Animals first'H()return
end ce.enabled[L]=not ce.enabled[L]if ce.enabled[L]then local R,S=cl(L)ce.
message=R and(K..' requested')or S if not R then ce.enabled[L]=false end elseif
L=='pull'then local R,S=ch('Training_Stop')ce.message=R and'Training stopped'or
S end Q()H()end)aQ(P,cp-70,9,58,44)Q()end H()task.spawn(function()local I=0
while a0()and E:IsDescendantOf(bf)and not bG.Visible do task.wait(1)if not E:
IsDescendantOf(bf)then break end I+=1 if I%5==0 and ce.enabled.throw then local
J,K=cl('throw')ce.message=J and'Throw requested'or K if not J then ce.enabled.
throw=false end end if I%10==0 and ce.enabled.equip then local J,K=cl('equip')ce
.message=J and'Equip requested'or K if not J then ce.enabled.equip=false end end
if I%10==0 and ce.enabled.pull then local J,K=cl('pull')ce.message=J and
'Training requested'or K if not J then ce.enabled.pull=false end end H()end end)
end local co='Game library'local cp={ore='',threshold='',balance='',cost=''}au(
cp,ax.mining)br=function()if not b:Guard()then return end bp()co=aj.page aj.page
='Mining tools'bM=nil bL(true)end local function cq(cr,D)local E=bZ(cr,
'Game actions',44,1)local F=aP(E,'Back to games','Back',function()aj.page=co bL(
true)end)aQ(F,0,0,68,44)local H=aP(E,'Roblox game link','Game link',function()
bq(p.name,'Copy the link and open it in your browser.',nil,{link=q})end)aQ(H,76,
0,D-76,44)local I=bZ(cr,'Join Eternal Mining Incremental',44,2)local J=ab==p
local K=aP(I,'Teleport to game',J and'Already in this game'or'Teleport to game',
function()if not J then bq(p.name,'Open the Roblox join prompt.',nil,{action=bx(
p)})end end,true)K.Size=UDim2.fromScale(1,1)K.Interactable=not J K.Selectable=
not J local function L(M,N,O,P,Q)aQ(aO(M,O,12,Enum.Font.GothamMedium),12,P,D-24,
18)local R=aL(aJ('TextBox',M,{Name=O,Text=cp[N],PlaceholderText='Enter a number'
,PlaceholderColor3=ai.muted,ClearTextOnFocus=false,TextXAlignment=Enum.
TextXAlignment.Left,TextColor3=ai.ink,Font=Enum.Font.GothamMedium,TextSize=14,
BackgroundColor3=ai.deep}),8,ai.border)aJ('UIPadding',R,{PaddingLeft=UDim.new(0,
9),PaddingRight=UDim.new(0,9)})aQ(R,12,P+20,D-24,36)R:GetPropertyChangedSignal(
'Text'):Connect(function()cp[N]=R.Text Q()end)end local function M(N,O)local P=
tonumber((cp[N]:gsub(',','')))if P and P>=0 and P<math.huge and(not O or P%1==0)
then return P end end local function N(O,P)local Q=bZ(cr,O,221,P)Q.
BackgroundColor3=ai.surface Q.BackgroundTransparency=0 aL(Q,12,ai.border)aQ(aO(Q
,O,15,Enum.Font.GothamBold,ai.accent),12,8,D-24,26)local R=aO(Q,'',13,nil,ai.
muted)R.TextWrapped=true R.TextTruncate=Enum.TextTruncate.None aQ(R,12,167,D-24,
44)return Q,R end local O,P=N('Ore tracker and sell reminder',3)local function Q
()local R=M('ore',true)local S=M('threshold',true)local T=R and S and S>0 and R
>=S P.TextColor3=T and ai.accent or ai.muted if not R or not S or S<=0 then P.
Text=[[Enter your ore total and a positive sell threshold (whole numbers).]]
elseif T then P.Text=('Time to sell. %.12g / %.12g ore.'):format(R,S)else P.Text
=('%.12g / %.12g ore. %.12g to go.'):format(R,S,S-R)end end L(O,'ore','Ore held'
,38,Q)L(O,'threshold','Remind me at (ore)',103,Q)Q()local R,S=N(
'Upgrade calculator',4)local function T()local U=M('balance')local V=M('cost')if
not U or not V then S.Text=
'Enter the balance and upgrade cost in the same currency.'elseif U>=V then S.
Text=('Affordable. %.12g left after buying.'):format(U-V)else S.Text=(
'You need %.12g more.'):format(V-U)end end L(R,'balance','Current balance',38,T)
L(R,'cost','Upgrade cost',103,T)T()end local function cr(D,E)b1(D,E,
'Write and save Luau drafts for this session.')local F=bZ(D,'Editor surface',252
,2)F.BackgroundColor3=ai.deep F.BackgroundTransparency=0 aL(F,12,ai.border)local
H=aO(F,'Luau draft',12,Enum.Font.GothamBold,ai.accent)aQ(H,12,6,E-24,28)local I=
aX(F,'Draft scroll')aQ(I,7,37,E-14,207)aV(I,0)aW(I,6)local J=aJ('TextBox',I,{
Name='Draft text',BackgroundTransparency=1,Font=Enum.Font.Code,TextSize=14,
TextColor3=ai.ink,PlaceholderText='-- Write a Luau draft',PlaceholderColor3=ai.
muted,ClearTextOnFocus=false,MultiLine=true,TextWrapped=true,TextXAlignment=Enum
.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,AutomaticSize=Enum.
AutomaticSize.Y,Size=UDim2.new(1,0,0,194),Text=aj.draft.text})J:
GetPropertyChangedSignal('Text'):Connect(function()aj.draft.text=J.Text end)
local K=bZ(D,'Draft actions',44,3)local L=bZ(D,'Draft status',34,4)local M=aO(L,
aj.draft.saved and'Draft snapshot saved; changes autosave.'or
'Draft changes save automatically.',12,nil,ai.muted)M.TextWrapped=true M.
TextTruncate=Enum.TextTruncate.None aQ(M,0,0,E,34)local N=7 local O=math.floor((
E-N*2)/3)local P=aP(K,'Save draft','Save draft',function()aj.draft.saved=J.Text
M.Text='Draft snapshot saved; changes autosave.'end,true)local Q=aP(K,
'Restore draft','Restore',function()if aj.draft.saved==nil then M.Text=
'Save a draft before restoring.'return end J.Text=aj.draft.saved M.Text=
'Saved draft restored.'end)local R=aP(K,'Select draft text','Select text',
function()if J.Text==''then M.Text='Enter some text to select.'return end J:
CaptureFocus()J.CursorPosition=#J.Text+1 J.SelectionStart=1 M.Text=
"Text selected. Use your device's Copy command."end)for S,T in ipairs({P,Q,R})do
aQ(T,(O+N)*(S-1),0,O,44)T.TextSize=E<255 and 11 or 13 end end local function D(E
,F,H)b2(E,F,H)local I=aP(E,'Browse games','Browse games',function()aj.page=
'Game library'bL(true)end,true)I.Size=UDim2.fromOffset(132,44)I.LayoutOrder=4
end local function E(F,H,I)local J=bZ(F,'Saved game profiles',0,1)J.
AutomaticSize=Enum.AutomaticSize.Y b0(J,H,I,true)end local function F(H)local I=
aL(aN(H,'Sunset city',Color3.new(1,1,1)),17,ag('#945A84'))I.ClipsDescendants=
true local J=aJ('UIGradient',I,{Color=ColorSequence.new({ColorSequenceKeypoint.
new(0,ag('#21183D')),ColorSequenceKeypoint.new(0.48,ag('#633B75')),
ColorSequenceKeypoint.new(0.78,ag('#CD6F88')),ColorSequenceKeypoint.new(1,ag(
'#EE9F86'))}),Rotation=90})J.Name='Sunset gradient'local function K(L,M,N,O,P,Q)
local R=aL(aN(I,L,ag(M)),999)R.AnchorPoint=Vector2.new(0.5,0.5)R.Position=UDim2.
fromScale(N,O)R.Size=UDim2.new(P,0,P,0)R.BackgroundTransparency=1-Q aJ(
'UIAspectRatioConstraint',R,{AspectRatio=1})return R end K('Sun haze','#FFD2AA',
0.73,0.51,0.49,0.12)local L=K('Sun','#FFFFFF',0.73,0.51,0.38,1)aM(L,ag('#FFDAA8'
),ag('#EE8F8B'),90)for M,N in ipairs({{0.12,0.34},{0.39,0.28},{0.56,0.35},{0.82,
0.2},{0.92,0.32}})do local O=aN(I,'Sky light',ag('#FFE4D1'))O.Position=UDim2.
fromScale(N[1],N[2])O.Size=UDim2.fromOffset(2,2)O.BackgroundTransparency=0.38
end local M=aN(I,'Waterfront',Color3.new(1,1,1))M.Position=UDim2.fromScale(0,
0.73)M.Size=UDim2.fromScale(1,0.28)aM(M,ag('#442948'),ag('#211B37'),90)local N=
aN(I,'Horizon',ag('#FFAC95'))N.Position=UDim2.fromScale(0,0.73)N.Size=UDim2.new(
1,0,0,1)N.BackgroundTransparency=0.45 for O,P in ipairs({{0.02,0.07,0.13},{0.1,
0.1,0.22},{0.21,0.07,0.16},{0.29,0.11,0.29},{0.41,0.06,0.19},{0.48,0.12,0.13},{
0.61,0.08,0.22},{0.7,0.1,0.29},{0.81,0.07,0.17},{0.89,0.09,0.24}})do local Q,R,S
=unpack(P)local T=aN(I,'Building '..O,ag(O%2==0 and'#31213D'or'#422A4C'))T.
Position=UDim2.fromScale(Q,0.73-S)T.Size=UDim2.fromScale(R,S)if O%2==0 then
local U=aN(T,'Roof',T.BackgroundColor3)U.Position=UDim2.fromScale(0.22,-0.13)U.
Size=UDim2.fromScale(0.56,0.15)end for U=1,3 do local V=aN(T,'Window',ag(
'#E9A28A'))V.Position=UDim2.fromScale(0.24+(U%2)*0.31,U*0.21)V.Size=UDim2.new(
0.22,0,0,2)V.BackgroundTransparency=0.38 end end for O=1,5 do local P=aN(I,
'Light reflection',ag('#F69E94'))P.AnchorPoint=Vector2.new(0.5,0)P.Position=
UDim2.fromScale(0.73+(O%2)*0.05,0.75+O*0.032)P.Size=UDim2.new(0.22-O*0.025,0,0,1
)P.BackgroundTransparency=0.55+O*0.07 end local O=aL(aO(I,'Z',19,Enum.Font.
GothamBold,ag('#341C41')),8)O.BackgroundTransparency=0 O.BackgroundColor3=ag(
'#FFD0B5')O.TextXAlignment=Enum.TextXAlignment.Center aQ(O,18,17,33,33)local P=
aO(I,'Zeroh Scripts',32,Enum.Font.GothamBold,ag('#FFF0E7'))P.Position=UDim2.
fromOffset(18,57)P.Size=UDim2.new(1,-36,0,42)if aj.themeName~='Vice Sunset'then
J.Color=ColorSequence.new(ai.deep,ai.selected)for Q,R in ipairs(I:
GetDescendants())do if R:IsA('Frame')then R.BackgroundColor3=R.Name=='Sun'and ai
.accent or ai.selected elseif R:IsA('UIGradient')then R.Color=ColorSequence.new(
ai.deep,ai.selected)elseif R:IsA('UIStroke')then R.Color=ai.border elseif R:IsA(
'TextLabel')then R.TextColor3=ai.ink end end O.BackgroundColor3=ai.accent O.
TextColor3=ai.deep P.TextColor3=ai.ink end return I,P end function ah.
startupSurface(H)local I=aJ('ImageLabel',H,{Name='Startup ZH logo',Image=b:Logo(
),BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit})local J=aO(H,
'YOUR NEXT SESSION',10,Enum.Font.GothamBold,ai.accent)local K=aO(H,'ZEROH',38,
Enum.Font.GothamBold,ai.ink)local L=aO(H,'Preparing your workspace',13,Enum.Font
.GothamMedium,ai.muted)local M=aO(H,'0%',11,Enum.Font.GothamMedium,ai.muted)for
N,O in ipairs({J,K,L,M})do O.TextXAlignment=Enum.TextXAlignment.Center end local
N=aL(aN(H,'Workspace loading track',ai.border),3)local O=aL(aN(N,
'Workspace loading progress',ai.accent),3)O.Size=UDim2.fromScale(0,1)local 
function P(Q,R)local S=math.max(20,math.floor(R*0.15))local T=math.min(320,Q-40)
aQ(I,Q/2-70,S,140,95)aQ(J,0,S+112,Q,20)aQ(K,0,S+150,Q,48)aQ(L,0,S+218,Q,26)aQ(N,
(Q-T)/2,S+266,T,4)aQ(M,0,S+286,Q,20)end return L,M,O,P end local function H(I,J)
ah.loading=true ah.renderReady=false ah.iconReady=false task.spawn(function()
local K=pcall(function()game:GetService('ContentProvider'):PreloadAsync({
'rbxthumb://type=GameIcon&id='..tostring(game.GameId)..'&w=150&h=150'})end)ah.
iconReady=true if aY.Parent then aY:SetAttribute('LoadingIconResult',K and
'Loaded'or'Fallback')end end)a2.Visible=true local K=aJ('Frame',I,{Name=
'Startup',BackgroundTransparency=1,BorderSizePixel=0,Active=true,ZIndex=9})local
L,M,N,O=ah.startupSurface(K)local function P()local Q=a2.Size.X.Offset local R=
a2.Size.Y.Offset if Q<100 or R<150 then return end local S=ah.sidebarWidth or(Q<
620 and 108 or 148)K.Position=UDim2.fromOffset(S+20,80)K.Size=UDim2.fromOffset(Q
-S-40,R-100)O(K.Size.X.Offset,K.Size.Y.Offset)end ah.fitLoading=P local Q=os.
clock()local R=1 aY:SetAttribute('LoadingStarted',Q)aY:SetAttribute(
'MinimumLoadingSeconds',R)aY:SetAttribute('LoadingState','Loading')aY:
SetAttribute('LoadingPlacement','Inside Dock window')local S S=g.Heartbeat:
Connect(function()if not a0()or not K.Parent then S:Disconnect()return end local
T=os.clock()-Q local U=game:IsLoaded()local V=(U and 1 or 0)+(ah.renderReady and
1 or 0)+(ah.iconReady and 1 or 0)local W=V/3 N.Size=UDim2.fromScale(W,1)M.Text=
string.format('%02d%%',math.floor(W*100))L.Text=not U and'Waiting for Roblox'or
not ah.renderReady and'Building your workspace'or not ah.iconReady and
'Loading your game icon'or'Your workspace is ready'aY:SetAttribute(
'LoadingElapsed',T)if T>=R and V==3 then S:Disconnect()N.Size=UDim2.fromScale(1,
1)ah.loading=false ah.fitLoading=nil aY:SetAttribute('LoadingState','Transition'
)J()end end)P()return K,P,function()if S then S:Disconnect()end ah.loading=false
ah.fitLoading=nil end end local I,J local K local L local M=0 bL=function(N)if
not a0()then return end local O=a1.AbsoluteSize if O.X<250 or O.Y<220 then
return end local P=a.layout(O.X,O.Y)local Q,R,S,T,U,V=P.width,P.height,P.mobile,
P.inset,P.header,P.sidebar local W=bf.CanvasPosition I,J=O.X,O.Y a2.Size=UDim2.
fromOffset(Q,R)a8(a4)bY()ah.recolor()b:SetTheme(ai)bN=S bO=false bb.Visible=
false bc.Visible=not S bd.Visible=true bn.Visible=true bc.BackgroundColor3=ai.
sidebar local X=bc:FindFirstChildOfClass('UICorner')if X then X.CornerRadius=
UDim.new(0,26)end bS.Visible=S bQ.Visible=S aQ(bQ,10,10,44,44)bQ.ZIndex=6 aQ(bS,
V-50,8,44,44)bB.Visible=false bW.Visible=false bV.Parent=bc bV.Text='WORKSPACE'
bV.Visible=true aQ(bV,14,18,V-28,18)bX.Visible=true bX.Text=d.TouchEnabled and
'Drag the header. Tap ZH to toggle.'or'Drag the header. Right Shift toggles.'bX.
TextSize=10 bX.TextWrapped=true aQ(bX,14,R-U-58,V-28,40)aQ(a9,0,0,Q,U)aQ(bi,S
and 60 or 22,14,S and 34 or 44,36)bi.Text=''bi.BackgroundTransparency=1 aQ(bj,S
and 102 or 76,14,S and 86 or 130,20)if not ah.brandSubtitle then ah.
brandSubtitle=aO(ba,'STUDIO WORKSPACE',9,Enum.Font.GothamMedium,ai.muted)end ah.
brandSubtitle.Visible=not S ah.brandSubtitle.TextColor3=ai.muted aQ(ah.
brandSubtitle,S and 102 or 76,36,S and 86 or 140,14)bj.TextSize=15 bj.Visible=
not S or Q>=330 bk.Visible=false aQ(ba,0,0,P.dragWidth,U)aQ(bF,Q-54,10,44,44)bF.
ZIndex=6 aQ(ah.themeButton,S and Q-136 or Q-198,12,S and 72 or 126,40)ah.
themeButton.ZIndex=6 ah.themeButton.Text=S and'Theme'or aj.themeName bK()bG.
BackgroundColor3=ai.surface local Y=bG:FindFirstChildOfClass('UIStroke')if Y
then Y.Color=ai.accent Y.Thickness=1.5 end aQ(bl,0,U,Q,1)aQ(bc,0,U+1,V,R-U-1)aQ(
bn,V-1,0,1,R-U)aQ(be,8,54,V-16,R-U-120)be.ScrollBarThickness=2 be.
ScrollBarImageColor3=ai.border be.ScrollingEnabled=true be.CanvasSize=UDim2.
fromOffset(0,#bT*48)local Z=not ah.loading and ah.activeTab()or nil for _,cs in
ipairs(bT)do local ct=bP[cs[1] ]aQ(ct,0,(_-1)*48,V-16,42)local cu=cs[1]==Z local
cv=ct:FindFirstChild('Selection')cv.Visible=cu cv.BackgroundColor3=ai.selected
local cw=cv:FindFirstChild('Accent')if cw then cw.Visible=false end local cx=ct:
FindFirstChildOfClass('TextLabel')aQ(cx,36,0,V-54,42)cx.TextXAlignment=Enum.
TextXAlignment.Left cx.TextSize=S and 10 or 12 cx.TextColor3=cu and ai.accent or
ai.muted local cy=ct:FindFirstChild(cs[2]..' icon')aQ(cy,10,12,18,18)for cz,cA
in ipairs(cy:GetChildren())do cA.BackgroundColor3=cu and ai.accent or ai.muted
end end ah.sidebarWidth=V local cs=UDim2.fromOffset(P.pageX,U+1)if L then L:
Cancel()end bg.Position=cs bg.Size=UDim2.fromOffset(Q-P.pageX,math.max(1,R-U-1))
bf.Size=UDim2.fromScale(1,1)bf.Active=true bf.ScrollingEnabled=true bf.
ScrollBarThickness=6 local ct=K~=aj.page local cu=Q-P.pageX-T*2-bf.
ScrollBarThickness local cv=cu>=620 and 2 or 1 for cw,cx in ipairs(y)do cx:
Disconnect()end table.clear(y)x=nil ah.shotGrade=nil ah.animalSummary=nil ah.
animalFeedback=nil ah.soccerFeedback=nil ah.soccerBindButton=nil ah.
soccerGoalieBindButton=nil ah.soccerCycleStatus=nil ah.soccerSetupButtons=nil ah
.soccerSetupChain=nil ah.soccerSetupBicycle=nil ah.soccerFinishChoice=nil bf:
ClearAllChildren()aW(bf,T)aV(bf,S and 10 or 10)ah.heading(bf,cu)if aj.page==
'Themes'then ah.themesPage(bf,cu)elseif aj.page=='Game library'then b5(bf,cu,cv)
elseif aj.page=='Overview'then D(bf,cu,S)elseif aj.page=='Favorites'then E(bf,cu
,cv)elseif aj.page=='Snipe For Animals'then b9(bf,cu)elseif aj.page==
'Ragdoll Soccer'then ca(bf,cu)elseif aj.page=='Basketball Duels'then cb(bf,cu)
elseif aj.page=='Universal scripts'then ah.universalSection(bf,cu,2)elseif aj.
page=='Universal'then b8(bf,cu)elseif aj.page=='Session tools'then ah.
sessionPage(bf,cu)elseif aj.page=='Mining tools'then cq(bf,cu)elseif aj.page==
'Throw Food Tools'then cn(bf,cu)elseif aj.page=='Editor'then cr(bf,cu)else b7(bf
,cu)end bf.CanvasPosition=N and Vector2.zero or W if ct then bg.Position=cs+
UDim2.fromOffset(14,0)L=aK(bg,0.24,{Position=cs})end bg.Visible=not ah.loading
ah.themeButton.Interactable=not ah.loading for cw,cx in pairs(bP)do cx.
Interactable=not ah.loading end if ah.fitLoading then ah.fitLoading()end K=aj.
page aY:SetAttribute('CurrentPage',aj.page)ah.renderReady=true end local cs,ct,
cu local cv=false bE=function(cw,cx)if not a0()or cs then return end a5=nil if
cw and not cx and not cv and aj.reopen~='Last page'then aj.page=aj.reopen end if
cw then cv=false else cv=aj.page~='Game library'and aj.page~='Settings'end bM=
nil bR(false)bp()aY:SetAttribute('Minimized',not cw)M+=1 local cy=M bG.Visible=
true if a7 then a7.cancel()end if a6 then a6.cancel()end if cw then a2.Visible=
true bh.Scale=0.96 bL(true)aK(bh,0.42,{Scale=1})else aK(bh,0.18,{Scale=0.96}).
Completed:Once(function(cz)if cz==Enum.PlaybackState.Completed and a0()and M==cy
then a2.Visible=false end end)end if d.PreferredInput==Enum.PreferredInput.
Gamepad then e.SelectedObject=cw and bP[ah.activeTab()]or bG end end local cw=
aJ('ScreenGui',k,{Name=m,Enabled=false,ResetOnSpawn=false,ScreenInsets=Enum.
ScreenInsets.None,ClipToDeviceSafeArea=false,SafeAreaCompatibility=Enum.
SafeAreaCompatibility.None,DisplayOrder=aY.DisplayOrder-1})local cx=aN(cw,
'Sunset backdrop',Color3.new(1,1,1))cx.Size=UDim2.fromScale(1,1)cx.
BackgroundTransparency=0.28 aM(cx,ag('#382343'),ag('#10192C'),32)cs,ct,cu=H(a2,
function()cs:Destroy()cs=nil aK(cx,0.6,{BackgroundTransparency=1}).Completed:
Once(function()cw:Destroy()end)aY:SetAttribute('LoadingState','Ready')bE(true)
end)a6=a.bind({target=a2,handle=ba,input=d,enabled=function()return a0()and a2.
Visible and not bo.Visible and not bO end,apply=function(cy)a8(Vector2.new(cy.X.
Offset,cy.Y.Offset))end})local cy=d.InputBegan:Connect(function(cy,cz)if not a0(
)or d:GetFocusedTextBox()then return end if cy.KeyCode==Enum.KeyCode.RightShift
then bE(not a2.Visible)elseif cz then return elseif cy.KeyCode==Enum.KeyCode.
Escape and bo.Visible then bp()elseif cy.KeyCode==Enum.KeyCode.Escape and bO
then bR(false)end end)local function cz()if w then for cA in pairs(aH)do local N
=w[cA]if type(N)==type(aH[cA])then aH[cA]=N end end end return{version=1,userId=
j.UserId,hub=ar(aj),window={x=a4.X,y=a4.Y},launcher={x=bG.Position.X.Offset,y=bG
.Position.Y.Offset},basketball=ar(aH),soccer=ar(aA),animals=ar(az),utilities={
antiIdle=ah.utilities.antiIdle},food=ar(ce.enabled),mining=ar(cp)}end local cA
local N if ax.version==1 then local O,P=pcall(ak.JSONEncode,ak,ax)if O then N=P
end end local O=0 local P=false aq=function()local Q=cz()am[an]=ar(Q)if not ap
or as(Q,cA)then return end local R,S=pcall(ak.JSONEncode,ak,Q)local T,U=false,S
if R then if N then pcall(writefile,al..'.bak',N)end T,U=pcall(writefile,al,S)
end if T then cA=Q N=S ao='All settings saved automatically'O=os.clock()+0.75
else ao='Saved for this session; file save failed (retrying)'O=os.clock()+5 if
not P then P=true warn('ZeroH settings could not be written: '..tostring(U))end
end aY:SetAttribute('SettingsSaveStatus',ao)end local Q=0 local R=g.Heartbeat:
Connect(function(R)Q+=R if Q<0.25 then return end Q=0 if not a0()then return end
am[an]=cz()if os.clock()>=O then aq()end end)local S=(function()local S={
revision='ZeroH-resume-55',codePath='ZeroH-Hub-resume.luau',statePath=
'ZeroH-Hub-resume.json'}function S.bootstrap()return string.format(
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
,S.statePath,S.codePath)end function S.new(T)local U={ready=false,queued=false,
status='Resume cache not prepared'}local V=false local function W(X)local Y={
revision=S.revision,enabled=X,soccer=T.soccer(),bytes=U.bytes}T.write(S.
statePath,T.encode(Y))end function U.prepare(X)if V or type(X)~='string'or#X<
1000 or type(T.queue)~='function'or type(T.compile(X))~='function'then U.status=
type(T.queue)=='function'and'Resume cache unavailable'or
'Executor cannot queue teleports'return false end local Y=pcall(function()T.
write(S.codePath,X)assert(T.read(S.codePath)==X,'cache readback failed')U.bytes=
#X W(T.enabled())end)U.ready=Y U.status=Y and
'Ready for lobby / server teleports'or'Resume storage unavailable'return Y end
function U.sync()if V or not U.ready then return false end local X=pcall(W,T.
enabled())if not X then U.status='Resume storage unavailable'end return X end
function U.teleport(X)if V then return false end if X=='Failed'then U.queued=
false U.status='Teleport failed; resume stays ready'return false end if X~=
'Started'and X~='RequestedFromServer'and X~='InProgress'then return false end if
U.queued or not T.enabled()or not U.ready then return false end if not U.sync()
then return false end local Y=pcall(T.queue,S.bootstrap())U.queued=Y U.status=Y
and'Queued for the next server'or'Executor could not queue the Hub'return Y end
function U.cleanup()if V then return end if U.ready and not U.queued then pcall(
W,false)end V=true end local X,Y,Z=pcall(function()return T.read(S.codePath),T.
decode(T.read(S.statePath))end)if X and type(Y)=='string'and#Y>1000 and type(Z)
=='table'and Z.revision==S.revision and Z.bytes==#Y and type(T.compile(Y))==
'function'then U.bytes=#Y U.ready=true U.sync()end return U end return S end)()
local T=type(queue_on_teleport)=='function'and queue_on_teleport or type(
queueonteleport)=='function'and queueonteleport or type(syn)=='table'and syn.
queue_on_teleport B=S.new({compile=loadstring,decode=function(U)return ak:
JSONDecode(U)end,read=function(U)return readfile(U)end,write=function(U,V)return
writefile(U,V)end,encode=function(U)return ak:JSONEncode(U)end,queue=T,enabled=
function()return aA.resumeOnTeleport end,soccer=function()return A~=nil and A.
active end})aY:SetAttribute('TeleportResumeStatus',B.status)local U=j.OnTeleport
:Connect(function(U)aq()B.teleport(U.Name)aY:SetAttribute('TeleportResumeStatus'
,B.status)end)aY:SetAttribute('SettingsSaveStatus',ao)aY.Destroying:Connect(
function()B.cleanup()ah.cleanup()aq()if z then z.cleanup()z=nil end R:
Disconnect()U:Disconnect()cd:Disconnect()for V,W in ipairs(y)do W:Disconnect()
end if A then A.cleanup()A=nil end if w then w.cleanup()end cy:Disconnect()a6.
destroy()a7.destroy()cu()if cw.Parent then cw:Destroy()end end)a1:
GetPropertyChangedSignal('AbsoluteSize'):Connect(function()if not a0()then
return end if cs then ct()end if a1.AbsoluteSize.X~=I or a1.AbsoluteSize.Y~=J
then a5=nil bp()bL(false)end end)task.defer(ct)b:Attach(aY,a2,{apply=function(V)
a8(Vector2.new(V.X.Offset,V.Y.Offset))end})task.defer(bL,true)if ac then task.
defer(function()local V,W=pcall(function()return game:GetService(
'MarketplaceService'):GetProductInfoAsync(ab.placeId,Enum.InfoType.Asset)end)if
not V or not a0()or type(W.Name)~='string'or W.Name==''then return end ab.name=W
.Name if(aj.page=='Game library'or aj.page=='Favorites')and not d:
GetFocusedTextBox()then bL(false)end end)end return{EnableTeleportResume=
function(V)if not a0()then return false end local W=B.prepare(V)aY:SetAttribute(
'TeleportResumeStatus',B.status)return W end,SetAntiIdle=function(V)if a0()then
ah.antiIdle(V)aq()end end,OpenAnimals=function()task.spawn(function()while a0()
and aY:GetAttribute('LoadingState')~='Ready'do task.wait()end if a0()then bt(
true)end end)end,OpenSoccer=function()task.spawn(function()while a0()and aY:
GetAttribute('LoadingState')~='Ready'do task.wait()end if a0()then bu(true)end
end)end,OpenBasketball=function()task.spawn(function()while a0()and aY:
GetAttribute('LoadingState')~='Ready'do task.wait()end if a0()then local V,W=
pcall(bv,false)if not V then bq('Basketball Duels','Could not load controls.',
tostring(W))end end end)end}
]==========]
local api=assert(loadstring(body))()
if type(api)=="table"and type(api.EnableTeleportResume)=="function"then api.EnableTeleportResume(body)end
return api

