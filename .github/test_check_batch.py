import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

CHECK = Path(__file__).resolve().parent / "check-batch.py"


class CheckBatchTests(unittest.TestCase):
    def _run(self, payload: bytes) -> subprocess.CompletedProcess:
        with tempfile.TemporaryDirectory(prefix="winopt-check-") as td:
            p = Path(td) / "sample.cmd"
            p.write_bytes(payload)
            return subprocess.run(
                [sys.executable, "-B", str(CHECK), str(p)],
                capture_output=True,
                text=True,
            )

    def test_valid_batch_passes(self):
        res = self._run(
            b"@echo off\r\n"
            b"rem goto :NOWHERE\r\n"
            b":: call :MISSING\r\n"
            b"echo goto :FAKE\r\n"
            b"set X=call :NOPE\r\n"
            b"goto :STEP\r\n"
            b":STEP\r\n"
            b"echo step\r\n"
            b":FALLTHROUGH\r\n"
            b"exit /b 0\r\n"
        )
        self.assertEqual(res.returncode, 0, res.stdout)
        self.assertIn("[OK] labels:", res.stdout)

    def test_bare_lf_and_bare_cr_return_42(self):
        self.assertEqual(self._run(b"@echo off\nexit /b 0\n").returncode, 42)
        self.assertEqual(self._run(b"@echo off\rexit /b 0\r\n").returncode, 42)

    def test_non_ascii_and_nul_return_44(self):
        self.assertEqual(self._run(b"@echo off\r\nrem caf\xc3\xa9\r\n").returncode, 44)
        self.assertEqual(self._run(b"@echo off\r\n\x00\r\n").returncode, 44)

    def test_duplicate_missing_and_unreachable_labels_fail(self):
        dup = self._run(b"@echo off\r\ngoto :A\r\n:A\r\n:A\r\nexit /b 0\r\n")
        self.assertEqual(dup.returncode, 1)
        self.assertIn("duplicate label", dup.stdout)

        miss = self._run(b"@echo off\r\ngoto :MISSING\r\n")
        self.assertEqual(miss.returncode, 1)
        self.assertIn("does not exist", miss.stdout)

        unreach = self._run(b"@echo off\r\nexit /b 0\r\n:DEAD\r\nexit /b 0\r\n")
        self.assertEqual(unreach.returncode, 1)
        self.assertIn("unreachable", unreach.stdout)

        dyn = self._run(b"@echo off\r\ngoto :%TARGET%\r\n")
        self.assertEqual(dyn.returncode, 1)
        self.assertIn("dynamic goto target", dyn.stdout)

        bar = self._run(b"@echo off\r\nset /a \"X_TOTAL=3\"\r\ncall :MOVE\r\ncall :MOVE\r\nexit /b 0\r\n:MOVE\r\nset /a \"X_STEP+=1\"\r\nexit /b 0\r\n")
        self.assertEqual(bar.returncode, 1)
        self.assertIn("set X_TOTAL=2", bar.stdout)

    def test_unreadable_file_returns_43(self):
        res = subprocess.run(
            [sys.executable, "-B", str(CHECK), "/nonexistent/winopt/missing.cmd"],
            capture_output=True,
            text=True,
        )
        self.assertEqual(res.returncode, 43)

    def test_line_exceeding_cmd_limit_fails(self):
        res = self._run(b"@echo off\r\necho " + b"a" * 8200 + b"\r\n")
        self.assertEqual(res.returncode, 1)
        self.assertIn("exceeds cmd.exe limit", res.stdout)

    def test_block_structure_checks(self):
        good = self._run(
            b"@echo off\r\n"
            b'if "1"=="1" (\r\n'
            b"  echo value ^(ok^)\r\n"
            b"  rem safe (comment)\r\n"
            b")\r\n"
            b"exit /b 0\r\n"
        )
        self.assertEqual(good.returncode, 0, good.stdout)
        self.assertIn("[OK] structure:", good.stdout)

        orphan = self._run(b"@echo off\r\necho hi\r\n)\r\n")
        self.assertEqual(orphan.returncode, 1)
        self.assertIn("orphan ')'", orphan.stdout)

        unclosed = self._run(b'@echo off\r\nif "1"=="1" (\r\n  echo hi\r\n')
        self.assertEqual(unclosed.returncode, 1)
        self.assertIn("unclosed block", unclosed.stdout)

        label_in_block = self._run(b'@echo off\r\nif "1"=="1" (\r\n:BAD\r\n  echo hi\r\n)\r\n')
        self.assertEqual(label_in_block.returncode, 1)
        self.assertIn("inside parenthesized block", label_in_block.stdout)

        unsafe_echo = self._run(b'@echo off\r\nif "1"=="1" (\r\n  echo value (bad)\r\n)\r\n')
        self.assertEqual(unsafe_echo.returncode, 1)
        self.assertIn("unescaped ')' in echo", unsafe_echo.stdout)

        unsafe_colon_comment = self._run(b'@echo off\r\nif "1"=="1" (\r\n  :: note (bad)\r\n)\r\n')
        self.assertEqual(unsafe_colon_comment.returncode, 1)
        self.assertIn("unescaped ')' in :: comment", unsafe_colon_comment.stdout)

    def test_payload_interface_checks(self):
        good = self._run(
            b"@echo off\r\n"
            b"powershell -Command \"$c=@(foreach($l in $x){if($l.StartsWith('::DEMOPS ')){$l.Substring(9)}});if($c[-1] -ne 'exit 0'){exit 1}\"\r\n"
            b"exit /b 0\r\n"
            b"::DEMOPS $a=1\r\n"
            b"::DEMOPS exit 0\r\n"
        )
        self.assertEqual(good.returncode, 0, good.stdout)
        self.assertIn("[OK] payloads: 1", good.stdout)

        bad_offset = self._run(
            b"@echo off\r\n"
            b"powershell -Command \"$c=@(foreach($l in $x){if($l.StartsWith('::DEMOPS ')){$l.Substring(8)}})\"\r\n"
            b"exit /b 0\r\n"
            b"::DEMOPS exit 0\r\n"
        )
        self.assertEqual(bad_offset.returncode, 1)
        self.assertIn("Substring(8)", bad_offset.stdout)

        bad_sentinel = self._run(
            b"@echo off\r\n"
            b"powershell -Command \"$c=@(foreach($l in $x){if($l.StartsWith('::DEMOPS ')){$l.Substring(9)}});if($c[-1] -ne 'exit 1'){exit 1}\"\r\n"
            b"exit /b 0\r\n"
            b"::DEMOPS exit 0\r\n"
        )
        self.assertEqual(bad_sentinel.returncode, 1)
        self.assertIn("sentinel 'exit 1'", bad_sentinel.stdout)

        unloaded = self._run(b"@echo off\r\nexit /b 0\r\n::DEADPS exit 0\r\n")
        self.assertEqual(unloaded.returncode, 1)
        self.assertIn("has no loader reference", unloaded.stdout)

    def test_rblk_ps_functions_and_agents_budget(self):
        dead_rblk = self._run(
            b"@echo off\r\n"
            b"REM WINOPT_REG_START RBLK_1\r\n"
            b"echo hi\r\n"
            b"REM WINOPT_REG_END RBLK_1\r\n"
            b"exit /b 0\r\n"
        )
        self.assertEqual(dead_rblk.returncode, 1)
        self.assertIn("RBLK_1 is never called", dead_rblk.stdout)

        dead_fn = self._run(
            b"@echo off\r\n"
            b"powershell -Command \"$c=@(foreach($l in $x){if($l.StartsWith('::DEMOPS ')){$l.Substring(9)}})\"\r\n"
            b"exit /b 0\r\n"
            b"::DEMOPS function Unused-Helper { 1 }\r\n"
            b"::DEMOPS exit 0\r\n"
        )
        self.assertEqual(dead_fn.returncode, 1)
        self.assertIn("function Unused-Helper is never called", dead_fn.stdout)

        with tempfile.TemporaryDirectory(prefix="winopt-check-") as td:
            p = Path(td) / "sample.cmd"
            p.write_bytes(b"@echo off\r\nexit /b 0\r\n")
            (Path(td) / "AGENTS.md").write_text("line\n" * 151, encoding="utf-8")
            res = subprocess.run(
                [sys.executable, "-B", str(CHECK), str(p)],
                capture_output=True,
                text=True,
            )
            self.assertEqual(res.returncode, 1)
            self.assertIn("AGENTS.md has 151 lines", res.stdout)


if __name__ == "__main__":
    unittest.main()
