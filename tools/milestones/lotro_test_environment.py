"""Fresh Lua 5.1 environments with real skill definitions and in-memory APIs."""

import tomllib

from lupa.lua51 import LuaRuntime, lua_type


def execute_source(lua, root, name):
    lua.execute((root / name).read_text(encoding="utf-8-sig"), name=name)


def compile_sources(root):
    lua = LuaRuntime()
    compile_lua = lua.eval(
        "function(source, name) return assert(loadstring(source, name)) end"
    )
    sources = list((root / "src").rglob("*.lua"))
    for source in sources:
        compile_lua(source.read_text(encoding="utf-8-sig"), str(source))
    print(f"Lua 5.1 syntax: {len(sources)} files passed")


def copy_lua(value):
    if lua_type(value) == "table":
        return {key: copy_lua(item) for key, item in value.items()}
    return value


def create_environment(root, disk=None, language="English"):
    lua = LuaRuntime(unpack_returned_tuples=True)
    execute_source(lua, root, "src/OldTurbineUtil/Class.lua")
    lua.execute(UI_STUBS, (root / "src/utils/UI.lua").read_text(encoding="utf-8-sig"))
    execute_source(lua, root, "src/__init__.lua")
    lua.globals().clientItemName = {
        "English": "Mushroom",
        "German": "Pilz",
        "French": "Champignon",
        "Spanish": "Hongo",
        "Russian": "Гриб",
    }[language]
    lua.execute("""
PlayerAlignment, PlayerClass, PlayerRaceKey = Turbine.Gameplay.Alignment.FreePeople, 0, 1
""")
    for name in [
        "SettingsManager",
        "IndexedDictionary",
        "LocaleStrings",
        "TravelDictionary",
        "LocaleData",
        "SkillData",
    ]:
        execute_source(lua, root, f"src/{name}.lua")
    lua.execute("""
TravelInfo = TravelDictionary()
TravelInfo:SetSkillLabels()
function shortcutFor(definition, found)
    local shortcut = {skill = definition, found = found == true,
        kind = Turbine.UI.Lotro.ShortcutType.Skill,
        GetName = function(self) return self.skill.name end,
        GetData = function(self) return self.skill.id end}
    definition.shortcut = shortcut
    return shortcut
end
TravelShortcuts = {}
for _, definition in ipairs(TravelInfo.gen.skills) do
    if definition.milestoneSlot == 1 or definition.milestoneSlot == 3 then
        table.insert(TravelShortcuts, shortcutFor(definition, true))
    end
end
""")
    for name in [
        "EuroNormalize",
        "MilestoneData",
        "MilestoneLocation",
        "MilestoneNames",
        "MilestoneTracking",
    ]:
        execute_source(lua, root, f"src/{name}.lua")
    if disk is not None:
        lua.globals().disk = lua.table_from(disk, recursive=True)
    lua.execute(PLUGIN_DATA_STUBS)
    for name in ["TravelShortcut", "TravelWindow", "MilestoneStore", "MilestoneWindow"]:
        execute_source(lua, root, f"src/{name}.lua")
    lua.execute("TravelWindowII.src.MilestoneWindow = MilestoneWindow")
    return lua


def check_skill_metadata(root, lua):
    data = tomllib.loads(
        (root / "data/skill_input.toml").read_text(encoding="utf-8-sig")
    )
    expected = {
        int(item["id"], 16): item["milestoneSlot"]
        for item in data["gen"]
        if "milestoneSlot" in item
    }
    actual = {
        int(item.id, 16): item.milestoneSlot
        for item in lua.globals().TravelInfo.gen.skills.values()
        if item.milestoneSlot is not None
    }
    assert expected and expected == actual
    assert len(set(actual.values())) == len(actual)
    for skill_id, slot in actual.items():
        assert lua.globals().MilestoneTracking.GetSlotById(skill_id) == slot
    for item in data["ignore"]:
        assert lua.globals().MilestoneTracking.GetSlotById(item["id"]) is None


def load_main(lua, root):
    """Load the actual entry point with unrelated boot services stubbed."""
    lua.execute(r"""
local shortcuts, windowClass = TravelShortcuts, TravelWindow
Player.GetClass = function() return 0 end
Player.GetAlignment = function() return Turbine.Gameplay.Alignment.FreePeople end
Player.GetRace = function() return 1 end
Turbine.Gameplay.LocalPlayer = {GetInstance = function() return Player end}
Turbine.ShellCommand = function() return {} end
Turbine.Shell.AddCommand = function() end
function SetPlayerRaceKey() end
function LoadSettings() end
function ShowUpdateNotification() end
function CreatePluginOptionsPanel() end
function InitShortcuts() TravelShortcuts = shortcuts end
local function ignoreLabelRefresh() end
TravelWindowII.src.OptionsWindow = function() return {Panel = {ReloadLabels = ignoreLabelRefresh}} end
TravelWindowII.src.TravelButton = function() return {} end
LC.help = ""
TravelWindow = function()
    return {ReloadLabels = windowClass.ReloadLabels,
        ListTab = {ReloadLabels = ignoreLabelRefresh},
        PullTab = {pulldown = {ReloadLabels = ignoreLabelRefresh}}}
end
savedWindowClass = windowClass
plugin, Plugins = {}, {["Travel Window II"] = {}}
settingsSaves, accountSaves = 0, 0
function SaveSettings() settingsSaves = settingsSaves + 1 end
function SaveSettingsStrings() accountSaves = accountSaves + 1 end
""")
    execute_source(lua, root, "src/utils/Callbacks.lua")
    execute_source(lua, root, "src/Main.lua")
    lua.execute("TravelWindow = savedWindowClass")


UI_STUBS = r"""
-- Keep the UI helpers in their own package so calls from src must qualify them.
local uiSource = ...
function import(name)
    if name == "TravelWindowII.src.utils.UI" then
        local utils = setmetatable({}, {__index = _G})
        TravelWindowII.src.utils = utils
        setfenv(assert(loadstring(uiSource, name)), utils)()
    end
end
now = 100
messages = {}
local base = {}
function base:Constructor() end
function base:SetVisible(value)
    local changed = self.visible ~= value
    self.visible = value
    if changed and self.VisibleChanged then self:VisibleChanged() end
end
function base:IsVisible() return self.visible end
function base:SetParent(value)
    self.parent = value
    if value then value.children = value.children or {} table.insert(value.children, self) end
    if value == nil then self.detachCount = (self.detachCount or 0) + 1 end
end
function base:SetWantsUpdates(value) self.updating = value end
function base:SetEnabled(value) self.enabled = value end
function base:SetMouseVisible(value) self.mouseVisible = value end
function base:SetOpacity(value) self.opacity = value end
function base:SetZOrder(value) self.zOrder = value end
function base:SetShortcut(value) self.shortcut = value end
function base:SetText(value) self.text = value end
function base:GetText() return self.text end
function base:SetPosition(x, y) self.left, self.top = x, y end
function base:GetPosition() return self.left, self.top end
function base:GetWidth() return self.width end
function base:GetHeight() return self.height end
function base:SetSize(width, height)
    local changed = width ~= self.width or height ~= self.height
    self.width, self.height = width, height
    if changed and self.SizeChanged then self:SizeChanged() end
end
function base:SetBackColor(value) self.backColor = value end
setmetatable(base, {__index = function(_, key)
    if string.sub(key, 1, 3) == 'Set' then return function() end end
end})
local window = class(base)
function window:Close() self:SetVisible(false) end
local widget = class(base)
local listBox = class(base)
function listBox:Constructor() self.items = {} end
function listBox:AddItem(item) table.insert(self.items, item) end
function listBox:SetVerticalScrollBar(scrollbar) self.scrollbar = scrollbar end
local nativeShortcut = class(base)
function nativeShortcut:Constructor(kind, data) self.kind, self.data = kind, data end
function nativeShortcut:GetData() return self.data end
function nativeShortcut:GetItem()
    return {GetItemInfo = function()
        return {GetName = function() return clientItemName end}
    end}
end
function nativeShortcut:SetData(data) self.data = data end
Turbine = {
    -- Distinct fixture values, not claims about current-client enum numbers.
    ChatType = {Error = 9000, PlayerCombat = 9001, Standard = 9002, Say = 9003, Tell = 9004,
        Fellowship = 9005, Kinship = 9006, World = 9007, Advancement = 9008,
        Officer = 9009, Tribe = 9010, Raid = 9011, Regional = 9012, LFF = 9013,
        Trade = 9014, UserChat1 = 9015, UserChat2 = 9016, UserChat3 = 9017,
        UserChat4 = 9018, UserChat5 = 9019, UserChat6 = 9020, UserChat7 = 9021,
        UserChat8 = 9022, OOC = 9023, Emote = 9024, Roleplay = 9025, Advice = 9026},
    Language = {English = 1, German = 2, French = 3, Spanish = 4, Russian = 5},
    Engine = {GetGameTime = function() return now end},
    Gameplay = {Alignment = {FreePeople = 1}, Class = {Hunter = 1, Warden = 2, Mariner = 3}},
    Chat = {},
    Shell = {WriteLine = function(message) table.insert(messages, message) end},
    UI = {
        Window = window, Control = widget, Label = widget, ListBox = listBox,
        Color = function(a, r, g, b) return {alpha = b ~= nil and a or 1} end,
        Display = {GetSize = function() return 1920, 1080 end,
            GetWidth = function() return 1920 end, GetHeight = function() return 1080 end},
        EdgeAttachmentType = {Same = 1, Opposite = 2},
        MouseButton = {Left = 1, Right = 2},
        ContentAlignment = {MiddleCenter = 1, MiddleLeft = 2, TopLeft = 3},
        Orientation = {Vertical = 1},
        Lotro = {Window = class(window), Quickslot = widget, Font = {TrajanPro15 = 1, Verdana14 = 2},
            TextBox = widget, ScrollBar = widget, Button = widget,
            ShortcutType = {Alias = 1, Skill = 2, Item = 3}, Shortcut = nativeShortcut}
    }
}
Settings = {useMinWindow = 0}
TravelDebugEnabled = false
Player = {GetName = function() return 'DifferentPlayer' end}
TravelWindowII = {src = {}}
"""

PLUGIN_DATA_STUBS = r"""
function copy(value)
    if type(value) ~= 'table' then return value end
    local result = {}
    for key, item in pairs(value) do result[key] = copy(item) end
    return result
end
disk, ioCalls, loads, writes = disk or {}, {}, {}, {}
expectedStoreKey = 'TravelWindowII_Milestones'
character, loadMode, saveMode = 'Alpha', 'immediate', 'immediate'
nameLoadMode, nameSaveMode = 'callback', 'immediate'
Turbine.DataScope = {Character = 'Character', Account = 'Account', Server = 'Server'}
Turbine.PluginData = {}
local function namespace(name)
    disk[name] = disk[name] or {}
    return disk[name]
end
function Turbine.PluginData.Load(scope, key, callback)
    assert((scope == 'Character' and key == expectedStoreKey) or
        (scope == 'Account' and key == 'TravelWindowII_MilestoneNames'))
    table.insert(ioCalls, {kind = 'load', character = character, scope = scope, key = key})
    local mode = scope == 'Account' and nameLoadMode or loadMode
    if mode == 'throw' then error('load failure') end
    local target = scope == 'Account' and '__account' or character
    local data = copy(namespace(target)[key])
    if mode == 'deferred' then
        table.insert(loads, {callback = callback, data = data})
        return nil
    elseif mode == 'callback' then
        callback(data)
        return nil
    elseif mode == 'both' then
        callback(data)
    end
    return data
end
function Turbine.PluginData.Save(scope, key, data, callback)
    assert((scope == 'Character' and key == expectedStoreKey) or
        (scope == 'Account' and key == 'TravelWindowII_MilestoneNames'))
    table.insert(ioCalls, {kind = 'save', character = character, scope = scope, key = key, data = copy(data)})
    local mode = scope == 'Account' and nameSaveMode or saveMode
    if mode == 'fail' then callback(false, 'save failure'); return end
    local target = scope == 'Account' and '__account' or character
    local operation = {character = target, key = key, data = copy(data), callback = callback}
    if mode == 'deferred' or mode == 'deferredThrow' then
        table.insert(writes, operation)
        if mode == 'deferredThrow' then error('dispatch outcome unknown') end
    else
        namespace(target)[key] = copy(data)
        callback(true)
    end
end
function finishLoad()
    local operation = table.remove(loads, 1)
    operation.callback(copy(operation.data))
end
function finishWrite(succeeded)
    local operation = table.remove(writes, 1)
    if succeeded then namespace(operation.character)[operation.key] = copy(operation.data) end
    operation.callback(succeeded, succeeded and nil or 'deferred failure')
    return operation
end
function count(kind, scope)
    local result = 0
    for _, call in ipairs(ioCalls) do if call.kind == kind and call.scope == (scope or 'Character') then result = result + 1 end end
    return result
end
function verifyNumericWire(value)
    for key, item in pairs(value) do
        assert(type(key) == 'string')
        if type(item) == 'table' then verifyNumericWire(item)
        elseif type(item) == 'string' then assert(string.match(item, '^[0-9]+$'))
        else assert(type(item) == 'boolean') end
    end
end
"""
