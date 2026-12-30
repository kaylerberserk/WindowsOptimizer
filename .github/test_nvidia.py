import json
from pathlib import Path
import shutil
import subprocess
import unittest
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
PROFILE = ROOT / "Tools/NVIDIA Inspector/Kaylers_profile.nip"


class NvidiaTests(unittest.TestCase):
    def test_power_and_retired_settings(self):
        profiles = ET.parse(PROFILE).findall("Profile")
        self.assertEqual([p.findtext("ProfileName") for p in profiles], ["Base Profile"])
        settings = {}
        for row in profiles[0].findall("Settings/ProfileSetting"):
            setting = int(row.findtext("SettingID"))
            self.assertNotIn(setting, settings)
            self.assertEqual(row.findtext("ValueType"), "Dword")
            settings[setting] = int(row.findtext("SettingValue"))
        self.assertEqual(settings[274197361], 1)
        retired = json.loads((ROOT / ".github/nvidia-retired.json").read_text())
        for removed_id in (390467, 8102046, 277041152, 11041231, 13510289):
            self.assertNotIn(removed_id, settings)
            self.assertIn(f"nip:{removed_id}", retired)
        self.assertFalse(set(retired).intersection(f"nip:{k}" for k in settings))

    @unittest.skipUnless(shutil.which("pwsh"), "PowerShell required")
    def test_profile_parsing(self):
        batch = (ROOT / "All in One.cmd").read_text(encoding="ascii")
        code = "\n".join(line[8:] for line in batch.splitlines() if line.startswith("::NPIPS "))
        decision = code[code.index("[xml]$xml="):code.index("$assembly=")]
        test = r"""
$ErrorActionPreference='Stop'
$nip='Tools/NVIDIA Inspector/Kaylers_profile.nip'
""" + decision + r"""
if($powerId -ne 274197361 -or $targets[$powerId] -ne 1){throw 'powerId missing'}
foreach($removed in 390467,8102046,277041152,11041231,13510289){
    if($targets.ContainsKey([uint32]$removed)){throw "retired $removed still present"}
}
"""
        subprocess.run(["pwsh", "-NoProfile", "-Command", test], cwd=ROOT, check=True)
