-- Run from the distribution root with Lua 5.3+ or texlua. Minimal engine double only.
local mt={}
mt.__index=mt
function mt.__add(a,b) return setmetatable({X=a.X+b.X,Y=a.Y+b.Y,Z=a.Z+b.Z},mt) end
function mt.__sub(a,b) return setmetatable({X=a.X-b.X,Y=a.Y-b.Y,Z=a.Z-b.Z},mt) end
function mt.__mul(a,b) return a end
function mt:IsA(t) return self.kind==t or (t=='BasePart' and self.kind=='Part') end
function mt:Clone() return Instance.new(self.kind) end
function mt:GetDescendants() return self.children end
function mt:FindFirstChildWhichIsA() return self.children[1] end
function mt:GetScale() return 1 end
function mt:ScaleTo(t) self.scale=t end
function mt:PivotTo(t) self.pivot=t end
function mt:GetPivot() return self.pivot end
function mt:GetBoundingBox() return {Position=Vector3.new(0,2,0)},Vector3.new(9,4,4) end
function mt:FindFirstChild(n) return self[n] end
function mt:SetAttribute(n,x) self[n]=x end
function mt:Destroy() self.Parent=nil end
function mt.__newindex(s,k,v)
 if k=='Parent' and v then table.insert(v.children,s) end
 rawset(s,k,v)
end
Instance={new=function(t)return setmetatable({kind=t,children={}},mt)end}
Vector3={new=function(x,y,z)return setmetatable({X=x,Y=y,Z=z},mt)end}
CFrame={new=function(x,y,z) local frame=Vector3.new(x,y,z) frame.Position=Vector3.new(x,y,z) return frame end,Angles=Vector3.new}
Color3={fromRGB=Vector3.new}
workspace=Instance.new('Workspace')
local storage=Instance.new('ServerStorage')
game={GetService=function(_,key)assert(key=='ServerStorage') return storage end}
local path='payload/gamekit/example/src/'
local config=dofile(path..'shared/Catalog.luau')
local props=dofile(path..'server/PropSpawner.luau')
script={Parent={PropSpawner=props}}
require=function(t) return t end
local market=dofile(path..'server/Market.luau')
local a=market.start(config)
assert(a.VisualSource=='Fallback' and market.start(config)==a and #a.children[1].children==13)
market.stop()
assert(a.Parent==nil)
local templates=Instance.new('Folder')
local original=Instance.new('Part')
templates.HarborStall=original
storage.GameKitTemplates=templates
local b=market.start(config)
assert(b.VisualSource=='Imported' and b.children[1].children[1]~=original)
assert(b.children[1].children[1].Anchored and not b.children[1].children[1].CanCollide)
assert(original.Anchored==nil and original.Parent==nil)
market.stop()
workspace[config.runtime]='someone else'
assert(not pcall(market.start,config))
print('PASS fallback, restart, template cloning, isolation and name collision. No real engine or geometry.')
