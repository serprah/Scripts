local a=loadstring(game:HttpGet('https://sirius.menu/rayfield'))()local b=game:
GetService('ReplicatedStorage')local c=game:GetService('Players')local d=game:
GetService('RunService')local e=game:GetService('UserInputService')_G.
AutoPickupCrates=false _G.GlobalAutoSell=false _G.AutoBuy=false _G.
PlantMonsterFarm=false _G.AutoHoney=false _G.AutoUpgradePlant=false _G.InfJump=
false local f=c.LocalPlayer local g=f.Character or f.CharacterAdded:Wait()local
h=g:WaitForChild('HumanoidRootPart')local i=g:WaitForChild('Humanoid')f.
CharacterAdded:Connect(function(j)g=j h=j:WaitForChild('HumanoidRootPart')i=j:
WaitForChild('Humanoid')end)local j=a:CreateWindow({Name='CratesFarm',Icon=0,
LoadingTitle='CratesFarm',LoadingSubtitle='Loading...',ShowText='CratesFarm',
Theme='Default',ToggleUIKeybind='K',DisableRayfieldPrompts=false,
DisableBuildWarnings=false,ConfigurationSaving={Enabled=true,FolderName=nil,
FileName='CratesFarm'},Discord={Enabled=false,Invite='noinvitelink',
RememberJoins=true},KeySystem=false})task.spawn(function()while true do if _G.
AutoPickupCrates then pcall(function()for k,l in ipairs(workspace:
GetDescendants())do if l:IsA('ProximityPrompt')and l.Name=='CratesPickupPrompt'
then fireproximityprompt(l)end end end)end task.wait(10)end end)task.spawn(
function()while true do if _G.GlobalAutoSell then pcall(function()for k,l in
ipairs(workspace:GetDescendants())do if l:IsA('ProximityPrompt')and l.Name==
'SellCrates'then fireproximityprompt(l)end end end)end task.wait(10)end end)
local k={'Normal Pet Treat','Normal Fertilizer','Frozen Spray','Autumn Spray',
'Void Spray','Super Fertilizer','Radioactive Spray','Strong Pet Treat',
'Strong Fertilizer','Super Pet Treat','Rainbow Spray','Prismatic Fertilizer',
'Cosmic Spray','Bubblegum Spray','Fire Spray'}local l pcall(function()l=b:
WaitForChild('Remotes',10):WaitForChild('Gear',10):WaitForChild('Transaction',10
)end)local function m(n)local o=n:FindFirstChild('Honeycomb')if not o then
return nil,nil end local p=o:FindFirstChild('CollectPrompt')if p and p:IsA(
'ProximityPrompt')then return o,p end return nil,nil end task.spawn(function()
while true do if _G.AutoHoney then pcall(function()local n=workspace.
InteractiveEvents.QueenBee.RuntimeHoneycombs for o,p in ipairs(n:GetChildren())
do if not _G.AutoHoney then break end if not p:IsDescendantOf(workspace)then
continue end local q,r=m(p)if q and r then while _G.AutoHoney and p:
IsDescendantOf(workspace)and q:IsDescendantOf(workspace)and r:IsDescendantOf(
workspace)do g=f.Character or f.CharacterAdded:Wait()h=g:WaitForChild(
'HumanoidRootPart')h.CFrame=q.CFrame*CFrame.new(0,2,0)task.wait(0.25)if r.
Enabled then fireproximityprompt(r,r.HoldDuration or 0)end task.wait(0.75)end
end end end)end task.wait(0.2)end end)local n=workspace:WaitForChild(
'InteractiveEvents'):WaitForChild('PlantRush'):WaitForChild('Runtime')local 
function o(p,q)local r=p:FindFirstChild('HumanoidRootPart')if r then r.Anchored=
q if q then r.AssemblyLinearVelocity=Vector3.zero r.AssemblyAngularVelocity=
Vector3.zero end end end local function p(q)if not _G.PlantMonsterFarm then
return end local r=q:FindFirstChild('Monster_02')or q local s=f.Character or f.
CharacterAdded:Wait()o(s,true)while _G.PlantMonsterFarm and q and q:
IsDescendantOf(workspace)and r:IsDescendantOf(workspace)do s=f.Character or f.
CharacterAdded:Wait()s:PivotTo(r:GetPivot()*CFrame.new(0,3,0))task.wait(0.1)end
if s then o(s,false)end end n.ChildAdded:Connect(function(q)if _G.
PlantMonsterFarm then task.spawn(function()p(q)end)end end)task.spawn(function()
while true do if _G.PlantMonsterFarm then local q=n:GetChildren()if#q>0 then for
r,s in ipairs(q)do if not _G.PlantMonsterFarm then break end p(s)end else if f.
Character then o(f.Character,false)end end end task.wait(1)end end)task.spawn(
function()while true do if _G.AutoHoney then pcall(function()local q=workspace.
InteractiveEvents.QueenBee.RuntimeHoneycombs:GetChildren()for r,s in ipairs(q)do
local t=s:FindFirstChild('Honeycomb')and s.Honeycomb:FindFirstChild(
'CollectPrompt')if t and t:IsA('ProximityPrompt')then local u=t.Parent if u and
u:IsA('BasePart')and h and h.Parent then h.CFrame=u.CFrame+Vector3.new(0,3,0)
fireproximityprompt(t)task.wait(0.2)end end end end)end task.wait(0.1)end end)
local q pcall(function()q=b:WaitForChild('Remotes',10):WaitForChild(
'UpgradePlant',10)end)task.spawn(function()while true do if _G.AutoUpgradePlant
then local r=workspace.Map.Plots:GetChildren()for s,t in ipairs(r)do if not _G.
AutoUpgradePlant then break end local u=t:FindFirstChild('FarmPlot')if u then
for v,w in ipairs(u:GetChildren())do if not _G.AutoUpgradePlant then break end
if w:IsA('Model')then local x=w:FindFirstChild('Dirt')if x then pcall(function()
q:InvokeServer(x)end)task.wait(0.2)end end end end end end task.wait(1)end end)e
.JumpRequest:Connect(function()if _G.InfJump and i then i:ChangeState(Enum.
HumanoidStateType.Jumping)end end)local r=j:CreateTab('Main',4483362458)r:
CreateSection('Crates')r:CreateToggle({Name='Auto Pickup Crates',CurrentValue=
false,Flag='AutoPickupCrates',Callback=function(s)_G.AutoPickupCrates=s end})r:
CreateToggle({Name='Auto Sell Crates',CurrentValue=false,Flag='GlobalAutoSell',
Callback=function(s)_G.GlobalAutoSell=s end})r:CreateSection('Info')r:
CreateLabel('Toggle UI: K')local s=j:CreateTab('Auto Buy',4483362458)s:
CreateSection('Auto Buy')s:CreateToggle({Name='Auto Buy Items',CurrentValue=
false,Flag='AutoBuy',Callback=function(t)_G.AutoBuy=t end})s:CreateSection(
'Items')for t,u in ipairs(k)do s:CreateLabel(u)end local t=j:CreateTab(
'Plant Monster',4483362458)t:CreateSection('Plant Monster Autofarm')t:
CreateToggle({Name='Auto Farm Plant Monsters',CurrentValue=false,Flag=
'PlantMonsterFarm',Callback=function(u)_G.PlantMonsterFarm=u if not u and f.
Character then o(f.Character,false)end end})t:CreateSection('Info')local u=j:
CreateTab('Honey',4483362458)u:CreateSection('Queen Bee Honeycomb')u:
CreateToggle({Name='Auto Collect Honeycombs',CurrentValue=false,Flag='AutoHoney'
,Callback=function(v)_G.AutoHoney=v end})u:CreateSection('Info')local v=j:
CreateTab('Upgrade Plants',4483362458)v:CreateSection('Auto Upgrade Plants')v:
CreateToggle({Name='Auto Upgrade All Plants',CurrentValue=false,Flag=
'AutoUpgradePlant',Callback=function(w)_G.AutoUpgradePlant=w end})v:
CreateSection('Info')local w=j:CreateTab('Player',4483362458)w:CreateSection(
'Walk Speed')w:CreateSlider({Name='Walk Speed',Range={16,500},Increment=1,Suffix
='Speed',CurrentValue=16,Flag='WalkSpeed',Callback=function(x)if i then i.
WalkSpeed=x end end})w:CreateSection('Jump')w:CreateToggle({Name='Infinite Jump'
,CurrentValue=false,Flag='InfJump',Callback=function(x)_G.InfJump=x end})a:
Notify({Title='CratesFarm',Content=
'Loaded successfully! Toggle K to open/close.',Duration=5,Image=4483362458})
-- ZeroH UI only: documented Rayfield visibility API.
local zhToggleOK=pcall(function()
 local attach=loadstring(game:HttpGet("https://raw.githubusercontent.com/serprah/Scripts/main/ZeroHGuiLauncher.luau",true))()
 attach({id="RingFarm",isVisible=function()return a:IsVisible()end,setVisible=function(visible)a:SetVisibility(visible)end})
end)
