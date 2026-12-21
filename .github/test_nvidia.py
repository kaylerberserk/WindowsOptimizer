import json
from pathlib import Path
import shutil
import subprocess
import unittest
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
PROFILE = ROOT / "Tools/NVIDIA Inspector/Kaylers_profile.nip"


class NvidiaTests(unittest.TestCase):
    def test_ultra_and_retired_settings(self):
        profiles = ET.parse(PROFILE).findall("Profile")
        self.assertEqual([p.findtext("ProfileName") for p in profiles], ["Base Profile"])
        settings = {}
        for row in profiles[0].findall("Settings/ProfileSetting"):
            setting = int(row.findtext("SettingID"))
            self.assertNotIn(setting, settings)
            self.assertEqual(row.findtext("ValueType"), "Dword")
            settings[setting] = int(row.findtext("SettingValue"))
        self.assertEqual([settings[k] for k in (390467, 8102046, 277041152)], [2, 1, 1])
        retired = json.loads((ROOT / ".github/nvidia-retired.json").read_text())
        self.assertFalse(set(retired).intersection(f"nip:{k}" for k in settings))

    @unittest.skipUnless(shutil.which("pwsh"), "PowerShell required")
    def test_group_conflicts(self):
        batch = (ROOT / "All in One.cmd").read_text(encoding="ascii")
        code = "\n".join(line[8:] for line in batch.splitlines() if line.startswith("::NPIPS "))
        decision = code[code.index("[xml]$xml="):code.index("$assembly=")]
        test = r"""
$ErrorActionPreference='Stop'
$nip='Tools/NVIDIA Inspector/Kaylers_profile.nip'
""" + decision + r"""
$receipt=[pscustomobject]@{Saved=$null}
$receipt | Add-Member ScriptMethod GetValue {param($key) $this.Saved}
$custom=@{}
if(Test-LatencyConflict $custom $receipt){throw 'fresh'}
foreach($id in $ultra){
    $custom[$id]=0
    if(-not (Test-LatencyConflict $custom $receipt)){throw 'override'}
    $custom[$id]=$targets[$id]
}
if(Test-LatencyConflict $custom $receipt){throw 'already ultra'}
$custom[$ultra[0]]=1
if(-not (Test-LatencyConflict $custom $receipt)){throw 'manual on'}
$receipt.Saved='1'
if(Test-LatencyConflict $custom $receipt){throw 'managed on'}
"""
        subprocess.run(["pwsh", "-NoProfile", "-Command", test], cwd=ROOT, check=True)
