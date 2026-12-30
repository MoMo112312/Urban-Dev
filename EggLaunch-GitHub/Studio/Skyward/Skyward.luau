-- ModuleScript for client-only exterior flight. Uses an Orbitals template; no character or rewards are moved.
local Run = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local V = Vector3.new
local Skyward = {}
local current

local function smooth(a,b,t)
    local u=math.clamp((t-a)/(b-a),0,1)
    return u*u*(3-2*u)
end

-- Blender's +Z flight axis is Roblox +Y. Base pivot is at the deck surface.
local function route(f)
    local q=math.max(0,(f-42)/24)
    local p=math.min(4.5,q)
    local h=5*p*p+1.8*p^3+math.max(0,q-4.5)*154.35
    return V(math.max(0,h-152.28)*.192*smooth(110,202,f),h,-math.max(0,h-167.28)*.086)
end

local function shot(f)
    local pos=route(f)
    local intro=1-smooth(1,68,f)
    local high=smooth(66,113,f)-smooth(112,163,f)
    local a=.13+.41*intro+.17*high+.11*math.sin((f-161)*.039)*smooth(136,170,f)
    local d=54+36*intro+11*high+5*math.sin(f*.033)+15*smooth(280,330,f)+5*smooth(114,141,f)
    local y=6+39*intro+29*high-15*smooth(129,182,f)-6*smooth(269,325,f)
    local look=V(.9+3.37*math.sin((f-126)*.035)*smooth(120,171,f),9.2-3.42*smooth(46,117,f),0)
    local center=pos-(pos-route(312))*smooth(312,342,f)*.33
    local bank=.197*smooth(105,171,f)+.042*math.sin(f*.048)*smooth(142,179,f)
    local hull=CFrame.new(pos)*CFrame.Angles(-.086*smooth(110,156,f),.055*math.sin(f*.045),-bank)
    return hull,CFrame.lookAt(center+V(d*math.sin(a),y,d*math.cos(a)),center+look)
end

local function scenery(parent,base)
    local function prop(name,transform,size,color,shape)
        local part=Instance.new("Part")
        part.Name=name
        part.Anchored=true
        part.CanCollide=false
        part.CanTouch=false
        part.CanQuery=false
        part.CastShadow=false
        part.Shape=shape or Enum.PartType.Ball
        part.Material=Enum.Material.SmoothPlastic
        part.Size=size
        part.Color=Color3.fromHex(color)
        part.CFrame=base*transform
        part.Parent=parent
        return part
    end
    local crown=CFrame.new(150.66,799.83,-343.84)
    prop("Pelagos",CFrame.new(-69.46,473.1,-231.78),V(98,98,98),"2BB7DC")
    prop("Crown",crown,V(96,96,96),"FFA452")
    prop("Cinder",CFrame.new(41.95,1156.62,-374.49),V(138,138,138),"EC5331")
    prop("Moon",CFrame.new(-12.46,495.11,-227.78),V(17,17,17),"ABCDF9")
    prop("Moon",CFrame.new(107.95,1190.62,-369.49),V(24,24,24),"CEB5FF")
    local tilt=crown*CFrame.Angles(.51,0,.35)
    for i=1,44 do
        local cf=tilt*CFrame.Angles(0,i*math.pi/22,0)*CFrame.new(0,0,74)
        prop("Ring",cf,V(11.9,1.1,12),"FFD599",Enum.PartType.Block)
    end
    local random=Random.new(391)
    for i=1,24 do
        local cf=CFrame.new(random:NextNumber(-130,130),random:NextNumber(67,126),random:NextNumber(-185,-42))
        local cloud=prop("Cloud",cf,V(1,1,1),"FFFFFF")
        local mesh=Instance.new("SpecialMesh")
        mesh.MeshType=Enum.MeshType.Sphere
        mesh.Scale=V(46,9,25)
        mesh.Parent=cloud
        cloud.Transparency=.16
    end
end

local function exhaust(rocket,offset,isSmoke)
    local socket=Instance.new("Attachment")
    socket.CFrame=rocket.Hull.CFrame:ToObjectSpace(rocket:GetPivot()*CFrame.new(offset,0,0))
    socket.Parent=rocket.Hull
    local e=Instance.new("ParticleEmitter")
    e.Texture="rbxasset://textures/particles/smoke_main.dds"
    e.Enabled=false
    e.EmissionDirection=Enum.NormalId.Bottom
    e.Rate=if isSmoke then 54 else 95
    e.Lifetime=if isSmoke then NumberRange.new(.7,1.24) else NumberRange.new(.24,.35)
    e.Speed=if isSmoke then NumberRange.new(6,12) else NumberRange.new(29,37)
    e.SpreadAngle=if isSmoke then Vector2.new(90,90) else Vector2.new(3,3)
    e.Size=if isSmoke then NumberSequence.new(3,7) else NumberSequence.new(if offset==0 then 3.1 else 2,.12)
    e.Color=if isSmoke then ColorSequence.new(Color3.fromRGB(212,219,238)) else ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(71,147,255))
    e.Transparency=NumberSequence.new(.08,1)
    e.LightEmission=if isSmoke then 0 else 1
    e.LockedToPart=not isSmoke
    e.Parent=socket
    return e
end

-- Returns an idempotent skip/cleanup function. Use an upright base with clear space on local +Z.
function Skyward.Play(template,base)
    assert(Run:IsClient(),"Play from a LocalScript")
    assert(template:IsA("Model") and template:FindFirstChild("Hull"),"Expected an installed Orbitals rocket")
    assert(base.UpVector.Y>.99999,"Use a horizontal deck")
    if current then current() end
    local camera=assert(workspace.CurrentCamera)
    local frame,focus,kind,fov=camera.CFrame,camera.Focus,camera.CameraType,camera.FieldOfView
    local clock,ambient=Lighting.ClockTime,Lighting.Ambient
    local atmosphere=Lighting:FindFirstChildOfClass("Atmosphere")
    local density=if atmosphere then atmosphere.Density else 0
    local scene=Instance.new("Folder")
    scene.Name="SkywardLocal"
    local craft=template:Clone()
    craft:PivotTo(base)
    craft.Parent=scene
    scenery(scene,base)
    local fire={exhaust(craft,0,false)}
    local tier=template:GetAttribute("tier")
    if tier==2 or tier==3 then
        local dx=if tier==2 then 4.56 else 3.27
        table.insert(fire,exhaust(craft,dx,false))
        table.insert(fire,exhaust(craft,-dx,false))
    end
    local smoke=exhaust(craft,0,true)
    local ring=craft:FindFirstChild("Orbit")
    local rest=if ring then base:ToObjectSpace(ring:GetPivot()) else CFrame.identity
    local start=os.clock()
    local connection
    local function stop()
        if current~=stop then return end
        current=nil
        if connection then connection:Disconnect() end
        scene:Destroy()
        Lighting.ClockTime=clock
        Lighting.Ambient=ambient
        if atmosphere and atmosphere.Parent then atmosphere.Density=density end
        if camera.Parent then
            camera.CFrame=frame
            camera.Focus=focus
            camera.FieldOfView=fov
            camera.CameraType=kind
        end
    end
    current=stop
    scene.Parent=workspace
    camera.CameraType=Enum.CameraType.Scriptable
    local function update()
        local f=1+(os.clock()-start)*24
        if f>337 or camera~=workspace.CurrentCamera or not craft.Parent then stop() return end
        local hull,eye=shot(f)
        craft:PivotTo(base*hull)
        if ring then ring:PivotTo(base*hull*rest*CFrame.Angles(0,f*.0374,0)) end
        camera.CFrame=base*eye
        camera.Focus=base*hull*CFrame.new(0,7,0)
        local aspect=camera.ViewportSize.X/math.max(1,camera.ViewportSize.Y)
        camera.FieldOfView=math.clamp(math.deg(2*math.atan(.4865/math.min(16/9,math.max(.4,aspect)))),31,103)
        for _,plume in fire do plume.Enabled=f>=21 end
        smoke.Enabled=f>=21 and f<=49
        local blend=smooth(97,151,f)
        Lighting.ClockTime=(clock+((24-clock)%24)*blend)%24
        Lighting.Ambient=ambient:Lerp(Color3.fromRGB(154,171,222),blend)
        if atmosphere and atmosphere.Parent then atmosphere.Density=density*(1-blend) end
    end
    local function tickShot()
        local ok,message=pcall(update)
        if not ok then stop() warn(message) end
    end
    connection=Run.PreRender:Connect(tickShot)
    tickShot()
    return stop
end
return Skyward
