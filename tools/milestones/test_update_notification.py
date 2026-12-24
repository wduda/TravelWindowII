"""Exercise the real update window with simulated LOTRO controls and versions."""

import unittest
from pathlib import Path

from lotro_test_environment import create_environment, execute_source

root = Path(__file__).resolve().parents[2]


def make_window(language, mini=0):
    lua = create_environment(root, language=language)
    execute_source(lua, root, "src/ChangelogData.lua")
    execute_source(lua, root, "src/UpdateNotificationWindow.lua")
    lua.globals().Settings.useMinWindow = mini
    lua.execute("""
Turbine.UI.Lotro.CheckBox = class(Turbine.UI.Control)
function Turbine.UI.Lotro.CheckBox:SetChecked(value) self.checked = value end
function Turbine.UI.Lotro.CheckBox:IsChecked() return self.checked end
TravelWindowII.src.UpdateNotificationWindow = UpdateNotificationWindow
Plugins = {["Travel Window II"] = {GetVersion = function() return "v5.0.0" end}}
Settings.lastLoadedVersion = "v4.12.0"
Settings.hideUpdateNotify = 0
AccountSettingsStrings = {}
ShowUpdateNotification(false)
""")
    return lua


class UpdateNotificationTests(unittest.TestCase):
    def test_upgrades_in_each_ui_language(self):
        for language in ("English", "German", "French", "Spanish", "Russian"):
            with self.subTest(language=language):
                lua = make_window(language)
                text = lua.eval("update.textBox:GetText()")
                current, older = text.split("== v4.13.0 ==")
                self.assertTrue(current.startswith("== v5.0.0 =="))
                self.assertIn(lua.eval("LC.milestoneTitle"), current)
                self.assertIn("/trav milestones", current)
                self.assertIn("feat: added Mordor", older)
                self.assertNotIn("== v4.12.0 ==", older)
                lua.execute("""
for _, entry in ipairs(ChangelogData) do
    if GetVersionNumber(entry.version) < GetVersionNumber("v5.0.0") then break end
    for _, change in ipairs(entry.changes) do
        local text = SelectLCText(change)
        local prefix = change.EN:match("^(%a+): ")
        assert(LC.updateCategory[prefix])
        assert(type(text) == "string" and text:match("^" .. prefix .. ": %S"))
        if GLocale ~= Turbine.Language.English then assert(text ~= change.EN) end
    end
end
""")
                for tag in ("major", "feat", "fix"):
                    self.assertIn("- " + lua.globals().LC.updateCategory[tag], current)

    def test_missing_and_blank_translations_fall_back_individually(self):
        lua = make_window("German")
        lua.execute("""
ChangelogData = {{version = "v5.0.0", changes = {
    {EN = "major: missing"},
    {EN = "feat: blank", DE = "  "},
    {EN = "fix: translated", DE = "fix: übersetzt"},
}}}
""")
        self.assertEqual(
            lua.eval("update:FormatChangelog('v4.13.0', 'v5.0.0')"),
            "== v5.0.0 ==\n- major: missing\n- feat: blank\n- Korrektur: übersetzt\n",
        )

    def test_hidden_notifications_can_still_be_opened_manually(self):
        lua = make_window("Spanish")
        lua.execute("""
update.hideCheck:SetChecked(true)
update.remindButton.Click()
ShowUpdateNotification(false)
""")
        self.assertIsNone(lua.globals().update)
        lua.execute("ShowUpdateNotification(true)")
        self.assertIn(lua.eval("LC.milestoneTitle"), lua.eval("update.textBox:GetText()"))

    def test_reminder_close_and_manual_reopen_in_mini_view(self):
        lua = make_window("French", mini=1)
        original = lua.eval("update.textBox:GetText()")
        lua.execute("update.remindButton.Click()\nShowUpdateNotification(false)")
        self.assertEqual(lua.eval("update.textBox:GetText()"), original)
        lua.execute("update.closeButton.Click()\nShowUpdateNotification(false)")
        self.assertIsNone(lua.globals().update)
        lua.execute("ShowUpdateNotification(true)")
        self.assertEqual(
            lua.eval("update.textBox:GetText()").strip(),
            original.split("== v4.13.0 ==")[0].strip(),
        )
