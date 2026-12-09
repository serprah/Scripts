local a=game:GetService('Players')local b=game:GetService('TweenService')local c
=game:GetService('UserInputService')local d=a.LocalPlayer local e=(function()for
e,f in pairs(workspace:GetChildren())do if f:IsA('Folder')and f.Name:match(
'Tycoon%d')then if f:FindFirstChild('Owner')and f.Owner.Value==d then return f
end end end end)()local f=Instance.new('ScreenGui')f.Name='ZerohAutofarm'f.
ResetOnSpawn=false f.ZIndexBehavior=Enum.ZIndexBehavior.Sibling f.IgnoreGuiInset
=true f.Parent=(gethui and gethui())or d:WaitForChild('PlayerGui')local g={BG=
Color3.fromRGB(10,10,14),Panel=Color3.fromRGB(16,16,22),Card=Color3.fromRGB(22,
22,32),Border=Color3.fromRGB(40,40,58),Accent=Color3.fromRGB(220,200,30),AccDim=
Color3.fromRGB(90,80,10),Text=Color3.fromRGB(235,235,235),Sub=Color3.fromRGB(120
,120,145),Green=Color3.fromRGB(55,210,110),Red=Color3.fromRGB(220,65,65),
TrackOff=Color3.fromRGB(45,45,62)}local function h(i,j)local k=Instance.new(
'UICorner')k.CornerRadius=UDim.new(0,j or 8)k.Parent=i end local function i(j,k,
l)local m=Instance.new('UIStroke')m.Color=k or g.Border m.Thickness=l or 1 m.
Parent=j end local function j(k,l,m,n)local o=Instance.new('Frame')o.Size=l o.
Position=m or UDim2.new(0,0,0,0)o.BackgroundColor3=n or g.Panel o.
BorderSizePixel=0 o.Parent=k return o end local function k(l,m,n,o,p,q)local r=
Instance.new('TextLabel')r.Text=m r.TextSize=n or 14 r.TextColor3=o or g.Text r.
Font=p or Enum.Font.GothamBold r.BackgroundTransparency=1 r.TextXAlignment=q or
Enum.TextXAlignment.Left r.Size=UDim2.new(1,0,1,0)r.Parent=l return r end local
l=Instance.new('Frame')l.Size=UDim2.new(0,290,1,0)l.Position=UDim2.new(1,-305,0,
0)l.BackgroundTransparency=1 l.Parent=f local m=Instance.new('UIListLayout')m.
SortOrder=Enum.SortOrder.LayoutOrder m.VerticalAlignment=Enum.VerticalAlignment.
Bottom m.Padding=UDim.new(0,8)m.Parent=l local n=Instance.new('UIPadding')n.
PaddingBottom=UDim.new(0,20)n.Parent=l local function o(p,q,r)local s=r==
'success'and g.Green or r=='error'and g.Red or g.Accent local t=j(l,UDim2.new(1,
0,0,68),UDim2.new(1.3,0,0,0),g.Card)t.ClipsDescendants=true h(t,10)i(t,s,1.2)
local u=j(t,UDim2.new(0,3,1,0),UDim2.new(0,0,0,0),s)h(u,2)local v=j(t,UDim2.new(
0,8,0,8),UDim2.new(0,16,0.5,-4),s)h(v,4)local w=k(t,p,13,g.Text,Enum.Font.
GothamBold)w.Size=UDim2.new(1,-36,0,20)w.Position=UDim2.new(0,32,0,10)local x=k(
t,q,11,g.Sub,Enum.Font.Gotham)x.Size=UDim2.new(1,-36,0,16)x.Position=UDim2.new(0
,32,0,34)b:Create(t,TweenInfo.new(0.35,Enum.EasingStyle.Back,Enum.
EasingDirection.Out),{Position=UDim2.new(0,0,0,0)}):Play()task.delay(3.5,
function()b:Create(t,TweenInfo.new(0.28,Enum.EasingStyle.Quad,Enum.
EasingDirection.In),{Position=UDim2.new(1.3,0,0,0)}):Play()task.wait(0.32)if t
and t.Parent then t:Destroy()end end)end local p,q=380,480 local r=j(f,UDim2.
new(0,p,0,q),UDim2.new(0.5,-p/2,0.5,-q/2),g.BG)r.ClipsDescendants=true h(r,14)i(
r,g.Border,1.5)local s=j(r,UDim2.new(1,0,0,58),UDim2.new(0,0,0,0),g.Panel)local
t=j(r,UDim2.new(1,0,0,14),UDim2.new(0,0,0,44),g.Panel)local u=j(r,UDim2.new(1,-
28,0,2),UDim2.new(0,14,0,57),g.Accent)h(u,2)local v=j(s,UDim2.new(0,38,0,38),
UDim2.new(0,14,0.5,-19),g.Card)h(v,10)i(v,g.AccDim,1)local w=k(v,'\u{1f34b}',20,
g.Text,Enum.Font.GothamBold,Enum.TextXAlignment.Center)w.TextYAlignment=Enum.
TextYAlignment.Center local x=k(s,'SELL LEMONS',17,g.Text,Enum.Font.GothamBold)x
.Size=UDim2.new(0,200,0,22)x.Position=UDim2.new(0,62,0,9)local y=k(s,
'AUTOFARM  \u{b7}  Press K to hide',10,g.Accent,Enum.Font.Gotham)y.Size=UDim2.
new(0,230,0,14)y.Position=UDim2.new(0,62,0,31)local z=Instance.new(
'ScrollingFrame')z.Size=UDim2.new(1,-20,1,-78)z.Position=UDim2.new(0,10,0,68)z.
BackgroundTransparency=1 z.BorderSizePixel=0 z.ScrollBarThickness=3 z.
ScrollBarImageColor3=g.AccDim z.CanvasSize=UDim2.new(0,0,0,0)z.
AutomaticCanvasSize=Enum.AutomaticSize.Y z.Parent=r local A=Instance.new(
'UIListLayout')A.SortOrder=Enum.SortOrder.LayoutOrder A.Padding=UDim.new(0,10)A.
Parent=z local B=Instance.new('UIPadding')B.PaddingTop=UDim.new(0,6)B.
PaddingBottom=UDim.new(0,10)B.Parent=z local C=j(z,UDim2.new(1,0,0,40),nil,g.
Card)h(C,9)i(C,g.Border)local D=j(C,UDim2.new(0,8,0,8),UDim2.new(0,12,0.5,-4),e
and g.Green or g.Red)h(D,4)local E=k(C,e and
'Tycoon detected \u{2014} ready to farm'or
'\u{26a0} Tycoon not found \u{2014} please rejoin',12,e and g.Green or g.Red,
Enum.Font.Gotham)E.Size=UDim2.new(1,-30,1,0)E.Position=UDim2.new(0,26,0,0)local 
function F(G)local H=Instance.new('Frame')H.Size=UDim2.new(1,0,0,24)H.
BackgroundTransparency=1 H.Parent=z local I=k(H,G,10,g.Sub,Enum.Font.GothamBold)
I.Size=UDim2.new(1,0,1,0)I.TextXAlignment=Enum.TextXAlignment.Left local J=j(H,
UDim2.new(1,0,0,1),UDim2.new(0,0,1,-1),g.Border)end local function G(H,I,J)local
K=j(z,UDim2.new(1,0,0,76),nil,g.Card)h(K,10)i(K,g.Border)local L=k(K,H,14,g.Text
,Enum.Font.GothamBold)L.Size=UDim2.new(1,-70,0,20)L.Position=UDim2.new(0,14,0,14
)local M=k(K,I,11,g.Sub,Enum.Font.Gotham)M.Size=UDim2.new(1,-70,0,16)M.Position=
UDim2.new(0,14,0,36)M.TextWrapped=true local N=j(K,UDim2.new(0,48,0,26),UDim2.
new(1,-62,0.5,-13),g.TrackOff)h(N,13)local O=j(N,UDim2.new(0,20,0,20),UDim2.new(
0,3,0.5,-10),Color3.new(1,1,1))h(O,10)local P=false local function Q(R)P=R local
S=R and UDim2.new(1,-23,0.5,-10)or UDim2.new(0,3,0.5,-10)local T=R and g.Accent
or g.TrackOff b:Create(O,TweenInfo.new(0.2,Enum.EasingStyle.Quad),{Position=S}):
Play()b:Create(N,TweenInfo.new(0.2,Enum.EasingStyle.Quad),{BackgroundColor3=T}):
Play()if J then J(R)end end local R=Instance.new('TextButton')R.Size=UDim2.new(1
,0,1,0)R.BackgroundTransparency=1 R.Text=''R.ZIndex=10 R.Parent=K R.
MouseButton1Click:Connect(function()Q(not P)end)R.MouseEnter:Connect(function()b
:Create(K,TweenInfo.new(0.14),{BackgroundColor3=Color3.fromRGB(28,28,40)}):Play(
)end)R.MouseLeave:Connect(function()b:Create(K,TweenInfo.new(0.14),{
BackgroundColor3=g.Card}):Play()end)return Q end local function H()local I=
Instance.new('Frame')I.Size=UDim2.new(1,0,0,32)I.BackgroundTransparency=1 I.
Parent=z local J=k(I,'\u{1f34b}  made by zeroh scripts',11,g.Sub,Enum.Font.
Gotham,Enum.TextXAlignment.Center)J.Size=UDim2.new(1,0,1,0)end F('AUTOMATION')
local I=false local J=false local K=false local L=false G('Auto Buy',
'Automatically purchase all available tycoon items',function(M)I=M o('Auto Buy',
M and'Enabled'or'Disabled',M and'success'or nil)end)G('Auto Upgrade',
'Automatically upgrades all machines to max level',function(M)J=M o(
'Auto Upgrade',M and'Enabled'or'Disabled',M and'success'or nil)end)G(
'Auto Fruit','Teleports to each lemon tree and collects fruit',function(M)K=M o(
'Auto Fruit',M and'Enabled'or'Disabled',M and'success'or nil)end)H()local 
function M()local N={}if not e then return N end for O,P in ipairs(e.Purchases:
GetDescendants())do if P:IsA('Model')then if P:GetAttribute('Shown')==true and P
:GetAttribute('Purchased')~=true then local Q=P:FindFirstChild('Button')if Q and
Q:IsA('BasePart')then table.insert(N,{Name=P.Name,Button=Q})end end end end
return N end local function N(O)if L then return end L=true local P=d.Character
if not P then L=false return end local Q=P:FindFirstChild('HumanoidRootPart')if
not Q then L=false return end pcall(function()firetouchinterest(Q,O.Button,0)
firetouchinterest(Q,O.Button,1)end)L=false end task.spawn(function()while true
do task.wait(0.0000001)if I then for O,P in ipairs(M())do pcall(function()N(P)
end)end end end end)local function O()if not e then return end for P,Q in
ipairs(e.Purchases:GetDescendants())do if Q:IsA('RemoteFunction')and Q.Name==
'Upgrade'then pcall(function()for R=1,100 do Q:InvokeServer(R)end end)end end
end task.spawn(function()while true do task.wait(0.00001)if J then pcall(O)end
end end)local P={}local function Q(R)if R:IsA('Model')and R.Name=='LemonTree'
then if not table.find(P,R)then table.insert(P,R)end end end local function R(S)
local T=table.find(P,S)if T then table.remove(P,T)end end for S,T in ipairs(
workspace:GetDescendants())do Q(T)end workspace.DescendantAdded:Connect(Q)
workspace.DescendantRemoving:Connect(R)local function S(T)for U,V in ipairs(T:
GetDescendants())do if V:IsA('BasePart')then V.CanCollide=false end end end
local function T(U)local V=d.Character if not V then return false end local W=V:
FindFirstChild('HumanoidRootPart')if not W then return false end W.CFrame=U:
GetPivot()+Vector3.new(0,5,0)return true end local function U(V)S(V)if not T(V)
then return end for W,X in ipairs(V:GetDescendants())do if X:IsA('BasePart')and
X.Name=='Fruit'then X.CanCollide=false local Y=X:FindFirstChild('ClickPart')if Y
then local Z=Y:FindFirstChildOfClass('ClickDetector')if Z then task.wait(0.45)
pcall(function()fireclickdetector(Z)end)end end end end end task.spawn(function(
)while true do task.wait(0.1)if K then for V,W in ipairs(P)do if not K then
break end if W and W.Parent then pcall(function()U(W)end)end end end end end)
local V=false local W,X s.InputBegan:Connect(function(Y)if Y.UserInputType==Enum
.UserInputType.MouseButton1 then V=true W=Y.Position X=r.Position end end)s.
InputEnded:Connect(function(Y)if Y.UserInputType==Enum.UserInputType.
MouseButton1 then V=false end end)c.InputChanged:Connect(function(Y)if V and Y.
UserInputType==Enum.UserInputType.MouseMovement then local Z=Y.Position-W r.
Position=UDim2.new(X.X.Scale,X.X.Offset+Z.X,X.Y.Scale,X.Y.Offset+Z.Y)end end)c.
InputBegan:Connect(function(Y,Z)if Z then return end if Y.KeyCode==Enum.KeyCode.
K then r.Visible=not r.Visible end end)if e then o('Loaded!',
'Zeroh Autofarm ready  \u{b7}  Press K to hide','success')else o('Error',
'Tycoon not found \u{2014} please rejoin','error')end
-- ZeroH UI only: retain the existing window and K shortcut.
local zhToggleOK=pcall(function()
 local attach=loadstring(game:HttpGet("https://raw.githubusercontent.com/serprah/Scripts/main/ZeroHGuiLauncher.luau",true))()
 attach({id="SellLemons",owner=f,accent=g.Accent,surface=g.Panel,isVisible=function()return r.Visible end,setVisible=function(visible)r.Visible=visible end})
end)
