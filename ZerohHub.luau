-- ZeroH Hub navigation GUI62; normal ZeroH Key Access.
local body=[==========[
-- BEGIN INDEPENDENT UNIVERSAL TOOLS
local createUniversalTools=(function()
-- Independent universal windows. No Hub GUI, auth state or game controllers are owned here.
-- BEGIN UNIVERSAL INTERACTION
local Interaction=(function()
-- Shared UI-only pointer ownership and safe-area geometry. No game controls.
local UI={LAUNCHER=56,THRESHOLD=7}
function UI.clamp(x,y,w,h,vw,vh,edge)
    edge=edge or 8
    return math.clamp(x,math.min(edge,math.max(0,vw-w)),math.max(0,vw-w-edge)),
        math.clamp(y,math.min(edge,math.max(0,vh-h)),math.max(0,vh-h-edge))
end
function UI.layout(vw,vh)
    local width=math.min(1000,math.max(240,vw-24))
    local height=math.min(760,math.max(180,vh-24))
    local mobile=width<620
    return {width=width,height=height,mobile=mobile,sidebar=mobile and math.min(220,width-36)or 148,
        inset=mobile and 14 or 24,pageX=mobile and 0 or 148,header=64,dragWidth=math.max(48,width-(mobile and 144 or 210))}
end
function UI.categories(width,count)
    local columns=math.max(1,math.min(count,math.floor((width+6)/90)))
    return columns,math.floor((width-(columns-1)*6)/columns),math.ceil(count/columns)*46
end
function UI.pointer(clock)
    local p={}
    function p.begin(id,kind,x,y)
        if p.id or(kind~="MouseButton1"and kind~="Touch")then return false end
        p.id=id;p.kind=kind;p.x=x;p.y=y;p.moved=false;return true
    end
    function p.move(id,kind,x,y)
        if not p.id or not(id==p.id or p.kind=="MouseButton1"and kind=="MouseMovement")then return end
        local dx,dy=x-p.x,y-p.y
        if dx*dx+dy*dy>=UI.THRESHOLD^2 then p.moved=true end
        if p.moved then return dx,dy end
    end
    function p.finish(id,kind)
        if not p.id or not(id==p.id or p.kind=="MouseButton1"and kind=="MouseButton1")then return false end
        if p.moved then p.untilTap=clock()+.22 end
        p.id=nil;return true
    end
    function p.cancel()if p.id then p.untilTap=clock()+.22 end;p.id=nil end
    function p.canTap()return(not p.id or not p.moved)and clock()>=(p.untilTap or 0)end
    return p
end
function UI.bind(options)
    local target,handle,input=options.target,options.handle,options.input
    local pointer=UI.pointer(os.clock);local connections={};local disposed=false;local origin
    local api={canTap=pointer.canTap}
    local scroll=options.scroll or(target:IsA("ScrollingFrame")and target)
    local scrollWas
    local function releaseScroll()
        local previous=scrollWas;scrollWas=nil
        if previous~=nil then pcall(function()scroll.ScrollingEnabled=previous end)end
    end
    function api.cancel()pointer.cancel();releaseScroll()end
    local function listen(signal,fn)connections[#connections+1]=signal:Connect(fn)end
    local function apply(position)
        if options.apply then options.apply(position)else target.Position=position end
    end
    function api.fit()
        if disposed or not target.Parent then return end
        if options.apply then options.apply(target.Position);return end
        local parent=target.Parent
        local pos=target.AbsolutePosition-parent.AbsolutePosition
        local x,y=UI.clamp(pos.X,pos.Y,target.AbsoluteSize.X,target.AbsoluteSize.Y,parent.AbsoluteSize.X,parent.AbsoluteSize.Y)
        local anchor=target.AnchorPoint
        apply(UDim2.fromOffset(x+target.AbsoluteSize.X*anchor.X,y+target.AbsoluteSize.Y*anchor.Y))
    end
    function api.destroy()
        if disposed then return end
        disposed=true;api.cancel()
        for _,c in ipairs(connections)do c:Disconnect()end;table.clear(connections)
    end
    handle.Active=true
    listen(handle.InputBegan,function(event)
        if disposed or options.enabled and not options.enabled()then return end
        if pointer.begin(event,event.UserInputType.Name,event.Position.X,event.Position.Y)then
            origin=target.Position
            if scroll then scrollWas=scroll.ScrollingEnabled;scroll.ScrollingEnabled=false end
        end
    end)
    listen(input.InputChanged,function(event)
        if disposed or not pointer.id then return end
        if options.enabled and not options.enabled()then api.cancel();return end
        local dx,dy=pointer.move(event,event.UserInputType.Name,event.Position.X,event.Position.Y)
        if dx then apply(UDim2.new(origin.X.Scale,origin.X.Offset+dx,origin.Y.Scale,origin.Y.Offset+dy));api.fit()end
    end)
    listen(input.InputEnded,function(event)if pointer.finish(event,event.UserInputType.Name)then releaseScroll()end end)
    listen(input.WindowFocusReleased,api.cancel)
    listen(target.Destroying,api.destroy)
    if target.Parent then listen(target.Parent:GetPropertyChangedSignal("AbsoluteSize"),function()api.cancel();api.fit()end)end
    return api
end
return UI

end)()
-- END UNIVERSAL INTERACTION
-- BEGIN UNIVERSAL LAUNCHER
local attachLauncher=(function()
-- Neutral UI adapter for older ZeroH windows. No game actions or input simulation.
-- BEGIN SHARED LAUNCHER INTERACTION
local Interaction=(function()
-- Shared UI-only pointer ownership and safe-area geometry. No game controls.
local UI={LAUNCHER=56,THRESHOLD=7}
function UI.clamp(x,y,w,h,vw,vh,edge)
    edge=edge or 8
    return math.clamp(x,math.min(edge,math.max(0,vw-w)),math.max(0,vw-w-edge)),
        math.clamp(y,math.min(edge,math.max(0,vh-h)),math.max(0,vh-h-edge))
end
function UI.layout(vw,vh)
    local width=math.min(1000,math.max(240,vw-24))
    local height=math.min(760,math.max(180,vh-24))
    local mobile=width<620
    return {width=width,height=height,mobile=mobile,sidebar=mobile and math.min(220,width-36)or 148,
        inset=mobile and 14 or 24,pageX=mobile and 0 or 148,header=64,dragWidth=math.max(48,width-(mobile and 144 or 210))}
end
function UI.categories(width,count)
    local columns=math.max(1,math.min(count,math.floor((width+6)/90)))
    return columns,math.floor((width-(columns-1)*6)/columns),math.ceil(count/columns)*46
end
function UI.pointer(clock)
    local p={}
    function p.begin(id,kind,x,y)
        if p.id or(kind~="MouseButton1"and kind~="Touch")then return false end
        p.id=id;p.kind=kind;p.x=x;p.y=y;p.moved=false;return true
    end
    function p.move(id,kind,x,y)
        if not p.id or not(id==p.id or p.kind=="MouseButton1"and kind=="MouseMovement")then return end
        local dx,dy=x-p.x,y-p.y
        if dx*dx+dy*dy>=UI.THRESHOLD^2 then p.moved=true end
        if p.moved then return dx,dy end
    end
    function p.finish(id,kind)
        if not p.id or not(id==p.id or p.kind=="MouseButton1"and kind=="MouseButton1")then return false end
        if p.moved then p.untilTap=clock()+.22 end
        p.id=nil;return true
    end
    function p.cancel()if p.id then p.untilTap=clock()+.22 end;p.id=nil end
    function p.canTap()return(not p.id or not p.moved)and clock()>=(p.untilTap or 0)end
    return p
end
function UI.bind(options)
    local target,handle,input=options.target,options.handle,options.input
    local pointer=UI.pointer(os.clock);local connections={};local disposed=false;local origin
    local api={canTap=pointer.canTap}
    local scroll=options.scroll or(target:IsA("ScrollingFrame")and target)
    local scrollWas
    local function releaseScroll()
        local previous=scrollWas;scrollWas=nil
        if previous~=nil then pcall(function()scroll.ScrollingEnabled=previous end)end
    end
    function api.cancel()pointer.cancel();releaseScroll()end
    local function listen(signal,fn)connections[#connections+1]=signal:Connect(fn)end
    local function apply(position)
        if options.apply then options.apply(position)else target.Position=position end
    end
    function api.fit()
        if disposed or not target.Parent then return end
        if options.apply then options.apply(target.Position);return end
        local parent=target.Parent
        local pos=target.AbsolutePosition-parent.AbsolutePosition
        local x,y=UI.clamp(pos.X,pos.Y,target.AbsoluteSize.X,target.AbsoluteSize.Y,parent.AbsoluteSize.X,parent.AbsoluteSize.Y)
        local anchor=target.AnchorPoint
        apply(UDim2.fromOffset(x+target.AbsoluteSize.X*anchor.X,y+target.AbsoluteSize.Y*anchor.Y))
    end
    function api.destroy()
        if disposed then return end
        disposed=true;api.cancel()
        for _,c in ipairs(connections)do c:Disconnect()end;table.clear(connections)
    end
    handle.Active=true
    listen(handle.InputBegan,function(event)
        if disposed or options.enabled and not options.enabled()then return end
        if pointer.begin(event,event.UserInputType.Name,event.Position.X,event.Position.Y)then
            origin=target.Position
            if scroll then scrollWas=scroll.ScrollingEnabled;scroll.ScrollingEnabled=false end
        end
    end)
    listen(input.InputChanged,function(event)
        if disposed or not pointer.id then return end
        if options.enabled and not options.enabled()then api.cancel();return end
        local dx,dy=pointer.move(event,event.UserInputType.Name,event.Position.X,event.Position.Y)
        if dx then apply(UDim2.new(origin.X.Scale,origin.X.Offset+dx,origin.Y.Scale,origin.Y.Offset+dy));api.fit()end
    end)
    listen(input.InputEnded,function(event)if pointer.finish(event,event.UserInputType.Name)then releaseScroll()end end)
    listen(input.WindowFocusReleased,api.cancel)
    listen(target.Destroying,api.destroy)
    if target.Parent then listen(target.Parent:GetPropertyChangedSignal("AbsoluteSize"),function()api.cancel();api.fit()end)end
    return api
end
return UI

end)()
-- END SHARED LAUNCHER INTERACTION
local logoData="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"
local function logo()
    local asset
    pcall(function()
        local alphabet="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
        local indices,decoded={},{}
        for i=1,#alphabet do indices[alphabet:sub(i,i)]=i-1 end
        for i=1,#logoData,4 do
            local a,b,c,d=logoData:sub(i,i),logoData:sub(i+1,i+1),logoData:sub(i+2,i+2),logoData:sub(i+3,i+3)
            local n=(indices[a]or 0)*262144+(indices[b]or 0)*4096+(indices[c]or 0)*64+(indices[d]or 0)
            decoded[#decoded+1]=string.char(math.floor(n/65536)%256)
            if c~="="then decoded[#decoded+1]=string.char(math.floor(n/256)%256)end
            if d~="="then decoded[#decoded+1]=string.char(n%256)end
        end
        local getAsset=getcustomasset or getsynasset
        if type(writefile)=="function"and type(getAsset)=="function"then
            writefile("ZeroH-monogram-v1.png",table.concat(decoded))
            asset=getAsset("ZeroH-monogram-v1.png")
        end
    end)
    return asset or ""
end
return function(options)
    local input=options.input or game:GetService("UserInputService")
    local parent=options.parent or game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
    local name="ZeroHLauncher_"..options.id
    local previous=parent:FindFirstChild(name)
    if previous then previous:Destroy()end
    local root=Instance.new("ScreenGui")
    root.Name=name;root.ResetOnSpawn=false;root.DisplayOrder=90
    root.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;root.Parent=parent
    local viewport=Instance.new("Frame")
    viewport.Name="Safe area";viewport.BackgroundTransparency=1
    viewport.Size=UDim2.fromScale(1,1);viewport.Parent=root
    local button=Instance.new("ImageButton")
    button.Name="ZH toggle";button.Image=options.logo or logo()
    button.ScaleType=Enum.ScaleType.Fit;button.ImageTransparency=1
    button.Size=UDim2.fromOffset(56,56);button.Position=UDim2.new(1,-72,0,110)
    button.BackgroundColor3=options.surface or Color3.fromRGB(32,36,55)
    button.BorderSizePixel=0;button.AutoButtonColor=false;button.Parent=viewport
    button:SetAttribute("AccessibleLabel","Toggle ZeroH window")
    local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,16);corner.Parent=button
    local stroke=Instance.new("UIStroke");stroke.Thickness=1
    stroke.Color=options.accent or Color3.fromRGB(196,181,255);stroke.Parent=button
    local image=Instance.new("ImageLabel")
    image.Name="ZH monogram";image.Image=button.Image;image.ScaleType=Enum.ScaleType.Fit
    image.BackgroundTransparency=1;image.Size=UDim2.new(1,-16,1,-16)
    image.Position=UDim2.fromOffset(8,8);image.Parent=button
    if image.Image==""then
        local fallback=Instance.new("TextLabel")
        fallback.Name="ZH fallback";fallback.Text="ZH";fallback.TextSize=19
        fallback.Font=Enum.Font.GothamBold;fallback.TextColor3=stroke.Color
        fallback.BackgroundTransparency=1;fallback.Size=UDim2.fromScale(1,1);fallback.Parent=button
    end
    local drag=Interaction.bind({target=button,handle=button,input=input})
    local disposed=false
    local activated=button.Activated:Connect(function()
        if disposed or not drag.canTap()then return end
        local ok,visible=pcall(options.isVisible)
        if ok then pcall(options.setVisible,not visible)end
    end)
    local ownerConnection
    local function cleanup()
        if disposed then return end
        disposed=true;activated:Disconnect();drag.destroy()
        if ownerConnection then ownerConnection:Disconnect()end
    end
    root.Destroying:Connect(cleanup)
    if options.owner then ownerConnection=options.owner.Destroying:Connect(function()root:Destroy()end)end
    drag.fit()
    return {button=button,root=root,destroy=function()if not disposed then root:Destroy()end end}
end

end)()
-- END UNIVERSAL LAUNCHER
return function(options)
    options=options or {}
    local environment=_G
    if type(getgenv)=="function"then environment=getgenv()end
    local registryKey="ZeroHIndependentUtilitiesV1"
    local existing=environment[registryKey]
    if existing then
        assert(type(existing)=="table"and existing.version==1,"Universal window namespace is occupied")
        return existing
    end
    local Players=game:GetService("Players")
    local input=game:GetService("UserInputService")
    local player=Players.LocalPlayer
    local windows={}
    local nextDisplayOrder=120
    local names={movement="Movement Tools",session="Session Tools",["anti-idle"]="Anti-idle"}
    local manager={version=1}
    local function create(class,parent,properties)
        local item=Instance.new(class)
        for k,v in pairs(properties or {})do item[k]=v end
        item.Parent=parent;return item
    end
    function manager.Open(kind,appearance)
        assert(names[kind],"Unknown universal tool")
        local previous=windows[kind]
        if previous and previous.root.Parent then previous.show();return previous end
        if previous then previous.cleanup()end
        local theme=appearance and appearance.theme or options.theme or {}
        local bg=theme.deep or Color3.fromRGB(17,19,32)
        local surface=theme.surface or Color3.fromRGB(32,36,55)
        local accent=theme.accent or Color3.fromRGB(196,181,255)
        local ink=theme.ink or Color3.fromRGB(245,245,255)
        local muted=theme.muted or Color3.fromRGB(174,180,205)
        local border=theme.border or Color3.fromRGB(64,70,96)
        local root=create("ScreenGui",player:WaitForChild("PlayerGui"),{Name="ZeroHUniversal_"..kind,ResetOnSpawn=false,DisplayOrder=120,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
        root:SetAttribute("IndependentFromHub",true)
        local viewport=create("Frame",root,{Name="Safe area",Size=UDim2.fromScale(1,1),BackgroundTransparency=1})
        local panel=create("Frame",viewport,{Name=names[kind],Size=UDim2.fromOffset(390,410),Position=UDim2.new(.5,-195,.5,-205),BackgroundColor3=bg,BorderSizePixel=0})
        create("UICorner",panel,{CornerRadius=UDim.new(0,18)})
        create("UIStroke",panel,{Color=border})
        local header=create("Frame",panel,{Name="Drag header",Size=UDim2.new(1,-100,0,62),BackgroundTransparency=1,Active=true})
        create("TextLabel",header,{Text="ZEROH / "..names[kind],Position=UDim2.fromOffset(18,0),Size=UDim2.new(1,-24,1,0),BackgroundTransparency=1,TextColor3=ink,Font=Enum.Font.GothamBold,TextSize=15,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd})
        local content=create("ScrollingFrame",panel,{Name="Controls",Position=UDim2.fromOffset(14,68),Size=UDim2.new(1,-28,1,-82),BackgroundTransparency=1,BorderSizePixel=0,AutomaticCanvasSize=Enum.AutomaticSize.Y,CanvasSize=UDim2.new(),ScrollBarThickness=4,ScrollBarImageColor3=accent})
        create("UIListLayout",content,{Padding=UDim.new(0,10),SortOrder=Enum.SortOrder.LayoutOrder})
        local app={root=root,connections={},originals={},infiniteJump=false,antiIdle=false,closed=false}
        windows[kind]=app
        local drag=Interaction.bind({target=panel,handle=header,input=input})
        local launcher
        local function connect(signal,callback)
            local connection=signal:Connect(callback);table.insert(app.connections,connection);return connection
        end
        local function message(text)
            local line=create("TextLabel",content,{Name="Status",Text=text,Size=UDim2.new(1,-6,0,42),TextWrapped=true,BackgroundTransparency=1,TextColor3=muted,Font=Enum.Font.Gotham,TextSize=11,LayoutOrder=90})
            return line
        end
        local status=message("Independent window. Drag the header or use its ZH toggle.")
        local function action(name,callback,order)
            local button=create("TextButton",content,{Name=name,Text=name,Size=UDim2.new(1,-6,0,44),BackgroundColor3=surface,BorderSizePixel=0,TextColor3=ink,Font=Enum.Font.GothamMedium,TextSize=12,AutoButtonColor=false,LayoutOrder=order})
            create("UICorner",button,{CornerRadius=UDim.new(0,10)})
            create("UIStroke",button,{Color=border})
            connect(button.Activated,function()
                if app.closed then return end
                local ok,err=pcall(callback,button)
                if not ok then status.Text="Could not apply this action. "..tostring(err)end
            end)
            return button
        end
        local function humanoid()return player.Character and player.Character:FindFirstChildOfClass("Humanoid")end
        local function releaseIdle(pulse)
            if pulse and pulse~=app.idlePulse then return end
            local camera=app.idleCamera;app.idleCamera=nil;app.idlePulse=nil
            if camera then pcall(function()game:GetService("VirtualUser"):Button2Up(Vector2.zero,camera)end)end
        end
        function app.setAntiIdle(enabled)
            app.antiIdle=enabled==true
            if app.idleConnection then app.idleConnection:Disconnect();app.idleConnection=nil end
            releaseIdle()
            if app.antiIdle then
                app.idleConnection=player.Idled:Connect(function()
                    if app.closed or not app.antiIdle or app.idleCamera then return end
                    local camera=workspace.CurrentCamera;if not camera then return end
                    local pulse={};app.idlePulse=pulse
                    app.idleCamera=camera.CFrame
                    local ok=pcall(function()
                        local vu=game:GetService("VirtualUser");vu:CaptureController();vu:Button2Down(Vector2.zero,app.idleCamera)
                    end)
                    if not ok then releaseIdle();return end
                    task.delay(.1,function()releaseIdle(pulse)end)
                end)
            end
            if app.idleButton then app.idleButton.Text="Anti-idle / "..(app.antiIdle and "On"or "Off")end
        end
        function app.reset()
            app.infiniteJump=false
            if app.jumpConnection then app.jumpConnection:Disconnect();app.jumpConnection=nil end
            if app.jumpButton then app.jumpButton.Text="Infinite jump / Off"end
            app.setAntiIdle(false)
            for h,saved in pairs(app.originals)do
                if h.Parent then h.WalkSpeed=saved.walk;h.JumpPower=saved.jump;h.JumpHeight=saved.height end
            end
            if app.camera and app.camera.Parent then app.camera.FieldOfView=app.fov end
        end
        function app.show()
            if app.closed then return end
            nextDisplayOrder+=2;root.DisplayOrder=nextDisplayOrder
            if launcher then launcher.root.DisplayOrder=nextDisplayOrder+1 end
            panel.Visible=true;root.Enabled=true
        end
        function app.cleanup()
            if app.closed then return end
            app.closed=true
            pcall(app.reset)
            for _,connection in ipairs(app.connections)do connection:Disconnect()end
            table.clear(app.connections);drag.destroy()
            if launcher then launcher.destroy()end
            if windows[kind]==app then windows[kind]=nil end
        end
        root.Destroying:Connect(app.cleanup)
        local function small(name,text,x,callback)
            local b=create("TextButton",panel,{Name=name,Text=text,Size=UDim2.fromOffset(40,40),Position=UDim2.new(1,x,0,10),BackgroundColor3=surface,BorderSizePixel=0,TextColor3=ink,Font=Enum.Font.GothamBold,TextSize=18})
            create("UICorner",b,{CornerRadius=UDim.new(0,10)});connect(b.Activated,callback)
        end
        small("Minimize","−",-94,function()panel.Visible=false end)
        small("Unload","×",-48,function()root:Destroy()end)
        launcher=attachLauncher({id="Universal_"..kind,owner=root,logo=appearance and appearance.logo or options.logo,
            accent=accent,surface=surface,isVisible=function()return panel.Visible end,setVisible=function(value)panel.Visible=value end})
        launcher.button:SetAttribute("ToolName",names[kind])
        local launcherPlaced=false
        local function fit()
            local v=viewport.AbsoluteSize
            if not launcherPlaced and v.X>0 and v.Y>0 then
                local y=kind=="movement"and 180 or kind=="session"and 250 or 320
                local x,cy=Interaction.clamp(v.X-72,y,56,56,v.X,v.Y)
                launcher.button.Position=UDim2.fromOffset(x,cy);launcherPlaced=true
            end
            panel.Size=UDim2.fromOffset(math.max(1,math.min(390,v.X-16)),math.max(1,math.min(410,v.Y-16)))
            drag.fit()
        end
        connect(viewport:GetPropertyChangedSignal("AbsoluteSize"),fit);fit()
        if kind=="movement"then
            for order,control in ipairs({{name="Walk speed",key="walkSpeed",values={8,16,24,32},value=16},{name="Jump power",key="jumpPower",values={25,50,75,100},value=50}})do
                action(control.name.." / "..control.value,function(button)
                    local h=humanoid();assert(h,"Wait for your character to spawn.")
                    if not app.originals[h]then app.originals[h]={walk=h.WalkSpeed,jump=h.JumpPower,height=h.JumpHeight}end
                    control.value=control.values[(table.find(control.values,control.value)or 1)%#control.values+1]
                    if control.key=="walkSpeed"then h.WalkSpeed=control.value
                    elseif h.UseJumpPower then h.JumpPower=control.value
                    else h.JumpHeight=control.value*control.value/(2*workspace.Gravity)end
                    button.Text=control.name.." / "..control.value
                end,order)
            end
            app.jumpButton=action("Infinite jump / Off",function(button)
                app.infiniteJump=not app.infiniteJump
                if app.jumpConnection then app.jumpConnection:Disconnect();app.jumpConnection=nil end
                if app.infiniteJump then app.jumpConnection=input.JumpRequest:Connect(function()
                    local h=humanoid();if not app.closed and app.infiniteJump and h then h:ChangeState(Enum.HumanoidStateType.Jumping)end
                end)end
                button.Text="Infinite jump / "..(app.infiniteJump and "On"or "Off")
            end,3)
            action("Reset movement",app.reset,4)
        elseif kind=="anti-idle"then
            app.idleButton=action("Anti-idle / Off",function()app.setAntiIdle(not app.antiIdle)end,1)
        else
            local fovValues={60,70,80,90,100,110}
            action("Camera FOV / tap to change",function(button)
                local camera=workspace.CurrentCamera;assert(camera,"Camera unavailable")
                if not app.camera then app.camera=camera;app.fov=camera.FieldOfView end
                camera.FieldOfView=fovValues[(table.find(fovValues,math.floor(camera.FieldOfView+.5))or 1)%#fovValues+1]
                button.Text="Camera FOV / "..math.floor(camera.FieldOfView+.5)
            end,1)
            action("Current game link",function()
                local link="https://www.roblox.com/games/"..tostring(game.PlaceId)
                local box=create("TextBox",content,{Text=link,ClearTextOnFocus=false,Size=UDim2.new(1,-6,0,44),BackgroundColor3=surface,TextColor3=ink,TextSize=12,Font=Enum.Font.Gotham,LayoutOrder=2})
                box:CaptureFocus();box.SelectionStart=1;box.CursorPosition=#link+1
            end,2)
            local armed,armedAt
            local function confirm(button,name,callback)
                if armed==name and os.clock()-(armedAt or 0)<=6 then armed=nil;button.Text=name;callback()
                else armed=name;armedAt=os.clock();button.Text="Confirm "..name.."? Tap again"end
            end
            action("Rejoin experience",function(button)confirm(button,"Rejoin experience",function()game:GetService("TeleportService"):Teleport(game.PlaceId,player)end)end,3)
            action("Respawn character",function(button)confirm(button,"Respawn character",function()local h=humanoid();if h then h.Health=0 end end)end,4)
            action("Reset camera FOV",app.reset,5)
        end
        app.show()
        return app
    end
    function manager.SetAntiIdle(enabled)
        local app=windows["anti-idle"]
        if not app and not enabled then return end
        app=app or manager.Open("anti-idle");app.setAntiIdle(enabled)
    end
    function manager.AntiIdleEnabled()local app=windows["anti-idle"];return app~=nil and app.antiIdle end
    function manager.ResetAll()for _,app in pairs(windows)do pcall(app.reset)end end
    environment[registryKey]=manager
    return manager
end

end)()
-- END INDEPENDENT UNIVERSAL TOOLS
-- BEGIN HUB NAVIGATION
local HubNavigation=(function()
-- Navigation observes running controllers; it never starts them.
local Nav={}
local games={
    [10774764208]={key="apl",page="Anime Pixel Legends"},
    [10776692342]={key="animals",page="Snipe For Animals"},
    [10770730129]={key="soccer",page="Ragdoll Soccer"},
    [10773229738]={key="basketball",page="Basketball Duels"},
}
local gamePages={ ["Anime Pixel Legends"]=true,["Snipe For Animals"]=true,
    ["Ragdoll Soccer"]=true,["Basketball Duels"]=true,["Mining tools"]=true,["Throw Food Tools"]=true }
function Nav.loadedPage(universe,controllers,companion)
    local entry=games[universe]
    local control=entry and controllers[entry.key]
    if control and control.active==true then return entry.page end
    if companion and companion.universe==universe and gamePages[companion.page]then return companion.page end
    return nil
end
function Nav.page(page,loaded)
    if gamePages[page]and page~=loaded then return "Game library"end
    if page=="Universal"or page=="Session tools"then return "Universal scripts"end
    return page
end
function Nav.visible(tab,loaded)
    return tab~="Game controls"or loaded~=nil
end
return Nav

end)()
-- END HUB NAVIGATION
-- BEGIN ZEROH GUI INTERACTION
local GuiInteraction=(function()
-- Shared UI-only pointer ownership and safe-area geometry. No game controls.
local UI={LAUNCHER=56,THRESHOLD=7}
function UI.clamp(x,y,w,h,vw,vh,edge)
    edge=edge or 8
    return math.clamp(x,math.min(edge,math.max(0,vw-w)),math.max(0,vw-w-edge)),
        math.clamp(y,math.min(edge,math.max(0,vh-h)),math.max(0,vh-h-edge))
end
function UI.layout(vw,vh)
    local width=math.min(1000,math.max(240,vw-24))
    local height=math.min(760,math.max(180,vh-24))
    local mobile=width<620
    return {width=width,height=height,mobile=mobile,sidebar=mobile and math.min(220,width-36)or 148,
        inset=mobile and 14 or 24,pageX=mobile and 0 or 148,header=64,dragWidth=math.max(48,width-(mobile and 144 or 210))}
end
function UI.categories(width,count)
    local columns=math.max(1,math.min(count,math.floor((width+6)/90)))
    return columns,math.floor((width-(columns-1)*6)/columns),math.ceil(count/columns)*46
end
function UI.pointer(clock)
    local p={}
    function p.begin(id,kind,x,y)
        if p.id or(kind~="MouseButton1"and kind~="Touch")then return false end
        p.id=id;p.kind=kind;p.x=x;p.y=y;p.moved=false;return true
    end
    function p.move(id,kind,x,y)
        if not p.id or not(id==p.id or p.kind=="MouseButton1"and kind=="MouseMovement")then return end
        local dx,dy=x-p.x,y-p.y
        if dx*dx+dy*dy>=UI.THRESHOLD^2 then p.moved=true end
        if p.moved then return dx,dy end
    end
    function p.finish(id,kind)
        if not p.id or not(id==p.id or p.kind=="MouseButton1"and kind=="MouseButton1")then return false end
        if p.moved then p.untilTap=clock()+.22 end
        p.id=nil;return true
    end
    function p.cancel()if p.id then p.untilTap=clock()+.22 end;p.id=nil end
    function p.canTap()return(not p.id or not p.moved)and clock()>=(p.untilTap or 0)end
    return p
end
function UI.bind(options)
    local target,handle,input=options.target,options.handle,options.input
    local pointer=UI.pointer(os.clock);local connections={};local disposed=false;local origin
    local api={canTap=pointer.canTap}
    local scroll=options.scroll or(target:IsA("ScrollingFrame")and target)
    local scrollWas
    local function releaseScroll()
        local previous=scrollWas;scrollWas=nil
        if previous~=nil then pcall(function()scroll.ScrollingEnabled=previous end)end
    end
    function api.cancel()pointer.cancel();releaseScroll()end
    local function listen(signal,fn)connections[#connections+1]=signal:Connect(fn)end
    local function apply(position)
        if options.apply then options.apply(position)else target.Position=position end
    end
    function api.fit()
        if disposed or not target.Parent then return end
        if options.apply then options.apply(target.Position);return end
        local parent=target.Parent
        local pos=target.AbsolutePosition-parent.AbsolutePosition
        local x,y=UI.clamp(pos.X,pos.Y,target.AbsoluteSize.X,target.AbsoluteSize.Y,parent.AbsoluteSize.X,parent.AbsoluteSize.Y)
        local anchor=target.AnchorPoint
        apply(UDim2.fromOffset(x+target.AbsoluteSize.X*anchor.X,y+target.AbsoluteSize.Y*anchor.Y))
    end
    function api.destroy()
        if disposed then return end
        disposed=true;api.cancel()
        for _,c in ipairs(connections)do c:Disconnect()end;table.clear(connections)
    end
    handle.Active=true
    listen(handle.InputBegan,function(event)
        if disposed or options.enabled and not options.enabled()then return end
        if pointer.begin(event,event.UserInputType.Name,event.Position.X,event.Position.Y)then
            origin=target.Position
            if scroll then scrollWas=scroll.ScrollingEnabled;scroll.ScrollingEnabled=false end
        end
    end)
    listen(input.InputChanged,function(event)
        if disposed or not pointer.id then return end
        if options.enabled and not options.enabled()then api.cancel();return end
        local dx,dy=pointer.move(event,event.UserInputType.Name,event.Position.X,event.Position.Y)
        if dx then apply(UDim2.new(origin.X.Scale,origin.X.Offset+dx,origin.Y.Scale,origin.Y.Offset+dy));api.fit()end
    end)
    listen(input.InputEnded,function(event)if pointer.finish(event,event.UserInputType.Name)then releaseScroll()end end)
    listen(input.WindowFocusReleased,api.cancel)
    listen(target.Destroying,api.destroy)
    if target.Parent then listen(target.Parent:GetPropertyChangedSignal("AbsoluteSize"),function()api.cancel();api.fit()end)end
    return api
end
return UI

end)()
-- END ZEROH GUI INTERACTION
-- Zeroh Script Hub. Run this standalone script in a Roblox client.
-- BEGIN ZEROH ACCESS
local zeroHAccess = (function()
local KeyAccess = (function()
local KeyAccess = {}
KeyAccess.__index = KeyAccess

KeyAccess.website = "https://zeroh-auth.pages.dev/"
KeyAccess.myKeys = "https://zeroh-auth.pages.dev/#my-keys"
KeyAccess.endpoint = "https://zeroh-auth-api.smvserprah.workers.dev/api/v1/validate"

KeyAccess.messages = {
    locked = "Enter your ZeroH key to continue.",
    missing = "Paste the full key from My keys.",
    checking = "Checking your key…",
    accepted = "Key verified.",
    rejected = "This key could not be accepted. Check My keys for expiry or renewal. If it is already active on another installation, contact support.",
    expired = "Your access expired. Renew in My keys, then validate again.",
    rateLimit = "Too many requests. Wait for the retry timer.",
    offline = "The key service is temporarily unavailable. Try again in a moment.",
    response = "The key service returned an unexpected response. Try again in a moment.",
    storage = "Saved access could not be read or updated. Check storage and try again.",
    remembered = "Your key is saved. Select Validate to check it.",
    closed = "This session has ended.",
}

local RECHECK_MS = 120000
local RETRY_MS = 3000

local function uuidV4(value)
    return type(value) == "string"
        and #value == 36
        and value:lower():match("^%x%x%x%x%x%x%x%x%-%x%x%x%x%-4%x%x%x%-[89ab]%x%x%x%-%x+$") ~= nil
end

local function cleanKey(value)
    if type(value) ~= "string" or #value > 128 then return nil end
    local key = value:match("^%s*(.-)%s*$")
    if #key ~= 64 or not key:match("^ZH%-%x+%-%x+$") then return nil end
    local prefix, secret = key:match("^ZH%-(%x+)%-(%x+)$")
    if #prefix ~= 12 or #secret ~= 48 then return nil end
    return key
end

local function findHeader(headers, expected)
    if type(headers) ~= "table" then return nil end
    for name, value in pairs(headers) do
        if type(name) == "string" and name:lower() == expected then return value end
    end
end

local function retryAt(deps, headers, now)
    local value = findHeader(headers, "retry-after")
    if type(value) == "string" or type(value) == "number" then
        local seconds = tostring(value):match("^%s*(%d+)%s*$")
        if seconds then return now + tonumber(seconds) * 1000 end
        if deps.httpDate then
            local ok, timestamp = pcall(deps.httpDate, value)
            if ok and type(timestamp) == "number" then return math.max(now, timestamp) end
        end
    end
    return now + 60000
end

function KeyAccess.new(deps)
    return setmetatable({ deps = deps, status = "locked", retryAt = 0 }, KeyAccess)
end

function KeyAccess:_notify()
    if self.deps.onChange then pcall(self.deps.onChange, self:view()) end
end

function KeyAccess:_lock(status)
    local hadAccess = self.grant ~= nil
    self.grant = nil
    self.status = status
    if hadAccess and self.deps.onLock then pcall(self.deps.onLock, status) end
end

function KeyAccess:view()
    local now = self.deps.now()
    local grant = self.grant
    local remaining = grant and grant.expiresAt and math.max(0, grant.expiresAt - now)
    local permitted = grant ~= nil and (remaining == nil or remaining > 0)
    local status = remaining == 0 and "expired" or self.status
    return {
        status = status,
        message = KeyAccess.messages[status],
        busy = self.busy == true,
        allowed = permitted,
        kind = permitted and grant.kind or nil,
        remainingMs = remaining,
        retrySeconds = math.ceil(math.max(0, self.retryAt - now) / 1000),
        hasRememberedKey = self.remembered ~= nil,
        storageWarning = self.storageWarning == true,
    }
end

function KeyAccess:_load()
    if self.installationId then return end
    local record = self.deps.load()
    if record == nil then
        local generated = self.deps.uuid()
        assert(uuidV4(generated))
        self.deps.save({ installationId = generated })
        self.installationId = generated
        return
    end
    assert(type(record) == "table" and uuidV4(record.installationId))
    self.installationId = record.installationId
    self.remembered = cleanKey(record.key)
end

function KeyAccess:_request(key)
    local ok, response = pcall(self.deps.post, KeyAccess.endpoint, {
        key = key,
        installationId = self.installationId,
    })
    local now = self.deps.now()
    if not ok or type(response) ~= "table" or type(response.status) ~= "number" then
        return "offline", nil, now + RETRY_MS
    end
    if response.status == 429 then
        return "rateLimit", nil, retryAt(self.deps, response.headers, now)
    end
    if response.status == 403 then return "rejected" end
    if response.status >= 500 then return "offline", nil, now + RETRY_MS end
    if response.status == 400 or response.status == 413 or response.status == 415 then
        return "rejected"
    end
    if response.status ~= 200 then return "response", nil, now + RETRY_MS end
    local body = response.body
    if type(body) ~= "table" or body.valid ~= true then
        return "response", nil, now + RETRY_MS
    end
    if body.kind == "lifetime" and body.expiresAt == nil and response.nullExpiry == true then
        return "accepted", { kind = body.kind }
    end
    local expiry = body.expiresAt
    if (body.kind ~= "free" and body.kind ~= "premium") or type(expiry) ~= "number"
        or expiry ~= expiry or expiry == math.huge or expiry % 1 ~= 0 then
        return "response", nil, now + RETRY_MS
    end
    if expiry <= now then return "expired" end
    return "accepted", { kind = body.kind, expiresAt = expiry }
end

function KeyAccess:_validate(entered, remember, isRefresh)
    if self.closed or self.busy or self.deps.now() < self.retryAt then return false end
    self.busy = true
    self.status = "checking"
    self:_notify()
    local loaded = pcall(function() self:_load() end)
    if self.closed then return false end
    local key = cleanKey(entered)
    if entered == nil or entered == "" then key = isRefresh and self.key or self.remembered or self.key end
    local status, grant, nextRetry = "storage", nil, nil
    if loaded then
        if key then
            if self.key ~= key then self:_lock("checking") end
            status, grant, nextRetry = self:_request(key)
        else
            status = "missing"
        end
    end
    if self.closed then return false end
    self.retryAt = nextRetry or 0
    self.key = key
    if grant then
        self.status = status
        self.grant = grant
        self.nextCheck = self.deps.now() + RECHECK_MS
    else
        self.nextCheck = isRefresh and nextRetry and not self.usedRetry and math.max(nextRetry, self.deps.now() + RETRY_MS) or nil
        self:_lock(status)
    end
    if not isRefresh and loaded then
        local toStore = self.remembered
        if remember == false then toStore = nil end
        if remember == true and grant then toStore = key end
        if toStore ~= self.remembered then
            local saved = pcall(self.deps.save, { installationId = self.installationId, key = toStore })
            self.storageWarning = not saved
            if saved then self.remembered = toStore end
        end
    end
    self.busy = false
    if self.closed then return false end
    self:_notify()
    return self:view().allowed
end

function KeyAccess:validate(entered, remember)
    if self.closed or self.busy or self.deps.now() < self.retryAt then return false end
    self.usedRetry = false
    return self:_validate(entered, remember, false)
end

function KeyAccess:restore()
    if self.closed or self.busy or self.grant then return false end
    self.busy = true
    local ok = pcall(function() self:_load() end)
    self.busy = false
    if self.closed then return false end
    self.status = not ok and "storage" or self.remembered and "remembered" or "locked"
    self:_notify()
    return ok
end

function KeyAccess:authorizeExecution()
    if self.busy or self.deps.now() < self.retryAt or not self:view().allowed then return false end
    self.usedRetry = false
    return self:_validate(self.key, nil, true)
end

function KeyAccess:tick()
    if self.closed then return end
    local now = self.deps.now()
    if self.grant and self.grant.expiresAt and self.grant.expiresAt <= now then
        self:_lock("expired")
        self.nextCheck = nil
        self:_notify()
    end
    if self.nextCheck and self.nextCheck <= now and not self.busy then
        self.usedRetry = self.grant == nil
        self:_validate(self.key, nil, true)
    end
end

function KeyAccess:close()
    if self.closed then return end
    self.closed = true
    self.busy = false
    self.key = nil
    self.remembered = nil
    self.nextCheck = nil
    self:_lock("closed")
    self:_notify()
end

return KeyAccess


end)()
-- Bundled with KeyAccess by build_roblox_preview.py.
local Http = game:GetService("HttpService")
local Players = game:GetService("Players")
local env = getgenv()
if env.ZeroHAccessSession then env.ZeroHAccessSession:Destroy() end
local oldHub = Players.LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("ZerohScriptHub")
if oldHub then
    local cleanup = oldHub:FindFirstChild("Cleanup connected tools")
    if cleanup then pcall(function() cleanup:Invoke() end) end
    oldHub:Destroy()
end
local session = {}
local file = "ZeroH-access-v1.json"
local gui = Instance.new("ScreenGui")
gui.Name = "ZeroHKeyAccess"
gui.ResetOnSpawn = false
gui.DisplayOrder = 110
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
local Tween = game:GetService("TweenService")
local palette = {"#211A30","#29233B","#4C3D61","#FFF4FB","#C5B9D6","#FFB3D5"}
local choices = {
    Aurora={"#211F38","#252A40","#434963","#F4F2FF","#B8C0DB","#C8B7FF"},
    Green={"#19251F","#202E25","#3D5343","#EFF8EC","#B7C9B9","#B6E889"},
    Black={"#141416","#1C1D21","#373940","#F3F4F6","#B4B7C1","#E0E3EA"},
}
pcall(function()
    local settings = Http:JSONDecode(readfile("ZeroH-settings-"..tostring(Players.LocalPlayer.UserId)..".json"))
    local saved = settings.hub and settings.hub.themeName
    palette = choices[saved] or palette
end)
local colors = {}
for i,hex in ipairs(palette) do
    local value=Color3.fromHex(hex)
    local function channel(v)return v<=.04045 and v/12.92 or ((v+.055)/1.055)^2.4 end
    colors[i]=Color3.new(channel(value.R),channel(value.G),channel(value.B))
end
local function create(class,parent,props)
    local item=Instance.new(class)
    for name,value in pairs(props) do item[name]=value end
    item.Parent=parent
    return item
end
local function round(item,radius)
    create("UICorner",item,{CornerRadius=UDim.new(0,radius)})
end
local host=create("Frame",gui,{Name="Key safe area",Size=UDim2.fromScale(1,1),BackgroundTransparency=1})
local root=create("ScrollingFrame",host,{
    CanvasSize=UDim2.fromOffset(0,500),ScrollBarThickness=4,ScrollingDirection=Enum.ScrollingDirection.Y,
    Name="ZeroH Key Screen",Size=UDim2.fromOffset(520,500),
    AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),
    BackgroundColor3=colors[1],BorderSizePixel=0,Active=true,ZIndex=50,
})
round(root,22)
root.ClipsDescendants=true
create("UIStroke",root,{Color=colors[3],Transparency=.15})
create("UIGradient",root,{
    Color=ColorSequence.new(Color3.new(1,1,1),Color3.new(.75,.75,.75)),Rotation=105,
})
local scale=create("UIScale",root,{Scale=1})
local function fit()
    local size=root.Parent.AbsoluteSize
    scale.Scale=1
    root.Size=UDim2.fromOffset(math.min(520,math.max(220,size.X-28)),math.min(500,math.max(160,size.Y-28)))
end
local keyDragHandle=create("Frame",root,{Name="Drag key access",BackgroundTransparency=1,
    Size=UDim2.new(1,0,0,180),ZIndex=65,Active=true})
local keyDrag=GuiInteraction.bind({target=root,handle=keyDragHandle,input=game:GetService("UserInputService")})
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
task.defer(fit)
local function text(name,caption,y,height,size,color)
    return create("TextLabel",root,{
        Name=name,Text=caption,Position=UDim2.fromOffset(30,y),Size=UDim2.new(1,-60,0,height),
        BackgroundTransparency=1,TextColor3=color or colors[4],TextSize=size,
        FontFace=Font.fromEnum(Enum.Font.GothamMedium),TextWrapped=true,
        TextXAlignment=Enum.TextXAlignment.Center,
    })
end
local horizon=create("Frame",root,{
    Name="Sunset atmosphere",Position=UDim2.fromOffset(0,0),Size=UDim2.new(1,0,0,205),
    BackgroundColor3=colors[6],BackgroundTransparency=.88,BorderSizePixel=0,
})
create("UIGradient",horizon,{
    Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.1),NumberSequenceKeypoint.new(1,1)}),
    Rotation=90,
})
for i=1,3 do
    local orbit=create("Frame",horizon,{
        Name="Halo "..i,Size=UDim2.fromOffset(190+i*80,190+i*80),AnchorPoint=Vector2.new(.5,.5),
        Position=UDim2.new(.5,0,0,106),BackgroundTransparency=1,
    })
    round(orbit,250)
    create("UIStroke",orbit,{Color=colors[6],Thickness=1,Transparency=.86+i*.03})
end
for i=1,5 do
    create("Frame",horizon,{
        Name="Horizon line "..i,Position=UDim2.new(0,0,0,150+i*9),Size=UDim2.new(1,0,0,1),
        BackgroundColor3=colors[6],BackgroundTransparency=.92,BorderSizePixel=0,
    })
end
text("Brand","ZEROH  /  ACCESS",22,20,11,colors[5])
local logoData = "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"
local logoAsset
pcall(function()
    local alphabet="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local indices={}
    for i=1,#alphabet do indices[alphabet:sub(i,i)]=i-1 end
    local decoded={}
    for i=1,#logoData,4 do
        local a,b,c,d=logoData:sub(i,i),logoData:sub(i+1,i+1),logoData:sub(i+2,i+2),logoData:sub(i+3,i+3)
        local packed=(indices[a] or 0)*262144+(indices[b] or 0)*4096+(indices[c] or 0)*64+(indices[d] or 0)
        table.insert(decoded,string.char(math.floor(packed/65536)%256))
        if c~="=" then table.insert(decoded,string.char(math.floor(packed/256)%256)) end
        if d~="=" then table.insert(decoded,string.char(packed%256)) end
    end
    local path="ZeroH-monogram-v1.png"
    writefile(path,table.concat(decoded))
    local getAsset=getcustomasset or getsynasset
    if getAsset then logoAsset=getAsset(path) end
end)
local emblem=create("ImageLabel",root,{
    Name="ZH logo",Image=logoAsset or "",Size=UDim2.fromOffset(180,122),
    AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,55),
    BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit,
})
if not logoAsset then
    local fallback=text("ZH wordmark","ZH",68,85,58,colors[6])
    fallback.FontFace=Font.fromEnum(Enum.Font.GothamBlack)
end
local title=text("Title","Unlock ZeroH.",184,42,34)
title.FontFace=Font.fromEnum(Enum.Font.GothamBold)
local status=text("Status","One key. Your whole workspace.",236,44,13,colors[5])
local input=create("TextBox",root,{
    Name="Key input",PlaceholderText="Paste your ZeroH key",Text="",ClearTextOnFocus=false,
    TextTruncate=Enum.TextTruncate.AtEnd,TextColor3=colors[4],PlaceholderColor3=colors[5],
    BackgroundColor3=colors[2],TextSize=14,FontFace=Font.fromEnum(Enum.Font.GothamMedium),
    Size=UDim2.new(1,-88,0,52),Position=UDim2.fromOffset(44,302),
})
round(input,14)
local inputBorder=create("UIStroke",input,{Color=colors[3],Transparency=.2})
local function animate(item,values)
    Tween:Create(item,TweenInfo.new(.18,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),values):Play()
end
input.Focused:Connect(function() animate(inputBorder,{Color=colors[6]}) end)
input.FocusLost:Connect(function() animate(inputBorder,{Color=colors[3]}) end)
local actions=create("Frame",root,{
    Name="Key actions",Size=UDim2.new(1,-88,0,48),Position=UDim2.fromOffset(44,368),BackgroundTransparency=1,
})
local function action(name,caption,left,primary,callback)
    local b=create("TextButton",actions,{
        Name=name,Text=caption,Size=UDim2.new(.5,-6,1,0),Position=UDim2.new(left and 0 or .5,left and 0 or 6,0,0),
        TextSize=13,FontFace=Font.fromEnum(Enum.Font.GothamBold),
        TextColor3=primary and colors[1] or colors[4],BackgroundColor3=primary and colors[6] or colors[2],
        AutoButtonColor=false,BorderSizePixel=0,
    })
    round(b,14)
    local pressScale=create("UIScale",b,{Scale=1})
    b.MouseButton1Down:Connect(function() animate(pressScale,{Scale=.97}) end)
    b.MouseButton1Up:Connect(function() animate(pressScale,{Scale=1}) end)
    if primary then
        create("UIGradient",b,{
            Color=ColorSequence.new(Color3.new(1,1,1),Color3.new(.88,.88,.88)),Rotation=25,
        })
        create("UIStroke",b,{Color=colors[6],Thickness=1,Transparency=.2})
    end
    if not primary then create("UIStroke",b,{Color=colors[3],Transparency=.25}) end
    b.MouseEnter:Connect(function() animate(b,{BackgroundTransparency=.15}) end)
    b.MouseLeave:Connect(function() animate(b,{BackgroundTransparency=0});animate(pressScale,{Scale=1}) end)
    b.Activated:Connect(function(...) task.spawn(callback,...) end)
    return b
end
local hint=text("Link status","Remembered on this device.",435,18,11,colors[5])
local link=create("TextBox",root,{
    Name="Key website",Text=KeyAccess.website,TextEditable=false,ClearTextOnFocus=false,
    TextColor3=colors[5],FontFace=Font.fromEnum(Enum.Font.Gotham),TextSize=11,
    BackgroundTransparency=1,Size=UDim2.new(1,-60,0,20),Position=UDim2.fromOffset(30,464),Visible=false,
})
local function showWebsite(url)
    link.Text=url
    link.Visible=true
    if type(setclipboard)=="function" and pcall(setclipboard,url) then
        hint.Text="Link copied. Open it in your browser."
    else hint.Text="Copy the address below into your browser." end
end
local gate
local validate
local function update(view)
    if session.closed then return end
    gui:SetAttribute("AccessStatus",view.status)
    gui:SetAttribute("AccessAllowed",view.allowed)
    root.Visible=not view.allowed
    if session.shield then session.shield.Visible=root.Visible end
    status.Text=view.message
    if view.storageWarning then status.Text ..= " Your key could not be saved." end
    if validate then
        validate.Text=view.busy and "Checking..." or view.retrySeconds>0 and "Wait "..view.retrySeconds.."s" or "Validate Key"
        validate.Interactable=not view.busy and view.retrySeconds==0
    end
    if session.hub and session.hub.Parent then
        session.hub:SetAttribute("AccessAllowed",view.allowed)
        session.hub:SetAttribute("AccessKind",view.kind)
        session.hub:SetAttribute("AccessRemainingSeconds",view.remainingMs and math.ceil(view.remainingMs/1000))
    end
end
local transport = request or http_request or (syn and syn.request)
local transportBusy = false
gate = KeyAccess.new({
    now = function() return DateTime.now().UnixTimestampMillis end,
    uuid = function() return Http:GenerateGUID(false) end,
    load = function()
        assert(type(readfile) == "function" and type(writefile) == "function" and type(isfile) == "function")
        if not isfile(file) then return nil end
        return Http:JSONDecode(readfile(file))
    end,
    save = function(record)
        local encoded = Http:JSONEncode(record)
        writefile(file, encoded)
        assert(readfile(file) == encoded)
    end,
    post = function(url, fields)
        assert(type(transport) == "function")
        assert(not transportBusy)
        transportBusy = true
        local done, response = false, nil
        task.spawn(function()
            local ok, result = pcall(transport, {
                Url = url, Method = "POST", Headers = { ["Content-Type"] = "application/json" },
                Body = Http:JSONEncode(fields), Timeout = 12,
            })
            if ok then response = result end
            gui:SetAttribute("ValidationHttpStatus",ok and type(result)=="table" and result.StatusCode or 0)
            gui:SetAttribute("ValidationTransportCompleted",true)
            transportBusy = false
            done = true
        end)
        local deadline = os.clock() + 13
        repeat task.wait(.05) until done or session.closed or os.clock() >= deadline
        assert(done and type(response) == "table")
        local body
        if type(response.Body) == "string" and #response.Body <= 4096 then
            local ok, decoded = pcall(Http.JSONDecode, Http, response.Body)
            if ok then body = decoded end
        end
        return { status = response.StatusCode, body = body, headers = response.Headers,
            nullExpiry = type(response.Body) == "string" and response.Body:match('"expiresAt"%s*:%s*null%s*[,}]') ~= nil }
    end,
    httpDate = function(value)
        local months = {Jan=1,Feb=2,Mar=3,Apr=4,May=5,Jun=6,Jul=7,Aug=8,Sep=9,Oct=10,Nov=11,Dec=12}
        local d,m,y,h,n,s = tostring(value):match("^%a+, (%d%d) (%a%a%a) (%d%d%d%d) (%d%d):(%d%d):(%d%d) GMT$")
        if d and months[m] then return DateTime.fromUniversalTime(tonumber(y),months[m],tonumber(d),tonumber(h),tonumber(n),tonumber(s)).UnixTimestampMillis end
    end,
    onChange = update,
    onLock = function()
        if session.hub and session.hub.Parent then
            local cleanup = session.hub:FindFirstChild("Cleanup connected tools")
            if cleanup then pcall(function() cleanup:Invoke(true) end) end
            local area = session.hub:FindFirstChild("Safe area")
            local hubPanel = area and area:FindFirstChild("Glass hub")
            if hubPanel then hubPanel.Visible = true end
        end
    end,
})
validate = action("Validate","Validate Key",true,true,function()
    local entered=input.Text
    input.Text=""
    gate:validate(entered,true)
end)
action("Get Key","Get Key",false,false,function() showWebsite(KeyAccess.website) end)
function session:Guard()
    local allowed = gate:authorizeExecution()
    update(gate:view())
    return allowed and not self.closed
end
function session:IsAllowed()
    return not self.closed and gate:view().allowed
end
function session:Logo()
    return logoAsset or ""
end
function session:SetTheme(theme)
    if self.badge then self.badge.TextColor3=theme.muted end
    local values={theme.panel,theme.surface,theme.border,theme.ink,theme.muted,theme.accent}
    local items=root:GetDescendants()
    table.insert(items,root)
    if self.shield then table.insert(items,self.shield) end
    for _,item in ipairs(items) do
        for index,previous in ipairs(colors) do
            if item:IsA("GuiObject") and item.BackgroundColor3==previous then item.BackgroundColor3=values[index] end
            if (item:IsA("TextLabel") or item:IsA("TextButton") or item:IsA("TextBox")) and item.TextColor3==previous then item.TextColor3=values[index] end
            if item:IsA("UIStroke") and item.Color==previous then item.Color=values[index] end
        end
    end
    for index,value in ipairs(values) do colors[index]=value end
end
function session:Attach(hub, panel, dragOptions)
    self.hub = hub
    local shield = Instance.new("Frame")
    shield.Name = "Key access shield"
    shield.Size = UDim2.fromScale(1,1)
    shield.BackgroundColor3 = root.BackgroundColor3
    shield.BackgroundTransparency = .04
    shield.Active = true
    shield.ZIndex = 50
    shield.Parent = panel
    self.shield = shield
    root.Parent = shield
    root.Position = UDim2.new(.5, 0, .5, 0)
    keyDrag.destroy()
    keyDrag=GuiInteraction.bind({target=panel,handle=keyDragHandle,input=game:GetService("UserInputService"),
        scroll=root,apply=dragOptions and dragOptions.apply,enabled=function()return root.Visible and not self.closed end})
    panel:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
    task.defer(fit)
    local badge = Instance.new("TextButton")
    badge.Name = "Access remaining"
    badge.Size = UDim2.fromOffset(155, 22)
    badge.Position = UDim2.new(.5, -77, 0, 38)
    badge.BackgroundTransparency = 1
    badge.TextColor3 = Color3.fromRGB(240, 196, 222)
    badge.Font = Enum.Font.GothamMedium
    badge.TextSize = 11
    badge.Parent = panel
    badge.Activated:Connect(function() showWebsite(KeyAccess.myKeys); badge.Text="Renewal link copied" end)
    self.badge = badge
    hub.Destroying:Connect(function() self:Destroy() end)
end
function session:Destroy()
    if self.closed then return end
    self.closed = true
    keyDrag.destroy()
    gate:close()
    if self.hub and self.hub.Parent then
        local cleanup = self.hub:FindFirstChild("Cleanup connected tools")
        if cleanup then pcall(function() cleanup:Invoke() end) end
        self.hub:Destroy()
    end
    gui:Destroy()
    if self.shield and self.shield.Parent then self.shield:Destroy() end
    if root.Parent then root:Destroy() end
    if env.ZeroHAccessSession == self then env.ZeroHAccessSession = nil end
end
env.ZeroHAccessSession = session
gate:restore()
if gate:view().hasRememberedKey then task.spawn(function() gate:validate(nil, true) end) end
task.spawn(function()
    while not session.closed do
        gate:tick()
        local view = gate:view()
        update(view)
        if session.shield then session.shield.Visible = root.Visible end
        if session.badge then
            session.badge.Text = view.allowed and (view.kind == "lifetime" and "Lifetime access" or
                string.format("%s · %dh %02dm", view.kind, math.floor((view.remainingMs or 0)/3600000), math.floor((view.remainingMs or 0)/60000)%60)) or "Renew access"
        end
        task.wait(1)
    end
end)
while not session.closed and not gate:view().allowed do task.wait(.1) end
return session

end)()
-- END ZEROH ACCESS
if zeroHAccess.closed then return end
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
-- Retain the hub owner across UI callbacks; callback execution states are temporary.
local hubExecutionState = getfenv().STATE

local player = Players.LocalPlayer
if not player then
	warn("Zeroh Script Hub needs a Roblox client with a local player.")
	return
end

local playerGui = player:WaitForChild("PlayerGui")
local hubName = "ZerohScriptHub"
local backdropName = "ZerohStartupBackdrop"
for _, child in ipairs(playerGui:GetChildren()) do
	if child:IsA("ScreenGui") and (child.Name == hubName or child.Name == backdropName or child.Name == "ZeroHAnimalSniperOverlay") then
		local cleanup = child:FindFirstChild("Cleanup connected tools")
		if cleanup and cleanup:IsA("BindableFunction") then
			pcall(function() cleanup:Invoke() end)
		end
		child:Destroy()
	end
end

-- BEGIN POPULAR CATALOG
-- Roblox chart snapshot 2026-11-26; supplemental titles are marked in provenance.
local profiles = {
	{ id = "10563114921", universeId = 10563114921, placeId = 107778070777162, name = "Steal An Egg", genre = "Simulation", players = 582338, color = "#384E83" },
	{ id = "994732206", universeId = 994732206, placeId = 2753915549, name = "Blox Fruits", genre = "RPG", players = 189324, color = "#4E3B7F" },
	{ id = "1686885941", universeId = 1686885941, placeId = 4924922222, name = "Brookhaven RP", genre = "Roleplay", players = 169696, color = "#286176" },
	{ id = "383310974", universeId = 383310974, placeId = 920587237, name = "[] Adopt Me!", genre = "Roleplay", players = 159348, color = "#3A536F" },
	{ id = "10766972131", universeId = 10766972131, placeId = 120219252362013, name = "Throw Food For Animals", genre = "Simulation", players = 140472, color = "#384E83" },
	{ id = "7326934954", universeId = 7326934954, placeId = 79546208627805, name = "99 Nights in the Forest", genre = "Survival", players = 131679, color = "#4E3B7F" },
	{ id = "7660436108", universeId = 7660436108, placeId = 107573139811370, name = "[ANNI P2] Anime Crusaders X", genre = "Strategy", players = 101963, color = "#286176" },
	{ id = "6035872082", universeId = 6035872082, placeId = 17625359962, name = "[] RIVALS", genre = "Shooter", players = 95175, color = "#3A536F" },
	{ id = "3317771874", universeId = 3317771874, placeId = 8737899170, name = "[TURKEY] Pet Simulator 99!", genre = "Simulation", players = 94551, color = "#384E83" },
	{ id = "6701277882", universeId = 6701277882, placeId = 121864768012064, name = "[UPD] Fish It!", genre = "Simulation", players = 68139, color = "#4E3B7F" },
	{ id = "3183403065", universeId = 3183403065, placeId = 8304191830, name = "[UPD 21.5] Anime Adventures", genre = "Strategy", players = 66043, color = "#286176" },
	{ id = "66654135", universeId = 66654135, placeId = 142823291, name = "Murder Mystery 2", genre = "Survival", players = 62926, color = "#3A536F" },
	{ id = "5569032992", universeId = 5569032992, placeId = 16116270224, name = "Dandy's World [1.0]", genre = "Survival", players = 58181, color = "#384E83" },
	{ id = "5750914919", universeId = 5750914919, placeId = 16732694052, name = "Fisch [FISCHGIVING]", genre = "Simulation", players = 52971, color = "#4E3B7F" },
	{ id = "10765288803", universeId = 10765288803, placeId = 114326934417838, name = "Break and Steal an Egg", genre = "Simulation", players = 52573, color = "#286176" },
	{ id = "10773618503", universeId = 10773618503, placeId = 101277003916102, name = "Hyper Realistic Ragdoll", genre = "Simulation", players = 46902, color = "#3A536F" },
	{ id = "10778869268", universeId = 10778869268, placeId = 98487757108234, name = "The Great Build", genre = "Entertainment", players = 46304, color = "#384E83" },
	{ id = "10629695169", universeId = 10629695169, placeId = 72858262610964, name = "Tap Simulator REBORN", genre = "Simulation", players = 45863, color = "#4E3B7F" },
	{ id = "601130232", universeId = 601130232, placeId = 1537690962, name = "Bee Swarm Simulator", genre = "Simulation", players = 44598, color = "#286176" },
	{ id = "3508322461", universeId = 3508322461, placeId = 9391468976, name = "[] Jujutsu Shenanigans", genre = "Action", players = 44499, color = "#3A536F" },
	{ id = "2711375305", universeId = 2711375305, placeId = 7041939546, name = "Catalog Avatar Creator", genre = "Shopping", players = 38596, color = "#384E83" },
	{ id = "5361032378", universeId = 5361032378, placeId = 15532962292, name = "Sol's RNG [ Part 2 ]", genre = "Simulation", players = 37746, color = "#4E3B7F" },
	{ id = "4658598196", universeId = 4658598196, placeId = 13379208636, name = "Attack on Titan Revolution", genre = "RPG", players = 35071, color = "#286176" },
	{ id = "6739698191", universeId = 6739698191, placeId = 93978595733734, name = "[WEEK 4 x BUTCHER] Violence District", genre = "Survival", players = 34556, color = "#3A536F" },
	{ id = "5203828273", universeId = 5203828273, placeId = 15101393044, name = "[SALE] Dress To Impress", genre = "Roleplay", players = 33408, color = "#384E83" },
	{ id = "10775182046", universeId = 10775182046, placeId = 129081220403721, name = "Throw a Seed", genre = "Simulation", players = 30051, color = "#4E3B7F" },
	{ id = "3647333358", universeId = 3647333358, placeId = 9872472334, name = "[] Evade", genre = "Survival", players = 29632, color = "#286176" },
	{ id = "3808081382", universeId = 3808081382, placeId = 10449761463, name = "[HALLOWEEN] The Strongest Battlegrounds", genre = "Action", players = 28366, color = "#3A536F" },
	{ id = "1451439645", universeId = 1451439645, placeId = 4520749081, name = "[UPD 11 PART 1] King Legacy", genre = "RPG", players = 28347, color = "#384E83" },
	{ id = "7529591378", universeId = 7529591378, placeId = 80681221431821, name = "[THANKSGIVING] Practical Basketball", genre = "Sports & Racing", players = 27221, color = "#4E3B7F" },
	{ id = "6331902150", universeId = 6331902150, placeId = 18687417158, name = "Forsaken", genre = "Survival", players = 25190, color = "#286176" },
	{ id = "10774784939", universeId = 10774784939, placeId = 128749725449995, name = "[] Shoot Arrows For Animals!", genre = "Simulation", players = 24707, color = "#3A536F" },
	{ id = "10772066587", universeId = 10772066587, placeId = 91246277860636, name = "NIGHT WITH OPAH", genre = "Survival", players = 24126, color = "#384E83" },
	{ id = "4778845442", universeId = 4778845442, placeId = 13775256536, name = "[UTS 3.0] Toilet Tower Defense", genre = "Strategy", players = 23907, color = "#4E3B7F" },
	{ id = "10774071683", universeId = 10774071683, placeId = 90296841634441, name = "[] Fish For Sea Animals", genre = "Simulation", players = 23520, color = "#286176" },
	{ id = "10770526777", universeId = 10770526777, placeId = 95105291546154, name = "100 Miles Down the River", genre = "Survival", players = 23427, color = "#3A536F" },
	{ id = "6931042565", universeId = 6931042565, placeId = 73956553001240, name = "[UPD] Volleyball Legends", genre = "Sports & Racing", players = 22589, color = "#384E83" },
	{ id = "2668101271", universeId = 2668101271, placeId = 6961824067, name = "Fling Things and People", genre = "Simulation", players = 21775, color = "#4E3B7F" },
	{ id = "7709344486", universeId = 7709344486, placeId = 109983668079237, name = "[] Steal a Brainrot", genre = "Simulation", players = 21695, color = "#286176" },
	{ id = "10770604649", universeId = 10770604649, placeId = 83784149502814, name = "BloxNG [CRASH PHYSICS]", genre = "Simulation", players = 19851, color = "#3A536F" },
	{ id = "10770730129", universeId = 10770730129, placeId = 106931373443671, name = "Ragdoll Soccer", genre = "Sports & Racing", players = 19091, color = "#384E83" },
	{ id = "4839802560", universeId = 4839802560, placeId = 13967668166, name = "LifeTogether RP [ STEPS]", genre = "Roleplay", players = 18837, color = "#4E3B7F" },
	{ id = "1202096104", universeId = 1202096104, placeId = 3351674303, name = "Driving Empire [NEW LIMITED ]", genre = "Simulation", players = 18605, color = "#286176" },
	{ id = "8172250815", universeId = 8172250815, placeId = 128828638194450, name = "[UPD 1] STAND OUT", genre = "RPG", players = 18381, color = "#3A536F" },
	{ id = "10773416193", universeId = 10773416193, placeId = 78884249003161, name = "Voxel Wars", genre = "Shooter", players = 18369, color = "#384E83" },
	{ id = "10768905764", universeId = 10768905764, placeId = 80392427444524, name = "Build Your World!", genre = "Simulation", players = 18325, color = "#4E3B7F" },
	{ id = "10155360168", universeId = 10155360168, placeId = 126987974021910, name = "Illegal Soccer", genre = "Sports & Racing", players = 17067, color = "#286176" },
	{ id = "10701622575", universeId = 10701622575, placeId = 133151378618377, name = "Steal an Anime Pack", genre = "Simulation", players = 17008, color = "#3A536F" },
	{ id = "10774051115", universeId = 10774051115, placeId = 126221718321318, name = "Clean The Ballpit!", genre = "Simulation", players = 16215, color = "#384E83" },
	{ id = "8178086002", universeId = 8178086002, placeId = 117713779364528, name = "[UPD] Lethal Ape Experience", genre = "Survival", players = 15932, color = "#4E3B7F" },
	{ id = "10774303559", universeId = 10774303559, placeId = 107192230357786, name = "Fish for Secret Animals!", genre = "Simulation", players = 15746, color = "#286176" },
	{ id = "10762636904", universeId = 10762636904, placeId = 132929771812494, name = "[UPD] Cameraman Tower Defense", genre = "Strategy", players = 15720, color = "#3A536F" },
	{ id = "3240075297", universeId = 3240075297, placeId = 8481844229, name = "Berry Avenue RP", genre = "Roleplay", players = 15364, color = "#384E83" },
	{ id = "703124385", universeId = 703124385, placeId = 1962086868, name = "Tower of Hell", genre = "Obby & Platformer", players = 15204, color = "#4E3B7F" },
	{ id = "7436755782", universeId = 7436755782, placeId = 126884695634066, name = "[] Grow a Garden", genre = "Simulation", players = 14383, color = "#286176" },
	{ id = "9167377564", universeId = 9167377564, placeId = 70411440483149, name = "100 Days at Sea", genre = "Survival", players = 14242, color = "#3A536F" },
	{ id = "2619619496", universeId = 2619619496, placeId = 6872265039, name = "[Cornucopia] BedWars", genre = "Action", players = 13972, color = "#384E83" },
	{ id = "1831550657", universeId = 1831550657, placeId = 5233782396, name = "Creatures of Sonaria Survive Kaiju Animals", genre = "Roleplay", players = 13955, color = "#4E3B7F" },
	{ id = "7671049560", universeId = 7671049560, placeId = 76558904092080, name = "The Forge [x]", genre = "RPG", players = 13856, color = "#286176" },
	{ id = "5995470825", universeId = 5995470825, placeId = 17516596118, name = "[THANKSGIVING] Hypershot", genre = "Shooter", players = 13728, color = "#3A536F" },
	{ id = "10769851460", universeId = 10769851460, placeId = 83048653078891, name = "[HEISTS] Criminal Simulator", genre = "Simulation", players = 13717, color = "#384E83" },
	{ id = "10769671316", universeId = 10769671316, placeId = 77900175935766, name = "[ BOSS] Survive Your Ideas", genre = "Survival", players = 13491, color = "#4E3B7F" },
	{ id = "10773149360", universeId = 10773149360, placeId = 73547227876007, name = "Half Punch", genre = "Action", players = 13401, color = "#286176" },
	{ id = "10772281976", universeId = 10772281976, placeId = 76870565041704, name = "[THROWING DISC!] Unstable SMP FFA", genre = "Action", players = 13317, color = "#3A536F" },
	{ id = "10764627709", universeId = 10764627709, placeId = 107535308163741, name = "[] Huss Valley", genre = "Action", players = 13165, color = "#384E83" },
	{ id = "10771421858", universeId = 10771421858, placeId = 119958473240233, name = "DONT SPLASH", genre = "Obby & Platformer", players = 12513, color = "#4E3B7F" },
	{ id = "7089588429", universeId = 7089588429, placeId = 131378148336503, name = "(TOWING x LIMITED UPDATE ) Drag Drive Simulator", genre = "Simulation", players = 12316, color = "#286176" },
	{ id = "10775759810", universeId = 10775759810, placeId = 131424283721618, name = "Cast For Fish!", genre = "Simulation", players = 11919, color = "#3A536F" },
	{ id = "10774759040", universeId = 10774759040, placeId = 106267220422944, name = "Warnetopia: Internet Cafe", genre = "Simulation", players = 11899, color = "#384E83" },
	{ id = "10740316645", universeId = 10740316645, placeId = 79389059854988, name = "My Anime Mine", genre = "Simulation", players = 11575, color = "#4E3B7F" },
	{ id = "10773487349", universeId = 10773487349, placeId = 123969755970816, name = "[] Ant Evolution", genre = "Survival", players = 11571, color = "#286176" },
	{ id = "10773971368", universeId = 10773971368, placeId = 129516203408961, name = "[] Barber Empire", genre = "Simulation", players = 11419, color = "#3A536F" },
	{ id = "10771053183", universeId = 10771053183, placeId = 93898234979111, name = "[] Net a Fish!", genre = "Simulation", players = 11398, color = "#384E83" },
	{ id = "4777817887", universeId = 4777817887, placeId = 13772394625, name = "Blade Ball", genre = "Action", players = 11031, color = "#4E3B7F" },
	{ id = "9469309118", universeId = 9469309118, placeId = 113450637321433, name = "Build a Bakery", genre = "Simulation", players = 10769, color = "#286176" },
	{ id = "574085635", universeId = 574085635, placeId = 1445389341, name = "Escape Da Cave!", genre = "Obby & Platformer", players = 10702, color = "#3A536F" },
	{ id = "9978329815", universeId = 9978329815, placeId = 74188431054457, name = "Mukbang Game [Testing]!", genre = "Roleplay", players = 10544, color = "#384E83" },
	{ id = "5595353122", universeId = 5595353122, placeId = 16205713724, name = "[UPD + ] Project Slayers 2", genre = "RPG", players = 10307, color = "#4E3B7F" },
	{ id = "10775016983", universeId = 10775016983, placeId = 137036044759831, name = "Mechs vs Kaiju's Ragdoll | [MAJOR UPDATE]", genre = "Action", players = 10251, color = "#286176" },
	{ id = "10774810800", universeId = 10774810800, placeId = 124780003623150, name = "Realistic Ragdoll MMA", genre = "Action", players = 10179, color = "#3A536F" },
	{ id = "2936053166", universeId = 2936053166, placeId = 7554888362, name = "[] Squid Game X", genre = "Party & Casual", players = 10096, color = "#384E83" },
	{ id = "10771533429", universeId = 10771533429, placeId = 93349291960708, name = "Stay the Night", genre = "Survival", players = 9992, color = "#4E3B7F" },
	{ id = "10769941703", universeId = 10769941703, placeId = 134117451433332, name = "13 Days to Escape [ALPHA]", genre = "Survival", players = 9951, color = "#286176" },
	{ id = "7018190066", universeId = 7018190066, placeId = 116495829188952, name = "Dead Rails", genre = "Adventure", players = 9887, color = "#3A536F" },
	{ id = "10771881861", universeId = 10771881861, placeId = 108901361810209, name = "FERAL Animal Survival", genre = "Roleplay", players = 9650, color = "#384E83" },
	{ id = "9584852943", universeId = 9584852943, placeId = 95082159892680, name = "+1 Speed Keyboard Escape | Candy & Chocolate", genre = "Simulation", players = 9576, color = "#4E3B7F" },
	{ id = "4342047058", universeId = 4342047058, placeId = 12334109280, name = "[UPDATE] Guts & Blackpowder", genre = "Shooter", players = 9472, color = "#286176" },
	{ id = "10775160561", universeId = 10775160561, placeId = 76275796126573, name = "My Little Pony Card Opening", genre = "Simulation", players = 9468, color = "#3A536F" },
	{ id = "1176784616", universeId = 1176784616, placeId = 3260590327, name = "Tower Defense Simulator", genre = "Strategy", players = 9303, color = "#384E83" },
	{ id = "10222476236", universeId = 10222476236, placeId = 97577741629233, name = "Catalog Avatar Runway", genre = "Roleplay", players = 9269, color = "#4E3B7F" },
	{ id = "10733617110", universeId = 10733617110, placeId = 93660722909304, name = "[BE THE MONSTER] Fatal Baboons", genre = "Survival", players = 9212, color = "#286176" },
	{ id = "7554119808", universeId = 7554119808, placeId = 75387700043737, name = "My Avatar!", genre = "Shopping", players = 9208, color = "#3A536F" },
	{ id = "10774497765", universeId = 10774497765, placeId = 135753683017288, name = "[] Throw a Friend for Monsters", genre = "Simulation", players = 9059, color = "#384E83" },
	{ id = "10638886777", universeId = 10638886777, placeId = 80959592833753, name = "[] Stack A Butter Squishy [ASMR]", genre = "Simulation", players = 8995, color = "#4E3B7F" },
	{ id = "10004244222", universeId = 10004244222, placeId = 89469502395769, name = "[] Kick a Lucky Block", genre = "Simulation", players = 8873, color = "#286176" },
	{ id = "6765805766", universeId = 6765805766, placeId = 104715542330896, name = "BlockSpin", genre = "Action", players = 8854, color = "#3A536F" },
	{ id = "9796898051", universeId = 9796898051, placeId = 101906032112547, name = "[] Drill to Earths Core", genre = "Adventure", players = 8824, color = "#384E83" },
	{ id = "3310460039", universeId = 3310460039, placeId = 8712817601, name = "BARRY'S PRISON RUN! (OBBY)", genre = "Obby & Platformer", players = 8718, color = "#4E3B7F" },
	{ id = "88070565", universeId = 88070565, placeId = 185655149, name = "[] Welcome to Bloxburg", genre = "Town and City", players = 8727, color = "#286176" },
	{ id = "65241", universeId = 65241, placeId = 189707, name = "Natural Disaster Survival", genre = "Other", players = 4655, color = "#3A536F" },
}
-- END POPULAR CATALOG

local catalogCount = #profiles
local miningProfile = {
	id = "10776342404", universeId = 10776342404, placeId = 132307073778878,
	name = "Eternal Mining Incremental", genre = "Simulation", players = 1531, color = "#3E5970",
}
local miningGameUrl = "https://www.roblox.com/games/" .. miningProfile.placeId .. "/Eternal-Mining-Incremental"
-- These are verified game profiles. Saved files do not supply code to the hub.
local verifiedProfiles = {
-- BEGIN APL PROFILE
    { id="10774764208", universeId=10774764208, placeId=127888232241302, name="Anime Pixel Legends", genre="RPG", players=0, color="#65508A" },
-- END APL PROFILE
    { id = "10776692342", universeId = 10776692342, placeId = 134649509355224, name = "Snipe For Animals", genre = "Simulation", players = 0, color = "#286176" },
    { id = "10770730129", universeId = 10770730129, placeId = 106931373443671, name = "Ragdoll Soccer", genre = "Sports & Racing", players = 0, color = "#55405D" },
	{ id = "10773229738", universeId = 10773229738, placeId = 134954408729617, name = "Basketball Duels", genre = "Sports & Racing", players = 0, color = "#55405D" },
	{ id = "10765771014", universeId = 10765771014, placeId = 140004623583233, name = "Magic Ascension", genre = "RPG", players = 4, color = "#4E3B7F" },
	{ id = "10626746750", universeId = 10626746750, placeId = 110434609045277, name = "The Creator-God Sim", genre = "Simulation", players = 21, color = "#286176" },
	{ id = "10495391267", universeId = 10495391267, placeId = 110527353762049, name = "Roblox Stock Exchange 2", genre = "Simulation", players = 238, color = "#3A536F" },
	{ id = "10741302505", universeId = 10741302505, placeId = 133363783004873, name = "Collect And Flex!", genre = "Simulation", players = 59, color = "#4E3B7F" },
	{ id = "10268960646", universeId = 10268960646, placeId = 93844268955707, name = "Untitled Wheelie Game", genre = "Simulation", players = 555, color = "#384E83" },
}
local catalogUniverses = {}
-- Supported means the audit verified a matching saved file for this universe.
local supportByUniverse = {}
for _, profile in ipairs(profiles) do
	catalogUniverses[profile.universeId] = true
end
for _, profile in ipairs(verifiedProfiles) do
	supportByUniverse[profile.universeId] = "Supported"
	if not catalogUniverses[profile.universeId] then
		table.insert(profiles, profile)
		catalogUniverses[profile.universeId] = true
	end
end
for index, profile in ipairs(profiles) do
	if profile.universeId == miningProfile.universeId then
		miningProfile.players = profile.players
		profiles[index] = miningProfile
		break
	end
end
if not catalogUniverses[miningProfile.universeId] then
	table.insert(profiles, miningProfile)
end
supportByUniverse[miningProfile.universeId] = "Companion"
local supportStyles = {
	Companion = { detail = "Mining companion available", ink = "#AFF1CF", fill = "#23443D" },
	Unsupported = { detail = "Game unsupported", ink = "#F5B7B8", fill = "#432D3A" },
	Supported = { detail = "Game supported", ink = "#AFF1CF", fill = "#23443D" },
	["Coming soon"] = { detail = "Game support coming soon", ink = "#FFDA9F", fill = "#493B31" },
}

local function supportStatus(profile)
	return supportByUniverse[profile.universeId] or "Unsupported"
end

local basketballControl
local basketballFeedback
local toolPageConnections = {}
local animalControl
local soccerControl
local teleportResume
local scriptLaunchers = {}

-- BEGIN APL CONTROLLER
scriptLaunchers[10774764208] = (function()
local policy=(function()
-- Conservative Pareto comparison: keep incomparable rolls rather than guessing stat values.
return function(gear,equipped,protected)
    local candidates={}
    for id,item in pairs(gear)do
        if item.r~=1 or (item.l or 0)~=0 or item.lk or equipped[id] or protected[id] or protected[item.t] or type(item.s)~="table" or next(item.s)==nil then continue end
        local dominated=false
        for otherId,other in pairs(gear)do
            if otherId==id or other.t~=item.t or (other.r or 0)<item.r or (other.l or 0)<(item.l or 0) then continue end
            local better=(other.r or 0)>item.r or (other.l or 0)>(item.l or 0)
            local all=true
            for stat,value in pairs(item.s or {})do
                if type(value)~="number" or type((other.s or {})[stat])~="number" or other.s[stat]<value then all=false;break end
                if other.s[stat]>value then better=true end
            end
            if all and (better or tostring(otherId)<tostring(id)) then dominated=true;break end
        end
        if dominated then table.insert(candidates,id) end
    end
    table.sort(candidates,function(a,b)return tostring(a)<tostring(b)end)
    return candidates
end

end)()
local factory=(function()
-- APL v802 adapter. Server actions use the game's ordinary progression interfaces.
return function(preferences, allowed, selectSalvage, persist, makeStats)
    assert(game.GameId == 10774764208, "Join Anime Pixel Legends first")
    local RS = game:GetService("ReplicatedStorage")
    local RunService = game:GetService("RunService")
    local function module(folder,name): any return require(RS:FindFirstChild(folder):FindFirstChild(name)) end
    local UI = module("Client","UI")
    local Field = module("Client","Field")
    local Story = module("Shared","Story")
    local Meta = module("Shared","Meta")
    local Defs = module("Shared","Defs")
    local Elements = module("Shared","Elements")
    local Banner = module("Client","BannerUI")
    local Equip = module("Shared","Equip")
    local remotes = RS:WaitForChild("Remotes", 10)
    assert(remotes and UI.Data(), "Waiting for game data")
    local c: any = {active=true, status="Ready — automation is off", activity="Idle", errors=0,
        calls=0, wins=0, losses=0, spent=0, claims=0, lastError="", queue={}, state={}, lastResult=nil}
    local connections, owned = {}, {}
    local timers: {[string]:number} = {}
    local revision, busy, pending, lastStep = 0, false, nil, 0
    local requestThread,requestAt,requestId
    local closing=false
    local failures,backoff=0,0
    local wasFarming=false
    local initial = UI.Data()
    local statsOK,initialPower=pcall(Meta.TeamPower,initial)
    c.supportsStats=statsOK and type(initialPower)=="number"
    local statsAdapter
    if not c.supportsStats and makeStats then
        local ok,adapter=pcall(function()
            local helpers={Defs=Defs,Meta=Meta,Balance=module("Shared","Balance")}
            for _,name in ipairs({"Pets","SkillTree","Bond","Ramen","Crests"})do helpers[name]=module("Shared",name)end
            return makeStats(helpers)
        end)
        if ok then
            local valid,power=pcall(adapter.teamPower,initial)
            if valid and type(power)=="number"then statsAdapter=adapter;c.supportsStats=true end
        end
    end
    local function fighterStats(d,key,bonus)
        if statsAdapter then return statsAdapter.fighter(d,key,bonus)end
        return Meta.FighterStats(d,key,nil,nil,bonus)
    end
    local function teamPower(d)return statsAdapter and statsAdapter.teamPower(d)or Meta.TeamPower(d)end
    local function fighterPower(stats)return statsAdapter and statsAdapter.power(stats)or Meta.Power(stats)end
    local rewardsOK,claimable=pcall(Meta.Claimable,initial)
    c.rewardEligibility=rewardsOK and type(claimable)=="table"
    c.supportsRewards=true -- Claim All validates eligibility on the server; client hints are optional.
    local levelOK,level,cap=pcall(function()return Defs.LevelOf(initial,(initial.team or {})[1])end)
    c.supportsXP=c.supportsStats or levelOK and type(level)=="number"and type(cap)=="number"
    c.compatibility=statsAdapter and "Potassium-compatible balance calculations; score is an estimate"or c.supportsStats and "Native stat helpers available"or "Team/gear calculations are unavailable on this client"
    c.powerEstimated=statsAdapter~=nil
    local baseline = {gems=initial.gems or 0, kills=initial.totalKills or 0, rolls=initial.rolls or 0}
    local function connect(signal, fn)
        local conn=signal:Connect(fn);table.insert(connections,conn);return conn
    end
    local function data() return UI.Data() or {} end
    local function same(a,b)
        if #a~=#b then return false end
        for i,v in ipairs(a) do if b[i]~=v then return false end end
        return true
    end
    function c.validate()
        for key, default in pairs({farm=false,autoTeam=false,rewards=false,freeSummon=false,summon=false,lowFX=false,autoSell=false,autoGear=false,bagPause=true,autoScroll=false,autoDifficulty=false,stopAtStage=false}) do
            if type(preferences[key])~="boolean" then preferences[key]=default end
        end
        for key,bounds in pairs({stage={1,Story.Count},difficulty={1,#Story.Diffs},reserve={0,1e9},budget={0,1e7},speed={1,2},sellLimit={0,100},bagFree={1,99},scrollLimit={0,1000},scrollReserve={0,1000},targetLevel={1,80},goalStage={1,Story.Count},usedGems={0,1e12},usedScrolls={0,1e12},usedSalvage={0,1e12}}) do
            local n=tonumber(preferences[key]);if not n or n~=n or math.abs(n)==math.huge then n=key=="reserve" and 5000 or key=="speed" and 2 or bounds[1] end
            preferences[key]=math.clamp(math.floor(n),bounds[1],bounds[2])
        end
        if not table.find({"Progress", "Repeat", "Infinite"},preferences.mode) then preferences.mode="Progress" end
        if not table.find({"Boss first", "Lowest health", "Game default"},preferences.target) then preferences.target="Boss first" end
        if type(preferences.protected)~="string" then preferences.protected="" end
        if not table.find({"s","m","l"},preferences.scrollType)then preferences.scrollType="s"end
        -- Keep the user's intent when one optional helper is unavailable; gate the affected operation only.
    end
    c.validate()
    c.spent=preferences.usedGems;c.scrollUsed=preferences.usedScrolls;c.sold=preferences.usedSalvage
    local function eligible()return c.active and not closing and (not allowed or allowed())end
    local function save()
        if not persist then return false end
        local ok,result=pcall(persist)
        return ok and result==true
    end
    local function reserve(key,amount,limit)
        if not eligible()or preferences[key]+amount>limit then return false end
        local before=preferences[key];preferences[key]+=amount
        if not save()then
            preferences[key]=before
            c.lastError="Could not save resource reservation; spending paused"
            return false
        end
        c.spent=preferences.usedGems;c.scrollUsed=preferences.usedScrolls;c.sold=preferences.usedSalvage
        return true
    end
    function c.resetBudgets()
        if not eligible()or busy or preferences.summon or preferences.autoScroll or preferences.autoSell then
            c.lastError="Turn spending, scrolls and salvage off and wait for the current action first";return false
        end
        local old={preferences.usedGems,preferences.usedScrolls,preferences.usedSalvage}
        preferences.usedGems=0;preferences.usedScrolls=0;preferences.usedSalvage=0
        if not save()then
            preferences.usedGems=old[1];preferences.usedScrolls=old[2];preferences.usedSalvage=old[3]
            c.lastError="Could not save budget reset";return false
        end
        c.spent=0;c.scrollUsed=0;c.sold=0;c.status="Resource counters reset by you";return true
    end
    local function fire(name,...)
        if not c.active or allowed and not allowed() then return false end
        local remote=remotes:FindFirstChild(name)
        assert(remote and remote:IsA("RemoteEvent"),name.." unavailable")
        c.calls+=1;remote:FireServer(...);return true
    end
    local function setting(key,value)
        local d=data()
        local opt=key:sub(1,4)=="opt:"
        local name=opt and key:sub(5) or key
        local current=d[name];if opt then current=(d.opts or {})[name] end
        if current==value then return end
        if not owned[key] then owned[key]={before=current} end
        owned[key].value=value
        if opt then fire("Setting","opt",{name,value}) else fire("Setting",name,value) end
    end
    local function restore(onlyEffects,onlyCombat)
        for key,entry in pairs(owned) do
            if onlyEffects and key:sub(1,4)~="opt:" then continue end
            if onlyCombat and key:sub(1,4)=="opt:" then continue end
            local opt=key:sub(1,4)=="opt:"
            local name=opt and key:sub(5) or key
            owned[key]=nil
            local ok=pcall(function()
                local d=data();local current=d[name];if opt then current=(d.opts or {})[name] end
                if current==entry.value and entry.before~=nil then
                    if opt then fire("Setting","opt",{name,entry.before}) else fire("Setting",name,entry.before) end
                end
            end)
            if not ok then c.errors+=1;c.lastError="Could not restore a game setting"end
        end
    end
    local function invoke(name,...)
        if not eligible() then return nil end
        local args=table.pack(...)
        local remote=remotes:FindFirstChild(name)
        assert(remote and remote:IsA("RemoteFunction"),name.." unavailable")
        c.calls+=1
        local token=revision
        local result=remote:InvokeServer(table.unpack(args,1,args.n))
        if token~=revision or not eligible() then return nil end
        return result
    end
    function c.enqueue(label,fn)
        if not eligible()then return false end
        if #c.queue>=8 then c.lastError="Action queue full";return false end
        table.insert(c.queue,{label=label,fn=fn,revision=revision});return true
    end
    local function request(label,fn)
        if busy or not eligible()then return false end
        busy=true;c.activity=label
        local token=revision
        local id={};requestId=id
        requestAt=os.clock()
        requestThread=task.spawn(function()
            local ok,result=pcall(fn)
            if requestId~=id then return end
            busy=false;requestId=nil
            if not eligible()or token~=revision then return end
            c.lastResponse=result
            if not ok then c.errors+=1;c.lastError=tostring(result);c.status=label..": "..c.lastError
            elseif type(result)=="table" and result.ok==false then c.lastError=result.msg or "Server declined";c.status=label..": "..c.lastError
            else failures=0;c.status=label..(type(result)=="table"and result.msg and ": "..tostring(result.msg)or " accepted")end
            c.activity="Idle"
        end)
        return true
    end
    function c.destination()
        local d=data();local diff=preferences.difficulty
        if preferences.autoDifficulty and preferences.mode=="Progress" then diff=Story.Continue(d) end
        if not Story.DiffUnlocked(d,diff) then return nil,diff,"Difficulty locked" end
        local prog=Story.Prog(d,diff)
        local stage=preferences.mode=="Repeat" and preferences.stage or Story.Next(prog)
        if pending and pending.fallback then stage=pending.fallback end
        if not Story.Stage(stage) or not Story.Unlocked(prog,stage) then return nil,diff,"Stage locked" end
        return stage,diff
    end
    -- Bounded beam search: matchup-adjusted power, defensive exposure and real team auras.
    -- This is a recommendation, not a proof of the mathematically optimal combat team.
    function c.recommend(stage)
        if not c.supportsStats then return {keys={},value=0,unavailable=true}end
        local token=revision
        local d=data();stage=stage or select(1,c.destination()) or 1
        local foes=Story.StageFoes(stage)
        local function score(keys)
            local copy=table.clone(d);copy.team=keys
            local bonus=Meta.TeamBonusOf(copy)
            local total,roles=0,{}
            for _,key in ipairs(keys) do
                local stats=fighterStats(copy,key,bonus[key])
                local element=Elements.Of(key)
                local attack,defense,n=0,0,0
                for _,foe in ipairs(foes) do
                    local weight=foe.kind=="boss" and 3 or foe.kind=="elite" and 2 or 1
                    local other=Elements.Of(foe.key)
                    attack+=Elements.Mult(element,other)*weight
                    defense+=Elements.Mult(other,element)*weight;n+=weight
                end
                local matchup=n>0 and (0.7*attack/n+0.3/(defense/n)) or 1
                total+=fighterPower(stats)*matchup
                roles[stats.role or "dps"]=true
            end
            if roles.healer then total*=1.06 end
            if roles.tank then total*=1.03 end
            return total
        end
        local candidates={}
        for key in pairs(d.owned or {}) do
            if Defs.Chars[key] then table.insert(candidates,key) end
        end
        local singles={}
        for i,key in ipairs(candidates)do
            singles[key]=score({key})
            if i%8==0 then task.wait();if not eligible()or token~=revision then return {keys={},value=0,cancelled=true}end end
        end
        table.sort(candidates,function(a,b)return singles[a]==singles[b]and a<b or singles[a]>singles[b]end)
        while #candidates>16 do table.remove(candidates) end
        local beam={{keys={},value=0}}
        local evaluations=0
        for _=1,math.min(Defs.TeamSize,#candidates) do
            local nextBeam,seen={},{}
            for _,node in ipairs(beam) do
                for _,key in ipairs(candidates) do
                    if not table.find(node.keys,key) then
                        local keys=table.clone(node.keys);table.insert(keys,key);table.sort(keys)
                        local tag=table.concat(keys,",")
                        if not seen[tag] then
                            seen[tag]=true;table.insert(nextBeam,{keys=keys,value=score(keys)})
                            evaluations+=1
                            if evaluations%12==0 then task.wait();if not eligible()or token~=revision then return {keys={},value=0,cancelled=true}end end
                        end
                    end
                end
            end
            table.sort(nextBeam,function(a,b)return a.value>b.value end)
            beam={};for i=1,math.min(8,#nextBeam) do beam[i]=nextBeam[i] end
        end
        local result=beam[1] or {keys={},value=0}
        c.recommendation=result;c.recommendStage=stage
        return result
    end
    function c.refreshRecommendation(done)
        if not c.supportsStats then c.lastError=c.compatibility;c.status=c.compatibility;return false end
        return c.enqueue("Refresh team recommendation",function()
            local result=c.recommend()
            if not result.cancelled and done then task.defer(done)end
            return {ok=not result.cancelled}
        end)
    end
    function c.applyTeam()
        if not c.supportsStats then c.lastError=c.compatibility;c.status=c.compatibility;return false end
        return c.enqueue("Apply matchup team (restarts wave)",function()
            local team=c.recommend().keys
            if #team==0 then return {ok=false,msg="No eligible owned team"}end
            if same(team,data().team or {})then return {ok=true,msg="Current team already matches recommendation"}end
            fire("SetTeam",team)
            return {ok=true,msg="Recommended team submitted"}
        end)
    end
    function c.claimNow()
        return c.enqueue("Claim completed rewards",function()
            local result=invoke("Claim","all")
            if result and result.ok then c.claims+=result.reward and result.reward.count or 0 end
            return result
        end)
    end
    c.gearChanges=0;c.fallbackWins=0
    function c.bagStatus(snapshot)
        local d=snapshot or data();local count=0
        for _ in pairs(d.gear or {})do count+=1 end
        local cap=Meta.BagCap(d)
        return {count=count,cap=cap,blocked=preferences.bagPause and count>=math.max(0,cap-preferences.bagFree)}
    end
    function c.nextGear()
        if not c.supportsStats then return nil end
        local token=revision
        local d=table.clone(data());d.team=table.clone(d.team or {});d.gear=table.clone(d.gear or {});d.equip=table.clone(d.equip or {})
        for key,slots in pairs(d.equip)do d.equip[key]=table.clone(slots)end
        local current=teamPower(d);local best=nil;local bestPower=current
        local checks=0
        local protected={};for token in preferences.protected:gmatch("[^,%s]+")do protected[token]=true end
        -- Greedy team-power improvement. Never steals gear from another unit or replaces locked pieces.
        for _,key in ipairs(d.team or {})do
            for slot=1,Meta.GearSlots do
                task.wait()
                if not eligible()or token~=revision then return nil end
                local worn=(d.equip[key] or {})[slot]
                local old=worn and d.gear[worn]
                if old and (old.lk or protected[worn] or protected[old.t])then continue end
                for id,item in pairs(d.gear or {})do
                    checks+=1
                    if checks%12==0 then task.wait();if not eligible()or token~=revision then return nil end end
                    if item.lk or protected[id] or protected[item.t] or not Equip.Is(item) then continue end
                    local wearer=Meta.Wearer(d,id)
                    if wearer then continue end
                    local sameSlot=Meta.SameNameSlot(d,key,id)
                    if sameSlot and sameSlot~=slot then continue end
                    local trial=table.clone(d);trial.equip=table.clone(d.equip)
                    trial.equip[key]=table.clone(d.equip[key] or {})
                    for i=1,Meta.GearSlots do trial.equip[key][i]=trial.equip[key][i] or "" end
                    trial.equip[key][slot]=id
                    local power=teamPower(trial)
                    if power>bestPower+0.01 then bestPower=power;best={key=key,slot=slot,id=id,before=current,after=power}end
                end
            end
        end
        c.gearPlan=best;return best
    end
    function c.equipNext()
        if not c.supportsStats then return {ok=false,msg=c.compatibility}end
        local plan=c.nextGear()
        if not plan then c.gearNext=os.clock()+25;return {ok=false,msg="No unprotected gear improves the calculated score"}end
        local latest=data();local item=latest.gear[plan.id]
        if not item or item.lk or Meta.Wearer(latest,plan.id) or not table.find(latest.team,plan.key) then return {ok=false,msg="Inventory changed; retrying later"} end
        local oldId=(latest.equip[plan.key] or {})[plan.slot]
        local oldItem=oldId and latest.gear[oldId]
        local protected={};for token in preferences.protected:gmatch("[^,%s]+")do protected[token]=true end
        if protected[plan.id] or protected[item.t] or oldItem and (oldItem.lk or protected[oldId] or protected[oldItem.t]) then return {ok=false,msg="Gear is protected"}end
        local duplicateSlot=Meta.SameNameSlot(latest,plan.key,plan.id)
        if duplicateSlot and duplicateSlot~=plan.slot then return {ok=false,msg="Equipment changed; retrying later"}end
        local trial=table.clone(latest);trial.equip=table.clone(latest.equip);trial.equip[plan.key]=table.clone(latest.equip[plan.key] or {})
        for i=1,Meta.GearSlots do trial.equip[plan.key][i]=trial.equip[plan.key][i] or "" end
        trial.equip[plan.key][plan.slot]=plan.id
        if teamPower(trial)<=teamPower(latest) then return {ok=false,msg="No longer an improvement"}end
        local result=invoke("Gear","equip",plan.key,plan.slot,plan.id)
        if result and result.ok then c.gearChanges+=1 end
        return result
    end
    function c.upgradeNext()
        if not c.supportsXP then return {ok=false,msg="Native level/cap information is unavailable"}end
        if c.scrollUsed>=preferences.scrollLimit then return {ok=false,msg="Scroll session cap reached"} end
        local d=data();local kind=preferences.scrollType
        if ((d.scrolls or {})[kind] or 0)<=preferences.scrollReserve then return {ok=false,msg="Scroll reserve reached"} end
        local key,level=nil,math.huge
        for _,candidate in ipairs(d.team or {})do
            local stats
            if type(Defs.LevelOf)=="function"then
                local currentLevel,currentCap=Defs.LevelOf(d,candidate)
                stats={level=currentLevel,cap=currentCap}
            else stats=fighterStats(d,candidate)end
            if type(stats.level)~="number"or type(stats.cap)~="number"then return {ok=false,msg="Native level/cap information is unavailable"}end
            if stats.level<math.min(stats.cap,preferences.targetLevel) and stats.level<level then key=candidate;level=stats.level end
        end
        if not key then c.xpNext=os.clock()+25;return {ok=false,msg="All active fighters are at their target or native level cap"}end
        if not reserve("usedScrolls",1,preferences.scrollLimit)then return {ok=false,msg=c.lastError~=""and c.lastError or "Scroll cap reached"}end
        return invoke("Level","scroll",key,kind,1)
    end
    function c.startProgress()
        preferences.farm=true;preferences.autoTeam=c.supportsStats;preferences.autoGear=c.supportsStats;preferences.autoDifficulty=true
        preferences.rewards=c.supportsRewards;preferences.freeSummon=true;preferences.bagPause=true;preferences.mode="Progress"
        c.status=c.supportsStats and "Full progression enabled; spending limits unchanged"or "Story progression enabled; optional stat tools unavailable on this client"
        c.stopReason=nil
    end
    c.saleGems=0;c.saleOre=0
    function c.saleCandidates(snapshot)
        local d=snapshot or data();local equipped,protected={},{}
        for token in preferences.protected:gmatch("[^,%s]+")do protected[token]=true end
        for id in pairs(d.gear or {})do if Meta.Wearer(d,id) then equipped[id]=true end end
        return selectSalvage(d.gear or {},equipped,protected)
    end
    function c.salvageNext()
        local id=c.saleCandidates()[1]
        if not id then return {ok=false,msg="No inferior common duplicates"} end
        if not reserve("usedSalvage",1,preferences.sellLimit)then return {ok=false,msg=c.lastError~=""and c.lastError or "Salvage cap reached"}end
        -- Recompute immediately before dispatch: equipment, locks and protections can change.
        local result=invoke("Gear","salvage",id)
        if result and result.ok then
            c.saleGems+=tonumber(result.extra) or 0;c.saleOre+=tonumber(result.ore) or 0
        end
        return result
    end
    function c.stopAll()
        revision+=1;table.clear(c.queue);pending=nil
        requestId=nil
        local worker=requestThread;requestThread=nil;busy=false
        if worker and coroutine.status(worker)~="dead" and worker~=coroutine.running()then pcall(task.cancel,worker)end
        for _,k in ipairs({"farm","rewards","freeSummon","summon","lowFX","autoTeam","autoSell","autoGear","autoScroll"})do preferences[k]=false end
        if c.bagHeld then
            c.bagHeld=false
            pcall(function()if data().hold==true then fire("Setting","hold",false)end end)
        end
        c.bagPending=nil;restore();save()
        c.status="Stopped — a dispatched server action may still finish";c.activity="Idle"
    end
    function c.cleanup()
        if not c.active or closing then return end
        closing=true
        local saved=table.clone(preferences)
        local ok=pcall(c.stopAll);c.active=false
        if not ok then c.errors+=1;c.lastError="Shutdown restoration failed"end
        for key,value in pairs(saved)do preferences[key]=value end
        if requestThread and coroutine.status(requestThread)~="dead" then pcall(task.cancel,requestThread) end
        for _,conn in ipairs(connections)do pcall(function()conn:Disconnect()end)end
        table.clear(connections)
    end
    function c.stats()
        local d=data()
        local power
        if c.supportsStats then
            local ok,value=pcall(teamPower,d)
            if ok and type(value)=="number"then power=value end
        end
        return {gems=(d.gems or 0)-baseline.gems,kills=(d.totalKills or 0)-baseline.kills,rolls=(d.rolls or 0)-baseline.rolls,
            power=power,powerAvailable=power~=nil,powerEstimated=c.powerEstimated,gemsNow=d.gems or 0,wave=d.wave or 0,level=d.level or 0}
    end
    connect(remotes.Battle.OnClientEvent,function(kind,payload)
        if type(payload)~="table" then return end
        if kind=="state" then c.state=table.clone(payload);c.stateAt=os.clock()
        elseif kind=="storyend" then
            c.state.state="result"
            c.lastResult=payload
            if payload.win then c.wins+=1 else c.losses+=1 end
            if payload.win and preferences.stopAtStage and (payload.stage or 0)>=preferences.goalStage then
                c.stopAll();c.stopReason="Target stage "..tostring(preferences.goalStage).." cleared";c.status=c.stopReason.." — automation stopped";return
            end
            if preferences.farm then
                local fallback=not payload.win and math.max(1,(payload.stage or 1)-1) or pending and pending.fallback
                if payload.win and fallback then
                    c.fallbackWins+=1
                    if c.fallbackWins>=3 then fallback=nil;c.fallbackWins=0 end
                elseif not payload.win then c.fallbackWins=0 end
                pending={ready=os.clock()+5,fallback=fallback}
            end
        end
    end)
    local playerGui=game:GetService("Players").LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local gui=playerGui and playerGui:FindFirstChild("RollBrawl")
    local pauseButton=gui and gui:FindFirstChild("PauseInfinite",true)
    if pauseButton and pauseButton:IsA("GuiButton")then
        connect(pauseButton.Activated,function()c.bagHeld=false;c.bagPending=nil;c.manualBagHold=true end)
    end
    -- No hooks or synthetic input are required for persistent automation.
    connect(RunService.Heartbeat,function()
        if os.clock()-lastStep<0.5 or not c.active then return end
        lastStep=os.clock()
        local ok,err=pcall(function()
            c.validate()
            if game.GameId~=10774764208 or allowed and not allowed() then c.cleanup();return end
            if wasFarming and not preferences.farm then restore(false,true);pending=nil;timers.settings=0 end
            wasFarming=preferences.farm
            if busy then
                if os.clock()-(requestAt or os.clock())>10 then
                    revision+=1;table.clear(c.queue)
                    if requestThread then pcall(task.cancel,requestThread)end
                    requestId=nil;requestThread=nil;busy=false;failures+=1;c.errors+=1;c.lastError="Request timed out; server may still finish it"
                    backoff=os.clock()+(failures>=3 and 120 or 15)
                    c.status=c.lastError;c.activity="Backing off"
                end
                return
            end
            if os.clock()<backoff then return end
            local item=table.remove(c.queue,1)
            if item then if item.revision==revision then request(item.label,item.fn)end;return end
            local d=data();local now=os.clock()
            local otherBattle=c.state.raid or c.state.rush or c.state.erush or c.state.arena or c.state.duel or c.state.gboss or c.state.dungeon
            if preferences.autoSell and now-(timers.sell or 0)>5 then
                timers.sell=now
                if c.sold>=preferences.sellLimit then c.saleStatus="Session limit reached"
                elseif #c.saleCandidates()>0 then request("Salvage common duplicate",c.salvageNext);return
                else c.saleStatus="No inferior common duplicates" end
            end
            c.bag=c.bagStatus(d)
            local teamTag=table.concat(d.team or {},",")
            if c.lastInventoryCount~=c.bag.count or c.lastTeamTag~=teamTag then
                c.gearNext=nil;c.xpNext=nil;c.lastInventoryCount=c.bag.count;c.lastTeamTag=teamTag
            end
            c.holdUnverified=type(d.hold)~="boolean"
            if not c.holdUnverified then
                if d.hold==false then c.manualBagHold=false end
                local wantsHold=c.bag.blocked and preferences.farm and not otherBattle and not c.state.story
                if c.bagPending and d.hold==c.bagPending.value then
                    c.bagHeld=c.bagPending.value;c.bagPending=nil
                end
                if d.hold==true and not c.bagHeld and not c.bagPending then c.manualBagHold=true end
                if c.bagPending and (not wantsHold or c.manualBagHold)and c.bagPending.value then
                    -- An unacknowledged pause may still arrive. Keep ownership until a bounded release is acknowledged.
                    c.bagHeld=true;c.bagPending=nil
                end
                local desired
                if wantsHold and not c.manualBagHold and not c.bagHeld then desired=true
                elseif c.bagHeld and not wantsHold then desired=false end
                if desired~=nil and (not c.bagPending or now-c.bagPending.sent>=3)then
                    local attempts=c.bagPending and c.bagPending.attempts or 0
                    if attempts<3 then
                        if fire("Setting","hold",desired)then c.bagPending={value=desired,sent=now,attempts=attempts+1}end
                    else c.status="Bag pause acknowledgement timed out; check the game's Pause control"end
                end
            end
            if preferences.autoGear and not otherBattle and now>=(c.gearNext or 0)and now-(timers.gear or 0)>5 then
                timers.gear=now
                if c.supportsStats then request("Equip stronger gear",c.equipNext);return
                else c.gearStatus=c.compatibility end
            end
            if preferences.autoScroll and not otherBattle and now>=(c.xpNext or 0)and now-(timers.scroll or 0)>5 then
                timers.scroll=now
                if c.supportsXP and c.scrollUsed<preferences.scrollLimit then request("Upgrade with XP scroll",c.upgradeNext);return end
            end
            if preferences.lowFX then
                if not timers.fx or now-timers.fx>5 then timers.fx=now;setting("opt:fx",1);setting("opt:shake",false);setting("opt:flash",false) end
            elseif owned["opt:fx"] then restore(true) end
            if preferences.farm then
                if not timers.settings or now-timers.settings>5 then
                    timers.settings=now;setting("auto",true);setting("storyAuto",false);setting("speed",preferences.speed)
                end
                local ready=not pending or not pending.ready or now>=pending.ready
                local inOther=c.state.raid or c.state.rush or c.state.erush or c.state.arena or c.state.duel or c.state.gboss or c.state.dungeon
                if inOther then c.status="Paused — another battle mode is active";return end
                if preferences.mode=="Infinite" and c.state.story and now-(timers.leave or 0)>8 then
                    timers.leave=now
                    request("Return to infinite",function()local result=invoke("Story","leave");if result and result.ok then UI.EnterInfinite() end;return result end)
                    return
                end
                if c.bag.blocked then
                    c.status="Bag pause: "..c.bag.count.."/"..c.bag.cap.." — clear gear to resume"
                    if preferences.mode=="Infinite"and c.holdUnverified then c.status="New entries paused; infinite hold state unavailable — use the game's Pause control"end
                end
                if not c.bag.blocked and preferences.mode~="Infinite" and ready and (not c.state.story or c.state.state~="fight") and (not timers.start or now-timers.start>8) then
                    local stage,diff,why=c.destination()
                    if not stage then c.status=why;return end
                    timers.start=now
                    request("Story "..Story.Stage(stage).code,function()
                        if preferences.autoTeam and c.supportsStats then
                            local keys=c.recommend(stage).keys
                            if #keys>0 and not same(keys,data().team or {})then
                                local token=revision
                                fire("SetTeam",keys)
                                local untilAt=os.clock()+2
                                while eligible()and token==revision and not same(keys,data().team or {})and os.clock()<untilAt do task.wait(0.05)end
                                if not eligible()or token~=revision then return {ok=false,msg="Team preparation cancelled"}end
                                if not same(keys,data().team or {})then return {ok=false,msg="Waiting for the game to confirm the new team"}end
                            end
                        end
                        local result=invoke("Story","start",stage,diff)
                        if result and result.ok then pending={fallback=pending and pending.fallback};c.stage=stage;c.diff=diff end
                        return result
                    end)
                    return
                end
                if preferences.target~="Game default" and now-(timers.target or 0)>2 then
                    local best,rank=nil,-math.huge
                    for id,v in pairs(Field.views or {})do
                        if v.side=="foe" and v.alive then
                            local r=-(v.hp or 0)
                            if preferences.target=="Boss first" then
                                for _,foe in ipairs(c.state.foes or {})do if foe.id==id then r+=(foe.boss and 1e9 or foe.elite and 1e6 or 0);break end end
                            end
                            if r>rank then best=id;rank=r end
                        end
                    end
                    if best and Field.focus~=best then timers.target=now;fire("Target",best) end
                end
            end
            if preferences.rewards and now-(timers.rewards or 0)>30 then
                timers.rewards=now
                local flags
                if c.rewardEligibility then
                    local ok,value=pcall(Meta.Claimable,d)
                    if ok and type(value)=="table"then flags=value else c.rewardEligibility=false end
                end
                if not c.rewardEligibility or flags and (flags.daily or flags.missions or flags.milestones or flags.index)then
                    request("Claim rewards",function()local r=invoke("Claim","all");if r and r.ok then c.claims+=r.reward and r.reward.count or 0 end;return r end);return
                end
            end
            if not c.bag.blocked and (preferences.freeSummon or preferences.summon) and now-(timers.roll or 0)>math.max(5,Defs.SummonWait(10)) then
                local free=preferences.freeSummon and Defs.FreeLeft(d,Banner.Now())<=0
                c.freeStatus=free and "Ready" or "Ready in "..math.ceil(Defs.FreeLeft(d,Banner.Now())).." seconds"
                if preferences.freeSummon and not preferences.farm and not preferences.summon then c.status="Free summon: "..c.freeStatus end
                local cost=Defs.SummonCost(d,1,nil,Banner.Tier())
                if free or preferences.summon and preferences.budget-c.spent>=cost and (d.gems or 0)-cost>=preferences.reserve then
                    timers.roll=now
                    request(free and "Free summon" or "Budgeted summon",function()
                        -- Reserve the full cost before dispatch, even if a concurrent manual spend occurs.
                        if not free and not reserve("usedGems",cost,preferences.budget)then return {ok=false,msg=c.lastError~=""and c.lastError or "Gem cap reached"}end
                        return UI.DoRoll(free and 10 or 1,nil,free and "free" or nil)
                    end)
                elseif preferences.summon then c.summonStatus="Waiting: budget or gem reserve reached" end
            end
        end)
        if not ok then c.errors+=1;c.lastError=tostring(err);c.status="Adapter error: "..c.lastError end
    end)
    fire("Resync")
    c.data=data
    return c
end

end)()
local createStats=(function()
-- Read-only compatibility calculation using public replicated balance/data helpers.
-- No identity changes, patched game functions, altered require caches or server writes.
return function(modules)
    local D,M,B=modules.Defs,modules.Meta,modules.Balance
    local api={mode="compatible"}
    local function finite(n)return type(n)=="number"and n==n and math.abs(n)<math.huge end
    local function add(total,values)
        for key,value in pairs(values or {})do
            if finite(value)then total[key]=(total[key]or 0)+value end
        end
    end
    function api.fighter(data,key,teamBonus)
        local def=assert(D.Def(key),"Unknown fighter")
        local level,cap=D.LevelOf(data,key)
        assert(finite(level)and finite(cap),"Level data unavailable")
        local awakened=not not((data.evo or {})[key]and not(data.baseForm or {})[key])
        local role=(B.ClassRole or {})[def.class]or B.RoleOf(def.class)
        local hp,atk=B.Core(def.rarity,role,level,awakened)
        local grade=math.clamp(tonumber((data.owned or {})[key])or 0,0,D.MaxStars or 5)
        local gradeMult=1+grade*(B.GradeStep or 0.08)
        hp*=gradeMult;atk*=gradeMult
        local bonus={}
        add(bonus,M.GearBonus(data,key))
        add(bonus,teamBonus or M.TeamBonusOf(data)[key])
        if modules.Pets then add(bonus,modules.Pets.TeamBonus(data))end
        if modules.SkillTree then add(bonus,modules.SkillTree.StatsOf(data,key))end
        if modules.Bond then add(bonus,modules.Bond.StatsOf(data,key))end
        if modules.Ramen then add(bonus,modules.Ramen.Stats(data))end
        if modules.Crests then
            local crestId=modules.Crests.Of(data,key)
            local crest=crestId and modules.Crests.Def(crestId)
            if crest then add(bonus,crest.stats)end
        end
        local caps=B.Caps or {}
        local speed=math.clamp(bonus.spd or 0,0,caps.spd or 0.6)
        local stats={level=level,cap=cap,role=role,
            hp=B.Round(B.Final(hp,bonus.hpFlat or 0,bonus.hp or 0)),
            atk=B.Round(B.Final(atk,bonus.atkFlat or 0,bonus.atk or 0)),
            interval=math.max(0.1,(def.interval or B.Interval or 1.5)/(1+speed)),
            crit=math.clamp((B.CritChance or 0.05)+(bonus.crit or 0),0,caps.crit or 0.6),
            critMult=math.clamp((B.CritMult or 1.5)+(bonus.critDmg or 0),1,caps.critMult or 3),
            sp=bonus.sp or 0,spd=speed,
            en=math.clamp(bonus.en or 0,0,caps.en or 0.6),
            ls=math.clamp(bonus.ls or 0,0,caps.ls or 0.15),
            dr=bonus.dr or 0,dodge=bonus.dodge or 0,heal=bonus.heal or 0}
        assert(finite(stats.hp)and finite(stats.atk)and stats.hp>0 and stats.atk>0,"Invalid fighter stats")
        return stats
    end
    function api.power(stats)
        local ok,value=pcall(M.Power,stats)
        if ok and finite(value)then return value end
        -- Explicit heuristic when native power needs additional presentation fields.
        api.mode="estimated"
        local dps=stats.atk*(1+stats.crit*(stats.critMult-1))/math.max(0.1,stats.interval)
        return dps*(1+stats.sp*0.25)+stats.hp*0.05/math.max(0.25,1-stats.dr)
    end
    function api.teamPower(data)
        local total=0;local bonuses=M.TeamBonusOf(data)
        for _,key in ipairs(data.team or {})do total+=api.power(api.fighter(data,key,bonuses[key]))end
        return total
    end
    return api
end

end)()
return function(p,a,save)return factory(p,a,policy,save,createStats)end
end)()
-- END APL CONTROLLER

-- BEGIN ANIMAL SNIPER CONTROLLER
scriptLaunchers[10776692342] = function(preferences)
    assert(game.GameId == 10776692342, "Join Snipe For Animals to use these controls.")
    local storage = game:GetService("ReplicatedStorage")
    local collection = game:GetService("CollectionService")
    local shared = storage:WaitForChild("Shared", 10)
    local remotes = storage:WaitForChild("Remotes", 10)
    local client = player.PlayerScripts:WaitForChild("Client", 10)
    assert(shared and remotes and client, "Waiting for Snipe For Animals modules")
    local function module(parent, name)
        local object = parent:WaitForChild(name, 10)
        assert(object and object:IsA("ModuleScript"), name .. " module unavailable")
        return require(object :: any)
    end
    local Eggs = module(shared, "Eggs")
    local Herd = module(shared, "Herd")
    local Reach = module(shared, "ScopeReach")
    local GunShop = module(shared, "GunShop")
    local Afk = module(shared, "AfkStation")
    local Farm = module(shared, "Farm")
    local Inventory = module(client, "Inventory")
    local Scope = module(client, "Scope")
    local Travel = module(client, "Travel")
    local Cutscene = module(client, "ShotCutscene")
    local ScreenFade = module(client, "ScreenFade")
    local Takeover = module(client, "Takeover")
    local control: any = { active = true, status = "Ready", shots = 0, catches = 0, boosts = 0, purchases = 0, sold = 0 }
    local Quests = module(shared, "Quests")
    local sessionAt, pointsAt = os.clock(), player:GetAttribute("ScopePoints") or 0
    local questState, pendingReward, nextReward = nil, nil, 0
    local knownSpecies = {}
    local connections, entries, cooldowns = {}, {}, {}
    local worker, listingTask
    local phase, phaseAt = "Train", os.clock()
    local phaseStarted = false
    local lastMove, nextBoost, nextShot, nextList, nextEquip, nextPurchase = 0, 0, 0, 0, 0, 0
    local pending, targetId, targetUntil
    local entryWaitUntil, settleUntil, manualUntil = 0, 0, 0
    local nextContinue, spaceHeld = 0, false
    local pendingSale, nextSale = nil, 0
    local equipRequest, confirmedEquipment = nil, nil
    local gameFire, gameAim, gameTargetUnder, resolveAt = nil, nil, nil, 0
    local mothTargets, mothCooldowns, mothPending = {}, {}, {}
    local mothMode, mothCapped = false, false
    control.mothShots, control.mothCatches, control.mothShards = 0, 0, 0
    control.mothStatus = "Off"
    local ownedScope, ownedTraining = false, false
    local gui = Instance.new("ScreenGui")
    gui.Name = "ZeroHAnimalSniperOverlay"
    gui:SetAttribute("UiRole", "Always")
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 60
    gui.Parent = playerGui
    local hudHost=Instance.new("Frame");hudHost.Name="HUD safe area";hudHost.Size=UDim2.fromScale(1,1);hudHost.BackgroundTransparency=1;hudHost.Parent=gui
    local hud = Instance.new("TextLabel")
    hud.Name = "Automation status"
    hud.Position = UDim2.new(0.5, -260, 0, 8)
    hud.Size = UDim2.fromOffset(520, 44)
    hud.BackgroundColor3 = Color3.fromRGB(21, 23, 39)
    hud.BackgroundTransparency = 0.15
    hud.TextColor3 = Color3.fromRGB(241, 243, 255)
    hud.Font = Enum.Font.GothamMedium
    hud.TextSize = 14
    hud.TextWrapped = true
    hud.Parent = hudHost
    local hudDrag=GuiInteraction.bind({target=hud,handle=hud,input=UserInputService})
    local function fitHud()
        hud.Size=UDim2.fromOffset(math.min(520,math.max(220,hudHost.AbsoluteSize.X-24)),52)
        hudDrag.fit()
    end
    hudHost:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitHud);task.defer(fitHud)
    local hudCorner=Instance.new("UICorner")
    hudCorner.CornerRadius=UDim.new(0,12);hudCorner.Parent=hud
    local hudBorder=Instance.new("UIStroke")
    hudBorder.Transparency=.25;hudBorder.Parent=hud
    function control.applyTheme(palette)
        hud.BackgroundColor3=palette.deep;hud.TextColor3=palette.ink;hudBorder.Color=palette.border
        hud.BackgroundTransparency=.08
    end
    local function connect(signal, callback)
        local connection = signal:Connect(callback)
        table.insert(connections, connection)
    end
    local function readQuests()
        local raw = player:GetAttribute(Quests.Attribute)
        local ok, value = pcall(function() return game:GetService("HttpService"):JSONDecode(raw or "") end)
        questState = ok and type(value) == "table" and value or nil
        if pendingReward and questState and questState.Day == pendingReward.day
            and (questState.Claimed or 0) >= pendingReward.index then
            control.rewards = (control.rewards or 0) + 1
            pendingReward = nil
        end
    end
    local function readSpecies()
        table.clear(knownSpecies)
        for name in string.gmatch(player:GetAttribute("UnlockedAnimals") or "", "[^,]+") do knownSpecies[name] = true end
    end
    readQuests()
    readSpecies()
    connect(player:GetAttributeChangedSignal(Quests.Attribute), readQuests)
    connect(player:GetAttributeChangedSignal("UnlockedAnimals"), readSpecies)
    function control.resetStats()
        sessionAt, pointsAt = os.clock(), player:GetAttribute("ScopePoints") or 0
        control.shots, control.catches, control.boosts, control.purchases, control.sold, control.rewards = 0, 0, 0, 0, 0, 0
        control.mothShots, control.mothCatches, control.mothShards = 0, 0, 0
    end
    local function claimRewards()
        if not preferences.autoRewards or os.clock() < nextReward then return end
        nextReward = os.clock() + 2
        if pendingReward then
            if os.clock() - pendingReward.at < 8 then return end
            pendingReward = nil
            nextReward = os.clock() + 15
            return
        end
        local remote = remotes:FindFirstChild("Bounty")
        if not remote or not remote:IsA("RemoteEvent") or not questState or type(questState.Slots) ~= "table" then return end
        if (player:GetAttribute("ReachStage") or 0) < Quests.UnlockStage then return end
        local completed = 0
        for _, quest in ipairs(questState.Slots) do
            if type(quest.Got) == "number" and type(quest.Goal) == "number" and quest.Got >= quest.Goal then completed += 1 end
        end
        local index = (questState.Claimed or 0) + 1
        if index > completed or not Quests.Rewards[index] then return end
        pendingReward = {day = questState.Day, index = index, at = os.clock()}
        remote:FireServer("Reward", index)
    end

    connect(UserInputService.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.KeyCode == Enum.KeyCode.ButtonR2 then
            manualUntil = os.clock() + 1.25
        end
    end)
    local function resolveShotCallbacks()
        if gameFire and gameAim and (not preferences.autoIceMoths or gameTargetUnder) then return true end
        if os.clock() < resolveAt then return false end
        resolveAt = os.clock() + 5
        if type(filtergc) ~= "function" then return false end
        local hunt = client:FindFirstChild("Hunt")
        for _, name in ipairs({"fire", "aim", "targetUnder"}) do
            for _, fn in ipairs(filtergc("function", {Name = name}, false)) do
                local ok, environment = pcall(getfenv, fn)
                if ok and environment.script == hunt then
                    if name == "fire" then gameFire = fn
                    elseif name == "aim" then gameAim = fn else gameTargetUnder = fn end
                    break
                end
            end
        end
        return gameFire ~= nil and gameAim ~= nil and (not preferences.autoIceMoths or gameTargetUnder ~= nil)
    end

    local function equipmentSignature(state)
        local parts = { tostring(state.MaxEquipped or 0) }
        local pets = {}
        for _, pet in ipairs(state.Pets or {}) do
            table.insert(pets, table.concat({tostring(pet.Id), tostring(pet.Cash), tostring(pet.Boost), tostring(pet.NoSell), tostring(pet.Equipped)}, ":"))
        end
        table.sort(pets)
        table.insert(parts, table.concat(pets, ","))
        local equipped = {}
        for _, id in ipairs(state.Equipped or {}) do table.insert(equipped, tostring(id)) end
        table.sort(equipped)
        table.insert(parts, table.concat(equipped, ","))
        return table.concat(parts, "|")
    end
    connect(remotes.EggState.OnClientEvent, function(state)
        if type(state) ~= "table" then return end
        local signature = equipmentSignature(state)
        if equipRequest then
            confirmedEquipment = signature
            equipRequest = nil
        elseif confirmedEquipment ~= signature then
            confirmedEquipment = nil
        end
    end)

    connect(remotes.HerdSpawn.OnClientEvent, function(entry)
        if type(entry) == "table" and entry.Id then entries[entry.Id] = entry end
    end)
    connect(remotes.HerdKill.OnClientEvent, function(id, userId)
        entries[id] = nil
        cooldowns[id] = nil
        local automatic = id == targetId
        if automatic then targetId = nil end
        if userId == player.UserId then
            if automatic then control.catches += 1 end
            settleUntil = os.clock() + 0.5
            nextEquip = 0
        end
    end)
    local function station()
        local folder = workspace:FindFirstChild("AfkStations")
        return folder and folder:FindFirstChild(tostring(player.UserId))
    end
    local function rootPart()
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 then return nil end
        return character:FindFirstChild("HumanoidRootPart")
    end
    local function standAt(cf)
        if os.clock() - lastMove < 2 then return false end
        lastMove = os.clock()
        Travel.free()
        if not control.active then return false end
        return Travel.stand(cf)
    end
    local function stationFrame()
        local model = station()
        local cf = model and model:GetAttribute("Origin")
        return typeof(cf) == "CFrame" and cf or nil
    end
    local function stageNumber()
        local stages = workspace:FindFirstChild("Stages")
        local best = nil
        if not stages then return nil end
        for _, stage in ipairs(stages:GetChildren()) do
            local index = tonumber(stage.Name:match("^Stage(%d+)$"))
            local z = stage:GetAttribute("LaneZ")
            local selected = preferences.zone == "Best reachable" or preferences.zone == stage:GetAttribute("StageName")
            if index and selected and Reach.isOpen(stage) and type(z) == "number" and Reach.canShoot(player, z) then
                if not best or index > best then best = index end
            end
        end
        return best
    end
    local function refreshEntries(stage)
        if listingTask or os.clock() < nextList then return end
        nextList = os.clock() + 3
        listingTask = task.spawn(function()
            local ok, list = pcall(function() return remotes.HerdList:InvokeServer(stage) end)
            if control.active and ok and type(list) == "table" then
                for _, entry in ipairs(list) do if entry.Id then entries[entry.Id] = entry end end
            end
            listingTask = nil
        end)
    end
    local function bestTarget(stage)
        local best, bestCash, bestOdds
        local now = workspace:GetServerTimeNow()
        for id, entry in pairs(entries) do
            local pose = Herd.pose(entry, now)
            if not pose then
                entries[id] = nil
                cooldowns[id] = nil
            elseif entry.Stage == stage and (cooldowns[id] or 0) <= os.clock() and Reach.canShoot(player, pose.Position.Z) then
                local cash = Eggs.petCash(entry.Name)
                local odds = Herd.catchOdds(entry.Name)
                local superior = not best
                if best then
                    if preferences.priority == "Uncaught species" and knownSpecies[entry.Name] ~= knownSpecies[best.Name] then
                        superior = not knownSpecies[entry.Name]
                    elseif preferences.priority == "Rarest" then superior = odds > bestOdds or (odds == bestOdds and cash > bestCash)
                    else superior = cash > bestCash or (cash == bestCash and odds > bestOdds) end
                end
                if cash >= preferences.minimumIncome and superior then best, bestCash, bestOdds = entry, cash, odds end
            end
        end
        return best, bestCash, bestOdds
    end
    control.bestTarget = bestTarget
    local function bestGun()
        local owned = GunShop.owned(player)
        local best
        for id in pairs(owned) do
            local gun = GunShop.ById[id]
            if gun and (not best or gun.Price > best.Price) then best = gun end
        end
        return best
    end


    local function equipmentReady()
        local state = Inventory.state
        local worst
        for _, pet in ipairs(state.Pets or {}) do
            if pet.Animal and not pet.NoSell and not pet.Boost and not pet.Equipped
                and not table.find(state.Equipped or {}, pet.Id) then
                local cash = pet.Cash or Eggs.petCash(pet.Animal)
                if not worst or cash < (worst.Cash or Eggs.petCash(worst.Animal)) then worst = pet end
            end
        end
        local ready = #(state.Pets or {}) == 0 or confirmedEquipment == equipmentSignature(state)
        return ready, worst
    end

    local function equipBest()
        if os.clock() < nextEquip then return end

        nextEquip = os.clock() + (preferences.autoSell and 1 or 4)
        if equipRequest and os.clock() - equipRequest > 3 then equipRequest = nil end
        if preferences.autoEquip or preferences.autoSell then
            if not equipmentReady() and not equipRequest then
                equipRequest = os.clock()
                Inventory.send("EquipBest")
            end
        end
        if preferences.autoEquipGun then
            local gun = bestGun()
            if gun and player:GetAttribute("GunId") ~= gun.Id then
                remotes.GunShopEquip:FireServer(gun.Id)
            end
        end
    end

    local function sellUnequipped()
        if pendingSale then
            local found = false
            for _, pet in ipairs(Inventory.state.Pets or {}) do if pet.Id == pendingSale.id then found = true; break end end
            if not found then
                control.sold += 1
                pendingSale = nil
                nextSale = os.clock() + 0.8
            elseif os.clock() < pendingSale.deadline then
                control.status = "Waiting for sale confirmation"
                return true
            else
                pendingSale = nil
                nextSale = os.clock() + 10
                control.status = "Sale was not confirmed"
                return true
            end
        end
        if not preferences.autoSell or os.clock() < nextSale then return false end
        local ready, worst = equipmentReady()
        if not ready then return false end
        if not worst then return false end
        if worst.NoSell or worst.Boost or worst.Equipped or table.find(Inventory.state.Equipped or {}, worst.Id) then return false end
        pendingSale = { id = worst.Id, deadline = os.clock() + 3 }
        gui:SetAttribute("LastSaleId", worst.Id)
        Inventory.send("Sell", worst.Id)
        control.status = "Selling unequipped " .. tostring(worst.Animal)
        return true
    end

    local function upgradeCandidate(kind)
        local money = math.max((player:GetAttribute("Money") or 0) - preferences.reserve, 0)
        if kind == "Dummy" and preferences.autoBuyDummy then
            local level = player:GetAttribute("AfkTargetLevel") or 0
            local nextLevel = Afk.Levels[level + 1]
            if nextLevel and nextLevel.Price <= money then return { kind = kind, price = nextLevel.Price, before = level, cf = stationFrame(), remote = remotes.AfkUpgrade } end
        elseif kind == "Slots" and preferences.autoBuySlots then
            local level = player:GetAttribute("FarmLevel") or 1
            local price = Farm.Prices[level + 1]
            local plot = Farm.plotOf(player.UserId)
            local area = plot and plot:GetAttribute("Area")
            if price and price <= money and typeof(area) == "CFrame" then return { kind = kind, price = price, before = level, cf = area, remote = remotes.FarmUpgrade } end
        elseif kind == "Gun" and preferences.autoBuyGun then
            local owned = GunShop.owned(player)
            local bestOwned = bestGun()
            local best
            for _, gun in pairs(GunShop.ById) do
                if not owned[gun.Id] and gun.Price <= money and (not bestOwned or gun.Price > bestOwned.Price) and (not best or gun.Price > best.Price) then best = gun end
            end
            local pads = collection:GetTagged("GunShopPad")
            local pad = pads[1]
            if best and pad and pad:IsA("BasePart") then return { kind = kind, price = best.Price, id = best.Id, cf = pad.CFrame, remote = remotes.GunShopBuy } end
        end
        return nil
    end
    local function purchase()
        local now = os.clock()
        if pending then
            local done = pending.kind == "Gun" and GunShop.owned(player)[pending.id]
                or pending.kind == "Dummy" and (player:GetAttribute("AfkTargetLevel") or 0) > pending.before
                or pending.kind == "Slots" and (player:GetAttribute("FarmLevel") or 1) > pending.before
            if done then
                control.purchases += 1
                pending = nil
                nextEquip = 0
            elseif now < pending.untilTime then
                control.status = "Waiting for purchase confirmation"
                return true
            else
                control.status = "Purchase was not confirmed"
                pending = nil
                nextPurchase = now + 10
            end
        end
        if now < nextPurchase or Cutscene.isPlaying() or ScreenFade.isBlack() or (Takeover.active() and not player:GetAttribute("AfkTraining") and not Scope.isActive()) or now < settleUntil or targetId then return false end
        nextPurchase = now + 3
        local order = preferences.upgradeOrder == "Gun first" and {"Gun", "Dummy", "Slots"}
            or preferences.upgradeOrder == "Slots first" and {"Slots", "Dummy", "Gun"} or {"Dummy", "Gun", "Slots"}
        for _, kind in ipairs(order) do
            local candidate = upgradeCandidate(kind)
            if candidate and candidate.cf then
                if not standAt(candidate.cf) then return false end
                task.wait(0.25)
                if not control.active then return true end
                candidate.untilTime = os.clock() + 3
                pending = candidate
                if candidate.id then candidate.remote:FireServer(candidate.id) else candidate.remote:FireServer() end
                control.status = "Buying " .. kind .. " with cash"
                return true
            end
        end
        return false
    end
    local function train()
        if Scope.isActive() then Scope.exit() end
        if not player:GetAttribute("AfkTraining") then
            local cf = stationFrame()
            if not cf then control.status = "Waiting for your training station"; return end
            if standAt(cf) then ownedTraining = true end
            control.status = "Entering training"
            return
        end
        control.status = "Training on " .. tostring((Afk.Levels[player:GetAttribute("AfkTargetLevel") or 1] or {}).Name or "dummy")
    end
    local function enterShootingLine()
        if player:GetAttribute("AfkTraining") then
            remotes.AfkLeave:FireServer()
            control.status = "Leaving training"
            task.wait(0.5)
            return
        end

        if not Scope.isActive() then
            if os.clock() < entryWaitUntil then control.status = "Waiting for normal scope entry"; return end
            local part = collection:GetTagged("ScopeZone")[1]
            if not part or not part:IsA("BasePart") then control.status = "Waiting for shooting line"; return end
            local facing = part:GetAttribute("ScopeFacing")
            if typeof(facing) ~= "Vector3" then facing = part.CFrame.LookVector end
            facing = Vector3.new(facing.X, 0, facing.Z)
            if facing.Magnitude < 0.001 then control.status = "Waiting for shooting direction"; return end
            facing = facing.Unit
            local position = part.Position + Vector3.new(0, part.Size.Y / 2, 0)

            if player:GetAttribute("OnScopeLine") then
                if not standAt(CFrame.lookAt(position - facing * (part.Size.Z / 2 + 5), position + facing)) then return end
                task.wait(0.4)
                if not control.active then return end
                Travel.stand(CFrame.lookAt(position, position + facing))
                ownedScope = true
                entryWaitUntil = os.clock() + 5
            elseif standAt(CFrame.lookAt(position, position + facing)) then
                ownedScope = true
                entryWaitUntil = os.clock() + 5
            end
            control.status = "Entering shooting line"
            return
        end
        return true
    end
    local function trackMoth(object)
        if object:IsA("BasePart") and object.Name == "FrostFlyerHit" and type(object:GetAttribute("FlyerId")) == "number" then
            mothTargets[object] = true
        end
    end
    for _, object in ipairs(collection:GetTagged("ShotTarget")) do trackMoth(object) end
    connect(collection:GetInstanceAddedSignal("ShotTarget"), trackMoth)
    connect(collection:GetInstanceRemovedSignal("ShotTarget"), function(object)
        mothTargets[object], mothCooldowns[object] = nil, nil
    end)
    connect(storage:GetAttributeChangedSignal("FrostWeatherPlan"), function() mothCapped = false end)
    local mothCaught = remotes:FindFirstChild("FrostFlyerCaught")
    if mothCaught and mothCaught:IsA("RemoteEvent") then
        connect(mothCaught.OnClientEvent, function(result)
            if not control.active or type(result) ~= "table" or type(result.id) ~= "number" then return end
            local sentAt = mothPending[result.id]
            local claimed = sentAt ~= nil and os.clock() - sentAt < 10
            mothPending[result.id] = nil
            if claimed then
                control.mothCatches += 1
                control.mothShards += math.max(0, tonumber(result.amount) or 0)
            end
            if result.capped == true then mothCapped = true end
        end)
    end
    local function shootMoths()
        if not preferences.autoIceMoths then control.mothStatus = "Off"; return false end
        if mothCapped then control.mothStatus = "Blizzard shard cap reached"; return false end
        local camera = workspace.CurrentCamera
        local target, distance, targetReady
        local now = os.clock()
        for id, at in pairs(mothPending) do if now - at >= 10 then mothPending[id] = nil end end
        for object in pairs(mothTargets) do
            if object.Parent and object:IsDescendantOf(workspace) and object.CanQuery and Reach.canShoot(player, object.Position.Z) then
                local d = camera and (object.Position - camera.CFrame.Position).Magnitude or 0
                local ready = now >= (mothCooldowns[object] or 0)
                if not target or (ready and not targetReady) or (ready == targetReady and d < distance) then
                    target, distance, targetReady = object, d, ready
                end
            end
        end
        if not target then control.mothStatus = "Waiting for reachable ice moths"; return false end
        control.mothStatus = "Tracking ice moths"
        if not enterShootingLine() then return true end
        if Scope.inScene() then control.mothStatus = "Waiting for catch scene"; return true end
        if now < nextShot or now < (mothCooldowns[target] or 0) then return true end
        if not resolveShotCallbacks() then control.mothStatus = "Native firing callback unavailable"; return true end
        camera = workspace.CurrentCamera
        if not camera or (target.Position - camera.CFrame.Position).Magnitude < .01 then return true end
        local original = camera.CFrame
        local aimed = CFrame.lookAt(original.Position, target.Position)
        camera.CFrame = aimed
        local ok, fired = pcall(function()
            local hit, point = gameTargetUnder(camera)
            local animal, animalPoint = gameAim(camera)
            if hit ~= target or not point or not Reach.canShoot(player, point.Z) then return false end
            if animal and animalPoint and (animalPoint-original.Position).Magnitude < (point-original.Position).Magnitude then return false end
            mothPending[target:GetAttribute("FlyerId")] = now
            gameFire()
            return true
        end)
        if camera.CFrame == aimed then camera.CFrame = original end
        if not ok or not fired then
            mothCooldowns[target] = now + .5
            control.mothStatus = ok and "Waiting for a clear moth shot" or "Moth shot interrupted; retrying"
            return true
        end
        control.mothShots += 1
        control.mothStatus = "Shooting ice moths"
        control.status = control.mothStatus
        nextShot = now + math.max(.35, tonumber(target:GetAttribute("ShotGap")) or (Herd.ShotCooldown + .05))
        mothCooldowns[target] = now + .8
        return true
    end
    local function snipe()
        if not enterShootingLine() then return end
        local stage = stageNumber()
        local capacity = Eggs.MaxPets or Eggs.BagHolds
        if type(capacity) == "number" and #Inventory.state.Pets >= capacity then control.status = "Animal inventory is full"; return end
        if not stage then control.status = "Selected zone is out of range"; return end
        control.zone = stage
        refreshEntries(stage)
        if Cutscene.isPlaying() then control.status = "Catch animation"; return end
        if os.clock() < manualUntil then control.status = "Manual shooting"; return end
        if targetId and os.clock() < targetUntil then control.status = "Waiting for catch result"; return end
        targetId = nil
        local target, cash = bestTarget(stage)
        if not target then control.status = "Waiting for a suitable animal"; return end
        control.target, control.targetIncome = target.Name, cash
        control.status = "Target " .. target.Name .. " / base $" .. tostring(cash) .. "/s"
        if os.clock() < nextShot then return end
        local pose = Herd.pose(target, workspace:GetServerTimeNow())
        if not pose then return end

        if not resolveShotCallbacks() then control.status = "Auto snipe needs native callback access"; return end
        local view = workspace:FindFirstChild("HerdView")
        local model
        for _, candidate in ipairs(view and view:GetChildren() or {}) do
            if candidate:IsA("Model") and candidate:GetAttribute("HerdId") == target.Id then model = candidate; break end
        end
        if not model then control.status = "Waiting for target model"; return end
        local hitbox = model:FindFirstChild("Hitbox")
        local point = hitbox and hitbox:IsA("BasePart") and hitbox.Position or model:GetPivot().Position
        local camera = workspace.CurrentCamera
        if not camera or (point - camera.CFrame.Position).Magnitude < 0.01 then return end
        local original = camera.CFrame
        local aimed = CFrame.lookAt(original.Position, point)
        camera.CFrame = aimed
        local ok, accepted = pcall(function()
            local aimedModel = gameAim(camera)
            if aimedModel and aimedModel:GetAttribute("HerdId") == target.Id then gameFire(); return true end
            return false
        end)
        if camera.CFrame == aimed then camera.CFrame = original end
        if not ok then error(accepted) end
        if not accepted then
            cooldowns[target.Id] = os.clock() + 1
            control.status = "Waiting for a clear shot"
            return
        end
        settleUntil = os.clock() + 1
        control.shots += 1
        nextShot = os.clock() + math.max(preferences.shotInterval, Herd.ShotCooldown + 0.05)
        cooldowns[target.Id] = os.clock() + 8
        targetId, targetUntil = target.Id, os.clock() + 5
    end

    local function clickBoost()
        local trainingGui = playerGui:FindFirstChild("AfkStation")
        local tap = trainingGui and trainingGui:FindFirstChild("Tap")
        local button = tap and tap:FindFirstChild("Button")
        if not trainingGui or not trainingGui.Enabled or not button or not button:IsA("GuiButton") or not button.Visible or not button.Active then return end
        nextBoost = os.clock() + 0.5
        -- Real can wrap signal callbacks. The named native closure still carries
        -- the current button through its finish callback, so reject expired taps.
        if type(filtergc) == "function" and type(debug.getupvalues) == "function" then
            for _, callback in ipairs(filtergc("function", {Name = "tapped"}, false)) do
                if getfenv(callback).script == client:FindFirstChild("AfkStation") then
                    local current = false
                    for _, value in pairs(debug.getupvalues(callback)) do
                        if type(value) == "function" and debug.info(value, "n") == "finish" then
                            for _, object in pairs(debug.getupvalues(value)) do
                                if object == button then current = true end
                            end
                        end
                    end
                    if current then
                        callback()
                        control.boosts += 1
                        nextBoost = os.clock() + Afk.Boost.Cooldown + 0.1
                        return
                    end
                end
            end
        end
        if type(getconnections) ~= "function" then
            control.status = "Auto boost requires button callback access"
            return
        end
        for _, connection in ipairs(getconnections(button.Activated)) do
            local callback = connection.Function
            if type(callback) == "function" then
                local ok, environment = pcall(getfenv, callback)
                if ok and environment.script == client:FindFirstChild("AfkStation") then
                    callback()
                    control.boosts += 1
                    nextBoost = os.clock() + Afk.Boost.Cooldown + 0.1
                    return
                end
            end
        end
    end
    local promptCallbacks, nextPromptResolve = nil, 0
    local catchStarted, lastCatchProgress = nil, 0
    local function fastCatch()
        if not preferences.fastCatches or (not preferences.autoSnipe and not preferences.autoTrain) or os.clock() < nextContinue then return end
        nextContinue = os.clock() + 0.8
        -- Resolve the game's live input closures from its named prompt builders.
        -- Real can expose signal callbacks as opaque wrappers, so use their prototypes.
        if type(filtergc) == "function" and type(debug.getprotos) == "function"
            and type(debug.getconstants) == "function" and type(debug.getupvalues) == "function" then
            local ok, handled = pcall(function()
                if os.clock() >= nextPromptResolve then
                    nextPromptResolve = os.clock() + 3
                    local found = {}
                    for _, name in ipairs({"clickToContinue", "offerSkip"}) do
                        for _, builder in ipairs(filtergc("function", {Name = name}, false)) do
                            if getfenv(builder).script == client:FindFirstChild("ShotCutscene") then
                                for _, proto in ipairs(debug.getprotos(builder)) do
                                    local constants = debug.getconstants(proto)
                                    if table.find(constants, "KeyCode") and table.find(constants, "MouseButton1") then
                                        table.insert(found, {line = debug.info(proto, "l"), skip = name == "offerSkip"})
                                    end
                                end
                            end
                        end
                    end
                    promptCallbacks = #found > 0 and found or nil
                end
                local accepted = false
                for _, descriptor in ipairs(promptCallbacks or {}) do
                    for _, callback in ipairs(filtergc("function", {StartLine = descriptor.line}, false)) do
                        if getfenv(callback).script == client:FindFirstChild("ShotCutscene") then
                            local before = debug.getupvalues(callback)
                            local live, prompt, flag = false, nil, nil
                            for index, value in pairs(before) do
                                if descriptor.skip then
                                    if type(value) == "table" and typeof(value.prompt) == "Instance"
                                        and value.prompt.Parent and not value.cover then
                                        live, prompt = true, value
                                    end
                                elseif value == false then
                                    -- Finished continue listeners retain true and must not
                                    -- suppress a fresh lookup or native input fallback.
                                    live, flag = true, index
                                end
                            end
                            if live then
                                local called = pcall(callback, {KeyCode = Enum.KeyCode.Space, UserInputType = Enum.UserInputType.Keyboard}, false)
                                local progressed = called and (descriptor.skip and prompt and prompt.cover ~= nil
                                    or not descriptor.skip and flag ~= nil and debug.getupvalues(callback)[flag] == true)
                                if progressed then control.skipState = descriptor.skip and "Skip requested" or "Continue requested" end
                                accepted = progressed or accepted
                            end
                        end
                    end
                end
                return accepted
            end)
            if ok and handled then
                control.continues = (control.continues or 0) + 1
                lastCatchProgress = os.clock()
                -- A state change is useful evidence, but only the game ending the
                -- scene confirms completion. Keep a focused-key watchdog active.
                if not catchStarted or os.clock() - catchStarted < 6 then return end
            end
        end
        if type(keypress) ~= "function" or type(keyrelease) ~= "function" then return end
        if type(isrbxactive) == "function" and not isrbxactive() then return end
        if UserInputService:GetFocusedTextBox() then return end
        if not Cutscene.isPlaying() then return end
        keypress(32)
        control.skipState = "Retrying native continue input"
        control.skipFallbacks = (control.skipFallbacks or 0) + 1
        spaceHeld = true
        task.wait(0.04)
        keyrelease(32)
        spaceHeld = false
    end
    local lighting = game:GetService("Lighting")
    local reduced, renderingOff = false, false
    local changed, effectQueue, effectIndex = {}, {}, 1
    local function restoreEffects()
        for object, properties in pairs(changed) do
            for property, saved in pairs(properties) do
                pcall(function()
                    if object[property] == saved.applied then object[property] = saved.original end
                end)
            end
        end
        table.clear(changed)
        effectQueue, effectIndex = {}, 1
    end
    local function reduceProperty(object, property, value)
        local ok, original = pcall(function() return object[property] end)
        if not ok or original == value then return end
        if pcall(function() object[property] = value end) then
            changed[object] = changed[object] or {}
            changed[object][property] = {original = original, applied = value}
        end
    end
    local function reduceObject(object)
        if object:IsA("ParticleEmitter") or object:IsA("Trail") or object:IsA("Beam") or object:IsA("PostEffect") then
            reduceProperty(object, "Enabled", false)
        elseif object:IsA("BasePart") then reduceProperty(object, "CastShadow", false) end
    end
    local function queueEffect(object)
        if reduced then reduceObject(object) end
    end
    connect(workspace.DescendantAdded, queueEffect)
    connect(lighting.DescendantAdded, queueEffect)
    connect(workspace.DescendantRemoving, function(object) changed[object] = nil end)
    connect(lighting.DescendantRemoving, function(object) changed[object] = nil end)
    local function performanceStep()
        if preferences.fpsBoost ~= reduced then
            reduced = preferences.fpsBoost
            if reduced then
                reduceProperty(lighting, "GlobalShadows", false)
                effectQueue = workspace:GetDescendants()
                for _, object in ipairs(lighting:GetDescendants()) do table.insert(effectQueue, object) end
                effectIndex = 1
            else restoreEffects() end
        end
        if reduced then
            for _ = 1, 500 do
                local object = effectQueue[effectIndex]
                if not object then break end
                effectQueue[effectIndex] = false
                effectIndex += 1
                if object.Parent then reduceObject(object) end
            end
            if effectIndex > #effectQueue then effectQueue, effectIndex = {}, 1 end
        end
        if preferences.disable3D ~= renderingOff then
            local ok = pcall(function() RunService:Set3dRenderingEnabled(not preferences.disable3D) end)
            if ok then renderingOff = preferences.disable3D
            else preferences.disable3D = false end
        end
        gui:SetAttribute("FPSBoost", reduced)
        gui:SetAttribute("RenderingDisabled", renderingOff)
    end
    local function step()
        performanceStep()
        if not player:GetAttribute("DataLoaded") or not rootPart() then control.status = "Waiting for character and data"; return end
        if player:GetAttribute("AfkTraining") and preferences.autoBoost and os.clock() >= nextBoost then
            clickBoost()
        end

        if Cutscene.isPlaying() then
            if not catchStarted then
                catchStarted = os.clock(); lastCatchProgress = os.clock()
                control.skipState = "Waiting for skip or continue prompt"
            end
            fastCatch()
        else catchStarted = nil end
        if os.clock() < manualUntil and Scope.isActive() then control.status = "Manual shooting"; return end
        if Cutscene.isPlaying() or ScreenFade.isBlack() or (Takeover.active() and not player:GetAttribute("AfkTraining") and not Scope.isActive()) or os.clock() < settleUntil then
            control.status = Cutscene.isPlaying() and (control.skipState or "Catch animation") or "Waiting for the game to return control"
            return
        end
        local huntingMoths = shootMoths()
        if huntingMoths then mothMode = true; return end
        if mothMode then
            mothMode = false
            if not preferences.autoSnipe and Scope.isActive() and ownedScope then Scope.exit(); ownedScope = false end
        end
        equipBest()
        claimRewards()
        if sellUnequipped() then return end
        if purchase() then return end
        if preferences.autoTrain and preferences.autoSnipe then
            local seconds = phase == "Train" and preferences.trainSeconds or preferences.snipeSeconds
            local ready = phase == "Train" and player:GetAttribute("AfkTraining") or phase == "Snipe" and Scope.isActive()
            if not phaseStarted and ready then phaseStarted = true; phaseAt = os.clock() end
            if phaseStarted and os.clock() - phaseAt >= seconds then
                phase = phase == "Train" and "Snipe" or "Train"
                phaseStarted = false
            end
        elseif preferences.autoSnipe then phase = "Snipe"; phaseStarted = false
        elseif preferences.autoTrain then phase = "Train"; phaseStarted = false
        else
            control.status = "Ready"
            ownedScope = false
            if ownedTraining and player:GetAttribute("AfkTraining") then remotes.AfkLeave:FireServer(); ownedTraining = false end
            return
        end
        if phase == "Train" then train() else snipe() end
    end
    function control.cleanup()
        if not control.active then return end
        control.active = false
        if renderingOff then pcall(function() RunService:Set3dRenderingEnabled(true) end) end
        restoreEffects()
        if spaceHeld and type(keyrelease) == "function" then pcall(keyrelease, 32); spaceHeld = false end
        for _, connection in ipairs(connections) do connection:Disconnect() end
        if worker and coroutine.status(worker) ~= "dead" then task.cancel(worker) end
        if listingTask and coroutine.status(listingTask) ~= "dead" then task.cancel(listingTask) end
        ownedScope = false
        if ownedTraining and player:GetAttribute("AfkTraining") then pcall(function() remotes.AfkLeave:FireServer() end) end
        gui:Destroy()
    end
    local cleanupButton = Instance.new("BindableFunction")
    cleanupButton.Name = "Cleanup connected tools"
    cleanupButton.OnInvoke = control.cleanup
    cleanupButton.Parent = gui
    local liveState = hubExecutionState
    if liveState and type(liveState.onCleanup) == "function" then liveState.onCleanup(control.cleanup) end
    worker = task.spawn(function()
        while control.active do
            local ok, message = pcall(step)
            if not ok then
                control.status = "Retrying / " .. tostring(message)
                warn("ZeroH Animal Sniper: " .. tostring(message))
                task.wait(3)
            end
            if control.active then
                gui:SetAttribute("AutoTrain", preferences.autoTrain)
                gui:SetAttribute("Phase", phase)
                gui:SetAttribute("AutoSnipe", preferences.autoSnipe)
                gui:SetAttribute("AutoIceMoths", preferences.autoIceMoths)
                gui:SetAttribute("MothStatus", control.mothStatus)
                gui:SetAttribute("MothShots", control.mothShots)
                gui:SetAttribute("MothCatches", control.mothCatches)
                gui:SetAttribute("MothShards", control.mothShards)
                gui:SetAttribute("FastCatches", preferences.fastCatches)
                gui:SetAttribute("Continues", control.continues or 0)
                gui:SetAttribute("SkipFallbacks", control.skipFallbacks or 0)
                gui:SetAttribute("CatchSeconds", catchStarted and os.clock() - catchStarted or 0)
                gui:SetAttribute("SkipIdleSeconds", catchStarted and os.clock() - lastCatchProgress or 0)
                gui:SetAttribute("SkipState", control.skipState or "")
                gui:SetAttribute("Status", control.status)
                gui:SetAttribute("Shots", control.shots)
                gui:SetAttribute("Catches", control.catches)
                gui:SetAttribute("Boosts", control.boosts)
                gui:SetAttribute("Purchases", control.purchases)
                gui:SetAttribute("Sold", control.sold)
                local minutes = math.max((os.clock() - sessionAt) / 60, 1 / 60)
                local gained = math.max((player:GetAttribute("ScopePoints") or pointsAt) - pointsAt, 0)
                gui:SetAttribute("Rewards", control.rewards or 0)
                gui:SetAttribute("SessionPoints", gained)
                gui:SetAttribute("CatchesPerMinute", control.catches / minutes)
                gui:SetAttribute("Target", control.target or "")
                gui:SetAttribute("TargetPriority", preferences.priority)
                hud.Text = preferences.sessionStats and string.format("%s\n%d catches / %d sold / +%d points / %.1f catches per minute", control.status, control.catches, control.sold, gained, control.catches / minutes) or control.status
                hud.Visible = preferences.showHUD
            end
            task.wait(mothMode and .05 or .2)
        end
    end)
    return control
end
-- END ANIMAL SNIPER CONTROLLER

-- BEGIN SOCCER CONTROLLER
scriptLaunchers[10770730129] = function(preferences)
local chooseDefense = (function()
-- Pure decision policy shared by the live controller and standalone tests.
return function(state)
    if not state.playing or not state.grounded or state.busy then return nil,"Waiting for control" end
    if not state.opponentHasBall or state.unsafeOwnGoal then return nil,"No safe opponent challenge" end
    if state.ballHeight>state.maxHeight then return nil,"Ball above tackling reach" end
    if state.pokeEnabled and state.pokeReady and state.pokeDistance<=state.pokeRange
        and state.facingDot>=(state.minimumPokeDot or .42)
        and type(state.nativePokeDistance)=="number"and state.nativePokeDistance<=state.nativePokeRange
        and state.nativePokeDot>=state.minimumPokeDot
        and state.escapePokeDistance<=state.pokeRange then return "poke","Native target and contact window are reachable" end
    if not state.slideEnabled or not state.slideReady then return nil,"Waiting for an opening" end
    if state.speed<9 or state.distance<3 or state.distance>12 then return nil,"Slide range or speed unsuitable" end
    if state.slideDot<.93 or state.lateralError>2.4 then return nil,"Slide would miss the ball" end
    if state.fromBehind or state.teammateInLane then return nil,"Unsafe tackle line" end
    if state.interceptDistance>3 then return nil,"Ball is leaving the slide path" end
    return "slide","Aligned interception with a clear lane"
end

end)()
local SoccerAutomationPolicy = (function()
-- Pure decisions shared by the runtime and standalone acceptance tests.
local Policy={}
-- Evaluate the contact in the player's moving frame, not the current root pose.
function Policy.pokeContact(state)
    local x=state.x+(state.ballX-state.playerX)*state.time
    local z=state.z+(state.ballZ-state.playerZ)*state.time
    local distance=math.sqrt(x*x+z*z)
    return distance,distance>.01 and (x*state.forwardX+z*state.forwardZ)/distance or 1
end
function Policy.escapeClearance(bodyDistance,ballDistance,height,maxHeight)
    -- A body dodge is no escape if the ball stays at the defender's feet.
    if height>maxHeight then return bodyDistance end
    return math.min(bodyDistance,ballDistance)
end
function Policy.canRejoin(state)
    if not state.known then return false,"Team availability is not ready; staying in the match" end
    if state.capacity~=nil and state.count>=state.capacity then
        return false,state.capacity==0 and "Teams are locked; staying in the match" or "Your team is full; staying in the match"
    end
    if state.keeper and (not state.keeperJoin or (state.keeperTaken and not state.alreadyKeeper)) then
        return false,"Your team's goalkeeper slot is unavailable"
    end
    local afterLeave=state.count-(state.inMatch and 1 or 0)
    if not state.keeper and state.even and afterLeave-state.otherCount>=state.gap then
        return false,"Team balance would block your return; staying in the match"
    end
    return true
end
function Policy.dribbleThreat(state)
    local horizon=state.poking and .55 or state.sliding and .8 or .9
    local maxMiss=state.sliding and 3.8 or 6.5
    -- Fast opposing runs close much farther than a fixed nearby radius during
    -- one native skill. Keep the prediction time bounded instead of reacting
    -- only after both escape lanes have collapsed.
    local range=state.poking and 16 or math.clamp(state.closing*(horizon+.1),16,36)
    local attacking=state.sliding or state.poking or state.closing>4
    return attacking and state.distance<range and(state.closing>1 or state.poking)
        and state.time<=horizon and state.miss<maxMiss,horizon,maxMiss
end
function Policy.dribble(state)
    if not state.ownsBall or not state.ready or state.busy or state.cooling then return nil,"Waiting for control" end
    if not state.threat or state.time>math.min(state.horizon or .7,.9)
        or state.miss>(state.maxMiss or 3.8)then return nil,"No approaching tackle" end
    if state.left<3 and state.right<3 then return nil,"No clear escape lane" end
    local side=state.left>state.right and "Left" or "Right"
    return {kind="Flick",dir=side},state.sliding and "Evading an incoming slide" or "Moving away from pressure"
end
function Policy.keeper(state)
    if not state.ready or state.manual or state.busy or state.ownsBall then return nil,"Waiting for control" end
    if not state.threat or state.time<=0 or state.time>1.6 then return nil,"Covering the shooting angle" end
    if state.time>state.lead then return nil,"Tracking the incoming shot" end
    if math.abs(state.lateral)<1.5 and state.height>6.5 then return "Jump","High central shot" end
    if state.height<2.8 then
        return math.abs(state.lateral)<2.2 and "Smother" or "Low","Low shot interception"
    end
    return state.height>6.5 and "High" or "Mid","Timed dive toward the predicted ball"
end
function Policy.smother(state)
    return state.ready and state.opponent and state.distance<=6.5 and state.height<3 and not state.cooling
end
function Policy.trick(state)
    return state.enabled and state.ready and state.inRange and state.freeBall and not state.busy
        and not state.repeated and state.nearBall and state.predictedGoal and state.contactTime>=.08
        and state.contactTime<=.8
end
return Policy

end)()
local ShotGeometry = (function()
-- Pure geometry: swept ball clearance against the two front posts and crossbar.
local Geometry={}
function Geometry.tight(goal,from)
    local depth=(goal.x-from.X)*goal.out
    local lateral=math.abs(from.Z-goal.z)
    return depth>=0 and depth<=100 and lateral>=goal.halfWidth*.9 and (depth<=28 or lateral>=depth*.9)
end
function Geometry.segmentDistance(a,b,c,d)
    local ux,uy,uz=b.X-a.X,b.Y-a.Y,b.Z-a.Z
    local vx,vy,vz=d.X-c.X,d.Y-c.Y,d.Z-c.Z
    local wx,wy,wz=a.X-c.X,a.Y-c.Y,a.Z-c.Z
    local aa=ux*ux+uy*uy+uz*uz
    local bb=ux*vx+uy*vy+uz*vz
    local cc=vx*vx+vy*vy+vz*vz
    local dd=ux*wx+uy*wy+uz*wz
    local ee=vx*wx+vy*wy+vz*wz
    local s,t=0,0
    if aa<1e-9 and cc<1e-9 then return math.sqrt(wx*wx+wy*wy+wz*wz)end
    if aa<1e-9 then t=math.clamp(ee/cc,0,1)
    elseif cc<1e-9 then s=math.clamp(-dd/aa,0,1)
    else
        local denominator=aa*cc-bb*bb
        s=denominator>1e-9 and math.clamp((bb*ee-cc*dd)/denominator,0,1)or 0
        t=(bb*s+ee)/cc
        if t<0 then t=0;s=math.clamp(-dd/aa,0,1)
        elseif t>1 then t=1;s=math.clamp((bb-dd)/aa,0,1)end
    end
    local x,y,z=wx+ux*s-vx*t,wy+uy*s-vy*t,wz+uz*s-vz*t
    return math.sqrt(x*x+y*y+z*z)
end
function Geometry.frameMargin(a,b,goal,ballRadius)
    local post=(goal.top-goal.ground)/40.8
    local low=goal.ground
    local high=goal.top+post
    local z1,z2=goal.z-goal.halfWidth-post,goal.z+goal.halfWidth+post
    local leftLow={X=goal.x,Y=low,Z=z1}
    local leftHigh={X=goal.x,Y=high,Z=z1}
    local rightLow={X=goal.x,Y=low,Z=z2}
    local rightHigh={X=goal.x,Y=high,Z=z2}
    return math.min(Geometry.segmentDistance(a,b,leftLow,leftHigh),Geometry.segmentDistance(a,b,rightLow,rightHigh),
        Geometry.segmentDistance(a,b,leftHigh,rightHigh))-ballRadius-post
end
return Geometry

end)()
local LegitPolicy = (function()
-- Stable per-shot variation, constrained to predicted scoring paths near the cursor.
-- The selector never performs physics work or randomizes a held shot.
local Policy={}
local Director={};Director.__index=Director
local function clamp(x,a,b)return math.clamp(x,a,b)end
function Policy.direction(left,right,inverted)
    if left==right then return nil end
    if inverted then left,right=right,left end
    return left and "Left"or "Right"
end
function Policy.matchesDirection(direction,curve)
    if not direction then return true end
    if type(curve)~="number"or curve~=curve then return false end
    return direction=="Left"and curve>=0 or direction=="Right"and curve<=0
end
function Policy.directedCurves(curves,direction,strength,quick)
    if not direction then return curves end
    strength=math.clamp(strength,0,70)
    if strength==0 then return {0}end
    local sign=direction=="Left"and 1 or -1
    if quick then return {sign*strength}end
    return {sign*strength,sign*strength*.65,sign*strength*.35}
end
function Policy.new(draw)return setmetatable({draw=draw,serial=0},Director)end
function Director:clear()self.profile=nil;self.serial+=1 end
function Director:context(side,height,distance)
    if not self.profile then
        self.serial+=1
        self.profile={id=self.serial,curve=self.draw(),sign=self.draw()<.5 and -1 or 1,
            side=(self.draw()-.5)*.18,height=self.draw(),noise=self.draw(),locked=false}
    end
    local p=self.profile
    side=clamp(math.floor(clamp(side,-1,1)*8+.5)/8,-1,1)
    height=clamp(math.floor(clamp(height,.3,.86)*10+.5)/10,.3,.86)
    -- Most profiles prefer a bend, but a safer straight path always remains eligible.
    local curve=p.curve<.06 and 0 or p.sign*(p.curve<.2 and .65 or 1)
    distance=distance or 100
    local sample=p.height<.3 and(.3+p.height/.3*.14)
        or p.height<.8 and(.44+(p.height-.3)/.5*.23)or(.67+(p.height-.8)/.2*.17)
    local floor=distance>=75 and .4 or .3
    local varied=clamp(sample*.75+height*.25,floor,.84)
    local band=distance<=65 and "C"or distance<75 and "M"or "L"
    return {key=string.format("%d:%.3f:%.3f:%s",p.id,side,height,band),profile=p.id,distance=distance,
        mouseSide=side,mouseHeight=height,side=clamp(side+p.side,-1,1),
        height=varied,curve=curve,noise=p.noise,previous=self.previous}
end
function Director:begin()
    if self.profile and self.profile.locked then self:clear()end
    if self.profile then self.profile.locked=true end
end
function Director:lock()if self.profile then self.profile.locked=true end end
function Director:finish(plan,assisted)
    if not self.profile or not(self.profile.locked or assisted)then return false end
    if plan then self.previous={side=plan.side,height=plan.height,curve=plan.curve}end
    self:clear();return true
end
function Policy.points(context,longRange,quick)
    local points={}
    local function add(side,height)
        side=clamp(side,-1,1);height=clamp(height,longRange and .4 or .3,.86)
        for _,p in ipairs(points)do if math.abs(p.side-side)<.015 and math.abs(p.height-height)<.015 then return end end
        points[#points+1]={side=side,height=height}
    end
    add(context.side,context.height)
    add(context.mouseSide,context.mouseHeight)
    add(-1,.86);add(1,.86)
    add(context.mouseSide,.56)
    if not quick then
        add(context.side-.2,context.height);add(context.side+.2,context.height)
        add(context.side,context.height-.16);add(context.side,context.height+.16)
        for _,height in ipairs(longRange and {.4,.58,.76}or {.32,.5,.7})do
            for _,side in ipairs({context.mouseSide,-1,1,0})do add(side,height)end
        end
    end
    return points
end
function Policy.choose(candidates,context,longRange,strength)
    local airborne,best={},nil
    for _,c in ipairs(candidates)do
        if c.airborne and(c.rollingTime or 0)<=.001 then
            airborne[#airborne+1]=c
            if not best or c.score>best.score then best=c end
        end
    end
    if not best then return nil end
    local keeperThreat=false
    for _,c in ipairs(airborne)do if(c.keeperMargin or 20)<12 then keeperThreat=true;break end end
    local scoreSlack=keeperThreat and .65 or 1.2
    local bestKeeper,fastest=-math.huge,math.huge
    for _,c in ipairs(airborne)do
        if c.score>=best.score-scoreSlack then
            bestKeeper=math.max(bestKeeper,c.keeperMargin or 20);fastest=math.min(fastest,c.time)
        end
    end
    local pool,nearest={},math.huge
    local function distance(c)
        return 2*(c.side-context.mouseSide)^2+.18*(c.height-context.mouseHeight)^2
    end
    for _,c in ipairs(airborne)do
        local keeper=c.keeperMargin or 20
        local safeKeeper=bestKeeper>=0 and keeper>=math.min(6,bestKeeper)
            or bestKeeper<0 and keeper>=bestKeeper-.35
        if safeKeeper and c.score>=best.score-scoreSlack
            and c.clearance>=math.min(4,best.clearance-1)
            and c.time<=fastest+(longRange and .22 or .16)then
            pool[#pool+1]=c;nearest=math.min(nearest,distance(c))
        end
    end
    if #pool==0 then return best end
    local winner,rank
    for _,c in ipairs(pool)do
        local d=distance(c)
        if d<=nearest+.12 then
            local spin=c.curve/math.max(1,strength)
            local noise=(math.sin(context.noise*12.9898+c.side*78.233+c.height*37.719+c.curve*.11)*43758.5453)%1
            local old=context.previous
            local repeatCost=old and math.abs(old.side-c.side)<.08 and math.abs(old.height-c.height)<.08
                and math.abs(old.curve-c.curve)<5 and .24 or 0
            local bend=math.min(math.abs(c.visibleBend or 0)/3,1)
            local shape=math.abs(math.abs(spin)-math.abs(context.curve))
            local direction=spin*context.curve>0 and .06 or 0
            local value=c.score*.18-d*2-shape*1.15+bend*.7+direction
                -math.abs(c.height-context.height)*1.5+noise*.16-repeatCost
            if not winner or value>rank then winner,rank=c,value end
        end
    end
    return winner or best
end
function Policy.inZone(enabled,distance,radius)
    return enabled==true and type(distance)=="number"and distance>3 and distance<=(radius or 220)
end
return Policy

end)()
local SoccerShotCache = (function()
-- Exact deterministic shot reuse. No rounded positions, power or physics values.
local Cache={}
Cache.__index=Cache
local fields={"family","charge","foot","from","groundY","curve","straight","exact","maxLaunch","pace","errorScale"}
local aimFields={"kind","point","dir","loft","launch","rise","distance"}
local physicsFields={"gravity","airDrag","curve","bounce","friction","roll","rollDrag"}
local function key(p)
    local result={}
    for _,name in ipairs(fields)do result[#result+1]=p[name]==nil and false or p[name]end
    for _,name in ipairs(aimFields)do local v=p.aim and p.aim[name];result[#result+1]=v==nil and false or v end
    for _,name in ipairs(physicsFields)do local v=p.P and p.P[name];result[#result+1]=v==nil and false or v end
    return result
end
local function equal(a,b)
    for i=1,#a do if a[i]~=b[i]then return false end end
    return true
end
function Cache.new(clock,capacity)
    return setmetatable({clock=clock,capacity=capacity or 128,entries={},hits=0,misses=0},Cache)
end
function Cache:solve(p,original)
    if p.errorScale~=0 and not p.exact then return original(p)end
    local signature=key(p);local now=self.clock()
    for i=#self.entries,1,-1 do
        local item=self.entries[i]
        if now-item.at<=.75 and equal(signature,item.key)then
            self.hits+=1
            -- The native solver consumes four RNG draws even with zero error.
            if p.rng then for _=1,4 do p.rng:NextNumber()end end
            return table.clone(item.value)
        end
    end
    self.misses+=1
    local result=original(p)
    if result then
        self.entries[#self.entries+1]={key=signature,value=table.clone(result),at=now}
        if #self.entries>self.capacity then table.remove(self.entries,1)end
    end
    return result
end
function Cache:clear()table.clear(self.entries)end
return Cache

end)()
local SoccerShotBudget = (function()
-- Only opt-in worker coroutines yield. Native render callbacks never enter here.
local Budget={}
Budget.__index=Budget
function Budget.new(clock,pause,limit)
    return setmetatable({clock=clock,pause=pause,limit=limit or .001,
        scopes=setmetatable({},{__mode="k"}),generation=0,yields=0},Budget)
end
function Budget:enter()
    local thread=coroutine.running();local previous=self.scopes[thread]
    self.scopes[thread]={at=self.clock(),generation=self.generation};return previous
end
function Budget:leave(previous)self.scopes[coroutine.running()]=previous end
function Budget:checkpoint()
    local scope=self.scopes[coroutine.running()]
    if scope and scope.generation~=self.generation then error("Shot search reset",0)end
    if scope and self.clock()-scope.at>=self.limit then
        self.yields+=1;self.pause()
        if scope.generation~=self.generation then error("Shot search reset",0)end
        scope.at=self.clock()
    end
end
function Budget:invalidate()self.generation+=1 end
return Budget

end)()
local SoccerTrajectoryPreview = (function()
-- Pooled local-only rendering. No shot solves, simulation, raycasts or own loops.
local Preview={SEGMENTS=24}
function Preview.sample(path,duration,step,endpoint)
    if not path or not path.pos or not path.n or path.n<2 or not duration or duration<=0 then return end
    local last=math.clamp(math.ceil(duration/step)+1,2,path.n)
    local count=math.min(Preview.SEGMENTS,last-1)
    local points=table.create(count+1)
    for i=0,count-1 do
        local index=math.clamp(math.floor(i/count*duration/step)+1,1,last)
        points[i+1]=path.pos[index]
    end
    points[count+1]=endpoint or path.pos[last]
    return points
end
function Preview.new(parent,color)
    local folder=Instance.new("Folder");folder.Name="ZeroH shot trajectory";folder.Parent=parent
    local segments={}
    local function part(name)
        local p=Instance.new("Part");p.Name=name;p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false
        p.CastShadow=false;p.Material=Enum.Material.Neon;p.Color=color;p.Transparency=1;p.Parent=folder
        return p
    end
    for i=1,Preview.SEGMENTS do segments[i]=part("Arc")end
    local marker=part("Finish");marker.Shape=Enum.PartType.Ball;marker.Size=Vector3.new(.6,.6,.6)
    local api={folder=folder,draws=0,visible=false,created=Preview.SEGMENTS+2}
    local lastPoints,nextDraw,disposed=nil,0,false
    local lastDirection
    local target,rendered,settle
    local function draw(points)
        for i,p in ipairs(segments)do
            local a,b=points[i],points[i+1]
            local distance=a and b and(b-a).Magnitude or 0
            if distance>.005 then
                p.Size=Vector3.new(.12,.12,distance)
                p.CFrame=CFrame.lookAt((a+b)*.5,b);p.Transparency=.22
            else p.Transparency=1 end
        end
        marker.Position=points[#points];marker.Transparency=.1;api.draws+=1
    end
    function api.hide()
        if disposed or not api.visible then return end
        for _,p in ipairs(segments)do p.Transparency=1 end
        marker.Transparency=1;api.visible=false;api.moving=false;api.plan=nil;lastPoints=nil;target=nil;rendered=nil
    end
    function api.step(now,points,visible,direction,plan)
        if disposed then return end
        if not visible or not points or #points<2 then api.hide();return end
        local recipeChanged=plan and api.plan and(plan.target~=api.plan.target or plan.curve~=api.plan.curve or plan.family~=api.plan.family)
        local changed=direction~=lastDirection or recipeChanged
        if not changed and(now<nextDraw or api.visible and points==lastPoints)then return end
        lastDirection=direction;api.plan=plan
        nextDraw=now+.03;lastPoints=points;target=points;settle=0
        if not api.visible or changed then
            rendered=table.clone(points);api.visible=true;api.moving=false;draw(rendered)
        else
            if #rendered~=#points then
                local previous=rendered;rendered=table.create(#points)
                for i=1,#points do rendered[i]=previous[math.floor((i-1)/(#points-1)*(#previous-1))+1]end
            end
            api.moving=true
        end
    end
    function api.render(dt)
        if disposed or not api.visible or not api.moving then return end
        dt=math.clamp(dt or 1/60,0,.1);settle+=dt
        local alpha=1-math.exp(-dt*45);local distance=0
        for i,point in ipairs(target)do
            rendered[i]=rendered[i]:Lerp(point,alpha)
            distance=math.max(distance,(point-rendered[i]).Magnitude)
        end
        if distance<.01 or settle>.18 then
            for i,point in ipairs(target)do rendered[i]=point end
            api.moving=false
        end
        draw(rendered)
    end
    function api.cleanup()
        if disposed then return end
        api.hide();disposed=true;folder:Destroy();table.clear(segments);lastPoints=nil;target=nil;rendered=nil
    end
    return api
end
-- Use the game's existing pooled adornments and frame interpolation. The callback
-- supplies precomputed points, so native show never runs its expensive world trace.
function Preview.native(deps)
    local api={nativeRenderer=true,visible=false,draws=0,created=0}
    local disposed,lastPoints,nextShow=false,nil,0
    local relative,packet
    function api.hide()
        if disposed or not api.visible then return end
        deps.hide();api.visible=false;api.plan=nil;lastPoints=nil;relative=nil;packet=nil
    end
    function api.step(now,points,visible,direction,plan)
        if disposed then return end
        if not visible or not points or #points<2 or not plan or not plan.previewVel or not plan.previewSpin then api.hide();return end
        if points~=lastPoints then
            relative=table.create(#points)
            for i,point in ipairs(points)do relative[i]=point-points[1]end
            packet={from=points[1],vel=plan.previewVel,spin=plan.previewSpin,follow=true,turn=false}
            lastPoints=points;nextShow=0
        end
        if now<nextShow then return end
        deps.show(packet,relative);nextShow=now+.05
        api.visible=true;api.plan=plan;api.draws+=1
    end
    local step=api.step
    local direction
    api.step=function(now,points,visible,wanted,plan)
        if visible and api.visible and wanted~=direction then api.hide()end
        direction=wanted
        return step(now,points,visible,wanted,plan)
    end
    function api.render()end -- The native KickPreview render binding owns drawing.
    function api.cleanup()
        if disposed then return end
        api.hide();disposed=true
    end
    return api
end
return Preview

end)()
local newSoccerOpponentIndex = (function()
-- Track keeper models as they appear/change; never rescan the map on a shot.
return function(world,collection,tasks)
    local api={roots={},watchers={},connections={},active=true}
    local function keeper(model)
        return model.Name:lower():find("goalie")or model:GetAttribute("Goalkeeper")==true
            or model:GetAttribute("AIKeeperAct")~=nil or model:GetAttribute("Role")=="Goalkeeper"
    end
    local function forget(model)
        local entry=api.watchers[model];if not entry then return end
        if entry.root then api.roots[entry.root]=nil end
        if entry.rootConnection then entry.rootConnection:Disconnect()end
        for _,connection in ipairs(entry.connections)do connection:Disconnect()end
        api.watchers[model]=nil
    end
    local function inspect(model)
        if not api.active or not model:IsA("Model")then return end
        if not model:IsDescendantOf(world)then forget(model);return end
        local root=model:FindFirstChild("Root")or model:FindFirstChild("HumanoidRootPart")or model.PrimaryPart
        local entry=api.watchers[model]
        if not root and not entry and not keeper(model)then return end
        if not entry then
            entry={connections={}};api.watchers[model]=entry
            local function changed()
                if not model:IsDescendantOf(world)then forget(model);return end
                local included=entry.root~=nil and not not keeper(model)
                if entry.included~=included then
                    if entry.root then api.roots[entry.root]=included and true or nil end
                    entry.included=included
                end
            end
            for _,field in ipairs({"Role","Goalkeeper","AIKeeperAct"})do entry.connections[#entry.connections+1]=model:GetAttributeChangedSignal(field):Connect(changed)end
            entry.connections[#entry.connections+1]=model:GetPropertyChangedSignal("Name"):Connect(changed)
            entry.connections[#entry.connections+1]=model.AncestryChanged:Connect(changed)
            entry.connections[#entry.connections+1]=model:GetPropertyChangedSignal("PrimaryPart"):Connect(function()inspect(model)end)
        end
        if entry.root~=root then
            if entry.root then api.roots[entry.root]=nil end
            if entry.rootConnection then entry.rootConnection:Disconnect();entry.rootConnection=nil end
            entry.root=root;entry.included=nil
            if root then entry.rootConnection=root.AncestryChanged:Connect(function()inspect(model)end)end
        end
        local included=root~=nil and not not keeper(model)
        if root then api.roots[root]=included and true or nil end
        entry.included=included
    end
    api.connections[#api.connections+1]=world.DescendantAdded:Connect(function(item)
        if item:IsA("Model")then inspect(item)
        elseif(item.Name=="Root"or item.Name=="HumanoidRootPart")and item.Parent then inspect(item.Parent)end
    end)
    api.connections[#api.connections+1]=world.DescendantRemoving:Connect(function(item)
        if item:IsA("Model")then forget(item)elseif api.roots[item]then api.roots[item]=nil end
    end)
    api.connections[#api.connections+1]=collection:GetInstanceAddedSignal("MannequinCharacter"):Connect(inspect)
    for _,model in ipairs(collection:GetTagged("MannequinCharacter"))do inspect(model)end
    tasks.spawn(function()
        local slice=os.clock()
        for _,item in ipairs(world:GetDescendants())do
            if not api.active then return end
            if item:IsA("Model")then inspect(item)end
            if os.clock()-slice>.0015 then tasks.wait();slice=os.clock()end
        end
    end)
    function api:getRoots()
        local result={}
        for root in pairs(self.roots)do if root.Parent then result[#result+1]=root else self.roots[root]=nil end end
        return result
    end
    function api:cleanup()
        self.active=false
        for _,connection in ipairs(self.connections)do connection:Disconnect()end
        for model in pairs(self.watchers)do forget(model)end
        table.clear(self.roots)
    end
    return api
end

end)()
local SetupPolicy = (function()
local Policy={}
-- Only search real samples in the lower header band. A contact at the top of
-- a jump followed by another lob keeps the chain floating above the runner.
function Policy.headerWindows(minLead,maxLead,heightAt,ceiling)
    local windows={}
    local first,last
    for lead=minLead,maxLead+1e-7,1/60 do
        local height=heightAt(lead)
        if height>=6.9 and height<=(ceiling or 11.8) then first=first or lead;last=lead
        elseif first then
            windows[#windows+1]={first,last};first=nil
        end
    end
    if first then windows[#windows+1]={first,last}end
    return windows
end
function Policy.headerVertical(height,gravity,speed,recovery)
    gravity=type(gravity)=="number"and gravity>0 and gravity or 46
    local peak=12+math.clamp(speed or 0,0,40)*.04
    local vertical=math.sqrt(2*gravity*math.max(0,peak-height))
    if recovery then
        -- A fast foot recovery needs enough airtime for its animation and the
        -- next native header preparation. Existing height supplies part of it.
        local floor=(30+math.clamp(speed or 0,0,40)*.22)*math.sqrt(gravity/46)
        vertical=math.max(vertical,math.sqrt(math.max(0,floor*floor-2*gravity*math.max(0,height-.84))))
    end
    return math.clamp(vertical,recovery and 30 or 8,recovery and 38 or 24)
end
function Policy.nativeLobHeader(speed,wanted)
    return speed>=20 and wanted>=10
end
function Policy.headerTarget(wanted,physical)
    return math.min(wanted,math.max(8,physical))
end
-- Keep a high recovery setup near the runner without fixed low carry or
-- runaway speed inherited from a temporary native contact assist.
function Policy.carry(requested,physical,lead,keepPace)
    if requested<.75 then return 0 end
    local base=keepPace and requested or math.min(requested,math.max(0,physical)+2.5)
    local correction=lead>2 and (2-lead)/1.25 or lead<-.5 and (-.5-lead)/1.25 or 0
    return math.clamp(base+math.clamp(correction,-3,3),0,40)
end
function Policy.headerApproach(x,z,targetX,targetZ)
    local target=math.sqrt(targetX*targetX+targetZ*targetZ)
    if target<=12 then return true end
    local speed=math.sqrt(x*x+z*z)
    local along=(x*targetX+z*targetZ)/target
    return speed>.01 and along>=target*.6 and along/speed>=.7
end
function Policy.airTurn(state)
    return state.moving and state.ballMoving and state.near and state.height>=2.5
        and state.height<=13 and state.directionDot<math.cos(math.rad(20))
end
function Policy.sprintSpeed(speed,dt)
    return speed>18 and math.max(18,speed-90*math.clamp(dt or 1/60,.001,.05))or speed
end
-- Keep moving setups inside the native bicycle's speed/contact envelope.
-- A ball travelling away in front of the avatar cannot be bicycled backwards;
-- retain lateral travel and remove that outward component for the self-lob.
function Policy.bicycleMotion(x,z,awayX,awayZ)
    local length=math.sqrt(x*x+z*z)
    if length<.75 then return 0,0 end
    if length>8 then x=x*8/length;z=z*8/length end
    local awayLength=math.sqrt(awayX*awayX+awayZ*awayZ)
    if awayLength>.001 then
        awayX/=awayLength;awayZ/=awayLength
        local outward=x*awayX+z*awayZ
        if outward>0 then x-=awayX*outward;z-=awayZ*outward end
    end
    if x*x+z*z<.75*.75 then return 0,0 end
    return x,z
end
function Policy.bicycleIntercept(x,z,lead,maximum)
    if type(x)~="number"or type(z)~="number"or type(lead)~="number"or type(maximum)~="number"
        or x~=x or z~=z or lead~=lead or maximum~=maximum
        or lead<.16 or lead>1.45 or maximum<=0 or maximum>20 then return end
    if x*x+z*z>maximum*maximum*lead*lead+1e-8 then return end
    return x/lead,z/lead
end
-- Match horizontal player travel without sacrificing the vertical setup lift.
function Policy.pop(horizontalSpeed,minSpeed,maxSpeed,verticalSpeed)
    local horizontal=horizontalSpeed>=.75 and math.min(horizontalSpeed,40)or 0
    local vertical=math.clamp(verticalSpeed or 42,12,42)
    local speed=math.sqrt(horizontal*horizontal+vertical*vertical)
    local charge=math.clamp((speed-minSpeed)/math.max(maxSpeed-minSpeed,.001),0,1)
    local nativeSpeed=minSpeed+(maxSpeed-minSpeed)*charge
    return {horizontal=horizontal,vertical=vertical,launch=math.atan2(vertical,horizontal),
        charge=charge,pace=math.min(1,speed/nativeSpeed)}
end
function Policy.allowed(state)
    if not state.active or not state.allowed then return false,"Validate your ZeroH key" end
    if not state.outfield then return false,"Join as an outfield player" end
    if state.typing then return false,"Finish typing first" end
    if state.busy or state.cooling then return false,"Let the current setup finish" end
    if not state.possession and not state.ownFreeBall then return false,"Get possession first" end
    if state.rainbow and not state.possession then return false,"Rainbow needs possession" end
    if state.rainbow and state.speed<10 then return false,"Move with the ball before a rainbow" end
    return true
end
function Policy.bicycle(state)
    if state.interrupted then return "stop","Bicycle interrupted"end
    if state.confirmed then return "done","Bicycle released"end
    if state.expired then return "stop","No reachable bicycle contact; try closer to goal"end
    if state.finishing or not state.lobReady or state.busy then return "wait"end
    if state.contact and state.safeGoal and state.lead>=.16 and state.lead<=1.45 then return "finish"end
    return "wait"
end
function Policy.lobReady(state)
    return state.mine and state.vertical>=(state.minVertical or 28) and state.age>=.14 and state.age<=1.5
        and state.height>=5 and state.rising
end
function Policy.chain(state)
    if state.interrupted then return "stop","Setup interrupted" end
    if state.finish and state.stopForFinish then return "ready","Ready for a finish" end
    if state.expired then return "stop","Setup limit reached; take control" end
    if state.busy or state.cooling then return "wait" end
    if state.possession then return state.rainbow and "rainbow"or "lob"end
    if state.ownFreeBall and state.near then return "pop"end
    return "wait"
end
return Policy

end)()
local newSoccerSelfSetup = (function()
return function(control,preferences,access,currentNative,gameplay)
    local player=game:GetService("Players").LocalPlayer
    local Input=game:GetService("UserInputService")
    local gameModules=game.ReplicatedStorage.Shared.Game
    local client=player.PlayerScripts.Client.Game
    local Kick=require(gameModules.Kick)
    local BallSim=require(gameModules.BallSim)
    local BallView=require(client.BallView)
    local Dribble=require(client.DribbleClient)
    local Playback=require(client.SkillMoves.Playback)
    local Mannequin=require(client.MannequinClient)
    local api={status="Ready",busy=false,chain=false,bicycle=false,touches=0,lobs=0,rainbows=0,bicycles=0,holdUntil=0}
    local nextAt,nextTick=0,0
    local generation=0
    local actor,phase,started,expectedAt,flightBefore
    local contactFrom,releaseAt,bicycleView,finishFlightBefore,contactId,contactMotion,contactFacing
    local contactFamily
    local planner,freePlanner,begin,plannerRoot,cancelNative
    local guideManager,guideDirection,guideFacing,previousFacing,guideSpeed,previousSpeed
    local guidePath,guidePathNext,guidePathEvent
    local heldFreeUntil=0
    local contactLift
    local headerLift=18
    local sprintAction,sprintEnabled
    local resumedSprint
    local function releaseResumedSprint()
        local action=resumedSprint;resumedSprint=nil
        if action and action.Parent then pcall(function()action:Fire(false)end)end
    end
    local function restoreSprint()
        if sprintAction and sprintAction.Parent then
            sprintAction.Enabled=sprintEnabled
            -- Re-enabling an action does not restore an already-held key's state.
            if sprintEnabled and Input:IsKeyDown(Enum.KeyCode.LeftShift)
                and(not gameplay.controlsReady or gameplay.controlsReady())then
                local action=sprintAction
                local ok=pcall(function()action:Fire(true)end)
                if ok then resumedSprint=action end
            end
        end
        sprintAction=nil;sprintEnabled=nil
    end
    local function pauseSprint()
        releaseResumedSprint()
        local inputs=player.PlayerScripts:FindFirstChild("Mannequin")
        local action=inputs and inputs:FindFirstChild("Sprint")
        if action and action:IsA("InputAction")then
            sprintAction=action;sprintEnabled=action.Enabled;action.Enabled=false
        end
    end
    local function flat(v)return Vector3.new(v.X,0,v.Z)end
    local function movement(root)
        local inputs=player.PlayerScripts:FindFirstChild("Mannequin")
        local action=inputs and inputs:FindFirstChild("Move")
        local camera=workspace.CurrentCamera
        if action and camera then
            local state=action:GetState()
            local forward,right=flat(camera.CFrame.LookVector),flat(camera.CFrame.RightVector)
            if forward.Magnitude>.001 and right.Magnitude>.001 then
                local direction=right.Unit*state.X+forward.Unit*state.Y
                if direction.Magnitude<.05 then return Vector3.zero end
                local manager=player.Character and player.Character:FindFirstChild("ControllerManager")
                local speed=math.max(flat(root.AssemblyLinearVelocity).Magnitude,manager and manager.BaseMoveSpeed or 0)
                if api.chain and gameplay.moveSpeed and state.Y>.8 and math.abs(state.X)<.2 then
                    local nominal=gameplay.moveSpeed()
                    if type(nominal)=="number"and nominal>0 and nominal<math.huge then speed=nominal end
                end
                return direction.Unit*math.min(40,speed)
            end
        end
        return flat(root.AssemblyLinearVelocity)
    end
    local function rootOf(c)return c and (c:FindFirstChild("Root")or c.PrimaryPart)end
    local function context()
        local c=player.Character;local r=rootOf(c);local b=BallView.getBall()
        local id=c and c:GetAttribute("DribbleId")
        local possession=b and type(id)=="number"and id~=0 and b:GetAttribute("Possessor")==id
        local owner=b and b:GetAttribute("Possessor")
        local _,_,event=BallView.freeSim()
        local ownFree=b and (owner==0 or BallView.getSource()=="released")and event and event.by==id
        return c,r,b,possession,ownFree
    end
    local function confirmedAirborne(c,ball,ownFree)
        local state=ownFree and BallSim.decode(ball:GetAttribute(BallSim.ATTR))
        return state and state.by==c:GetAttribute("DribbleId")and state.kind=="check"
            and state.pos.Y-(BallView.groundBallY(state.pos)-.84)>=5 and state.vel.Y> -8
    end
    local function identityCall(fn)
        local previous=type(getthreadidentity)=="function"and getthreadidentity()or nil
        if previous and type(setthreadidentity)=="function"then setthreadidentity(2)end
        local packed=table.pack(pcall(fn))
        if previous and type(setthreadidentity)=="function"then setthreadidentity(previous)end
        if not packed[1]then control.lastSetupError=tostring(packed[2]);return false,"Setup unavailable; try again"end
        return table.unpack(packed,2,packed.n)
    end
    local function refresh(root)
        if plannerRoot==root and planner and freePlanner and begin then return end
        plannerRoot=root;planner=currentNative("planKick",root);freePlanner=currentNative("planFree",root)
        begin=currentNative("begin",root);cancelNative=currentNative("cancel",root)
    end
    local function clear(status)
        api.busy=false;phase=nil;api.status=status or "Ready"
    end
    local function releaseGuide()
        guidePath=nil;guidePathNext=nil;guidePathEvent=nil;api.guideIntercept=nil
        local manager,direction,facing,speed=guideManager,guideDirection,guideFacing,guideSpeed
        local oldFacing,oldSpeed=previousFacing,previousSpeed
        guideManager=nil;guideDirection=nil;guideFacing=nil;previousFacing=nil;guideSpeed=nil;previousSpeed=nil
        local failed={}
        local function restore(name,fn)if not pcall(fn)then failed[#failed+1]=name end end
        if manager and manager.Parent then
            restore("movement",function()if manager.MovingDirection==direction then manager.MovingDirection=Vector3.zero end end)
            restore("facing",function()if oldFacing and manager.FacingDirection==facing then manager.FacingDirection=oldFacing end end)
            restore("speed",function()if oldSpeed and manager.BaseMoveSpeed==speed then manager.BaseMoveSpeed=oldSpeed end end)
        end
        api.lastGuideReleaseError=#failed>0 and table.concat(failed,", ")or nil
        return #failed==0
    end
    function api.cancel(status)
        -- Clear ownership before calling native cleanup, which can fail/reenter.
        local oldPhase,oldActor,oldContact=phase,actor,contactId
        generation+=1;api.checking=false
        api.stabilizing=false;api.lobMotion=nil
        api.recovering=false;api.comboHandoff=false;api.headerContact=false;api.headerWindow=nil;api.headerSearch=nil;api.headerMotion=nil;api.headerIntent=nil
        api.headerPending=false;api.headerFamily=nil
        api.chain=false;api.chainLostAt=nil;api.bicycle=false;api.holdUntil=os.clock()+2
        api.findWindow=nil;api.findRising=nil;api.lobHandoff=false
        clear(status or "Setup stopped")
        local failed={}
        local function release(name,fn)
            local ok,result=pcall(fn);if not ok or result==false then failed[#failed+1]=name end
        end
        release("native contact",function()
            if cancelNative and oldActor==player.Character and(oldPhase=="contact"or oldPhase=="bicycleFinish")then
                for _,value in pairs(debug.getupvalues(cancelNative))do
                    if type(value)=="table"and value.id==oldContact and value.plan and not value.struck then
                        return identityCall(function()cancelNative(true);return true end)
                    end
                end
            end
        end)
        release("ball hold",function()
            if heldFreeUntil>workspace:GetServerTimeNow()then
                return identityCall(function()Dribble.holdFree(0);return true end)
            end
        end)
        heldFreeUntil=0
        release("guide",releaseGuide)
        release("sprint",restoreSprint)
        api.lastCancelReleaseError=#failed>0 and table.concat(failed,", ")or nil
    end
    function api.blocksFinishes()return control.extraActive or api.busy or api.chain or api.bicycle or os.clock()<api.holdUntil end
    local function matchesContactFamily(family)
        if not api.headerContact then return family==contactFamily end
        local info=Kick.Families[family]
        -- The native planner may change between its three ordinary header
        -- families while preserving this contact. A volley is not that header.
        return info and info.header and not(info.bicycle or info.dive)
    end
    function api.afterStrike(from,velocity,spin,family,at)
        if phase=="bicycleFinish"and family=="Bicycle"and actor==player.Character
            and control.active and access:IsAllowed()then
            api.bicycleStrikeAt=os.clock();return
        end
        if phase~="contact"or actor~=player.Character or not control.active or not access:IsAllowed()then return end
        if not matchesContactFamily(family)then return end
        if typeof(velocity)~="Vector3"or velocity.Y<((api.recovering or api.headerContact)and 8 or 28)then return end
        heldFreeUntil=workspace:GetServerTimeNow()+.85
        Dribble.holdFree(heldFreeUntil)
        releaseAt=releaseAt or os.clock();api.nativeReleases=(api.nativeReleases or 0)+1
        api.releasedVelocity=velocity
        if api.headerPending and api.headerContact then
            api.headerPending=false;api.headerWindow=nil;api.headerSearch=nil;api.headerFamily=nil
        end
        nextTick=0
        if api.stabilizing then
            api.stabilizing=false;releaseGuide();restoreSprint()
        end
    end
    local function setupParameters(parameters,root,following,recovering,physicalVelocity)
        recovering=recovering or api.recovering
        if api.chain and api.nativeHeaderLob and parameters.family.header and not parameters.family.bicycle and movement(root).Magnitude>.1 then
            -- Match the real manual Lob header. Its family owns launch angle
            -- and speed; a custom soft launch changes the native handoff.
            local wanted=movement(root)
            local direction=api.headerDirection or(wanted.Magnitude>.1 and wanted.Unit)or flat(root.CFrame.LookVector).Unit
            local result=table.clone(parameters)
            result.charge=.12;result.pace=nil;result.curve=0
            result.aim={kind="Loft",loft=1,dir=direction,atGoal=false}
            result.straight=true;result.exact=false;result.errorScale=0;result.maxLaunch=nil
            local solution=gameplay.solve(result)
            return result,{horizontal=flat(solution.vel).Magnitude,vertical=solution.vel.Y}
        end
        local velocity=api.bicycle and (api.bicycleMotion or Vector3.zero)or api.lobMotion or flat(root.AssemblyLinearVelocity)
        if api.chain and recovering then velocity=movement(root)end
        if api.chain and parameters.family.header and api.headerMotion then
            -- Read the steering at contact, not the direction cached when the
            -- header was queued. The native planned carry speed stays intact.
            local wanted=movement(root)
            velocity=wanted.Magnitude>.1 and wanted.Unit*api.headerMotion.Magnitude or Vector3.zero
        elseif api.lobMotion and not api.bicycle then
            local wanted=movement(root)
            velocity=wanted.Magnitude>.1 and wanted.Unit*api.lobMotion.Magnitude or Vector3.zero
        end
        local direction=flat(root.CFrame.LookVector)
        local horizontal=api.bicycle and (api.bicycleMotion or Vector3.zero).Magnitude or (following or api.lobMotion)and velocity.Magnitude or 11.6
        if velocity.Magnitude>=.75 then direction=velocity.Unit end
        if direction.Magnitude<.01 then direction=Vector3.new(0,0,-1)end
        direction=direction.Unit
        if not api.bicycle and not parameters.family.header and (api.lobMotion or following and preferences.chainHeaders~=false)then
            local offset=typeof(root.Position)=="Vector3"and flat(parameters.from-root.Position)or Vector3.zero
            local physical=physicalVelocity or root.AssemblyLinearVelocity
            horizontal=SetupPolicy.carry(horizontal,flat(physical).Magnitude,offset:Dot(direction),api.lobMotion~=nil)
        end
        local minimum=Kick.Strike.speedFor(parameters.family,0,false)
        local maximum=Kick.Strike.speedFor(parameters.family,1,false)
        local vertical=api.bicycle and 30 or api.lobVertical or 42
        if following and api.lastLaunch and horizontal>.75 then
            local old=api.lastLaunch.direction
            if old and direction.X*old.X+direction.Z*old.Z<.5 then contactLift=34 end
            vertical=contactLift or vertical
        end
        if recovering then vertical=parameters.family.header and headerLift or 30 end
        if api.chain and parameters.family.header and not parameters.family.bicycle then
            local ground=parameters.groundY or BallView.groundBallY(parameters.from)
            vertical=SetupPolicy.headerVertical(parameters.from.Y-(ground-.84),
                parameters.P and parameters.P.gravity,horizontal,false)
            direction=velocity.Magnitude>=.75 and velocity.Unit or api.headerDirection or direction
        elseif api.chain and preferences.chainHeaders~=false then
            -- A ground/foot recovery must clear the foot animation and still
            -- have enough airtime to restart a genuine header chain.
            local ground=parameters.groundY or BallView.groundBallY(parameters.from)
            vertical=SetupPolicy.headerVertical(parameters.from.Y-(ground-.84),
                parameters.P and parameters.P.gravity,horizontal,true)
        end
        local pop=SetupPolicy.pop(horizontal,minimum,maximum,vertical)
        local result=table.clone(parameters)
        result.aim={kind="Loft",dir=direction,launch=pop.launch,loft=1}
        result.charge=pop.charge;result.pace=pop.pace;result.curve=0
        result.straight=true;result.exact=false;result.errorScale=0;result.maxLaunch=nil
        return result,pop
    end
    -- Native free contacts may re-plan; keep only the pending setup contact soft.
    -- Manual Shoot cancels this phase before normal scoring calls the solver.
    function api.solve(parameters)
        if phase=="bicycleFinish"and control.active and access:IsAllowed()and actor==player.Character
            and type(parameters)=="table"and parameters.family and parameters.family.bicycle then
            return gameplay.bicycleSolve(parameters,api.finishPlan)
        end
        if phase~="contact"or not control.active or not access:IsAllowed()or not actor
            or player.Character~=actor then return end
        local root=rootOf(actor)
        if not root or type(parameters)~="table"or not parameters.family or not parameters.aim
            or(parameters.family.header and not(api.recovering or api.headerContact))or parameters.family.bicycle or parameters.family.dive
            or typeof(parameters.from)~="Vector3"then return end
        local launchRoot={Position=root.Position,
            AssemblyLinearVelocity=api.chain and movement(root)or contactMotion or flat(root.AssemblyLinearVelocity),
            CFrame={LookVector=contactFacing or root.CFrame.LookVector}}
        local changed,pop=setupParameters(parameters,launchRoot,api.chain,nil,root.AssemblyLinearVelocity)
        local result=gameplay.solve(changed)
        result.spin=Vector3.zero
        api.lastLaunch={horizontal=pop.horizontal,vertical=pop.vertical,following=api.chain,
            direction=changed.aim.dir,family=parameters.family.name}
        return result
    end
    local function prepareLob(free,recovering)
        contactLift=nil;api.headerContact=false;api.headerMotion=nil;api.headerIntent=nil;api.nativeHeaderLob=false
        api.headerPending=false;api.headerFamily=nil;api.headerWindow=nil;api.headerSearch=nil
        local c,root,ball,owns,ownFree=context()
        if not root or not ball or (not owns and not(free and ownFree))then return false,"Get possession first"end
        refresh(root)
        if not begin or not planner or not freePlanner then return false,"Waiting for the game's contact controls"end
        local manager=c:FindFirstChild("ControllerManager")
        local direction=manager and flat(manager.MovingDirection)or Vector3.zero
        if direction.Magnitude<.1 then direction=flat(root.CFrame.LookVector)end
        if direction.Magnitude<.1 then return false,"Choose a direction first"end
        direction=direction.Unit
        local view=CFrame.lookAt(root.Position,root.Position+direction*.3+Vector3.yAxis)
        if api.bicycle and bicycleView then
            view=CFrame.lookAt(root.Position,root.Position+flat(bicycleView.LookVector)*.3+Vector3.yAxis)
        end
        local now=workspace:GetServerTimeNow()
        local ctx
        if owns then
            local state=Dribble.kickState()
            if state then ctx=planner({intent="Lob",charge=0,view=view},state,now,.016)end
        elseif free then
            if api.chain and preferences.chainHeaders~=false then
                api.headerSearches=(api.headerSearches or 0)+1
                local wanted=movement(root);local speed=flat(root.AssemblyLinearVelocity).Magnitude
                api.nativeHeaderLob=SetupPolicy.nativeLobHeader(speed,wanted.Magnitude)
                local headerWindow=api.nativeHeaderLob and 1.45 or 1.05
                api.headerIntent=wanted
                api.headerMotion=wanted.Magnitude>.1 and wanted.Unit*math.min(speed,40)or Vector3.zero
                api.headerDirection=api.headerMotion.Magnitude>.1 and api.headerMotion.Unit or direction
                local headerTarget=wanted.Magnitude>.1 and wanted.Unit*SetupPolicy.headerTarget(wanted.Magnitude,speed)or Vector3.zero
                api.headerWindow=headerWindow;api.headerSearch={motion=api.headerMotion,direction=api.headerDirection,target=headerTarget,vertical=headerLift,nativeLob=api.nativeHeaderLob}
                local ok,result=pcall(freePlanner,{intent="Lob",charge=api.nativeHeaderLob and .12 or 0,view=view,maxLead=headerWindow,
                    families={"Header","RunningHeader","JumpHeader"}},now,.016)
                if ok and result and result.family.header and typeof(result.plan.vel)=="Vector3"then
                    -- Native header preparation can brake a sprint or a jump.
                    -- Match the pop to that contact velocity, not the earlier run.
                    local planned=wanted.Magnitude>.1 and wanted.Unit*flat(result.plan.vel).Magnitude or Vector3.zero
                    if planned.Magnitude>40 then planned=planned.Unit*40 end
                    if api.nativeHeaderLob then api.headerMotion=planned
                    elseif(planned-api.headerMotion).Magnitude>1 then
                        api.headerMotion=planned
                        api.headerDirection=planned.Magnitude>.1 and planned.Unit or direction
                        api.headerSearch={motion=planned,direction=api.headerDirection,target=wanted,vertical=headerLift}
                        ok,result=pcall(freePlanner,{intent="Lob",charge=0,view=view,maxLead=1.05,
                            families={"Header","RunningHeader","JumpHeader"}},now,.016)
                    end
                end
                api.headerWindow=nil;api.headerSearch=nil
                if not ok then api.lastHeaderError=tostring(result)end
                if ok and result and result.family.header and not(result.family.bicycle or result.family.dive)
                    and result.plan.t-now<=headerWindow+.02 then
                    ctx=result;api.headerPlans=(api.headerPlans or 0)+1
                    api.headerLaunchSpeed=api.headerMotion.Magnitude
                end
                if not ctx then
                    api.headerMotion=nil
                    local point,velocity=BallView.freeState()
                    if typeof(point)=="Vector3"then
                        local height=point.Y-(BallView.groundBallY(point)-.84)
                        if height>=Kick.Rules.Header.MinBallHeight or height>=2.5 and typeof(velocity)=="Vector3"and velocity.Y>0 then
                            return false,"Waiting for a reachable header"
                        end
                    end
                end
            end
            if not ctx then ctx=freePlanner({intent="Lob",charge=0,view=view,maxLead=.7,
                families=recovering and {"VolleyPush","VolleyPass","SideVolley","Volley","RunningHeader","Header"}
                    or {"VolleyPass","VolleyPush","Volley","SideVolley"}},now,.016)end
        end
        if not ctx then return false,"No reachable lob contact yet"end
        if(ctx.family.header and not(recovering or api.chain and preferences.chainHeaders~=false))or ctx.family.bicycle or ctx.family.dive then return false,"Wait for a foot contact"end
        api.headerContact=ctx.family.header==true
        contactMotion=flat(root.AssemblyLinearVelocity);contactFacing=root.CFrame.LookVector
        if api.bicycle then
            local away=bicycleView and bicycleView.LookVector or root.CFrame.LookVector
            local x,z=SetupPolicy.bicycleMotion(contactMotion.X,contactMotion.Z,away.X,away.Z)
            api.bicycleMotion=Vector3.new(x,0,z)
            contactMotion=api.bicycleMotion
        end
        local parameters={family=ctx.family,charge=0,foot=ctx.plan.leg,from=ctx.plan.ball,
            groundY=BallView.groundBallY(ctx.plan.ball),P=Kick.Flight.params(ball),rng=Random.new(42)}
        parameters=setupParameters(parameters,root,api.chain,recovering)
        ctx.aim=parameters.aim;ctx.charge=parameters.charge
        ctx.pick.straight=true;ctx.pick.exact=false;ctx.pick.errorScale=0;ctx.pick.maxLaunch=nil
        ctx.paceAs=(parameters.pace or 1)<.999 and parameters.pace or false
        local result=gameplay.solve(parameters)
        result.spin=Vector3.zero
        local path=Kick.Flight.simulate(parameters.from,result.vel,result.spin,0,parameters.P,parameters.groundY,3)
        local peak=0;local dropTime,dropPosition
        for index=2,path.n do
            local height=path.pos[index].Y-(parameters.groundY-.84)
            peak=math.max(peak,height)
            if not dropTime and path.vel[index].Y<0 and height<=((recovering or api.headerContact)and math.max(8,parameters.from.Y-parameters.groundY)or 9.6)
                and height>=((recovering or api.headerContact)and 2 or 8)then
                dropTime=(index-1)*Kick.Flight.STEP;dropPosition=path.pos[index]
            end
        end
        if not dropTime or peak>31 or peak<((recovering or api.headerContact)and 5 or 9)then return false,"No controlled self-lob path"end
        local distance=flat(dropPosition-ctx.plan.ball).Magnitude
        -- A queued header's native contact can finish accelerating after the
        -- current animation has slowed the root. Compare its carry with that
        -- validated contact speed, not the earlier, temporarily braked speed.
        local followMotion=api.headerContact and api.headerMotion or api.lobMotion or flat(root.AssemblyLinearVelocity)
        local followDistance=followMotion.Magnitude*dropTime
        local maximumDistance=(api.chain or api.bicycle or api.lobMotion)and math.max(25,followDistance+6)or 25
        api.pathCheck={distance=distance,maximum=maximumDistance,speed=followMotion.Magnitude,header=api.headerContact}
        if distance>maximumDistance then return false,"The lob would travel too far"end
        if not control.active or not access:IsAllowed()or player.Character~=c then return false,"Setup cancelled"end
        api.prediction={height=peak,dropTime=dropTime,distance=distance,position=dropPosition,flightTime=path.landT or 2}
        api.recovering=recovering==true
        actor=c;flightBefore=ball:GetAttribute("KickFlight");expectedAt=ctx.plan.t
        contactFrom=ctx.plan.ball;contactId=ctx.id;contactFamily=ctx.family.name
        started=os.clock();phase="contact";api.busy=true;releaseAt=nil
        if api.headerContact then
            -- Keep native replans on the same soft outgoing geometry until the
            -- real header releases. Manual Shoot/cancel clears this scope.
            api.headerPending=true;api.headerFamily=ctx.family.name;api.headerWindow=api.nativeHeaderLob and 1.45 or 1.05
            api.headerSearch={motion=api.headerMotion or movement(root),direction=api.headerDirection or direction,target=api.headerIntent or movement(root),vertical=headerLift,nativeLob=api.nativeHeaderLob}
        end
        api.holdUntil=os.clock()+math.max(2.5,(ctx.plan.t-now)+api.prediction.flightTime+.5)
        api.status=api.headerContact and "Chain: preparing a soft header"or recovering and "Air turn: preparing a corrective volley"or "Soft lob: preparing contact"
        begin(ctx)
        -- The ordinary pickup/body loop otherwise immediately knocks a steep
        -- self-lob back into the avatar. Native free/contact planning still works.
        heldFreeUntil=math.max(ctx.plan.t+.85,workspace:GetServerTimeNow()+.85)
        Dribble.holdFree(heldFreeUntil)
        return true
    end
    local function perform(kind)
        local c,root,ball,owns,ownFree=context()
        local animator=c and Mannequin.getAnimator(c)
        local kickClient=require(client.KickClient)
        local busy=Playback.busy()or kickClient.cancellable()or not animator or
            (animator.body and animator.body.active)or (c and c:GetAttribute("BodyState")~="Animated")
        local allowed,message=SetupPolicy.allowed({active=control.active,allowed=access:IsAllowed(),
            outfield=c and c:GetAttribute("Role")=="Outfield"and c:GetAttribute("Team")~=nil,
            typing=Input:GetFocusedTextBox()~=nil,busy=busy,cooling=kind~="recover"and os.clock()<nextAt,
            possession=owns,ownFreeBall=(kind=="pop"or kind=="lob"or kind=="recover")and ownFree,rainbow=kind=="rainbow",
            speed=root and flat(root.AssemblyLinearVelocity).Magnitude or 0})
        if not allowed then return false,message end
        api.headerContact=false
        if kind=="rainbow"then
            local label=Playback.request({kind="Rainbow",dir="Up"},flat(root.AssemblyLinearVelocity).Magnitude)
            if not label then return false,"Rainbow is not ready; move with the ball"end
            actor=c;phase="rainbow";started=os.clock();api.busy=true
            expectedAt=nil
            api.holdUntil=os.clock()+3;api.status="Rainbow started";api.rainbows+=1;api.lastRainbowAt=os.clock()
        else
            local ok,reason=prepareLob(kind=="pop"or ownFree,kind=="recover")
            if not ok then return false,reason end
        end
        api.touches+=1
        local softContact=phase=="contact"and type(expectedAt)=="number"
            and(api.headerContact or api.chain and preferences.chainHeaders~=false)
        nextAt=os.clock()+(softContact and math.max(.18,expectedAt-workspace:GetServerTimeNow()+.12)
            or api.chain and kind=="rainbow"and .25 or 1)
        return true
    end
    function api.run(kind,options)
        if gameplay.controlsReady and not gameplay.controlsReady()then
            api.cancel("Game controls paused; setup stopped");return false
        end
        if kind=="bicycle"and api.bicycle then
            if options and options.keepRunning then api.status="Bicycle setup active; use Stop in the panel to end it";return true end
            api.cancel("Self-bicycle stopped");return true
        end
        if api.checking then api.status="Validating access; please wait";return false end
        if kind~="bicycle"and api.bicycle then api.cancel("Switching setup")end
        if kind=="bicycle"and (api.busy or api.chain)then api.cancel("Starting self-bicycle")end
        if kind=="chain"and api.chain then
            api.cancel("Chain setup stopped");return true
        end
        if api.busy or api.bicycle then api.status="Let the current setup finish";return false end
        if api.chain then api.cancel("Starting a new setup")end
        generation+=1;local ticket=generation
        phase=nil;api.busy=true;api.checking=true
        local guardOk,allowed=pcall(function()return access:Guard()end)
        if ticket~=generation or not control.active then return false end
        if not guardOk or not allowed then api.checking=false;clear("Validate your ZeroH key");return false end
        local ok,message=identityCall(function()
            if gameplay.controlsReady and not gameplay.controlsReady()then return false,"Game controls paused"end
            api.lobMotion=nil;api.stabilizing=false
            api.recovering=false
            api.lobVertical=options and options.vertical or nil
            api.rainbowReleased=false
            api.lobHandoff=false
            if kind=="chain"then
                local c,root,ball,owns,ownFree=context()
                if not c or c:GetAttribute("Role")~="Outfield"or (not owns and not ownFree)then
                    return false,"Get possession to begin a chain"
                end
                api.chain=true;api.chainLostAt=nil;api.touches=0;api.headerStreak=0;api.lastLaunch=nil;api.deadline=nil;actor=c;api.status="Chain setup ready"
                api.holdUntil=os.clock()+45;return true
            end
            if kind=="bicycle"then
                local c,root,ball,owns,ownFree=context()
                if not root or not ball or(not owns and not(ownFree and flat(ball.Position-root.Position).Magnitude<=12))then
                    return false,"Get possession or move close to your ball to retry"
                end
                if c:GetAttribute("Role")~="Outfield"then return false,"Join as an outfield player"end
                local view,reason=gameplay.bicycleView(root)
                if not view then return false,reason end
                bicycleView=view;api.bicycle=true;api.bicycleDeadline=os.clock()+6
                -- Sprint otherwise reapplies its native pace every frame, delaying
                -- the foot plan until Shift is released. Preserve and restore this
                -- one action; movement/camera input stays native throughout.
                pauseSprint()
                api.finishPlan=nil;api.bicycleStrikeAt=nil;actor=c
                local manager=c:FindFirstChild("ControllerManager")
                local motion=flat(root.AssemblyLinearVelocity)
                if motion.Magnitude<.75 and manager and manager.MovingDirection.Magnitude>.2 then
                    motion=flat(manager.MovingDirection)*manager.BaseMoveSpeed
                end
                if motion.Magnitude>18 then motion=motion.Unit*18 end
                if motion.Magnitude<.75 then motion=Vector3.zero end
                api.bicycleMotion=motion
                if ownFree and ball.Position.Y-BallView.groundBallY(ball.Position)>=5 then
                    api.rainbowReleased=confirmedAirborne(c,ball,ownFree)and Playback.busy()or false
                    phase="airborne";api.busy=false;api.status="Using your airborne ball for the bicycle";return true
                end
                -- The taller native rainbow misses the rising bicycle window.
                -- Keep T native; B uses its dedicated quick setup arc.
                api.bicycleSetup="lob"
                phase="queued";api.requestUntil=os.clock()+1.8;api.alignUntil=os.clock()+.1;api.touches=0
                api.status="Aligning self-bicycle setup";return true
            end
            if kind=="lob"then
                local c,root,ball,owns,ownFree=context()
                if root and ball and(owns or ownFree)and c:GetAttribute("Role")=="Outfield"then
                    actor=c;api.lobMotion=movement(root);api.stabilizing=true;pauseSprint()
                    phase="queued";api.requestUntil=os.clock()+1.8;api.alignUntil=os.clock()+.1;api.touches=0
                    api.status="Preparing moving self-lob";return true
                end
            end
            api.touches=0
            local performed,reason=perform(kind)
            if not performed and kind=="lob"and (reason=="No reachable lob contact yet"
                or reason=="Let the current setup finish")then
                local c,root,ball,owns,ownFree=context()
                if root and (owns or ownFree)and c:GetAttribute("Role")=="Outfield"then
                    actor=c;phase="queued";api.requestUntil=os.clock()+1.4
                    api.status="Lob queued; waiting for a foot contact";return true
                end
            end
            return performed,reason
        end)
        api.checking=false
        if not phase then api.busy=false end
        if not ok then api.bicycle=false;api.stabilizing=false;restoreSprint();clear(message or "Setup unavailable")end
        return ok
    end
    local function finishReady(root,ball)
        refresh(root)
        if not freePlanner then return end
        local now=workspace:GetServerTimeNow()
        local ctx=freePlanner({intent="Shoot",charge=1,maxLead=.65,
            families={"Bicycle","SideVolley","Volley","DivingHeader","JumpHeader","Header"}},now,.016)
        if not ctx or ctx.plan.t-now>.8 or ctx.plan.t-now<.08 then return end
        return gameplay.finishReady(ctx)and ctx.family.label or nil
    end
    local function tick()
        if not api.busy and not api.chain and not api.bicycle then
            if phase=="airborne"and os.clock()>=api.holdUntil then clear("Ready")end
            return
        end
        local c,root,ball,owns,ownFree=context()
        local interruption
        if not control.active then interruption="Controls unloaded"
        elseif not access:IsAllowed()then interruption="Validate your ZeroH key"
        elseif c~=actor or not root then interruption="Character changed; restart your setup"
        elseif not ball then interruption="Ball reset; restart with possession"
        elseif c:GetAttribute("Role")~="Outfield"then interruption="Join as an outfield player"
        elseif api.chain and c:GetAttribute("BodyState")~="Animated"then interruption="Tackled; chain stopped - press your bind to restart"
        elseif not c:GetAttribute("Team")or control.cycling then interruption="Team changed; restart your setup"end
        if interruption then api.lastInterruption=interruption;api.cancel(interruption);return end
        if api.chain then
            local owner=ball:GetAttribute("Possessor")
            if not owns and type(owner)=="number"and owner~=0 then
                api.cancel("Ball taken; chain stopped");return
            end
            -- Last-touch attribution can survive after the ball has escaped.
            -- Use the chain's existing contact envelope and allow brief gaps.
            local reachable=owns or ownFree and flat(ball.Position-root.Position).Magnitude<22
                and math.abs(ball.Position.Y-root.Position.Y)<=36
            if reachable then api.chainLostAt=nil
            else
                local now=os.clock();api.chainLostAt=api.chainLostAt or now
                if now-api.chainLostAt>=1.5 then api.cancel("Ball lost; chain stopped");return end
            end
        end
        if phase=="queued"then
            -- Sprint/physics can reapply pace between the render guide and this
            -- heartbeat. Settle at the native planning boundary, keeping the
            -- run direction and vertical velocity instead of awaiting Shift-up.
            if(api.bicycle or api.stabilizing)and os.clock()>=(api.alignUntil or 0)
                and os.clock()<=api.requestUntil and(owns or ownFree)then
                local velocity=root.AssemblyLinearVelocity;local horizontal=flat(velocity)
                if horizontal.Magnitude>19 then
                    horizontal=horizontal.Unit*18
                    root.AssemblyLinearVelocity=Vector3.new(horizontal.X,velocity.Y,horizontal.Z)
                end
            end
            if os.clock()>api.requestUntil or (not owns and not ownFree)then
                api.cancel("No reachable lob contact; get close to your ball")
            elseif (api.bicycle or api.stabilizing)and (os.clock()<(api.alignUntil or 0)or flat(root.AssemblyLinearVelocity).Magnitude>19)then
                api.status="Settling the setup stance"
            else
                local kind=api.bicycle and api.bicycleSetup or "lob"
                local ok,reason=perform(kind)
                if not ok and kind=="rainbow"and reason=="Rainbow is not ready; move with the ball"then
                    api.bicycleSetup="lob";ok,reason=perform("lob")
                end
                if not ok then api.status="Lob queued: "..(reason or "waiting for contact")end
            end
        elseif phase=="contact"then
            local headerTurn=api.chain and api.headerContact
            if api.chain and(preferences.airRecovery or headerTurn)and not releaseAt
                and expectedAt-workspace:GetServerTimeNow()>(headerTurn and .12 or .18)then
                local wanted=movement(root);local planned=headerTurn and api.headerIntent or contactMotion
                local turning=not(api.headerContact and api.nativeHeaderLob)and planned and wanted.Magnitude>2 and planned.Magnitude>2
                    and wanted.Unit:Dot(planned.Unit)<(headerTurn and .98 or .35)
                local changedMotion=headerTurn and planned and (wanted.Magnitude>2)~=(planned.Magnitude>2)
                if(turning or changedMotion)and os.clock()>=(api.replanAt or 0)then
                    local cancelled=false
                    if cancelNative then for _,value in pairs(debug.getupvalues(cancelNative))do
                        if type(value)=="table"and value.id==contactId and value.plan and not value.struck then cancelNative(true);cancelled=true;break end
                    end end
                    if cancelled then
                        phase="airborne";api.busy=false;api.recovering=false;api.headerContact=false
                        api.headerPending=false;api.headerFamily=nil;api.headerWindow=nil;api.headerSearch=nil
                        nextAt=os.clock()+(headerTurn and .04 or .08)
                        api.replanAt=os.clock()+(headerTurn and .14 or .35);api.replans=(api.replans or 0)+1
                        api.status="Chain: replanning after your turn";return
                    end
                end
            end
            local flight=Kick.Flight.decode(ball:GetAttribute("KickFlight"))
            if ball:GetAttribute("KickFlight")~=flightBefore and flight and flight.by==c:GetAttribute("DribbleId")
                and matchesContactFamily(flight.family)and flight.t>=expectedAt-.08
                and flight.vel.Y>=((api.recovering or api.headerContact)and 8 or 28)then
                local state=BallSim.decode(ball:GetAttribute(BallSim.ATTR))
                local height=state and state.pos.Y-(BallView.groundBallY(state.pos)-.84)or 0
                local chainHeaders=api.chain and preferences.chainHeaders~=false
                local rising=state and(state.kind=="check"or chainHeaders and state.kind=="kick")and state.vel.Y> -8
                if chainHeaders and state and state.by==c:GetAttribute("DribbleId")and(state.kind=="check"or state.kind=="kick")then
                    local position,velocity=BallView.freeState()
                    if typeof(position)=="Vector3"and typeof(velocity)=="Vector3"then
                        height=position.Y-(BallView.groundBallY(position)-.84);rising=velocity.Y> -8
                    end
                end
                if SetupPolicy.lobReady({mine=releaseAt~=nil and ownFree and state and state.by==c:GetAttribute("DribbleId"),
                    vertical=flight.vel.Y,minVertical=(api.recovering or api.headerContact)and 8 or 28,age=releaseAt and os.clock()-releaseAt or 0,height=height,
                    rising=rising})then
                    if api.headerContact then
                        api.headers=(api.headers or 0)+1;api.headerStreak=(api.headerStreak or 0)+1
                        api.bestHeaderStreak=math.max(api.bestHeaderStreak or 0,api.headerStreak)
                    elseif api.chain then api.headerStreak=0 end
                    api.lobs+=1;api.status=api.bicycle and "Lob confirmed; finding bicycle contact"or api.headerContact and "Header up; chain follows your movement"or "Soft lob up; choose your finish"
                    phase="airborne";api.busy=false;api.accepted=flight
                    if api.recovering then api.recoveries=(api.recoveries or 0)+1;api.recovering=false end
                elseif releaseAt and os.clock()-releaseAt>1.2 then
                    api.cancel("Lob corrected or blocked before rising; no follow-up kick")
                end
            elseif os.clock()-started>2.5 then api.cancel("The lob did not release; retry with possession")end
            if phase=="contact"and os.clock()-started>3.5 then api.cancel("No confirmed lob release; retry with possession")end
        elseif phase=="rainbow"then
            local released=(api.bicycle or api.comboHandoff)and confirmedAirborne(c,ball,ownFree)
            if released then
                -- The native kick animation interrupts skill recovery itself.
                -- Wait for the actual released ball, not the rainbow's tail.
                api.rainbowReleased=true;api.busy=false;phase="airborne"
                api.status="Rainbow released; finding the first bicycle contact"
            elseif os.clock()-started>.3 and not Playback.busy()then
                api.busy=false;phase="airborne";api.status="Rainbow finished; choose your contact"
            elseif os.clock()-started>3 then clear("Rainbow recovery complete")end
        end
        if api.bicycle then
            local flight=Kick.Flight.decode(ball:GetAttribute("KickFlight"))
            local confirmed=phase=="bicycleFinish"and api.bicycleStrikeAt~=nil and ball:GetAttribute("KickFlight")~=finishFlightBefore
                and flight and flight.family=="Bicycle"and flight.by==c:GetAttribute("DribbleId")
                and flight.t>=expectedAt-.12
            local animator=Mannequin.getAnimator(c)
            local ownReleased=(phase=="contact"or phase=="airborne")and releaseAt~=nil and ownFree
                and api.releasedVelocity and api.releasedVelocity.Y>=28
            local justReleased=phase=="contact"and ownReleased
            if ownReleased and not api.lobHandoff and cancelNative then
                for _,value in pairs(debug.getupvalues(cancelNative))do
                    if type(value)=="table"and value.id==contactId and value.struck==true then
                        -- The released foot context can still steer and block
                        -- preparation. Retire only our already-struck contact;
                        -- immediately preserve the airborne pickup hold.
                        cancelNative(false)
                        heldFreeUntil=math.max(heldFreeUntil,workspace:GetServerTimeNow()+.85)
                        Dribble.holdFree(heldFreeUntil)
                        api.lobHandoff=true;api.lobHandoffs=(api.lobHandoffs or 0)+1
                        break
                    end
                end
            end
            local canPlan=phase=="airborne"or justReleased
            local busy=(api.busy and not justReleased)or(Playback.busy()and not api.rainbowReleased)or require(client.KickClient).cancellable()
                or not animator or(animator.body and animator.body.active)or c:GetAttribute("BodyState")~="Animated"
            local ctx,plan
            api.bicycleWaiting={phase=phase,busy=busy,ownFree=ownFree==true}
            if canPlan and ownFree and not busy then
                refresh(root)
                local view=gameplay.bicycleView(root)
                if freePlanner and view then
                    root.CFrame=CFrame.lookAt(root.Position,root.Position+flat(view.LookVector))
                    local why={};api.bicycleWhy=why
                    local plannedAt=os.clock()
                    for _,rising in ipairs({true,false})do
                        api.findRising=rising
                        for _,lead in ipairs({.65,1.0,1.45})do
                            api.findWindow=lead
                            ctx=freePlanner({intent="Shoot",charge=1,minLead=.16,maxLead=lead,view=view,families={"Bicycle"},why=why},workspace:GetServerTimeNow(),.016)
                            plan=ctx and gameplay.bicyclePlan(ctx)
                            if plan then break end
                        end
                        if plan then break end
                    end
                    api.findWindow=nil;api.findRising=nil
                    if not plan and gameplay.bicycleFallback then
                        -- A failed scoring prediction must not discard a real,
                        -- reachable bicycle. Refresh the native contact first.
                        ctx=freePlanner({intent="Shoot",charge=1,minLead=.16,maxLead=1.45,
                            view=view,families={"Bicycle"}},workspace:GetServerTimeNow(),.016)
                        plan=ctx and gameplay.bicycleFallback(ctx)
                    end
                    api.planningSeconds=os.clock()-plannedAt
                end
            end
            local _,ballVelocity=BallView.freeState()
            local missed=phase=="airborne"and ballVelocity and ballVelocity.Y<=0
                and ball.Position.Y-BallView.groundBallY(ball.Position)<4
            local action,reason=SetupPolicy.bicycle({interrupted=not owns and not ownFree and ball:GetAttribute("Possessor")~=0,
                confirmed=confirmed,expired=os.clock()>api.bicycleDeadline,finishing=phase=="bicycleFinish",
                lobReady=canPlan,busy=busy,contact=ctx~=nil,safeGoal=plan~=nil,
                lead=ctx and ctx.plan.t-workspace:GetServerTimeNow()or 0})
            if missed then api.cancel("Missed bicycle contact; use your nearby ball to retry")
            elseif action=="done"then api.bicycles+=1;api.cancel(reason)
            elseif action=="stop"then api.cancel(reason)
            elseif action=="finish"then
                api.finishPlan=plan;ctx.aim={kind="Point",point=plan.target,dir=flat(plan.target-ctx.plan.ball).Unit,atGoal=true}
                ctx.charge=1;ctx.pick.errorScale=0;ctx.pick.straight=true;ctx.pick.exact=false;ctx.paceAs=false
                phase="bicycleFinish";contactId=ctx.id;expectedAt=ctx.plan.t;finishFlightBefore=ball:GetAttribute("KickFlight")
                api.busy=false;api.contactRising=ctx.plan.ballVel and ctx.plan.ballVel.Y>0 or false
                api.contactLead=ctx.plan.t-workspace:GetServerTimeNow()
                api.status=plan.nativeFallback and "Bicycle contact scheduled; native goal aim"or "Bicycle contact scheduled; silent goal aim"
                api.bicycleAttempts=(api.bicycleAttempts or 0)+1
                releaseGuide()
                begin(ctx)
            end
            return
        end
        if not api.chain then return end
        local interrupted=not owns and not ownFree and ball:GetAttribute("Possessor")~=0
        local label
        if not api.busy and ownFree then label=finishReady(root,ball)end
        local style=preferences.chainSetupStyle or "Mixed"
        local motion=movement(root);local last=api.lastLaunch and api.lastLaunch.direction
        local turning=last and motion.Magnitude>=10 and (motion.Unit.X*last.X+motion.Unit.Z*last.Z)<.35
        local rainbow=style=="Rainbow"or(style=="Mixed"and (api.touches==0 or turning and os.clock()-(api.lastRainbowAt or -10)>2.5)and motion.Magnitude>=10)
        local action,reason=SetupPolicy.chain({interrupted=interrupted,finish=label~=nil,
            expired=api.deadline~=nil and os.clock()>api.deadline,touches=api.touches,busy=api.busy or Playback.busy(),
            cooling=os.clock()<nextAt,possession=owns,ownFreeBall=ownFree,
            near=flat(ball.Position-root.Position).Magnitude<22,rainbow=rainbow,stopForFinish=false})
        if action=="ready"then api.cancel("Ready for "..label.." - press Shoot");api.holdUntil=os.clock()+3
        elseif action=="stop"then api.cancel(reason)
        elseif action~="wait"then
            local ok,message=perform(action)
            if not ok then api.status=message or "Waiting for a reachable setup";nextAt=os.clock()+(preferences.chainHeaders~=false and .12 or .3)end
        end
        if label and not api.busy then api.status="Chain active; "..label.." available - Shoot to finish"end
    end
    function api.tick()
        if(api.busy or api.chain or api.bicycle or api.checking)and gameplay.controlsReady and not gameplay.controlsReady()then
            api.cancel("Game controls paused; setup stopped");return
        end
        -- InputAction:Fire(true) survives a physical key release on this client.
        -- Retire only our resumed state once Shift is actually up.
        if resumedSprint and not Input:IsKeyDown(Enum.KeyCode.LeftShift)then releaseResumedSprint()end
        if api.checking then return end
        if os.clock()<nextTick then return end
        nextTick=os.clock()+(api.bicycle and .02 or(api.chain or api.stabilizing)and .04 or .1)
        local ok,message=identityCall(function()tick();return true end)
        if not ok then api.cancel(message)end
    end
    function api.guide(dt)
        if not(api.bicycle or api.stabilizing)or api.checking or phase=="bicycleFinish"or not control.active or not access:IsAllowed()then
            if guideManager then releaseGuide()end;return
        end
        if gameplay.controlsReady and not gameplay.controlsReady()then api.cancel("Game controls paused; setup stopped");return end
        local c,root,ball,owns,ownFree=context()
        if c~=actor or not root or not ball or c:GetAttribute("Role")~="Outfield"then releaseGuide();return end
        local manager=c:FindFirstChild("ControllerManager")
        local view=api.bicycle and gameplay.bicycleView(root)
        if not manager then return end
        if api.bicycle and not view then api.cancel("Setup left bicycle range; move in front of goal");return end
        if guideManager~=manager then
            releaseGuide();guideManager=manager;previousFacing=manager.FacingDirection;previousSpeed=manager.BaseMoveSpeed
        end
        guideSpeed=math.min(previousSpeed or manager.BaseMoveSpeed,18)
        manager.BaseMoveSpeed=guideSpeed
        -- Keep normal movement/input until the ball is actually airborne.
        local lifting=api.bicycle and(phase=="airborne"or phase=="contact"and releaseAt~=nil)and ownFree
        if not lifting then
            local velocity=root.AssemblyLinearVelocity;local horizontal=flat(velocity)
            local speed=SetupPolicy.sprintSpeed(horizontal.Magnitude,dt)
            if horizontal.Magnitude>speed then
                horizontal=horizontal.Unit*speed
                root.AssemblyLinearVelocity=Vector3.new(horizontal.X,velocity.Y,horizontal.Z)
            end
            return
        end
        local facing=flat(view.LookVector).Unit
        local direction=(api.bicycleMotion or Vector3.zero)/math.max(manager.BaseMoveSpeed,1)
        if lifting then
            local sim,_,event=BallView.freeSim()
            if sim then
                -- BallView.freeSample extrapolates beyond its visual history.
                -- Predict the real rising/falling arc with native flight rules.
                if not guidePath or event~=guidePathEvent or os.clock()>=(guidePathNext or 0)then
                    guidePath=Kick.Flight.simulate(sim.pos,sim.vel,sim.spin,sim.t,
                        Kick.Flight.params(ball),BallView.groundBallY(sim.pos),1.5)
                    guidePathEvent=event;guidePathNext=os.clock()+.05
                    api.guideForecasts=(api.guideForecasts or 0)+1
                end
                api.guideIntercept=nil
                for lead=.16,1.45,.05 do
                    local point=Kick.Flight.sample(guidePath,sim.t+lead)
                    local height=point.Y-(BallView.groundBallY(point)-.84)
                    if height<=11.5 and height>=8 then
                        local target=point+facing*(Kick.Rules.Bicycle.Reach*math.sin(Kick.Rules.Bicycle.Lean))
                            -facing:Cross(Vector3.yAxis)*Kick.Rules.Bicycle.HipSide
                        local delta=flat(target-root.Position)
                        local x,z=SetupPolicy.bicycleIntercept(delta.X,delta.Z,lead,math.min(20,manager.BaseMoveSpeed))
                        if x then
                            direction=Vector3.new(x,0,z)/math.max(manager.BaseMoveSpeed,1)
                            api.guideIntercept={lead=lead,distance=delta.Magnitude,speed=math.sqrt(x*x+z*z)}
                            break
                        end
                    end
                end
            end
        end
        guideDirection=direction;guideFacing=facing
        manager.MovingDirection=direction;manager.FacingDirection=facing
        if lifting then
            local desired=direction*math.min(manager.BaseMoveSpeed,20)
            local velocity=root.AssemblyLinearVelocity
            local horizontal=flat(velocity):Lerp(desired,.65)
            root.AssemblyLinearVelocity=Vector3.new(horizontal.X,velocity.Y,horizontal.Z)
        end
    end
    function api.recover()
        if not api.chain or api.busy or api.bicycle or os.clock()<(api.recoveryAt or 0)then return false end
        api.recoveryAt=os.clock()+.6;api.recovering=true
        local ok,reason=identityCall(function()return perform("recover")end)
        if not ok then api.recovering=false;api.status=reason or "Waiting for a recovery touch"end
        return ok
    end
    function api.findBicycle(original,parameters)
        if not api.findWindow then return original(parameters)end
        local request=table.clone(parameters)
        request.maxLead=math.min(parameters.maxLead or 1.45,api.findWindow)
        if not api.findRising then return original(request)end
        -- The native outer planner hardcodes 1.45 for bicycles. Limit the
        -- actual finder, preserving its genuine jump/reach validation.
        local first,last
        for lead=request.minLead or .16,request.maxLead,1/60 do
            local point,velocity=request.ballAt(request.now+lead)
            if velocity.Y<=0 then break end
            local height=point.Y-request.pitchY
            if height>=Kick.Rules.Bicycle.MinBallHeight and height<=Kick.Rules.Bicycle.MaxBallHeight then
                first=first or lead;last=lead
            end
        end
        if not first then return nil end
        request.minLead=first;request.maxLead=last
        local result=original(request)
        if result and result.ballVel and result.ballVel.Y>0 then return result end
        return nil
    end
    function api.findHeader(original,parameters)
        if not api.headerWindow then return original(parameters)end
        local request=table.clone(parameters)
        request.maxLead=math.min(parameters.maxLead or 1.2,api.headerWindow)
        local search=api.headerSearch
        if search and search.nativeLob then
            -- Preserve the native Lob finder parameters, including its launch,
            -- carry, preparation and movement solution. Try fixed facing only
            -- if the ordinary manual-style contact cannot be reached.
            local direction=search.direction
            local intent
            if api.headerPending and actor==player.Character then
                local root=rootOf(actor)
                local wanted=root and movement(root)
                if wanted then intent=wanted end
                if wanted and wanted.Magnitude>.1 then direction=wanted.Unit end
            end
            if direction then request.aimDir=direction;request.aimPoint=nil end
            local result=original(request)
            if not result and request.canTurn~=false then
                local fixed=table.clone(request);fixed.canTurn=false
                result=original(fixed)
            end
            if result and direction then
                api.headerDirection=direction
                if intent then api.headerIntent=intent end
                api.headerSearch=table.clone(search);api.headerSearch.direction=direction
            end
            return result
        end
        local wanted
        if search and api.headerPending and actor==player.Character then
            local root=rootOf(actor)
            if root then
                wanted=movement(root)
                local motion=wanted.Magnitude>.1 and wanted.Unit*search.motion.Magnitude or Vector3.zero
                local target=wanted.Magnitude>.1 and wanted.Unit*SetupPolicy.headerTarget(wanted.Magnitude,flat(root.AssemblyLinearVelocity).Magnitude)or Vector3.zero
                search={motion=motion,direction=wanted.Magnitude>.1 and wanted.Unit or search.direction,target=target,vertical=headerLift}
            end
        end
        if search then
            local horizontal=search.motion.Magnitude
            -- Repeat soft touches travel with the player. Turning back toward
            -- the incoming ball rejects otherwise reachable moving headers.
            request.canTurn=false
            request.aimDir=search.direction;request.aimPoint=nil
            request.outLaunch=math.atan2(search.vertical,horizontal)
            request.outSpeed=math.sqrt(horizontal*horizontal+search.vertical*search.vertical)
            if typeof(search.target)=="Vector3"then
                request.target=search.target
                request.topSpeed=math.max(request.topSpeed or 0,search.target.Magnitude)
            end
        end
        local function candidate(p)
            local result=original(p)
            local target=search and search.target
            if result and typeof(target)=="Vector3"and typeof(result.vel)=="Vector3"
                and not SetupPolicy.headerApproach(result.vel.X,result.vel.Z,target.X,target.Z)then
                -- Retry one later contact before accepting a plan that brakes
                -- the run sharply or pulls the player into an earlier turn.
                local retry=table.clone(p)
                retry.minLead=math.max(p.minLead or 0,result.t-p.now+1/30)
                result=retry.minLead<=retry.maxLead and original(retry)or nil
                if result and typeof(result.vel)=="Vector3"
                    and not SetupPolicy.headerApproach(result.vel.X,result.vel.Z,target.X,target.Z)then result=nil end
            end
            return result
        end
        local function lowerContact(p,ceiling)
            if not search or type(p.ballAt)~="function"or type(p.now)~="number"or type(p.pitchY)~="number"then
                return candidate(p)
            end
            local windows=SetupPolicy.headerWindows(p.minLead or .08,p.maxLead or 1.05,function(lead)
                local point=p.ballAt(p.now+lead)
                return point.Y-p.pitchY
            end,ceiling)
            for _,window in ipairs(windows)do
                local scoped=table.clone(p);scoped.minLead=window[1];scoped.maxLead=window[2]
                local point=p.ballAt(p.now+(window[1]+window[2])*.5)
                local horizontal=search.motion.Magnitude
                local vertical=SetupPolicy.headerVertical(point.Y-p.pitchY,
                    Kick.Flight.params(BallView.getBall()).gravity,horizontal,false)
                scoped.outLaunch=math.atan2(vertical,horizontal)
                scoped.outSpeed=math.sqrt(horizontal*horizontal+vertical*vertical)
                local found=candidate(scoped)
                if found then return found end
            end
        end
        local result=lowerContact(request)
        if not result and search then
            -- Preserve the working camera-steered contact first, then allow
            -- the native free-facing search when a turn needs it.
            local turning=table.clone(request)
            turning.canTurn=true
            result=lowerContact(turning)
        end
        if not result and search and type(request.ballAt)=="function"and type(request.now)=="number"and type(request.pitchY)=="number"then
            -- A high incoming rainbow may have no lower reachable interception.
            -- Rescue it with a real header; its adaptive outgoing lift brings
            -- the following touch back down instead of lofting it higher again.
            result=lowerContact(request,13.6)
            if not result then
                local turning=table.clone(request);turning.canTurn=true
                result=lowerContact(turning,13.6)
            end
        end
        if result and wanted then
            -- Accept a new outgoing direction only after its actual contact
            -- geometry passed the native finder. Never steer the player here.
            api.headerMotion=search.motion;api.headerDirection=search.direction
            api.headerSearch=search;api.headerIntent=wanted
        end
        return result
    end
    function api.feedback()
        local prediction=api.prediction
        local text=api.status.."\n\nChain  "..(api.chain and "On"or "Off").." / "..api.touches.." touches"
        text..="\nHeaders  "..(api.headers or 0).." / Recoveries  "..(api.recoveries or 0)
        text..="\nIn a row  "..(api.chain and(api.headerStreak or 0)or 0).." / Best  "..(api.bestHeaderStreak or 0)
        if api.bicycle then text..="\nSelf-bicycle  Active"end
        if prediction then text..=string.format("\n\nLob height  %.1f studs\nReturn in  %.1f s\nForward  %.1f studs",prediction.height,prediction.dropTime,prediction.distance)end
        if control.autoplay then text..="\n\nDribble: "..control.autoplay.dribbleStatus end
        if preferences.autoTricks then text..="\nTricks: "..(control.trickStatus or "Waiting")end
        if control.trickExtras then text..="\nFinish: "..(preferences.finishChoice or "Auto").."\n"..control.trickExtras.status end
        return text
    end
    function api.cleanup()api.cancel("Setup unloaded");releaseResumedSprint();api.holdUntil=0 end
    return api
end

end)()
local newSoccerTrickExtras = (function()
-- Extra manual controls; accepted self-bicycle timing remains in SoccerSelfSetup.
return function(control,preferences,access,core,services)
    local api={status="Ready",combo=false}
    local generation=0
    local function blocked()return services.typing()or services.controlsReady and not services.controlsReady()end
    local held,comboActor,comboDeadline,comboContext,nextPlan
    local function finish(status)
        generation+=1;api.combo=false;api.planning=false;control.extraActive=false
        api.manualAerial=false;api.aerialChoice=nil;control.manualAerialActive=false
        control.pendingTrickPlan=nil
        control.pendingBicycleAim=nil
        core.comboHandoff=false;held=nil;api.status=status or "Ready"
    end
    function api.cancel(status)
        if comboContext and not api.struck then services.cancelContact(comboContext)end
        if api.combo or api.starting then core.cancel(status)end
        api.starting=false
        comboContext=nil;finish(status)
    end
    function api.lobDown()
        if held or api.combo or blocked()then return end
        held={at=services.clock(),actor=services.character(),fired=false}
        api.status="Tap for a quick pop; hold for a high setup"
    end
    function api.lobUp()
        local request=held;held=nil
        if not request or request.fired or request.actor~=services.character()or blocked()or not access:IsAllowed()then return end
        local ticket=generation
        services.spawn(function()if ticket==generation and control.active and request.actor==services.character()and not blocked()then core.run("lob",{vertical=30})end end)
    end
    function api.flick()
        if api.flickChecking then return false end
        if services.clock()<(api.flickReady or 0)or core.busy or core.bicycle or core.chain or api.combo
            or blocked()or services.busy()then return false end
        api.flickChecking=true;local actor=services.character();local ticket=generation
        local checked,allowed=pcall(function()return access:Guard()end);api.flickChecking=false
        if ticket~=generation or not control.active or actor~=services.character()then return false end
        if not checked or not allowed then api.status="Validate your ZeroH key";return false end
        local context=services.context()
        if not context or not context.owns or not context.outfield then api.status="Get possession as an outfield player";return false end
        if core.busy or core.bicycle or core.chain or api.combo or services.busy()or blocked()then api.status="Wait for the current move";return false end
        if services.clock()<(api.flickReady or 0)then return false end
        local input=services.moveInput()
        local direction=math.abs(input.X)>math.abs(input.Y)and(input.X<0 and "Left"or "Right")or(input.Y<0 and "Down"or "Up")
        local ok,label=pcall(services.flick,direction,context.speed)
        api.flickReady=services.clock()+.45
        api.status=ok and label and("Native "..label)or "Move is not ready; keep possession"
        return ok and label~=nil
    end
    local function startSequence(kind,manual)
        if api.combo or api.starting then api.cancel("Aerial combo stopped");return true end
        if manual and(core.busy or core.chain or core.bicycle)then api.status="Finish or stop your current setup first";return false end
        if blocked()then api.status="Game controls paused";return false end
        api.cancel("Starting aerial setup")
        api.starting=true;api.manualAerial=manual;control.manualAerialActive=manual
        control.extraActive=manual;local ticket=generation
        local ran,ok=pcall(core.run,kind)
        if ticket~=generation or not control.active then return false end
        api.starting=false
        if not ran or not ok then finish(core.status or "Aerial setup unavailable");return false end
        core.comboHandoff=true;control.extraActive=true;api.combo=true;api.struck=false;api.attempts=0
        api.manualAerial=manual;control.manualAerialActive=manual
        comboActor=services.character();comboDeadline=services.clock()+5;nextPlan=0
        api.status=manual and "Setup started: choose Header or Volley"or "Rainbow: waiting for the released ball"
        return true
    end
    function api.startCombo()return startSequence("rainbow",false)end
    function api.startAerial()
        if api.manualAerial and api.combo then api.cancel("Aerial combo stopped");return true end
        if not preferences.aerialCombos then api.status="Turn on aerial combinations";return false end
        return startSequence(preferences.aerialSetup=="Rainbow"and "rainbow"or "lob",true)
    end
    function api.chooseAerial(kind)
        if kind~="Header"and kind~="Volley"then return false end
        if not(api.combo or api.starting)or not api.manualAerial or api.aerialChoice or comboContext or api.planning then return false end
        if blocked()or not access:IsAllowed()then api.cancel("Aerial choice interrupted");return false end
        api.aerialChoice={manual=true,finish=kind,curveMode=preferences.aerialCurveMode or "Auto",
            strength=preferences.aerialCurveStrength or 55}
        api.status=kind.." selected: waiting for a legal airborne contact"
        return true
    end
    function api.aerialFeedback()
        local choice=api.aerialChoice
        local text=api.status.."\n\nSetup  "..(preferences.aerialSetup or "Lob")
            .."\nFinish  "..(choice and choice.finish or "Your choice")
            .."\nCurve  "..(choice and choice.curveMode or preferences.aerialCurveMode or "Auto")
            .."\nStrength  "..tostring(choice and choice.strength or preferences.aerialCurveStrength or 55)
            .."\n\nChoose one finish. Your normal movement stays in control."
        if control.binding then text..="\n\n"..(control.cycleStatus or "Press a unique shortcut. Escape cancels.")end
        return text
    end
    function api.afterStrike(from,velocity,spin,family,at)
        if api.combo and comboContext and comboContext.family.name==family
            and(not services.matchesStrike or services.matchesStrike(comboContext,from,at))then
            api.struck=true;api.completed=(api.completed or 0)+1
            core.cancel("Aerial finish released")
            comboContext=nil;finish("Aerial finish released: "..family)
        end
    end
    function api.tick()
        if not control.active then api.cancel("Controls unloaded");return end
        if blocked()then
            if api.combo or api.starting or held then api.cancel("Game controls paused")end
            return
        end
        if held then
            if held.actor~=services.character()or blocked()or not access:IsAllowed()then held=nil
            elseif not held.fired and services.clock()-held.at>=.28 then
                held.fired=true;local ticket=generation;local actor=held.actor
                services.spawn(function()if ticket==generation and control.active and actor==services.character()and not blocked()then core.run("lob",{vertical=42})end end)
            end
        end
        if not api.combo then
            if preferences.airRecovery and core.chain and not core.busy and services.clock()>=(api.recoveryReady or 0)then
                api.recoveryReady=services.clock()+.2
                local context=services.context()
                if context and context.ownFree and context.outfield and services.needsRecovery(context)then
                    services.recover()
                end
            end
            return
        end
        if api.manualAerial and not preferences.aerialCombos then api.cancel("Aerial combinations disabled");return end
        if not access:IsAllowed()or services.character()~=comboActor or control.cycling or blocked()then api.cancel("Rainbow combo interrupted");return end
        local context=services.context()
        if not context or not context.outfield or context.enemyOwned then api.cancel("Rainbow combo lost possession");return end
        if services.clock()>comboDeadline then api.cancel("No reachable finish; move under your ball and retry");return end
        if api.manualAerial and not api.aerialChoice then return end
        if comboContext and services.serverTime()>comboContext.plan.t+.45 then
            services.cancelContact(comboContext);comboContext=nil
            control.pendingTrickPlan=nil;control.pendingBicycleAim=nil
            if api.attempts>=3 then api.cancel("Finish missed; press again with your nearby ball");return end
            nextPlan=services.clock()+.12;api.status="Contact missed; finding a fresh finish"
        end
        if comboContext or api.planning or core.busy or not context.ownFree or services.clock()<nextPlan
            or services.readyFinish and not services.readyFinish()then return end
        api.planning=true;local ticket=generation;nextPlan=services.clock()+.12
        local choice=api.aerialChoice
        services.spawn(function()
            local ok,plan=pcall(services.planFinish,choice)
            if ticket~=generation or not api.combo or not control.active then return end
            api.planning=false
            if not ok or not plan then api.status="Waiting for a reachable "..(choice and choice.finish or preferences.finishChoice or "Auto").." finish";return end
            if choice and not services.matchesAerialFamily(choice.finish,plan.family)then
                api.status="Waiting for the selected "..choice.finish.." contact";return
            end
            local fresh=services.context()
            if not access:IsAllowed()or services.character()~=comboActor or blocked()
                or not fresh or not fresh.outfield or not fresh.ownFree or fresh.enemyOwned then api.cancel("Rainbow combo interrupted");return end
            if plan.plan.t-services.serverTime()<.16 then api.status="Contact moved; finding a fresh finish";return end
            comboContext=plan;api.attempts+=1;api.status="Aerial finish: "..plan.family.label
            local started,result=pcall(services.beginContact,plan)
            if not started or result==false then api.cancel("Finish unavailable; retry with your nearby ball")end
        end)
    end
    function api.cleanup()api.cancel("Controls unloaded")end
    return api
end

end)()
local AerialPolicy = (function()
-- Player-selected shape constraints; native families and contact limits remain authoritative.
local Policy={}
function Policy.curves(mode,strength,maximum)
    maximum=type(maximum)=="number"and maximum==maximum and maximum or 0
    local cap=math.clamp(maximum-5,0,70)
    strength=tonumber(strength)or 55
    if strength~=strength or strength==math.huge or strength==-math.huge then strength=55 end
    local value=math.clamp(strength,0,cap)
    if mode=="Straight"or value==0 then return {0}end
    -- Native flight tests: positive spin bends left relative to launch direction.
    if mode=="Left"then return {value}end
    if mode=="Right"then return {-value}end
    return {0,value,-value,value*.5,-value*.5}
end
function Policy.matches(choice,family)
    if type(family)~="table"then return false end
    if choice=="Volley"then return family.name=="Volley"or family.name=="SideVolley"end
    if choice=="Header"then return family.header==true and family.bicycle~=true end
    return false
end
return Policy

end)()
local newSoccerAutoplay = (function()
-- Native movement, dive and skill actions; no remotes, teleports or cooldown overrides.
return function(control,preferences,access)
    local Players=game:GetService("Players")
    local Run=game:GetService("RunService")
    local Input=game:GetService("UserInputService")
    local Collection=game:GetService("CollectionService")
    local player=Players.LocalPlayer
    local shared=game.ReplicatedStorage.Shared.Game
    local client=player.PlayerScripts.Client.Game
    local Mannequin=require(client.MannequinClient)
    local BallView=require(client.BallView)
    local Dribble=require(client.DribbleClient)
    local KeeperRules=require(shared.KeeperRules)
    local GoalLine=require(shared.GoalLine)
    local Kick=require(shared.Kick)
    local Skill=require(shared.SkillMoves)
    local Playback=require(client.SkillMoves.Playback)
    local PokeLegs=require(shared.MannequinAnimation.PokeLegs)
    local Dives=require(shared.KeeperDives)
    local Camera=require(client.GameCamera)
    local api={keeperStatus="Off",dribbleStatus="Off",dives=0,moves=0}
    local target,updated,appliedManager,appliedDirection,appliedFacing,previousFacing
    local nextMove,nextDive=0,0
    local lastDiveFlight
    local challenged=setmetatable({},{__mode="k"})
    local trackedMotion=setmetatable({},{__mode="k"})
    local keeperFaults,dribbleFaults=0,0
    local keeperElapsed=0
    local renderName="ZeroH Soccer keeper movement"
    local function flat(v)return Vector3.new(v.X,0,v.Z)end
    local function rootOf(model)return model and (model:FindFirstChild("Root")or model.PrimaryPart)end
    local function ownsBall(character,ball)
        local id=character and character:GetAttribute("DribbleId")
        return ball and type(id)=="number"and id~=0 and ball:GetAttribute("Possessor")==id or false
    end
    local function manualInput()
        local context=player.PlayerScripts:FindFirstChild("Mannequin")
        local move=context and context:FindFirstChild("Move")
        if move then local ok,state=pcall(function()return move:GetState()end)
            if ok and typeof(state)=="Vector2"and state.Magnitude>.12 then return true end
        end
        return Input:GetFocusedTextBox()~=nil
    end
    local function findUpvalue(fn,name)
        for _,value in pairs(debug.getupvalues(fn))do
            if type(value)=="function"and debug.info(value,"n")==name then return value end
        end
    end
    local function dive(kind,offset,face)
        if kind=="Jump"then return Mannequin.keeperJump() end
        local stick=findUpvalue(Mannequin.keeperDiveTo,"stickDive")
        local key=stick and findUpvalue(stick,"keeperKeyDive")
        if not key then return false end
        for _,fn in pairs(debug.getupvalues(key))do
            if type(fn)=="function"then return fn(kind,offset,face) end
        end
        return false
    end
    function api.canRejoin(team,keeper)
        local lobby=workspace:FindFirstChild("Lobby")
        local character=player.Character
        local count=lobby and lobby:GetAttribute(team)
        local other=lobby and lobby:GetAttribute(team=="Red"and "Blue"or "Red")
        local capacity=lobby and lobby:GetAttribute("TeamCap")
        return SoccerAutomationPolicy.canRejoin({known=type(count)=="number"and type(other)=="number",
            count=count,otherCount=other,capacity=type(capacity)=="number"and capacity or nil,
            even=lobby and lobby:GetAttribute("TeamsEven")==true,
            gap=math.max(1,tonumber(lobby and lobby:GetAttribute("TeamsEvenGap"))or 1),
            inMatch=character and character:GetAttribute("Team")==team,
            keeper=keeper,keeperJoin=lobby and lobby:GetAttribute("TeamsKeeperJoin")==true,
            keeperTaken=lobby and lobby:GetAttribute(team.."Keeper")==true,
            alreadyKeeper=character and character:GetAttribute("Role")=="Goalkeeper"})
    end
    local function ownGoal(character)
        local side=KeeperRules.ownSide(character:GetAttribute("Team"))
        if not side then return end
        for _,goal in ipairs(GoalLine.goals())do if goal.side==side then return goal end end
    end
    local function intercept(path,line,side)
        for index=2,path.n do
            local a,b=path.pos[index-1],path.pos[index]
            if (a.X-line)*side<=0 and (b.X-line)*side>0 then
                local ratio=(line-a.X)/(b.X-a.X)
                return a:Lerp(b,ratio),(index-2+ratio)*Kick.Flight.STEP
            end
        end
    end
    local function keeperStep()
        target=nil
        if not preferences.autoKeeper then keeperFaults=0;api.keeperStatus="Off";return end
        local character=player.Character
        local root=rootOf(character)
        if not root or character:GetAttribute("Role")~="Goalkeeper"then api.keeperStatus="Join as goalkeeper";return end
        local ball=BallView.getBall()
        local goal=ownGoal(character)
        if not ball or not goal then api.keeperStatus="Waiting for the pitch";return end
        if ownsBall(character,ball)or Mannequin.keeperBusy()then api.keeperStatus="Holding the ball";return end
        local manual=manualInput()
        local animator=Mannequin.getAnimator(character)
        if character:GetAttribute("BodyState")~="Animated"or not animator or (animator.body and animator.body.active)then
            api.keeperStatus="Recovering";return
        end
        local position,velocity=BallView.freeState()
        if typeof(position)~="Vector3"then position=ball.Position end
        velocity=typeof(velocity)=="Vector3"and velocity or Vector3.zero
        local ground=BallView.groundBallY(position)-.84
        local depth=math.clamp(math.abs(position.X-goal.lineX)*.055,4,9)
        local defendX=goal.lineX-goal.side*depth
        local dx=math.max(5,math.abs(position.X-goal.lineX))
        local z=goal.z+math.clamp((position.Z-goal.z)*depth/dx,-goal.halfWidth*.78,goal.halfWidth*.78)
        local closeDistance=flat(position-root.Position).Magnitude
        if closeDistance<=6.5 and position.Y-ground<3 and os.clock()>=nextDive and Mannequin.keeperReady()then
            local owner=ball:GetAttribute("Possessor")
            local opponent=false
            for _,model in ipairs(Collection:GetTagged("MannequinCharacter"))do
                if type(owner)=="number"and owner~=0 and model:GetAttribute("DribbleId")==owner
                    and model:GetAttribute("Team")~=character:GetAttribute("Team")and model:GetAttribute("Role")~="Goalkeeper"then opponent=true;break end
            end
            if control.active and preferences.autoKeeper and SoccerAutomationPolicy.smother({ready=true,opponent=opponent,distance=closeDistance,
                height=position.Y-ground,cooling=false})and type(Mannequin.smother)=="function"then
                local offset=flat(position-root.Position)
                if offset.Magnitude>.05 then
                    Mannequin.smother(character,offset.Unit)
                    nextDive=os.clock()+.2
                    if animator.body and animator.body.active then
                        api.dives+=1;nextDive=os.clock()+.75;api.keeperStatus="Close-range smother";return
                    end
                end
            end
        end
        local crossing,flightTime,path
        local state=BallView.freeSim()
        local free=ball:GetAttribute("Possessor")==0 and state~=nil
        if free and velocity.X*goal.side>2 then
            path=Kick.Flight.simulate(state.pos,state.vel,state.spin,0,Kick.Flight.params(ball),BallView.groundBallY(position),2)
            local goalPoint=intercept(path,goal.lineX,goal.side)
            if goalPoint and math.abs(goalPoint.Z-goal.z)<goal.halfWidth+.84
                and goalPoint.Y-ground<goal.height+.84 then
                crossing,flightTime=intercept(path,defendX,goal.side)
                if not crossing then crossing,flightTime=intercept(path,root.Position.X,goal.side)end
                if not crossing then crossing,flightTime=intercept(path,goal.lineX,goal.side)end
            end
        end
        if crossing then z=math.clamp(crossing.Z,goal.z-goal.halfWidth+1,goal.z+goal.halfWidth-1)end
        target=Vector3.new(defendX,root.Position.Y,z)
        updated=os.clock()
        api.target=target;api.predictedPoint=crossing;api.flightTime=flightTime
        if manual then target=nil end
        local height=crossing and crossing.Y-ground or 0
        local lateral=crossing and crossing.Z-root.Position.Z or 0
        local kind=height<2.8 and "Low"or height>6.5 and "High"or "Mid"
        local tr=Dives.track(kind)
        local lead=math.clamp(tr and tr.touch or .45,.25,.8)
        -- Walking handles small lateral errors; leave the dive for the final reachable window.
        if math.abs(lateral)<3 then lead=math.min(lead,.28)end
        local flight=ball:GetAttribute("KickFlight")
        local action,status=SoccerAutomationPolicy.keeper({ready=Mannequin.keeperReady(),manual=false,
            busy=os.clock()<nextDive or (flight~=nil and flight==lastDiveFlight),ownsBall=false,
            threat=crossing~=nil,time=flightTime or 0,lead=lead,lateral=lateral,height=height})
        api.keeperStatus=manual and not crossing and "Manual position; automatic saves ready"or status
        if not action or not control.active or not preferences.autoKeeper or not access:IsAllowed()then return end
        local offset=flat(crossing-root.Position)
        local face=Vector3.new(-goal.side,0,0)
        if offset.Magnitude<.1 then offset=face end
        local before=animator.body and animator.body.active
        local result=dive(action,offset.Unit,face)
        local started=result==true or (not before and animator.body and animator.body.active)
        if started then
            api.dives+=1;lastDiveFlight=flight;nextDive=os.clock()+.75
            api.keeperStatus=action.." save attempt";target=nil
        else nextDive=os.clock()+.2 end
    end
    local function opponentRoots(character)
        local result={}
        local team=character:GetAttribute("Team")
        for _,model in ipairs(Collection:GetTagged("MannequinCharacter"))do
            local root=rootOf(model)
            if model~=character and root and model:GetAttribute("Team")and model:GetAttribute("Team")~=team then
                local now=os.clock()
                local previous=trackedMotion[root]
                local velocity=flat(root.AssemblyLinearVelocity)
                if previous and now-previous.at>=.08 then
                    local measured=flat(root.Position-previous.position)/(now-previous.at)
                    if measured.Magnitude>40 then measured=measured.Unit*40 end
                    if velocity.Magnitude<1 then velocity=measured end
                end
                trackedMotion[root]={at=now,position=root.Position}
                table.insert(result,{model=model,root=root,velocity=velocity})
            end
        end
        return result
    end
    local function escapeScore(root,gesture,speed,opponents)
        local name,mirror=Skill.forGesture(gesture,speed>Skill.SPRINT_SPEED)
        name=name and Skill.forSpeed(name,speed)
        if name and Camera.isLocked()then name=Skill.forLock(name)end
        local tr=name and Skill.track(name)
        if not tr then return 0 end
        local side=Skill.side(tr,mirror)
        local initial=Skill.rootAt(tr,side,0)
        local clearance=20
        local start=root.Position
        local ball=BallView.getBall()
        local ballStart=ball and ball.Position
        local field=workspace:FindFirstChild("Field_Roblox")
        local lines=field and field:FindFirstChild("FieldLines")
        local ray=RaycastParams.new();ray.FilterType=Enum.RaycastFilterType.Exclude
        local excluded={player.Character}
        for _,other in ipairs(opponents)do table.insert(excluded,other.model)end
        if ball then table.insert(excluded,ball)end
        ray.FilterDescendantsInstances=excluded
        for _,t in ipairs({.18,.3,.45,.6})do
            local delta=Skill.rootAt(tr,side,math.min(t,tr.duration))-initial
            local world=root.CFrame:VectorToWorldSpace(delta)
            local future=start+world
            if lines and lines:IsA("BasePart")then
                local localPoint=lines.CFrame:PointToObjectSpace(future)
                if math.abs(localPoint.X)>lines.Size.X*.5-2 or math.abs(localPoint.Z)>lines.Size.Z*.5-2 then return 0 end
            end
            if world.Magnitude>.3 and workspace:Raycast(start,world,ray)then return 0 end
            for _,other in ipairs(opponents)do
                clearance=math.min(clearance,flat(future-(other.root.Position+other.velocity*t)).Magnitude)
            end
        end
        -- Native skill touches can leave the ball exposed even when the avatar
        -- has escaped. Align their relative offsets to the current possession.
        if ballStart and typeof(side.ballIn)=="Vector3"then
            for _,touch in ipairs(side.touches or {})do
                local t=touch.t
                if type(t)=="number"and t>0 and t<=.7 and typeof(touch.at)=="Vector3"then
                    local futureBall=ballStart+root.CFrame:VectorToWorldSpace(touch.at-side.ballIn)
                    local body=start+root.CFrame:VectorToWorldSpace(Skill.rootAt(tr,side,t)-initial)
                    local height=futureBall.Y-(BallView.groundBallY(futureBall)-.84)
                    for _,other in ipairs(opponents)do
                        local enemy=other.root.Position+other.velocity*t
                        clearance=math.min(clearance,SoccerAutomationPolicy.escapeClearance(
                            flat(body-enemy).Magnitude,flat(futureBall-enemy).Magnitude,height,PokeLegs.MAX_HEIGHT))
                    end
                end
            end
        end
        return clearance
    end
    local function dribbleStep()
        if not preferences.autoDribble then dribbleFaults=0;api.dribbleStatus="Off";return end
        if control.selfSetup and control.selfSetup.blocksFinishes()then api.dribbleStatus="Self setup in progress";return end
        local character=player.Character
        local root=rootOf(character)
        local ball=BallView.getBall()
        if not root or not ownsBall(character,ball)or character:GetAttribute("Role")=="Goalkeeper"then
            api.dribbleStatus="Waiting for possession";return
        end
        api.possessionSamples=(api.possessionSamples or 0)+1
        if Playback.busy()or os.clock()<nextMove or Input:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)then
            api.dribbleStatus="Letting the current action finish";return
        end
        local animator=Mannequin.getAnimator(character)
        if not animator or character:GetAttribute("BodyState")~="Animated"or not Dribble.kickState()then return end
        local speed=flat(root.AssemblyLinearVelocity).Magnitude
        api.speed=speed
        if speed<Skill.MIN_SPEED then api.dribbleStatus="Move with the ball to evade";return end
        local opponents=opponentRoots(character)
        api.nearestOpponent=nil
        local threat,bestTime
        for _,other in ipairs(opponents)do
            local relative=flat(other.root.Position-ball.Position)
            local motion=other.velocity-flat(root.AssemblyLinearVelocity)
            local d=relative.Magnitude
            local closing=d>.01 and -relative.Unit:Dot(motion)or 0
            local t=motion.Magnitude>.1 and math.clamp(-relative:Dot(motion)/motion:Dot(motion),0,.9)or .9
            local miss=(relative+motion*t).Magnitude
            local anim=Mannequin.getAnimator(other.model)
            local bodyState=other.model:GetAttribute("BodyState")
            local sliding=bodyState=="Slide"or bodyState=="Sliding"or
                (anim and anim.body and anim.body.active and anim.body.mode=="Slide")
            local poking=anim and PokeLegs.active(anim)
            if poking then t=.14;miss=(relative+motion*t).Magnitude end
            if not api.nearestOpponent or d<api.nearestOpponent.distance then
                api.nearestOpponent={distance=d,closing=closing,time=t,miss=miss}
            end
            local attacking,horizon,maxMiss=SoccerAutomationPolicy.dribbleThreat({sliding=sliding,poking=poking,
                closing=closing,distance=d,time=t,miss=miss})
            if attacking
                and (not challenged[other.model]or os.clock()-challenged[other.model]>2)
                and (not bestTime or t<bestTime)then
                threat=other;bestTime=t;threat.miss=miss;threat.sliding=sliding;threat.maxMiss=maxMiss;threat.horizon=horizon
            end
        end
        if not threat then api.dribbleStatus="No approaching tackle";return end
        api.threatsSeen=(api.threatsSeen or 0)+1
        local choices={}
        for _,dir in ipairs({"Left","Right"})do
            local best
            for _,kind in ipairs({"Flick","Hold","Elastico"})do
                local gesture={kind=kind,dir=dir}
                local score=escapeScore(root,gesture,speed,opponents)
                if not best or score>best.score then best={gesture=gesture,score=score}end
            end
            choices[dir]=best
        end
        local left,right=choices.Left.score,choices.Right.score
        api.lastEscape={left=left,right=right,time=bestTime,sliding=threat.sliding}
        local gesture,status=SoccerAutomationPolicy.dribble({ownsBall=true,ready=true,busy=false,cooling=false,
            threat=true,time=bestTime,miss=threat.miss,maxMiss=threat.maxMiss,horizon=threat.horizon,
            left=left,right=right,sliding=threat.sliding})
        api.dribbleStatus=status
        if not gesture or not control.active or not preferences.autoDribble or not access:IsAllowed()then return end
        gesture=choices[gesture.dir].gesture
        local label=Playback.request(gesture,speed)
        nextMove=os.clock()+.4
        if label then
            api.moves+=1;challenged[threat.model]=os.clock();nextMove=os.clock()+1.1
            api.dribbleStatus=status.." / "..label
        end
    end
    function api.step()
        if not control.active or not access:IsAllowed()or control.cycling or Input:GetFocusedTextBox()then target=nil;return end
        if control.controlsReady and not control.controlsReady()then target=nil;api.dribbleStatus="Game controls paused";return end
        local previousIdentity=type(getthreadidentity)=="function"and getthreadidentity()or nil
        if previousIdentity and type(setthreadidentity)=="function"then setthreadidentity(2)end
        if dribbleFaults<3 or not preferences.autoDribble then
            local ok,message=pcall(dribbleStep)
            if not ok then dribbleFaults+=1;control.lastAutomationError=tostring(message)
                api.dribbleStatus="Dribble paused; toggle off and on to retry"end
        end
        if previousIdentity and type(setthreadidentity)=="function"then setthreadidentity(previousIdentity)end
    end
    function api.fastStep(dt)
        keeperElapsed+=dt
        if keeperElapsed<.04 then return end
        keeperElapsed=0
        if not control.active or not access:IsAllowed()or control.cycling or Input:GetFocusedTextBox()then target=nil;return end
        if control.controlsReady and not control.controlsReady()then target=nil;api.keeperStatus="Game controls paused";return end
        if keeperFaults>=3 and preferences.autoKeeper then return end
        local identity=type(getthreadidentity)=="function"and getthreadidentity()or nil
        if identity and type(setthreadidentity)=="function"then setthreadidentity(2)end
        local ok,message=pcall(keeperStep)
        if identity and type(setthreadidentity)=="function"then setthreadidentity(identity)end
        if not ok then keeperFaults+=1;target=nil;control.lastAutomationError=tostring(message)
            api.keeperStatus="Keeper paused; toggle off and on to retry"end
    end
    local function releaseMovement()
        local manager,direction,facing,oldFacing=appliedManager,appliedDirection,appliedFacing,previousFacing
        appliedManager,appliedDirection,appliedFacing,previousFacing=nil,nil,nil,nil
        if manager and manager.Parent then
            pcall(function()if manager.MovingDirection==direction then manager.MovingDirection=Vector3.zero end end)
            pcall(function()if facing and manager.FacingDirection==facing then manager.FacingDirection=oldFacing end end)
        end
    end
    function api.releaseControls()target=nil;releaseMovement()end
    Run:BindToRenderStep(renderName,Enum.RenderPriority.Input.Value+7,function()
        if not target or not preferences.autoKeeper or not control.active or os.clock()-(updated or 0)>.3
            or manualInput()or not access:IsAllowed()or control.controlsReady and not control.controlsReady()then releaseMovement();return end
        local character=player.Character
        local root=rootOf(character)
        local manager=character and character:FindFirstChild("ControllerManager")
        if not root or not manager or character:GetAttribute("Role")~="Goalkeeper"or character:GetAttribute("BodyState")~="Animated"then
            releaseMovement();return
        end
        local delta=flat(target-root.Position)
        local direction=delta.Magnitude>.65 and delta.Unit*math.clamp(delta.Magnitude/3,.2,1)or Vector3.zero
        if Mannequin.limitMove then direction=Mannequin.limitMove(character,direction)end
        local side=KeeperRules.ownSide(character:GetAttribute("Team"))
        if appliedManager~=manager then releaseMovement();previousFacing=manager.FacingDirection end
        appliedFacing=Vector3.new(-side,0,0)
        manager.MovingDirection=direction;manager.FacingDirection=appliedFacing
        appliedManager,appliedDirection=manager,direction
    end)
    function api.feedback(kind)
        if kind=="Keeper"then return string.format("%s\n\nSave attempts  %d\n\nManual movement controls positioning; saves stay automatic.\n\nRecovery stays native.",api.keeperStatus,api.dives)end
        return string.format("%s\n\nEvasive moves  %d\n\nOne response per threat; native skill recovery.\n\nZ/C: side chop\nX: cutback (sprint: knock-on)\nXX: rainbow",api.dribbleStatus,api.moves)
    end
    function api.cleanup()target=nil;Run:UnbindFromRenderStep(renderName);releaseMovement()end
    return api
end

end)()
	-- Real Ragdoll Soccer, universe 10770730129. Bundled by the Hub builder.
	assert(game.GameId == 10770730129, "Join the real Ragdoll Soccer first.")
	local Players = game:GetService("Players")
	local Input = game:GetService("UserInputService")
	local Run = game:GetService("RunService")
	local GuiService=game:GetService("GuiService")
	local player = Players.LocalPlayer
	local shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
	local gameModules = shared:WaitForChild("Game")
	local client = player.PlayerScripts:WaitForChild("Client"):WaitForChild("Game")
	local clientScript = client:WaitForChild("KickClient")
	local Kick = require(gameModules.Kick)
	local ballRadius = require(gameModules.Dribble).Rules.BALL_RADIUS
	local DribbleRules=require(gameModules.Dribble).Rules
	local PokeLegs=require(gameModules.MannequinAnimation.PokeLegs)
	local Mannequin=require(client.MannequinClient)
	local Collection=game:GetService("CollectionService")
	local Net = require(shared.Net)
	local MatchLink = require(gameModules.MatchLink)
	local BallView = require(client.BallView)
	local DribbleClient=require(client.DribbleClient)
	local GameSettings
	pcall(function()GameSettings=require(client.Settings)end)
	local BallPath=require(gameModules.Dribble).BallPath
	local env = getgenv()
	if env.ZeroHRealSoccerControl then env.ZeroHRealSoccerControl.cleanup() end
	local control = { active = true, status = "Ready", candidates = 0, assisted = 0, cycleStatus = "Ready" }
	control.skillsRevision="2026-12-07-native-render-preview-59"
	env.ZeroHRealSoccerControl = control
	local connections = {}
	function control.controlsReady()
	    local context=player.PlayerScripts:FindFirstChild("Mannequin")
	    local move=context and context:FindFirstChild("Move")
	    return context~=nil and move~=nil and (not context:IsA("InputContext")or context.Enabled)
	        and move.Enabled and not GuiService.MenuIsOpen and Input:GetFocusedTextBox()==nil
	end
	local opponentIndex=newSoccerOpponentIndex(workspace,Collection,task)
	local shotEpoch=0
	local autoplay
	local selfSetup
	local trickExtras
	local bicyclePlan,bicycleSolve
	local pending, cached, workerBusy
	local shotCache=SoccerShotCache.new(os.clock,128)
	local shotBudget=SoccerShotBudget.new(os.clock,task.wait,.001)
	control.shotBudget=shotBudget
	local planBank={}
	local trajectory
	local legitRandom=Random.new()
	local legitDirector=LegitPolicy.new(function()return legitRandom:NextNumber()end)
	local function invalidateLegitPlans()
	    shotEpoch+=1;pending=nil;cached=nil;table.clear(planBank);shotBudget:invalidate()
	end
	function control.setLegitMode(enabled)
	    preferences.legitMode=enabled==true
	    legitDirector:clear();invalidateLegitPlans()
	    control.lastPlan=nil
	    control.status=enabled and "Legit mode: mouse-guided, keeper-aware shot variety"or "Optimal scoring mode ready"
	end
	local function savePlan(plan,complete)
	    if plan.preview then control.previewPlan=plan end
	    plan.complete=complete==true
	    planBank[#planBank+1]=plan
	    if #planBank>12 then table.remove(planBank,1)end
	end
	local aimedTargets={}
	local lastTeam, nextCycle = nil, 0
	local nextTrick,lastTrickFlight=0,nil
	local trickRoot,trickPlanner,trickBegin
	local capturingKey = false
	local opponentMotion=setmetatable({},{__mode="k"})
	local function velocityOf(root)
	    local now=os.clock()
	    local previous=opponentMotion[root]
	    if not previous then
	        previous={at=now,position=root.Position,velocity=root.AssemblyLinearVelocity};opponentMotion[root]=previous
	    elseif now-previous.at>=.08 then
	        local measured=(root.Position-previous.position)/(now-previous.at)
	        if measured.Magnitude>40 then measured=measured.Unit*40 end
	        previous.position=root.Position;previous.at=now
	        previous.velocity=previous.velocity:Lerp(measured,.65)
	    end
	    local physical=root.AssemblyLinearVelocity
	    return physical.Magnitude>1 and physical or previous.velocity
	end
	
	local function native(name)
	    for _, fn in ipairs(filtergc("function", { Name = name }, false)) do
	        local ok, environment = pcall(getfenv, fn)
	        if ok and environment.script == clientScript then return fn end
	    end
	end
	assert(type(hookfunction) == "function" and type(filtergc) == "function", "This executor cannot bind the shot assist.")
	local registry = env.ZeroHRealSoccerHooks
	local aimFunction = registry and registry.clientScript == clientScript and registry.target
	    or assert(native("aimNow"), "Waiting for the game's aiming controls.")
	local attackedMouths = assert(native("attackedMouths"), "Waiting for the game's goal geometry.")
	if not registry or registry.target ~= aimFunction then
	    registry = { target = aimFunction, clientScript = clientScript }
	    env.ZeroHRealSoccerHooks = registry
	    registry.aim = hookfunction(aimFunction, function(...)
	        local original = registry.aim(...)
	        local handler = registry.handler
	        if handler and handler.active then
	            local ok, result = pcall(handler.aim, original, ...)
	            if ok and result then return result end
	        end
	        return original
	    end)
	    registry.solve = hookfunction(Kick.Strike.solve, function(parameters)
	        local handler = registry.handler
	        if handler and handler.active then
	            local ok, result = pcall(handler.solve, parameters)
	            if ok and result then return result end
	        end
	        return registry.solve(parameters)
	    end)
	end
	registry.handler = control
	function control.shouldSuppressPreview()
	    return control.active and preferences.silentGoal and(control.previewIntent or control.lastIntent)=="Shoot"
	        and zeroHAccess:IsAllowed()and control.inShootingRange and control.inShootingRange()
	end
	local previewModule=client:FindFirstChild("KickPreview")
	if previewModule then
	    local preview=require(previewModule)
	    if type(preview.due)=="function"and type(preview.hide)=="function"and type(preview.show)=="function"then
	        local record=registry.previewGate or {hidden=false}
	        registry.previewGate=record
	        if record.revision~=56 then
	            local original=hookfunction(preview.due,function(...)
	                local handler=registry.handler
	                if handler and handler.shouldSuppressPreview and handler.shouldSuppressPreview()then
	                    if not record.hidden then preview.hide();record.hidden=true end
	                    local now=os.clock()
	                    if handler.wantsNativeTrajectory and handler.wantsNativeTrajectory()and now>=(record.next or 0)then
	                        record.next=now+.05
	                        handler.nativePreviewThread=coroutine.running();handler.nativePreviewAt=now
	                        return true
	                    end
	                    return false
	                end
	                record.hidden=false;return record.original(...)
	            end)
	            record.original=record.original or original
	            local showOriginal=hookfunction(preview.show,function(...)
	                local handler=registry.handler
	                if handler and handler.nativePreviewThread==coroutine.running()then
	                    handler.nativePreviewThread=nil
	                    return -- Our pooled renderer replaces the native physics/geometry trace.
	                end
	                return record.showOriginal(...)
	            end)
	            record.showOriginal=record.showOriginal or showOriginal
	            record.revision=56
	        end
	        if not record.traceOriginal then
	            pcall(function()
	                for _,fn in pairs(debug.getupvalues(record.showOriginal))do
	                    if type(fn)=="function"and debug.info(fn,"n")=="setStrike"then
	                        for _,trace in pairs(debug.getupvalues(fn))do
	                            if type(trace)=="function"and debug.info(trace,"n")=="trace"then
	                                record.traceOriginal=hookfunction(trace,function(packet,...)
	                                    local handler=registry.handler
	                                    if handler and handler.active and handler.nativeRenderPacket==packet then
	                                        return handler.nativeRenderPoints,nil
	                                    end
	                                    return record.traceOriginal(packet,...)
	                                end)
	                                break
	                            end
	                        end
	                    end
	                end
	            end)
	        end
	        if record.traceOriginal then
	            trajectory=SoccerTrajectoryPreview.native({hide=preview.hide,show=function(packet,points)
	                control.nativeRenderPacket=packet;control.nativeRenderPoints=points
	                local ok,message=pcall(record.showOriginal,packet)
	                control.nativeRenderPacket=nil;control.nativeRenderPoints=nil
	                if not ok then error(message)end
	            end})
	        end
	    end
	end
	trajectory=trajectory or SoccerTrajectoryPreview.new(workspace,Color3.fromRGB(192,174,255))
	control.trajectoryPreview=trajectory
	if not registry.flightBudget then
	    local record={}
	    record.original=hookfunction(Kick.Flight.simulate,function(...)
	        local handler=registry.handler
	        if handler and handler.active and handler.shotBudget then handler.shotBudget:checkpoint()end
	        return record.original(...)
	    end)
	    registry.flightBudget=record
	end
	if not registry.press then
	    registry.releaseTarget=assert(native("release"),"Waiting for the game's charging controls.")
	    registry.pressTarget=assert(native("press"),"Waiting for the game's shooting controls.")
	    registry.press=hookfunction(registry.pressTarget,function(intent,...)
	        local result=table.pack(registry.press(intent,...))
	        local handler=registry.handler
	        if handler and handler.active then pcall(handler.fullCharge,intent) end
	        return table.unpack(result,1,result.n)
	    end)
	end
	if not registry.releaseOriginal then
	    registry.releaseOriginal=hookfunction(registry.releaseTarget,function(...)
	        local handler=registry.handler
	        if handler and handler.active and handler.enforceFullCharge then pcall(handler.enforceFullCharge)end
	        return registry.releaseOriginal(...)
	    end)
	end
	function control.fullCharge(intent)
	    control.nativeTrajectoryParameters=nil;control.nativeTrajectoryAt=nil;control.previewPlan=nil;trajectory.hide()
	    control.previewIntent=intent;control.previewHeld=intent=="Shoot";control.previewUntil=nil;control.previewShot=nil;control.releasedPreviewPlan=nil;control.releasedPreviewAt=nil;control.committedPreviewPlan=nil;control.committedPreviewAt=nil
	    if intent=="Shoot"and control.beginLegitShot then control.beginLegitShot()end
	    if intent=="Shoot"or intent=="Lob"then
	        control.pendingBicycleAim=nil
	        control.pendingTrickPlan=nil
	        if trickExtras then trickExtras.cancel("Manual shot")end
	        if selfSetup and (selfSetup.chain or selfSetup.bicycle or selfSetup.busy)then selfSetup.cancel("Manual action: setup stopped")end
	    end
	    if intent=="Shoot"then control.chargingUntil=os.clock()+2 end
	    if intent=="Shoot"then
	        if control.updateTrajectory then control.updateTrajectory()end
	        return control.enforceFullCharge()
	    end
	end
	function control.enforceFullCharge()
	    if not preferences.silentGoal or not zeroHAccess:IsAllowed()
	        or not control.inShootingRange or not control.inShootingRange() then return end
	    for _,state in pairs(debug.getupvalues(registry.releaseOriginal or registry.releaseTarget)) do
	        if type(state)=="table" and state.intent=="Shoot" and type(state.since)=="number" then
	            local now=os.clock()
	            if state.since>now-Kick.Rules.Charge.FullTime then
	                state.since=now-Kick.Rules.Charge.FullTime-.01
	                control.fullPowerShots=(control.fullPowerShots or 0)+1
	            end
	            return true
	        end
	    end
	end
	
	local function characterTeam()
	    local character = player.Character
	    local team = character and character:GetAttribute("Team")
	    return (team == "Red" or team == "Blue") and team or nil
	end
	local function goalFor(from)
	    local character = player.Character
	    if not character or not characterTeam() then return nil end
	    local best, nearest
	    for _, goal in ipairs(attackedMouths(character)) do
	        local distance = (Vector3.new(goal.x, from.Y, goal.z) - from).Magnitude
	        if distance > 3 and distance <= preferences.shotRange and (not nearest or distance < nearest) then
	            best, nearest = goal, distance
	        end
	    end
	    return best
	end
	function control.inShootingRange()
	    local character=player.Character
	    local root=character and (character:FindFirstChild("Root") or character:FindFirstChild("HumanoidRootPart") or character.PrimaryPart)
	    return root and goalFor(root.Position)~=nil or false
	end
	function control.legitActive(from)
	    local goal=preferences.legitMode and goalFor(from)
	    return goal and LegitPolicy.inZone(true,(Vector3.new(goal.x,from.Y,goal.z)-from).Magnitude,preferences.shotRange)or false
	end
	local rangeVisual
	local function destroyRange()
	    if rangeVisual then rangeVisual.folder:Destroy();rangeVisual=nil end
	end
	function control.updateRange()
	    local character=player.Character
	    local root=character and (character:FindFirstChild("Root") or character:FindFirstChild("HumanoidRootPart") or character.PrimaryPart)
	    if not preferences.silentGoal or not preferences.showRange or not characterTeam() or not root then
	        destroyRange();control.rangeState=nil;return
	    end
	    local goal,nearest
	    for _,mouth in ipairs(attackedMouths(character)) do
	        local distance=(Vector3.new(mouth.x,root.Position.Y,mouth.z)-root.Position).Magnitude
	        if not nearest or distance<nearest then goal,nearest=mouth,distance end
	    end
	    if not goal then destroyRange();control.rangeState=nil;return end
	    local radius=preferences.shotRange
	    local inside=nearest>3 and nearest<=radius
	    local legitInside=LegitPolicy.inZone(preferences.legitMode,nearest,radius)
	    control.rangeState={distance=nearest,radius=radius,inside=inside,legitRadius=preferences.legitMode and radius or nil,legitInside=legitInside}
	    if not rangeVisual then
	        local folder=Instance.new("Folder");folder.Name="ZeroH shooting range";folder.Parent=workspace
	        rangeVisual={folder=folder,segments={}}
	        for index=1,72 do
	            local part=Instance.new("Part")
	            part.Name="Range boundary";part.Anchored=true;part.CanCollide=false;part.CanTouch=false;part.CanQuery=false
	            part.CastShadow=false;part.Material=Enum.Material.Neon;part.Transparency=.32;part.Parent=folder
	            table.insert(rangeVisual.segments,part)
	        end
	        local marker=Instance.new("Part")
	        marker.Name="Range label";marker.Anchored=true;marker.CanCollide=false;marker.CanTouch=false;marker.CanQuery=false
	        marker.Transparency=1;marker.Size=Vector3.one;marker.Parent=folder
	        local gui=Instance.new("BillboardGui");gui.Size=UDim2.fromOffset(236,44);gui.StudsOffset=Vector3.new(0,2.2,0)
	        gui.AlwaysOnTop=true;gui.MaxDistance=500;gui.Parent=marker
	        local label=Instance.new("TextLabel");label.Size=UDim2.fromScale(1,1);label.BackgroundColor3=Color3.fromRGB(18,19,32)
	        label.BackgroundTransparency=.16;label.TextSize=12;label.Font=Enum.Font.GothamMedium
	        label.TextWrapped=true;label.Parent=gui
	        local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,9);corner.Parent=label
	        rangeVisual.marker=marker;rangeVisual.label=label
	    end
	    local center=Vector3.new(goal.x,goal.ground+.12,goal.z)
	    local color=preferences.legitMode and Color3.fromRGB(192,174,255)or(inside and Color3.fromRGB(130,230,185)or Color3.fromRGB(192,174,255))
	    if rangeVisual.center~=center or rangeVisual.radius~=radius then
	        for index,part in ipairs(rangeVisual.segments) do
	            local a=(index-1)/72*math.pi*2;local b=index/72*math.pi*2
	            local first=center+Vector3.new(math.cos(a)*radius,0,math.sin(a)*radius)
	            local second=center+Vector3.new(math.cos(b)*radius,0,math.sin(b)*radius)
	            part.Size=Vector3.new(.18,.08,(second-first).Magnitude+.04)
	            part.CFrame=CFrame.lookAt((first+second)*.5,second)
	        end
	        rangeVisual.center=center;rangeVisual.radius=radius
	    end
	    if rangeVisual.color~=color then
	        for _,part in ipairs(rangeVisual.segments) do part.Color=color end
	        rangeVisual.label.TextColor3=color;rangeVisual.color=color
	    end
	    local offset=Vector3.new(root.Position.X-center.X,0,root.Position.Z-center.Z)
	    if offset.Magnitude>.01 then rangeVisual.marker.Position=center+offset.Unit*radius end
	    rangeVisual.label.Text=string.format("%s  /  %d studs\n%s",inside and "IN SHOOTING RANGE" or "SHOOTING RANGE",radius,
	        inside and "Instant full power ready" or string.format("%.0f studs outside",math.max(0,nearest-radius)))
	
	    if preferences.legitMode then
	        rangeVisual.label.Text=string.format("LEGIT SHOOTING RANGE  /  %d studs\n%s",radius,
	            legitInside and "Mouse-guided / keeper-aware variation"or "Outside shooting range")
	    end
	end
	local function opponents(goal)
	    local result = {}
	    local seen={}
	    local team = characterTeam()
	    for _, other in ipairs(Players:GetPlayers()) do
	        local model = other.Character
	        local root = model and (model:FindFirstChild("Root") or model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart)
	        if other ~= player and root and model:GetAttribute("Team") and model:GetAttribute("Team") ~= team then
	            table.insert(result, root)
	            seen[root]=true
	        end
	    end
	    for _,root in ipairs(opponentIndex:getRoots()) do
	        if root.Parent and not seen[root]and math.abs(root.Position.X-goal.x)<35 then table.insert(result,root)end
	    end
	    return result
	end
	local function targetAt(goal, side, height)
	    return Vector3.new(goal.x + goal.out * 1.2, goal.ground + height, goal.z + side * math.max(1, goal.halfWidth - 1.5))
	end
	function control.curveDirection()
	    if Input:GetFocusedTextBox()or GuiService.MenuIsOpen then return nil end
	    local inverted=GameSettings and type(GameSettings.get)=="function"and GameSettings.get("InvertCurve")==true
	    return LegitPolicy.direction(Input:IsKeyDown(Enum.KeyCode.Q),Input:IsKeyDown(Enum.KeyCode.E),inverted)
	end
	function control.legitContext(goal,from)
	    local side,height=0,.55
	    local ok,ray=pcall(function()return player:GetMouse().UnitRay end)
	    if ok and ray and math.abs(ray.Direction.X)>.001 then
	        local distance=(goal.x-ray.Origin.X)/ray.Direction.X
	        if distance>0 then
	            local point=ray.Origin+ray.Direction*distance
	            side=(point.Z-goal.z)/math.max(1,goal.halfWidth-1.5)
	            height=(point.Y-goal.ground)/math.max(1,goal.top-goal.ground)
	        end
	    end
	    from=from or(player.Character and player.Character:FindFirstChild("Root")and player.Character.Root.Position)
	    local distance=from and(Vector3.new(goal.x,from.Y,goal.z)-from).Magnitude or 100
	    local context=legitDirector:context(side,height,distance)
	    context.key..=":"..tostring(preferences.legitCurveStrength or 70)..":"..(control.curveDirection()or "Auto")
	    return context
	end
	function control.beginLegitShot()
	    if not preferences.legitMode or not preferences.silentGoal then return end
	    local root=player.Character and player.Character:FindFirstChild("Root")
	    local goal=root and goalFor(root.Position)
	    if not goal or not control.legitActive(root.Position)then return end
	    local old=legitDirector.profile and legitDirector.profile.id
	    legitDirector:begin()
	    local context=control.legitContext(goal);legitDirector:lock()
	    if old and old~=context.profile then invalidateLegitPlans()end
	end
	local function targetHeight(goal)
	    local percent=preferences.automatic and 86 or (preferences.targetHeight or 72)
	    return math.clamp((goal.top-goal.ground)*percent/100,2,goal.top-goal.ground-1.5)
	end
	local function pointAim(from, target)
	    local flat = Vector3.new(target.X - from.X, 0, target.Z - from.Z)
	    if flat.Magnitude < .01 then return nil end
	    return { kind = "Point", point = target, dir = flat.Unit, atGoal = true, distance = flat.Magnitude }
	end
	function control.aim(original, intent, from)
	    control.aimCalls=(control.aimCalls or 0)+1
	    control.lastIntent=intent
	    if not preferences.silentGoal or intent ~= "Shoot" or typeof(from) ~= "Vector3" then return nil end
	    local goal = goalFor(from)
	    if not goal then return nil end
	    local side = from.Z > goal.z and -1 or 1
	    if preferences.automatic or preferences.avoidKeeper then
	        local closest, distance
	        for _, root in ipairs(opponents(goal)) do
	            local delta = math.abs(root.Position.X - goal.x)
	            if not distance or delta < distance then closest, distance = root, delta end
	        end
	        if closest and distance < 35 then side = closest.Position.Z > goal.z and -1 or 1 end
	    end
	    local context=control.legitActive(from)and control.legitContext(goal,from)
	    local target = context and targetAt(goal,context.mouseSide,(goal.top-goal.ground)*context.height)
	        or targetAt(goal, side, targetHeight(goal))
	    control.aimTarget = target
	    local previous=aimedTargets[#aimedTargets]
	    if previous and (previous.point-target).Magnitude<.05 then previous.at=os.clock()
	    else table.insert(aimedTargets,{point=target,at=os.clock()});if #aimedTargets>(preferences.legitMode and 64 or 8)then table.remove(aimedTargets,1)end end
	    control.status = "Aiming at the opponent's goal"
	    return pointAim(from, target)
	end
	
	local function parametersFor(parameters, target, curve)
	    local copy = table.clone(parameters)
	    local legit=parameters._legitActive
	    if legit==nil then legit=control.legitActive(parameters.from)end
	    copy._legitActive=legit
	    copy.aim = pointAim(parameters.from, target)
	    copy.curve = curve
	    copy.straight = true
	    if preferences.automatic or legit or preferences.precision then copy.errorScale = 0 end
	    return copy
	end
	local function solveCandidate(parameters)return shotCache:solve(parameters,registry.solve)end
	local function coverageSnapshot(goal)
	    local result={}
	    for _,root in ipairs(opponents(goal))do
	        local model=root.Parent
	        result[#result+1]={position=root.Position,velocity=velocityOf(root),keeper=model and
	            (model:GetAttribute("Role")=="Goalkeeper"or model:GetAttribute("AIKeeperAct")~=nil
	            or model:GetAttribute("Goalkeeper")==true or model.Name:lower():find("goalie"))}
	    end
	    return result
	end
	local function crossing(parameters, solution, goal, forceCoverage, coverage)
	    local radius = ballRadius
	    local line = goal.x + goal.out * radius
	    local depth=(line-parameters.from.X)*goal.out
	    local stop=depth>0 and {from=parameters.from,dir=Vector3.new(goal.out,0,0),dist=depth+.0001}or nil
	    local path = Kick.Flight.simulate(parameters.from, solution.vel, solution.spin, 0, parameters.P, parameters.groundY, 4,stop)
	    local crossingPoint, crossingTime,crossingIndex
	    for i = 2, path.n do
	        local first, second = path.pos[i - 1], path.pos[i]
	        if (first.X - line) * goal.out <= 0 and (second.X - line) * goal.out > 0 then
	            local ratio = (line - first.X) / (second.X - first.X)
	            crossingPoint = first:Lerp(second, ratio)
	            crossingTime = (i - 2 + ratio) * Kick.Flight.STEP
	            crossingIndex=i
	            break
	        end
	    end
	    if not crossingPoint or crossingPoint.Y < goal.ground + radius
	        or crossingPoint.Y > goal.top - radius
	        or math.abs(crossingPoint.Z - goal.z) > goal.halfWidth - radius then return nil end
	    local frameMargin=math.huge
	    local tightEntry=ShotGeometry.tight(goal,parameters.from)
	    if tightEntry then
	        local nearFrame=radius+(goal.top-goal.ground)/40.8+.2
	        for index=2,crossingIndex do
	            local first=path.pos[index-1]
	            local second=index==crossingIndex and crossingPoint or path.pos[index]
	            if math.min(math.abs(first.X-goal.x),math.abs(second.X-goal.x))<nearFrame
	                or (first.X-goal.x)*(second.X-goal.x)<=0 then
	                frameMargin=math.min(frameMargin,ShotGeometry.frameMargin(first,second,goal,radius))
	            end
	        end
	        if frameMargin<.12 then return nil end
	    end
	    local clearance,keeperMargin = 20,20
	    if forceCoverage or preferences.automatic or parameters._legitActive or preferences.avoidKeeper then
	        for _, other in ipairs(coverage or coverageSnapshot(goal)) do
	            local position,velocity,keeper=other.position,other.velocity,other.keeper
	            local predicted = position + velocity * math.min(crossingTime, .45)
	            if keeper and math.abs(position.X-goal.x)<40 then
	                -- A moving/reaching keeper covers more than its current torso position.
	                local hands=Vector3.new(predicted.X,math.clamp(crossingPoint.Y,predicted.Y-2.8,predicted.Y+3.2),predicted.Z)
	                local reach=2+math.clamp((crossingTime-.18)*7,0,9)
	                keeperMargin=math.min(keeperMargin,(crossingPoint-hands).Magnitude-reach)
	            end
	            clearance = math.min(clearance, (crossingPoint - predicted).Magnitude)
	            for index=2,math.min(path.n,math.ceil(crossingTime/Kick.Flight.STEP)),6 do
	                local time=(index-1)*Kick.Flight.STEP
	                local body=position+velocity*math.min(time,.45)
	                local point=path.pos[index]
	                local nearest=Vector3.new(body.X,math.clamp(point.Y,body.Y-2.2,body.Y+2.3),body.Z)
	                clearance=math.min(clearance,(point-nearest).Magnitude)
	                if keeper and math.abs(point.X-body.X)<35 then
	                    local hands=Vector3.new(body.X,math.clamp(point.Y,body.Y-2.8,body.Y+3.2),body.Z)
	                    local reach=2+math.clamp((time-.18)*7,0,9)
	                    keeperMargin=math.min(keeperMargin,(point-hands).Magnitude-reach)
	                end
	            end
	        end
	        if clearance<ballRadius+1.25 and not forceCoverage then return nil end
	    end
	    return crossingPoint, crossingTime, clearance, path,keeperMargin,frameMargin
	end
	function control.evaluate(parameters, yieldBetween, quick)
	    local epoch=shotEpoch
	    local goal = goalFor(parameters.from)
	    if not goal or parameters.family.header or parameters.family.bicycle or parameters.family.dive then return nil end
	    local legit=control.legitActive(parameters.from)
	    local context=legit and control.legitContext(goal,parameters.from)
	    if preferences.legitMode then parameters=table.clone(parameters);parameters._legitActive=legit end
	    local automatic=preferences.automatic or legit
	    local tight=automatic and ShotGeometry.tight(goal,parameters.from)
	    local longRange=(Vector3.new(goal.x,parameters.from.Y,goal.z)-parameters.from).Magnitude>=75
	    local wideOffset=parameters.from.Z-goal.z
	    local wide=automatic and math.abs(wideOffset)>goal.halfWidth*.6
	    local farSide=wideOffset>0 and -1 or 1
	    local maximumCurve=math.min(70,Kick.Rules.Server.MaxSpin-5)
	    local strength=legit and math.clamp(preferences.legitCurveStrength or maximumCurve,0,maximumCurve)
	        or automatic and maximumCurve or math.clamp(preferences.curveStrength,0,maximumCurve)
	    local curves=(automatic or preferences.autoCurve) and {0,-strength*.5,strength*.5,-strength*.75,strength*.75,-strength,strength} or {0}
	    local heights=automatic and {.86,.65,.18} or {(preferences.targetHeight or 72)/100}
	    local targets={-1,1,0}
	    if tight then
	        curves={0,-strength*.25,strength*.25,-strength*.5,strength*.5,-strength,strength}
	        heights={.86,.65,.35}
	        targets={farSide,farSide*.75,farSide*.35,-farSide,-farSide*.75,0}
	    end
	    if quick then
	        curves=(automatic or preferences.autoCurve) and {0,-strength*.5,strength*.5,-strength,strength} or {0}
	        heights={automatic and .86 or heights[1]}
	        targets={-1,1}
	        if tight then
	            curves={0,-strength*.5,strength*.5,-strength,strength}
	            heights={.82,.5}
	            targets={farSide,farSide*.65,-farSide,0}
	        end
	    end
	    local positions={}
	    if legit then
	        positions=LegitPolicy.points(context,longRange,quick)
	        curves=quick and {0,-strength,strength}or {0,-strength*.35,strength*.35,-strength*.65,strength*.65,-strength,strength}
	    else
	        for _,height in ipairs(heights)do for _,side in ipairs(targets)do
	            positions[#positions+1]={side=side,height=height}
	        end end
	    end
	    -- A visual-only query never enters the firing plan cache.
	    if parameters.previewOnly then
	        positions={{side=context and context.side or 0,height=context and context.height or heights[1]}}
	        curves={0,-strength,strength}
	    end
	    local direction=control.curveDirection()
	    curves=LegitPolicy.directedCurves(curves,direction,strength,quick)
	    local best, bestCurve
	    local candidates={}
	    local coverage=(automatic or preferences.avoidKeeper)and coverageSnapshot(goal)or nil
	    local sliceAt=os.clock()
	    for _, curve in ipairs(curves) do
	        if control.curveDirection()~=direction then return nil end
	        for _,position in ipairs(positions)do
	            local height,side=position.height,position.side
	            if not control.active or epoch~=shotEpoch then return nil end
	            if parameters.idleWarm and(Input:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)or selfSetup and(selfSetup.busy or selfSetup.bicycle)or control.extraActive)then return nil end
	            local target=targetAt(goal,side,math.clamp((goal.top-goal.ground)*height,2,goal.top-goal.ground-1.5))
	            local input = parametersFor(parameters, target, curve)
	            local ok, result = pcall(solveCandidate, input)
	            if ok and result and result.vel.Magnitude > .1 then
	                local point, time, clearance, path,keeperMargin,frameMargin = crossing(input, result, goal,nil,coverage)
	                control.candidates += 1
	                if point then
	                    local heightAtGoal=(point.Y-goal.ground)/(goal.top-goal.ground)
	                    local airborne=not path.landT or path.landT>=time+(legit and .04 or -.025)
	                    local rollingTime=path.rollAt and math.max(0,time-path.rollAt) or 0
	                    local score=automatic and math.min(clearance,10)*.35-time*4 or clearance-time*1.5-math.abs(curve)*.008
	                    if automatic and keeperMargin<20 then score+=math.clamp(keeperMargin,-6,legit and 6 or 12)*.45 end
	                    if automatic and not legit and longRange and keeperMargin<20 and curve==0 then score-=1.4 end
	                    if automatic and not legit and heightAtGoal>=.8 then score+=.6 end
	                    if tight then score+=math.min(frameMargin,1.25)*.35 end
	                    if automatic and longRange then
	                        score-=rollingTime*5+(airborne and 0 or .9)
	                        if airborne and heightAtGoal>=.65 then score+=.35 end
	                    end
	                    local bend,visibleBend=0,0
	                    if legit and curve~=0 then
	                        local delta=Vector3.new(point.X-parameters.from.X,0,point.Z-parameters.from.Z)
	                        if delta.Magnitude>.01 then
	                            local normal=Vector3.new(-delta.Z,0,delta.X).Unit
	                            for _,fraction in ipairs({.25,.5,.75})do
	                                local index=math.clamp(math.floor(time*fraction/Kick.Flight.STEP)+1,1,path.n)
	                                visibleBend=math.max(visibleBend,math.abs((path.pos[index]-parameters.from):Dot(normal)))
	                            end
	                        end
	                    end
	                    if wide then
	                        local midIndex=math.clamp(math.floor(time*.5/Kick.Flight.STEP)+1,1,path.n)
	                        local sample=path.pos[midIndex]
	                        local fraction=math.clamp((sample.X-parameters.from.X)/(point.X-parameters.from.X),0,1)
	                        local chordZ=parameters.from.Z+(point.Z-parameters.from.Z)*fraction
	                        bend=(chordZ-sample.Z)*math.sign(wideOffset)
	                        -- Prefer the open far corner and arcs toward pitch space, mirrored on either flank.
	                        if not legit then
	                            if math.sign(side)==farSide then score+=tight and .45 or 1.15 end
	                            score+=math.clamp(bend,-4,4)*(tight and .04 or .12)
	                        end
	                    end
	                    local candidate = { target = target, curve = curve, point = point, time = time, clearance = clearance,
	                            score = score, path = not legit and path or nil, from = parameters.from, family = parameters.family.name,
	                            preview=preferences.showTrajectory and SoccerTrajectoryPreview.sample(path,time,Kick.Flight.STEP,point)or nil,
	                            previewVel=result.vel,previewSpin=result.spin,
	                            charge = parameters.charge, created = os.clock(),
	                            height=heightAtGoal,requestedHeight=height,airborne=airborne,rollingTime=rollingTime,
	                            side=side,farCorner=math.sign(side)==farSide,bend=bend,visibleBend=visibleBend,keeperMargin=keeperMargin,
	                            tightAngle=tight,frameMargin=frameMargin,legit=legit,legitKey=context and context.key,curveDirection=direction }
	                    table.insert(candidates,candidate)
	                    if not best or score > best.score then best = candidate end
	                    if curve ~= 0 and (not bestCurve or score > bestCurve.score) then bestCurve = candidate end
	                end
	            end
	            if yieldBetween and os.clock()-sliceAt>=.0015 then
	                shotBudget:checkpoint();sliceAt=os.clock()
	                if coverage then coverage=coverageSnapshot(goal)end
	            end
	        end
	    end
	    if legit then
	        local selected=LegitPolicy.choose(candidates,context,longRange,strength)
	        if selected then selected.created=os.clock()end
	        return selected
	    end
	    if automatic and best then
	        if tight then best.created=os.clock();return best end
	        local preferred,fullCurve
	        for _,candidate in ipairs(candidates) do
	            if candidate.curve~=0 and candidate.height>=.65 and candidate.score>=best.score-.4
	                and candidate.clearance>=math.min(6,best.clearance-1.2)
	                and candidate.time<=best.time+math.min(.12,best.time*.1+.03) then
	                local rank=candidate.score+math.abs(candidate.curve)/math.max(strength,1)*.06
	                if not preferred or rank>preferred.rank then preferred={plan=candidate,rank=rank} end
	            end
	            if math.abs(candidate.curve)>=strength*.95 and candidate.score>=best.score-.7
	                and (not longRange or not best.airborne or candidate.airborne)
	                and candidate.clearance>=math.min(6,best.clearance-1.5)
	                and candidate.time<=best.time+math.min(.2,best.time*.15+.04) then
	                local rank=candidate.score+(candidate.height>=.65 and .15 or 0)
	                if not fullCurve or rank>fullCurve.rank then fullCurve={plan=candidate,rank=rank} end
	            end
	        end
	        local result=fullCurve and fullCurve.plan or preferred and preferred.plan or best
	        result.created=os.clock()
	        return result
	    end
	    if preferences.preferCurve and bestCurve and best and bestCurve.score >= best.score-2.5
	        and bestCurve.clearance >= math.min(4,best.clearance)
	        and bestCurve.time <= best.time+.3 then return bestCurve end
	    if best then best.created=os.clock() end
	    return best
	end
	local evaluateShot=control.evaluate
	function control.evaluate(parameters,yieldBetween,quick)
	    if not yieldBetween then return evaluateShot(parameters,yieldBetween,quick)end
	    local epoch=shotEpoch;local previous=shotBudget:enter()
	    local result=table.pack(pcall(evaluateShot,parameters,yieldBetween,quick))
	    shotBudget:leave(previous)
	    if epoch~=shotEpoch or not control.active then return nil end
	    if not result[1]then error(result[2])end
	    return table.unpack(result,2,result.n)
	end
	local function matches(plan, parameters)
	    local goal=goalFor(parameters.from)
	    local legit=control.legitActive(parameters.from)
	    local tight=(preferences.automatic or legit)and goal and ShotGeometry.tight(goal,parameters.from)or false
	    return plan and plan.family == parameters.family.name
	        and plan.curveDirection==control.curveDirection()and LegitPolicy.matchesDirection(control.curveDirection(),plan.curve)
	        and(plan.legit or false)==legit
	        and(not legit or goal and plan.legitKey==control.legitContext(goal,parameters.from).key)
	        and math.abs(plan.charge - parameters.charge) < .08
	        and (plan.from - parameters.from).Magnitude < 5
	        and os.clock() - plan.created < .5
	        and (plan.tightAngle or false)==tight
	end
	local function findPlan(parameters)
	    local best
	    for i=#planBank,1,-1 do
	        local plan=planBank[i]
	        if matches(plan,parameters)and(not best or plan.complete and not best.complete)then best=plan end
	    end
	    return best
	end
	local function commitDisplayedShot(parameters,direction)
	    if not preferences.showTrajectory or control.previewShot or not zeroHAccess:IsAllowed()then return end
	    local shown=control.committedPreviewAt and os.clock()-control.committedPreviewAt<2.5 and control.committedPreviewPlan
	        or trajectory.visible and trajectory.plan
	    if not shown and control.releasedPreviewAt and os.clock()-control.releasedPreviewAt<2.5 then shown=control.releasedPreviewPlan end
	    if not shown or not shown.target or typeof(shown.target)~="Vector3"
	        or shown.curveDirection~=direction or not LegitPolicy.matchesDirection(direction,shown.curve)then return end
	    local goal=goalFor(parameters.from)
	    if not goal or math.abs(shown.target.X-goal.x)>3 then return end
	    local input=parametersFor(parameters,shown.target,shown.curve)
	    local result=solveCandidate(input);if not result then return end
	    local point,time,clearance,path,keeperMargin=crossing(input,result,goal,true)
	    local plan=table.clone(shown)
	    plan.from=parameters.from;plan.family=parameters.family.name;plan.charge=parameters.charge;plan.created=os.clock()
	    plan.displayCommitted=true
	    control.committedPreviewPlan=plan;control.committedPreviewAt=control.committedPreviewAt or os.clock()
	    if point then
	        plan.point=point;plan.time=time;plan.clearance=clearance;plan.keeperMargin=keeperMargin
	        plan.height=(point.Y-goal.ground)/(goal.top-goal.ground)
	        plan.airborne=not path.landT or path.landT>=time
	        plan.previewVel=result.vel;plan.previewSpin=result.spin
	        plan.preview=SoccerTrajectoryPreview.sample(path,time,Kick.Flight.STEP,point)
	    else
	        control.previewContactChanges=(control.previewContactChanges or 0)+1
	    end
	    control.lastPlan=plan;control.previewPlan=plan;control.assisted+=1
	    control.status=point and "Displayed shot target retained"or "Displayed target retained; contact changed"
	    return result
	end
	function control.solve(parameters)
	    if control.nativePreviewThread==coroutine.running()and os.clock()-(control.nativePreviewAt or 0)<.05 then
	        if control.captureTrajectoryParameters then control.captureTrajectoryParameters(parameters)end
	        return {vel=Vector3.zero,spin=Vector3.zero} -- This visual packet is intercepted; physics is calculated once by the worker.
	    end
	    if selfSetup then local setup=selfSetup.solve(parameters);if setup then return setup end end
	    local extra=control.pendingTrickPlan
	    if extra and zeroHAccess:IsAllowed()and os.clock()-extra.created<2.5 and type(parameters)=="table"
	        and parameters.family and parameters.family.name==extra.family and typeof(parameters.from)=="Vector3"
	        and(extra.manualAerial or(extra.legit or false)==control.legitActive(parameters.from))
	        and(parameters.from-extra.from).Magnitude<4 then
	        control.lastPlan=extra
	        return solveCandidate(parametersFor(parameters,extra.target,extra.curve))
	    end
	    local bicycle=control.pendingBicycleAim
	    if bicycle and zeroHAccess:IsAllowed()and os.clock()-bicycle.created<2.5 and type(parameters)=="table"
	        and parameters.family and parameters.family.bicycle and typeof(parameters.from)=="Vector3"
	        and (parameters.from-bicycle.from).Magnitude<6 then return bicycleSolve(parameters,bicycle)end
	    control.solveCalls=(control.solveCalls or 0)+1
	    control.lastAimKind=type(parameters)=="table" and type(parameters.aim)=="table" and parameters.aim.kind or "Unknown"
	    if not preferences.silentGoal or not control.aimTarget or type(parameters) ~= "table"
	        or type(parameters.aim) ~= "table" or typeof(parameters.aim.point) ~= "Vector3"then return nil end
	    local recognized=false
	    for _,target in ipairs(aimedTargets)do
	        if os.clock()-target.at<4 and (parameters.aim.point-target.point).Magnitude<.05 then recognized=true;break end
	    end
	    if not recognized then return nil end
	    local direction=control.curveDirection()
	    local displayed=commitDisplayedShot(parameters,direction);if displayed then return displayed end
	    cached=findPlan(parameters)or(matches(cached,parameters)and cached or nil)
	    if not cached or not cached.complete then pending = table.clone(parameters)end
	    local seeded=false
	    if not matches(cached,parameters) and (not control.lastSeed or os.clock()-control.lastSeed>.25 or control.lastSeedDirection~=direction) then
	        control.lastSeed=os.clock();control.lastSeedDirection=direction
	        cached=control.evaluate(parameters,false,true)
	        if cached then savePlan(cached,false)end
	        seeded=true
	    end
	    if matches(cached, parameters) then
	        local goal = goalFor(parameters.from)
	        if not goal then return nil end
	        local input = parametersFor(parameters, cached.target, cached.curve)
	        local result = solveCandidate(input)
	        local point,time,_,path,keeperMargin = crossing(input, result, goal)
	        if point and keeperMargin>=math.min(3,cached.keeperMargin or 20)then
	            if preferences.showTrajectory then cached.previewVel=result.vel;cached.previewSpin=result.spin;cached.preview=SoccerTrajectoryPreview.sample(path,time,Kick.Flight.STEP,point);control.previewPlan=cached end
	            control.lastPlan = cached
	            control.assisted += 1
	            control.status = "Goal path selected"
	            return result
	        end
	    end
	    local fallback
	    if not seeded and (not control.lastFallback or os.clock()-control.lastFallback>.12 or control.lastFallbackDirection~=direction)then
	        control.lastFallback=os.clock();control.lastFallbackDirection=direction
	        fallback=control.evaluate(parameters,false,true)
	    end
	    if fallback then
	        savePlan(fallback,false)
	        control.lastPlan=fallback
	        return solveCandidate(parametersFor(parameters,fallback.target,fallback.curve))
	    end
	    local fallbackCurve=0
	    if direction then
	        local cap=math.min(70,Kick.Rules.Server.MaxSpin-5)
	        local strength=control.legitActive(parameters.from)and math.min(preferences.legitCurveStrength or cap,cap)
	            or preferences.automatic and cap or math.min(preferences.curveStrength,cap)
	        fallbackCurve=LegitPolicy.directedCurves({0},direction,strength,true)[1]
	    end
	    return solveCandidate(parametersFor(parameters, parameters.aim.point, fallbackCurve))
	end
	
	local leaveRemote = MatchLink.route(Net:RemoteEvent("ReturnLobby"))
	local joinRemote = Net:RemoteEvent("LobbyChooseTeam")
	local cycleChecking=false
	function control.cycleLobby(asKeeper)
	    if not control.active or control.cycling or cycleChecking or os.clock() < nextCycle then return false end
	    local character=player.Character
	    cycleChecking=true
	    local checked,allowed=pcall(function()return zeroHAccess:Guard()end)
	    cycleChecking=false
	    if not control.active then return false end
	    if not checked or not allowed or not zeroHAccess:IsAllowed()then
	        control.cycleStatus="Validate your ZeroH key";return false
	    end
	    if player.Character~=character then control.cycleStatus="Character changed; retry shortcut";return false end
	    local team = characterTeam() or lastTeam
	    if not team then control.cycleStatus = "Join a team first"; return false end
	    if workspace:GetAttribute("ClubMatch") == true then
	        control.cycleStatus = "Team cycling is unavailable in club matches"; return false
	    end
	    local keeper = asKeeper==true
	    local requestedRole=keeper and "Goalkeeper" or "Outfield"
	    local available,message=autoplay.canRejoin(team,keeper)
	    if not available then control.cycleStatus=message;return false end
	    if selfSetup then selfSetup.cancel("Returned to lobby")end
	    control.cycling = true
	    nextCycle = os.clock() + 3
	    local completed=false
	    local ok = pcall(function()
	        if characterTeam() then
	            control.cycleStatus = "Returning to lobby"
	            leaveRemote:FireServer()
	            local deadline = os.clock() + 6
	            repeat task.wait(.05) until not control.active or not zeroHAccess:IsAllowed()or not characterTeam() or os.clock() >= deadline
	            if not control.active or characterTeam() then
	                control.cycleStatus = "The server did not return you to the lobby"; return
	            end
	        end
	        if not control.active or not zeroHAccess:IsAllowed()then
	            control.cycleStatus="Lobby shortcut interrupted";return
	        end
	        control.cycleStatus = "Rejoining " .. team
	        joinRemote:FireServer(team, keeper and "Keeper" or nil)
	        local deadline = os.clock() + 5
	        repeat task.wait(.05) until not control.active or not zeroHAccess:IsAllowed()or
	            (characterTeam()==team and player.Character and player.Character:GetAttribute("Role")==requestedRole)
	            or os.clock() >= deadline
	        if not control.active or not zeroHAccess:IsAllowed()then control.cycleStatus="Lobby shortcut interrupted";return end
	        local roleAccepted=player.Character and player.Character:GetAttribute("Role")==requestedRole
	        completed=characterTeam()==team and roleAccepted==true
	        control.cycleStatus = completed and ("Rejoined "..team..(keeper and " as goalkeeper" or " as outfield player"))
	            or keeper and "Goalkeeper slot unavailable or join timed out" or "Team join was refused or timed out"
	    end)
	    control.cycling = false
	    if not ok then control.cycleStatus = "Lobby request failed" end
	    return ok and completed
	end
	local bindingFields={team="cycleKey",goalie="goalieCycleKey",lob="selfLobKey",rainbow="rainbowKey",chain="chainSetupKey",bicycle="bicycleKey",flick="flickKey",combo="comboKey",finish="finishKey",
	    aerialStart="aerialStartKey",aerialHeader="aerialHeaderKey",aerialVolley="aerialVolleyKey"}
	local aerialReserved={W=true,A=true,S=true,D=true,Up=true,Down=true,Left=true,Right=true,Space=true,
	    Z=true,X=true,C=true,Q=true,E=true,R=true,G=true,V=true,P=true,Tab=true,Escape=true}
	function control.cycleFinish()
	    local choices={"Auto","Bicycle","Volley","Header"}
	    preferences.finishChoice=choices[(table.find(choices,preferences.finishChoice)or 1)%#choices+1]
	    control.trickStatus="Finish preference: "..preferences.finishChoice
	end
	function control.captureKey(kind)
	    if trickExtras and trickExtras.manualAerial then trickExtras.cancel("Binding changed: aerial combo stopped")end
	    capturingKey = bindingFields[kind]and kind or "team"
	    control.binding = capturingKey
	    control.cycleStatus = "Press a key. Escape cancels."
	end
	function control.releaseControls(reason,pauseKeeper)
	    local failed={}
	    local function stop(name,fn)local ok=pcall(fn);if not ok then failed[#failed+1]=name end end
	    stop("aerial setup",function()if trickExtras then trickExtras.cancel(reason)end end)
	    stop("self setup",function()if selfSetup then selfSetup.cancel(reason)end end)
	    if pauseKeeper then
	        preferences.autoKeeper=false
	        stop("keeper movement",function()if autoplay and autoplay.releaseControls then autoplay.releaseControls()end end)
	    end
	    control.pendingTrickPlan=nil;control.pendingBicycleAim=nil
	    control.previewHeld=false;control.previewUntil=nil;control.previewShot=nil;control.releasedPreviewPlan=nil;control.releasedPreviewAt=nil;control.committedPreviewPlan=nil;control.committedPreviewAt=nil
	    stop("trajectory",trajectory.hide)
	    control.status=reason or "Character assists released"
	    control.lastControlReleaseError=#failed>0 and table.concat(failed,", ")or nil
	end
	function control.handleInput(input, processed)
	    if not control.active or Input:GetFocusedTextBox() then return end
	    if capturingKey then
	        if input.KeyCode == Enum.KeyCode.Escape then capturingKey = false; control.binding = false; return end
	        if input.KeyCode==Enum.KeyCode.R then control.cycleStatus="R cancels kicks; choose another shortcut";return end
	        if input.KeyCode ~= Enum.KeyCode.Unknown and not input.KeyCode.Name:find("Shift")
	            and not input.KeyCode.Name:find("Control") and not input.KeyCode.Name:find("Alt") then
	            local key=bindingFields[capturingKey]
	            if capturingKey:sub(1,6)=="aerial"and aerialReserved[input.KeyCode.Name]then
	                control.cycleStatus="Choose a key outside the game's movement and skill controls";return
	            end
	            for _,other in pairs(bindingFields)do
	                if other~=key and input.KeyCode.Name==preferences[other]then
	                    control.cycleStatus="Choose a different key for each shortcut";return
	                end
	            end
	            preferences[key] = input.KeyCode.Name
	            capturingKey = false
	            control.binding = false
	            control.cycleStatus = "Shortcut set to " .. preferences[key]
	        end
	        return
	    end
	    if(input.KeyCode==Enum.KeyCode.Q or input.KeyCode==Enum.KeyCode.E)and control.previewHeld then control.previewUrgent=true end
	    if input.KeyCode==Enum.KeyCode.R then control.releaseControls("Cancel kick: setup stopped");return end
	    if not processed then
	        if input.KeyCode.Name==preferences.aerialStartKey then task.spawn(trickExtras.startAerial);return
	        elseif input.KeyCode.Name==preferences.aerialHeaderKey then trickExtras.chooseAerial("Header");return
	        elseif input.KeyCode.Name==preferences.aerialVolleyKey then trickExtras.chooseAerial("Volley");return end
	        if trickExtras.manualAerial then
	            for kind,field in pairs(bindingFields)do
	                if kind:sub(1,6)~="aerial"and input.KeyCode.Name==preferences[field]then
	                    trickExtras.cancel("Another shortcut: aerial combo stopped");break
	                end
	            end
	        end
	        if input.KeyCode.Name==preferences.selfLobKey then
	            if preferences.tapHoldLob then trickExtras.lobDown()else task.spawn(control.setup,"lob")end
	        elseif input.KeyCode.Name==preferences.rainbowKey then task.spawn(control.setup,"rainbow")
	        elseif input.KeyCode.Name==preferences.chainSetupKey then task.spawn(control.setup,"chain")
	        elseif input.KeyCode.Name==preferences.bicycleKey then task.spawn(control.setup,"bicycle",{keepRunning=true})
	        elseif input.KeyCode.Name==preferences.flickKey then task.spawn(trickExtras.flick)
	        elseif input.KeyCode.Name==preferences.comboKey then task.spawn(trickExtras.startCombo)
	        elseif input.KeyCode.Name==preferences.finishKey then control.cycleFinish()
	        elseif preferences.cycleEnabled then
	            if input.KeyCode.Name==preferences.cycleKey then task.spawn(control.cycleLobby)
	            elseif input.KeyCode.Name==preferences.goalieCycleKey then task.spawn(control.cycleLobby,true)end
	        end
	    end
	end
	table.insert(connections, Input.InputBegan:Connect(control.handleInput))
	table.insert(connections, Input.InputEnded:Connect(function(input)
	    if(input.KeyCode==Enum.KeyCode.Q or input.KeyCode==Enum.KeyCode.E)and control.previewHeld then control.previewUrgent=true end
	    if input.UserInputType==Enum.UserInputType.MouseButton1 then
	        if trajectory.visible then control.releasedPreviewPlan=trajectory.plan;control.releasedPreviewAt=os.clock()end
	        control.previewHeld=false
	        if os.clock()>(control.previewUntil or 0)then trajectory.hide()end
	    end
	    if control.active and trickExtras and input.KeyCode.Name==preferences.selfLobKey and preferences.tapHoldLob then trickExtras.lobUp()end
	end))
	local elapsed = 0
	local nextDefense=0
	local function flat(vector)
	    return Vector3.new(vector.X,0,vector.Z)
	end
	local function rootOf(model)
	    return model and (model:FindFirstChild("Root") or model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart)
	end
	local nativeCharacterCache
	local function currentNative(name,root)
	    local animator=Mannequin.getAnimator(player.Character)
	    if not nativeCharacterCache or nativeCharacterCache.root~=root or nativeCharacterCache.animator~=animator then
	        nativeCharacterCache={root=root,animator=animator,functions={}}
	    end
	    if nativeCharacterCache.functions[name]then return nativeCharacterCache.functions[name]end
	    for _,fn in ipairs(filtergc("function",{Name=name},false))do
	        local ok,environment=pcall(getfenv,fn)
	        if ok and environment.script==clientScript then
	            for _,value in pairs(debug.getupvalues(fn))do
	                if value==root or animator and value==animator then nativeCharacterCache.functions[name]=fn;return fn end
	            end
	        end
	    end
	    if name=="cancel"and animator then
	        -- Some game builds inline the local cancel helper. Its character
	        -- cleanup remains live and shares the same pending-contact upvalues.
	        -- Resolve by its exact native dependencies, never a source line or a
	        -- guessed closure. Callers still require a matching contact id.
	        local uiModule=client:FindFirstChild("KickUI")
	        local ui=uiModule and require(uiModule)
	        local candidate,count=nil,0
	        if ui then for _,fn in ipairs(getgc())do
	            if type(fn)=="function"then
	                local ok,environment=pcall(getfenv,fn)
	                if ok and environment.script==clientScript then
	                    local hasAnimator,hasDribble,hasUI,hasRoot=false,false,false,false
	                    for _,value in pairs(debug.getupvalues(fn))do
	                        hasAnimator=hasAnimator or value==animator
	                        hasDribble=hasDribble or value==DribbleClient
	                        hasUI=hasUI or value==ui
	                        hasRoot=hasRoot or value==root
	                    end
	                    if hasAnimator and hasDribble and hasUI and not hasRoot then
	                        candidate=fn;count+=1
	                    end
	                end
	            end
	        end end
	        if count==1 then
	            nativeCharacterCache.functions[name]=candidate
	            control.nativeCancelAvailable=true
	            return candidate
	        end
	        control.nativeCancelAvailable=false
	    end
	end
	local function setupFinishReady(context)
	    local goal=goalFor(context.plan.ball)
	    if not goal then return false end
	    if not context.aim then
	        local side=context.plan.ball.Z>goal.z and -1 or 1
	        context.aim=pointAim(context.plan.ball,targetAt(goal,side,targetHeight(goal)))
	    end
	    local parameters={family=context.family,charge=1,foot=context.plan.leg,from=context.plan.ball,
	        groundY=BallView.groundBallY(context.plan.ball),aim=context.aim,P=Kick.Flight.params(BallView.getBall()),
	        exact=context.pick.exact,straight=context.pick.straight,errorScale=0,rng=Random.new(42),maxLaunch=context.pick.maxLaunch}
	    local solution=registry.solve(parameters)
	    return crossing(parameters,solution,goal)~=nil
	end
	local function bicycleView(root)
	    local goal=goalFor(root.Position)
	    if not goal or not Kick.Bicycle.inZone(root.Position,{goal})then return nil,"Move closer to the opponent's goal"end
	    local away=flat(root.Position-Vector3.new(goal.x,root.Position.Y,goal.z))
	    if away.Magnitude<.01 then return nil,"Move in front of the goal"end
	    return CFrame.lookAt(root.Position,root.Position+away.Unit)
	end
	local function calculateBicyclePlan(context,quick,yieldBetween)
	    local ball=BallView.getBall()
	    local goal=ball and goalFor(context.plan.ball)
	    if not goal or not context.family.bicycle then return end
	    local base={family=context.family,charge=1,foot=context.plan.leg,from=context.plan.ball,
	        groundY=BallView.groundBallY(context.plan.ball),P=Kick.Flight.params(ball),
	        exact=false,straight=true,errorScale=0,rng=Random.new(42)}
	    local best
	    for _,height in ipairs({.85,.55})do
	        for _,side in ipairs({-1,1,0})do
	            local target=targetAt(goal,side,(goal.top-goal.ground)*height)
	            for _,curve in ipairs(quick and {0}or {0,-35,35,-70,70})do
	                local input=parametersFor(base,target,curve)
	                input.errorScale=0;input.exact=false;input.maxLaunch=nil
	                local result=registry.solve(input)
	                local point,time,clearance,path,keeperMargin=crossing(input,result,goal,true)
	                if point then
	                    local score=math.min(clearance,10)*.35-time*4+math.clamp(keeperMargin,-6,12)*.45
	                        -(path.landT and path.landT<time and 2 or 0)-math.abs(curve)*.002
	                    if not best or score>best.score then best={target=target,curve=curve,score=score,
	                        from=base.from,family=context.family.name,point=point,time=time,created=os.clock()}end
	                end
	                if yieldBetween then shotBudget:checkpoint()end
	            end
	        end
	    end
	    return best
	end
	bicyclePlan=function(context,quick,yieldBetween)
	    if not yieldBetween then return calculateBicyclePlan(context,quick,false)end
	    local epoch=shotEpoch;local previous=shotBudget:enter()
	    local result=table.pack(pcall(calculateBicyclePlan,context,quick,true))
	    shotBudget:leave(previous)
	    if epoch~=shotEpoch or not control.active then return end
	    if not result[1]then error(result[2])end
	    return result[2]
	end
	bicycleSolve=function(parameters,plan)
	    if not plan or not parameters.family.bicycle then return end
	    local input=parametersFor(parameters,plan.target,plan.curve)
	    input.charge=1;input.errorScale=0;input.exact=false;input.maxLaunch=nil;input.pace=nil
	    return registry.solve(input)
	end
	local function planManualAerial(context,choice)
	    local ball=BallView.getBall()
	    local goal=ball and goalFor(context.plan.ball)
	    if not goal or not AerialPolicy.matches(choice.finish,context.family)then return end
	    local epoch=shotEpoch;local previous=shotBudget:enter()
	    local ok,result=pcall(function()
	        local base={family=context.family,charge=1,foot=context.plan.leg,from=context.plan.ball,
	            groundY=BallView.groundBallY(context.plan.ball),P=Kick.Flight.params(ball),
	            exact=false,straight=true,errorScale=0,maxLaunch=context.pick.maxLaunch,rng=Random.new(42),_legitActive=false}
	        local curves=AerialPolicy.curves(choice.curveMode,choice.strength,Kick.Rules.Server.MaxSpin)
	        local best
	        for _,curve in ipairs(curves)do
	            for _,height in ipairs({.82,.55})do
	                for _,side in ipairs({-1,1,0})do
	                    if not control.active or epoch~=shotEpoch then return end
	                    local target=targetAt(goal,side,(goal.top-goal.ground)*height)
	                    local input=parametersFor(base,target,curve)
	                    local solution=solveCandidate(input)
	                    local point,time,clearance,path,keeperMargin=crossing(input,solution,goal,true)
	                    if point then
	                        local airborne=not path.landT or path.landT>=time
	                        local score=math.min(clearance,10)*.35-time*4+math.clamp(keeperMargin,-6,12)*.45
	                            -(airborne and 0 or 2.5)
	                        if choice.curveMode=="Auto"and curve~=0 then score+=.25 end
	                        if not best or score>best.score then best={target=target,curve=curve,score=score,
	                            from=base.from,family=context.family.name,charge=1,created=os.clock(),manualAerial=true,
	                            curveMode=choice.curveMode,point=point,time=time}end
	                    end
	                    shotBudget:checkpoint()
	                end
	            end
	        end
	        return best
	    end)
	    shotBudget:leave(previous)
	    if not ok or epoch~=shotEpoch or not control.active then return end
	    return result
	end
	local function preferredTrick(original,request,now,dt,root,checkGoal,yieldBetween,choice)
	    local view=bicycleView(root)
	    local groups={{"Bicycle"},{"SideVolley","Volley"},{"DivingHeader","JumpHeader","RunningHeader","Header"}}
	    for index,families in ipairs(groups)do
	        local selected=choice and choice.finish or preferences.finishChoice or "Auto"
	        local accepted=selected=="Auto"or selected==({"Bicycle","Volley","Header"})[index]
	        if accepted and(index~=1 or view)then
	            local input=table.clone(request);input.families=families
	            if index==1 then input.view=view end
	            local ok,context=pcall(original,input,now,dt)
	            if not ok then context=nil end
	            if context then
	                if choice then
	                    local plan=planManualAerial(context,choice)
	                    if plan then
	                        context.preparedShot=plan;context.aim=pointAim(context.plan.ball,plan.target)
	                        context.charge=1;context.pick.errorScale=0;context.pick.straight=true;context.pick.exact=false
	                        return context
	                    end
	                else
	                local silent
	                if index==1 and preferences.silentGoal then
	                    local cache=control.pendingBicycleAim
	                    if cache and os.clock()-cache.created<.3 and (cache.from-context.plan.ball).Magnitude<2 then silent=cache
	                    else silent=bicyclePlan(context,not checkGoal or yieldBetween,yieldBetween)end
	                    if silent then
	                        context.aim=pointAim(context.plan.ball,silent.target)
	                        if yieldBetween then context.preparedBicycle=silent else control.pendingBicycleAim=silent end
	                    end
	                end
	                if yieldBetween then
	                    if context.family.bicycle then
	                        if silent or not preferences.silentGoal then return context end
	                    else
	                        local goal=goalFor(context.plan.ball)
	                        if goal then
	                            context.aim=pointAim(context.plan.ball,targetAt(goal,context.plan.ball.Z>goal.z and -1 or 1,targetHeight(goal)))
	                            local safe=false
	                            if context.family.header then safe=setupFinishReady(context)
	                            else
	                                local p={family=context.family,charge=1,foot=context.plan.leg,from=context.plan.ball,
	                                    groundY=BallView.groundBallY(context.plan.ball),aim=context.aim,P=Kick.Flight.params(BallView.getBall()),
	                                    errorScale=0,straight=true,rng=Random.new(42),exact=false}
	                                local plan=control.evaluate(p,true,true)
	                                if plan then
	                                    context.preparedShot=plan;context.aim=pointAim(context.plan.ball,plan.target);safe=true
	                                end
	                            end
	                            if safe then
	                                context.charge=1;context.pick.errorScale=0;context.pick.straight=true;context.pick.exact=false
	                                return context
	                            end
	                        end
	                    end
	                elseif not checkGoal or silent or setupFinishReady(context)then return context end
	                end
	            end
	        end
	    end
	end
	local plannerRoot,nextPlannerScan=nil,0
	local function bindTrickPriority()
	    local root=rootOf(player.Character)
	    if root==plannerRoot or os.clock()<nextPlannerScan then return end
	    nextPlannerScan=os.clock()+2
	    local target=root and currentNative("planFree",root)
	    if not target then return end
	    registry.freePlanners=registry.freePlanners or setmetatable({},{__mode="k"})
	    if not registry.freePlanners[target]then
	        local record={root=root}
	        record.original=hookfunction(target,function(request,now,dt)
	            local handler=registry.handler
	            if handler and handler.active and handler.prioritizeAirContact then
	                local ok,context=pcall(handler.prioritizeAirContact,record.original,request,now,dt,record.root)
	                if ok and context then return context end
	            end
	            return record.original(request,now,dt)
	        end)
	        registry.freePlanners[target]=record
	    end
	    plannerRoot=root
	end
	function control.prioritizeAirContact(original,request,now,dt,root)
	    if not preferences.autoTricks or not zeroHAccess:IsAllowed()or rootOf(player.Character)~=root
	        or type(request)~="table"or request.intent~="Shoot"or request.families or request.ground or request.noHeaders
	        or Input:GetFocusedTextBox()or control.cycling or not control.controlsReady()then return end
	    local ball=BallView.getBall()
	    if not ball or ball:GetAttribute("Possessor")~=0 then return end
	    local _,velocity=BallView.freeState()
	    local high=ball.Position.Y-BallView.groundBallY(ball.Position)>3
	    if not high and not(velocity and velocity.Y>6)then return end
	    return preferredTrick(original,request,now,dt,root,false)
	end
	selfSetup=newSoccerSelfSetup(control,preferences,zeroHAccess,currentNative,{solve=registry.solve,controlsReady=control.controlsReady,
	    moveSpeed=function()
	        local context=player.PlayerScripts:FindFirstChild("Mannequin")
	        local sprint=context and context:FindFirstChild("Sprint")
	        local held=sprint and sprint:GetState()==true or Mannequin.keepSprint and Mannequin.keepSprint()==true
	        local speed=require(gameModules.MannequinAnimation).Tuning.Speed
	        return held and speed.Sprint or speed.Jog
	    end,
	    finishReady=setupFinishReady,bicycleView=bicycleView,bicyclePlan=bicyclePlan,bicycleSolve=bicycleSolve,
	    bicycleFallback=function(context)
	        local aim=context and context.aim
	        if not context or not context.family.bicycle or not aim or aim.atGoal~=true
	            or aim.kind~="Point"or typeof(aim.point)~="Vector3"then return end
	        return {target=aim.point,curve=0,nativeFallback=true,from=context.plan.ball,
	            family=context.family.name,created=os.clock()}
	    end})
	control.selfSetup=selfSetup
	function control.setup(kind,options)
	    if trickExtras then trickExtras.cancel()end
	    return selfSetup.run(kind,options)
	end
	function control.afterSetupStrike(...)
	    selfSetup.afterStrike(...)
	    if trickExtras then trickExtras.afterStrike(...)end
	    local from,_,_,family=...
	    local plan=control.lastPlan
	    if plan and plan.preview and plan.family==family and typeof(from)=="Vector3"
	        and(plan.from-from).Magnitude<5 and os.clock()-plan.created<1 then
	        control.previewUntil=os.clock()+.4;control.previewPlan=plan;control.previewShot=plan
	        if control.updateTrajectory then control.updateTrajectory()end
	    end
	    local assisted=plan and plan.legit and plan.family==family and typeof(from)=="Vector3"and(plan.from-from).Magnitude<5
	    if preferences.legitMode and not(plan and plan.manualAerial)and legitDirector:finish(plan,assisted)then invalidateLegitPlans()end
	end
	local function gameIdentity(fn)
	    local previous=type(getthreadidentity)=="function"and getthreadidentity()or nil
	    if previous and type(setthreadidentity)=="function"then setthreadidentity(2)end
	    local result=table.pack(pcall(fn))
	    if previous and type(setthreadidentity)=="function"then setthreadidentity(previous)end
	    if not result[1]then error(result[2])end
	    return table.unpack(result,2,result.n)
	end
	local function extraContext()
	    local c=player.Character;local root=rootOf(c);local ball=BallView.getBall()
	    if not root or not ball then return end
	    local id=c:GetAttribute("DribbleId");local owner=ball:GetAttribute("Possessor")
	    local _,_,event=BallView.freeSim()
	    local free=(owner==0 or BallView.getSource()=="released")and event and event.by==id
	    return {root=root,ball=ball,owns=id and id~=0 and owner==id,ownFree=free==true,
	        enemyOwned=owner~=0 and owner~=id and not free,outfield=c:GetAttribute("Role")=="Outfield"and characterTeam()~=nil,
	        speed=flat(root.AssemblyLinearVelocity).Magnitude}
	end
	local function moveInput()
	    local input=player.PlayerScripts:FindFirstChild("Mannequin")
	    local move=input and input:FindFirstChild("Move")
	    return move and move:GetState()or Vector2.zero
	end
	local function aerialControlsReady()
	    if not control.controlsReady()or capturingKey then return false end
	    local ui=player.PlayerGui:FindFirstChild("GameUI")
	    local practice=ui and ui:FindFirstChild("Practice")
	    local menu=practice and practice:FindFirstChild("Menu")
	    for _,name in ipairs({"Window","Shade"})do
	        local node=menu and menu:FindFirstChild(name)
	        local visible=node~=nil;local layer=false
	        while node and node~=player.PlayerGui and visible do
	            if node:IsA("GuiObject")and not node.Visible then visible=false
	            elseif node:IsA("ScreenGui")then layer=true;visible=node.Enabled end
	            node=node.Parent
	        end
	        if visible and layer then return false end
	    end
	    return true
	end
	trickExtras=newSoccerTrickExtras(control,preferences,zeroHAccess,selfSetup,{
	    clock=os.clock,serverTime=function()return workspace:GetServerTimeNow()end,spawn=task.spawn,
	    character=function()return player.Character end,typing=function()return Input:GetFocusedTextBox()~=nil end,
	    controlsReady=aerialControlsReady,
	    matchesAerialFamily=AerialPolicy.matches,
	    context=extraContext,moveInput=moveInput,busy=function()return require(client.SkillMoves.Playback).busy()end,
	    readyFinish=function()
	        local character=player.Character;local animator=character and Mannequin.getAnimator(character)
	        return character and character:GetAttribute("BodyState")=="Animated"and animator
	            and not(animator.body and animator.body.active)and not require(client.KickClient).cancellable()
	    end,
	    matchesStrike=function(context,from,at)
	        return typeof(from)=="Vector3"and(from-context.plan.ball).Magnitude<6
	            and type(at)=="number"and math.abs(at-context.plan.t)<.35
	    end,
	    flick=function(direction,speed)return gameIdentity(function()return require(client.SkillMoves.Playback).request({kind="Flick",dir=direction},speed)end)end,
	    needsRecovery=function(context)
	        local point,velocity=BallView.freeState();if not point or not velocity then return false end
	        local direction=moveInput();local camera=workspace.CurrentCamera.CFrame
	        local wanted=flat(camera.RightVector)*direction.X+flat(camera.LookVector)*direction.Y
	        local horizontal=flat(velocity)
	        return SetupPolicy.airTurn({moving=wanted.Magnitude>.2,ballMoving=horizontal.Magnitude>2,
	            height=point.Y-(BallView.groundBallY(point)-.84),near=flat(point-context.root.Position).Magnitude<10,
	            directionDot=wanted.Magnitude>.2 and horizontal.Magnitude>2 and wanted.Unit:Dot(horizontal.Unit)or 1})
	    end,
	    recover=function()return selfSetup.recover()end,
	    cancelContact=function(context)
	        control.pendingTrickPlan=nil
	        local root=rootOf(player.Character);local cancel=root and currentNative("cancel",root)
	        if cancel then for _,v in pairs(debug.getupvalues(cancel))do
	            if type(v)=="table"and v.id==context.id and v.plan and not v.struck then gameIdentity(function()cancel(true)end);break end
	        end end
	    end,
	    beginContact=function(context)return gameIdentity(function()
	        local begin=currentNative("begin",rootOf(player.Character));assert(begin,"Contact controls unavailable")
	        control.pendingTrickPlan=context.preparedShot;control.pendingBicycleAim=context.preparedBicycle
	        begin(context)
	    end)end,
	    planFinish=function(choice)return gameIdentity(function()
	        local root=rootOf(player.Character);local planner=root and currentNative("planFree",root)
	        if not planner then return end
	        return preferredTrick(planner,{intent="Shoot",charge=1,maxLead=1},workspace:GetServerTimeNow(),.016,root,false,true,choice)
	    end)end,
	})
	control.trickExtras=trickExtras
	local warming,nextWarm,warmDuration=false,0,.05
	local function warmShot()
	    if workerBusy or pending or warming or os.clock()<nextWarm or not preferences.silentGoal or not zeroHAccess:IsAllowed()
	        or Input:GetFocusedTextBox()or Input:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
	        or selfSetup.busy or selfSetup.bicycle or selfSetup.chain or control.extraActive or not control.inShootingRange()then return end
	    local state=DribbleClient.kickState();local root=rootOf(player.Character)
	    if not state or not root then return end
	    nextWarm=os.clock()+.2;warming=true
	    task.spawn(function()
	        local started=os.clock();local epoch=shotEpoch
	        local ok=pcall(function()gameIdentity(function()
	            local situation=currentNative("situation",root);if not situation then return end
	            local from=BallPath.sample(state.seg,workspace:GetServerTimeNow()+.25+math.min(warmDuration,.2),state.P)
	            local aim=control.aim({},"Shoot",from);if not aim then return end
	            local ground=BallView.groundBallY(from)
	            local pick=Kick.Select.pick(situation("Shoot",aim,1,2,flat(root.AssemblyLinearVelocity),from.Y,ground,true))
	            if not pick or not pick.family or pick.family.header or pick.family.bicycle or pick.family.dive then return end
	            local p={family=pick.family,charge=1,foot=pick.foot or 2,from=from,groundY=ground,aim=aim,
	                P=Kick.Flight.params(BallView.getBall()),errorScale=0,straight=true,exact=pick.exact,
	                maxLaunch=pick.maxLaunch,rng=Random.new(42),idleWarm=true}
	            local existing=findPlan(p)
	            if existing and(existing.complete or flat(root.AssemblyLinearVelocity).Magnitude>3)then return end
	            local quick=not existing
	            local plan=control.evaluate(p,true,quick)
	            if plan and control.active and epoch==shotEpoch then savePlan(plan,not quick)end
	        end)end)
	        if ok then warmDuration=math.min(.2,os.clock()-started)end
	        control.warmAttempts=(control.warmAttempts or 0)+1
	        control.warmPlans=#planBank
	        control.warmFailed=not ok
	        warming=false
	    end)
	end
	local previewBusy,nextPreview=false,0
	function control.wantsNativeTrajectory()
	    return preferences.showTrajectory and not control.previewShot
	        and Input:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
	        and not Input:GetFocusedTextBox()and not GuiService.MenuIsOpen
	        and not(selfSetup.busy or selfSetup.chain or selfSetup.bicycle or control.extraActive)
	end
	function control.captureTrajectoryParameters(parameters)
	    if type(parameters)~="table"or not parameters.family or typeof(parameters.from)~="Vector3"then return end
	    if not control.previewHeld then control.fullCharge("Shoot")end
	    control.nativeTrajectoryParameters=table.clone(parameters)
	    control.nativeTrajectoryAt=os.clock()
	end
	function control.refreshTrajectory()
	    if previewBusy or os.clock()<nextPreview and not control.previewUrgent or not preferences.showTrajectory or not preferences.silentGoal
	        or not control.previewHeld or control.previewShot or not Input:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
	        or Input:GetFocusedTextBox()or GuiService.MenuIsOpen or not zeroHAccess:IsAllowed()or not control.inShootingRange()
	        or selfSetup.busy or selfSetup.chain or selfSetup.bicycle or control.extraActive then return end
	    local root=rootOf(player.Character)
	    local parameters=control.nativeTrajectoryParameters
	    if not root or not parameters or os.clock()-(control.nativeTrajectoryAt or 0)>.25 then return end
	    local p=table.clone(parameters)
	    p.rng=Random.new(42);p.errorScale=0;p.previewOnly=true
	    local epoch=shotEpoch;local direction=control.curveDirection()
	    previewBusy=true;control.previewUrgent=false;nextPreview=os.clock()+.05
	    task.spawn(function()
	        local started=os.clock()
	        local function publish(plan)
	            if plan and control.active and epoch==shotEpoch and control.previewHeld and not control.previewShot
	                and zeroHAccess:IsAllowed()and root==rootOf(player.Character)and plan.curveDirection==control.curveDirection()then
	                control.previewPlan=plan;control.previewGuideUpdates=(control.previewGuideUpdates or 0)+1
	                control.updateTrajectory()
	            end
	        end
	        local ok,message=pcall(function()gameIdentity(function()
	            if not control.active or epoch~=shotEpoch or not control.previewHeld or control.previewShot or direction~=control.curveDirection()then return end
	            local plan
	            local ready=findPlan(p)
	            local shown=trajectory.plan
	            if not ready and shown and shown.family==p.family.name and shown.curveDirection==direction
	                and LegitPolicy.matchesDirection(direction,shown.curve)then ready=shown end
	            if ready then
	                local input=parametersFor(p,ready.target,ready.curve)
	                local solution=solveCandidate(input)
	                local hit,time,clearance,path,margin=crossing(input,solution,goalFor(p.from),true)
	                if hit then
	                    plan=table.clone(ready);plan.from=p.from;plan.created=os.clock();plan.keeperMargin=margin;plan.clearance=clearance
	                    plan.previewVel=solution.vel;plan.previewSpin=solution.spin
	                    plan.preview=SoccerTrajectoryPreview.sample(path,time,Kick.Flight.STEP,hit)
	                end
	            end
	            if not plan then plan=control.evaluate(p,true,true)end
	            publish(plan) -- Do not hide a usable guide while a larger search yields.
	            if not plan then
	                p.previewOnly=nil
	                plan=control.evaluate(p,true,true);publish(plan)
	            end
	            if not plan or(not ready and(plan.keeperMargin or 20)<6)then
	                p.previewOnly=nil
	                local refined=control.evaluate(p,true,false)
	                if refined and control.active and epoch==shotEpoch then savePlan(refined,true);publish(refined)end
	            end
	        end)end)
	        control.previewGuideMs=(os.clock()-started)*1000;control.previewGuideFailed=not ok
	        control.previewGuideError=not ok and tostring(message)or nil;previewBusy=false
	    end)
	end
	local function resetPlanning(reason)
	    legitDirector:clear()
	    shotEpoch+=1;pending=nil;cached=nil;table.clear(planBank);shotCache:clear();shotBudget:invalidate()
	    control.pendingBicycleAim=nil;control.pendingTrickPlan=nil;table.clear(aimedTargets)
	    control.lastPlan=nil;control.aimTarget=nil
	    control.lastIntent=nil;control.previewIntent=nil;control.chargingUntil=nil
	    control.previewHeld=false;control.previewPlan=nil;control.previewUntil=nil;control.previewShot=nil;control.previewUrgent=false;control.releasedPreviewPlan=nil;control.releasedPreviewAt=nil;control.committedPreviewPlan=nil;control.committedPreviewAt=nil;trajectory.hide()
	    control.nativeTrajectoryParameters=nil;control.nativeTrajectoryAt=nil;control.nativePreviewThread=nil
	    control.lastSeed=nil;control.lastFallback=nil;control.lastSeedDirection=nil;control.lastFallbackDirection=nil;nativeCharacterCache=nil
	    control.status="Ready for a new shot"
	    reason=type(reason)=="string"and reason or "Game state reset; restart your setup"
	    if selfSetup then
	        local ok,message=pcall(selfSetup.cancel,reason)
	        if not ok then control.lastSetupError=tostring(message)end
	    end
	    if trickExtras then
	        local ok,message=pcall(trickExtras.cancel,reason)
	        if not ok then control.lastTrickError=tostring(message)end
	    end
	end
	table.insert(connections,workspace:GetAttributeChangedSignal("GoalLineJudged"):Connect(function()
	    if workspace:GetAttribute("GoalLineJudged")==true then
	        resetPlanning("Goal scored; waiting for reset")
	    end
	end))
	table.insert(connections,player.CharacterAdded:Connect(function()resetPlanning("Character changed; restart your setup")end))
	local lastBall=BallView.getBall()
	function control.findSetupBicycle(original,parameters)
	    return selfSetup.findBicycle(original,parameters)
	end
	if not registry.bicycleFinder then
	    local record={}
	    record.original=hookfunction(Kick.Bicycle.find,function(parameters)
	        local handler=registry.handler
	        if handler and handler.active and handler.findSetupBicycle and handler.selfSetup and handler.selfSetup.findWindow then
	            return handler.findSetupBicycle(record.original,parameters)
	        end
	        return record.original(parameters)
	    end)
	    registry.bicycleFinder=record
	end
	if Kick.Header and not registry.headerFinder then
	    local record={}
	    record.original=hookfunction(Kick.Header.find,function(parameters)
	        local handler=registry.handler
	        if handler and handler.active and handler.selfSetup and handler.selfSetup.headerWindow then
	            return handler.selfSetup.findHeader(record.original,parameters)
	        end
	        return record.original(parameters)
	    end)
	    registry.headerFinder=record
	end
	registry.setupStrikes=registry.setupStrikes or {}
	local dribbleClient=require(client.DribbleClient)
	for _,name in ipairs({"strike","strikeFree"})do
	    if not registry.setupStrikes[name]then
	        local record={}
	        record.original=hookfunction(dribbleClient[name],function(...)
	            local result=table.pack(record.original(...))
	            local handler=registry.handler
	            if result[1]and handler and handler.active and handler.afterSetupStrike then
	                pcall(handler.afterSetupStrike,...)
	            end
	            return table.unpack(result,1,result.n)
	        end)
	        registry.setupStrikes[name]=record
	    end
	end
	Run:BindToRenderStep("ZeroHSelfBicycleGuide",Enum.RenderPriority.Input.Value+2,function(dt)
	    local ok,message=pcall(selfSetup.guide,dt)
	    if not ok then control.lastSetupError=tostring(message);selfSetup.cancel("Bicycle positioning unavailable")end
	end)
	Run:BindToRenderStep("ZeroHFullShotCharge",Enum.RenderPriority.Input.Value,function(dt)
	    trajectory.render(dt)
	    if control.chargingUntil and(os.clock()<control.chargingUntil or Input:IsMouseButtonPressed(Enum.UserInputType.MouseButton1))then
	        local ok=pcall(control.enforceFullCharge)
	        if not ok then control.chargingUntil=nil end
	    end
	end)
	function control.trickStep()
	    if not preferences.autoTricks then control.trickStatus="Off";return end
	    if not control.controlsReady()then control.trickStatus="Game controls paused";return end
	    if selfSetup.blocksFinishes()then control.trickStatus="Self setup: manual finish";return end
	    if os.clock()<nextTrick then return end
	    nextTrick=os.clock()+.3
	    local character=player.Character
	    local root=rootOf(character)
	    local ball=BallView.getBall()
	    if not root or not ball or character:GetAttribute("Role")=="Goalkeeper"or not characterTeam()then
	        control.trickStatus="Waiting for an outfield ball";return
	    end
	    if not control.inShootingRange()or ball:GetAttribute("Possessor")~=0 then
	        control.trickStatus="Waiting for a loose ball in range";return
	    end
	    if (ball.Position-root.Position).Magnitude>28 then control.trickStatus="Ball is out of contact range";return end
	    local animator=Mannequin.getAnimator(character)
	    local kickClient=require(client.KickClient)
	    if not animator or character:GetAttribute("BodyState")~="Animated"or kickClient.cancellable()
	        or (animator.body and animator.body.active)or require(client.SkillMoves.Playback).busy()
	        or Input:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)then return end
	    for _,state in pairs(debug.getupvalues(registry.releaseOriginal or registry.releaseTarget))do
	        if type(state)=="table"and state.intent and (state.button or state.untilT)then return end
	    end
	    local flight=ball:GetAttribute("KickFlight")
	    if flight==lastTrickFlight then control.trickStatus="One finish attempt per ball";return end
	    if trickRoot~=root then
	        trickRoot=root;trickPlanner=currentNative("planFree",root);trickBegin=currentNative("begin",root)
	    end
	    if not trickPlanner or not trickBegin then control.trickStatus="Waiting for contact controls";return end
	    local now=workspace:GetServerTimeNow()
	    local context=preferredTrick(trickPlanner,{intent="Shoot",charge=1,maxLead=.8},now,.016,root,true)
	    if not context then control.trickStatus="No suitable trick contact";return end
	    local goal=goalFor(context.plan.ball)
	    if not goal then return end
	    if not context.aim then
	        local side=root.Position.Z>goal.z and -1 or 1
	        context.aim=pointAim(context.plan.ball,targetAt(goal,side,targetHeight(goal)))
	    end
	    local parameters={family=context.family,charge=1,foot=context.plan.leg,from=context.plan.ball,
	        groundY=BallView.groundBallY(context.plan.ball),aim=context.aim,P=Kick.Flight.params(ball),
	        exact=context.pick.exact,straight=context.pick.straight,errorScale=0,rng=Random.new(42),maxLaunch=context.pick.maxLaunch}
	    local solution=registry.solve(parameters)
	    local point=crossing(parameters,solution,goal)
	    local allowed=SoccerAutomationPolicy.trick({enabled=true,ready=true,inRange=true,freeBall=true,busy=false,
	        repeated=false,nearBall=true,predictedGoal=point~=nil,contactTime=context.plan.t-now})
	    if not allowed then control.trickStatus="No safe trick goal path";return end
	    if not control.active or not preferences.autoTricks or control.cycling or not zeroHAccess:IsAllowed()then return end
	    trickBegin(context)
	    control.trickAttempts=(control.trickAttempts or 0)+1
	    control.lastTrickFamily=context.family.name
	    control.trickStatus="Attempting "..context.family.label
	    lastTrickFlight=flight;nextTrick=os.clock()+1.5
	end
	autoplay=newSoccerAutoplay(control,preferences,zeroHAccess)
	control.autoplay=autoplay
	function control.defenseStep()
	    if not control.active or not zeroHAccess:IsAllowed() or os.clock()<nextDefense
	        or not (preferences.autoPoke or preferences.autoSlide) or Input:GetFocusedTextBox() or control.cycling or not control.controlsReady()then return end
	    local character=player.Character
	    local root=rootOf(character)
	    local ball=BallView.getBall()
	    local team=characterTeam()
	    if not root or not ball or not team then control.defenseStatus="Waiting for the match";return end
	    local ownerId=ball:GetAttribute(DribbleRules.ATTR_POSSESSOR)
	    local owner
	    if type(ownerId)=="number" and ownerId~=0 then
	        for _,model in ipairs(Collection:GetTagged("MannequinCharacter")) do
	            if model:IsA("Model") and model:GetAttribute(DribbleRules.ATTR_CHARACTER_ID)==ownerId then owner=model;break end
	        end
	    end
	    if not owner or owner==character or owner:GetAttribute("Team")==team then
	        control.defenseStatus="No opponent possession";return
	    end
	    if owner:GetAttribute("Role")=="Goalkeeper" then control.defenseStatus="Keeper possession";return end
	    local ownerRoot=rootOf(owner)
	    if not ownerRoot then return end
	    local position,velocity=BallView.freeState()
	    position=typeof(position)=="Vector3" and position or ball.Position
	    velocity=typeof(velocity)=="Vector3" and velocity or Vector3.zero
	    local displacement=flat(position-root.Position)
	    local distance=displacement.Magnitude
	    if distance<.05 then return end
	    local forward=flat(root.CFrame.LookVector).Unit
	    local motion=flat(root.AssemblyLinearVelocity)
	    local speed=motion.Magnitude
	    local slideDirection=speed>3 and motion.Unit or forward
	    local ground=root:FindFirstChild("GroundSensor")
	    local animator=Mannequin.getAnimator(character)
	    local origin=root.Position
	    if animator and typeof(animator.visualOffset)=="Vector3"then origin+=animator.visualOffset end
	    local offset=position-origin
	    local pokeDistance,facingDot=SoccerAutomationPolicy.pokeContact({x=offset.X,z=offset.Z,
	        ballX=velocity.X,ballZ=velocity.Z,playerX=motion.X*.7,playerZ=motion.Z*.7,
	        time=PokeLegs.CONTACT,forwardX=forward.X,forwardZ=forward.Z})
	    -- The native preflight checks from the current visual root, before it
	    -- starts moving. Relative contact reach alone can launch its dry fallback.
	    local nativeOffset=flat(position+flat(velocity)*PokeLegs.CONTACT-origin)
	    local nativePokeDistance=nativeOffset.Magnitude
	    local nativePokeDot=nativePokeDistance>.01 and nativeOffset.Unit:Dot(forward)or 1
	    local escapePokeDistance=SoccerAutomationPolicy.pokeContact({x=offset.X,z=offset.Z,
	        ballX=velocity.X,ballZ=velocity.Z,playerX=motion.X*.7,playerZ=motion.Z*.7,
	        time=PokeLegs.CONTACT+.04,forwardX=forward.X,forwardZ=forward.Z})
	    local busy=animator and (animator.kick or (animator.kickS and not animator.kickS.done)
	        or PokeLegs.active(animator) or (animator.body and animator.body.active))
	    local slideSpeed=math.clamp(speed*1.05,9,32)
	    local contactTime=math.clamp(distance/slideSpeed,.08,.45)
	    local future=position+flat(velocity)*contactTime
	    local intercept=root.Position+slideDirection*slideSpeed*contactTime
	    local teammateInLane=false
	    for _,other in ipairs(Players:GetPlayers()) do
	        local model=other.Character
	        local part=rootOf(model)
	        if other~=player and part and model:GetAttribute("Team")==team then
	            local offset=flat(part.Position-root.Position)
	            local along=offset:Dot(slideDirection)
	            if along>0 and along<distance+2 and (offset-slideDirection*along).Magnitude<2.5 then
	                teammateInLane=true;break
	            end
	        end
	    end
	    local attack=attackedMouths(character)[1]
	    local unsafeOwnGoal=false
	    if attack then
	        for _,frame in ipairs(Collection:GetTagged("SoccerGoalFrame")) do
	            if frame:IsA("BasePart") and math.abs(frame.Position.X-attack.x)>100 then
	                local offset=flat(frame.Position-root.Position)
	                if offset.Magnitude<18 and offset.Magnitude>.01 and forward:Dot(offset.Unit)>.65 then unsafeOwnGoal=true end
	            end
	        end
	    end
	    local now=workspace:GetServerTimeNow()
	    local pokeReady=tonumber(player:GetAttribute("PokeReadyAt")) or 0
	    local slideReady=tonumber(player:GetAttribute("SlideReadyAt")) or 0
	    local ownerFacing=flat(ownerRoot.CFrame.LookVector)
	    local state={
	        playing=character:GetAttribute("BodyState")=="Animated" and character:GetAttribute("Role")~="Goalkeeper",
	        grounded=ground and ground.SensedPart~=nil,busy=busy and true or false,
	        opponentHasBall=true,unsafeOwnGoal=unsafeOwnGoal,
	        ballHeight=position.Y-(BallView.groundBallY(position)-ballRadius),maxHeight=PokeLegs.MAX_HEIGHT,
	        pokeEnabled=preferences.autoPoke,pokeReady=now>=pokeReady,pokeDistance=pokeDistance,
	        pokeRange=PokeLegs.MAX_REACH-.6,facingDot=facingDot,
	        minimumPokeDot=math.cos(math.min(PokeLegs.MAX_TURN,math.rad(65))),
	        nativePokeRange=PokeLegs.MAX_REACH-.35,nativePokeDistance=nativePokeDistance,nativePokeDot=nativePokeDot,
	        escapePokeDistance=escapePokeDistance,
	        slideEnabled=preferences.autoSlide,slideReady=now>=slideReady,speed=speed,distance=distance,
	        slideDot=displacement.Unit:Dot(slideDirection),
	        lateralError=(displacement-slideDirection*displacement:Dot(slideDirection)).Magnitude,
	        fromBehind=ownerFacing.Magnitude>.01 and ownerFacing.Unit:Dot(displacement.Unit)>.8,
	        teammateInLane=teammateInLane,interceptDistance=flat(future-intercept).Magnitude,
	    }
	    local action,reason=chooseDefense(state)
	    control.defenseStatus=reason
	    control.lastDefenseState=state
	    if not action then return end
	    local scripts=player.PlayerScripts
	    local context=scripts:FindFirstChild(action=="poke" and "Poke" or "Mannequin")
	    local binding=context and context:FindFirstChild(action=="poke" and "Poke" or "Slide")
	    if not binding or not context.Enabled or type(firesignal)~="function" then return end
	    nextDefense=os.clock()+.3
	    local before=action=="poke" and pokeReady or slideReady
	    firesignal(binding.Pressed)
	    local after=tonumber(player:GetAttribute(action=="poke" and "PokeReadyAt" or "SlideReadyAt")) or 0
	    if after>before then
	        nextDefense=os.clock()+.45
	        if action=="poke" then control.pokes=(control.pokes or 0)+1 else control.slides=(control.slides or 0)+1 end
	        control.defenseStatus=action=="poke" and "Poke started" or "Slide tackle started"
	    end
	end
	function control.updateTrajectory()
	    local plan=control.previewPlan
	    local root=rootOf(player.Character)
	    local charging=control.previewHeld and Input:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
	    local fired=plan and plan==control.previewShot and(charging or os.clock()<(control.previewUntil or 0))
	    local visible=preferences.showTrajectory and preferences.silentGoal and(charging or fired)
	        and not Input:GetFocusedTextBox()and not GuiService.MenuIsOpen and zeroHAccess:IsAllowed()and root
	        and not(selfSetup.busy or selfSetup.chain or selfSetup.bicycle or control.extraActive)
	        and plan and plan.preview and(fired or os.clock()-plan.created<1.25)
	        and(fired or(root.Position-plan.from).Magnitude<24)and(fired or plan.curveDirection==control.curveDirection())and control.inShootingRange()
	    trajectory.step(os.clock(),plan and plan.preview,visible,plan and plan.curveDirection,plan)
	end
	table.insert(connections, Run.Heartbeat:Connect(function(dt)
	    autoplay.fastStep(dt)
	    selfSetup.tick()
	    trickExtras.tick()
	    control.refreshTrajectory()
	    elapsed += dt
	    if elapsed < .1 then return end
	    elapsed = 0
	    local currentBall=BallView.getBall()
	    if currentBall~=lastBall then lastBall=currentBall;resetPlanning("Ball reset; restart with possession")end
	    bindTrickPriority()
	    lastTeam = characterTeam() or lastTeam
	    control.updateRange()
	    autoplay.step()
	    if not control.cycling and zeroHAccess:IsAllowed()and not Input:GetFocusedTextBox()then
	        local previousIdentity=type(getthreadidentity)=="function"and getthreadidentity()or nil
	        if previousIdentity and type(setthreadidentity)=="function"then setthreadidentity(2)end
	        local ok,message=pcall(control.trickStep)
	        if previousIdentity and type(setthreadidentity)=="function"then setthreadidentity(previousIdentity)end
	        if not ok then control.trickStatus="Trick contact unavailable";control.lastTrickError=tostring(message);nextTrick=os.clock()+2 end
	    end
	    control.defenseStep()
	    control.updateTrajectory()
	    warmShot()
	    if pending and not workerBusy and not warming then
	        local parameters = pending
	        pending = nil
	        if not DribbleClient.kickState()and not Input:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)then return end
	        local ready=findPlan(parameters)
	        if ready and ready.complete then return end
	        workerBusy = true
	        task.spawn(function()
	            local ok, plan = pcall(control.evaluate, parameters, true)
	            if control.active then
	                if ok and plan then savePlan(plan,true)
	                elseif ok then control.status="No safe predicted goal path"
	                else control.status="Trajectory calculation unavailable" end
	            end
	            workerBusy = false
	        end)
	    end
	end))
	function control.feedback()
	    local plan = control.lastPlan or cached
	    if plan and(type(plan.height)~="number"or type(plan.time)~="number"or type(plan.clearance)~="number")then return control.status.."\n\nAerial finish selected."end
	    if not plan then return control.status .. "\n\nTap Shoot to plan its trajectory."..
	        (preferences.autoTricks and "\n\nTricks: "..(control.trickStatus or "Waiting")or "") end
	    return(plan.curveDirection and("Curve direction: "..plan.curveDirection.."\n\n")or "Smart curve direction\n\n")..(plan.legit and "Legit mode / mouse area\n\n"or "")..string.format("Curve  %+.0f / 70\n\nFlight  %.2f s - %s\n\nGoal height  %.0f%%\n\nClearance  %.1f studs\n\nCandidates  %d",
	        plan.curve, plan.time, plan.airborne and "airborne" or "bounce / roll",plan.height*100,plan.clearance, control.candidates)
	end
	function control.defenseFeedback()
	    return string.format("%s\n\nPokes started  %d\n\nSlides started  %d\n\nNative cooldowns and possession checks stay active.",
	        control.defenseStatus or "Waiting for an opening",control.pokes or 0,control.slides or 0)
	end
	function control.cleanup()
	    if not control.active then return end
	    control.active = false
	    local failed={}
	    local function release(name,fn)
	        local ok,result=pcall(fn)
	        if not ok or result==false then failed[#failed+1]=name end
	    end
	    release("trajectory",trajectory.cleanup)
	    release("range",destroyRange)
	    release("keeper",autoplay.cleanup)
	    release("skills",selfSetup.cleanup)
	    release("extras",trickExtras.cleanup)
	    release("opponents",function()opponentIndex:cleanup()end)
	    release("budget",function()shotBudget:invalidate()end)
	    release("bicycle render",function()Run:UnbindFromRenderStep("ZeroHSelfBicycleGuide")end)
	    release("charge render",function()Run:UnbindFromRenderStep("ZeroHFullShotCharge")end)
	    pending, cached = nil, nil
	    table.clear(planBank);table.clear(aimedTargets)
	    release("cache",function()shotCache:clear()end)
	    control.pendingBicycleAim=nil;control.pendingTrickPlan=nil;control.lastPlan=nil;control.aimTarget=nil
	    control.previewHeld=false;control.previewPlan=nil;control.previewUntil=nil;control.previewShot=nil;control.releasedPreviewPlan=nil;control.releasedPreviewAt=nil;control.committedPreviewPlan=nil;control.committedPreviewAt=nil
	    control.chargingUntil=nil;capturingKey=false;control.binding=false
	    nativeCharacterCache=nil;trickRoot=nil;trickPlanner=nil;trickBegin=nil
	    if registry.handler == control then registry.handler = nil end
	    for i,connection in ipairs(connections)do release("connection "..i,function()connection:Disconnect()end)end
	    table.clear(connections)
	    if env.ZeroHRealSoccerControl == control then env.ZeroHRealSoccerControl = nil end
	    control.lastCleanupError=#failed>0 and table.concat(failed,", ")or nil
	    env.ZeroHLastSoccerCleanup={revision=control.skillsRevision,failed=failed}
	    return #failed==0
	end
	return control
end
-- END SOCCER CONTROLLER
-- BEGIN BASKETBALL CONTROLLER
scriptLaunchers[10773229738] = function()
	-- ZeroH Hub - Basketball Duels, verified against place version 452.
	-- Interface follows the ZeroH universal hub's sunset-glass design system.
	local env = getgenv()
	local STATE = hubExecutionState or getfenv().STATE
	local saved={}
	if env.ZeroHAutoGreen then
	    for _,key in ipairs({"enabled","usePercentage","percentage","autoBlock","autoSteal","stealInterval","defenseRange","preserveFakes","jumpersOnly","showHUD","timingOffset","autoDribble","dribbleInterval"}) do
	        saved[key]=env.ZeroHAutoGreen[key]
	    end
	end
	if env.ZeroHAutoGreen and env.ZeroHAutoGreen.cleanup then env.ZeroHAutoGreen.cleanup() end
	assert(game.PlaceId == 134954408729617, "ZeroH Hub: join Basketball Duels")
	local control = {
	    enabled=false, usePercentage=false, percentage=100, assisted=0, shots=0,
	    autoBlock=false, autoSteal=false, stealInterval=0.85, defenseRange=6,
	    preserveFakes=true, jumpersOnly=false, showHUD=true, timingOffset=0,
	    autoDribble=false, dribbleInterval=0.65,
	    blocks=0, steals=0, graded=0, greens=0, history={},
	}
	for key,value in pairs(saved) do control[key]=value end
	env.ZeroHAutoGreen = control
	local connections, overrides = {}, {}
	local alive, gui = true, nil
	local pending, latest = nil, nil
	local lastPollAt=nil
	local pollStep=1/60
	local function connect(signal, fn)
	    local c=signal:Connect(fn)
	    table.insert(connections,c)
	    return c
	end
	local function override(object,key,fn)
	    local original=object[key]
	    if STATE and STATE.override then STATE.override(object,key,fn) else object[key]=fn end
	    table.insert(overrides,function() if object[key]==fn then object[key]=original end end)
	end
	function control.cleanup()
	    if not alive then return end
	    alive=false
	    control.enabled=false
	    control.active=false
	    for _,c in ipairs(connections) do c:Disconnect() end
	    for i=#overrides,1,-1 do overrides[i]() end
	    if gui then gui:Destroy() end
	    if env.ZeroHAutoGreen==control then env.ZeroHAutoGreen=nil end
	end
	if STATE and STATE.onCleanup then STATE.onCleanup(control.cleanup) end
	local Iso=game:GetService("ReplicatedStorage"):WaitForChild("Iso",10)
	assert(Iso,"Basketball Duels modules unavailable")
	local Input=require(Iso:FindFirstChild("Input") :: any)
	local FX=require(Iso:FindFirstChild("FX") :: any)
	local Sim=require(Iso:FindFirstChild("Sim") :: any)
	local Config=require(Iso:FindFirstChild("Config") :: any)
	local rng=Random.new()
	-- The live offense closure holds state at upvalue 1 and the local player index at 3.
	-- Validate the layout on each read; an update disables dependent features instead of guessing.
	local function context()
	    local ok,s,p,idx=pcall(function()
	        local offense=debug.getupvalue(Input.verbs.shootDown,1)
	        if type(offense)~="function" then return nil end
	        local state=debug.getupvalue(offense,1)
	        local index=debug.getupvalue(offense,3)
	        if type(state)~="table" or type(state.players)~="table" or type(index)~="number" then return nil end
	        return state,state.players[index],index
	    end)
	    if ok and s and p and type(p.x)=="number" and type(p.y)=="number" then return s,p,idx end
	    return nil
	end
	control.context=context
	local lastBlock,lastSteal=-math.huge,-math.huge
	local function defend(packet,s,p,now)
	    if not s or s.phase~="live" or p.out or p.fall or (p.stumble or 0)>0.2 then return end
	    if (p.z or 0)>0.1 or (p.jumpT or -1)>=0 then return end
	    local b=s.ball
	    local opponent=b and b.state=="held" and s.players[b.owner]
	    if not opponent or opponent.team==p.team or opponent.out then return end
	    local dx,dy=opponent.x-p.x,opponent.y-p.y
	    local distance=math.sqrt(dx*dx+dy*dy)
	    if distance>control.defenseRange then return end
	    local g=opponent.gather
	    local hasJump,hasTap=false,false
	    for _,a in ipairs(packet.actions) do
	        hasJump=hasJump or a.t=="jump"
	        hasTap=hasTap or a.t=="tap"
	    end
	    if control.autoBlock and g and type(g.fill)=="number" and g.fill>0
	        and (g.t or 0)/g.fill>=0.45 and now-lastBlock>=0.75
	        and s.time-(p.landT or -9)>=0.4 and not hasJump then
	        table.insert(packet.actions,{t="jump"})
	        lastBlock=now
	        control.blocks=control.blocks+1
	    elseif control.autoSteal and not g and (p.reachCd or 0)<=0 and not hasTap
	        and (b.secure or 0)<=0 and now-lastSteal>=control.stealInterval then
	        table.insert(packet.actions,{t="tap"})
	        lastSteal=now
	        control.steals=control.steals+1
	    end
	end
	control.defend=defend
	local lastDribble=-math.huge
	local function dribble(packet,s,p,now)
	    if not control.autoDribble or not s or not p or s.phase~="live" then return end
	    if not s.ball or s.ball.state~="held" or s.ball.owner~=p.idx then return end
	    if p.out or p.fall or p.gather or p.move or (p.stumble or 0)>0
	        or (p.z or 0)>0.1 or (p.jumpT or -1)>=0 or (p.moveCd or 0)>0 then return end
	    if Input.holding() or now-lastDribble<control.dribbleInterval then return end
	    -- Manual actions, especially shot starts and passes, take priority this frame.
	    if #packet.actions>0 then return end
	    table.insert(packet.actions,{t="cross",b=1,gap=now-lastDribble<=1 and now-lastDribble or nil})
	    lastDribble=now
	end
	control.dribble=dribble
	local originalPreview=Sim.previewGather
	override(Sim,"previewGather",function(s,p,...)
	    local g=originalPreview(s,p,...)
	    if pending and g and type(g.fill)=="number" then
	        pending.fill=g.fill
	        pending.team=p.team
	        pending.gather=g
	    end
	    return g
	end)
	local originalMeter=FX.meter
	override(FX,"meter",function(p,s,visible,...)
	    local _,own,idx=context()
	    if visible and p and p.gather and own and (p.idx or p.team)==idx then
	        latest={p=p,at=os.clock()}
	    end
	    return originalMeter(p,s,visible,...)
	end)
	local originalFlash=FX.flash
	override(FX,"flash",function(event,...)
	    local _,_,idx=context()
	    if event and idx and (event.pi or event.team)==idx then
	        local now=os.clock()
	        local previous=control.history[1]
	        -- The network client flashes a prediction before the authoritative result.
	        -- A correction within 650 ms replaces that grade instead of counting another shot.
	        local correction=previous and now-previous.at<0.65
	        if correction then
	            if previous.grade=="GREEN" then control.greens=control.greens-1 end
	        else control.graded=control.graded+1 end
	        if event.grade=="GREEN" then control.greens=control.greens+1 end
	        local result={grade=tostring(event.grade or "?"),ms=event.ms,at=correction and previous.at or now}
	        if correction then control.history[1]=result else table.insert(control.history,1,result) end
	        if #control.history>6 then table.remove(control.history) end
	        control.lastResult=result
	    end
	    return originalFlash(event,...)
	end)
	local originalPoll=Input.poll
	override(Input,"poll",function(...)
	    local packet=originalPoll(...)
	    if not alive then return packet end
	    local now=os.clock()
	    if lastPollAt then pollStep=math.clamp(now-lastPollAt,1/240,0.1) end
	    lastPollAt=now
	    local s,own,localIndex=context()
	    defend(packet,s,own,now)
	    dribble(packet,s,own,now)
	    local ended=nil
	    for _,a in ipairs(packet.actions) do
	        if a.t=="holdStart" then
	            latest=nil
	            control.shots=control.shots+1
	            pending={
	                at=a.at or now,
	                selected=control.enabled and (not control.usePercentage or rng:NextNumber(0,100)<control.percentage),
	                released=false,
	            }
	        elseif a.t=="holdEnd" then ended=a end
	    end
	    local shot=pending
	    if not shot then return packet end
	    if not control.enabled or (s and s.phase~="live") then shot.selected=false end
	    if shot.released then
	        for i=#packet.actions,1,-1 do if packet.actions[i].t=="holdEnd" then table.remove(packet.actions,i) end end
	        if now-shot.at>2 then pending=nil end
	        return packet
	    end
	    if not shot.selected then
	        if ended then pending=nil end
	        return packet
	    end
	    local meter=latest and now-latest.at<0.15 and latest.p
	    local g=(own and own.gather) or (meter and meter.gather) or shot.gather
	    if control.jumpersOnly and g and (g.layup or (g.fin and g.fin~="jumper")) then
	        shot.selected=false
	        if ended then pending=nil end
	        return packet
	    end
	    if g and g.oop then shot.selected=false; return packet end
	    if control.preserveFakes and ended and (tonumber(ended.held) or now-shot.at)<0.16 then
	        pending=nil
	        return packet
	    end
	    -- Use current state for shot type, but the shot-start preview for its exact duration.
	    local fillTime=shot.fill or (g and g.fill)
	    local target=type(fillTime)=="number" and math.clamp(fillTime*Config.FE+control.timingOffset/1000,0,fillTime*1.3)
	    if not target then
	        if ended or now-shot.at>1.8 then pending=nil end
	        return packet
	    end
	    for i=#packet.actions,1,-1 do if packet.actions[i].t=="holdEnd" then table.remove(packet.actions,i) end end
	    local elapsed=now-shot.at
	    -- Release on the nearest input frame rather than waiting for a delayed meter tick.
	    local frameLead=math.min(pollStep*0.5,0.012)
	    if elapsed+frameLead>=target or elapsed>1.8 then
	        Input.verbs.shootUp()
	        shot.released=true
	        control.assisted=control.assisted+1
	        control.lastRelease={held=target,fill=fillTime,at=now,elapsed=elapsed,previewFill=shot.fill}
	        local team=localIndex or (own and own.team) or shot.team
	        if team then FX.shown={team=team,t=target,at=now} end
	        shot.releaseAction={t="holdEnd",held=target}
	        shot.target=target
	        table.insert(packet.actions,shot.releaseAction)
	    end
	    return packet
	end)
	
	-- Keep the exact per-shot duration through the controller's final packet processing.
	-- Installation is optional so solo/practice modes keep working without DuelIn.
	local networkOK,network=pcall(function()
	    local packages=game:GetService("ReplicatedStorage"):FindFirstChild("Packages")
	    assert(packages,"Game packages unavailable")
	    local Core=require(packages:FindFirstChild("Core") :: any)
	    return Core.GetService("S_DuelGame").DuelIn
	end)
	if networkOK and type(network)=="table" and type(network.Fire)=="function" then
	    local send=network.Fire
	    override(network,"Fire",function(self,mx,my,actions,...)
	        if alive and pending and pending.released and pending.releaseAction then
	            for _,action in ipairs(actions or {}) do
	                if action==pending.releaseAction and action.t=="holdEnd" then
	                    action.held=pending.target
	                    control.lastRelease.sentHeld=action.held
	                    control.lastRelease.sentAt=os.clock()
	                end
	            end
	        end
	        return send(self,mx,my,actions,...)
	    end)
	end
	control.active = true
	function control.disableAll()
	    control.enabled=false; control.autoBlock=false; control.autoSteal=false; control.autoDribble=false
	    if pending then pending.selected=false end
	end
	function control.resetStats()
	    control.assisted=0; control.shots=0; control.blocks=0; control.steals=0
	    control.greens=0; control.graded=0; control.history={}; control.lastResult=nil
	end
	function control.feedback()
	    local s,p=context()
	    local lines={}
	    if s and p and s.phase=="live" then
	        local ok,window,contest,distance,out=pcall(Sim.greenWindow,s,p)
	        if ok and type(window)=="number" and type(contest)=="number" and type(distance)=="number" then
	            table.insert(lines,string.format("Range: %.1f ft  /  Contest: %.0f%%",distance,contest*100))
	            local g=p.gather
	            if g and type(g.fill)=="number" then
	                local target=math.clamp(g.fill*Config.FE+control.timingOffset/1000,0,g.fill*1.3)
	                table.insert(lines,string.format("Target: %d ms  /  Window: +/- %d ms",target*1000,window*g.fill*1000))
	            else table.insert(lines,"Hold shoot to see the timing window") end
	            if out then table.insert(lines,"OUT OF RANGE") end
	        else table.insert(lines,"Shot info unavailable for this state") end
	    else table.insert(lines,"Waiting for a live game") end
	    table.insert(lines,string.format("Assists: %d  /  Greens: %d of %d",control.assisted,control.greens,control.graded))
	    table.insert(lines,string.format("Defense: %d blocks / %d steals",control.blocks,control.steals))
	    local recent={}
	    for i=1,math.min(3,#control.history) do
	        local result=control.history[i]
	        table.insert(recent,result.grade..(type(result.ms)=="number" and string.format(" (%d ms)",result.ms) or ""))
	    end
	    table.insert(lines,#recent>0 and table.concat(recent," / ") or "No release feedback yet")
	    return table.concat(lines,"\n")
	end
	return control
end
-- END BASKETBALL CONTROLLER

local function findCurrentProfile()
	if game.GameId > 0 then
		for _, profile in ipairs(profiles) do
			if profile.universeId == game.GameId then
				return profile
			end
		end
	end
	if game.PlaceId > 0 then
		for _, profile in ipairs(profiles) do
			if profile.placeId == game.PlaceId then
				return profile
			end
		end
	end
end

local currentProfile = findCurrentProfile()
local currentOutsideCatalog = not currentProfile and game.PlaceId > 0
if currentOutsideCatalog then
	currentProfile = {
		id = game.GameId > 0 and tostring(game.GameId) or ("place:" .. tostring(game.PlaceId)),
		universeId = game.GameId > 0 and game.GameId or nil,
		placeId = game.PlaceId,
		name = "Current game",
		genre = "Other",
		color = "#4E3B7F",
	}
	table.insert(profiles, currentProfile)
end

-- Public Roblox metadata snapshot, 2026-12-05. Visits are total plays.
local catalogVisits = {
	[10563114921] = 12515455924,
	[994732206] = 65822190802,
	[1686885941] = 90054350567,
	[383310974] = 45613149171,
	[10766972131] = 574182700,
	[7326934954] = 30803114399,
	[7660436108] = 178752691,
	[6035872082] = 19617631951,
	[3317771874] = 2740354081,
	[6701277882] = 4851720188,
	[3183403065] = 2722047365,
	[66654135] = 32580758154,
	[5569032992] = 8136314150,
	[5750914919] = 5209307575,
	[10765288803] = 516909349,
	[10773618503] = 144190355,
	[10778869268] = 36968887,
	[10629695169] = 78934200,
	[601130232] = 4733642072,
	[3508322461] = 8102319173,
	[2711375305] = 8433446305,
	[5361032378] = 2339679896,
	[4658598196] = 1271716847,
	[6739698191] = 1789119063,
	[5203828273] = 11438899718,
	[10775182046] = 46442919,
	[3647333358] = 9569499573,
	[3808081382] = 19752152750,
	[1451439645] = 4134503966,
	[7529591378] = 180184429,
	[6331902150] = 6013039915,
	[10774784939] = 31004946,
	[10772066587] = 121076919,
	[4778845442] = 6288732258,
	[10774071683] = 20341556,
	[10770526777] = 52786630,
	[6931042565] = 4223160990,
	[2668101271] = 3803098605,
	[7709344486] = 74652670443,
	[10770604649] = 73478023,
	[10770730129] = 116126285,
	[4839802560] = 4181296331,
	[1202096104] = 3494643783,
	[8172250815] = 58126857,
	[10773416193] = 46309222,
	[0] = 0,
	[10155360168] = 394097999,
	[10701622575] = 34838306,
	[10774051115] = 39533240,
	[8178086002] = 219605822,
	[10774303559] = 21399617,
	[10762636904] = 185228278,
	[3240075297] = 9055920292,
	[703124385] = 29555012277,
	[7436755782] = 36044155622,
	[9167377564] = 467685936,
	[2619619496] = 11884236299,
	[1831550657] = 2327879848,
	[7671049560] = 1071058362,
	[5995470825] = 1466409093,
	[10769851460] = 52590390,
	[10769671316] = 211031906,
	[10773149360] = 49221211,
	[0] = 0,
	[10764627709] = 338764755,
	[10771421858] = 397453239,
	[7089588429] = 722167258,
	[10775759810] = 14431198,
	[10774759040] = 7455025,
	[10740316645] = 44915440,
	[10773487349] = 30720002,
	[10773971368] = 21948436,
	[10771053183] = 30253197,
	[4777817887] = 6573720631,
	[9469309118] = 12654420,
	[574085635] = 4813,
	[9978329815] = 625437447,
	[5595353122] = 166942395,
	[10775016983] = 27949068,
	[10774810800] = 57959112,
	[2936053166] = 2423298373,
	[10771533429] = 22706913,
	[10769941703] = 61775434,
	[7018190066] = 6690575618,
	[10771881861] = 34538869,
	[9584852943] = 6769171329,
	[4342047058] = 647335606,
	[10775160561] = 13041669,
	[1176784616] = 5115384014,
	[10222476236] = 108100009,
	[10733617110] = 86841050,
	[7554119808] = 546834904,
	[10774497765] = 15138532,
	[10638886777] = 74077162,
	[10004244222] = 1989805168,
	[6765805766] = 1371880063,
	[9796898051] = 105459596,
	[3310460039] = 4830646129,
	[88070565] = 10184438839,
	[65241] = 4574156551,
	[10776342404] = 587820,
	[10776692342] = 25969916,
	[10770730129] = 117923617,
	[10773229738] = 31375389,
	[10765771014] = 12208,
	[10626746750] = 2243455,
	[10495391267] = 10493784,
	[10741302505] = 10261929,
	[10268960646] = 50102328,
}
for _, profile in ipairs(profiles) do profile.visits = catalogVisits[profile.universeId] end

local genres = { "All genres" }
local seenGenres = {}
for _, profile in ipairs(profiles) do
	profile.name = profile.name:gsub("^%[%s*%]%s*", ""):gsub("%s*%[%s*%]$", "")
	if not seenGenres[profile.genre] then
		seenGenres[profile.genre] = true
		table.insert(genres, profile.genre)
	end
end
table.sort(genres, function(a, b)
	if a == "All genres" then return true end
	if b == "All genres" then return false end
	return a < b
end)

local function color(hex)
    local value=Color3.fromHex(hex)
    local function channel(v)
        return v<=.04045 and v/12.92 or ((v+.055)/1.055)^2.4
    end
    return Color3.new(channel(value.R),channel(value.G),channel(value.B))
end

local dock = {
    palettes = {
        ["Vice Sunset"] = { panel="#211A30",deep="#11121F",surface="#29233B",border="#4C3D61",ink="#FFF4FB",muted="#C5B9D6",accent="#FFB3D5",selected="#422E4F",sidebar="#191625" },
        Aurora = { panel="#211F38",deep="#101321",surface="#252A40",border="#434963",ink="#F4F2FF",muted="#B8C0DB",accent="#C8B7FF",selected="#39324F",sidebar="#171A2B" },
        Green = { panel="#19251F",deep="#0D1411",surface="#202E25",border="#3D5343",ink="#EFF8EC",muted="#B7C9B9",accent="#B6E889",selected="#2D4028",sidebar="#141E18" },
        Black = { panel="#141416",deep="#08090B",surface="#1C1D21",border="#373940",ink="#F3F4F6",muted="#B4B7C1",accent="#E0E3EA",selected="#2C2E35",sidebar="#111214" },
    },
    utilities = { antiIdle=false, infiniteJump=false },
    connections = {}, metadataStatus = "Play counts updated 5 Dec 2026",
    universalStatus = {}, section = "Shooting",
}
local theme = {}
for key, hex in pairs(dock.palettes["Vice Sunset"]) do theme[key] = color(hex) end

local state = {
	page = "Game library",
	genre = "All genres",
	sort = "Most plays",
	themeName = "Vice Sunset",
	query = "",
	favorites = {},
	appearance = "Glass",
	reopen = "Last page",
	universal = {
		antiAfk = true,
		walkSpeed = "16",
		jumpPower = "50",
		infiniteJump = false,
	},
	draft = {
		text = "",
		saved = nil,
	},
}


-- Settings are data only: never compile or execute anything read from storage.
local settingsService = game:GetService("HttpService")
local settingsPath = "ZeroH-settings-" .. tostring(player.UserId) .. ".json"
local settingsEnvironment = _G
if type(getgenv) == "function" then
	local ok, environment = pcall(getgenv)
	if ok and type(environment) == "table" then settingsEnvironment = environment end
end
local settingsCacheKey = "ZeroHSettings_" .. tostring(player.UserId)
local settingsStatus = "Session only (executor file API unavailable)"
local settingsCanWrite = type(writefile) == "function" and type(readfile) == "function"
local flushSettings = function() end
local function copySettings(value)
	if type(value) ~= "table" then return value end
	local result = {}
	for key, item in pairs(value) do result[key] = copySettings(item) end
	return result
end
local function equalSettings(a, b)
	if type(a) ~= type(b) then return false end
	if type(a) ~= "table" then return a == b end
	for key, value in pairs(a) do if not equalSettings(value, b[key]) then return false end end
	for key in pairs(b) do if a[key] == nil then return false end end
	return true
end
local function finiteSetting(value)
	return type(value) == "number" and value == value and math.abs(value) < math.huge
end
local function mergeSettings(target, saved)
	if type(saved) ~= "table" then return end
	for key, default in pairs(target) do
		local value = saved[key]
		if type(default) == "table" then
			mergeSettings(default, value)
		elseif type(default) == type(value) and (type(value) ~= "number" or finiteSetting(value)) then
			target[key] = value
		end
	end
end
local function readSettings()
	if type(readfile) ~= "function" then return nil end
	for _, path in ipairs({ settingsPath, settingsPath .. ".bak" }) do
		local ok, text = pcall(readfile, path)
		if ok and type(text) == "string" then
			local decoded, data = pcall(settingsService.JSONDecode, settingsService, text)
			if decoded and type(data) == "table" and data.version == 1 and data.userId == player.UserId then
				return data
			end
		end
	end
end
local cachedSettings = settingsEnvironment[settingsCacheKey]
local restoredSettings = type(cachedSettings) == "table" and cachedSettings.version == 1
	and cachedSettings.userId == player.UserId and cachedSettings or readSettings() or {}
mergeSettings(state, restoredSettings.hub)
if type(restoredSettings.utilities)=="table"then
    dock.utilities.antiIdle=restoredSettings.utilities.antiIdle==true
end
if settingsEnvironment.ZeroHAwayKeepAlive==true then dock.utilities.antiIdle=true end
local allowedPages = {
    ["Anime Pixel Legends"] = true,
	["Game library"] = true, ["Universal scripts"] = true, Overview = true, Favorites = true, Universal = true,
	["Basketball Duels"] = true, ["Throw Food Tools"] = true, ["Mining tools"] = true,
	Themes = true, Editor = true, Settings = true, ["Session tools"] = true, ["Ragdoll Soccer"] = true, ["Snipe For Animals"] = true,
}
if not allowedPages[state.page] then state.page = "Game library" end
if state.appearance ~= "Glass" and state.appearance ~= "Solid" then state.appearance = "Glass" end
if state.reopen ~= "Last page" and state.reopen ~= "Game library" and state.reopen ~= "Overview" then state.reopen = "Last page" end
if state.sort == "Popular" then state.sort = "Most plays" end
if not table.find({ "Most plays", "Name A-Z", "Favorites first" }, state.sort) then state.sort = "Most plays" end
if not dock.palettes[state.themeName] then state.themeName = "Vice Sunset" end
for key, hex in pairs(dock.palettes[state.themeName]) do theme[key] = color(hex) end
if not table.find(genres, state.genre) then state.genre = "All genres" end
if not table.find({ "8", "16", "24", "32" }, state.universal.walkSpeed) then state.universal.walkSpeed = "16" end
if not table.find({ "25", "50", "75", "100" }, state.universal.jumpPower) then state.universal.jumpPower = "50" end
if type(restoredSettings.hub) == "table" then
	local saved = restoredSettings.hub
	if type(saved.favorites) == "table" then
		for id, favorite in pairs(saved.favorites) do
			if type(id) == "string" and id:match("^%d+$") and type(favorite) == "boolean" then
				state.favorites[id] = favorite
			end
		end
	end
	if type(saved.draft) == "table" and type(saved.draft.saved) == "string" then state.draft.saved = saved.draft.saved end
end

local animalPreferences = {
    autoTrain = false, autoBoost = false, autoSnipe = false, autoIceMoths = false,
    autoBuyDummy = false, autoBuyGun = false, autoBuySlots = false,
    autoEquip = false, autoEquipGun = false, autoSell = false, showHUD = true, fastCatches = true,
    fpsBoost = false, disable3D = false,
    autoRewards = false, sessionStats = true,
    priority = "Income", zone = "Best reachable", upgradeOrder = "Dummy first",
    trainSeconds = 30, snipeSeconds = 30, shotInterval = 0.35, minimumIncome = 0, reserve = 0,
}
mergeSettings(animalPreferences, restoredSettings.animals)
for key, bounds in pairs({trainSeconds = {5, 300}, snipeSeconds = {5, 300}, shotInterval = {0.35, 5}, minimumIncome = {0, 1e30}, reserve = {0, 1e30}}) do
    animalPreferences[key] = math.clamp(animalPreferences[key], bounds[1], bounds[2])
end
if not table.find({"Income", "Rarest", "Uncaught species"}, animalPreferences.priority) then animalPreferences.priority = "Income" end
if not table.find({"Dummy first", "Gun first", "Slots first"}, animalPreferences.upgradeOrder) then animalPreferences.upgradeOrder = "Dummy first" end

local soccerPreferences = {
    silentGoal=false, automatic=true, legitMode=false, legitCurveStrength=70, precision=true, autoCurve=true, avoidKeeper=true, preferCurve=true,
    shotRange=220, curveStrength=35, targetHeight=72, cycleEnabled=true, cycleKey="F6", goalieCycleKey="F7",
    selfLobKey="F8",rainbowKey="F9",chainSetupKey="F10",bicycleKey="F11",chainSetupStyle="Mixed",
    flickKey="F4",comboKey="F5",finishKey="F12",finishChoice="Auto",tapHoldLob=true,airRecovery=false,chainHeaders=true,
    autoPoke=false, autoSlide=false, showRange=true, showTrajectory=true, autoKeeper=false, autoDribble=false, autoTricks=false,
    resumeOnTeleport=true,aerialCombos=false,aerialSetup="Lob",aerialCurveMode="Auto",aerialCurveStrength=55,
    aerialStartKey="N",aerialHeaderKey="F2",aerialVolleyKey="F3",
}
mergeSettings(soccerPreferences, restoredSettings.soccer)
soccerPreferences.legitMode=soccerPreferences.legitMode==true
soccerPreferences.legitCurveStrength=math.clamp(soccerPreferences.legitCurveStrength,0,70)
soccerPreferences.shotRange=math.clamp(tonumber(soccerPreferences.shotRange) or 220,20,300)
soccerPreferences.curveStrength=math.clamp(tonumber(soccerPreferences.curveStrength) or 35,0,70)
soccerPreferences.targetHeight=math.clamp(tonumber(soccerPreferences.targetHeight) or 72,25,85)
local validCycleKey, cycleKey=pcall(function() return Enum.KeyCode[soccerPreferences.cycleKey] end)
if not validCycleKey or not cycleKey or cycleKey==Enum.KeyCode.Unknown then soccerPreferences.cycleKey="F6" end
local validGoalieKey,goalieKey=pcall(function()return Enum.KeyCode[soccerPreferences.goalieCycleKey]end)
if not validGoalieKey or not goalieKey or goalieKey==Enum.KeyCode.Unknown or soccerPreferences.goalieCycleKey==soccerPreferences.cycleKey then
    soccerPreferences.goalieCycleKey=soccerPreferences.cycleKey=="F7" and "F8" or "F7"
end
local setupUsedKeys={[soccerPreferences.cycleKey]=true,[soccerPreferences.goalieCycleKey]=true}
for _,field in ipairs({"selfLobKey","rainbowKey","chainSetupKey","bicycleKey","flickKey","comboKey","finishKey","aerialStartKey","aerialHeaderKey","aerialVolleyKey"})do
    local ok,key=pcall(function()return Enum.KeyCode[soccerPreferences[field]]end)
    if not ok or not key or key==Enum.KeyCode.Unknown or setupUsedKeys[soccerPreferences[field]]then
        for _,fallback in ipairs({"F8","F9","F10","F11","F12","F5","F4","F3","F2","F1"})do
            if not setupUsedKeys[fallback]then soccerPreferences[field]=fallback;break end
        end
    end
    setupUsedKeys[soccerPreferences[field]]=true
end
if not table.find({"Mixed","Lob","Rainbow"},soccerPreferences.chainSetupStyle)then soccerPreferences.chainSetupStyle="Mixed"end
if not table.find({"Auto","Bicycle","Volley","Header"},soccerPreferences.finishChoice)then soccerPreferences.finishChoice="Auto"end
soccerPreferences.aerialCombos=soccerPreferences.aerialCombos==true
soccerPreferences.aerialSetup=soccerPreferences.aerialSetup=="Rainbow"and "Rainbow"or "Lob"
if not table.find({"Auto","Left","Right","Straight"},soccerPreferences.aerialCurveMode)then soccerPreferences.aerialCurveMode="Auto"end
soccerPreferences.aerialCurveStrength=math.clamp(tonumber(soccerPreferences.aerialCurveStrength)or 55,0,70)
local basketballPreferences = {
	enabled = false, usePercentage = false, percentage = 100, autoBlock = false,
	autoSteal = false, stealInterval = 0.85, defenseRange = 6, preserveFakes = true,
	jumpersOnly = false, showHUD = true, timingOffset = 0, autoDribble = false, dribbleInterval = 0.65,
}
mergeSettings(basketballPreferences, restoredSettings.basketball)
local basketballRanges = {
	percentage = { 0, 100 }, stealInterval = { 0.75, 2 }, defenseRange = { 2, 8 },
	timingOffset = { -100, 100 }, dribbleInterval = { 0.35, 1.5 },
}
for key, bounds in pairs(basketballRanges) do
	basketballPreferences[key] = math.clamp(basketballPreferences[key], bounds[1], bounds[2])
end
-- BEGIN APL PREFERENCES
dock.aplPreferences={farm=false,autoTeam=false,rewards=false,freeSummon=false,summon=false,lowFX=false,autoSell=false,sellLimit=20,autoGear=false,bagPause=true,bagFree=10,autoScroll=false,scrollType="s",scrollLimit=10,scrollReserve=10,targetLevel=80,autoDifficulty=false,stopAtStage=false,goalStage=1,usedGems=0,usedScrolls=0,usedSalvage=0,mode="Progress",target="Boss first",stage=1,difficulty=1,speed=2,reserve=5000,budget=0,protected="",section="Overview"}
mergeSettings(dock.aplPreferences,restoredSettings.apl)
if not table.find({"Overview","Farming","Team","Inventory","Rewards","Settings"},dock.aplPreferences.section)then dock.aplPreferences.section="Overview"end
-- END APL PREFERENCES
if settingsCanWrite then settingsStatus = "Autosave ready" end

local function make(className, parent, properties)
	local object = Instance.new(className)
	for property, value in pairs(properties) do
		object[property] = value
	end
	object.Parent = parent
	return object
end

local function tween(object, duration, properties, style)
	local motion = TweenService:Create(object, TweenInfo.new(duration, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), properties)
	motion:Play()
	return motion
end

local function decorate(object, radius, border)
	make("UICorner", object, { CornerRadius = UDim.new(0, radius) })
	if border then
		make("UIStroke", object, { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = border })
	end
	return object
end

local function gradient(object, from, to, rotation)
	make("UIGradient", object, { Color = ColorSequence.new(from, to), Rotation = rotation })
end

local function frame(parent, name, background)
	return make("Frame", parent, {
		Name = name,
		BorderSizePixel = 0,
		BackgroundColor3 = background or Color3.new(1, 1, 1),
		BackgroundTransparency = background and 0 or 1,
	})
end

local function label(parent, text, size, weight, ink)
	return make("TextLabel", parent, {
		Name = text,
		BackgroundTransparency = 1,
		Text = text,
		TextColor3 = ink or theme.ink,
		FontFace = Font.fromEnum(weight or Enum.Font.GothamMedium),
		TextSize = size,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
end


local function button(parent,name,text,callback,selected,quiet)
    local binary=text=="On" or text=="Off"
    local control=decorate(make("TextButton",parent,{
        Name=name,Text=binary and "" or text,TextColor3=selected and theme.deep or theme.ink,
        FontFace=Font.fromEnum(selected and Enum.Font.GothamBold or Enum.Font.GothamMedium),TextSize=12,
        TextTruncate=Enum.TextTruncate.AtEnd,AutoButtonColor=false,
        BackgroundColor3=selected and theme.accent or theme.surface,BorderSizePixel=0,
    }),10,not quiet and not binary and (selected and theme.accent or theme.border) or nil)
    control:SetAttribute("ZeroHControl",true)
    local outline=control:FindFirstChildOfClass("UIStroke")
    if outline then outline.Transparency=selected and .55 or .2 end
    if not quiet and not binary then
        make("UIGradient",control,{Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(229,229,235)),Rotation=90})
    end
    control.Activated:Connect(function(...)
        if zeroHAccess:IsAllowed() then task.spawn(callback,...) end
    end)
    local rest=(quiet or binary) and 1 or 0
    control.BackgroundTransparency=rest
    if binary then
        control:SetAttribute("ToggleState",text=="On")
        local track=decorate(frame(control,"Switch track",text=="On" and theme.accent or theme.border),12)
        track.Size=UDim2.fromOffset(42,24);track.AnchorPoint=Vector2.new(.5,.5);track.Position=UDim2.fromScale(.5,.5)
        local thumb=decorate(frame(track,"Thumb",text=="On" and theme.deep or theme.ink),9)
        thumb.Size=UDim2.fromOffset(18,18);thumb.Position=UDim2.fromOffset(text=="On" and 21 or 3,3)
        control.MouseEnter:Connect(function() tween(track,.14,{BackgroundColor3=(text=="On" and theme.accent or theme.border):Lerp(theme.ink,.12)}) end)
        control.MouseLeave:Connect(function() tween(track,.18,{BackgroundColor3=text=="On" and theme.accent or theme.border}) end)
    end
    if name:match("^Reset") or name:match("^Disable") or name:match("^Unload") then
        make("UISizeConstraint",control,{MaxSize=Vector2.new(200,48)})
    end
    control.MouseEnter:Connect(function()
        if not binary then
            tween(control,.14,{BackgroundTransparency=quiet and .7 or 0,
                BackgroundColor3=(selected and theme.accent or theme.surface):Lerp(theme.ink,.05)})
        end
        if outline then tween(outline,.14,{Transparency=0}) end
    end)
    control.MouseLeave:Connect(function()
        if not binary then tween(control,.18,{BackgroundTransparency=rest,BackgroundColor3=selected and theme.accent or theme.surface}) end
        if outline then tween(outline,.18,{Transparency=selected and .55 or .2}) end
    end)
    control.MouseButton1Down:Connect(function()
        if control.Interactable and not binary then tween(control,.08,{BackgroundColor3=(selected and theme.accent or theme.surface):Lerp(theme.deep,.13)}) end
    end)
    control.MouseButton1Up:Connect(function()
        if not binary then tween(control,.14,{BackgroundColor3=selected and theme.accent or theme.surface}) end
    end)
    return control
end

local function position(object, x, y, width, height)
	object.Position = UDim2.fromOffset(x, y)
	object.Size = UDim2.fromOffset(width, height)
	return object
end

local iconPaths = {
    palette = { { 10, 2, 15, 3, 18, 7, 18, 10, 15, 12, 12, 12, 11, 14, 12, 16, 10, 18, 5, 17, 2, 13, 2, 7, 5, 3, 10, 2 }, { 5, 8, 6, 8 }, { 9, 5, 10, 5 }, { 14, 7, 15, 7 } },
	studio = { { 3, 6, 10, 2, 17, 6, 17, 14, 10, 18, 3, 14, 3, 6, 10, 10, 17, 6 }, { 10, 10, 10, 18 } },
	arena = { { 10, 2, 18, 10, 10, 18, 2, 10, 10, 2 }, { 10, 7, 13, 10, 10, 13, 7, 10, 10, 7 } },
	speedway = { { 3, 15, 12, 5 }, { 8, 16, 17, 6 }, { 2, 10, 6, 6 } },
	harbor = { { 2, 8, 6, 10, 10, 8, 14, 10, 18, 8 }, { 2, 13, 6, 15, 10, 13, 14, 15, 18, 13 } },
	up = { { 6, 12, 10, 8, 14, 12 } },
	down = { { 6, 8, 10, 12, 14, 8 } },
	check = { { 4, 10, 8, 14, 16, 6 } },
	play = { { 6, 4, 15, 10, 6, 16, 6, 4 } },
	search = { { 11, 12, 16, 17 } },
	home = { { 2, 9, 10, 2, 18, 9 }, { 4, 8, 4, 17, 16, 17, 16, 8 }, { 8, 17, 8, 12, 12, 12, 12, 17 } },
	library = { { 3, 4, 8, 4, 8, 9, 3, 9, 3, 4 }, { 12, 4, 17, 4, 17, 9, 12, 9, 12, 4 }, { 3, 12, 8, 12, 8, 17, 3, 17, 3, 12 }, { 12, 12, 17, 12, 17, 17, 12, 17, 12, 12 } },
	sliders = { { 4, 3, 4, 8 }, { 4, 11, 4, 17 }, { 1, 9, 7, 9 }, { 10, 3, 10, 11 }, { 10, 14, 10, 17 }, { 7, 12, 13, 12 }, { 16, 3, 16, 6 }, { 16, 9, 16, 17 }, { 13, 7, 19, 7 } },
	editor = { { 6, 5, 2, 10, 6, 15 }, { 14, 5, 18, 10, 14, 15 }, { 12, 3, 8, 17 } },
	settings = { { 10, 2, 17, 6, 17, 14, 10, 18, 3, 14, 3, 6, 10, 2 }, { 10, 7, 13, 10, 10, 13, 7, 10, 10, 7 } },
	menu = { { 3, 5, 17, 5 }, { 3, 10, 17, 10 }, { 3, 15, 17, 15 } },
	back = { { 13, 4, 7, 10, 13, 16 } },
	hide = { { 4, 10, 16, 10 } },
	star = { { 10, 2, 12.5, 7, 18, 8, 14, 12, 15, 18, 10, 15, 5, 18, 6, 12, 2, 8, 7.5, 7, 10, 2 } },
	key = { { 3, 7, 6, 4, 10, 4, 13, 7, 13, 10, 10, 13, 6, 13, 3, 10, 3, 7 }, { 12, 12, 18, 18, 18, 15 }, { 16, 16, 16, 13 } },
}

local function icon(parent, key, x, y, ink)
	local mark = position(frame(parent, key .. " icon"), x, y, 20, 20)
	for _, path in ipairs(iconPaths[key]) do
		for index = 1, #path - 2, 2 do
			local x1, y1, x2, y2 = path[index], path[index + 1], path[index + 2], path[index + 3]
			local distance = Vector2.new(x2 - x1, y2 - y1).Magnitude
			local stroke = frame(mark, "Stroke", ink or theme.accent)
			stroke.AnchorPoint = Vector2.new(0.5, 0.5)
			position(stroke, (x1 + x2) / 2, (y1 + y2) / 2, distance + 1, 1.5)
			stroke.Rotation = math.deg(math.atan2(y2 - y1, x2 - x1))
		end
	end
	if key == "search" then
		decorate(position(frame(mark, "Lens"), 3, 3, 10, 10), 5, theme.accent)
	end
	return mark
end

local function playCount(count)
    if type(count) ~= "number" then return "Plays unavailable" end
    if count >= 1e9 then return ("%.1fB plays"):format(count/1e9) end
    if count >= 1e6 then return ("%.1fM plays"):format(count/1e6) end
    if count >= 1e3 then return ("%.1fK plays"):format(count/1e3) end
    return ("%d plays"):format(count)
end

local function profileIcon(parent, profile, x, y)
	local mark = decorate(frame(parent, "Profile icon", Color3.new(1, 1, 1)), 10)
	position(mark, x, y, 42, 42)
	gradient(mark, color(profile.color), theme.selected, 45)
	icon(mark, iconPaths[profile.id] and profile.id or "studio", 11, 11)
	if profile.universeId or profile.iconAssetId then
		decorate(make("ImageLabel", mark, {
			Name = "Game artwork",
			BackgroundTransparency = 1,
			Image = profile.universeId and ("rbxthumb://type=GameIcon&id=" .. tostring(profile.universeId) .. "&w=150&h=150") or ("rbxassetid://" .. tostring(profile.iconAssetId)),
			Size = UDim2.fromScale(1, 1),
			ScaleType = Enum.ScaleType.Crop,
		}), 10)
	end
	return mark
end

local function vertical(parent, gap)
	return make("UIListLayout", parent, {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, gap),
	})
end

local function pad(parent, inset)
	make("UIPadding", parent, {
		PaddingTop = UDim.new(0, inset),
		PaddingBottom = UDim.new(0, inset),
		PaddingLeft = UDim.new(0, inset),
		PaddingRight = UDim.new(0, inset),
	})
end

local function scroll(parent, name)
	return make("ScrollingFrame", parent, {
		Name = name,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromOffset(0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		VerticalScrollBarInset = Enum.ScrollBarInset.Always,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = color("#586B9A"),
	})
end

local screen = make("ScreenGui", playerGui, {
	Name = hubName,
	ResetOnSpawn = false,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
	SafeAreaCompatibility = Enum.SafeAreaCompatibility.None,
	DisplayOrder = 100,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

screen:SetAttribute("GuiRevision","2026-12-09-navigation-62")
if game.GameId == 10776692342 then screen:SetAttribute("UiRole", "Always") end
local runtimeState = hubExecutionState
if runtimeState and type(runtimeState.onCleanup) == "function" then
    runtimeState.onCleanup(function() if screen.Parent then screen:Destroy() end end)
end
screen:SetAttribute("CatalogCount", catalogCount)
local cleanupTools = make("BindableFunction", screen, { Name = "Cleanup connected tools" })
cleanupTools.OnInvoke = function(preserveHub)
    screen:SetAttribute("AnimalSniperLoaded",false)
    screen:SetAttribute("SoccerLoaded",false)
    screen:SetAttribute("BasketballLoaded",false)
    if dock.stopFood then dock.stopFood() end
    dock.loadedCompanion=nil
    if not preserveHub and dock.cleanup then dock.cleanup()end
    flushSettings()
    if animalControl then animalControl.cleanup(); animalControl=nil end
    if dock.aplControl then dock.aplControl.cleanup();dock.aplControl=nil end
    if soccerControl then soccerControl.cleanup(); soccerControl=nil end
    if basketballControl then basketballControl.cleanup(); basketballControl=nil end
end
local function isCurrent()
	return screen.Parent == playerGui
end

local viewport = frame(screen, "Safe area")
viewport.Size = UDim2.fromScale(1, 1)

local panel = decorate(frame(viewport, "Glass hub", Color3.new(1, 1, 1)), 26, theme.border)
panel.Active = true
panel.Visible = false
panel.ClipsDescendants = true
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
gradient(panel, theme.panel, theme.deep, 55)

local savedWindow = type(restoredSettings.window) == "table" and restoredSettings.window or {}
local windowOffset = Vector2.new(
	finiteSetting(savedWindow.x) and math.clamp(savedWindow.x, -10000, 10000) or 0,
	finiteSetting(savedWindow.y) and math.clamp(savedWindow.y, -10000, 10000) or 0
)
local dragInput
local mainDrag,launcherDrag
local function placeWindow(offset)
	local available = viewport.AbsoluteSize
	local edge = 6
	local limitX = math.max(0, (available.X - panel.Size.X.Offset) * 0.5 - edge)
	local limitY = math.max(0, (available.Y - panel.Size.Y.Offset) * 0.5 - edge)
	windowOffset = Vector2.new(math.clamp(offset.X, -limitX, limitX), math.clamp(offset.Y, -limitY, limitY))
	panel.Position = UDim2.new(0.5, windowOffset.X, 0.5, windowOffset.Y)
end

local header = decorate(frame(panel, "Header",theme.sidebar),26)
header.ZIndex = 2
dock.headerFill=frame(header,"Square header edge",theme.sidebar)
dock.headerFill.Position=UDim2.new(0,0,1,-26);dock.headerFill.Size=UDim2.new(1,0,0,26)
local dragHandle = frame(header, "Window drag area")
dragHandle.Active = true
local drawerShade = decorate(make("TextButton", panel, {
	Name = "Dismiss navigation", Text = "", AutoButtonColor = false, Selectable = false,
	BackgroundColor3 = color("#080910"), BackgroundTransparency = 0.42, BorderSizePixel = 0,
	Size = UDim2.fromScale(1, 1), ZIndex = 3, Visible = false,
}), 20)
local sidebar = decorate(frame(panel, "Sidebar", theme.sidebar), 20)
sidebar.ZIndex = 4
sidebar.Active = true
local sidebarFill = frame(sidebar, "Square inner edge", theme.sidebar)
sidebarFill.Position = UDim2.fromOffset(26, 0)
sidebarFill.Size = UDim2.new(1, -26, 1, 0)
dock.sidebarTop=position(frame(sidebar,"Square sidebar top",theme.sidebar),0,0,26,26)
local navigation = scroll(sidebar, "Navigation")
navigation.ScrollBarThickness = 2
navigation.AutomaticCanvasSize = Enum.AutomaticSize.None
local content = scroll(panel, "Page content")
-- Regular frames keep text at native resolution, including on low graphics settings.
local pageMotion = make("Frame", panel, { Name = "Page transition", BackgroundTransparency = 1, BorderSizePixel = 0 })
content.Parent = pageMotion
local hubScale = make("UIScale", panel, { Scale = 1 })
local brand = decorate(label(sidebar, "Z", 22, Enum.Font.GothamBold, color("#181B3B")), 10)
brand.BackgroundTransparency = 0
brand.BackgroundColor3 = Color3.new(1, 1, 1)
brand.TextXAlignment = Enum.TextXAlignment.Center
gradient(brand, color("#FFD0B5"), color("#BAA5F5"), 45)
local brandTitle = label(sidebar, "Zeroh Script Hub", 14, Enum.Font.GothamBold)
local title = label(dragHandle, "Game library", 24, Enum.Font.GothamBold)
local headerLine = frame(panel, "Header divider", theme.border)
headerLine.ZIndex = 2
local navLine = frame(sidebar, "Navigation divider", theme.border)

local overlay = frame(panel, "Dialog layer", color("#080B16"))
overlay.Size = UDim2.fromScale(1, 1)
overlay.ZIndex = 5
overlay.BackgroundTransparency = 0.26
overlay.Active = true
overlay.Visible = false

local function closeDialog()
	overlay.Visible = false
	overlay:ClearAllChildren()
end

local function dialog(name, description, details, options)
	closeDialog()
	local body = decorate(scroll(overlay, "Dialog"), 14, theme.border)
	body.BackgroundTransparency = 0
	body.BackgroundColor3 = theme.surface
	body.AnchorPoint = Vector2.new(0.5, 0.5)
	body.Position = UDim2.fromScale(0.5, 0.5)
	local link = options and options.link
	local action = options and options.action
	local secondaryAction = options and options.secondaryAction
	local dialogWidth = math.min(376, panel.AbsoluteSize.X - 24)
	local stacked = (link or action) and dialogWidth < 260
	local height = stacked and 260 or ((link or action) and 218 or (details and 216 or 176))
	if secondaryAction then
		height += 56
	end
	body.Size = UDim2.fromOffset(dialogWidth, math.min(height, panel.AbsoluteSize.Y - 24))
	pad(body, 16)
	vertical(body, 12)
	local heading = label(body, name, 19, Enum.Font.GothamBold)
    GuiInteraction.bind({target=body,handle=heading,input=UserInputService})
	heading.Size = UDim2.new(1, 0, 0, 24)
	if details then
		local metadata = label(body, details, 13, Enum.Font.GothamMedium, theme.accent)
		metadata.Size = UDim2.new(1, 0, 0, 18)
		metadata.LayoutOrder = 1
	end
	local message = label(body, description, 14, Enum.Font.GothamMedium, theme.muted)
	message.Size = UDim2.new(1, 0, 0, 20)
	message.AutomaticSize = Enum.AutomaticSize.Y
	message.TextWrapped = true
	message.TextTruncate = Enum.TextTruncate.None
	message.LayoutOrder = 2
	local actions = frame(body, "Dialog actions")
	actions.Size = UDim2.new(1, 0, 0, stacked and 96 or 44)
	actions.LayoutOrder = 4
	local primary
	if link then
		local url = decorate(make("TextBox", body, {
			Name = "Channel URL",
			Text = link,
			TextEditable = false,
			ClearTextOnFocus = false,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextSize = 13,
			FontFace = Font.fromEnum(Enum.Font.GothamMedium),
			TextColor3 = theme.ink,
			BackgroundColor3 = theme.deep,
			Size = UDim2.new(1, 0, 0, 42),
			LayoutOrder = 3,
		}), 8, theme.border)
		make("UIPadding", url, { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9) })
		primary = button(actions, "Select link", "Select link", function()
			url:CaptureFocus()
			url.CursorPosition = #link + 1
			url.SelectionStart = 1
		end, true)
	elseif action then
		primary = button(actions, action.label, action.label, function()
			action.activate(primary, message)
		end, true)
	end
	if primary then
		primary.Size = UDim2.new(1, stacked and 0 or -74, 0, 44)
		primary.TextSize = 12
	end
	local done = button(actions, "Close dialog", options and options.cancelLabel or "Close", closeDialog, not primary)
	done.Size = primary and not stacked and UDim2.fromOffset(66, 44) or UDim2.new(1, 0, 0, 44)
	done.AnchorPoint = Vector2.new(1, 0)
	done.Position = UDim2.new(1, 0, 0, stacked and 52 or 0)
	if secondaryAction then
		local secondary
		secondary = button(body, secondaryAction.label, secondaryAction.label, function()
			secondaryAction.activate(secondary, message)
		end)
		secondary.Size = UDim2.new(1, 0, 0, 44)
		secondary.LayoutOrder = 5
	end
	overlay.Visible = true
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = primary or done
	end
end

local openMiningTools
local openFoodMock
local openAnimalTools
local openSoccerTools
local openBasketballTools
local joinPromptOpen = false
local function teleportAction(profile)
	return {
		label = "Teleport to game",
		activate = function(control, message)
			if joinPromptOpen then
				return
			end
			joinPromptOpen = true
			control.Text = "Opening Roblox..."
			local ok = pcall(function()
				TeleportService:Teleport(profile.placeId, player)
			end)
			joinPromptOpen = false
			if isCurrent() and control:IsDescendantOf(screen) then
				control.Text = "Teleport to game"
				if not ok then
					message.Text = "Roblox couldn't open the join prompt. Try again."
					message.TextColor3 = theme.accent
				end
			end
		end,
	}
end

local function showProfile(profile)
    local status = supportStatus(profile)
    local metadata = profile.genre .. " / " .. playCount(profile.visits)
    if profile ~= currentProfile then
        dialog("Teleport to " .. profile.name .. "?", "Leave this experience and join " .. profile.name .. "?",
            metadata .. " / " .. status, { action=teleportAction(profile), cancelLabel="Cancel" })
        return
    end
    local available = dock.canLaunch and dock.canLaunch(profile)
    dialog(profile.name, available and "Your game controls open in this ZeroH workspace."
        or (status=="Supported" and "Saved-script match. No bundled launcher is available." or "No game-specific script is available yet."),
        metadata .. " / " .. status, available and {
            action={label="Open game controls",activate=function() dock.launchGame(profile,false) end}
        } or nil)
end

local channelUrl = "https://www.youtube.com/@zeroh.scripts"
local youtubeIconImage = "rbxasset://textures/ui/LuaApp/ExternalSite/youtube.png"
local channel = button(navigation, "YouTube channel", "", function()
	dialog("Zeroh Scripts on YouTube", "Copy the link and open it in your browser.", nil, { link = channelUrl })
end, false, true)
local channelIcon = position(frame(channel, "YouTube icon"), 11, 11, 22, 22)
local fallback = decorate(position(frame(channelIcon, "Play fallback", color("#FF0033")), 0, 3, 22, 16), 5)
icon(fallback, "play", 1, -2, color("#FFFFFF"))
make("ImageLabel", channelIcon, {
	Name = "YouTube logo",
	Image = youtubeIconImage,
	BackgroundTransparency = 1,
	Size = UDim2.fromScale(1, 1),
	ScaleType = Enum.ScaleType.Fit,
})
position(label(channel, "YouTube", 13, nil, theme.ink), 42, 0, 105, 44)
local setVisible
local hide = button(header, "Hide hub", "", function()
	setVisible(false)
end)
icon(hide, "hide", 12, 12)
local open=decorate(make("TextButton",viewport,{
    Name="ZH toggle",Text="",AutoButtonColor=false,BackgroundColor3=theme.surface,
    BorderSizePixel=0,Size=UDim2.fromOffset(56,56),ZIndex=100,Visible=false,
}),16,theme.accent)
open:SetAttribute("AccessibleLabel","Toggle ZeroH Hub")
local launchLogo=make("ImageLabel",open,{Name="ZH monogram",Image=zeroHAccess:Logo(),
    BackgroundTransparency=1,Size=UDim2.new(1,-16,1,-16),Position=UDim2.fromOffset(8,8),
    ScaleType=Enum.ScaleType.Fit,ZIndex=101})
if launchLogo.Image==""then
    local fallback=label(open,"ZH",19,Enum.Font.GothamBold,theme.accent)
    fallback.Size=UDim2.fromScale(1,1);fallback.TextXAlignment=Enum.TextXAlignment.Center;fallback.ZIndex=101
end
local savedLauncher=type(restoredSettings.launcher)=="table"and restoredSettings.launcher or {}
local launcherPlaced=false
local function fitLauncher()
    local v=viewport.AbsoluteSize
    if not launcherPlaced then
        local x=finiteSetting(savedLauncher.x)and savedLauncher.x or v.X-72
        local y=finiteSetting(savedLauncher.y)and savedLauncher.y or math.min(110,v.Y*.25)
        open.Position=UDim2.fromOffset(x,y);launcherPlaced=true
    end
    if launcherDrag then launcherDrag.fit()end
end
launcherDrag=GuiInteraction.bind({target=open,handle=open,input=UserInputService})
open.Activated:Connect(function()
    if launcherDrag.canTap()then setVisible(screen:GetAttribute("Minimized")==true,true)end
end)

local render
local menu
local compactNavigation = false
local drawerOpen = false
local buttons = {}
local menuButton
local function setDrawer(visible)
	local wasOpen = drawerOpen
	drawerOpen = compactNavigation and visible
	drawerShade.Visible = drawerOpen
	sidebar.Visible = not compactNavigation or drawerOpen
	if wasOpen ~= drawerOpen and UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = drawerOpen and buttons[state.page] or (compactNavigation and menuButton or buttons[state.page])
	end
end
menuButton = button(header, "Open navigation", "", function()
	navigation.CanvasPosition = Vector2.zero
	setDrawer(true)
end)
icon(menuButton, "menu", 12, 12)
local drawerClose = button(sidebar, "Close navigation", "", function()
	setDrawer(false)
end, false, true)
icon(drawerClose, "back", 12, 12)
drawerShade.Activated:Connect(function()
	setDrawer(false)
end)

local navItems = {
    { "Game library", "library", "Library" },
    { "Game controls", "sliders", "Game tools" },
    { "Universal scripts", "key", "Universal" },
    { "Themes", "palette", "Themes" },
    { "More", "menu", "More" },
}

local browseHeading = label(navigation, "BROWSE", 10, Enum.Font.GothamBold, theme.muted)
local toolsHeading = label(navigation, "TOOLS", 10, Enum.Font.GothamBold, theme.muted)
local shortcut = label(sidebar, "Right Shift to hide", 11, nil, theme.muted)
for _, item in ipairs(navItems) do
	local page = item[1]
	local control = button(navigation, page, "", function()
		setDrawer(false)
        if page == "More" then dock.openMore(); return end
        if page == "Game controls" then
            local loaded=dock.gameToolsPage()
            if loaded then dock.navigate(loaded)end
            return
        end
		if state.page == page then
			return
		end
		state.page = page
		menu = nil
		render(true)
	end, false, true)
	buttons[page] = control
    if page=="Game controls"then control.Visible=false end
	local selection = decorate(frame(control, "Selection", theme.selected), 9)
	selection.Size = UDim2.fromScale(1, 1)
	selection.BackgroundTransparency = 0.12
	decorate(position(frame(selection, "Accent", theme.accent), 24, 50, 40, 2), 1)
	icon(control, item[2], 34, 7, theme.muted)
	position(label(control, item[3], 11, Enum.Font.GothamMedium), 4, 29, 84, 18)
end

local function appearance()
	panel.BackgroundTransparency = 0
end

local function addRow(parent, name, height, order)
	local row = frame(parent, name)
	row.Size = UDim2.new(1, 0, 0, height)
	row.LayoutOrder = order
	return row
end


-- Dock shell: one shared theme for the hub and all integrated game pages.
brand.Parent=dragHandle
brandTitle.Parent=dragHandle
brandTitle.Text="ZEROH"
brandTitle.Font=Enum.Font.GothamBold
make("ImageLabel",brand,{Name="ZH logo",Image=zeroHAccess:Logo(),Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit})
dock.themeButton=button(header,"Choose theme",state.themeName,function() dock.openThemes() end)
dock.themeButton.TextSize=11
make("UIPadding",dock.themeButton,{PaddingLeft=UDim.new(0,22),PaddingRight=UDim.new(0,8)})
dock.themeSwatch=decorate(frame(dock.themeButton,"Theme swatch",theme.accent),4)
position(dock.themeSwatch,10,13,10,10)

function dock.gameToolsPage()
    return HubNavigation.loadedPage(game.GameId,{apl=dock.aplControl,animals=animalControl,soccer=soccerControl,basketball=basketballControl},dock.loadedCompanion)
end
function dock.navigate(page)
    page=HubNavigation.page(page,dock.gameToolsPage())
    closeDialog()
    state.page=page
    menu=nil
    render(true)
end

function dock.sheet(name,entries)
    closeDialog()
    local body=decorate(scroll(overlay,name),20,theme.border)
    body.BackgroundColor3=theme.surface;body.BackgroundTransparency=0
    body.AnchorPoint=Vector2.new(.5,.5);body.Position=UDim2.fromScale(.5,.5)
    body.Size=UDim2.fromOffset(math.min(360,panel.AbsoluteSize.X-24),math.min(100+#entries*54,panel.AbsoluteSize.Y-28))
    pad(body,18);vertical(body,10)
    local heading=label(body,name,20,Enum.Font.GothamBold)
    GuiInteraction.bind({target=body,handle=heading,input=UserInputService})
    heading.Size=UDim2.new(1,0,0,32)
    for i,entry in ipairs(entries) do
        local b=button(body,entry.name,entry.name,entry.action)
        b.Size=UDim2.new(1,0,0,44);b.LayoutOrder=i
    end
    local done=button(body,"Close menu","Close",closeDialog)
    done.Size=UDim2.new(1,0,0,40);done.LayoutOrder=#entries+1
    overlay.Visible=true
end
function dock.openThemes()
    dock.navigate("Themes")
end
function dock.applyTheme(name)
    if not dock.palettes[name] or name == state.themeName then return end
    state.themeName=name
    for key,hex in pairs(dock.palettes[name]) do theme[key]=color(hex) end
    closeDialog();render(false);flushSettings()
end
function dock.openMore()
    dock.sheet("More in ZeroH",{
        {name="Settings",action=function() dock.navigate("Settings") end},
        {name="Favorites",action=function() dock.navigate("Favorites") end},
        {name="Overview",action=function() dock.navigate("Overview") end},
        {name="Draft editor",action=function() dock.navigate("Editor") end},
        {name="Session tools",action=function() dock.launchUniversal({id="session",name="ZeroH Session Tools"})end},
        {name="YouTube channel",action=function()
            dialog("Zeroh Scripts","Copy the channel link.",nil,{link=channelUrl})
        end},
    })
end
function dock.canLaunch(profile)
    return profile and (scriptLaunchers[profile.universeId]~=nil or
        profile.id=="10766972131" or profile==miningProfile)
end
function dock.unloadedPage(parent,width,name)
    local row=decorate(addRow(parent,"Script unloaded",130,1),14,theme.border)
    row.BackgroundColor3=theme.surface
    position(label(row,name.." is unloaded",18,Enum.Font.GothamBold),16,16,width-32,26)
    position(label(row,"Choose Execute in the library to start a new session.",12,nil,theme.muted),16,46,width-32,24)
    position(button(row,"Back to library","Library",function() dock.navigate("Game library") end),16,82,100,34)
end
function dock.launchGame(profile,minimize)
    if profile.universeId==10774764208 then return dock.openAPL() end
    if profile.universeId==10776692342 then return openAnimalTools(minimize) end
    if profile.universeId==10770730129 then return openSoccerTools(minimize) end
    if profile.universeId==10773229738 then return openBasketballTools(minimize) end
    if profile.id=="10766972131" then openFoodMock()
    elseif profile==miningProfile then openMiningTools()
    else error("No bundled launcher for this experience") end
    setVisible(true,true)
end
function dock.activeTab()
    if state.page=="Themes" then return "Themes" end
    if state.page=="Game library" or state.page=="Favorites" or state.page=="Overview" then return "Game library" end
    if state.page=="Universal scripts" or state.page=="Universal" or state.page=="Session tools" then return "Universal scripts" end
    if state.page=="Settings" or state.page=="Editor" then return "More" end
    return "Game controls"
end
function dock.heading(parent,width)
    local row=addRow(parent,"Dock page heading",44,0)
    local section=state.page=="Themes" and "MAKE IT YOURS" or state.page=="Game library" and "YOUR NEXT SESSION" or state.page=="Settings" and "WORKSPACE PREFERENCES" or state.page=="Universal scripts" and "EVERY EXPERIENCE" or "GAME CONTROLS"
    local kicker=label(row,section,10,Enum.Font.GothamBold,theme.accent)
    position(kicker,0,0,width,16)
    local text=label(row,state.page=="Game library" and "Library" or state.page,width<450 and 23 or 28,Enum.Font.GothamBold)
    position(text,0,16,width,30)
end
function dock.recolor()
    panel.BackgroundColor3=theme.panel
    local sky=panel:FindFirstChildOfClass("UIGradient")
    if sky then sky.Color=ColorSequence.new(Color3.new(1,1,1),Color3.new(.55,.55,.55));sky.Rotation=35 end
    header.BackgroundColor3=theme.sidebar;header.BackgroundTransparency=0
    dock.headerFill.BackgroundColor3=theme.sidebar;sidebarFill.BackgroundColor3=theme.sidebar;dock.sidebarTop.BackgroundColor3=theme.sidebar
    local border=panel:FindFirstChildOfClass("UIStroke")
    if border then border.Color=theme.border end
    sidebar.BackgroundColor3=theme.surface
    local sb=sidebar:FindFirstChildOfClass("UIStroke")
    if sb then sb.Color=theme.border end
    brand.BackgroundColor3=theme.accent
    brand.TextColor3=theme.deep
    local g=brand:FindFirstChildOfClass("UIGradient")
    if g then g.Enabled=false end
    brandTitle.TextColor3=theme.ink
    headerLine.BackgroundColor3=theme.border
    dock.themeButton.Text=state.themeName
    dock.themeSwatch.BackgroundColor3=theme.accent
    dock.themeButton.BackgroundColor3=theme.surface
    dock.themeButton.TextColor3=theme.ink
    local ts=dock.themeButton:FindFirstChildOfClass("UIStroke")
    if ts then ts.Color=theme.border end
    content.ScrollBarImageColor3=theme.accent
    screen:SetAttribute("Layout","Studio")
    screen:SetAttribute("Theme",state.themeName)
    if animalControl and animalControl.active and animalControl.applyTheme then animalControl.applyTheme(theme) end
end

dock.scriptEntries={
    {id="infinite-yield",name="Infinite Yield",description="Command console from the official EdgeIY project.",kind="Community / v6.5",icon="editor"},
    {id="movement",name="ZeroH Movement Tools",description="Walk speed, jump power and infinite jump controls.",kind="Separate window",icon="sliders"},
    {id="anti-idle",name="ZeroH Anti-idle",description="Idle prevention in its own independent window.",kind="Separate window",icon="key"},
    {id="session",name="ZeroH Session Tools",description="Camera FOV, place link, rejoin and respawn.",kind="Separate window",icon="settings"},
}
function dock.universalTools()
    dock.utilityService=dock.utilityService or createUniversalTools()
    return dock.utilityService
end
function dock.antiIdle(enabled)
    dock.universalTools().SetAntiIdle(enabled)
    dock.utilities.antiIdle=dock.utilityService.AntiIdleEnabled()
    screen:SetAttribute("AntiIdleEnabled",dock.utilities.antiIdle)
end
function dock.cleanup()
    -- Independent windows retain ownership of their own controls and effects.
    dock.cleaned=true
end
function dock.resetUtilities()
    if dock.utilityService then dock.utilityService.ResetAll()end
    dock.utilities.antiIdle=false
end
function dock.launchUniversal(entry,control)
    if not zeroHAccess:Guard() then return end
    if dock.universalStatus[entry.id]=="Loading" then return end
    dock.universalStatus[entry.id]="Loading";if control then control.Text="Loading..."end
    task.spawn(function()
        local ok,message=pcall(function()
            if entry.id=="infinite-yield" then
                -- Optional third-party code is fetched only after its Execute click.
                local code=game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/1ae716151b1e79c0314a5b24de3c212ede253f73/source",true)
                local fn,compileError=loadstring(code)
                assert(fn,compileError)
                assert(zeroHAccess:IsAllowed(),"Validate your ZeroH key before execution.")
                fn()
            else dock.universalTools().Open(entry.id,{theme=table.clone(theme),logo=zeroHAccess:Logo()})end
        end)
        if not isCurrent() then return end
        dock.universalStatus[entry.id]=ok and "Ready" or "Retry"
        if not ok then
            if control then control.Text="Retry"end
            dialog(entry.name,"Could not load this script.",tostring(message))
            return
        end
        open.Text="";open.Size=UDim2.fromOffset(56,56)
        closeDialog();render(false);setVisible(true,true)
    end)
end
function dock.universalSection(parent,width,order)
    local section=addRow(parent,"Universal scripts section",0,order)
    section.AutomaticSize=Enum.AutomaticSize.Y
    vertical(section,12)
    local head=addRow(section,"Universal scripts heading",53,0)
    position(label(head,"UNIVERSAL SCRIPTS",19,Enum.Font.GothamBold),0,0,width,27)
    position(label(head,"Useful tools that work across experiences.",12,nil,theme.muted),0,31,width,20)
    for i,entry in ipairs(dock.scriptEntries) do
        local narrow=width<450
        local row=decorate(addRow(section,entry.name,narrow and 146 or 104,i),16,theme.border)
        row.BackgroundColor3=theme.surface;row.BackgroundTransparency=0
        icon(row,entry.icon,16,18,theme.accent)
        local title=label(row,entry.name,14,Enum.Font.GothamBold)
        title.TextWrapped=true;title.TextTruncate=Enum.TextTruncate.None
        position(title,48,10,width-160,narrow and 44 or 26)
        local desc=label(row,entry.description,12,nil,theme.muted)
        desc.TextWrapped=true;desc.TextTruncate=Enum.TextTruncate.None
        position(desc,16,narrow and 90 or 48,narrow and width-32 or width-132,narrow and 44 or 38)
        position(label(row,entry.kind,10,nil,theme.accent),narrow and 16 or 48,narrow and 66 or 32,narrow and width-32 or width-160,17)
        local run
        run=button(row,"Execute "..entry.name,dock.universalStatus[entry.id]=="Retry" and "Retry" or dock.universalStatus[entry.id]=="Ready" and "Open"or "Execute",function()
            dock.launchUniversal(entry,run)
        end,true)
        position(run,width-104,narrow and 14 or 30,88,44)
        row:SetAttribute("ScriptId",entry.id)
    end
    return section
end


local function matchProfiles(onlyFavorites)
    local results = {}
    local query=string.lower(state.query:match("^%s*(.-)%s*$"))
    for _,profile in ipairs(profiles) do
        local include = onlyFavorites and state.favorites[profile.id] or
            (not onlyFavorites and ((profile==currentProfile) or
                ((state.genre=="All genres" or state.genre==profile.genre) and
                string.find(string.lower(profile.name.." "..profile.genre),query,1,true)~=nil)))
        if include then table.insert(results,profile) end
    end
    table.sort(results,function(a,b)
        if a==b then return false end
        if a==currentProfile then return true end
        if b==currentProfile then return false end
        if state.sort=="Name A-Z" then return a.name<b.name end
        if state.sort=="Favorites first" and (state.favorites[a.id]==true)~=(state.favorites[b.id]==true) then return state.favorites[a.id]==true end
        local av,bv=a.visits or -1,b.visits or -1
        return av==bv and a.name<b.name or av>bv
    end)
    return results
end


function dock.supportBadge(parent,status,x,y,maxWidth)
    local supported=status~="Unsupported"
    local tint=color(supported and "#91DCAF" or "#F5A4AD")
    local badge=decorate(frame(parent,"Support badge",tint:Lerp(theme.deep,.87)),7,tint:Lerp(theme.deep,.65))
    badge.ClipsDescendants=true
    badge:SetAttribute("SupportStatus",supported and "Supported" or "Unsupported")
    position(badge,x,y,math.max(44,math.min(maxWidth,supported and 100 or 114)),22)
    decorate(position(frame(badge,"Status dot",tint),8,8,5,5),3)
    local caption=label(badge,supported and "Supported" or "Unsupported",10,Enum.Font.GothamMedium,tint)
    caption.Name="Support label"
    position(caption,19,0,badge.Size.X.Offset-25,22)
    return badge
end

local function cards(container,width,columns,onlyFavorites)
    container:ClearAllChildren()
    vertical(container,12)
    local results=matchProfiles(onlyFavorites)
    local heading=addRow(container,"Results heading",24,0)
    position(label(heading,("%d experiences / most plays"):format(#results),12,Enum.Font.GothamMedium,theme.muted),0,0,width,24)
    if #results==0 then
        local empty=addRow(container,"Empty results",44,1)
        position(label(empty,"No matching experiences.",13,nil,theme.muted),0,0,width,40)
        return
    end
    local compact=width<600
    local pinned=results[1]==currentProfile and results[1] or nil
    local stage=addRow(container,"Dock game browser",compact and 560 or 300,1)
    local featureWidth=compact and width or math.floor(width*.33)
    local listX=pinned and not compact and featureWidth+24 or 0
    local listY=pinned and compact and 280 or 0
    if pinned then
        local card=decorate(frame(stage,pinned.name,theme.surface),20,theme.border)
        position(card,0,0,featureWidth,compact and 270 or 300)
        card:SetAttribute("Rank",1);card:SetAttribute("CurrentGame",true)
        card:SetAttribute("SupportStatus",supportStatus(pinned));card:SetAttribute("TotalPlays",pinned.visits)
        position(label(card,"CURRENT EXPERIENCE",10,Enum.Font.GothamBold,theme.accent),20,17,featureWidth-40,18)
        local art=profileIcon(card,pinned,20,48)
        art.Size=UDim2.fromOffset(compact and 80 or 96,compact and 80 or 96)
        local textY=compact and 135 or 148
        local title=label(card,pinned.name,compact and 17 or 18,Enum.Font.GothamBold)
        title.TextWrapped=true
        position(title,20,textY,featureWidth-40,compact and 36 or 38)
        position(label(card,playCount(pinned.visits),12,nil,theme.muted),20,textY+(compact and 40 or 42),featureWidth-40,20)
        dock.supportBadge(card,supportStatus(pinned),20,compact and 202 or 216,math.min(114,featureWidth-40))
        local execute=button(card,"Execute script","Execute",function()
            local ok,message=pcall(dock.launchGame,pinned,true)
            if not ok then dialog("Game tools","Could not load controls.",tostring(message)) end
        end,true)
        local available=dock.canLaunch(pinned)
        execute.Active=available;execute.Interactable=available;execute.Selectable=available
        execute.BackgroundColor3=available and theme.accent or theme.deep
        execute.TextColor3=available and theme.deep or theme.muted
        execute.BackgroundTransparency=0
        position(execute,20,compact and 229 or 248,featureWidth-40,38)
    end
    local list=scroll(stage,"Ranked games scroll")
    local listWidth=width-listX
    position(list,listX,listY,listWidth,compact and 280 or 300)
    list.Active=true;list.ScrollingEnabled=true;list.ScrollBarThickness=4
    list.ScrollBarImageColor3=theme.accent
    vertical(list,0)
    local rank=0
    for _,profile in ipairs(results) do
        if profile~=pinned then
            rank+=1
            local row=addRow(list,profile.name,84,rank)
            row.ClipsDescendants=true
            row:SetAttribute("Rank",rank+(pinned and 1 or 0))
            row:SetAttribute("CurrentGame",false);row:SetAttribute("SupportStatus",supportStatus(profile))
            row:SetAttribute("TotalPlays",profile.visits)
            local hit=make("TextButton",row,{Name="View "..profile.name,Text="",BackgroundTransparency=1,Size=UDim2.fromScale(1,1)})
            hit.Activated:Connect(function() showProfile(profile) end)
            position(label(hit,string.format("%02d",rank),10,nil,theme.muted),0,18,22,25)
            local art=profileIcon(hit,profile,28,16)
            art.Size=UDim2.fromOffset(46,46)
            local copy=label(hit,profile.name,13,Enum.Font.GothamBold)
            position(copy,88,9,listWidth-120,22)
            position(label(hit,playCount(profile.visits),11,nil,theme.muted),88,32,listWidth-120,17)
            dock.supportBadge(hit,supportStatus(profile),88,55,math.min(114,listWidth-120))
            position(label(hit,">",15,nil,theme.accent),listWidth-26,25,18,25)
            position(frame(row,"Divider",theme.border),0,83,listWidth-8,1)
        end
    end
    if rank==0 then
        local row=addRow(list,"No other matches",70,1)
        position(label(row,"No other matching games.",13,nil,theme.muted),4,12,listWidth-8,40)
    end
end

local function pageDescription(parent, width, description)
	local height = width < 310 and 34 or 22
	local row = addRow(parent, "Page description", height, 1)
	local subtitle = label(row, description, 13, nil, theme.muted)
	subtitle.TextWrapped = true
	subtitle.TextTruncate = Enum.TextTruncate.None
	subtitle.TextYAlignment = Enum.TextYAlignment.Top
	position(subtitle, 0, 0, width, height)
end

-- Original small workspace previews, built from the same UI primitives as the Hub.
-- These are static: changing themes does not add render loops or download artwork.
function dock.themePreview(parent,name,palette,width,height)
    local c={}
    for key,hex in pairs(palette) do c[key]=color(hex) end
    local extra=color(name=="Vice Sunset" and "#72DFE6" or name=="Aurora" and "#68DAD2" or name=="Green" and "#5ACDA6" or "#737B90")
    local art=decorate(position(frame(parent,"Theme preview",c.deep),12,12,width-24,height),11)
    art.ClipsDescendants=true
    gradient(art,c.panel:Lerp(c.accent,.12),c.deep,25)
    local w,h=width-24,height
    if name=="Vice Sunset" then
        local sun=decorate(position(frame(art,"Vice sun",c.accent),w-91,14,59,59),30)
        sun.BackgroundTransparency=.2
        for i=1,5 do position(frame(sun,"Sunset band",c.panel),0,30+i*5,59,2) end
        for i=1,9 do
            local bh=12+(i*13)%24
            position(frame(art,"Skyline",c.deep:Lerp(extra,.1)),w-151+i*14,h-18-bh,11,bh+18)
        end
        position(frame(art,"Neon horizon",extra),0,h-26,w,1).BackgroundTransparency=.3
    elseif name=="Aurora" then
        for i=1,3 do
            local ribbon=decorate(position(frame(art,"Aurora ribbon",i==2 and extra or c.accent),w*.35+i*19,-37+i*18,w*.75,35),20)
            ribbon.Rotation=-27+i*5;ribbon.BackgroundTransparency=.8
            make("UIGradient",ribbon,{Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.5,.15),NumberSequenceKeypoint.new(1,1)}),Rotation=0})
        end
        for i=1,8 do decorate(position(frame(art,"Aurora star",c.ink),(i*47)%(w-8),7+(i*17)%52,2,2),1).BackgroundTransparency=.6 end
    elseif name=="Green" then
        for i=1,7 do
            local ray=position(frame(art,"Forest grid",extra),w*.6+(i-4)*21,h-26,1,52)
            ray.Rotation=(i-4)*13;ray.BackgroundTransparency=.86
        end
        for i=1,4 do position(frame(art,"Grid horizon",extra),0,h-32+i*9,w,1).BackgroundTransparency=.9 end
        decorate(position(frame(art,"Green halo",c.accent),w-80,15,45,45),24).BackgroundTransparency=.9
    else
        for i=1,3 do
            local ring=decorate(position(frame(art,"Graphite contour"),w-93-i*14,3-i*14,77+i*28,77+i*28),90,c.border)
            ring.Rotation=-20
        end
    end
    local mini=decorate(position(frame(art,"Mini workspace",c.sidebar),12,14,math.min(195,w-28),h-28),7,c.border)
    mini.ClipsDescendants=true
    position(frame(mini,"Mini header",c.surface),0,0,mini.Size.X.Offset,16)
    local logo=make("ImageLabel",mini,{Name="Mini ZH",Image=zeroHAccess:Logo(),BackgroundTransparency=1})
    position(logo,6,3,12,10)
    position(frame(mini,"Mini wordmark",c.ink),24,7,28,2)
    position(frame(mini,"Mini sidebar",c.panel),0,16,38,h-44)
    for i=1,3 do
        local item=decorate(position(frame(mini,"Mini navigation",i==2 and c.selected or c.surface),5,23+(i-1)*13,27,7),2)
        item.BackgroundTransparency=i==2 and 0 or .6
    end
    local controls=decorate(position(frame(mini,"Mini controls",c.surface),46,25,math.max(55,mini.Size.X.Offset-97),h-53),5,c.border)
    for i=1,2 do
        position(frame(controls,"Mini label",c.muted),6,9+(i-1)*20,23,2)
        decorate(position(frame(controls,"Mini switch",i==1 and c.accent or c.border),controls.Size.X.Offset-23,6+(i-1)*20,16,8),4)
    end
    local meter=decorate(position(frame(mini,"Mini inspector",c.deep),mini.Size.X.Offset-44,25,36,h-53),5,c.border)
    for i=1,3 do position(frame(meter,"Mini metric",i==1 and c.accent or c.border),7,9+(i-1)*12,22,3) end
    return art
end

function dock.themesPage(parent,width)
    pageDescription(parent,width,"One workspace. Four distinct moods. Applies to every ZeroH tool.")
    local entries={
        {name="Vice Sunset",caption="After-dark pink. Coastal cyan. Vice-inspired.",edition="01 / VICE",extra="#72DFE6"},
        {name="Aurora",caption="Soft violet with luminous northern lights.",edition="02 / AURORA",extra="#68DAD2"},
        {name="Green",caption="Deep forest panels and electric lime accents.",edition="03 / FOREST",extra="#5ACDA6"},
        {name="Black",caption="Pure dark surfaces. Quiet silver details.",edition="04 / GRAPHITE",extra="#737B90"},
    }
    local columns=width>=560 and 2 or 1
    local gap=14
    local cardWidth=math.floor((width-gap*(columns-1))/columns)
    for rowIndex=1,math.ceil(#entries/columns) do
        local row=addRow(parent,"Theme collection "..rowIndex,236,rowIndex+1)
        for column=1,columns do
            local entry=entries[(rowIndex-1)*columns+column]
            if entry then
                local palette=dock.palettes[entry.name]
                local active=state.themeName==entry.name
                local card=button(row,"Apply "..entry.name,"",function() dock.applyTheme(entry.name) end,false)
                position(card,(column-1)*(cardWidth+gap),0,cardWidth,236)
                card:SetAttribute("ThemeCard",entry.name);card:SetAttribute("SelectedTheme",active)
                card.ClipsDescendants=true
                local border=card:FindFirstChildOfClass("UIStroke")
                border.Color=active and theme.accent or theme.border;border.Transparency=active and .1 or .3
                dock.themePreview(card,entry.name,palette,cardWidth,112)
                position(label(card,entry.edition,9,Enum.Font.GothamBold,theme.muted),16,137,cardWidth-110,14)
                position(label(card,entry.name,19,Enum.Font.GothamBold),16,154,cardWidth-32,26)
                local description=label(card,entry.caption,11,nil,theme.muted)
                description.TextWrapped=true;description.TextYAlignment=Enum.TextYAlignment.Top
                position(description,16,184,cardWidth-32,29)
                for i,hex in ipairs({palette.deep,palette.surface,palette.accent,entry.extra}) do
                    decorate(position(frame(card,"Palette swatch "..i,color(hex)),16+(i-1)*16,216,10,5),3)
                end
                local tag=decorate(position(frame(card,active and "Active theme" or "Apply theme",active and theme.selected or theme.deep),cardWidth-91,135,75,23),7,active and theme.accent or theme.border)
                position(label(tag,active and "Selected" or "Apply",10,Enum.Font.GothamBold,active and theme.accent or theme.muted),0,0,75,23).TextXAlignment=Enum.TextXAlignment.Center
            end
        end
    end
    local note=addRow(parent,"Shared theme note",32,10)
    local caption=label(note,"Your choice is saved across the library, startup, access screen and game tools.",11,nil,theme.muted)
    caption.TextWrapped=true;position(caption,0,0,width,32)
end

local function featured(parent, width, compact)
	local row = addRow(parent, "Featured profile", compact and 96 or 110, 2)
	row.BackgroundColor3 = Color3.new(1, 1, 1)
	row.BackgroundTransparency = 0
	row.ClipsDescendants = true
	decorate(row, 14, color("#586A9F"))
	gradient(row, color("#28366C"), color("#182443"), 14)
	for index = 1, 3 do
		local ring = decorate(frame(row, "Glass ring"), 160)
		position(ring, width - 170 + 17 * index, -112 + 13 * index, 252 - 22 * index, 252 - 22 * index)
		make("UIStroke", ring, { Color = theme.accent, Transparency = 0.81 })
	end
	position(label(row, "POPULAR GAME PREVIEW", 10, Enum.Font.GothamBold, theme.accent), 13, compact and 22 or 26, 150, 17)
	position(label(row, profiles[1].name, compact and 17 or 25, Enum.Font.GothamBold), 13, compact and 39 or 45, width - 129, 32)
	position(button(row, "View featured profile", "View profile", function()
		showProfile(profiles[1])
	end, true), width - 107, compact and 26 or 33, 94, 44)
end

local function dropdown(parent, id, value, x, y, width)
	local openMenu = menu == id
	local control = position(button(parent, id .. " dropdown", "", function()
		menu = menu ~= id and id or nil
		render(false)
	end, openMenu), x, y, width, 44)
	position(label(control, value, 13, nil, openMenu and theme.accent or theme.ink), 10, 0, width - 35, 44)
	icon(control, openMenu and "up" or "down", width - 27, 12)
	return control
end

local function options(parent, titleText, values, current, onSelect, order)
	local list = addRow(parent, titleText, #values * 44 + (#values - 1) * 4 + 14, order)
	list.BackgroundColor3 = theme.selected
	list.BackgroundTransparency = 0
	decorate(list, 11, color("#52618A"))
	pad(list, 7)
	vertical(list, 4)
	for index, value in ipairs(values) do
		local selected = value == current
		local option = button(list, value, "", function()
			onSelect(value)
			menu = nil
			render(false)
		end, selected)
		option.Size = UDim2.new(1, 0, 0, 44)
		option.LayoutOrder = index
		local caption = label(option, value, 13, nil, selected and theme.accent or theme.ink)
		caption.Position = UDim2.fromOffset(10, 0)
		caption.Size = UDim2.new(1, -44, 1, 0)
		if selected then
			local checkmark = icon(option, "check", 0, 12)
			checkmark.Position = UDim2.new(1, -28, 0, 12)
		end
	end
end


local function library(parent,width,columns)
    pageDescription(parent,width,"Current experience first. Other games are ordered by total plays.")
    local links=addRow(parent,"Library shortcuts",0,2)
    links.Visible=false
    position(button(links,"Jump to universal scripts","Universal scripts below",function()
        local section=content:FindFirstChild("Universal scripts section")
        if section then
            local y=section.AbsolutePosition.Y-content.AbsolutePosition.Y+content.CanvasPosition.Y
            tween(content,.3,{CanvasPosition=Vector2.new(0,math.max(0,y-12))})
        end
    end),0,0,math.min(width,220),38)
    local stacked=width<550
    local controls=addRow(parent,"Search and dropdowns",stacked and 96 or 44,3)
    local searchWidth=stacked and width or width-276
    local search=decorate(make("TextBox",controls,{
        Name="Search games",Text=state.query,PlaceholderText="Search experiences",
        PlaceholderColor3=theme.muted,TextColor3=theme.ink,
        FontFace=Font.fromEnum(Enum.Font.GothamMedium),TextSize=14,
        TextXAlignment=Enum.TextXAlignment.Left,ClearTextOnFocus=false,
        BackgroundColor3=theme.deep,BorderSizePixel=0,
    }),11,theme.border)
    position(search,0,0,searchWidth,44)
    make("UIPadding",search,{PaddingLeft=UDim.new(0,33),PaddingRight=UDim.new(0,12)})
    icon(controls,"search",8,12)
    local genreWidth=stacked and math.floor((width-8)/2) or 128
    dropdown(controls,"Genre",state.genre,stacked and 0 or width-264,stacked and 52 or 0,genreWidth)
    dropdown(controls,"Sort",state.sort,stacked and genreWidth+8 or width-128,stacked and 52 or 0,stacked and width-genreWidth-8 or 128)
    if menu=="Genre" then
        options(parent,"Genre options",genres,state.genre,function(value) state.genre=value end,4)
    elseif menu=="Sort" then
        options(parent,"Sort options",{"Most plays","Name A-Z","Favorites first"},state.sort,function(value) state.sort=value end,4)
    end
    local results=addRow(parent,"Game profiles",0,5)
    results.AutomaticSize=Enum.AutomaticSize.Y
    cards(results,width,columns,false)
    search:GetPropertyChangedSignal("Text"):Connect(function()
        state.query=search.Text
        cards(results,width,columns,false)
    end)
    local status=addRow(parent,"Catalog metadata",30,6)
    position(label(status,dock.metadataStatus,11,nil,theme.muted),0,0,width,24)
    dock.universalSection(parent,width,8)
end

local function preferenceRow(parent, width, order, heading, description, controlWidth)
	local row = addRow(parent, heading, 76, order)
	row.BackgroundColor3 = theme.surface
	row.BackgroundTransparency = 0
    local grouped=parent:GetAttribute("GroupedTools")
    if grouped then
        row.BackgroundTransparency=1
        position(frame(row,"Row divider",theme.border),0,75,width,1).BackgroundTransparency=.45
    else decorate(row,12,theme.border) end
    local inset=grouped and 4 or 14
	local title = position(label(row, heading, 13, Enum.Font.GothamBold), inset, 7, width - controlWidth - inset - 20, 25)
	local summary = label(row, description, 11, nil, theme.muted)
	summary.TextWrapped = true
	summary.TextTruncate = Enum.TextTruncate.None
	position(summary, inset, 34, width - controlWidth - inset - 20, 32)
	return row, title, summary
end
function dock.groupControls(parent,width)
    local group=decorate(addRow(parent,"Grouped game controls",0,2),16,theme.border)
    group.BackgroundColor3=theme.surface
    group.BackgroundTransparency=0
    group.AutomaticSize=Enum.AutomaticSize.Y
    group:SetAttribute("GroupedTools",true)
    pad(group,16)
    vertical(group,0)
    return group,width-32
end

local function settings(parent, width)
	pageDescription(parent, width, "Appearance, startup, and script safety")
    local appearanceRow=preferenceRow(parent,width,2,"Workspace appearance","Preview four complete colorways in the Themes workspace.",110)
    position(button(appearanceRow,"Open Themes settings","Themes",dock.openThemes),width-122,9,110,40)
	local reopenRow = preferenceRow(parent, width, 4, "Reopen to", "Choose the page to show when you reopen the hub.", 127)
	dropdown(reopenRow, "Reopen", state.reopen, width - 139, 9, 127)
	if menu == "Reopen" then
		options(parent, "Reopen options", { "Last page", "Game library", "Overview" }, state.reopen, function(value)
			state.reopen = value
		end, 5)
	end
	preferenceRow(parent, width, 6, "Settings autosave", settingsStatus, 0)
	preferenceRow(parent, width, 7, "Script sources", "Built-in ZeroH tools and optional Infinite Yield from EdgeIY.", 0)

end


openAnimalTools = function(minimize)
    if not zeroHAccess:Guard() then return end
    if not animalControl or not animalControl.active then animalControl = scriptLaunchers[10776692342](animalPreferences) end
    if not zeroHAccess:IsAllowed() then animalControl.cleanup();animalControl=nil;return end
    closeDialog()
    state.page = "Snipe For Animals"
    menu = nil
    screen:SetAttribute("AnimalSniperLoaded", true)
    render(true)
    setVisible(true, true)
    return animalControl
end
-- BEGIN APL PAGE
dock.renderAPL=(function()
-- Uses the shared Hub's visual primitives; no separate window or input controller.
return function(ctx)
    local parent,width,c,p=ctx.parent,ctx.width,ctx.control,ctx.preferences
    local theme=ctx.theme
    local make,position,label,button=ctx.make,ctx.position,ctx.label,ctx.button
    local function openNative(folderName,moduleName)
        local folder=game:GetService("ReplicatedStorage"):FindFirstChild(folderName)
        local source=folder and folder:FindFirstChild(moduleName)
        if source and source:IsA("ModuleScript") then require(source).Open() end
    end
    ctx.description(parent,width,"ANIME PIXEL LEGENDS / Story, matchup teams and rewards")
    if not c or not c.active then ctx.unloaded(parent,width,"Anime Pixel Legends");return end
    local compact=width<400
    local actions=ctx.row(parent,"APL session",compact and 94 or 48,2)
    local status=label(actions,c.status,12,nil,theme.muted)
    position(status,0,0,compact and width or width-190,48);status.TextWrapped=true
    position(button(actions,"APL Stop All","Stop All",function()c.stopAll();ctx.render(false)end),compact and 0 or width-180,compact and 50 or 5,92,40)
    position(button(actions,"APL Unload","Unload",ctx.unload),compact and 100 or width-80,compact and 50 or 5,80,40)
    local tabColumns=math.max(1,math.min(6,math.floor(width/100)))
    local tabs=ctx.row(parent,"APL categories",math.ceil(6/tabColumns)*46,3)
    local categories={"Overview","Farming","Team","Inventory","Rewards","Settings"}
    local tabWidth=width/tabColumns
    for i,name in ipairs(categories)do
        local b=button(tabs,"APL tab "..name,name,function()p.section=name;ctx.render(true)end,false,true)
        position(b,((i-1)%tabColumns)*tabWidth,math.floor((i-1)/tabColumns)*46,tabWidth-4,42);b.TextSize=12
        b.TextColor3=p.section==name and theme.accent or theme.muted
    end
    local group,rowWidth=ctx.group(parent,width);group.LayoutOrder=4
    local order=0
    local function row(name,desc,reserve)
        order+=1;return ctx.preference(group,rowWidth,order,name,desc,reserve or 0)
    end
    local function toggle(key,name,desc)
        local r=row(name,desc,66)
        local b=button(r,"APL "..key,"",function()p[key]=not p[key];c.validate();ctx.render(false)end,p[key])
        position(b,rowWidth-62,12,58,30)
        local track=make("Frame",b,{BackgroundColor3=p[key] and theme.accent or theme.muted,BorderSizePixel=0,Size=UDim2.fromOffset(40,18),Position=UDim2.fromOffset(9,6)})
        make("UICorner",track,{CornerRadius=UDim.new(1,0)})
        local dot=make("Frame",track,{BackgroundColor3=theme.ink,BorderSizePixel=0,Size=UDim2.fromOffset(14,14),Position=UDim2.fromOffset(p[key] and 24 or 2,2)})
        make("UICorner",dot,{CornerRadius=UDim.new(1,0)})
    end
    local function choose(key,name,desc,values)
        local r=row(name,desc,130)
        ctx.dropdown(r,"APL "..key,tostring(p[key]),rowWidth-130,8,126)
        if ctx.menu=="APL "..key then
            order+=1;ctx.options(group,"APL "..key.." options",values,p[key],function(value)p[key]=value;c.validate()end,order)
        end
    end
    local function number(key,name,desc,low,high)
        local r=row(name,desc,146)
        r.Size=UDim2.fromOffset(rowWidth,110)
        local divider=r:FindFirstChild("Control divider")
        if divider then divider.Position=UDim2.fromOffset(0,108) end
        local box=make("TextBox",r,{Name="APL "..key,Text=tostring(p[key]),ClearTextOnFocus=false,Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=theme.ink,BackgroundColor3=theme.deep,BorderSizePixel=0})
        position(box,rowWidth-86,8,80,30)
        make("UICorner",box,{CornerRadius=UDim.new(0,9)})
        make("UIStroke",box,{Color=theme.border,Thickness=1})
        box.TextColor3=theme.accent
        local rail=make("Frame",r,{Name="APL "..key.." rail",BackgroundColor3=theme.border,BorderSizePixel=0})
        position(rail,0,83,rowWidth,4)
        make("UICorner",rail,{CornerRadius=UDim.new(0,3)})
        local fill=make("Frame",rail,{Name="Fill",BackgroundColor3=theme.accent,BorderSizePixel=0})
        make("UICorner",fill,{CornerRadius=UDim.new(0,3)})
        local knob=make("Frame",rail,{Name="Thumb",BackgroundColor3=theme.ink,BorderSizePixel=0,Size=UDim2.fromOffset(14,14),AnchorPoint=Vector2.new(0.5,0.5)})
        make("UICorner",knob,{CornerRadius=UDim.new(0,7)})
        local slider=make("TextButton",rail,{Name="APL "..key.." slider",Text="",BackgroundTransparency=1,Size=UDim2.new(1,20,0,24),Position=UDim2.fromOffset(-10,-10)})
        local function set(value)
            if value~=value or math.abs(value)==math.huge then value=p[key] end
            p[key]=math.clamp(math.floor(value+0.5),low,high);c.validate()
            box.Text=tostring(p[key]);local ratio=math.clamp((p[key]-low)/(high-low),0,1)
            fill.Size=UDim2.fromScale(ratio,1);knob.Position=UDim2.fromScale(ratio,0.5)
        end
        set(p[key])
        box.FocusLost:Connect(function()set(tonumber(box.Text) or p[key])end)
        local dragging
        local function update(input)
            if not dragging then return end
            if input==dragging or dragging.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement then
                set(low+math.clamp((input.Position.X-rail.AbsolutePosition.X)/math.max(1,rail.AbsoluteSize.X),0,1)*(high-low))
            end
        end
        slider.InputBegan:Connect(function(input)if not dragging and (input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch)then dragging=input;update(input)end end)
        local change=ctx.input.InputChanged:Connect(update)
        local ended=ctx.input.InputEnded:Connect(function(input)if input==dragging then dragging=nil end end)
        local blurred=ctx.input.WindowFocusReleased:Connect(function()dragging=nil end)
        r.Destroying:Connect(function()dragging=nil;change:Disconnect();ended:Disconnect();blurred:Disconnect()end)
    end
    local function action(name,desc,text,fn)
        local r=row(name,desc,104);position(button(r,"APL "..name,text,fn),rowWidth-100,10,96,36)
    end
    local statsLabel
    if p.section=="Farming" then
        local stage,_,why=c.destination()
        row("Availability",stage and "Selected destination is unlocked." or tostring(why))
        toggle("farm","Run progression","Starts eligible story stages. Stops switching modes during other activities.")
        choose("mode","Farming goal","Progress repeats the previous stage after a loss.",{"Progress","Repeat","Infinite"})
        number("stage","Repeat stage","Locked stages are refused by the game adapter.",1,65)
        choose("difficulty","Difficulty","1 Normal / 2 Hard / 3 Nightmare / 4 Abyss. Unlocks required.",{1,2,3,4})
        choose("target","Enemy priority","Taunt and other combat rules remain active.",{"Boss first","Lowest health","Game default"})
        number("speed","Battle speed","Uses the normal supported 1x / 2x setting.",1,2)
        toggle("autoTeam","Matchup team before battle","Evaluates up to 16 candidates with team bonuses. May restart a wave.")
        toggle("stopAtStage","Stop at target stage","Stops this module after a confirmed win at or beyond your chosen stage.")
        number("goalStage","Target stage","Only used when Stop at target stage is enabled.",1,65)
    elseif p.section=="Team" then
        row("Client compatibility",c.compatibility)
        local recommended=c.recommendation
        local names={};for _,key in ipairs(recommended and recommended.keys or {})do table.insert(names,key)end
        row("Matchup recommendation",recommended and table.concat(names," / ")..". Last computed result; refresh after roster changes."or "Choose Refresh to calculate without blocking this page.")
        action("Refresh recommendation","Calculates cooperatively in the existing action worker; does not change your team.","Refresh",function()
            c.refreshRecommendation(function()if parent.Parent then ctx.render(false)end end)
        end)
        action("Apply recommended team","Replaces the active team and restarts the wave. No fighters are deleted.","Apply",function()c.applyTeam()end)
        toggle("autoTeam","Adapt before each battle","Recommends for the destination stage; applies only before starting.")
        toggle("autoScroll","Auto XP-scroll upgrades","Consumes selected scrolls on the lowest-level active fighter. Reload-safe cap and reserve.")
        choose("scrollType","Scroll size","s Small / m Medium / l Large. Small is the default.",{"s","m","l"})
        number("scrollLimit","Scroll cap","Maximum scrolls reserved until you explicitly reset counters. Zero prevents consumption.",0,100)
        number("scrollReserve","Keep scrolls","Minimum remaining count of the selected scroll size.",0,100)
        number("targetLevel","Fighter target level","Stops at this target or the fighter's actual level cap.",1,80)
        row("Upgrade budget",tostring(c.scrollUsed).." scrolls reserved since your last budget reset.")
        row("Protection policy","Inventory cleanup protects equipped, locked and upgraded gear. No fighter deletion or evolution.")
    elseif p.section=="Inventory" then
        toggle("autoGear","Equip best gear","Greedy calculated-score upgrades for active fighters. Never steals worn gear or moves locked/protected pieces.")
        action("Equip next improvement","Applies one calculated-score improvement without spending resources.","Equip",function()c.enqueue("Equip stronger gear",c.equipNext)end)
        toggle("bagPause","Pause before bag is full","Blocks new runs/summons. Infinite pause requires readable native state; current story battles can finish.")
        number("bagFree","Keep bag spaces free","Blocks new entries at this margin. Infinite pause needs a readable native hold state.",1,99)
        local bag=c.bagStatus()
        row("Bag capacity",tostring(bag.count).." / "..tostring(bag.cap)..(bag.blocked and " — entry paused" or " — room available"))
        toggle("autoSell","Auto sell / salvage","Permanently exchanges inferior common duplicates for gems and ore. Off by default.")
        number("sellLimit","Salvage cap","One item per five seconds. Reservations survive controller reloads.",0,100)
        local list=c.saleCandidates()
        row("Preview",tostring(#list).." eligible duplicates. Keeps best rolls and incomparable sidegrades of each item type.")
        row("Always protected","Equipped, locked, upgraded and non-common gear. Fighters and pets are never sold.")
        local r=row("Additional protections","Comma-separated gear IDs or item-type IDs to keep.",150)
        local box=make("TextBox",r,{Name="APL protected",Text=p.protected,ClearTextOnFocus=false,Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=theme.ink,BackgroundColor3=theme.deep,BorderSizePixel=0})
        position(box,rowWidth-148,8,144,36)
        box.FocusLost:Connect(function()p.protected=box.Text end)
        row("Salvage reservations",tostring(c.sold).." reserved since reset; +"..tostring(c.saleGems).." gems / +"..tostring(c.saleOre).." ore confirmed this session. "..tostring(c.saleStatus or "Ready"))
    elseif p.section=="Rewards" then
        if not c.rewardEligibility then row("Reward compatibility","Checks Claim All every 30 seconds. The game validates completed rewards; missing client eligibility hints do not disable claims.")end
        toggle("rewards","Claim ready rewards","Checks completed missions, milestones and daily rewards every 30 seconds.")
        action("Claim completed rewards","Uses the game's Claim All. Already claimed rewards are skipped.","Claim",function()c.claimNow()end)
        toggle("freeSummon","Claim free summon","Waits for the game's free-summon timer. No gems are spent.")
        row("Free summon timer",c.freeStatus or "Enable free summons to check the native timer.")
        toggle("summon","Spend gems on summons","Off by default. Uses the currently selected banner tier, one pull at a time.")
        number("budget","Gem spending cap","Reserved before dispatch; survives reload. Reset counters explicitly in Settings.",0,10000)
        number("reserve","Keep at least this many gems","Summons wait when the next pull would cross this reserve.",0,50000)
        row("Spending so far",tostring(c.spent).." gems reserved. "..tostring(c.summonStatus or "Summon results depend on game odds."))
    elseif p.section=="Settings" then
        toggle("lowFX","Reduced battle effects","Uses the game's low FX, shake and flash settings; restores owned changes on stop.")
        row("Controls","Right Shift hides/reopens the existing Hub. Stop All cancels queued work.")
        action("Reset resource counters","Turn gem summons, XP upgrades and salvage off first. Uncertain requests remain charged until you reset.","Reset",function()c.resetBudgets();ctx.render(false)end)
        row("Diagnostics",tostring(c.calls).." requests / "..tostring(c.errors).." errors. "..c.lastError)
        row("Compatibility notes","Game v802. Other boss modes, upgrades and inventory optimizations are in the evidence backlog.")
    else
        local r=row("Your session","")
        statsLabel=label(r,"",12,nil,theme.ink);position(statsLabel,0,30,rowWidth,30)
        row("Next action","Choose Farming to start progression. Review Team before enabling automatic team changes.")
        if p.stopAtStage then
            action("Stage limit enabled","Your saved target is stage "..tostring(p.goalStage)..". Clear this limit to keep progression running.","Continue",function()
                p.stopAtStage=false;c.startProgress();ctx.render(false)
            end)
        end
        action("Full progression","Progress stages/difficulties, adapt team, equip gear and claim rewards. Scroll/salvage/summon limits stay separate.","Start",function()c.startProgress();ctx.render(false)end)
        row("Progression policy","Clear unlocked stages; after a defeat, repeat the previous stage. Spending stays opt-in.")
        action("Open native story map","Inspect unlocked stages, enemies, recommended power and drops.","Open map",function()openNative("Client","StoryUI")end)
        action("Go to Farming","Target, difficulty, progression, team changes and battle speed.","Configure",function()p.section="Farming";ctx.render(true)end)
    end
    task.spawn(function()
        while parent.Parent and status.Parent and c.active do
            status.Text=c.activity.." / "..c.status
            if statsLabel and statsLabel.Parent then
                local s=c.stats();statsLabel.Text=string.format("Lv %d   %s %s   Gems %+d   Wins %d   Losses %d",s.level,s.powerEstimated and "Score"or "Power",s.powerAvailable and tostring(math.floor(s.power))or "Unavailable",s.gems,c.wins,c.losses)
            end
            task.wait(1)
        end
    end)
end

end)()
function dock.openAPL()
    if not zeroHAccess:Guard() then return end
    if not dock.aplControl or not dock.aplControl.active then dock.aplControl=scriptLaunchers[10774764208](dock.aplPreferences,function()return zeroHAccess:IsAllowed()end,function()return flushSettings()end)end
    if not zeroHAccess:IsAllowed()then dock.aplControl.cleanup();dock.aplControl=nil;return end
    closeDialog();state.page="Anime Pixel Legends";menu=nil;render(true);setVisible(true,true)
    return dock.aplControl
end
function dock.aplPage(parent,width)
    dock.renderAPL({parent=parent,width=width,control=dock.aplControl,preferences=dock.aplPreferences,theme=theme,make=make,position=position,label=label,button=button,description=pageDescription,unloaded=dock.unloadedPage,row=addRow,group=dock.groupControls,preference=preferenceRow,dropdown=dropdown,options=options,menu=menu,input=UserInputService,render=render,unload=function()
        flushSettings();if dock.aplControl then dock.aplControl.cleanup();dock.aplControl=nil end;render(false)
    end})
end
-- END APL PAGE
local function animalPage(parent,width)
    pageDescription(parent,width,"Native training, hunting and Frost event tools in one workspace.")
    if not animalControl or not animalControl.active then dock.unloadedPage(parent,width,"Snipe For Animals");return end
    local selected=dock.animalSection or "Hunting"
    local actions=addRow(parent,"Animal session actions",40,2)
    local summary=label(actions,animalControl.status,12,nil,theme.muted)
    position(summary,0,0,width-116,40);dock.animalSummary=summary
    position(button(actions,"Unload Animal Sniper","Unload",function()
        flushSettings();animalControl.cleanup();animalControl=nil
        screen:SetAttribute("AnimalSniperLoaded",false);render(false)
    end),width-100,2,100,36)
    local categories={"Training","Hunting","Inventory","Session"}
    local cols,tabWidth,tabHeight=GuiInteraction.categories(width,#categories)
    local tabs=addRow(parent,"Animal categories",tabHeight,3)
    for i,name in ipairs(categories) do
        local tab=button(tabs,"Animals "..name,name,function()dock.animalSection=name;render(true)end,false,true)
        local x=((i-1)%cols)*(tabWidth+6);local y=math.floor((i-1)/cols)*46
        position(tab,x,y,tabWidth,44)
        tab.TextColor3=selected==name and theme.accent or theme.muted
        tab.TextSize=width<360 and 10 or 12
        if selected==name then position(frame(tabs,"Selected category",theme.accent),x,y+42,tabWidth,2)end
    end
    local sideBySide=width>=620
    local mainWidth=sideBySide and width-200 or width
    local groupParent=parent
    local workspaceRow
    if sideBySide then
        workspaceRow=addRow(parent,"Animals workspace",320,4)
        workspaceRow.AutomaticSize=Enum.AutomaticSize.Y
        groupParent=workspaceRow
    end
    local group,rowWidth=dock.groupControls(groupParent,mainWidth)
    group.LayoutOrder=4
    if sideBySide then group.Size=UDim2.fromOffset(mainWidth,0)end
    local order=0
    local function toggle(key,name,description)
        order+=1
        local row=preferenceRow(group,rowWidth,order,name,description,68)
        position(button(row,key.." toggle",animalPreferences[key] and "On" or "Off",function()
            animalPreferences[key]=not animalPreferences[key];render(false)
        end,animalPreferences[key]),rowWidth-72,8,68,42)
    end
    local function number(key,name,description,low,high)
        order+=1
        local row=preferenceRow(group,rowWidth,order,name,description,82)
        local box=decorate(make("TextBox",row,{
            Name="Animal "..key.." value",Text=tostring(animalPreferences[key]),ClearTextOnFocus=false,
            Font=Enum.Font.GothamMedium,TextSize=12,TextColor3=theme.ink,BackgroundColor3=theme.deep,
        }),8,theme.border)
        position(box,rowWidth-86,10,82,36)
        box.FocusLost:Connect(function()
            local value=tonumber(box.Text)
            if finiteSetting(value) then animalPreferences[key]=math.clamp(value,low,high)end
            box.Text=tostring(animalPreferences[key])
        end)
    end
    local function choice(key,name,description,values)
        order+=2
        local row=preferenceRow(group,rowWidth,order,name,description,124)
        dropdown(row,"Animal "..key,animalPreferences[key],rowWidth-124,8,124)
        if menu=="Animal "..key then
            options(group,"Animal "..key.." options",values,animalPreferences[key],function(value)animalPreferences[key]=value end,order+1)
        end
    end
    if selected=="Training" then
        toggle("autoTrain","Auto train","Enter your own dummy station and resume after respawns.")
        toggle("autoBoost","Auto 2x click","Use the live training bonus button when it is ready.")
        number("trainSeconds","Training phase","Seconds per training phase when auto sniping is also on.",5,300)
    elseif selected=="Hunting" then
        toggle("autoSnipe","Auto snipe","Normal animal shots, with manual input and catch-scene pauses.")
        toggle("autoIceMoths","Fast ice moths","Prioritize reachable Frost moths; resume your normal activity afterward.")
        toggle("fastCatches","Fast catch scenes","Use available native skip and continue actions.")
        choice("priority","Target priority","Choose how normal animal targets are ranked.",{"Income","Rarest","Uncaught species"})
        local zones={"Best reachable"}
        local stages=workspace:FindFirstChild("Stages")
        if stages then
            local sorted=stages:GetChildren()
            table.sort(sorted,function(a,b)return(a:GetAttribute("StageIndex")or 0)<(b:GetAttribute("StageIndex")or 0)end)
            for _,stage in ipairs(sorted)do local name=stage:GetAttribute("StageName");if type(name)=="string"then table.insert(zones,name)end end
        end
        choice("zone","Target zone","Zones wait until your range can reach them.",zones)
        number("snipeSeconds","Hunting phase","Seconds per hunting phase when auto training is also on.",5,300)
        number("shotInterval","Shot interval","Normal animal cadence. Frost uses its native cooldown.",.35,5)
        number("minimumIncome","Minimum income","Ignore normal animals below this base income.",0,1e30)
    elseif selected=="Inventory" then
        toggle("autoEquip","Auto equip pets","Use the game's Equip Best action after a catch.")
        toggle("autoSell","Sell unequipped","Sell unprotected pets outside the server's Equip Best selection.")
        toggle("autoEquipGun","Auto equip gun","Equip your strongest owned cash-shop gun.")
        toggle("autoBuyDummy","Upgrade dummy","Buy the next affordable cash training upgrade.")
        toggle("autoBuyGun","Upgrade gun","Buy the best affordable cash-shop gun.")
        toggle("autoBuySlots","Upgrade slots","Increase animal capacity with cash.")
        choice("upgradeOrder","Upgrade priority","Purchases wait for confirmation before continuing.",{"Dummy first","Gun first","Slots first"})
        number("reserve","Cash reserve","Keep this amount available before buying upgrades.",0,1e30)
    else
        toggle("showHUD","Automation HUD","Keep session activity visible while the Hub is hidden.")
        toggle("fpsBoost","FPS boost","Reduce effects and shadows; restore them when disabled.")
        toggle("disable3D","Disable 3D","Keep the interface available while hiding the 3D scene.")
        toggle("autoRewards","Daily rewards","Claim completed bounty rewards and confirm the result.")
        toggle("sessionStats","Session statistics","Track confirmed catches, sales and point gains.")
        order+=1
        local row=preferenceRow(group,rowWidth,order,"Reset counters","Reset this session's display without changing your inventory.",82)
        position(button(row,"Reset animal session statistics","Reset",function()animalControl.resetStats()end),rowWidth-86,10,82,36)
    end
    local inspector
    local inspectorWidth=sideBySide and 184 or width
    if sideBySide then inspector=frame(workspaceRow,"Animal feedback",theme.deep);position(inspector,mainWidth+16,0,184,332)
    else inspector=addRow(parent,"Animal feedback",332,5);inspector.BackgroundColor3=theme.deep;inspector.BackgroundTransparency=0 end
    decorate(inspector,16,theme.border)
    position(label(inspector,"LIVE FEEDBACK",10,Enum.Font.GothamBold,theme.accent),16,17,inspectorWidth-32,18)
    position(label(inspector,"Frost hunt",18,Enum.Font.GothamBold),16,43,inspectorWidth-32,26)
    dock.animalFeedback={}
    local status=label(inspector,animalControl.mothStatus,11,nil,theme.muted)
    position(status,16,78,inspectorWidth-32,42);status.TextWrapped=true;dock.animalFeedback.status=status
    position(frame(inspector,"Inspector divider",theme.border),16,133,inspectorWidth-32,1)
    for i,item in ipairs({{"mothShots","Shots"},{"mothCatches","Confirmed catches"},{"mothShards","Shards earned"}})do
        local y=147+(i-1)*32
        position(label(inspector,item[2],10,nil,theme.muted),16,y,inspectorWidth-76,20)
        local value=label(inspector,tostring(animalControl[item[1]]or 0),12,Enum.Font.GothamBold,theme.ink)
        position(value,inspectorWidth-64,y,48,20);value.TextXAlignment=Enum.TextXAlignment.Right
        dock.animalFeedback[item[1]]=value
    end
    local caption=label(inspector,"Reachable moths take priority. Your regular activity resumes afterward.",10,nil,theme.muted)
    caption.TextWrapped=true;caption.TextYAlignment=Enum.TextYAlignment.Top
    position(caption,16,253,inspectorWidth-32,60)
end

openSoccerTools = function(minimize)
    if not zeroHAccess:Guard() then return end
    if not soccerControl or not soccerControl.active then soccerControl = scriptLaunchers[10770730129](soccerPreferences) end
    if not zeroHAccess:IsAllowed() then soccerControl.cleanup();soccerControl=nil;return end
    closeDialog()
    state.page = "Ragdoll Soccer"
    menu = nil
    screen:SetAttribute("SoccerLoaded", true)
    render(true)
    setVisible(true, true)
    return soccerControl
end
local function soccerPage(parent,width)
    pageDescription(parent,width,"Camera-independent aiming with real flight prediction.")
    if not soccerControl or not soccerControl.active then dock.unloadedPage(parent,width,"Ragdoll Soccer");return end
    local control=soccerControl
    local selected=dock.soccerSection or "Shooting"
    if(soccerPreferences.automatic or soccerPreferences.legitMode)and selected=="Trajectory"then selected="Shooting";dock.soccerSection=selected end
    local categories=(soccerPreferences.automatic or soccerPreferences.legitMode)and {"Shooting","Aerial","Dribbling","Defense","Keeper","Session"} or {"Shooting","Trajectory","Aerial","Dribbling","Defense","Keeper","Session"}
    local cols,categoryWidth,tabHeight=GuiInteraction.categories(width,#categories)
    local tabs=addRow(parent,"Soccer categories",tabHeight,2)
    for i,name in ipairs(categories) do
        local tab=button(tabs,"Soccer "..name,name,function()dock.soccerSection=name;render(true)end,false,true)
        local x=((i-1)%cols)*(categoryWidth+6);local y=math.floor((i-1)/cols)*46
        position(tab,x,y,categoryWidth,44)
        tab.TextColor3=selected==name and theme.accent or theme.muted
        if selected==name then position(frame(tab,"Selected category",theme.accent),0,42,categoryWidth,2)end
    end
    local sideBySide=width>=550
    local inspectorWidth=sideBySide and 184 or width
    local mainWidth=sideBySide and width-inspectorWidth-16 or width
    local workspaceRow=addRow(parent,"Soccer workspace",selected=="Shooting" and 520 or 450,3)
    local group=decorate(frame(workspaceRow,"Grouped game controls",theme.surface),16,theme.border)
    position(group,0,0,mainWidth,selected=="Shooting" and 516 or 400)
    local rowOffset=8
    local function row(name,description)
        local r=frame(group,name)
        position(r,16,rowOffset,mainWidth-32,82)
        rowOffset+=82
        position(label(r,name,13,Enum.Font.GothamBold),0,7,mainWidth-124,24)
        local summary=label(r,description,11,nil,theme.muted)
        position(summary,0,34,mainWidth-122,40)
        summary.TextWrapped=true
        position(frame(r,"Divider",theme.border),0,81,mainWidth-32,1)
        return r,summary
    end
    local function toggle(key,name,description)
        local r=row(name,description)
        position(button(r,"Soccer "..key,soccerPreferences[key] and "On" or "Off",function()
            if key=="legitMode"then control.setLegitMode(not soccerPreferences.legitMode)
            else soccerPreferences[key]=not soccerPreferences[key]end
            if key=="resumeOnTeleport"and teleportResume then teleportResume.sync()end
            render(false)
        end,soccerPreferences[key]),mainWidth-106,8,64,40)
    end
    local function number(key,name,description,low,high)
        local r=row(name,description)
        local box=decorate(make("TextBox",r,{Name="Soccer "..key,Text=tostring(soccerPreferences[key]),
            ClearTextOnFocus=false,BackgroundColor3=theme.deep,TextColor3=theme.accent,
            FontFace=Font.fromEnum(Enum.Font.GothamMedium),TextSize=12}),8,theme.border)
        position(box,mainWidth-116,10,76,32)
        box.FocusLost:Connect(function()
            soccerPreferences[key]=math.clamp(tonumber(box.Text) or soccerPreferences[key],low,high)
            box.Text=tostring(soccerPreferences[key])
        end)
    end
    local function curveSlider(key,name,description)
        local strength,strengthSummary=row(name,description)
        strengthSummary.Size=UDim2.fromOffset(mainWidth-124,40)
        strength.Size=UDim2.new(1,-32,0,122);strength:FindFirstChild("Divider").Position=UDim2.fromOffset(0,121);rowOffset+=40
        local box=decorate(make("TextBox",strength,{Name="Soccer "..key,Text="",ClearTextOnFocus=false,
            BackgroundColor3=theme.deep,TextColor3=theme.accent,Font=Enum.Font.GothamMedium,TextSize=13}),8,theme.border)
        position(box,mainWidth-108,8,68,32)
        local rail=decorate(frame(strength,key.." rail",theme.border),3)
        position(rail,7,91,mainWidth-54,4)
        local fill=decorate(frame(rail,"Fill",theme.accent),3)
        local knob=decorate(frame(rail,"Thumb",theme.ink),7)
        knob.Size=UDim2.fromOffset(14,14);knob.AnchorPoint=Vector2.new(.5,.5)
        local hit=make("TextButton",rail,{Name=key.." slider",Text="",BackgroundTransparency=1,
            Size=UDim2.new(1,20,0,24),Position=UDim2.fromOffset(-10,-10)})
        local function setStrength(value)
            if not finiteSetting(value)then value=soccerPreferences[key] end
            value=math.clamp(math.floor(value+.5),0,70);soccerPreferences[key]=value
            local ratio=value/70;fill.Size=UDim2.fromScale(ratio,1);knob.Position=UDim2.fromScale(ratio,.5);box.Text=tostring(value)
        end
        setStrength(soccerPreferences[key])
        box.FocusLost:Connect(function()setStrength(tonumber(box.Text))end)
        local dragging
        local function move(x)if rail.AbsoluteSize.X>0 then setStrength((x-rail.AbsolutePosition.X)/rail.AbsoluteSize.X*70)end end
        hit.InputBegan:Connect(function(input)
            if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=input;move(input.Position.X)end
        end)
        table.insert(toolPageConnections,UserInputService.InputChanged:Connect(function(input)
            if dragging and(input==dragging or dragging.UserInputType==Enum.UserInputType.MouseButton1
                and input.UserInputType==Enum.UserInputType.MouseMovement)then move(input.Position.X)end
        end))
        table.insert(toolPageConnections,UserInputService.InputEnded:Connect(function(input)
            if input==dragging or dragging and dragging.UserInputType==Enum.UserInputType.MouseButton1
                and input.UserInputType==Enum.UserInputType.MouseButton1 then dragging=nil end
        end))
    end
    if selected=="Shooting" then
        toggle("silentGoal","Best scoring shot","Q/E follows the game’s curve inversion setting. No key: smart curve. Instant power inside your range.")
        toggle("legitMode","Legit mode","Mouse-guided shot variety across your range. Favors curves and adapts the target height to keeper coverage.")
        if soccerPreferences.legitMode then curveSlider("legitCurveStrength","Preferred curve","Favor this bend strength; adapt the direction and reduce it when scoring needs it.")end
        toggle("showTrajectory","Shot trajectory","Validated live trajectory. Release follows the displayed target and bend.")
        toggle("showRange","Show shooting range","A pitch marker shows where instant full power and silent aim are active.")
        number("shotRange","Shooting range","Active distance from the opponent's goal, in studs.",20,300)
        toggle("autoTricks","Smart auto tricks","Attempt native bicycles, volleys and headers only with a safe contact and goal path.")
        if not soccerPreferences.legitMode then
        local mode=row("Shot settings",soccerPreferences.automatic and "Automatic: prefer high curves; use quicker or safer alternatives when needed." or "Manual: tune height, curve and range in Trajectory.")
        position(button(mode,"Soccer settings mode",soccerPreferences.automatic and "Automatic" or "Manual",function()
            soccerPreferences.automatic=not soccerPreferences.automatic;render(false)
        end),mainWidth-130,8,94,36)
        if not soccerPreferences.automatic then
        toggle("precision","Consistent contact","Reduce native spread on assisted shots.")
        toggle("preferCurve","Prefer curved shots","Use a curve when its predicted path is comparably safe.")
        toggle("avoidKeeper","Keeper-aware targets","Compare reachable targets against opponents.")
        end
        end
    elseif selected=="Trajectory" then
        toggle("autoCurve","Automatic curves","Compare straight, left and right curve trajectories.")
        number("curveStrength","Maximum curve","Spin limit for candidate trajectories.",0,70)
        number("targetHeight","Target height","Percentage of goal height to aim at.",25,85)
    elseif selected=="Aerial" then
        toggle("aerialCombos","Aerial combinations","Set the ball up, then choose Header or Volley. Nothing finishes until you choose.")
        local setup,setupSummary=row("Choose your setup","Use the existing self-lob or rainbow. Continue moving and positioning yourself normally.")
        setupSummary.Size=UDim2.fromOffset(mainWidth-48,40)
        for i,name in ipairs({"Lob","Rainbow"})do
            position(button(setup,"Aerial setup "..name,name,function()
                if control.trickExtras.manualAerial then control.trickExtras.cancel("Setup changed")end
                soccerPreferences.aerialSetup=name;render(false)
            end,soccerPreferences.aerialSetup==name),(i-1)*(mainWidth-24)/2,80,(mainWidth-40)/2,44)
        end
        setup.Size=UDim2.new(1,-32,0,126);setup:FindFirstChild("Divider").Position=UDim2.fromOffset(0,125);rowOffset+=44
        local start,startSummary=row("Start / cancel setup","Press this bind once to set up the ball; press it again to cancel the pending aerial finish.")
        local startBind=button(start,"Soccer aerial start bind",soccerPreferences.aerialStartKey,function()control.captureKey("aerialStart")end)
        position(startBind,mainWidth-116,8,76,36)
        dock.soccerSetupButtons={aerialStart={button=startBind,field="aerialStartKey"}}
        local launch=button(start,"Start aerial combination","Start / cancel",function()control.trickExtras.startAerial()end)
        position(launch,0,80,150,44)
        start.Size=UDim2.new(1,-32,0,126);start:FindFirstChild("Divider").Position=UDim2.fromOffset(0,125);rowOffset+=44
        local finish,finishSummary=row("Choose the airborne finish","Choose Header or Volley during the setup. Your separate bicycle shortcut stays available.")
        finishSummary.Size=UDim2.fromOffset(mainWidth-48,40)
        for i,entry in ipairs({{"Header","aerialHeader","aerialHeaderKey"},{"Volley","aerialVolley","aerialVolleyKey"}})do
            local x=(i-1)*(mainWidth-24)/2
            position(button(finish,"Aerial finish "..entry[1],entry[1],function()control.trickExtras.chooseAerial(entry[1])end),x,80,(mainWidth-40)/2,44)
            local bind=button(finish,"Soccer aerial bind "..entry[2],soccerPreferences[entry[3]],function()control.captureKey(entry[2])end,false,true)
            position(bind,x,119,(mainWidth-40)/2,28)
            dock.soccerSetupButtons[entry[2]]={button=bind,field=entry[3]}
        end
        finish.Size=UDim2.new(1,-32,0,158);finish:FindFirstChild("Divider").Position=UDim2.fromOffset(0,157);rowOffset+=76
        local curve,curveSummary=row("Shape the finish","Left and Right bend relative to the outgoing shot. The preset locks when you choose the finish.")
        curveSummary.Size=UDim2.fromOffset(mainWidth-48,40)
        for i,name in ipairs({"Auto","Left","Right","Straight"})do
            position(button(curve,"Aerial curve "..name,name,function()soccerPreferences.aerialCurveMode=name;render(false)end,
                soccerPreferences.aerialCurveMode==name),(i-1)*(mainWidth-24)/4,80,(mainWidth-56)/4,34)
        end
        curve.Size=UDim2.new(1,-32,0,126);curve:FindFirstChild("Divider").Position=UDim2.fromOffset(0,125);rowOffset+=44
        curveSlider("aerialCurveStrength","Curve strength","Auto uses this as its limit. Left and Right use the selected strength.")
        row("One chosen contact","Keeps your chosen finish and curve. If no matching goal path exists, it waits briefly and returns control.")
    elseif selected=="Dribbling" then
        toggle("autoDribble","Smart auto dribble","Evade approaching tackles into a clear lane. Let each move finish.")
        toggle("autoTricks","Smart auto tricks","Eligible bicycle first, then volley, then header. Also prioritizes airborne Shoot contacts.")
        toggle("tapHoldLob","Tap / hold self-lob","Tap your lob key for a quick pop; hold 0.28 seconds for the original high setup.")
        toggle("airRecovery","Air-turn recovery","Replan airborne turns; header chains keep their heading height.")
        toggle("chainHeaders","Header-first kick-ups","Prefer soft headers while airborne; use a foot touch when the ball is too low.")
        dock.soccerSetupButtons={}
        for _,entry in ipairs({{"lob","selfLobKey","Soft self-lob","High and slow, close enough to run underneath."},
            {"rainbow","rainbowKey","Rainbow flick","One native rainbow while moving with possession."},
            {"chain","chainSetupKey","Chain kick-ups","Press the bind again to stop midair. R cancels setups. Stops after the ball stays lost."},
            {"flick","flickKey","Directional flick","Hold A/D for a cut, S for a cutback, or W for a knock-on; then press this bind."},
            {"combo","comboKey","Rainbow to finish","One native rainbow, then the selected reachable finish. Press again to stop."},
            {"finish","finishKey","Cycle finish choice","Cycle Auto, Bicycle, Volley and Header for combos and auto tricks."}})do
            local r=row(entry[3],entry[4])
            local bind=button(r,"Soccer setup bind "..entry[1],soccerPreferences[entry[2]],function()control.captureKey(entry[1])end)
            position(bind,mainWidth-116,8,76,36)
            dock.soccerSetupButtons[entry[1]]={button=bind,field=entry[2]}
        end
        local bicycleRow=row("Silent self-bicycle","Quick loft into a rising bicycle; repeat binds keep it active. Use Stop here to cancel.")
        local bicycleBind=button(bicycleRow,"Soccer setup bind bicycle",soccerPreferences.bicycleKey,function()control.captureKey("bicycle")end)
        position(bicycleBind,mainWidth-116,6,76,32)
        dock.soccerSetupButtons.bicycle={button=bicycleBind,field="bicycleKey"}
        dock.soccerSetupBicycle=button(bicycleRow,"Run soccer setup bicycle","Bicycle",function()control.setup("bicycle")end)
        position(dock.soccerSetupBicycle,mainWidth-116,44,76,44)
        bicycleRow.Size=UDim2.new(1,-32,0,100);bicycleRow:FindFirstChild("Divider").Position=UDim2.fromOffset(0,99);rowOffset+=18
        local finishRow=row("Finish choice","Auto prioritizes bicycle, volley, then header. Your B setup stays dedicated to bicycle.")
        dock.soccerFinishChoice=button(finishRow,"Soccer finish choice",soccerPreferences.finishChoice,function()
            control.cycleFinish();render(false)
        end)
        position(dock.soccerFinishChoice,mainWidth-116,8,76,36)
        local style=row("Chain style","Mixed uses a rainbow in possession and light taps for a loose ball.")
        position(button(style,"Soccer chain style",soccerPreferences.chainSetupStyle,function()
            local choices={"Mixed","Lob","Rainbow"}
            soccerPreferences.chainSetupStyle=choices[(table.find(choices,soccerPreferences.chainSetupStyle)or 1)%#choices+1]
            render(false)
        end),mainWidth-116,8,76,36)
        local actions=row("Prepare the ball","Use a key above or start one setup here.")
        for i,entry in ipairs({{"lob","Lob"},{"rainbow","Rainbow"},{"chain","Chain"}})do
            local action=button(actions,"Run soccer setup "..entry[1],entry[2],function()control.setup(entry[1])end)
            position(action,8+(i-1)*(mainWidth-48)/3,78,(mainWidth-64)/3,32)
            if entry[1]=="chain"then dock.soccerSetupChain=action end
        end
        actions.Size=UDim2.new(1,-32,0,120)
        local divider=actions:FindFirstChild("Divider")
        if divider then divider.Position=UDim2.fromOffset(0,119)end
        rowOffset+=38
        row("Native skill combinations","Z/C: side chop. X: cutback; sprinting X: knock-on. XX: rainbow.")
    elseif selected=="Keeper" then
        toggle("autoKeeper","Smart auto goalkeeper","Cover shooting angles and time native saves. Only active as goalkeeper.")
        row("Manual control","Movement input takes over positioning. Automatic saves stay ready.")
    elseif selected=="Defense" then
        toggle("autoPoke","Smart auto poke","Challenge reachable opponent possession. Prefer a poke to a risky slide.")
        toggle("autoSlide","Smart slide tackle","Intercept aligned runs with a clear lane. Avoid tackles from behind.")
    else
        toggle("resumeOnTeleport","Resume after teleport","Keep the Hub and Soccer tools through lobby and ranked-server changes.")
        local resumeRow,resumeText=row("Teleport resume",teleportResume and teleportResume.status or "Preparing resume")
        local release=row("Release character controls","Stop current setups and keeper positioning. Shooting stays enabled.")
        position(button(release,"Soccer release controls","Release",function()
            control.releaseControls("Character assists released",true);render(false)
        end),mainWidth-116,8,76,36)
        toggle("cycleEnabled","Lobby shortcuts","Rejoin the same team as an outfield player or goalkeeper.")
        local r=row("Rejoin as normal player","Same team, outfield role. Click to bind; Escape cancels.")
        dock.soccerBindButton=button(r,"Soccer lobby bind",soccerPreferences.cycleKey,function()
            control.captureKey()
        end)
        position(dock.soccerBindButton,mainWidth-116,8,76,36)
        local goalieRow=row("Rejoin as goalkeeper","Keep the same team and request its goalkeeper slot.")
        dock.soccerGoalieBindButton=button(goalieRow,"Soccer goalie bind",soccerPreferences.goalieCycleKey,function()
            control.captureKey("goalie")
        end)
        position(dock.soccerGoalieBindButton,mainWidth-116,8,76,36)
        local goalieRun=row("Goalkeeper rejoin","The server must have a goalkeeper slot available.")
        position(button(goalieRun,"Run goalie cycle","Run",function()control.cycleLobby(true)end),mainWidth-116,8,76,36)
        local statusRow,statusText=row("Lobby cycle",control.cycleStatus)
        dock.soccerCycleStatus=statusText
        position(button(statusRow,"Run lobby cycle","Run",function()control.cycleLobby()end),mainWidth-116,8,76,36)
    end
    group.Size=UDim2.fromOffset(mainWidth,rowOffset+8)
    local feedback=decorate(frame(workspaceRow,"Shot inspector",theme.deep),16,theme.border)
    position(feedback,sideBySide and mainWidth+16 or 0,sideBySide and 0 or group.Size.Y.Offset+16,inspectorWidth,340)
    local liveFeedback=selected=="Defense" or selected=="Keeper" or selected=="Dribbling" or selected=="Aerial"
    position(label(feedback,liveFeedback and "Live feedback" or "Shot feedback",13,Enum.Font.GothamBold),16,18,inspectorWidth-32,24)
    position(label(feedback,liveFeedback and "LIVE DECISIONS" or "PREDICTED FLIGHT",9,Enum.Font.GothamBold,theme.accent),16,46,inspectorWidth-32,18)
    local feedbackText=selected=="Aerial" and control.trickExtras.aerialFeedback()or selected=="Defense" and control.defenseFeedback() or selected=="Dribbling" and control.selfSetup.feedback()or
        selected=="Keeper" and control.autoplay.feedback(selected) or control.feedback()
    dock.soccerFeedback=position(label(feedback,feedbackText,11,nil,theme.muted),16,84,inspectorWidth-32,220)
    dock.soccerFeedback.TextWrapped=true
    dock.soccerFeedback.TextYAlignment=Enum.TextYAlignment.Top
    workspaceRow.Size=UDim2.new(1,0,0,sideBySide and math.max(group.Size.Y.Offset,340) or group.Size.Y.Offset+356)
    local actions=addRow(parent,"Soccer actions",40,4)
    position(button(actions,"Unload Ragdoll Soccer","Unload",function()
        flushSettings();control.cleanup();soccerControl=nil;screen:SetAttribute("SoccerLoaded",false);render(false)
    end),0,0,110,36)
end
openBasketballTools = function(minimize)
    if not zeroHAccess:Guard() then return end
    assert(game.PlaceId == 134954408729617, "Join Basketball Duels to use these controls.")
    if not basketballControl or not basketballControl.active then
        basketballControl = scriptLaunchers[10773229738]()
        for key, value in pairs(basketballPreferences) do basketballControl[key] = value end
    end
    closeDialog()
    state.page = "Basketball Duels"
    if not zeroHAccess:IsAllowed() then basketballControl.cleanup();basketballControl=nil;return end
    menu = nil
    screen:SetAttribute("BasketballLoaded", true)
    open.Text = "Open Basketball Duels"
    open.Size = UDim2.fromOffset(190, 44)
    render(true)
    setVisible(true, true)
    return basketballControl
end

local function basketballPage(parent, width)
    pageDescription(parent, width, "Basketball Duels / Connected to your ZeroH workspace")
    if not basketballControl or not basketballControl.active then
        dock.unloadedPage(parent,width,"Basketball Duels")
        return
    end
    local control=basketballControl
    local order=3
    local cols,tabWidth,tabHeight=GuiInteraction.categories(width,4)
    local tabs=addRow(parent,"Basketball categories",tabHeight,2)
    for i,name in ipairs({"Shooting","Handling","Defense","Session"}) do
        local selected=dock.section==name
        local tab=button(tabs,"Basketball "..name,name,function() dock.section=name;render(true) end,false,true)
        local x=((i-1)%cols)*(tabWidth+6);local y=math.floor((i-1)/cols)*46
        position(tab,x,y,tabWidth,44)
        tab.TextColor3=selected and theme.accent or theme.muted
        tab.TextSize=12
        if selected then position(frame(tabs,"Active category underline",theme.accent),(i-1)*86,41,80,2) end
    end
    local sideBySide=width>=550 and control.showHUD
    local inspectorWidth=sideBySide and 184 or width
    local mainWidth=sideBySide and width-inspectorWidth-16 or width
    local workspaceRow=addRow(parent,"Basketball workspace",430,3)
    local group=decorate(frame(workspaceRow,"Grouped game controls",theme.surface),16,theme.border)
    group.Size=UDim2.fromOffset(mainWidth,0)
    group.AutomaticSize=Enum.AutomaticSize.Y
    pad(group,18)
    vertical(group,0)
    local fieldIndex=0
    local function tile(name,description,controlWidth)
        fieldIndex+=1
        local fieldWidth=mainWidth-36
        local card=addRow(group,name,78,fieldIndex)
        local heading=label(card,name,13,Enum.Font.GothamBold,theme.ink)
        position(heading,0,10,fieldWidth-controlWidth-8,24)
        local summary=label(card,description,11,nil,theme.muted)
        position(summary,0,37,fieldWidth-8,28)
        summary.TextWrapped=true
        position(frame(card,"Control divider",theme.border),0,76,fieldWidth,1)
        return card,fieldWidth
    end
    local function section() end
    local function toggle(key,name,description)
        local row,fieldWidth=tile(name,description,88)
        local width=fieldWidth
        local value=control[key]
        local switch=button(row,name.." toggle","",function()
            control[key]=not control[key];render(false)
        end,false,true)
        position(switch,width-64,6,44,44)
        switch:SetAttribute("ToggleState",value)
        local track=decorate(frame(switch,"Switch track",value and theme.accent or theme.border),12)
        position(track,3,10,38,24)
        local thumb=decorate(frame(track,"Thumb",value and theme.deep or theme.ink),9)
        position(thumb,value and 19 or 3,3,18,18)
    end
    local function slider(key,name,description,low,high,step,suffix)
        local row,fieldWidth=tile(name,description,90)
        local width=fieldWidth
        row.Size=UDim2.fromOffset(width,110)
        row:FindFirstChild("Control divider").Position=UDim2.fromOffset(0,108)
        local box=decorate(make("TextBox",row,{
            Name=key.." value",Text="",ClearTextOnFocus=false,
            BackgroundColor3=theme.deep,TextColor3=theme.accent,
            Font=Enum.Font.GothamMedium,TextSize=13,
        }),9,theme.border)
        position(box,width-68,8,68,30)
        local rail=decorate(frame(row,key.." rail",theme.border),3)
        position(rail,0,83,width,4)
        local fill=decorate(frame(rail,"Fill",theme.accent),3)
        local knob=decorate(frame(rail,"Thumb",theme.ink),7)
        knob.Size=UDim2.fromOffset(14,14);knob.AnchorPoint=Vector2.new(0.5,0.5)
        local hit=make("TextButton",rail,{Name=key.." slider",Text="",BackgroundTransparency=1,Size=UDim2.new(1,20,0,44),Position=UDim2.fromOffset(-10,-20)})
        local function set(value)
            value=math.clamp(math.floor((value-low)/step+0.5)*step+low,low,high)
            control[key]=value
            if key=="percentage" then control.usePercentage=value<100 end
            local ratio=(value-low)/(high-low)
            fill.Size=UDim2.fromScale(ratio,1);knob.Position=UDim2.fromScale(ratio,0.5)
            box.Text=(step<1 and string.format("%.2f",value) or tostring(value))..suffix
        end
        set(control[key])
        box.FocusLost:Connect(function() set(tonumber((box.Text:gsub("[^%d%.%-]",""))) or control[key]) end)
        local dragging
        local function move(x) if rail.AbsoluteSize.X>0 then set(low+(x-rail.AbsolutePosition.X)/rail.AbsoluteSize.X*(high-low)) end end
        hit.InputBegan:Connect(function(input)
            if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=input;move(input.Position.X) end
        end)
        table.insert(toolPageConnections,UserInputService.InputChanged:Connect(function(input)
            if dragging and (input==dragging or input.UserInputType==Enum.UserInputType.MouseMovement) then move(input.Position.X) end
        end))
        table.insert(toolPageConnections,UserInputService.InputEnded:Connect(function(input)
            if input==dragging or input.UserInputType==Enum.UserInputType.MouseButton1 then dragging=nil end
        end))
    end
    if dock.section=="Shooting" then
    section("SHOOTING")
    toggle("enabled","Auto Green","Hold shoot; release at the green target.")
        slider("percentage","Green Chance","Chance of assisting each shot.",0,100,1,"%")
    toggle("preserveFakes","Preserve Pump Fakes","Quick taps under 160 ms stay manual.")
    slider("timingOffset","Release Adjustment","Negative values release earlier.",-100,100,5," ms")
        end
    if dock.section=="Handling" then
    section("BALL HANDLING")
    toggle("autoDribble","Auto Dribble","Repeat crossovers; pause for shots and manual actions.")
    slider("dribbleInterval","Dribble Interval","Time between automatic crossovers.",0.35,1.5,0.05," s")
    end
    if dock.section=="Defense" then
    section("DEFENSE")
    toggle("autoBlock","Auto Block","Block nearby shot gathers.")
    toggle("autoSteal","Auto Steal","Attempt steals near the opposing ball handler.")
    slider("defenseRange","Defense Distance","Range for defensive assistance.",2,8,0.5," ft")
    slider("stealInterval","Steal Interval","Minimum time between steal attempts.",0.75,2,0.05," s")
    end
    if dock.section=="Session" then
    section("SESSION")
    toggle("jumpersOnly","Jump Shots Only","Keep layups and dunks under manual control.")
    toggle("showHUD","Shot Feedback","Show timing, contest and recent releases here.")
    end
    if control.showHUD then
        local row=decorate(frame(workspaceRow,"Shot feedback",theme.deep),16,theme.border)
        position(row,sideBySide and mainWidth+16 or 0,sideBySide and 0 or 440,inspectorWidth,350)
        position(label(row,"Shot feedback",13,Enum.Font.GothamBold),16,18,inspectorWidth-32,24)
        position(label(row,"LATEST SHOT",9,Enum.Font.GothamBold,theme.muted),16,44,inspectorWidth-32,18)
        dock.shotGrade=position(label(row,control.lastResult and tostring(control.lastResult.grade) or "Waiting",26,Enum.Font.GothamBold,theme.accent),16,82,inspectorWidth-32,40)
        for i=1,7 do
            local segment=decorate(frame(row,"Timing segment "..i,(i==4 or i==5) and theme.accent or theme.border),3)
            position(segment,16+(i-1)*((inspectorWidth-32)/7),151,(inspectorWidth-44)/7,(i==4 or i==5) and 20 or 12)
        end
        basketballFeedback=position(label(row,control.feedback(),11,nil,theme.muted),16,190,inspectorWidth-32,142)
        basketballFeedback.TextYAlignment=Enum.TextYAlignment.Top
        basketballFeedback.TextWrapped=true
        basketballFeedback.TextTruncate=Enum.TextTruncate.None
    end
    local function resizeGroup()
        if not workspaceRow.Parent then return end
        local groupHeight=group.AbsoluteSize.Y
        workspaceRow.Size=UDim2.new(1,0,0,math.max(groupHeight,control.showHUD and (sideBySide and 350 or groupHeight+366) or 0))
        local feedback=workspaceRow:FindFirstChild("Shot feedback")
        if feedback and not sideBySide then feedback.Position=UDim2.fromOffset(0,groupHeight+16) end
    end
    table.insert(toolPageConnections,group:GetPropertyChangedSignal("AbsoluteSize"):Connect(resizeGroup))
    task.defer(resizeGroup)
    local actionRow
    local actionIndex=0
    local function action(name,callback)
        if not actionRow then order+=1;actionRow=addRow(parent,"Basketball actions",40,order) end
        local captions={["Reset Session Stats"]="Reset stats",["Disable All Automation"]="Disable all",["Unload Basketball Duels"]="Unload"}
        local bw=math.min(126,math.floor((width-16)/3))
        position(button(actionRow,name,captions[name] or name,callback),actionIndex*(bw+8),0,bw,36)
        actionIndex+=1
    end
    action("Reset Session Stats",function() control.resetStats();render(false) end)
    action("Disable All Automation",function() control.disableAll();render(false) end)
    action("Unload Basketball Duels",function()
        flushSettings()
        control.cleanup();basketballControl=nil
        screen:SetAttribute("BasketballLoaded",false)
        open.Text="";open.Size=UDim2.fromOffset(56,56)
        render(false)
    end)
end

local feedbackElapsed=0
local basketballHeartbeat=RunService.Heartbeat:Connect(function(dt)
    feedbackElapsed+=dt
    if feedbackElapsed<0.2 then return end
    feedbackElapsed=0
    if render and isCurrent()and (screen:GetAttribute("GameToolsAvailable")==true)~=(dock.gameToolsPage()~=nil)then render(false)end
    if animalControl and animalControl.active then
        if dock.animalSummary and dock.animalSummary.Parent then dock.animalSummary.Text=animalControl.status end
        if dock.animalFeedback and dock.animalFeedback.status.Parent then
            dock.animalFeedback.status.Text=animalControl.mothStatus
            for _,key in ipairs({"mothShots","mothCatches","mothShards"})do
                dock.animalFeedback[key].Text=tostring(animalControl[key]or 0)
            end
        end
    end
    if soccerControl and soccerControl.active then
        if dock.soccerFeedback and dock.soccerFeedback.Parent then
            local section=dock.soccerSection
            dock.soccerFeedback.Text=section=="Aerial" and soccerControl.trickExtras.aerialFeedback()or section=="Defense" and soccerControl.defenseFeedback() or section=="Dribbling"and soccerControl.selfSetup.feedback()or
                section=="Keeper" and soccerControl.autoplay.feedback(section) or soccerControl.feedback()
        end
        if dock.soccerBindButton and dock.soccerBindButton.Parent then dock.soccerBindButton.Text=soccerControl.binding=="team" and "Press key..." or soccerPreferences.cycleKey end
        if dock.soccerGoalieBindButton and dock.soccerGoalieBindButton.Parent then dock.soccerGoalieBindButton.Text=soccerControl.binding=="goalie" and "Press key..." or soccerPreferences.goalieCycleKey end
        for kind,entry in pairs(dock.soccerSetupButtons or {})do
            if entry.button.Parent then entry.button.Text=soccerControl.binding==kind and "Press key..."or soccerPreferences[entry.field]end
        end
        if dock.soccerSetupChain and dock.soccerSetupChain.Parent then dock.soccerSetupChain.Text=soccerControl.selfSetup.chain and "Stop"or "Chain"end
        if dock.soccerSetupBicycle and dock.soccerSetupBicycle.Parent then dock.soccerSetupBicycle.Text=soccerControl.selfSetup.bicycle and "Stop"or "Bicycle"end
        if dock.soccerFinishChoice and dock.soccerFinishChoice.Parent then dock.soccerFinishChoice.Text=soccerPreferences.finishChoice end
        if dock.soccerCycleStatus and dock.soccerCycleStatus.Parent then dock.soccerCycleStatus.Text=soccerControl.cycleStatus end
    end
    if basketballControl and basketballControl.active and basketballFeedback and basketballFeedback.Parent and panel.Visible then
        basketballFeedback.Text=basketballControl.feedback()
        if dock.shotGrade and dock.shotGrade.Parent then dock.shotGrade.Text=basketballControl.lastResult and tostring(basketballControl.lastResult.grade) or "Waiting" end
    end
end)

local foodTools = { enabled = { equip = false, pull = false, throw = false }, message = "Ready", busy = false }
mergeSettings(foodTools.enabled, restoredSettings.food)
local foodToolsReturnPage = "Game library"
local foodPlaceId = 120219252362013

local function foodRemote(name, ...)
    if name ~= "Training_Stop" and not zeroHAccess:IsAllowed() then return false,"Validate your ZeroH key." end
	if game.PlaceId ~= foodPlaceId then return false, "Join Throw Food For Animals first" end
	local folder = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if not remote or not remote:IsA("RemoteFunction") then return false, name .. " unavailable" end
	local ok, result = pcall(remote.InvokeServer, remote, ...)
	if not ok then return false, tostring(result) end
	if result == false then return false, name .. " rejected" end
	return true, tostring(result)
end

function dock.stopFood()
    for key in pairs(foodTools.enabled) do foodTools.enabled[key]=false end
    foodRemote("Training_Stop")
end

local function foodPlot()
	local plots = workspace:FindFirstChild("Plots")
	if not plots then return nil end
	for _, plot in ipairs(plots:GetChildren()) do
		if plot:GetAttribute("OwnerUserId") == player.UserId then return plot end
	end
	return nil
end

local function foodBar()
	local plot = foodPlot()
	return plot and plot:FindFirstChild("PullUpStand", true)
end

local function goToFoodBar()
	local bar = foodBar()
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local part = bar and bar:FindFirstChild("Main", true)
	if not root or not part or not part:IsA("BasePart") then return false, "Bar or character unavailable" end
	root.CFrame = part.CFrame * CFrame.new(0, 0, -4)
	return true, "Moved to your pull-up bar"
end

local function foodAction(key)
	if key == "equip" then return foodRemote("Plot_EquipBest") end
	if key == "pull" then
		local ok, message = goToFoodBar()
		if not ok then return ok, message end
		return foodRemote("Training_Start")
	end
	if key == "throw" then return foodRemote("Throw_Start") end
	return false, "Unknown action"
end

local foodControls = {
	{ "Auto Equip Best", "equip", "Refresh your best animals every 10 seconds." },
	{ "Auto Pull-Ups", "pull", "Go to your bar and request training." },
	{ "Auto Throw Food", "throw", "Request a food throw every 5 seconds." },
}

openFoodMock = function()
    if not zeroHAccess:Guard() then return end
    dock.loadedCompanion={universe=game.GameId,page="Throw Food Tools"}
	closeDialog()
	foodToolsReturnPage = state.page
	state.page = "Throw Food Tools"
	menu = nil
	render(true)
end

local function foodToolsPage(parent, width)
	pageDescription(parent, width, "Controls for Throw Food For Animals. Server responses appear below.")
	local actions = addRow(parent, "Game actions", 44, 2)
	local back = button(actions, "Back from tools", "Back", function()
		foodTools.enabled.pull = false
		foodTools.enabled.throw = false
		foodRemote("Training_Stop")
		state.page = foodToolsReturnPage
		render(true)
	end)
	position(back, 0, 0, 68, 44)
	local stop = button(actions, "Stop training", "Stop training", function()
		foodTools.enabled.pull = false
		local ok, message = foodRemote("Training_Stop")
		foodTools.message = ok and "Training stop accepted" or message
		render(false)
	end)
	position(stop, 76, 0, math.max(130, width - 76), 44)

	local status = addRow(parent, "Live status", 114, 3)
	status.BackgroundColor3 = theme.surface
	status.BackgroundTransparency = 0
	decorate(status, 12, theme.border)
	local metrics = label(status, "", 13, Enum.Font.GothamMedium, theme.ink)
	metrics.TextWrapped = true
	metrics.TextYAlignment = Enum.TextYAlignment.Top
	position(metrics, 12, 9, width - 24, 96)
	local function refresh()
		local stats = player:FindFirstChild("leaderstats")
		local power = stats and stats:FindFirstChild("Throw Power")
		local plot = foodPlot()
		metrics.Text = string.format("Throw power: %s / Plot: %s\nBar: %s\n%s",
			power and tostring(power.Value) or "?", plot and plot.Name or "none",
			foodBar() and tostring(foodBar():GetAttribute("StandName") or "found") or "none",
			foodTools.message)
	end
	for index, control in ipairs(foodControls) do
		local name, key, description = table.unpack(control)
		local row, heading = preferenceRow(parent, width, index + 3, name, description, 58)
		heading.TextWrapped = true
		local toggle
		local function update()
			local enabled = foodTools.enabled[key]
			toggle.Text = enabled and "On" or "Off"
			toggle.BackgroundColor3 = enabled and theme.selected or theme.surface
			toggle.TextColor3 = enabled and theme.accent or theme.ink
		end
		toggle = button(row, name .. " toggle", "", function()
			if game.PlaceId ~= foodPlaceId then
				foodTools.message = "Join Throw Food For Animals first"
				refresh()
				return
			end
			foodTools.enabled[key] = not foodTools.enabled[key]
			if foodTools.enabled[key] then
				local ok, message = foodAction(key)
				foodTools.message = ok and (name .. " requested") or message
				if not ok then foodTools.enabled[key] = false end
			elseif key == "pull" then
				local ok, message = foodRemote("Training_Stop")
				foodTools.message = ok and "Training stopped" or message
			end
			update()
			refresh()
		end)
		position(toggle, width - 70, 9, 58, 44)
		update()
	end
	refresh()
	task.spawn(function()
		local tickCount = 0
		while isCurrent() and status:IsDescendantOf(content) and not open.Visible do
			task.wait(1)
			if not status:IsDescendantOf(content) then break end
			tickCount += 1
			if tickCount % 5 == 0 and foodTools.enabled.throw then
				local ok, message = foodAction("throw")
				foodTools.message = ok and "Throw requested" or message
				if not ok then foodTools.enabled.throw = false end
			end
			if tickCount % 10 == 0 and foodTools.enabled.equip then
				local ok, message = foodAction("equip")
				foodTools.message = ok and "Equip requested" or message
				if not ok then foodTools.enabled.equip = false end
			end
			if tickCount % 10 == 0 and foodTools.enabled.pull then
				local ok, message = foodAction("pull")
				foodTools.message = ok and "Training requested" or message
				if not ok then foodTools.enabled.pull = false end
			end
			refresh()
		end
	end)
end

local miningReturnPage = "Game library"
local miningInputs = { ore = "", threshold = "", balance = "", cost = "" }
mergeSettings(miningInputs, restoredSettings.mining)

openMiningTools = function()
    if not zeroHAccess:Guard() then return end
    dock.loadedCompanion={universe=game.GameId,page="Mining tools"}
	closeDialog()
	miningReturnPage = state.page
	state.page = "Mining tools"
	menu = nil
	render(true)
end

local function miningTools(parent, width)
	local links = addRow(parent, "Game actions", 44, 1)
	local back = button(links, "Back to games", "Back", function()
		state.page = miningReturnPage
		render(true)
	end)
	position(back, 0, 0, 68, 44)
	local gameLink = button(links, "Roblox game link", "Game link", function()
		dialog(miningProfile.name, "Copy the link and open it in your browser.", nil, { link = miningGameUrl })
	end)
	position(gameLink, 76, 0, width - 76, 44)

	local join = addRow(parent, "Join Eternal Mining Incremental", 44, 2)
	local inGame = currentProfile == miningProfile
	local joinButton = button(join, "Teleport to game", inGame and "Already in this game" or "Teleport to game", function()
		if not inGame then
			dialog(miningProfile.name, "Open the Roblox join prompt.", nil, { action = teleportAction(miningProfile) })
		end
	end, true)
	joinButton.Size = UDim2.fromScale(1, 1)
	joinButton.Interactable = not inGame
	joinButton.Selectable = not inGame

	local function numericInput(section, key, caption, y, update)
		position(label(section, caption, 12, Enum.Font.GothamMedium), 12, y, width - 24, 18)
		local input = decorate(make("TextBox", section, {
			Name = caption,
			Text = miningInputs[key],
			PlaceholderText = "Enter a number",
			PlaceholderColor3 = theme.muted,
			ClearTextOnFocus = false,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = theme.ink,
			Font = Enum.Font.GothamMedium,
			TextSize = 14,
			BackgroundColor3 = theme.deep,
		}), 8, theme.border)
		make("UIPadding", input, { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9) })
		position(input, 12, y + 20, width - 24, 36)
		input:GetPropertyChangedSignal("Text"):Connect(function()
			miningInputs[key] = input.Text
			update()
		end)
	end

	local function number(key, whole)
		local value = tonumber((miningInputs[key]:gsub(",", "")))
		if value and value >= 0 and value < math.huge and (not whole or value % 1 == 0) then
			return value
		end
	end

	local function section(name, order)
		local card = addRow(parent, name, 221, order)
		card.BackgroundColor3 = theme.surface
		card.BackgroundTransparency = 0
		decorate(card, 12, theme.border)
		position(label(card, name, 15, Enum.Font.GothamBold, theme.accent), 12, 8, width - 24, 26)
		local status = label(card, "", 13, nil, theme.muted)
		status.TextWrapped = true
		status.TextTruncate = Enum.TextTruncate.None
		position(status, 12, 167, width - 24, 44)
		return card, status
	end

	local tracker, reminder = section("Ore tracker and sell reminder", 3)
	local function updateReminder()
		local ore = number("ore", true)
		local threshold = number("threshold", true)
		local ready = ore and threshold and threshold > 0 and ore >= threshold
		reminder.TextColor3 = ready and theme.accent or theme.muted
		if not ore or not threshold or threshold <= 0 then
			reminder.Text = "Enter your ore total and a positive sell threshold (whole numbers)."
		elseif ready then
			reminder.Text = ("Time to sell. %.12g / %.12g ore."):format(ore, threshold)
		else
			reminder.Text = ("%.12g / %.12g ore. %.12g to go."):format(ore, threshold, threshold - ore)
		end
	end
	numericInput(tracker, "ore", "Ore held", 38, updateReminder)
	numericInput(tracker, "threshold", "Remind me at (ore)", 103, updateReminder)
	updateReminder()

	local calculator, result = section("Upgrade calculator", 4)
	local function updateCalculator()
		local balance = number("balance")
		local cost = number("cost")
		if not balance or not cost then
			result.Text = "Enter the balance and upgrade cost in the same currency."
		elseif balance >= cost then
			result.Text = ("Affordable. %.12g left after buying."):format(balance - cost)
		else
			result.Text = ("You need %.12g more."):format(cost - balance)
		end
	end
	numericInput(calculator, "balance", "Current balance", 38, updateCalculator)
	numericInput(calculator, "cost", "Upgrade cost", 103, updateCalculator)
	updateCalculator()
end

local function editor(parent, width)
	pageDescription(parent, width, "Write and save Luau drafts for this session.")
	local surface = addRow(parent, "Editor surface", 252, 2)
	surface.BackgroundColor3 = theme.deep
	surface.BackgroundTransparency = 0
	decorate(surface, 12, theme.border)
	local caption = label(surface, "Luau draft", 12, Enum.Font.GothamBold, theme.accent)
	position(caption, 12, 6, width - 24, 28)
	local lines = scroll(surface, "Draft scroll")
	position(lines, 7, 37, width - 14, 207)
	vertical(lines, 0)
	pad(lines, 6)

	local input = make("TextBox", lines, {
		Name = "Draft text",
		BackgroundTransparency = 1,
		Font = Enum.Font.Code,
		TextSize = 14,
		TextColor3 = theme.ink,
		PlaceholderText = "-- Write a Luau draft",
		PlaceholderColor3 = theme.muted,
		ClearTextOnFocus = false,
		MultiLine = true,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 194),
		Text = state.draft.text,
	})
	input:GetPropertyChangedSignal("Text"):Connect(function()
		state.draft.text = input.Text
	end)

	local commands = addRow(parent, "Draft actions", 44, 3)
	local statusRow = addRow(parent, "Draft status", 34, 4)
	local status = label(statusRow, state.draft.saved and "Draft snapshot saved; changes autosave." or "Draft changes save automatically.", 12, nil, theme.muted)
	status.TextWrapped = true
	status.TextTruncate = Enum.TextTruncate.None
	position(status, 0, 0, width, 34)
	local gap = 7
	local actionWidth = math.floor((width - gap * 2) / 3)
	local save = button(commands, "Save draft", "Save draft", function()
		state.draft.saved = input.Text
		status.Text = "Draft snapshot saved; changes autosave."
	end, true)
	local restore = button(commands, "Restore draft", "Restore", function()
		if state.draft.saved == nil then
			status.Text = "Save a draft before restoring."
			return
		end
		input.Text = state.draft.saved
		status.Text = "Saved draft restored."
	end)
	local selectText = button(commands, "Select draft text", "Select text", function()
		if input.Text == "" then
			status.Text = "Enter some text to select."
			return
		end
		input:CaptureFocus()
		input.CursorPosition = #input.Text + 1
		input.SelectionStart = 1
		status.Text = "Text selected. Use your device's Copy command."
	end)
	for index, control in ipairs({ save, restore, selectText }) do
		position(control, (actionWidth + gap) * (index - 1), 0, actionWidth, 44)
		control.TextSize = width < 255 and 11 or 13
	end
end

local function overview(parent, width, compact)
	featured(parent, width, compact)
	local browse = button(parent, "Browse games", "Browse games", function()
		state.page = "Game library"
		render(true)
	end, true)
	browse.Size = UDim2.fromOffset(132, 44)
	browse.LayoutOrder = 4
end

local function favorites(parent, width, columns)
	local results = addRow(parent, "Saved game profiles", 0, 1)
	results.AutomaticSize = Enum.AutomaticSize.Y
	cards(results, width, columns, true)
end

local function sunsetArtwork(parent)
	local art = decorate(frame(parent, "Sunset city", Color3.new(1, 1, 1)), 17, color("#945A84"))
	art.ClipsDescendants = true
	local sky = make("UIGradient", art, {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, color("#21183D")),
			ColorSequenceKeypoint.new(0.48, color("#633B75")),
			ColorSequenceKeypoint.new(0.78, color("#CD6F88")),
			ColorSequenceKeypoint.new(1, color("#EE9F86")),
		}),
		Rotation = 90,
	})
	sky.Name = "Sunset gradient"

	local function round(name, fillColor, x, y, diameter, opacity)
		local disc = decorate(frame(art, name, color(fillColor)), 999)
		disc.AnchorPoint = Vector2.new(0.5, 0.5)
		disc.Position = UDim2.fromScale(x, y)
		disc.Size = UDim2.new(diameter, 0, diameter, 0)
		disc.BackgroundTransparency = 1 - opacity
		make("UIAspectRatioConstraint", disc, { AspectRatio = 1 })
		return disc
	end

	round("Sun haze", "#FFD2AA", 0.73, 0.51, 0.49, 0.12)
	local sun = round("Sun", "#FFFFFF", 0.73, 0.51, 0.38, 1)
	gradient(sun, color("#FFDAA8"), color("#EE8F8B"), 90)
	for _, star in ipairs({ { 0.12, 0.34 }, { 0.39, 0.28 }, { 0.56, 0.35 }, { 0.82, 0.20 }, { 0.92, 0.32 } }) do
		local spark = frame(art, "Sky light", color("#FFE4D1"))
		spark.Position = UDim2.fromScale(star[1], star[2])
		spark.Size = UDim2.fromOffset(2, 2)
		spark.BackgroundTransparency = 0.38
	end

	local water = frame(art, "Waterfront", Color3.new(1, 1, 1))
	water.Position = UDim2.fromScale(0, 0.73)
	water.Size = UDim2.fromScale(1, 0.28)
	gradient(water, color("#442948"), color("#211B37"), 90)
	local horizon = frame(art, "Horizon", color("#FFAC95"))
	horizon.Position = UDim2.fromScale(0, 0.73)
	horizon.Size = UDim2.new(1, 0, 0, 1)
	horizon.BackgroundTransparency = 0.45

	for index, building in ipairs({
		{ 0.02, 0.07, 0.13 }, { 0.10, 0.10, 0.22 }, { 0.21, 0.07, 0.16 },
		{ 0.29, 0.11, 0.29 }, { 0.41, 0.06, 0.19 }, { 0.48, 0.12, 0.13 },
		{ 0.61, 0.08, 0.22 }, { 0.70, 0.10, 0.29 }, { 0.81, 0.07, 0.17 },
		{ 0.89, 0.09, 0.24 },
	}) do
		local x, width, height = unpack(building)
		local tower = frame(art, "Building " .. index, color(index % 2 == 0 and "#31213D" or "#422A4C"))
		tower.Position = UDim2.fromScale(x, 0.73 - height)
		tower.Size = UDim2.fromScale(width, height)
		if index % 2 == 0 then
			local cap = frame(tower, "Roof", tower.BackgroundColor3)
			cap.Position = UDim2.fromScale(0.22, -0.13)
			cap.Size = UDim2.fromScale(0.56, 0.15)
		end
		for floor = 1, 3 do
			local window = frame(tower, "Window", color("#E9A28A"))
			window.Position = UDim2.fromScale(0.24 + (floor % 2) * 0.31, floor * 0.21)
			window.Size = UDim2.new(0.22, 0, 0, 2)
			window.BackgroundTransparency = 0.38
		end
	end

	for index = 1, 5 do
		local reflection = frame(art, "Light reflection", color("#F69E94"))
		reflection.AnchorPoint = Vector2.new(0.5, 0)
		reflection.Position = UDim2.fromScale(0.73 + (index % 2) * 0.05, 0.75 + index * 0.032)
		reflection.Size = UDim2.new(0.22 - index * 0.025, 0, 0, 1)
		reflection.BackgroundTransparency = 0.55 + index * 0.07
	end

	local mark = decorate(label(art, "Z", 19, Enum.Font.GothamBold, color("#341C41")), 8)
	mark.BackgroundTransparency = 0
	mark.BackgroundColor3 = color("#FFD0B5")
	mark.TextXAlignment = Enum.TextXAlignment.Center
	position(mark, 18, 17, 33, 33)
	local heading = label(art, "Zeroh Scripts", 32, Enum.Font.GothamBold, color("#FFF0E7"))
	heading.Position = UDim2.fromOffset(18, 57)
	heading.Size = UDim2.new(1, -36, 0, 42)
    if state.themeName~="Vice Sunset" then
        sky.Color=ColorSequence.new(theme.deep,theme.selected)
        for _,object in ipairs(art:GetDescendants()) do
            if object:IsA("Frame") then
                object.BackgroundColor3=object.Name=="Sun" and theme.accent or theme.selected
            elseif object:IsA("UIGradient") then object.Color=ColorSequence.new(theme.deep,theme.selected)
            elseif object:IsA("UIStroke") then object.Color=theme.border
            elseif object:IsA("TextLabel") then object.TextColor3=theme.ink end
        end
        mark.BackgroundColor3=theme.accent;mark.TextColor3=theme.deep
        heading.TextColor3=theme.ink
    end
	return art, heading
end


function dock.startupSurface(parent)
    local logo=make("ImageLabel",parent,{Name="Startup ZH logo",Image=zeroHAccess:Logo(),BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit})
    local kicker=label(parent,"YOUR NEXT SESSION",10,Enum.Font.GothamBold,theme.accent)
    local name=label(parent,"ZEROH",38,Enum.Font.GothamBold,theme.ink)
    local status=label(parent,"Preparing your workspace",13,Enum.Font.GothamMedium,theme.muted)
    local percent=label(parent,"0%",11,Enum.Font.GothamMedium,theme.muted)
    for _,item in ipairs({kicker,name,status,percent}) do item.TextXAlignment=Enum.TextXAlignment.Center end
    local track=decorate(frame(parent,"Workspace loading track",theme.border),3)
    local progress=decorate(frame(track,"Workspace loading progress",theme.accent),3)
    progress.Size=UDim2.fromScale(0,1)
    local function arrange(width,height)
        local top=math.max(20,math.floor(height*.15))
        local barWidth=math.min(320,width-40)
        position(logo,width/2-70,top,140,95)
        position(kicker,0,top+112,width,20)
        position(name,0,top+150,width,48)
        position(status,0,top+218,width,26)
        position(track,(width-barWidth)/2,top+266,barWidth,4)
        position(percent,0,top+286,width,20)
    end
    return status,percent,progress,arrange
end
local function createStartup(parent,onEnter)
    dock.loading=true
    dock.renderReady=false
    dock.iconReady=false
    task.spawn(function()
        local ok=pcall(function()
            game:GetService("ContentProvider"):PreloadAsync({
                "rbxthumb://type=GameIcon&id="..tostring(game.GameId).."&w=150&h=150"
            })
        end)
        dock.iconReady=true
        if screen.Parent then screen:SetAttribute("LoadingIconResult",ok and "Loaded" or "Fallback") end
    end)
    panel.Visible=true
    local startup=make("Frame",parent,{Name="Startup",BackgroundTransparency=1,
        BorderSizePixel=0,Active=true,ZIndex=9})
    local status,percent,progress,arrange=dock.startupSurface(startup)
    local function fit()
        local w=panel.Size.X.Offset
        local h=panel.Size.Y.Offset
        if w<100 or h<150 then return end
        local sidebarWidth=dock.sidebarWidth or (w<620 and 108 or 148)
        startup.Position=UDim2.fromOffset(sidebarWidth+20,80)
        startup.Size=UDim2.fromOffset(w-sidebarWidth-40,h-100)
        arrange(startup.Size.X.Offset,startup.Size.Y.Offset)
    end
    dock.fitLoading=fit
    local started=os.clock()
    local minimumSeconds=1
    screen:SetAttribute("LoadingStarted",started)
    screen:SetAttribute("MinimumLoadingSeconds",minimumSeconds)
    screen:SetAttribute("LoadingState","Loading")
    screen:SetAttribute("LoadingPlacement","Inside Dock window")
    local pulse
    pulse=RunService.Heartbeat:Connect(function()
        if not isCurrent() or not startup.Parent then pulse:Disconnect();return end
        local elapsed=os.clock()-started
        local gameReady=game:IsLoaded()
        local complete=(gameReady and 1 or 0)+(dock.renderReady and 1 or 0)+(dock.iconReady and 1 or 0)
        local fraction=complete/3
        progress.Size=UDim2.fromScale(fraction,1)
        percent.Text=string.format("%02d%%",math.floor(fraction*100))
        status.Text=not gameReady and "Waiting for Roblox" or not dock.renderReady and "Building your workspace" or not dock.iconReady and "Loading your game icon" or "Your workspace is ready"
        screen:SetAttribute("LoadingElapsed",elapsed)
        if elapsed>=minimumSeconds and complete==3 then
            pulse:Disconnect()
            progress.Size=UDim2.fromScale(1,1)
            dock.loading=false;dock.fitLoading=nil
            screen:SetAttribute("LoadingState","Transition")
            onEnter()
        end
    end)
    fit()
    return startup,fit,function()
        if pulse then pulse:Disconnect() end
        dock.loading=false;dock.fitLoading=nil
    end
end

local previousWidth, previousHeight
local renderedPage
local pageTween
local visibilityVersion = 0
render = function(resetScroll)
    if not isCurrent() then return end
    local available=viewport.AbsoluteSize
    if available.X<250 or available.Y<220 then return end
    local layout=GuiInteraction.layout(available.X,available.Y)
    local width,height,compact,inset,headerHeight,sidebarWidth=layout.width,layout.height,layout.mobile,layout.inset,layout.header,layout.sidebar
    local oldScroll=content.CanvasPosition
    previousWidth,previousHeight=available.X,available.Y
    panel.Size=UDim2.fromOffset(width,height);placeWindow(windowOffset)
    appearance();dock.recolor();zeroHAccess:SetTheme(theme)
    compactNavigation=compact;drawerOpen=false;drawerShade.Visible=false
    sidebar.Visible=not compact;sidebarFill.Visible=true;navLine.Visible=true
    sidebar.BackgroundColor3=theme.sidebar
    local rounding=sidebar:FindFirstChildOfClass("UICorner")
    if rounding then rounding.CornerRadius=UDim.new(0,26) end
    drawerClose.Visible=compact;menuButton.Visible=compact
    position(menuButton,10,10,44,44);menuButton.ZIndex=6
    position(drawerClose,sidebarWidth-50,8,44,44)
    channel.Visible=false;toolsHeading.Visible=false
    browseHeading.Parent=sidebar;browseHeading.Text="WORKSPACE";browseHeading.Visible=true
    position(browseHeading,14,18,sidebarWidth-28,18)
    shortcut.Visible=true;shortcut.Text=UserInputService.TouchEnabled and "Drag the header. Tap ZH to toggle."or "Drag the header. Right Shift toggles.";shortcut.TextSize=10;shortcut.TextWrapped=true
    position(shortcut,14,height-headerHeight-58,sidebarWidth-28,40)
    position(header,0,0,width,headerHeight)
    position(brand,compact and 60 or 22,14,compact and 34 or 44,36);brand.Text="";brand.BackgroundTransparency=1
    position(brandTitle,compact and 102 or 76,14,compact and 86 or 130,20)
    if not dock.brandSubtitle then dock.brandSubtitle=label(dragHandle,"STUDIO WORKSPACE",9,Enum.Font.GothamMedium,theme.muted) end
    dock.brandSubtitle.Visible=not compact;dock.brandSubtitle.TextColor3=theme.muted;position(dock.brandSubtitle,compact and 102 or 76,36,compact and 86 or 140,14)
    brandTitle.TextSize=15;brandTitle.Visible=not compact or width>=330
    title.Visible=false
    position(dragHandle,0,0,layout.dragWidth,headerHeight)
    position(hide,width-54,10,44,44);hide.ZIndex=6
    position(dock.themeButton,compact and width-136 or width-198,12,compact and 72 or 126,40);dock.themeButton.ZIndex=6
    dock.themeButton.Text=compact and "Theme"or state.themeName
    fitLauncher();open.BackgroundColor3=theme.surface
    local launcherOutline=open:FindFirstChildOfClass("UIStroke");if launcherOutline then launcherOutline.Color=theme.accent;launcherOutline.Thickness=1.5 end
    position(headerLine,0,headerHeight,width,1)
    position(sidebar,0,headerHeight+1,sidebarWidth,height-headerHeight-1)
    position(navLine,sidebarWidth-1,0,1,height-headerHeight)
    position(navigation,8,54,sidebarWidth-16,height-headerHeight-120)
    navigation.ScrollBarThickness=2;navigation.ScrollBarImageColor3=theme.border
    navigation.ScrollingEnabled=true
    local loaded=dock.gameToolsPage()
    state.page=HubNavigation.page(state.page,loaded)
    local visibleTabs=0
    local active=not dock.loading and dock.activeTab() or nil
    for i,item in ipairs(navItems) do
        local b=buttons[item[1]]
        b.Visible=HubNavigation.visible(item[1],loaded)
        position(b,0,visibleTabs*48,sidebarWidth-16,42)
        if b.Visible then visibleTabs+=1 end
        local selected=item[1]==active
        local selection=b:FindFirstChild("Selection")
        selection.Visible=selected;selection.BackgroundColor3=theme.selected
        local accent=selection:FindFirstChild("Accent")
        if accent then accent.Visible=false end
        local caption=b:FindFirstChildOfClass("TextLabel")
        position(caption,36,0,sidebarWidth-54,42)
        caption.TextXAlignment=Enum.TextXAlignment.Left;caption.TextSize=compact and 10 or 12
        caption.TextColor3=selected and theme.accent or theme.muted
        local mark=b:FindFirstChild(item[2].." icon")
        position(mark,10,12,18,18)
        for _,segment in ipairs(mark:GetChildren()) do segment.BackgroundColor3=selected and theme.accent or theme.muted end
    end
    navigation.CanvasSize=UDim2.fromOffset(0,visibleTabs*48)
    screen:SetAttribute("GameToolsAvailable",loaded~=nil)
    dock.sidebarWidth=sidebarWidth
    local pagePosition=UDim2.fromOffset(layout.pageX,headerHeight+1)
    if pageTween then pageTween:Cancel() end
    pageMotion.Position=pagePosition
    pageMotion.Size=UDim2.fromOffset(width-layout.pageX,math.max(1,height-headerHeight-1))
    content.Size=UDim2.fromScale(1,1)
    content.Active=true;content.ScrollingEnabled=true;content.ScrollBarThickness=6
    local changing=renderedPage~=state.page
    local innerWidth=width-layout.pageX-inset*2-content.ScrollBarThickness
    local columns=innerWidth>=620 and 2 or 1
    for _,c in ipairs(toolPageConnections) do c:Disconnect() end
    table.clear(toolPageConnections);basketballFeedback=nil;dock.shotGrade=nil
    dock.animalSummary=nil;dock.animalFeedback=nil
    dock.soccerFeedback=nil;dock.soccerBindButton=nil;dock.soccerGoalieBindButton=nil;dock.soccerCycleStatus=nil
    dock.soccerSetupButtons=nil;dock.soccerSetupChain=nil;dock.soccerSetupBicycle=nil;dock.soccerFinishChoice=nil
    content:ClearAllChildren();pad(content,inset);vertical(content,compact and 10 or 10)
    dock.heading(content,innerWidth)
    if state.page=="Themes" then dock.themesPage(content,innerWidth)
    elseif state.page=="Game library" then library(content,innerWidth,columns)
    elseif state.page=="Overview" then overview(content,innerWidth,compact)
    elseif state.page=="Favorites" then favorites(content,innerWidth,columns)
    elseif state.page=="Anime Pixel Legends" then dock.aplPage(content,innerWidth)
    elseif state.page=="Snipe For Animals" then animalPage(content,innerWidth)
    elseif state.page=="Ragdoll Soccer" then soccerPage(content,innerWidth)
    elseif state.page=="Basketball Duels" then basketballPage(content,innerWidth)
    elseif state.page=="Universal scripts" then dock.universalSection(content,innerWidth,2)
    elseif state.page=="Mining tools" then miningTools(content,innerWidth)
    elseif state.page=="Throw Food Tools" then foodToolsPage(content,innerWidth)
    elseif state.page=="Editor" then editor(content,innerWidth)
    else settings(content,innerWidth) end
    content.CanvasPosition=resetScroll and Vector2.zero or oldScroll
    if changing then
        pageMotion.Position=pagePosition+UDim2.fromOffset(14,0)
        pageTween=tween(pageMotion,.24,{Position=pagePosition})
    end
    pageMotion.Visible=not dock.loading
    dock.themeButton.Interactable=not dock.loading
    for _,tab in pairs(buttons)do tab.Interactable=not dock.loading end
    if dock.fitLoading then dock.fitLoading() end
    renderedPage=state.page;screen:SetAttribute("CurrentPage",state.page)
    dock.renderReady=true
end

local startup, fitStartup, stopStartup
local resumeBasketball = false
setVisible = function(visible, keepPage)
	if not isCurrent() or startup then
		return
	end
	dragInput = nil
	if visible and not keepPage and not resumeBasketball and state.reopen ~= "Last page" then
		state.page = state.reopen
	end
	if visible then resumeBasketball=false else resumeBasketball=state.page~="Game library" and state.page~="Settings" end
	menu = nil
	setDrawer(false)
	closeDialog()
	screen:SetAttribute("Minimized", not visible)
	visibilityVersion += 1
	local version = visibilityVersion
	open.Visible = true
    if launcherDrag then launcherDrag.cancel()end
    if mainDrag then mainDrag.cancel()end
	if visible then
		panel.Visible = true
		hubScale.Scale = 0.96
		render(true)
		tween(hubScale, 0.42, { Scale = 1 })
	else
		tween(hubScale, 0.18, { Scale = 0.96 }).Completed:Once(function(playback)
			if playback == Enum.PlaybackState.Completed and isCurrent() and visibilityVersion == version then
				panel.Visible = false
			end
		end)
	end
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = visible and buttons[dock.activeTab()] or open
	end
end

local startupBackdrop = make("ScreenGui", playerGui, {
	Name = backdropName,
	Enabled = false,
	ResetOnSpawn = false,
	ScreenInsets = Enum.ScreenInsets.None,
	ClipToDeviceSafeArea = false,
	SafeAreaCompatibility = Enum.SafeAreaCompatibility.None,
	DisplayOrder = screen.DisplayOrder - 1,
})
local wash = frame(startupBackdrop, "Sunset backdrop", Color3.new(1, 1, 1))
wash.Size = UDim2.fromScale(1, 1)
wash.BackgroundTransparency = 0.28
gradient(wash, color("#382343"), color("#10192C"), 32)

startup, fitStartup, stopStartup = createStartup(panel, function()
	startup:Destroy()
	startup = nil
	tween(wash, 0.6, { BackgroundTransparency = 1 }).Completed:Once(function() startupBackdrop:Destroy() end)
	screen:SetAttribute("LoadingState", "Ready")
	setVisible(true)
end)

mainDrag=GuiInteraction.bind({target=panel,handle=dragHandle,input=UserInputService,
    enabled=function()return isCurrent()and panel.Visible and not overlay.Visible and not drawerOpen end,
    apply=function(pos)placeWindow(Vector2.new(pos.X.Offset,pos.Y.Offset))end})
local shortcutConnection = UserInputService.InputBegan:Connect(function(input, handled)
	if not isCurrent() or UserInputService:GetFocusedTextBox() then
		return
	end
	if input.KeyCode == Enum.KeyCode.RightShift then
		setVisible(not panel.Visible)
    elseif handled then
        return
	elseif input.KeyCode == Enum.KeyCode.Escape and overlay.Visible then
		closeDialog()
	elseif input.KeyCode == Enum.KeyCode.Escape and drawerOpen then
		setDrawer(false)
	end
end)

-- Poll only the small preference snapshot, never live instances, stats or hooks.
local function captureSettings()
	if basketballControl then
		for key in pairs(basketballPreferences) do
			local value = basketballControl[key]
			if type(value) == type(basketballPreferences[key]) then basketballPreferences[key] = value end
		end
	end
	return {
		version = 1, userId = player.UserId,
		hub = copySettings(state),
		window = { x = windowOffset.X, y = windowOffset.Y },
        launcher = { x=open.Position.X.Offset,y=open.Position.Y.Offset },
		basketball = copySettings(basketballPreferences),
        soccer = copySettings(soccerPreferences),
        animals = copySettings(animalPreferences),
        apl = copySettings(dock.aplPreferences),
        utilities = { antiIdle=dock.utilityService and dock.utilityService.AntiIdleEnabled()or false },
		food = copySettings(foodTools.enabled),
		mining = copySettings(miningInputs),
	}
end
local lastSavedSettings
local lastGoodSettingsText
if restoredSettings.version == 1 then
	local ok, text = pcall(settingsService.JSONEncode, settingsService, restoredSettings)
	if ok then lastGoodSettingsText = text end
end
local nextSettingsWrite = 0
local settingsWarningShown = false
flushSettings = function()
	local snapshot = captureSettings()
	settingsEnvironment[settingsCacheKey] = copySettings(snapshot)
	if not settingsCanWrite then return false end
	if equalSettings(snapshot, lastSavedSettings) then return true end
	local encoded, text = pcall(settingsService.JSONEncode, settingsService, snapshot)
	local ok, message = false, text
	if encoded then
		-- Preserve the previous successful save for recovery from a damaged file.
		if lastGoodSettingsText then pcall(writefile, settingsPath .. ".bak", lastGoodSettingsText) end
		ok, message = pcall(writefile, settingsPath, text)
	end
	if ok then
		lastSavedSettings = snapshot
		lastGoodSettingsText = text
		settingsStatus = "All settings saved automatically"
		nextSettingsWrite = os.clock() + 0.75
	else
		settingsStatus = "Saved for this session; file save failed (retrying)"
		nextSettingsWrite = os.clock() + 5
		if not settingsWarningShown then
			settingsWarningShown = true
			warn("ZeroH settings could not be written: " .. tostring(message))
		end
	end
	screen:SetAttribute("SettingsSaveStatus", settingsStatus)
	return ok
end
local settingsElapsed = 0
local settingsHeartbeat = RunService.Heartbeat:Connect(function(dt)
	settingsElapsed += dt
	if settingsElapsed < 0.25 then return end
	settingsElapsed = 0
	if not isCurrent() then return end
	-- Cache immediately; coalesce slider/typing changes into bounded disk writes.
	settingsEnvironment[settingsCacheKey] = captureSettings()
	if os.clock() >= nextSettingsWrite then flushSettings() end
end)
-- BEGIN ZEROH TELEPORT RESUME
local HubTeleportResume=(function()
-- Cached Hub resumption only; authentication always runs in the cached Hub.
local Resume={revision="ZeroH-resume-55",codePath="ZeroH-Hub-resume.luau",statePath="ZeroH-Hub-resume.json"}
function Resume.bootstrap()
    return string.format([==[
local env=type(getgenv)=="function"and getgenv()or _G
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
]==],Resume.statePath,Resume.codePath)
end
function Resume.new(deps)
    local api={ready=false,queued=false,status="Resume cache not prepared"}
    local stopped=false
    local function writeState(enabled)
        local state={revision=Resume.revision,enabled=enabled,soccer=deps.soccer(),bytes=api.bytes}
        deps.write(Resume.statePath,deps.encode(state))
    end
    function api.prepare(source)
        if stopped or type(source)~="string"or #source<1000 or type(deps.queue)~="function"
            or type(deps.compile(source))~="function"then
            api.status=type(deps.queue)=="function"and "Resume cache unavailable"or "Executor cannot queue teleports"
            return false
        end
        local ok=pcall(function()
            deps.write(Resume.codePath,source)
            assert(deps.read(Resume.codePath)==source,"cache readback failed")
            api.bytes=#source;writeState(deps.enabled())
        end)
        api.ready=ok;api.status=ok and "Ready for lobby / server teleports"or "Resume storage unavailable"
        return ok
    end
    function api.sync()
        if stopped or not api.ready then return false end
        local ok=pcall(writeState,deps.enabled())
        if not ok then api.status="Resume storage unavailable"end
        return ok
    end
    function api.teleport(state)
        if stopped then return false end
        if state=="Failed"then api.queued=false;api.status="Teleport failed; resume stays ready";return false end
        if state~="Started"and state~="RequestedFromServer"and state~="InProgress"then return false end
        if api.queued or not deps.enabled()or not api.ready then return false end
        if not api.sync()then return false end
        local ok=pcall(deps.queue,Resume.bootstrap())
        api.queued=ok;api.status=ok and "Queued for the next server"or "Executor could not queue the Hub"
        return ok
    end
    function api.cleanup()
        if stopped then return end
        if api.ready and not api.queued then pcall(writeState,false)end
        stopped=true
    end
    -- A cached body is never executed here. It is only used after a teleport
    -- by the queued bootstrap, which runs the complete normal Key Access flow.
    local ok,source,state=pcall(function()return deps.read(Resume.codePath),deps.decode(deps.read(Resume.statePath))end)
    if ok and type(source)=="string"and #source>1000 and type(state)=="table"
        and state.revision==Resume.revision and state.bytes==#source and type(deps.compile(source))=="function"then
        api.bytes=#source;api.ready=true;api.sync()
    end
    return api
end
return Resume
end)()
local queuedResume=type(queue_on_teleport)=="function"and queue_on_teleport
    or type(queueonteleport)=="function"and queueonteleport
    or type(syn)=="table"and syn.queue_on_teleport
teleportResume=HubTeleportResume.new({
    compile=loadstring,decode=function(text)return settingsService:JSONDecode(text)end,
    read=function(path)return readfile(path)end,
    write=function(path,text)return writefile(path,text)end,
    encode=function(value)return settingsService:JSONEncode(value)end,
    queue=queuedResume,
    enabled=function()return soccerPreferences.resumeOnTeleport end,
    soccer=function()return soccerControl~=nil and soccerControl.active end,
})
screen:SetAttribute("TeleportResumeStatus",teleportResume.status)
-- END ZEROH TELEPORT RESUME
local settingsTeleport = player.OnTeleport:Connect(function(state)
	flushSettings()
    teleportResume.teleport(state.Name)
    screen:SetAttribute("TeleportResumeStatus",teleportResume.status)
end)
screen:SetAttribute("SettingsSaveStatus", settingsStatus)

screen.Destroying:Connect(function()
    teleportResume.cleanup()
    dock.cleanup()
    flushSettings()
    if animalControl then animalControl.cleanup(); animalControl=nil end
    if dock.aplControl then dock.aplControl.cleanup();dock.aplControl=nil end
    settingsHeartbeat:Disconnect()
    settingsTeleport:Disconnect()
    basketballHeartbeat:Disconnect()
    for _,connection in ipairs(toolPageConnections) do connection:Disconnect() end
    if soccerControl then soccerControl.cleanup(); soccerControl=nil end
    if basketballControl then basketballControl.cleanup() end
	shortcutConnection:Disconnect()
    mainDrag.destroy();launcherDrag.destroy()
	stopStartup()
	if startupBackdrop.Parent then
		startupBackdrop:Destroy()
	end
end)
viewport:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	if not isCurrent() then
		return
	end
	if startup then
		fitStartup()
	end
	if viewport.AbsoluteSize.X ~= previousWidth or viewport.AbsoluteSize.Y ~= previousHeight then
		dragInput = nil
		closeDialog()
		render(false)
	end
end)
task.defer(fitStartup)
zeroHAccess:Attach(screen,panel,{apply=function(pos)placeWindow(Vector2.new(pos.X.Offset,pos.Y.Offset))end})
task.defer(render, true)

if currentOutsideCatalog then
	task.defer(function()
		local ok, place = pcall(function()
			return game:GetService("MarketplaceService"):GetProductInfoAsync(currentProfile.placeId, Enum.InfoType.Asset)
		end)
		if not ok or not isCurrent() or type(place.Name) ~= "string" or place.Name == "" then
			return
		end
		currentProfile.name = place.Name
		if (state.page == "Game library" or state.page == "Favorites") and not UserInputService:GetFocusedTextBox() then
			render(false)
		end
	end)
end

return {
    EnableTeleportResume = function(source)
        if not isCurrent()then return false end
        local ok=teleportResume.prepare(source)
        screen:SetAttribute("TeleportResumeStatus",teleportResume.status)
        return ok
    end,

    OpenAnimePixelLegends = function()
        task.spawn(function()
            while isCurrent() and screen:GetAttribute("LoadingState")~="Ready" do task.wait() end
            if isCurrent() then dock.openAPL() end
        end)
    end,
-- BEGIN APL API
    AnimePixelLegendsAction = function(action)
        if not zeroHAccess:Guard()then return false end
        local c=dock.aplControl
        if not c or not c.active then return false end
        if action=="team"then return c.applyTeam()
        elseif action=="gear"then return c.enqueue("Equip stronger gear",c.equipNext)
        elseif action=="claim"then return c.claimNow()
        elseif action=="recommend"then return c.refreshRecommendation(function()if isCurrent()then render(false)end end)
        elseif action=="scroll"then return c.enqueue("Upgrade with XP scroll",c.upgradeNext)end
        return false
    end,
    GetAnimePixelLegendsStatus = function()
        local c=dock.aplControl
        if not c or not c.active or not zeroHAccess:IsAllowed()then return {active=false}end
        return {active=true,compatibility=c.compatibility,automaticRewards=c.supportsRewards,xpAvailable=c.supportsXP,activity=c.activity,queue=#c.queue,claims=c.claims,recommendation=c.recommendation,stopReason=c.stopReason,gearChanges=c.gearChanges,lastResponse=c.lastResponse,stage=c.stage,difficulty=c.diff,preferences={farm=dock.aplPreferences.farm,autoTeam=dock.aplPreferences.autoTeam,autoGear=dock.aplPreferences.autoGear,rewards=dock.aplPreferences.rewards,stopAtStage=dock.aplPreferences.stopAtStage,goalStage=dock.aplPreferences.goalStage},status=c.status,errors=c.errors,calls=c.calls,wins=c.wins,losses=c.losses,spent=c.spent,scrollUsed=c.scrollUsed,salvageReserved=c.sold,stats=c.stats()}
    end,
    StartAnimePixelLegendsProgression = function()
        local c=dock.openAPL()
        if c then c.startProgress();flushSettings();return true end
        return false
    end,
    StopAnimePixelLegends = function()
        local c=dock.aplControl
        if c and c.active then c.stopAll();render(false);return true end
        return false
    end,
-- END APL API
    SetAntiIdle = function(enabled)
        if isCurrent() then dock.antiIdle(enabled);flushSettings() end
    end,
    OpenAnimals = function()
        task.spawn(function()
            while isCurrent() and screen:GetAttribute("LoadingState") ~= "Ready" do task.wait() end
            if isCurrent() then openAnimalTools(true) end
        end)
    end,
    OpenSoccer = function()
        task.spawn(function()
            while isCurrent() and screen:GetAttribute("LoadingState") ~= "Ready" do task.wait() end
            if isCurrent() then openSoccerTools(true) end
        end)
    end,
    OpenBasketball = function()
        task.spawn(function()
            while isCurrent() and screen:GetAttribute("LoadingState") ~= "Ready" do task.wait() end
            if isCurrent() then
                local ok,message=pcall(openBasketballTools,false)
                if not ok then dialog("Basketball Duels","Could not load controls.",tostring(message)) end
            end
        end)
    end,
}

]==========]
local api=assert(loadstring(body))()
if type(api)=="table"and type(api.EnableTeleportResume)=="function"then api.EnableTeleportResume(body)end
return api
