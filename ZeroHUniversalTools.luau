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
