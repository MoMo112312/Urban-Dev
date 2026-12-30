-- Server-owned gameplay adapter, not a replacement save service. See IMPORT.md for transaction boundaries.
local Rules={}
Rules.SpinCost=1000
Rules.Cooldown=600
Rules.HatchWeights={40,25,18,12,5}
Rules.Prizes={
    {cash=1000,weight=36,center=109.8},
    {cash=2500,weight=24,center=217.8},
    {cash=5000,weight=17,center=291.6},
    {cash=10000,weight=12,center=343.8},
    {cash=25000,weight=7,center=18},
    {cash=60000,weight=3,center=36},
    {rocket="Rocket11_NovaPhoenix",weight=1,center=43.2},
}
local bins={"Forest","Cosmic","Volcanic","Aquatic","Cyber","Crystal","Toxic","Electric","Frost","Shadow","Ancient"}
local roster={
    {"Sprout","Leafy","Mossy","Barko","Florax"},
    {"Starlet","Comet","Nebu","Pulsar","Nova"},
    {"Ember","Pyro","Scoria","Magmoid","Ignis"},
    {"Gilly","Coral","Splash","Deepsea","Leviathan"},
    {"Byte","Nano","Vector","Matrix","Cyberon"},
    {"Quartz","Shard","Amethyst","Geode","Prism"},
    {"Slimey","Gunk","Acidon","Venom","Biohazard"},
    {"Spark","Zap","Volt","Tesla","Blitz"},
    {"Shiver","Icicle","Glacio","Blizzard","Frostbite"},
    {"Shade","Gloom","Phantom","Umbra","Eclipse"},
    {"Elder","Runix","Relic","Titan","Zenith"},
}
local rocketIds={"SalvageStar","ApexRider","ZenithXR1","NebulaDreamer","ChronoRupture","EclipseShard",
    "VortexBlade","QuantumLotus","GravityForge","OrbitSerpent","NovaPhoenix"}
Rules.Tiers={}
local tierOf={}
for i,bin in bins do
    local id=string.format("Rocket%02d_%s",i,rocketIds[i])
    local aliens={}
    for j,s in roster[i] do aliens[j]=string.format("Alien%02d_%s",(i-1)*5+j,s) end
    Rules.Tiers[i]={rocket=id,egg=string.format("Egg%02d_%s",i,bin),species=aliens,
        barrier=string.format("StageBarrier%02d",i),source=if i==1 then "Starter" elseif i==11 then "Wheel" else "Market"}
    tierOf[id]=i
end
local wheelWeights={}
local total=0
for i,prize in Rules.Prizes do
    assert(prize.weight>0 and prize.weight%1==0)
    assert((prize.cash and prize.cash>=1000 and prize.cash<=60000) or prize.rocket==Rules.Tiers[11].rocket)
    total+=prize.weight
    wheelWeights[i]=prize.weight
end
assert(total==100 and Rules.Prizes[7].weight==1)
local rng=Random.new()
local function roll(weights)
    assert(game:GetService("RunService"):IsServer(),"Only the server rolls rewards")
    local ticket=rng:NextInteger(1,100)
    for i,w in weights do
        ticket-=w
        if ticket<=0 then return i end
    end
    error("Invalid ticket weights")
end
-- Use the trusted equipped template ID after ownership checks. Store this plan once per launch.
function Rules.Plan(verifiedRocketId)
    assert(game:GetService("RunService"):IsServer())
    local tier=assert(tierOf[verifiedRocketId],"Unknown rocket")
    local row=Rules.Tiers[tier]
    return {tier=tier,barrier=row.barrier,egg=row.egg,count=rng:NextInteger(1,4)}
end
-- Consume a single verified, saved egg in the same server transaction as the species grant.
function Rules.Hatch(savedEggId)
    for _,row in Rules.Tiers do
        if row.egg==savedEggId then
            return row.species[roll(Rules.HatchWeights)]
        end
    end
    error("Unknown egg")
end
-- Pass a private, writable per-player draft (including a copied RocketIds table).
-- The server caller must serialize changes and save before notifying the client.
function Rules.TrySpin(draft,expectedSerial)
    assert(game:GetService("RunService"):IsServer())
    local now=os.time()
    if expectedSerial~=draft.SpinSerial then return nil,"Stale" end
    if now<draft.NextSpin then return nil,"Cooldown" end
    if draft.Cash<Rules.SpinCost then return nil,"Cash" end
    local i=roll(wheelWeights)
    local prize=Rules.Prizes[i]
    draft.Cash+= (prize.cash or 0)-Rules.SpinCost
    if prize.rocket then
        draft.RocketIds[prize.rocket]=true
        draft.PhoenixWins=(draft.PhoenixWins or 0)+1
    end
    draft.NextSpin=now+Rules.Cooldown
    draft.SpinSerial+=1
    draft.LastPrize=i
    return i
end
return Rules
