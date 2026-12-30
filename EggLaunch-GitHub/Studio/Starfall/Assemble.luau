-- Starfall Grove | Studio Edit mode Command Bar. Select only the imported StarfallKit model.
-- Supply the same uploaded Grove.png image here only if Studio missed the diffuse map.
local IMAGE = "" -- e.g. "rbxassetid://..." (image asset, not a decal page)
local DEMO_ROCKETS = false
local OFFSET = Vector3.new(0,0,0)
local LIGHT_MARKERS = true
local Selection = game:GetService("Selection")
local Http = game:GetService("HttpService")
local History = game:GetService("ChangeHistoryService")
local function assemble(source,doc)
    assert(not game:GetService("RunService"):IsRunning(),"Stop Play first")
    assert(doc.version==1 and doc.root=="StarfallGrove","Choose Studio/Layout.json")
    assert(not workspace:FindFirstChild(doc.root),"A StarfallGrove already exists. Move/rename it before rebuilding.")
    local lib={}
    for _,o in source:GetDescendants() do
        if o:IsA("MeshPart") then
            local key=o.Name:gsub("^.+:",""):gsub("%.0%d%d$","")
            if not doc.assets[key] and o.Parent~=source then key=o.Parent.Name end
            if doc.assets[key] then
                assert(not lib[key],"Duplicate kit module "..key)
                lib[key]=o
            end
        end
    end
    local missing={}
    for k in doc.assets do if not lib[k] then table.insert(missing,k) end end
    assert(#missing==0,"Missing MeshParts: "..table.concat(missing,", ")..". Select the complete, unmerged kit.")
    local V=Vector3.new
    local function xyz(t) return V(t[1],t[2],t[3]) end
    local function pose(x,y,z,a) return CFrame.new(OFFSET+V(x,y,z))*CFrame.Angles(0,a,0) end
    local function make(class,name,parent)
        local o=Instance.new(class)
        o.Name=name
        o.Parent=parent
        return o
    end
    local map=make("Model",doc.root)
    local groups={[""]=map}
    local function group(path)
        if groups[path] then return groups[path] end
        local parent,name=path:match("^(.*)/([^/]+)$")
        local g=make("Model",name or path,group(parent or ""))
        groups[path]=g
        return g
    end
    local function simple(parent,name,cf,size,solid,round,spawn)
        local o=make(if spawn then "SpawnLocation" else "Part",name,parent)
        if spawn then o.Enabled=false o.Neutral=true o.Duration=0 end
        if round then o.Shape=Enum.PartType.Cylinder end
        o.Size=size
        o.CFrame=cf
        o.Anchored=true
        o.CanCollide=solid
        o.CanQuery=solid
        o.CanTouch=false
        o.Transparency=1
        o.CastShadow=false
        if not solid then o:SetAttribute("MapMarker",true) end
        return o
    end
    local function disk(g,name,cf,r,h)
        return simple(g,name,cf*CFrame.Angles(0,0,math.pi/2),V(h,2*r,2*r),true,true)
    end
    local function glow(g,name,cf,size,color)
        local o=simple(g,name,cf,size,false)
        o.Transparency=.12 o.Material=Enum.Material.Neon o.Color=color
        o:SetAttribute("MapMarker",nil)
        return o
    end
    local function anchor(g,name,cf)
        local spawn=name=="Spawn"
        local o=simple(g,name,cf,if spawn then V(5,.2,5) else V(.35,.35,.35),false,false,spawn)
        if name=="UsernameSign" then
            local b=make("BillboardGui","Nameplate",o)
            b.Enabled=false b.Adornee=o b.Size=UDim2.fromScale(19,3.6) b.MaxDistance=250
            local t=make("TextLabel","Username",b)
            t.Size=UDim2.fromScale(1,1) t.Text="" t.TextScaled=true t.Font=Enum.Font.GothamBold
            t.TextColor3=Color3.new(1,1,1) t.TextStrokeTransparency=.48 t.BackgroundTransparency=1
        end
        return o
    end
    local function proxy(g,key,cf,sx,sy,sz)
        if key=="Meadow" then
            simple(g,"MeadowFloor",CFrame.new(OFFSET+V(0,-1.05,0)),V(772,2,772),true)
        elseif key=="ForumRing" then
            disk(g,"PlazaFloor",CFrame.new(OFFSET+V(0,.09,0)),84,.64)
        elseif key=="Avenue" then
            simple(g,"AvenueFloor",cf*CFrame.new(0,.105,0),V(12.5,.64,92),true)
        elseif key=="OuterArc" then
            for _,angle in {-.0523,.0523} do
                local piece=cf*CFrame.Angles(0,angle,0)*CFrame.new(201.84,.108,0)
                simple(g,"OuterWalk",piece,V(11.15,.6,21.65),true)
            end
        elseif key=="NorthstarBeacon" then
            disk(g,"BeaconSolid",CFrame.new(OFFSET+V(0,1.52,0)),11.65,2.15)
            disk(g,"BeaconCore",CFrame.new(OFFSET+V(0,4.4,0)),4.54,4.1)
        elseif key=="OrbitalHangar" or key=="ExchangePavilion" then
            simple(g,"ShopFloor",cf*CFrame.new(0,.41,0),V(33,.84,20.6),true)
            simple(g,"BackWall",cf*CFrame.new(0,6.61,-6),V(28,12,3.1),true)
            simple(g,"Roof",cf*CFrame.new(0,14.22,0),V(35.5,3.5,21.5),true)
            for _,k in {-1,1} do
                simple(g,"ServiceCounter",cf*CFrame.new(6*k,2.4,7.65),V(8,3.1,4),true)
                simple(g,"ShopWing",cf*CFrame.new(12*k,4.8,.2),V(6.1,9.2,13),true)
            end
        elseif key=="WheelCradle" then
            disk(g,"WheelFloor",cf*CFrame.new(0,.48,0),14,.94)
            simple(g,"WheelSolid",cf*CFrame.new(0,11,-1.2),V(17.5,20.8,3.6),true)
        elseif key=="Planter" then
            disk(g,"Pot",cf*CFrame.new(0,.67*sy,0),4.12*sx,1.34*sy)
        elseif key=="Hornbeam" or key=="Maple" or key=="Alder" or key=="AmberOak" or key=="Fir" or key=="Spruce" then
            if (cf.Position-OFFSET).Magnitude<275 then
                simple(g,"Trunk",cf*CFrame.new(0,3.57*sy,0),V(1.42*sx,7.15*sy,1.42*sz),true)
            end
        end
    end
    local count=0
    for _,r in doc.instances do
        local path,k,name,x,y,z,a,sx,sy,sz=table.unpack(r)
        if path=="PreviewRockets" and not DEMO_ROCKETS then continue end
        local g=group(path)
        local cf=pose(x,y,z,a)
        if k=="@" then
            anchor(g,name,cf)
        else
            local mesh=lib[k]:Clone()
            mesh.Name=name
            mesh.Anchored=true mesh.CanCollide=false mesh.CanTouch=false mesh.CanQuery=false
            mesh.Size=xyz(doc.assets[k].size)*V(sx,sy,sz)
            mesh.CFrame=cf
            mesh.PivotOffset=CFrame.identity
            if k=="GrassTuft" then mesh.DoubleSided=true end
            if k=="Waylight" or k=="GrassTuft" or k=="Lupines" or k=="Daisies" then mesh.CastShadow=false end
            if IMAGE~="" then
                local surface=mesh:FindFirstChildOfClass("SurfaceAppearance")
                if surface then surface:Destroy() end
                mesh.TextureID=IMAGE
            end
            mesh:SetAttribute("Kit",k)
            mesh.Parent=g
            count+=1
            local pivot=cf*CFrame.new(xyz(doc.assets[k].origin)*V(sx,sy,sz))
            mesh.PivotOffset=cf:ToObjectSpace(pivot)
            proxy(g,k,pivot,sx,sy,sz)
        end
    end
    for key,node in doc.groups do
        local base=key:sub(1,4)=="Base"
        local g=groups[(if base then "Bases/" else "StageBarriers/")..key]
        local cf=pose(table.unpack(node))
        g.WorldPivot=cf
        if base then
            g:SetAttribute("SlotCount",doc.slotCount)
            g:SetAttribute("Index",tonumber(key:sub(-2)))
            disk(g,"TerraceFloor",cf*CFrame.new(0,.29,0),29.24,.8)
            disk(g,"PadFloor",cf*CFrame.new(0,1.68,0),13.12,2)
            for i=1,4 do
                local h=i*.34
                simple(g,"Step"..i,cf*CFrame.new(0,.68+h/2,15.7-(i-1)*.89),V(8.4,h,1.27),true)
            end
            for i=1,doc.slotCount do
                local slot=g:FindFirstChild(string.format("PetSlot%02d",i))
                assert(slot,"Missing pet slot")
                slot:SetAttribute("SlotIndex",i)
            end
            assert(g.LaunchPad and g.UsernameSign and g.RocketOrigin and g.Spawn)
            if LIGHT_MARKERS then
                for _,side in {-1,1} do
                    glow(g,"Guide",cf*CFrame.new(10.86*side,26,-20.68),V(.28,3.68,.08),Color3.fromRGB(100,229,255))
                end
            end
        else
            g:SetAttribute("Tier",tonumber(key:sub(-2)))
            anchor(g,"FlightCenter",cf)
        end
    end
    local nav=anchor(map,"MenuCameraAnchor",CFrame.lookAt(OFFSET+xyz(doc.camera.eye),OFFSET+xyz(doc.camera.lookAt)))
    nav:SetAttribute("FieldOfView",doc.camera.fieldOfView)
    map.WorldPivot=CFrame.new(OFFSET)
    local recording=History:TryBeginRecording("BuildStarfallGrove")
    map.Parent=workspace
    if recording then History:FinishRecording(recording,Enum.FinishRecordingOperation.Commit) end
    Selection:Set({map})
    print("Starfall Grove: "..count.." visual instances. Source kit retained; move it to ServerStorage.")
end
local selected=Selection:Get()
assert(#selected==1,"Select the imported StarfallKit model")
local file=game:GetService("StudioService"):PromptImportFileAsync({"json"})
if file then assemble(selected[1],Http:JSONDecode(file:GetBinaryContents())) end
