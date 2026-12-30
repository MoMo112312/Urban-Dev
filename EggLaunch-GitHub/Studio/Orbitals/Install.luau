-- Command Bar, Edit mode. Select the imported OrbitalsKit Model, then choose Parts.json.
local IMAGE = "" -- set to rbxassetid://<your uploaded Orbitals.png image ID> only if needed
local Selection=game:GetService("Selection")
local RS=game:GetService("ReplicatedStorage")
local History=game:GetService("ChangeHistoryService")
assert(not game:GetService("RunService"):IsRunning(),"Stop Play first")
assert(not RS:FindFirstChild("Orbitals"),"Move or rename the existing Orbitals library before installing")
local source=Selection:Get()
assert(#source==1,"Select just the imported, unmerged kit Model")
local file=game:GetService("StudioService"):PromptImportFileAsync({"json"})
if not file then return end
local doc=game:GetService("HttpService"):JSONDecode(file:GetBinaryContents())
assert(doc.unit=="stud" and #doc.assets==84,"Choose the Orbitals Studio/Parts.json file")
local lib={}
for _,o in source[1]:GetDescendants() do
    if o:IsA("MeshPart") then
        local id=o.Name:gsub("^.+:",""):gsub("%.0%d%d$","")
        lib[id]=o
        if o.Parent~=source[1] and o.Parent:IsA("Model") then lib[o.Parent.Name]=lib[o.Parent.Name] or o end
    end
end
local function new(class,name,parent)
    local o=Instance.new(class) o.Name=name o.Parent=parent return o
end
local function v(t) return Vector3.new(t[1],t[2],t[3]) end
local library=new("Folder","Orbitals",nil)
for _,folder in {"Rockets","Aliens","Eggs"} do new("Folder",folder,library) end
local wheel=new("Model","Wheel",library)
for _,asset in doc.assets do
    local model=if asset.kind=="Wheel" then wheel else new("Model",asset.id,library[asset.kind])
    if model~=wheel then
        for _,field in {"tier","display","chance","source","stage"} do model:SetAttribute(field,asset[field]) end
    end
    for _,part in asset.parts do
        local template=assert(lib[part.name],"Missing "..part.name..": check imported mesh names and keep separate parts")
        local m=template:Clone()
        m.Name=if model==wheel then asset.display else part.name:match("([^_]+)$")
        m.Anchored=true m.CanCollide=false m.CanTouch=false m.CanQuery=false
        m.Size=v(part.size)
        m.CFrame=CFrame.new(v(part.center))
        m.PivotOffset=CFrame.new(v(part.pivot)-v(part.center))
        if IMAGE~="" then
            local appearance=m:FindFirstChildOfClass("SurfaceAppearance")
            if appearance then appearance:Destroy() end
            m.TextureID=IMAGE
        end
        m.Parent=model
    end
    if model~=wheel then model.WorldPivot=CFrame.identity end
end
local phoenix=library.Rockets.Rocket11_NovaPhoenix:Clone()
phoenix.Name="Showcase"
phoenix:ScaleTo(.54)
phoenix:PivotTo(CFrame.new(15.84,5.86,-.8))
phoenix.Parent=wheel
wheel.WorldPivot=CFrame.identity
wheel:SetAttribute("Cost",doc.wheel.price)
wheel:SetAttribute("Cooldown",doc.wheel.cooldown)
local recording=History:TryBeginRecording("ImportOrbitals")
library.Parent=RS
if recording then History:FinishRecording(recording,Enum.FinishRecordingOperation.Commit) end
Selection:Set({library})
print("Orbitals templates installed in ReplicatedStorage. The source tray may now be moved to ServerStorage.")
