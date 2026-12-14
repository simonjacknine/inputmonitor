"""Check the optional Gazette integration with the same Lua version as WoW."""
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest

from lupa.lua51 import LuaRuntime

ADDON = Path(__file__).resolve().parents[1] / "InputMonitor"
TOC = (ADDON / "InputMonitor.toc").read_text(encoding="utf-8").splitlines()
LEDGER = json.loads((ADDON.parent / ".gazette/InputMonitor.json").read_text(encoding="utf-8"))


class GazetteTests(unittest.TestCase):
    def test_legacy_markdown_changes_stop_provider_update(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            script = root / "tools/update_gazette.py"
            script.parent.mkdir()
            shutil.copyfile(ADDON.parent / "tools/update_gazette.py", script)
            shutil.copytree(ADDON.parent / ".gazette", root / ".gazette")
            for path in ADDON.parent.glob("CHANGELOG*.md"):
                shutil.copyfile(path, root / path.name)
            (root / "InputMonitor").mkdir()
            generated = root / "raw.lua"
            body = b"local language = GetLocale()\n"
            digest = hashlib.sha256(body).hexdigest()
            generated.write_bytes(f"-- Addon Gazette generated provider v1 / SHA256 {digest}\n".encode() + body)
            command = [sys.executable, script, "--generated", generated]
            subprocess.run(command, check=True)
            log = root / "CHANGELOG.de.md"
            original = LEDGER["entries"][0]["notes"]["deDE"]["changes"][0]["text"]
            log.write_text(log.read_text(encoding="utf-8").replace(original, "Andere Änderung"), encoding="utf-8")
            result = subprocess.run(command, text=True, capture_output=True)
            self.assertNotEqual(result.returncode, 0)
            self.assertIn("CHANGELOG.de.md", result.stderr)
            self.assertIn("1.1.1", result.stderr)

    def load(self, setup="", locale="enUS"):
        lua = LuaRuntime()
        lua.globals().locale = locale
        lua.execute("function GetLocale() return locale end")
        lua.execute(setup)
        lua.execute('assert(loadstring(...))("InputMonitor", {})',
                    (ADDON / "GazetteProvider.lua").read_text(encoding="utf-8"))
        return lua

    def check_translation(self, provider, language):
        history = provider.getReleases(None)
        self.assertEqual(len(history), len(LEDGER["entries"]))
        for index, entry in enumerate(LEDGER["entries"], start=1):
            release = history[index]
            notes = entry["notes"][language]
            self.assertEqual((release.id, release.version), (entry["id"], entry["version"]))
            self.assertEqual(release.date, notes["date"])
            self.assertEqual(release.headline, notes.get("headline"))
            changes = [dict(release.changes[i]) for i in range(1, len(release.changes) + 1)]
            self.assertEqual(changes, notes["changes"])

    def test_toc_and_localized_history_in_both_load_orders(self):
        self.assertIn("## X-AddonGazette: 1", TOC)
        self.assertEqual(TOC.count("GazetteProvider.lua"), 1)
        version = next(line.split()[-1] for line in TOC if line.startswith("## Version:"))
        for locale, language in (("enUS", "enUS"), ("deDE", "deDE"), ("frFR", "frFR"),
                                 ("esES", "esES"), ("esMX", "esES"), ("koKR", "enUS")):
            with self.subTest(locale=locale):
                direct = self.load("""
                    AddonGazette = {apiVersion=1, Register=function(name, value)
                        assert(name == "InputMonitor" and not provider)
                        provider = value
                        return true
                    end}
                """, locale)
                direct.execute("assert(provider and not AddonGazettePendingV1)")
                queued = self.load("""
                    C_AddOns = {DoesAddOnExist=function() return true end,
                                GetAddOnEnableState=function() return 2 end}
                    other = {"Other", {}}
                    AddonGazettePendingV1 = {other}
                """, locale)
                queued.execute("""
                    local queue = AddonGazettePendingV1
                    assert(#queue == 2 and queue[1] == other and queue[2][1] == "InputMonitor")
                    provider = queue[2][2]
                """)
                for lua in (direct, queued):
                    p = lua.globals().provider
                    self.assertEqual(p.schemaVersion, 1)
                    self.assertEqual(p.currentVersion, version)
                    self.assertEqual(p.profile.locale, language)
                    self.assertTrue(p.profile.refreshLocale)
                    self.check_translation(p, language)
                    lua.execute("""
                        local history = provider.getReleases(nil)
                        for id, version in ipairs({"1.1.1", "1.1.2", "1.1.3", "1.1.4", "1.1.5"}) do
                            assert(history[id].id == id and history[id].version == version)
                        end
                        for i, release in ipairs(history) do
                            local batch = provider.getReleases(release.id)
                            assert(#batch == #history - i)
                            for j, later in ipairs(batch) do assert(later.id == history[i+j].id) end
                            assert(#release.changes > 0 and #release.changes == #release.lines)
                            for j, change in ipairs(release.changes) do
                                assert(change.text == release.lines[j])
                            end
                        end
                        local last = history[#history]
                        assert(last.id == provider.currentReleaseId and last.version == provider.currentVersion)
                    """)

    def test_unavailable_or_incompatible_gazette_is_optional(self):
        for setup in (
            "C_AddOns = {DoesAddOnExist=function() return false end}",
            """C_AddOns = {DoesAddOnExist=function() return true end,
                           GetAddOnEnableState=function() return 0 end}""",
            'AddonGazette = {apiVersion=2, Register=function() error("incompatible API") end}',
        ):
            with self.subTest(setup=setup):
                self.load(setup).execute("assert(not AddonGazettePendingV1)")
