import os
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest


REPO = Path(__file__).resolve().parents[1]


class DotsTest(unittest.TestCase):
    def test_apply_check_and_delete_in_temporary_home(self):
        with TemporaryDirectory() as directory:
            home = Path(directory)
            env = {**os.environ, "DOTS_HOME": directory}

            def dots(*args, status=0):
                result = subprocess.run(
                    [sys.executable, REPO / "dotfiles/dots",
                     "--config", REPO / "dotfiles/dots.toml", *args],
                    env=env, capture_output=True, text=True,
                )
                self.assertEqual(result.returncode, status, result.stdout + result.stderr)
                return result.stdout

            dots("check", status=1)
            dots("apply")
            dots("check")

            outputs = home / ".config/umbriel/outputs.toml"
            edited = outputs.read_text() + "\n# Local edit\n"
            outputs.write_text(edited)
            manual_link = home / "my-zshrc"
            manual_link.symlink_to(REPO / "dotfiles/link/.zshrc")
            dots("apply", "copy")
            self.assertEqual(outputs.read_text(), edited)
            self.assertTrue(manual_link.is_symlink())
            self.assertIn("~/my-zshrc", dots("check"))

            zshrc = home / ".zshrc"
            dots("delete", "copy")
            self.assertTrue(zshrc.is_symlink())
            dots("delete", "link")
            self.assertFalse(zshrc.is_symlink())
            self.assertTrue(manual_link.is_symlink())
            self.assertEqual(outputs.read_text(), edited)

            dots("apply", "link")
            zshrc.unlink()
            zshrc.mkdir()
            for command in ("check", "apply"):
                self.assertIn("ERROR", dots(command, "link", status=1))
                self.assertTrue(zshrc.is_dir())
