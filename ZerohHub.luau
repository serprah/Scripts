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
local palette = {"#251A35","#2C223C","#514160","#FFF2F6","#C4B4D0","#FFB0C8"}
local choices = {
    Aurora={"#24233D","#242A40","#434C69","#F3F4FF","#B1BCD8","#C4B9FF"},
    Green={"#1A271E","#1D2B22","#3C5142","#EEF6ED","#B0C2B2","#BCEB94"},
    Black={"#101010","#161616","#333333","#F3F3F3","#B0B0B0","#E6E6E6"},
}
pcall(function()
    local settings = Http:JSONDecode(readfile("ZeroH-settings-"..tostring(Players.LocalPlayer.UserId)..".json"))
    local saved = settings.hub and settings.hub.themeName
    palette = choices[saved] or palette
end)
local colors = {}
for i,hex in ipairs(palette) do colors[i] = Color3.fromHex(hex) end
local function create(class,parent,props)
    local item=Instance.new(class)
    for name,value in pairs(props) do item[name]=value end
    item.Parent=parent
    return item
end
local function round(item,radius)
    create("UICorner",item,{CornerRadius=UDim.new(0,radius)})
end
local root=create("Frame",gui,{
    Name="ZeroH Key Screen",Size=UDim2.fromOffset(520,500),
    AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),
    BackgroundColor3=colors[1],BorderSizePixel=0,Active=true,ZIndex=50,
})
round(root,22)
root.ClipsDescendants=true
create("UIStroke",root,{Color=colors[3],Transparency=.15})
create("UIGradient",root,{
    Color=ColorSequence.new(colors[1]:Lerp(colors[2],.55),colors[1]),Rotation=105,
})
local scale=create("UIScale",root,{Scale=1})
local function fit()
    local size=root.Parent.AbsoluteSize
    scale.Scale=math.min(1,math.max(.4,(size.X-28)/520),math.max(.4,(size.Y-28)/500))
end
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
            Color=ColorSequence.new(colors[6]:Lerp(Color3.new(1,1,1),.2),colors[6]),Rotation=25,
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
function session:Attach(hub, panel)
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
local basketballPageConnections = {}
local animalControl
local soccerControl
local scriptLaunchers = {}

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
    local gameFire, gameAim, resolveAt = nil, nil, 0
    local ownedScope, ownedTraining = false, false
    local gui = Instance.new("ScreenGui")
    gui.Name = "ZeroHAnimalSniperOverlay"
    gui:SetAttribute("UiRole", "Always")
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 60
    gui.Parent = playerGui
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
    hud.Parent = gui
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
        if gameFire and gameAim then return true end
        if os.clock() < resolveAt then return false end
        resolveAt = os.clock() + 5
        if type(filtergc) ~= "function" then return false end
        local hunt = client:FindFirstChild("Hunt")
        for _, name in ipairs({"fire", "aim"}) do
            for _, fn in ipairs(filtergc("function", {Name = name}, false)) do
                local ok, environment = pcall(getfenv, fn)
                if ok and environment.script == hunt then
                    if name == "fire" then gameFire = fn else gameAim = fn end
                    break
                end
            end
        end
        return gameFire ~= nil and gameAim ~= nil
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
    local function snipe()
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
            task.wait(0.2)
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
        and state.facingDot>=.2 then return "poke","Reachable ball; prefer a poke" end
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
function Policy.dribble(state)
    if not state.ownsBall or not state.ready or state.busy or state.cooling then return nil,"Waiting for control" end
    if not state.threat or state.time>0.7 or state.miss>(state.maxMiss or 3.8)then return nil,"No approaching tackle" end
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
local SetupPolicy = (function()
local Policy={}
-- Match horizontal player travel without sacrificing the vertical setup lift.
function Policy.pop(horizontalSpeed,minSpeed,maxSpeed)
    local horizontal=horizontalSpeed>=.75 and math.min(horizontalSpeed,40)or 0
    local vertical=42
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
function Policy.chain(state)
    if state.interrupted then return "stop","Setup interrupted" end
    if state.finish then return "ready","Ready for a finish" end
    if state.expired or state.touches>=4 then return "stop","Setup limit reached; take control" end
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
    local BallView=require(client.BallView)
    local Dribble=require(client.DribbleClient)
    local Playback=require(client.SkillMoves.Playback)
    local Mannequin=require(client.MannequinClient)
    local api={status="Ready",busy=false,chain=false,touches=0,lobs=0,rainbows=0,holdUntil=0}
    local nextAt,nextTick=0,0
    local generation=0
    local actor,phase,started,expectedAt,flightBefore
    local contactFrom
    local planner,freePlanner,begin,plannerRoot
    local function flat(v)return Vector3.new(v.X,0,v.Z)end
    local function rootOf(c)return c and (c:FindFirstChild("Root")or c.PrimaryPart)end
    local function context()
        local c=player.Character;local r=rootOf(c);local b=BallView.getBall()
        local id=c and c:GetAttribute("DribbleId")
        local possession=b and type(id)=="number"and id~=0 and b:GetAttribute("Possessor")==id
        local owner=b and b:GetAttribute("Possessor")
        local _,_,event=BallView.freeSim()
        local ownFree=b and owner==0 and event and event.by==id
        return c,r,b,possession,ownFree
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
        begin=currentNative("begin",root)
    end
    local function clear(status)
        api.busy=false;phase=nil;api.status=status or "Ready"
    end
    function api.cancel(status)
        generation+=1;api.checking=false
        api.chain=false;api.holdUntil=os.clock()+2
        clear(status or "Setup stopped")
    end
    function api.blocksFinishes()return api.busy or api.chain or os.clock()<api.holdUntil end
    local function setupParameters(parameters,root,following)
        local velocity=flat(root.AssemblyLinearVelocity)
        local direction=flat(root.CFrame.LookVector)
        local horizontal=following and velocity.Magnitude or 11.6
        if velocity.Magnitude>=.75 then direction=velocity.Unit end
        if direction.Magnitude<.01 then direction=Vector3.new(0,0,-1)end
        direction=direction.Unit
        local minimum=Kick.Strike.speedFor(parameters.family,0,false)
        local maximum=Kick.Strike.speedFor(parameters.family,1,false)
        local pop=SetupPolicy.pop(horizontal,minimum,maximum)
        local result=table.clone(parameters)
        result.aim={kind="Loft",dir=direction,launch=pop.launch,loft=1}
        result.charge=pop.charge;result.pace=pop.pace;result.curve=0
        result.straight=true;result.exact=false;result.errorScale=0;result.maxLaunch=nil
        return result,pop
    end
    -- Native free contacts may re-plan; keep only the pending setup contact soft.
    -- Manual Shoot cancels this phase before normal scoring calls the solver.
    function api.solve(parameters)
        if phase~="contact"or not control.active or not access:IsAllowed()or not actor
            or player.Character~=actor or os.clock()-started>2 then return end
        local root=rootOf(actor)
        if not root or type(parameters)~="table"or not parameters.family or not parameters.aim
            or parameters.family.header or parameters.family.bicycle or parameters.family.dive
            or typeof(parameters.from)~="Vector3"or not contactFrom
            or flat(parameters.from-contactFrom).Magnitude>12 then return end
        local changed,pop=setupParameters(parameters,root,api.chain)
        local result=gameplay.solve(changed)
        result.spin=Vector3.zero
        api.lastLaunch={horizontal=pop.horizontal,vertical=pop.vertical,following=api.chain,
            direction=changed.aim.dir,family=parameters.family.name}
        return result
    end
    local function prepareLob(free)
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
        local now=workspace:GetServerTimeNow()
        local ctx
        if owns then
            local state=Dribble.kickState()
            if state then ctx=planner({intent="Lob",charge=0,view=view},state,now,.016)end
        elseif free then
            ctx=freePlanner({intent="Lob",charge=0,view=view,maxLead=.7,
                families={"VolleyPass","VolleyPush","Volley","SideVolley"}},now,.016)
        end
        if not ctx then return false,"No reachable lob contact yet"end
        if ctx.family.header or ctx.family.bicycle or ctx.family.dive then return false,"Wait for a foot contact"end
        local parameters={family=ctx.family,charge=0,foot=ctx.plan.leg,from=ctx.plan.ball,
            groundY=BallView.groundBallY(ctx.plan.ball),P=Kick.Flight.params(ball),rng=Random.new(42)}
        parameters=setupParameters(parameters,root,api.chain)
        ctx.aim=parameters.aim;ctx.charge=parameters.charge
        ctx.pick.straight=true;ctx.pick.exact=false;ctx.pick.errorScale=0;ctx.pick.maxLaunch=nil
        ctx.paceAs=parameters.pace<.999 and parameters.pace or false
        local result=gameplay.solve(parameters)
        result.spin=Vector3.zero
        local path=Kick.Flight.simulate(parameters.from,result.vel,result.spin,0,parameters.P,parameters.groundY,3)
        local peak=0;local dropTime,dropPosition
        for index=2,path.n do
            local height=path.pos[index].Y-(parameters.groundY-.84)
            peak=math.max(peak,height)
            if not dropTime and path.vel[index].Y<0 and height<=9.6 and height>=8 then
                dropTime=(index-1)*Kick.Flight.STEP;dropPosition=path.pos[index]
            end
        end
        if not dropTime or peak>31 or peak<9 then return false,"No controlled self-lob path"end
        local distance=flat(dropPosition-ctx.plan.ball).Magnitude
        local followDistance=flat(root.AssemblyLinearVelocity).Magnitude*dropTime
        if distance>(api.chain and math.max(25,followDistance+6)or 25)then return false,"The lob would travel too far"end
        if not control.active or not access:IsAllowed()or player.Character~=c then return false,"Setup cancelled"end
        api.prediction={height=peak,dropTime=dropTime,distance=distance,position=dropPosition,flightTime=path.landT or 2}
        actor=c;flightBefore=ball:GetAttribute("KickFlight");expectedAt=ctx.plan.t
        contactFrom=ctx.plan.ball
        started=os.clock();phase="contact";api.busy=true
        api.holdUntil=os.clock()+math.max(2.5,(ctx.plan.t-now)+api.prediction.flightTime+.5)
        api.status="Soft lob: preparing contact"
        begin(ctx)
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
            typing=Input:GetFocusedTextBox()~=nil,busy=busy,cooling=os.clock()<nextAt,
            possession=owns,ownFreeBall=(kind=="pop"or kind=="lob")and ownFree,rainbow=kind=="rainbow",
            speed=root and flat(root.AssemblyLinearVelocity).Magnitude or 0})
        if not allowed then return false,message end
        if kind=="rainbow"then
            local label=Playback.request({kind="Rainbow",dir="Up"},flat(root.AssemblyLinearVelocity).Magnitude)
            if not label then return false,"Rainbow is not ready; move with the ball"end
            actor=c;phase="rainbow";started=os.clock();api.busy=true
            api.holdUntil=os.clock()+3;api.status="Rainbow started";api.rainbows+=1
        else
            local ok,reason=prepareLob(kind=="pop"or ownFree)
            if not ok then return false,reason end
        end
        api.touches+=1;nextAt=os.clock()+1
        return true
    end
    function api.run(kind)
        if kind=="chain"and api.chain then api.cancel("Chain setup stopped");return true end
        if api.busy then api.status="Let the current setup finish";return false end
        generation+=1;local ticket=generation
        phase=nil;api.busy=true;api.checking=true
        local allowed=access:Guard()
        if ticket~=generation or not control.active then return false end
        if not allowed then api.checking=false;clear("Validate your ZeroH key");return false end
        local ok,message=identityCall(function()
            if kind=="chain"then
                local c,root,ball,owns,ownFree=context()
                if not c or c:GetAttribute("Role")~="Outfield"or (not owns and not ownFree)then
                    return false,"Get possession to begin a chain"
                end
                api.chain=true;api.touches=0;api.deadline=os.clock()+12;actor=c;api.status="Chain setup ready"
                api.holdUntil=os.clock()+12;return true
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
        if not ok then clear(message or "Setup unavailable")end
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
        if not api.busy and not api.chain then
            if phase=="airborne"and os.clock()>=api.holdUntil then clear("Ready")end
            return
        end
        local c,root,ball,owns,ownFree=context()
        if not control.active or not access:IsAllowed()or c~=actor or not root or not ball
            or c:GetAttribute("Role")~="Outfield"or not c:GetAttribute("Team")or control.cycling then
            api.cancel("Setup interrupted");return
        end
        if phase=="queued"then
            if os.clock()>api.requestUntil or (not owns and not ownFree)then
                clear("No reachable lob contact; get close to your ball")
            else
                local ok,reason=perform("lob")
                if not ok then api.status="Lob queued: "..(reason or "waiting for contact")end
            end
        elseif phase=="contact"then
            local flight=Kick.Flight.decode(ball:GetAttribute("KickFlight"))
            if ball:GetAttribute("KickFlight")~=flightBefore and flight and flight.by==c:GetAttribute("DribbleId")
                and flight.t>=expectedAt-.2 then
                api.lobs+=1;api.status="Soft lob up; run underneath and choose your finish"
                phase="airborne";api.busy=false;api.accepted=flight
            elseif os.clock()-started>2 then clear("The lob did not release; retry with possession")end
        elseif phase=="rainbow"then
            if os.clock()-started>.3 and not Playback.busy()then
                api.busy=false;phase="airborne";api.status="Rainbow finished; choose your contact"
            elseif os.clock()-started>3 then clear("Rainbow recovery complete")end
        end
        if not api.chain then return end
        local interrupted=not owns and not ownFree and ball:GetAttribute("Possessor")~=0
        local label
        if not api.busy and ownFree then label=finishReady(root,ball)end
        local style=preferences.chainSetupStyle or "Mixed"
        local rainbow=style=="Rainbow"or(style=="Mixed"and flat(root.AssemblyLinearVelocity).Magnitude>=10)
        local action,reason=SetupPolicy.chain({interrupted=interrupted,finish=label~=nil,
            expired=os.clock()>api.deadline,touches=api.touches,busy=api.busy or Playback.busy(),
            cooling=os.clock()<nextAt,possession=owns,ownFreeBall=ownFree,
            near=flat(ball.Position-root.Position).Magnitude<22,rainbow=rainbow})
        if action=="ready"then api.cancel("Ready for "..label.." - press Shoot");api.holdUntil=os.clock()+3
        elseif action=="stop"then api.cancel(reason)
        elseif action~="wait"then
            local ok,message=perform(action)
            if not ok then api.status=message or "Waiting for a reachable setup";nextAt=os.clock()+.3 end
        end
    end
    function api.tick()
        if api.checking then return end
        if os.clock()<nextTick then return end
        nextTick=os.clock()+.1
        local ok,message=identityCall(function()tick();return true end)
        if not ok then api.cancel(message)end
    end
    function api.feedback()
        local prediction=api.prediction
        local text=api.status.."\n\nChain  "..(api.chain and "On"or "Off").." / "..api.touches.." touches"
        if prediction then text..=string.format("\n\nLob height  %.1f studs\nReturn in  %.1f s\nForward  %.1f studs",prediction.height,prediction.dropTime,prediction.distance)end
        if control.autoplay then text..="\n\nDribble: "..control.autoplay.dribbleStatus end
        if preferences.autoTricks then text..="\nTricks: "..(control.trickStatus or "Waiting")end
        return text
    end
    function api.cleanup()generation+=1;api.checking=false;api.chain=false;api.busy=false;phase=nil;api.holdUntil=0 end
    return api
end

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
    local target,updated,appliedManager,appliedDirection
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
        local field=workspace:FindFirstChild("Field_Roblox")
        local lines=field and field:FindFirstChild("FieldLines")
        local ray=RaycastParams.new();ray.FilterType=Enum.RaycastFilterType.Exclude
        local excluded={player.Character}
        for _,other in ipairs(opponents)do table.insert(excluded,other.model)end
        local ball=BallView.getBall();if ball then table.insert(excluded,ball)end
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
            local t=motion.Magnitude>.1 and math.clamp(-relative:Dot(motion)/motion:Dot(motion),0,.7)or .7
            local miss=(relative+motion*t).Magnitude
            local anim=Mannequin.getAnimator(other.model)
            local bodyState=other.model:GetAttribute("BodyState")
            local sliding=bodyState=="Slide"or bodyState=="Sliding"or
                (anim and anim.body and anim.body.active and anim.body.mode=="Slide")
            local poking=anim and PokeLegs.active(anim)
            if poking then t=.14;miss=(relative+motion*t).Magnitude end
            local attacking=sliding or poking or (closing>4 and d<15)
            if not api.nearestOpponent or d<api.nearestOpponent.distance then
                api.nearestOpponent={distance=d,closing=closing,time=t,miss=miss}
            end
            local maxMiss=sliding and 3.8 or 6.5
            if attacking and d<(sliding and 18 or 16)and (closing>1 or poking)and miss<maxMiss
                and (not challenged[other.model]or os.clock()-challenged[other.model]>2)
                and (not bestTime or t<bestTime)then
                threat=other;bestTime=t;threat.miss=miss;threat.sliding=sliding;threat.maxMiss=maxMiss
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
            threat=true,time=bestTime,miss=threat.miss,maxMiss=threat.maxMiss,left=left,right=right,sliding=threat.sliding})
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
        if keeperFaults>=3 and preferences.autoKeeper then return end
        local identity=type(getthreadidentity)=="function"and getthreadidentity()or nil
        if identity and type(setthreadidentity)=="function"then setthreadidentity(2)end
        local ok,message=pcall(keeperStep)
        if identity and type(setthreadidentity)=="function"then setthreadidentity(identity)end
        if not ok then keeperFaults+=1;target=nil;control.lastAutomationError=tostring(message)
            api.keeperStatus="Keeper paused; toggle off and on to retry"end
    end
    local function releaseMovement()
        if appliedManager and appliedManager.Parent and appliedManager.MovingDirection==appliedDirection then
            appliedManager.MovingDirection=Vector3.zero
        end
        appliedManager,appliedDirection=nil,nil
    end
    Run:BindToRenderStep(renderName,Enum.RenderPriority.Input.Value+7,function()
        if not target or not preferences.autoKeeper or not control.active or os.clock()-(updated or 0)>.3
            or manualInput()or not access:IsAllowed()then releaseMovement();return end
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
        manager.MovingDirection=direction;manager.FacingDirection=Vector3.new(-side,0,0)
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
	local env = getgenv()
	if env.ZeroHRealSoccerControl then env.ZeroHRealSoccerControl.cleanup() end
	local control = { active = true, status = "Ready", candidates = 0, assisted = 0, cycleStatus = "Ready" }
	env.ZeroHRealSoccerControl = control
	local connections = {}
	local autoplay
	local selfSetup
	local pending, cached, workerBusy
	local aimedTargets={}
	local lastTeam, nextCycle = nil, 0
	local nextTrick,lastTrickFlight=0,nil
	local trickRoot,trickPlanner,trickBegin
	local capturingKey = false
	local npcRoots, nextNpcScan = {}, 0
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
	function control.fullCharge(intent)
	    if intent=="Shoot"and selfSetup and (selfSetup.chain or selfSetup.busy)then selfSetup.cancel("Manual shot: setup stopped")end
	    if not preferences.silentGoal or intent~="Shoot" or not zeroHAccess:IsAllowed()
	        or not control.inShootingRange or not control.inShootingRange() then return end
	    for _,state in pairs(debug.getupvalues(registry.releaseTarget)) do
	        if type(state)=="table" and state.intent=="Shoot" and type(state.since)=="number" then
	            state.since=os.clock()-Kick.Rules.Charge.FullTime-.01
	            control.fullPowerShots=(control.fullPowerShots or 0)+1
	            return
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
	    control.rangeState={distance=nearest,radius=radius,inside=inside}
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
	    local color=inside and Color3.fromRGB(130,230,185) or Color3.fromRGB(192,174,255)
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
	end
	local function opponents(goal)
	    local result = {}
	    local team = characterTeam()
	    for _, other in ipairs(Players:GetPlayers()) do
	        local model = other.Character
	        local root = model and (model:FindFirstChild("Root") or model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart)
	        if other ~= player and root and model:GetAttribute("Team") and model:GetAttribute("Team") ~= team then
	            table.insert(result, root)
	        end
	    end
	    if os.clock() >= nextNpcScan then
	        table.clear(npcRoots)
	        nextNpcScan=os.clock()+1
	        for _,model in ipairs(workspace:GetDescendants()) do
	            if model:IsA("Model") and (model.Name:lower():find("goalie") or model:GetAttribute("Goalkeeper")==true
	                or model:GetAttribute("AIKeeperAct")~=nil or model:GetAttribute("Role")=="Goalkeeper") then
	                local root=model:FindFirstChild("Root") or model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
	                if root then table.insert(npcRoots,root) end
	            end
	        end
	    end
	    for _,root in ipairs(npcRoots) do
	        if root.Parent and math.abs(root.Position.X-goal.x)<35 then table.insert(result,root) end
	    end
	    return result
	end
	local function targetAt(goal, side, height)
	    return Vector3.new(goal.x + goal.out * 1.2, goal.ground + height, goal.z + side * math.max(1, goal.halfWidth - 1.5))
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
	    local target = targetAt(goal, side, targetHeight(goal))
	    control.aimTarget = target
	    local previous=aimedTargets[#aimedTargets]
	    if previous and (previous.point-target).Magnitude<.05 then previous.at=os.clock()
	    else table.insert(aimedTargets,{point=target,at=os.clock()});if #aimedTargets>8 then table.remove(aimedTargets,1)end end
	    control.status = "Aiming at the opponent's goal"
	    return pointAim(from, target)
	end
	
	local function parametersFor(parameters, target, curve)
	    local copy = table.clone(parameters)
	    copy.aim = pointAim(parameters.from, target)
	    copy.curve = curve
	    copy.straight = true
	    if preferences.automatic or preferences.precision then copy.errorScale = 0 end
	    return copy
	end
	local function crossing(parameters, solution, goal)
	    local path = Kick.Flight.simulate(parameters.from, solution.vel, solution.spin, 0, parameters.P, parameters.groundY, 4)
	    local radius = ballRadius
	    local line = goal.x + goal.out * radius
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
	    if preferences.automatic or preferences.avoidKeeper then
	        for _, root in ipairs(opponents(goal)) do
	            local velocity=velocityOf(root)
	            local predicted = root.Position + velocity * math.min(crossingTime, .45)
	            local model=root.Parent
	            local keeper=model and (model:GetAttribute("Role")=="Goalkeeper"or model:GetAttribute("AIKeeperAct")~=nil
	                or model:GetAttribute("Goalkeeper")==true or model.Name:lower():find("goalie"))
	            if keeper and math.abs(root.Position.X-goal.x)<40 then
	                -- A moving/reaching keeper covers more than its current torso position.
	                local hands=Vector3.new(predicted.X,math.clamp(crossingPoint.Y,predicted.Y-2.8,predicted.Y+3.2),predicted.Z)
	                local reach=2+math.clamp((crossingTime-.18)*7,0,9)
	                keeperMargin=math.min(keeperMargin,(crossingPoint-hands).Magnitude-reach)
	            end
	            clearance = math.min(clearance, (crossingPoint - predicted).Magnitude)
	            for index=2,math.min(path.n,math.ceil(crossingTime/Kick.Flight.STEP)),6 do
	                local time=(index-1)*Kick.Flight.STEP
	                local body=root.Position+velocity*math.min(time,.45)
	                local point=path.pos[index]
	                local nearest=Vector3.new(body.X,math.clamp(point.Y,body.Y-2.2,body.Y+2.3),body.Z)
	                clearance=math.min(clearance,(point-nearest).Magnitude)
	                if tightEntry and keeper then
	                    local hands=Vector3.new(body.X,math.clamp(point.Y,body.Y-2.8,body.Y+3.2),body.Z)
	                    local reach=2+math.clamp((time-.18)*7,0,9)
	                    keeperMargin=math.min(keeperMargin,(point-hands).Magnitude-reach)
	                end
	            end
	        end
	        if clearance<ballRadius+1.25 then return nil end
	    end
	    return crossingPoint, crossingTime, clearance, path,keeperMargin,frameMargin
	end
	function control.evaluate(parameters, yieldBetween, quick)
	    local goal = goalFor(parameters.from)
	    if not goal or parameters.family.header or parameters.family.bicycle or parameters.family.dive then return nil end
	    local automatic=preferences.automatic
	    local tight=automatic and ShotGeometry.tight(goal,parameters.from)
	    local longRange=(Vector3.new(goal.x,parameters.from.Y,goal.z)-parameters.from).Magnitude>=75
	    local wideOffset=parameters.from.Z-goal.z
	    local wide=automatic and math.abs(wideOffset)>goal.halfWidth*.6
	    local farSide=wideOffset>0 and -1 or 1
	    local maximumCurve=math.min(70,Kick.Rules.Server.MaxSpin-5)
	    local strength=automatic and maximumCurve or math.clamp(preferences.curveStrength,0,maximumCurve)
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
	    local best, bestCurve
	    local candidates={}
	    for _, curve in ipairs(curves) do
	        for _,height in ipairs(heights) do
	        for _, side in ipairs(targets) do
	            if not control.active then return nil end
	            local target=targetAt(goal,side,math.clamp((goal.top-goal.ground)*height,2,goal.top-goal.ground-1.5))
	            local input = parametersFor(parameters, target, curve)
	            local ok, result = pcall(registry.solve, input)
	            if ok and result and result.vel.Magnitude > .1 then
	                local point, time, clearance, path,keeperMargin,frameMargin = crossing(input, result, goal)
	                control.candidates += 1
	                if point then
	                    local heightAtGoal=(point.Y-goal.ground)/(goal.top-goal.ground)
	                    local airborne=not path.landT or path.landT>=time-.025
	                    local rollingTime=path.rollAt and math.max(0,time-path.rollAt) or 0
	                    local score=automatic and math.min(clearance,10)*.35-time*4 or clearance-time*1.5-math.abs(curve)*.008
	                    if automatic and keeperMargin<20 then score+=math.clamp(keeperMargin,-6,12)*.45 end
	                    if automatic and longRange and keeperMargin<20 and curve==0 then score-=1.4 end
	                    if automatic and heightAtGoal>=.8 then score+=.6 end
	                    if tight then score+=math.min(frameMargin,1.25)*.35 end
	                    if automatic and longRange then
	                        score-=rollingTime*5+(airborne and 0 or .9)
	                        if airborne and heightAtGoal>=.65 then score+=.35 end
	                    end
	                    local bend=0
	                    if wide then
	                        local midIndex=math.clamp(math.floor(time*.5/Kick.Flight.STEP)+1,1,path.n)
	                        local sample=path.pos[midIndex]
	                        local fraction=math.clamp((sample.X-parameters.from.X)/(point.X-parameters.from.X),0,1)
	                        local chordZ=parameters.from.Z+(point.Z-parameters.from.Z)*fraction
	                        bend=(chordZ-sample.Z)*math.sign(wideOffset)
	                        -- Prefer the open far corner and arcs toward pitch space, mirrored on either flank.
	                        if math.sign(side)==farSide then score+=tight and .45 or 1.15 end
	                        score+=math.clamp(bend,-4,4)*(tight and .04 or .12)
	                    end
	                    local candidate = { target = target, curve = curve, point = point, time = time, clearance = clearance,
	                            score = score, path = path, from = parameters.from, family = parameters.family.name,
	                            charge = parameters.charge, created = os.clock(),
	                            height=heightAtGoal,requestedHeight=height,airborne=airborne,rollingTime=rollingTime,
	                            side=side,farCorner=math.sign(side)==farSide,bend=bend,keeperMargin=keeperMargin,
	                            tightAngle=tight,frameMargin=frameMargin }
	                    table.insert(candidates,candidate)
	                    if not best or score > best.score then best = candidate end
	                    if curve ~= 0 and (not bestCurve or score > bestCurve.score) then bestCurve = candidate end
	                end
	            end
	        end
	        if yieldBetween then task.wait() end
	        end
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
	local function matches(plan, parameters)
	    local goal=goalFor(parameters.from)
	    local tight=preferences.automatic and goal and ShotGeometry.tight(goal,parameters.from)or false
	    return plan and plan.family == parameters.family.name
	        and math.abs(plan.charge - parameters.charge) < .08
	        and (plan.from - parameters.from).Magnitude < 5
	        and os.clock() - plan.created < .5
	        and (plan.tightAngle or false)==tight
	end
	function control.solve(parameters)
	    if selfSetup then local setup=selfSetup.solve(parameters);if setup then return setup end end
	    control.solveCalls=(control.solveCalls or 0)+1
	    control.lastAimKind=type(parameters)=="table" and type(parameters.aim)=="table" and parameters.aim.kind or "Unknown"
	    if not preferences.silentGoal or not control.aimTarget or type(parameters) ~= "table"
	        or type(parameters.aim) ~= "table" or typeof(parameters.aim.point) ~= "Vector3"then return nil end
	    local recognized=false
	    for _,target in ipairs(aimedTargets)do
	        if os.clock()-target.at<4 and (parameters.aim.point-target.point).Magnitude<.05 then recognized=true;break end
	    end
	    if not recognized then return nil end
	    pending = table.clone(parameters)
	    local seeded=false
	    if not matches(cached,parameters) and (not control.lastSeed or os.clock()-control.lastSeed>.25) then
	        control.lastSeed=os.clock()
	        cached=control.evaluate(parameters,false,true)
	        seeded=true
	    end
	    if matches(cached, parameters) then
	        local goal = goalFor(parameters.from)
	        if not goal then return nil end
	        local input = parametersFor(parameters, cached.target, cached.curve)
	        local result = registry.solve(input)
	        local point = crossing(input, result, goal)
	        if point then
	            control.lastPlan = cached
	            control.assisted += 1
	            control.status = "Goal path selected"
	            return result
	        end
	    end
	    local fallback
	    if not seeded and (not control.lastFallback or os.clock()-control.lastFallback>.12)then
	        control.lastFallback=os.clock()
	        fallback=control.evaluate(parameters,false,true)
	    end
	    if fallback then
	        control.lastPlan=fallback
	        return registry.solve(parametersFor(parameters,fallback.target,fallback.curve))
	    end
	    return registry.solve(parametersFor(parameters, parameters.aim.point, 0))
	end
	
	local leaveRemote = MatchLink.route(Net:RemoteEvent("ReturnLobby"))
	local joinRemote = Net:RemoteEvent("LobbyChooseTeam")
	function control.cycleLobby(asKeeper)
	    if not control.active or control.cycling or os.clock() < nextCycle then return false end
	    if not zeroHAccess:Guard() then return false end
	    local team = characterTeam() or lastTeam
	    if not team then control.cycleStatus = "Join a team first"; return false end
	    if workspace:GetAttribute("ClubMatch") == true then
	        control.cycleStatus = "Team cycling is unavailable in club matches"; return false
	    end
	    local character = player.Character
	    local keeper = asKeeper==true
	    local requestedRole=keeper and "Goalkeeper" or "Outfield"
	    local available,message=autoplay.canRejoin(team,keeper)
	    if not available then control.cycleStatus=message;return false end
	    if selfSetup then selfSetup.cancel("Returned to lobby")end
	    control.cycling = true
	    nextCycle = os.clock() + 3
	    local ok = pcall(function()
	        if characterTeam() then
	            control.cycleStatus = "Returning to lobby"
	            leaveRemote:FireServer()
	            local deadline = os.clock() + 6
	            repeat task.wait(.05) until not control.active or not characterTeam() or os.clock() >= deadline
	            if not control.active or characterTeam() then
	                control.cycleStatus = "The server did not return you to the lobby"; return
	            end
	        end
	        if not control.active then return end
	        control.cycleStatus = "Rejoining " .. team
	        joinRemote:FireServer(team, keeper and "Keeper" or nil)
	        local deadline = os.clock() + 5
	        repeat task.wait(.05) until not control.active or
	            (characterTeam()==team and player.Character and player.Character:GetAttribute("Role")==requestedRole)
	            or os.clock() >= deadline
	        local roleAccepted=player.Character and player.Character:GetAttribute("Role")==requestedRole
	        control.cycleStatus = characterTeam()==team and roleAccepted and ("Rejoined "..team..(keeper and " as goalkeeper" or " as outfield player"))
	            or keeper and "Goalkeeper slot unavailable or join timed out" or "Team join was refused or timed out"
	    end)
	    control.cycling = false
	    if not ok then control.cycleStatus = "Lobby request failed" end
	    return characterTeam()==team and player.Character and player.Character:GetAttribute("Role")==requestedRole
	end
	local bindingFields={team="cycleKey",goalie="goalieCycleKey",lob="selfLobKey",rainbow="rainbowKey",chain="chainSetupKey"}
	function control.captureKey(kind)
	    capturingKey = bindingFields[kind]and kind or "team"
	    control.binding = capturingKey
	    control.cycleStatus = "Press a key. Escape cancels."
	end
	function control.handleInput(input, processed)
	    if not control.active or Input:GetFocusedTextBox() then return end
	    if capturingKey then
	        if input.KeyCode == Enum.KeyCode.Escape then capturingKey = false; control.binding = false; return end
	        if input.KeyCode ~= Enum.KeyCode.Unknown and not input.KeyCode.Name:find("Shift")
	            and not input.KeyCode.Name:find("Control") and not input.KeyCode.Name:find("Alt") then
	            local key=bindingFields[capturingKey]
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
	    if not processed then
	        if input.KeyCode.Name==preferences.selfLobKey then task.spawn(control.setup,"lob")
	        elseif input.KeyCode.Name==preferences.rainbowKey then task.spawn(control.setup,"rainbow")
	        elseif input.KeyCode.Name==preferences.chainSetupKey then task.spawn(control.setup,"chain")
	        elseif preferences.cycleEnabled then
	            if input.KeyCode.Name==preferences.cycleKey then task.spawn(control.cycleLobby)
	            elseif input.KeyCode.Name==preferences.goalieCycleKey then task.spawn(control.cycleLobby,true)end
	        end
	    end
	end
	table.insert(connections, Input.InputBegan:Connect(control.handleInput))
	local elapsed = 0
	local nextDefense=0
	local function flat(vector)
	    return Vector3.new(vector.X,0,vector.Z)
	end
	local function rootOf(model)
	    return model and (model:FindFirstChild("Root") or model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart)
	end
	local function currentNative(name,root)
	    for _,fn in ipairs(filtergc("function",{Name=name},false))do
	        local ok,environment=pcall(getfenv,fn)
	        if ok and environment.script==clientScript then
	            for _,value in pairs(debug.getupvalues(fn))do if value==root then return fn end end
	        end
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
	selfSetup=newSoccerSelfSetup(control,preferences,zeroHAccess,currentNative,{solve=registry.solve,finishReady=setupFinishReady})
	control.selfSetup=selfSetup
	function control.setup(kind)return selfSetup.run(kind)end
	function control.trickStep()
	    if not preferences.autoTricks then control.trickStatus="Off";return end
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
	    for _,state in pairs(debug.getupvalues(registry.releaseTarget))do
	        if type(state)=="table"and state.intent and (state.button or state.untilT)then return end
	    end
	    local flight=ball:GetAttribute("KickFlight")
	    if flight==lastTrickFlight then control.trickStatus="One finish attempt per ball";return end
	    if trickRoot~=root then
	        trickRoot=root;trickPlanner=currentNative("planFree",root);trickBegin=currentNative("begin",root)
	    end
	    if not trickPlanner or not trickBegin then control.trickStatus="Waiting for contact controls";return end
	    local now=workspace:GetServerTimeNow()
	    local context=trickPlanner({intent="Shoot",charge=1,maxLead=.8,
	        families={"Bicycle","SideVolley","Volley","DivingHeader","JumpHeader","RunningHeader","Header"}},now,.016)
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
	        or not (preferences.autoPoke or preferences.autoSlide) or Input:GetFocusedTextBox() or control.cycling then return end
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
	    local projected=position+flat(velocity)*PokeLegs.CONTACT
	    local pokeOffset=flat(projected-root.Position)
	    local facingDot=pokeOffset.Magnitude>.01 and pokeOffset.Unit:Dot(forward) or 1
	    local ground=root:FindFirstChild("GroundSensor")
	    local animator=Mannequin.getAnimator(character)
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
	        pokeEnabled=preferences.autoPoke,pokeReady=now>=pokeReady,pokeDistance=pokeOffset.Magnitude,
	        pokeRange=PokeLegs.MAX_REACH,facingDot=facingDot,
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
	table.insert(connections, Run.Heartbeat:Connect(function(dt)
	    autoplay.fastStep(dt)
	    elapsed += dt
	    if elapsed < .1 then return end
	    elapsed = 0
	    lastTeam = characterTeam() or lastTeam
	    control.updateRange()
	    selfSetup.tick()
	    autoplay.step()
	    if not control.cycling and zeroHAccess:IsAllowed()and not Input:GetFocusedTextBox()then
	        local previousIdentity=type(getthreadidentity)=="function"and getthreadidentity()or nil
	        if previousIdentity and type(setthreadidentity)=="function"then setthreadidentity(2)end
	        local ok,message=pcall(control.trickStep)
	        if previousIdentity and type(setthreadidentity)=="function"then setthreadidentity(previousIdentity)end
	        if not ok then control.trickStatus="Trick contact unavailable";control.lastTrickError=tostring(message);nextTrick=os.clock()+2 end
	    end
	    control.defenseStep()
	    if pending and not workerBusy then
	        local parameters = pending
	        pending = nil
	        workerBusy = true
	        task.spawn(function()
	            local ok, plan = pcall(control.evaluate, parameters, true)
	            if control.active then
	                if ok and plan then cached = plan
	                elseif ok then control.status="No safe predicted goal path"
	                else control.status="Trajectory calculation unavailable" end
	            end
	            workerBusy = false
	        end)
	    end
	end))
	function control.feedback()
	    local plan = control.lastPlan or cached
	    if not plan then return control.status .. "\n\nTap Shoot to plan its trajectory."..
	        (preferences.autoTricks and "\n\nTricks: "..(control.trickStatus or "Waiting")or "") end
	    return string.format("Curve  %+.0f / 70\n\nFlight  %.2f s - %s\n\nGoal height  %.0f%%\n\nClearance  %.1f studs\n\nCandidates  %d",
	        plan.curve, plan.time, plan.airborne and "airborne" or "bounce / roll",plan.height*100,plan.clearance, control.candidates)
	end
	function control.defenseFeedback()
	    return string.format("%s\n\nPokes started  %d\n\nSlides started  %d\n\nNative cooldowns and possession checks stay active.",
	        control.defenseStatus or "Waiting for an opening",control.pokes or 0,control.slides or 0)
	end
	function control.cleanup()
	    if not control.active then return end
	    control.active = false
	    destroyRange()
	    autoplay.cleanup()
	    selfSetup.cleanup()
	    pending, cached = nil, nil
	    if registry.handler == control then registry.handler = nil end
	    for _, connection in ipairs(connections) do connection:Disconnect() end
	    if env.ZeroHRealSoccerControl == control then env.ZeroHRealSoccerControl = nil end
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
	return Color3.fromHex(hex)
end

local dock = {
    palettes = {
        ["Vice Sunset"] = { panel="#251A35",deep="#161327",surface="#2C223C",border="#514160",ink="#FFF2F6",muted="#C4B4D0",accent="#FFB0C8",selected="#4D2D4C",sidebar="#21192F" },
        Aurora = { panel="#24233D",deep="#111525",surface="#242A40",border="#434C69",ink="#F3F4FF",muted="#B1BCD8",accent="#C4B9FF",selected="#39334F",sidebar="#181D31" },
        Green = { panel="#1A271E",deep="#0E1510",surface="#1D2B22",border="#3C5142",ink="#EEF6ED",muted="#B0C2B2",accent="#BCEB94",selected="#2D4026",sidebar="#17201A" },
        Black = { panel="#101010",deep="#050505",surface="#161616",border="#333333",ink="#F3F3F3",muted="#B0B0B0",accent="#E6E6E6",selected="#292929",sidebar="#101010" },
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
local allowedPages = {
	["Game library"] = true, ["Universal scripts"] = true, Overview = true, Favorites = true, Universal = true,
	["Basketball Duels"] = true, ["Throw Food Tools"] = true, ["Mining tools"] = true,
	Editor = true, Settings = true, ["Session tools"] = true, ["Ragdoll Soccer"] = true, ["Snipe For Animals"] = true,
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
    autoTrain = false, autoBoost = false, autoSnipe = false,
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
    silentGoal=false, automatic=true, precision=true, autoCurve=true, avoidKeeper=true, preferCurve=true,
    shotRange=220, curveStrength=35, targetHeight=72, cycleEnabled=true, cycleKey="F6", goalieCycleKey="F7",
    selfLobKey="F8",rainbowKey="F9",chainSetupKey="F10",chainSetupStyle="Mixed",
    autoPoke=false, autoSlide=false, showRange=true, autoKeeper=false, autoDribble=false, autoTricks=false,
}
mergeSettings(soccerPreferences, restoredSettings.soccer)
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
for _,field in ipairs({"selfLobKey","rainbowKey","chainSetupKey"})do
    local ok,key=pcall(function()return Enum.KeyCode[soccerPreferences[field]]end)
    if not ok or not key or key==Enum.KeyCode.Unknown or setupUsedKeys[soccerPreferences[field]]then
        for _,fallback in ipairs({"F8","F9","F10","F11","F12","F5","F4"})do
            if not setupUsedKeys[fallback]then soccerPreferences[field]=fallback;break end
        end
    end
    setupUsedKeys[soccerPreferences[field]]=true
end
if not table.find({"Mixed","Lob","Rainbow"},soccerPreferences.chainSetupStyle)then soccerPreferences.chainSetupStyle="Mixed"end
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
        FontFace=Font.fromEnum(Enum.Font.GothamMedium),TextSize=12,
        TextTruncate=Enum.TextTruncate.AtEnd,AutoButtonColor=false,
        BackgroundColor3=selected and theme.accent or theme.surface,BorderSizePixel=0,
    }),12,not quiet and not binary and theme.border or nil)
    control.Activated:Connect(function(...)
        if zeroHAccess:IsAllowed() then task.spawn(callback,...) end
    end)
    local rest=(quiet or binary) and 1 or 0
    control.BackgroundTransparency=rest
    if binary then
        control:SetAttribute("ToggleState",text=="On")
        local track=decorate(frame(control,"Switch track",text=="On" and theme.accent or theme.border),12)
        track.Size=UDim2.fromOffset(38,24);track.AnchorPoint=Vector2.new(.5,.5);track.Position=UDim2.fromScale(.5,.5)
        local thumb=decorate(frame(track,"Thumb",text=="On" and theme.deep or theme.ink),9)
        thumb.Size=UDim2.fromOffset(18,18);thumb.Position=UDim2.fromOffset(text=="On" and 19 or 3,3)
    end
    if name:match("^Reset") or name:match("^Disable") or name:match("^Unload") then
        make("UISizeConstraint",control,{MaxSize=Vector2.new(200,48)})
    end
    control.MouseEnter:Connect(function()
        if not binary then
            tween(control,.14,{BackgroundTransparency=quiet and .7 or 0,
                BackgroundColor3=(selected and theme.accent or theme.surface):Lerp(theme.ink,.05)})
        end
    end)
    control.MouseLeave:Connect(function()
        if not binary then tween(control,.18,{BackgroundTransparency=rest,BackgroundColor3=selected and theme.accent or theme.surface}) end
    end)
    return control
end

local function position(object, x, y, width, height)
	object.Position = UDim2.fromOffset(x, y)
	object.Size = UDim2.fromOffset(width, height)
	return object
end

local iconPaths = {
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
    if preserveHub and dock.resetUtilities then dock.resetUtilities()
    elseif dock.cleanup then dock.cleanup() end
    flushSettings()
    if animalControl then animalControl.cleanup(); animalControl=nil end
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
local dragInput, dragStart, dragOrigin
local function placeWindow(offset)
	local available = viewport.AbsoluteSize
	local edge = 6
	local limitX = math.max(0, (available.X - panel.Size.X.Offset) * 0.5 - edge)
	local limitY = math.max(0, (available.Y - panel.Size.Y.Offset) * 0.5 - edge)
	windowOffset = Vector2.new(math.clamp(offset.X, -limitX, limitX), math.clamp(offset.Y, -limitY, limitY))
	panel.Position = UDim2.new(0.5, windowOffset.X, 0.5, windowOffset.Y)
end

local header = frame(panel, "Header")
header.ZIndex = 2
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
sidebarFill.Position = UDim2.fromOffset(20, 0)
sidebarFill.Size = UDim2.new(1, -20, 1, 0)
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
local open = button(viewport, "Open hub", "Open Zeroh Hub", function()
	setVisible(true)
end, true)
open.AnchorPoint = Vector2.new(1, 0)
open.Position = UDim2.new(1, -12, 0, 10)
open.Size = UDim2.fromOffset(138, 44)
open.Visible = false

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
    { "Startup", "sliders", "Startup" },
    { "Universal scripts", "key", "Universal" },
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
            if currentProfile and dock.canLaunch(currentProfile) then
                dock.navigate(currentProfile.universeId==10776692342 and "Snipe For Animals" or
                    currentProfile.universeId==10770730129 and "Ragdoll Soccer" or
                    currentProfile.universeId==10773229738 and "Basketball Duels" or
                    currentProfile==miningProfile and "Mining tools" or "Throw Food For Animals")
            else dialog("Game tools", "This experience does not have a bundled game script yet.") end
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
brand.Parent=header
brandTitle.Parent=header
brandTitle.Text="ZEROH"
brandTitle.Font=Enum.Font.GothamBold
make("ImageLabel",brand,{Name="ZH logo",Image=zeroHAccess:Logo(),Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit})
dock.themeButton=button(header,"Choose theme",state.themeName,function() dock.openThemes() end)
dock.themeButton.TextSize=11

function dock.navigate(page)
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
    local entries={}
    for _,name in ipairs({"Vice Sunset","Aurora","Green","Black"}) do
        table.insert(entries,{name=name,action=function()
            state.themeName=name
            for key,hex in pairs(dock.palettes[name]) do theme[key]=color(hex) end
            closeDialog();render(false);flushSettings()
        end})
    end
    dock.sheet("Choose your theme",entries)
end
function dock.openMore()
    dock.sheet("More in ZeroH",{
        {name="Settings",action=function() dock.navigate("Settings") end},
        {name="Favorites",action=function() dock.navigate("Favorites") end},
        {name="Overview",action=function() dock.navigate("Overview") end},
        {name="Draft editor",action=function() dock.navigate("Editor") end},
        {name="Session tools",action=function() dock.navigate("Session tools") end},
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
    if profile.universeId==10776692342 then return openAnimalTools(minimize) end
    if profile.universeId==10770730129 then return openSoccerTools(minimize) end
    if profile.universeId==10773229738 then return openBasketballTools(minimize) end
    if profile.id=="10766972131" then openFoodMock()
    elseif profile==miningProfile then openMiningTools()
    else error("No bundled launcher for this experience") end
    setVisible(true,true)
end
function dock.activeTab()
    if state.page=="Startup" then return "Startup" end
    if state.page=="Game library" or state.page=="Favorites" or state.page=="Overview" then return "Game library" end
    if state.page=="Universal scripts" or state.page=="Universal" or state.page=="Session tools" then return "Universal scripts" end
    if state.page=="Settings" or state.page=="Editor" then return "More" end
    return "Game controls"
end
function dock.heading(parent,width)
    local row=addRow(parent,"Dock page heading",44,0)
    local kicker=label(row,state.page=="Game library" and "YOUR NEXT SESSION" or "GAME CONTROLS",10,Enum.Font.GothamBold,theme.accent)
    position(kicker,0,0,width,16)
    local text=label(row,state.page=="Game library" and "Library" or state.page,width<450 and 23 or 28,Enum.Font.GothamBold)
    position(text,0,16,width,30)
end
function dock.recolor()
    panel.BackgroundColor3=Color3.new(1,1,1)
    local sky=panel:FindFirstChildOfClass("UIGradient")
    if sky then sky.Color=ColorSequence.new(theme.panel,theme.deep);sky.Rotation=35 end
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
    dock.themeButton.BackgroundColor3=theme.surface
    dock.themeButton.TextColor3=theme.ink
    local ts=dock.themeButton:FindFirstChildOfClass("UIStroke")
    if ts then ts.Color=theme.border end
    content.ScrollBarImageColor3=theme.accent
    screen:SetAttribute("Layout","Studio")
    screen:SetAttribute("Theme",state.themeName)
end

dock.scriptEntries={
    {id="infinite-yield",name="Infinite Yield",description="Command console from the official EdgeIY project.",kind="Community / v6.5",icon="editor"},
    {id="movement",name="ZeroH Movement Tools",description="Walk speed, jump power and infinite jump controls.",kind="Built in",icon="sliders"},
    {id="anti-idle",name="ZeroH Anti-idle",description="Toggle idle prevention for this session.",kind="Built in",icon="key"},
    {id="session",name="ZeroH Session Tools",description="Camera FOV, place link, rejoin and respawn.",kind="Built in",icon="settings"},
}
function dock.humanoid()
    return player.Character and player.Character:FindFirstChildOfClass("Humanoid")
end
function dock.applyMovement(key,value)
    local h=dock.humanoid()
    assert(h,"Wait for your character to spawn.")
    dock.originalHumanoids=dock.originalHumanoids or {}
    if not dock.originalHumanoids[h] then
        dock.originalHumanoids[h]={walk=h.WalkSpeed,jump=h.JumpPower,height=h.JumpHeight}
    end
    if key=="walkSpeed" then h.WalkSpeed=value
    elseif h.UseJumpPower then h.JumpPower=value
    else h.JumpHeight=value*value/(2*workspace.Gravity) end
end
function dock.antiIdle(enabled)
    dock.utilities.antiIdle=enabled
    if dock.idleConnection then dock.idleConnection:Disconnect();dock.idleConnection=nil end
    if enabled then
        dock.idleConnection=player.Idled:Connect(function()
            local vu=game:GetService("VirtualUser")
            pcall(function()
                vu:CaptureController()
                vu:Button2Down(Vector2.zero,workspace.CurrentCamera.CFrame)
                task.wait(.1)
                vu:Button2Up(Vector2.zero,workspace.CurrentCamera.CFrame)
            end)
        end)
    end
end
function dock.cleanup()
    if dock.cleaned then return end
    dock.cleaned=true
    if dock.idleConnection then dock.idleConnection:Disconnect() end
    for _,c in ipairs(dock.connections) do c:Disconnect() end
    for h,saved in pairs(dock.originalHumanoids or {}) do
        if h.Parent then h.WalkSpeed=saved.walk;h.JumpPower=saved.jump;h.JumpHeight=saved.height end
    end
    if dock.originalCamera and dock.originalCamera.Parent then dock.originalCamera.FieldOfView=dock.originalFov end
end
function dock.resetUtilities()
    dock.utilities.antiIdle=false
    dock.utilities.infiniteJump=false
    if dock.idleConnection then dock.idleConnection:Disconnect();dock.idleConnection=nil end
    for h,saved in pairs(dock.originalHumanoids or {}) do
        if h.Parent then h.WalkSpeed=saved.walk;h.JumpPower=saved.jump;h.JumpHeight=saved.height end
    end
    if dock.originalCamera and dock.originalCamera.Parent then dock.originalCamera.FieldOfView=dock.originalFov end
end
table.insert(dock.connections,UserInputService.JumpRequest:Connect(function()
    local h=dock.humanoid()
    if dock.utilities.infiniteJump and h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
end))
function dock.launchUniversal(entry,control)
    if not zeroHAccess:Guard() then return end
    if dock.universalStatus[entry.id]=="Loading" then return end
    dock.universalStatus[entry.id]="Loading";control.Text="Loading..."
    task.spawn(function()
        local ok,message=pcall(function()
            if entry.id=="infinite-yield" then
                -- Optional third-party code is fetched only after its Execute click.
                local code=game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/1ae716151b1e79c0314a5b24de3c212ede253f73/source",true)
                local fn,compileError=loadstring(code)
                assert(fn,compileError)
                assert(zeroHAccess:IsAllowed(),"Validate your ZeroH key before execution.")
                fn()
            elseif entry.id=="movement" then state.page="Universal"
            elseif entry.id=="session" then state.page="Session tools"
            elseif entry.id=="anti-idle" then dock.antiIdle(not dock.utilities.antiIdle) end
        end)
        if not isCurrent() then return end
        dock.universalStatus[entry.id]=ok and "Ready" or "Retry"
        if not ok then
            control.Text="Retry"
            dialog(entry.name,"Could not load this script.",tostring(message))
            return
        end
        open.Text="Open ZeroH Hub";open.Size=UDim2.fromOffset(150,44)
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
        run=button(row,"Execute "..entry.name,dock.universalStatus[entry.id]=="Retry" and "Retry" or "Execute",function()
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
        local status=label(card,supportStatus(pinned)=="Unsupported" and "Unsupported" or "Supported",11,Enum.Font.GothamMedium,theme.accent)
        position(status,20,compact and 202 or 216,featureWidth-40,20)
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
            local row=addRow(list,profile.name,70,rank)
            row:SetAttribute("Rank",rank+(pinned and 1 or 0))
            row:SetAttribute("CurrentGame",false);row:SetAttribute("SupportStatus",supportStatus(profile))
            row:SetAttribute("TotalPlays",profile.visits)
            local hit=make("TextButton",row,{Name="View "..profile.name,Text="",BackgroundTransparency=1,Size=UDim2.fromScale(1,1)})
            hit.Activated:Connect(function() showProfile(profile) end)
            position(label(hit,string.format("%02d",rank),10,nil,theme.muted),0,18,22,25)
            local art=profileIcon(hit,profile,28,16)
            art.Size=UDim2.fromOffset(46,46)
            local copy=label(hit,profile.name,13,Enum.Font.GothamBold)
            position(copy,88,13,listWidth-120,23)
            position(label(hit,playCount(profile.visits),11,nil,theme.muted),88,40,listWidth-120,17)
            local status=label(hit,supportStatus(profile)=="Unsupported" and "Unsupported" or "Supported",10,nil,supportStatus(profile)=="Unsupported" and theme.muted or theme.accent)
            position(status,88,58,listWidth-120,15)
            position(label(hit,">",15,nil,theme.accent),listWidth-26,25,18,25)
            position(frame(row,"Divider",theme.border),0,69,listWidth-8,1)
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
	local row = addRow(parent, heading, 87, order)
	row.BackgroundColor3 = theme.surface
	row.BackgroundTransparency = 0
    local grouped=parent:GetAttribute("GroupedTools")
    if grouped then
        row.BackgroundTransparency=1
        position(frame(row,"Row divider",theme.border),0,86,width,1)
    else decorate(row,12,theme.border) end
	local title = position(label(row, heading, 13, Enum.Font.GothamBold), 12, 9, width - controlWidth - 36, 28)
	local summary = label(row, description, 12, nil, theme.muted)
	summary.TextWrapped = true
	summary.TextTruncate = Enum.TextTruncate.None
	position(summary, 12, 41, width - controlWidth - 28, 34)
	return row, title, summary
end
function dock.groupControls(parent,width)
    local group=decorate(addRow(parent,"Grouped game controls",0,2),16,theme.border)
    group.BackgroundColor3=theme.surface
    group.AutomaticSize=Enum.AutomaticSize.Y
    group:SetAttribute("GroupedTools",true)
    pad(group,16)
    vertical(group,0)
    return group,width-32
end

local function settings(parent, width)
	pageDescription(parent, width, "Appearance, startup, and script safety")
	local appearanceRow = preferenceRow(parent, width, 2, "Dock layout", "Opaque surfaces keep the game from washing out the interface.", 127)
	position(button(appearanceRow,"Choose palette",state.themeName,dock.openThemes),width-139,9,127,44)
	if menu == "Appearance" then
		options(parent, "Appearance options", { "Glass", "Solid" }, state.appearance, function(value)
			state.appearance = value
			appearance()
		end, 3)
	end
	local reopenRow = preferenceRow(parent, width, 4, "Reopen to", "Choose the page to show when you reopen the hub.", 127)
	dropdown(reopenRow, "Reopen", state.reopen, width - 139, 9, 127)
	if menu == "Reopen" then
		options(parent, "Reopen options", { "Last page", "Game library", "Overview" }, state.reopen, function(value)
			state.reopen = value
		end, 5)
	end
	preferenceRow(parent, width, 6, "Settings autosave", settingsStatus, 0)
	preferenceRow(parent, width, 7, "Script sources", "Built-in ZeroH tools and optional Infinite Yield from EdgeIY.", 0)
    local themeRow=preferenceRow(parent,width,8,"Interface theme","Applies to the dock, library and all game tools.",127)
    position(button(themeRow,"Theme settings",state.themeName,dock.openThemes),width-139,9,127,44)
end


local function universal(parent,width)
    pageDescription(parent,width,"Movement controls apply only when you change them.")
    local controls={
        {name="Walk Speed",key="walkSpeed",values={"8","16","24","32"},description="Apply a local walking speed preset."},
        {name="Jump Power",key="jumpPower",values={"25","50","75","100"},description="Apply a local jump preset."},
    }
    for i,control in ipairs(controls) do
        local row=preferenceRow(parent,width,i*2,control.name,control.description,100)
        dropdown(row,control.name,state.universal[control.key],width-112,9,100)
        if menu==control.name then
            options(parent,control.name.." options",control.values,state.universal[control.key],function(value)
                local ok,message=pcall(dock.applyMovement,control.key,tonumber(value))
                if ok then state.universal[control.key]=value else dialog("Movement tools","Could not apply this value.",tostring(message)) end
            end,i*2+1)
        end
    end
    for i,info in ipairs({
        {key="infiniteJump",name="Infinite Jump",description="Allow another jump whenever jump is pressed."},
        {key="antiIdle",name="Anti-idle",description="Idle prevention remains off until enabled."},
    }) do
        local row=preferenceRow(parent,width,10+i,info.name,info.description,88)
        position(button(row,info.name.." toggle",dock.utilities[info.key] and "On" or "Off",function()
            if info.key=="antiIdle" then dock.antiIdle(not dock.utilities.antiIdle)
            else dock.utilities[info.key]=not dock.utilities[info.key] end
            render(false)
        end,dock.utilities[info.key]),width-100,9,88,44)
    end
    local reset=addRow(parent,"Reset movement",44,15)
    position(button(reset,"Reset movement defaults","Reset movement defaults",function()
        local h=dock.humanoid()
        local saved=h and dock.originalHumanoids and dock.originalHumanoids[h]
        if h and saved then h.WalkSpeed=saved.walk;h.JumpPower=saved.jump;h.JumpHeight=saved.height end
        dock.utilities.infiniteJump=false;render(false)
    end),0,0,width,44)
end
function dock.sessionPage(parent,width)
    pageDescription(parent,width,"Camera controls and actions for this session.")
    local fovRow=preferenceRow(parent,width,2,"Camera FOV","Choose a camera field of view.",100)
    local camera=workspace.CurrentCamera
    local selected=camera and tostring(math.floor(camera.FieldOfView+.5)) or "70"
    dropdown(fovRow,"Camera FOV",selected,width-112,9,100)
    if menu=="Camera FOV" then
        options(parent,"Camera FOV options",{"60","70","80","90","100","110"},selected,function(value)
            local c=workspace.CurrentCamera
            if c then
                if not dock.originalCamera then dock.originalCamera=c;dock.originalFov=c.FieldOfView end
                c.FieldOfView=tonumber(value)
            end
        end,3)
    end
    local function action(order,name,callback)
        local row=addRow(parent,name,44,order)
        position(button(row,name,name,callback),0,0,width,44)
    end
    action(4,"Current game link",function()
        dialog("Current experience","Select and copy the Roblox game link.",nil,{link="https://www.roblox.com/games/"..tostring(game.PlaceId)})
    end)
    action(5,"Rejoin experience",function()
        dialog("Rejoin this experience?","This will leave your current server.",nil,{
            cancelLabel="Cancel",action={label="Rejoin",activate=function() TeleportService:Teleport(game.PlaceId,player) end}
        })
    end)
    action(6,"Respawn character",function()
        dialog("Respawn your character?","Your current character will reset.",nil,{
            cancelLabel="Cancel",action={label="Respawn",activate=function()
                local h=dock.humanoid();if h then h.Health=0 end;closeDialog()
            end}
        })
    end)
    action(7,"Reset camera FOV",function()
        if dock.originalCamera and dock.originalCamera.Parent then dock.originalCamera.FieldOfView=dock.originalFov end
        render(false)
    end)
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
local function animalPage(parent, width)
    pageDescription(parent, width, "Training and sniping alternate when both are enabled.")
    local loaded = animalControl and animalControl.active
    if not loaded then dock.unloadedPage(parent,width,"Snipe For Animals");return end
    parent,width=dock.groupControls(parent,width)
    local row = preferenceRow(parent, width, 1, "Snipe For Animals", animalControl.status, 100)
    local launch = button(row, "Unload Animal Sniper", "Unload", function()
            flushSettings()
            animalControl.cleanup()
            animalControl = nil
            screen:SetAttribute("AnimalSniperLoaded", false)
            render(false)
    end, true)
    position(launch, width - 112, 9, 100, 44)
    for index, item in ipairs({
        {"autoTrain", "Auto train", "Enter your own dummy station and resume after respawns."},
        {"autoBoost", "Auto 2x click", "Click each training bonus target through its real button callback."},
        {"autoSnipe", "Auto snipe", "Use normal shots and pause for manual input and catch scenes."},
        {"autoEquip", "Auto equip best pets", "Use the game's Equip Best action after a catch."},
        {"autoSell", "Auto sell unequipped", "Accept the server's Equip Best selection and sell unprotected unequipped pets."},
        {"autoEquipGun", "Auto equip best gun", "Equip the strongest owned cash-shop gun."},
        {"autoBuyDummy", "Auto buy training dummy", "Buy the next affordable dummy upgrade with cash."},
        {"autoBuyGun", "Auto buy best gun", "Buy the best affordable cash-shop gun."},
        {"autoBuySlots", "Auto buy equip slots", "Upgrade your farm to increase animal capacity."},
        {"showHUD", "Automation HUD", "Show activity and target information."},
        {"fastCatches", "Fast catch scenes", "Use native skip and continue callbacks, with focused-key fallback."},
        {"fpsBoost", "FPS boost", "Reduce shadows and visual effects. Restore them on disable or unload."},
        {"disable3D", "Disable 3D rendering", "Hide the 3D scene while farming. UI stays available. Restore on unload."},
        {"autoRewards", "Auto claim daily rewards", "Claim completed bounty rewards in order and confirm the server result."},
        {"sessionStats", "Session statistics", "Show confirmed catches, sales, training gains and catches per minute."},
    }) do
        local key = item[1]
        local preference = preferenceRow(parent, width, index + 1, item[2], item[3], 88)
        local toggle = button(preference, key .. " toggle", animalPreferences[key] and "On" or "Off", function()
            animalPreferences[key] = not animalPreferences[key]
            render(false)
        end, animalPreferences[key])
        position(toggle, width - 100, 9, 88, 44)
    end
    local zones = {"Best reachable"}
    local stages = workspace:FindFirstChild("Stages")
    if game.GameId == 10776692342 and stages then
        local sorted = stages:GetChildren()
        table.sort(sorted, function(a, b) return (a:GetAttribute("StageIndex") or 0) < (b:GetAttribute("StageIndex") or 0) end)
        for _, stage in ipairs(sorted) do
            local name = stage:GetAttribute("StageName")
            if type(name) == "string" then table.insert(zones, name) end
        end
    end
    for index, item in ipairs({
        {"priority", "Target priority", {"Income", "Rarest", "Uncaught species"}, "Uncaught species fills the index, then falls back to base income."},
        {"zone", "Target zone", zones, "Unavailable zones wait until your range reaches them."},
        {"upgradeOrder", "Upgrade priority", {"Dummy first", "Gun first", "Slots first"}, "Purchases are serialized and confirmed before continuing."},
    }) do
        local key, name, values = item[1], item[2], item[3]
        local order = 17 + index * 2
        local settingRow = preferenceRow(parent, width, order, name, item[4], 140)
        dropdown(settingRow, "Animal " .. key, animalPreferences[key], width - 152, 9, 140)
        if menu == "Animal " .. key then
            options(parent, "Animal " .. key .. " options", values, animalPreferences[key], function(value) animalPreferences[key] = value end, order + 1)
        end
    end
    for index, item in ipairs({
        {"trainSeconds", "Training phase seconds", 5, 300},
        {"snipeSeconds", "Sniping phase seconds", 5, 300},
        {"shotInterval", "Shot interval", 0.35, 5},
        {"minimumIncome", "Minimum base income", 0, 1e30},
        {"reserve", "Cash reserve", 0, 1e30},
    }) do
        local key = item[1]
        local settingRow = preferenceRow(parent, width, 24 + index, item[2], "Saved automatically", 110)
        local box = decorate(make("TextBox", settingRow, {Name = "Animal " .. key .. " value", Text = tostring(animalPreferences[key]), ClearTextOnFocus = false, Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = theme.ink, BackgroundColor3 = theme.deep}), 9, theme.border)
        position(box, width - 122, 9, 110, 44)
        box.FocusLost:Connect(function()
            local value = tonumber(box.Text)
            if finiteSetting(value) then animalPreferences[key] = math.clamp(value, item[3], item[4]) end
            box.Text = tostring(animalPreferences[key])
        end)
    end
    local statsRow = preferenceRow(parent, width, 30, "Session counters", "Reset displayed statistics without changing your inventory or settings.", 100)
    local resetStats = button(statsRow, "Reset animal session statistics", "Reset", function()
        if animalControl and animalControl.active then animalControl.resetStats() end
    end, false)
    position(resetStats, width - 112, 9, 100, 44)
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
    if soccerPreferences.automatic and selected=="Trajectory" then selected="Shooting";dock.soccerSection=selected end
    local tabs=addRow(parent,"Soccer categories",44,2)
    position(frame(tabs,"Category divider",theme.border),0,42,width,1)
    local categories=soccerPreferences.automatic and {"Shooting","Dribbling","Defense","Keeper","Session"} or {"Shooting","Trajectory","Dribbling","Defense","Keeper","Session"}
    local categoryWidth=math.min(100,width/#categories)
    for i,name in ipairs(categories) do
        local tab=button(tabs,"Soccer "..name,name,function()dock.soccerSection=name;render(true)end,false,true)
        position(tab,(i-1)*categoryWidth,0,categoryWidth-6,40)
        tab.TextColor3=selected==name and theme.accent or theme.muted
        if selected==name then position(frame(tabs,"Selected category",theme.accent),(i-1)*categoryWidth,41,categoryWidth-8,2)end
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
            soccerPreferences[key]=not soccerPreferences[key];render(false)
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
    if selected=="Shooting" then
        toggle("silentGoal","Best scoring shot","Choose the goal path, height and curve automatically. Instant power inside your range.")
        toggle("showRange","Show shooting range","A pitch marker shows where instant full power and silent aim are active.")
        number("shotRange","Shooting range","Active distance from the opponent's goal, in studs.",20,300)
        toggle("autoTricks","Smart auto tricks","Attempt native bicycles, volleys and headers only with a safe contact and goal path.")
        local mode=row("Shot settings",soccerPreferences.automatic and "Automatic: prefer high curves; use quicker or safer alternatives when needed." or "Manual: tune height, curve and range in Trajectory.")
        position(button(mode,"Soccer settings mode",soccerPreferences.automatic and "Automatic" or "Manual",function()
            soccerPreferences.automatic=not soccerPreferences.automatic;render(false)
        end),mainWidth-130,8,94,36)
        if not soccerPreferences.automatic then
        toggle("precision","Consistent contact","Reduce native spread on assisted shots.")
        toggle("preferCurve","Prefer curved shots","Use a curve when its predicted path is comparably safe.")
        toggle("avoidKeeper","Keeper-aware targets","Compare reachable targets against opponents.")
        end
    elseif selected=="Trajectory" then
        toggle("autoCurve","Automatic curves","Compare straight, left and right curve trajectories.")
        number("curveStrength","Maximum curve","Spin limit for candidate trajectories.",0,70)
        number("targetHeight","Target height","Percentage of goal height to aim at.",25,85)
    elseif selected=="Dribbling" then
        toggle("autoDribble","Smart auto dribble","Evade approaching tackles into a clear lane. Let each move finish.")
        toggle("autoTricks","Smart auto tricks","Automatic native finishes. Pauses during self-setup so you can choose your own trick.")
        dock.soccerSetupButtons={}
        for _,entry in ipairs({{"lob","selfLobKey","Soft self-lob","High and slow, close enough to run underneath."},
            {"rainbow","rainbowKey","Rainbow flick","One native rainbow while moving with possession."},
            {"chain","chainSetupKey","Chain setup","Keep-ups follow your movement speed; stand still for vertical pops."}})do
            local r=row(entry[3],entry[4])
            local bind=button(r,"Soccer setup bind "..entry[1],soccerPreferences[entry[2]],function()control.captureKey(entry[1])end)
            position(bind,mainWidth-116,8,76,36)
            dock.soccerSetupButtons[entry[1]]={button=bind,field=entry[2]}
        end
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
    local liveFeedback=selected=="Defense" or selected=="Keeper" or selected=="Dribbling"
    position(label(feedback,liveFeedback and "Live feedback" or "Shot feedback",13,Enum.Font.GothamBold),16,18,inspectorWidth-32,24)
    position(label(feedback,liveFeedback and "LIVE DECISIONS" or "PREDICTED FLIGHT",9,Enum.Font.GothamBold,theme.accent),16,46,inspectorWidth-32,18)
    local feedbackText=selected=="Defense" and control.defenseFeedback() or selected=="Dribbling" and control.selfSetup.feedback()or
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
    local tabs=addRow(parent,"Basketball categories",44,2)
    position(frame(tabs,"Category divider",theme.border),0,42,width,1)
    for i,name in ipairs({"Shooting","Handling","Defense","Session"}) do
        local selected=dock.section==name
        local tab=button(tabs,"Basketball "..name,name,function() dock.section=name;render(true) end,false,true)
        position(tab,(i-1)*86,0,82,40)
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
        local hit=make("TextButton",rail,{Name=key.." slider",Text="",BackgroundTransparency=1,Size=UDim2.new(1,20,0,24),Position=UDim2.fromOffset(-10,-10)})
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
        table.insert(basketballPageConnections,UserInputService.InputChanged:Connect(function(input)
            if dragging and (input==dragging or input.UserInputType==Enum.UserInputType.MouseMovement) then move(input.Position.X) end
        end))
        table.insert(basketballPageConnections,UserInputService.InputEnded:Connect(function(input)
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
    table.insert(basketballPageConnections,group:GetPropertyChangedSignal("AbsoluteSize"):Connect(resizeGroup))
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
        open.Text="Open Zeroh Hub";open.Size=UDim2.fromOffset(138,44)
        render(false)
    end)
end

local feedbackElapsed=0
local basketballHeartbeat=RunService.Heartbeat:Connect(function(dt)
    feedbackElapsed+=dt
    if feedbackElapsed<0.2 then return end
    feedbackElapsed=0
    if soccerControl and soccerControl.active then
        if dock.soccerFeedback and dock.soccerFeedback.Parent then
            local section=dock.soccerSection
            dock.soccerFeedback.Text=section=="Defense" and soccerControl.defenseFeedback() or section=="Dribbling"and soccerControl.selfSetup.feedback()or
                section=="Keeper" and soccerControl.autoplay.feedback(section) or soccerControl.feedback()
        end
        if dock.soccerBindButton and dock.soccerBindButton.Parent then dock.soccerBindButton.Text=soccerControl.binding=="team" and "Press key..." or soccerPreferences.cycleKey end
        if dock.soccerGoalieBindButton and dock.soccerGoalieBindButton.Parent then dock.soccerGoalieBindButton.Text=soccerControl.binding=="goalie" and "Press key..." or soccerPreferences.goalieCycleKey end
        for kind,entry in pairs(dock.soccerSetupButtons or {})do
            if entry.button.Parent then entry.button.Text=soccerControl.binding==kind and "Press key..."or soccerPreferences[entry.field]end
        end
        if dock.soccerSetupChain and dock.soccerSetupChain.Parent then dock.soccerSetupChain.Text=soccerControl.selfSetup.chain and "Stop"or "Chain"end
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
function dock.startupPreview(parent,width)
    local row=addRow(parent,"Startup inside workspace",math.max(410,panel.Size.Y.Offset-120),1)
    local status,percent,progress,arrange=dock.startupSurface(row)
    status.Text="Your workspace is ready"
    percent.Text="100%"
    progress.Size=UDim2.fromScale(1,1)
    arrange(width,row.Size.Y.Offset)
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
    local width=math.min(1000,math.floor(available.X)-24)
    local height=math.min(760,math.floor(available.Y)-24)
    local compact=width<620
    local inset=compact and 14 or 24
    local headerHeight=64
    local sidebarWidth=compact and 108 or 148
    local oldScroll=content.CanvasPosition
    previousWidth,previousHeight=available.X,available.Y
    panel.Size=UDim2.fromOffset(width,height);placeWindow(windowOffset)
    appearance();dock.recolor();zeroHAccess:SetTheme(theme)
    compactNavigation=false;drawerOpen=false;drawerShade.Visible=false
    sidebar.Visible=true;sidebarFill.Visible=false;navLine.Visible=true
    sidebar.BackgroundColor3=theme.sidebar
    local rounding=sidebar:FindFirstChildOfClass("UICorner")
    if rounding then rounding.CornerRadius=UDim.new(0,0) end
    drawerClose.Visible=false;menuButton.Visible=false
    channel.Visible=false;toolsHeading.Visible=false
    browseHeading.Parent=sidebar;browseHeading.Text="WORKSPACE";browseHeading.Visible=true
    position(browseHeading,14,18,sidebarWidth-28,18)
    shortcut.Visible=true;shortcut.TextSize=10;shortcut.TextWrapped=true
    position(shortcut,14,height-headerHeight-58,sidebarWidth-28,40)
    position(header,0,0,width,headerHeight)
    position(brand,22,14,44,36);brand.Text="";brand.BackgroundTransparency=1
    position(brandTitle,76,14,130,36)
    brandTitle.TextSize=15;brandTitle.Visible=true
    title.Visible=false
    position(dragHandle,220,0,math.max(0,width-430),headerHeight)
    position(hide,width-58,13,40,40)
    position(dock.themeButton,width-198,15,126,36)
    position(headerLine,0,headerHeight,width,1)
    position(sidebar,0,headerHeight+1,sidebarWidth,height-headerHeight-1)
    position(navLine,sidebarWidth-1,0,1,height-headerHeight)
    position(navigation,8,54,sidebarWidth-16,height-headerHeight-120)
    navigation.ScrollBarThickness=0;navigation.ScrollingEnabled=false;navigation.CanvasSize=UDim2.fromOffset(0,0)
    local active=dock.loading and "Startup" or dock.activeTab()
    for i,item in ipairs(navItems) do
        local b=buttons[item[1]]
        position(b,0,(i-1)*48,sidebarWidth-16,42)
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
    dock.sidebarWidth=sidebarWidth
    local pagePosition=UDim2.fromOffset(sidebarWidth,headerHeight+1)
    if pageTween then pageTween:Cancel() end
    pageMotion.Position=pagePosition
    pageMotion.Size=UDim2.fromOffset(width-sidebarWidth,math.max(1,height-headerHeight-1))
    content.Size=UDim2.fromScale(1,1)
    content.Active=true;content.ScrollingEnabled=true;content.ScrollBarThickness=6
    local changing=renderedPage~=state.page
    local innerWidth=width-sidebarWidth-inset*2-content.ScrollBarThickness
    local columns=innerWidth>=620 and 2 or 1
    for _,c in ipairs(basketballPageConnections) do c:Disconnect() end
    table.clear(basketballPageConnections);basketballFeedback=nil;dock.shotGrade=nil
    dock.soccerFeedback=nil;dock.soccerBindButton=nil;dock.soccerGoalieBindButton=nil;dock.soccerCycleStatus=nil
    dock.soccerSetupButtons=nil;dock.soccerSetupChain=nil
    content:ClearAllChildren();pad(content,inset);vertical(content,compact and 10 or 10)
    if state.page~="Startup" then dock.heading(content,innerWidth) end
    if state.page=="Startup" then dock.startupPreview(content,innerWidth)
    elseif state.page=="Game library" then library(content,innerWidth,columns)
    elseif state.page=="Overview" then overview(content,innerWidth,compact)
    elseif state.page=="Favorites" then favorites(content,innerWidth,columns)
    elseif state.page=="Snipe For Animals" then animalPage(content,innerWidth)
    elseif state.page=="Ragdoll Soccer" then soccerPage(content,innerWidth)
    elseif state.page=="Basketball Duels" then basketballPage(content,innerWidth)
    elseif state.page=="Universal scripts" then dock.universalSection(content,innerWidth,2)
    elseif state.page=="Universal" then universal(content,innerWidth)
    elseif state.page=="Session tools" then dock.sessionPage(content,innerWidth)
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
	open.Visible = not visible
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

dragHandle.InputBegan:Connect(function(input)
	if dragInput or not isCurrent() or not panel.Visible or open.Visible or overlay.Visible or drawerOpen then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
		dragStart = Vector2.new(input.Position.X, input.Position.Y)
		dragOrigin = windowOffset
	end
end)

local dragMoveConnection = UserInputService.InputChanged:Connect(function(input)
	if not dragInput or not isCurrent() then
		return
	end
	local mouseDrag = dragInput.UserInputType == Enum.UserInputType.MouseButton1
	if (mouseDrag and input.UserInputType == Enum.UserInputType.MouseMovement) or (not mouseDrag and input == dragInput) then
		local pointer = Vector2.new(input.Position.X, input.Position.Y)
		placeWindow(dragOrigin + pointer - dragStart)
	end
end)
local dragEndConnection = UserInputService.InputEnded:Connect(function(input)
	if dragInput and (input == dragInput or (
		dragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1
	)) then
		dragInput = nil
	end
end)
local dragFocusConnection = UserInputService.WindowFocusReleased:Connect(function()
	dragInput = nil
end)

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
		basketball = copySettings(basketballPreferences),
        soccer = copySettings(soccerPreferences),
        animals = copySettings(animalPreferences),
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
	if not settingsCanWrite or equalSettings(snapshot, lastSavedSettings) then return end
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
local settingsTeleport = player.OnTeleport:Connect(function()
	flushSettings()
end)
screen:SetAttribute("SettingsSaveStatus", settingsStatus)

screen.Destroying:Connect(function()
    dock.cleanup()
    flushSettings()
    if animalControl then animalControl.cleanup(); animalControl=nil end
    settingsHeartbeat:Disconnect()
    settingsTeleport:Disconnect()
    basketballHeartbeat:Disconnect()
    for _,connection in ipairs(basketballPageConnections) do connection:Disconnect() end
    if soccerControl then soccerControl.cleanup(); soccerControl=nil end
    if basketballControl then basketballControl.cleanup() end
	shortcutConnection:Disconnect()
	dragMoveConnection:Disconnect()
	dragEndConnection:Disconnect()
	dragFocusConnection:Disconnect()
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
zeroHAccess:Attach(screen,panel)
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
