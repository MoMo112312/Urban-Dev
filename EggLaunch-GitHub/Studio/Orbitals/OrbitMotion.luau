-- Client visual fallback; not a remote handler. Uses anchored, locally cloned display models.
local Tween=game:GetService("TweenService")
local Run=game:GetService("RunService")
local Rules=require(script.Parent.OrbitRules)
local M={}
local function tween(seconds,style,dir,apply)
    local v=Instance.new("NumberValue")
    local conn=v.Changed:Connect(apply)
    local anim=Tween:Create(v,TweenInfo.new(seconds,style,dir),{Value=1})
    anim:Play()
    anim.Completed:Wait()
    conn:Disconnect()
    apply(1)
    anim:Destroy()
    v:Destroy()
end
local quad=Enum.EasingStyle.Quad
local out=Enum.EasingDirection.Out
-- Run from a coroutine. The server supplies the validated target CFrame for this rocket.
function M.Launch(craft,target)
    local initial=craft:GetPivot()
    local socket=Instance.new("Attachment")
    socket.CFrame=craft.Hull.CFrame:ToObjectSpace(initial)
    socket.Parent=craft.Hull
    local function plume(color,size,velocity,lifetime)
        local p=Instance.new("ParticleEmitter")
        p.Texture="rbxasset://textures/particles/smoke_main.dds"
        p.Color=ColorSequence.new(color)
        p.Size=NumberSequence.new(size,size*.35)
        p.Transparency=NumberSequence.new(.12,1)
        p.Lifetime=NumberRange.new(lifetime*.68,lifetime)
        p.Speed=NumberRange.new(velocity*.65,velocity)
        p.EmissionDirection=Enum.NormalId.Bottom
        p.SpreadAngle=Vector2.new(12,12)
        p.Rate=40
        p.Parent=socket
        return p
    end
    local steam=plume(Color3.fromRGB(179,192,213),4,5,1.3)
    local fire=plume(Color3.fromRGB(255,157,42),2.7,22,.39)
    fire.LightEmission=1
    fire.LockedToPart=true
    task.wait(.53)
    steam.Enabled=false
    local lift=initial*CFrame.new(0,8.7,0)
    tween(1.37,quad,Enum.EasingDirection.In,function(u) craft:PivotTo(initial:Lerp(lift,u)) end)
    tween(2.5,quad,Enum.EasingDirection.In,function(u) craft:PivotTo(lift:Lerp(target,u)) end)
    socket:Destroy()
end
function M.Bounce(pet)
    local start=pet:GetPivot()
    local time=os.clock()
    local conn
    conn=Run.Heartbeat:Connect(function()
        if not pet.Parent then conn:Disconnect() return end
        local phase=(os.clock()-time)*5
        local h=(1-math.cos(phase))*.238
        pet:PivotTo(start*CFrame.new(0,h,0)*CFrame.Angles(0,0,.069*math.sin(phase)))
    end)
    return function() conn:Disconnect() pet:PivotTo(start) end
end
-- Use a cosmetic clone. The egg shell clone is destroyed; the actual reward is resolved by the server.
function M.Hatch(egg,verifiedPetTemplate)
    local start=egg:GetPivot()
    local s=egg:GetScale()
    tween(.85,quad,out,function(u) egg:PivotTo(start*CFrame.new(0,.1*math.sin(u*math.pi),0)) end)
    tween(1,Enum.EasingStyle.Linear,out,function(u)
        egg:PivotTo(start*CFrame.Angles(0,0,.24*math.sin(u*7*math.pi)*math.sin(u*math.pi)))
    end)
    local lid=egg.Lid
    local flash=Instance.new("Highlight")
    flash.Adornee=egg flash.FillColor=Color3.fromRGB(255,222,124)
    flash.FillTransparency=.55 flash.OutlineTransparency=1 flash.Parent=egg
    local hinge=lid:GetPivot()
    tween(.29,quad,out,function(u)
        lid:PivotTo(hinge*CFrame.new(0,.12*s*u,0))
        flash.FillTransparency=.55+.45*u
    end)
    local reward=verifiedPetTemplate:Clone()
    reward:ScaleTo(.02*s)
    reward:PivotTo(start*CFrame.new(0,1.2*s,0))
    reward.Parent=egg.Parent
    tween(.79,quad,out,function(u)
        lid:PivotTo(hinge*CFrame.new(1.6*s*u,(.12+1.78*u)*s,0)*CFrame.Angles(0,0,-1.39*u))
        lid.Transparency=u
        egg.Cup.Transparency=u*u
        reward:ScaleTo((.02+.98*u)*s)
        reward:PivotTo(start*CFrame.new(0,s*(1.2*(1-u)+1.4*math.sin(math.pi*u)),0))
    end)
    egg:Destroy()
    return reward
end
local function label(part,at,text,w,h)
    local a=Instance.new("Attachment")
    a.Name="PrizeText"
    a.Position=part.CFrame:PointToObjectSpace(at)
    a.Parent=part
    local gui=Instance.new("BillboardGui")
    gui.Name="Sign" gui.Size=UDim2.fromScale(w,h) gui.MaxDistance=95
    gui.Adornee=a gui.Parent=a
    local l=Instance.new("TextLabel")
    l.Name="Caption" l.Size=UDim2.fromScale(1,1)
    l.BackgroundTransparency=1 l.Text=text l.Font=Enum.Font.GothamBold
    l.TextScaled=true l.TextColor3=Color3.fromRGB(255,250,225) l.TextStrokeTransparency=.32
    l.Parent=gui
end
function M.LabelWheel(w)
    for _,part in {w.SpinButton,w.PricePanel,w.RewardPanel,w.Rotor} do
        for _,a in part:GetChildren() do if a.Name=="PrizeText" then a:Destroy() end end
    end
    local cf=w:GetPivot()
    local scale=w:GetScale()
    local function point(x,y,z) return cf:PointToWorldSpace(Vector3.new(x,y,z)*scale) end
    label(w.SpinButton,point(0,13.2,2.14),"SPIN",3.1*scale,1.5*scale)
    label(w.PricePanel,point(0,4.41,9.03),string.format("%d CASH\n%d MINUTE COOLDOWN",Rules.SpinCost,Rules.Cooldown/60),8.9*scale,2.3*scale)
    label(w.RewardPanel,point(15.84,3.33,5.28),string.format("NOVA PHOENIX\n%d%%  •  WHEEL ONLY",Rules.Prizes[7].weight),9.4*scale,2.81*scale)
    for _,prize in Rules.Prizes do
        if prize.cash then
            local a=math.rad(prize.center)
            local size=math.min(1,prize.weight/8+.09)
            local text=string.format("%gK\n%d%%",prize.cash/1000,prize.weight)
            label(w.Rotor,point(5.8*math.sin(a),13.2+5.8*math.cos(a),1.28),text,2.96*size*scale,1.49*size*scale)
        end
    end
end
-- Start from the last landing, not a reset. Positive Roblox Z moves the clockwise sector to 12 o'clock.
function M.Spin(w,serverPrizeIndex)
    local aim=assert(Rules.Prizes[serverPrizeIndex]).center
    if w:GetAttribute("Spinning") then return end
    w:SetAttribute("Spinning",true)
    local prev=w:GetAttribute("LastAngle") or 0
    local turn=math.rad(5*360+(prev-aim)%360)
    local r=w.Rotor
    local start=r:GetPivot()
    tween(4.53,Enum.EasingStyle.Cubic,out,function(u)
        r:PivotTo(start*CFrame.Angles(0,0,-u*turn))
    end)
    w:SetAttribute("LastAngle",aim)
    w:SetAttribute("Spinning",false)
end
return M
