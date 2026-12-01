-- luacheck: ignore
-- Minimap button through the vendored LibDBIcon: runs the real libraries and
-- FloLib.lua against frame stubs. lua5.1 tests/minimap.lua (from the addon folder)
local dir = arg[1] or "."

local function newObj(name, parent)
  local o = { scripts = {}, shown = true, points = {}, parent = parent }
  return setmetatable(o, { __index = function(t, k)
    if k == "SetScript" then return function(self, s, f) self.scripts[s] = f end end
    if k == "GetScript" then return function(self, s) return self.scripts[s] end end
    if k == "HookScript" then return function() end end
    if k == "Hide" then return function(self) self.shown = false end end
    if k == "Show" then return function(self) self.shown = true end end
    if k == "IsShown" then return function(self) return self.shown end end
    if k == "SetPoint" then return function(self, ...) self.points = {...} end end
    if k == "GetWidth" or k == "GetHeight" then return function() return 140 end end
    if k == "CreateTexture" or k == "CreateFontString" or k == "CreateAnimationGroup" or k == "CreateAnimation" then return function(self) return newObj(nil, self) end end
    if k == "GetParent" then return function(self) return self.parent end end
    if not k:match("^%u") then return nil end
    if k == "GetName" then return function() return name end end
    return function() end
  end })
end
function CreateFrame(_, name) local f = newObj(name); if name then _G[name] = f end; return f end
Minimap = newObj("Minimap"); UIParent = newObj("UIParent")
GameTooltip = newObj("GameTooltip")
WOW_PROJECT_ID, WOW_PROJECT_MAINLINE = 1, 1
strmatch, wipe = string.match, function(t) for k in pairs(t) do t[k] = nil end return t end
StaticPopupDialogs = {}; GetMinimapShape = nil; GetCursorPosition = function() return 0, 0 end
for _, f in ipairs{ "Libs/LibStub/LibStub.lua", "Libs/CallbackHandler-1.0/CallbackHandler-1.0.lua",
  "Libs/LibDataBroker-1.1/LibDataBroker-1.1.lua", "Libs/LibDBIcon-1.0/LibDBIcon-1.0.lua", "FloLib.lua" } do
  assert(loadfile(dir .. "/" .. f))("FloX", {})
end
local fails = 0
local function check(c, m) print((c and "ok   " or "FAIL ") .. m); if not c then fails = fails + 1 end end
local db = { angle = 200 }  -- saved by 1.55
local clicked, tipped
local b = FloLib_CreateMinimapButton("FloTotemBarMinimapButton", db, 123, function(_, mb) clicked = mb end,
  function(tt) tipped = tt end)
check(db.minimapPos == 200 and db.angle == nil, "1.55 angle moves to minimapPos")
check(b.ldbName == "FloTotemBar", "old frame-name suffix stripped")
local icon = LibStub("LibDBIcon-1.0")
local btn = icon:GetMinimapButton("FloTotemBar")
check(btn ~= nil and _G.LibDBIcon10_FloTotemBar == btn, "LibDBIcon button LibDBIcon10_FloTotemBar exists")
local names = icon:GetButtonList(); check(#names == 1 and names[1] == "FloTotemBar", "listed in GetButtonList (what collectors read)")
btn.scripts.OnClick(btn, "RightButton"); check(clicked == "RightButton", "click reaches the addon")
btn.scripts.OnEnter(btn); check(tipped ~= nil, "tooltip reaches the addon")
db.hide = true; FloLib_UpdateMinimapButton(b); check(not btn.shown, "db.hide hides")
db.hide = nil; FloLib_UpdateMinimapButton(b); check(btn.shown, "shown again")
local b2 = FloLib_CreateMinimapButton("FloTotemBar", db, 123, function() end, function() end)
check(b2.ldbName == "FloTotemBar", "second create doesn't error")
local old = newObj(); old.db = { hide = true }; FloLib_UpdateMinimapButton(old); check(not old.shown, "a 1.55 frame still hides")
print(fails == 0 and "all passed" or (fails .. " failed")); os.exit(fails == 0 and 0 or 1)
