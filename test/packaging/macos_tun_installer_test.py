import os
from pathlib import Path
import plistlib
import re
import subprocess
import sys
import tempfile
import textwrap
import unittest


ROOT = Path(__file__).resolve().parents[2]
SERVICE = ROOT / "macos/Runner/MacTunService.swift"
LABEL = "com.fastcat.app.tun-helper"


def swift_script(name):
    match = re.search(rf'let {name} = #?"""\n(.*?)\n    """#?', SERVICE.read_text(), re.S)
    return textwrap.dedent(match.group(1))


class MacTunInstallerTest(unittest.TestCase):
    """Execute the release installer against a disposable filesystem and service manager."""

    def setUp(self):
        tmp = tempfile.TemporaryDirectory(dir="/tmp")
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name).resolve()
        library = self.root / "Library"
        library.mkdir()
        self.source = self.root / "Applications/Test's App.app/Contents/MacOS/fastcatTunHelper"
        self.source.parent.mkdir(parents=True)
        self.source.write_text("signed-v1")
        self.installed = library / "PrivilegedHelperTools" / LABEL
        self.plist = library / "LaunchDaemons" / (LABEL + ".plist")
        self.job = self.root / "loaded-job"
        self.commands = self.root / "service-calls"
        self.verifications = self.root / "signature-checks"
        self.script = swift_script("installScript")
        for system_dir in ("/Applications", "/Library", "/var/run"):
            self.script = self.script.replace(system_dir, str(self.root) + system_dir)

        # Ordinary test files stand in for root-owned files. The filesystem still
        # handles all copying, mode changes, symlinks, atomic moves and cleanup.
        self.stub("/usr/bin/stat", '''#!/usr/bin/env python3
import os, stat, sys
st = os.lstat(sys.argv[3])
print(0 if sys.argv[2] == "%u" else format(stat.S_IMODE(st.st_mode), "o"))
''')
        self.stub("/bin/ls", 'exec /bin/ls -ld "$2"')
        self.stub("/usr/bin/shlock", 'set -C; echo "$2" > "$4"')
        self.stub("/usr/bin/codesign", '''for arg do file=$arg; done
printf '%s\\n' "$file" >> "$VERIFICATIONS"
/usr/bin/grep -q '^signed-' "$file"''')
        self.stub("/bin/launchctl", r'''#!/usr/bin/env python3
import os, socket, sys
from pathlib import Path

job = Path(os.environ["JOB"])
sock = job.parent / "var/run/com.fastcat.app.tun-helper.sock"
command = sys.argv[1]
with open(os.environ["COMMANDS"], "a") as output:
    print(*sys.argv[1:], file=output)
if command == "print-disabled":
    print('"com.fastcat.app.tun-helper" =>', os.environ.get("OVERRIDE", "enabled"))
elif command == "print":
    if not job.exists():
        sys.exit(1)
    print("path =", job.read_text().strip())
    print("program =", job.parent / "Library/PrivilegedHelperTools/com.fastcat.app.tun-helper")
elif command == "bootout":
    job.unlink()
    if sock.exists():
        sock.unlink()
elif command == "bootstrap":
    plist = Path(sys.argv[3])
    if not plist.is_file():
        sys.exit(1)
    if (job.parent / "fail-next-bootstrap").exists():
        (job.parent / "fail-next-bootstrap").unlink()
        sys.exit(1)
    job.write_text(str(plist) + "\n")
    sock.parent.mkdir(parents=True, exist_ok=True)
    os.chdir(sock.parent)
    with socket.socket(socket.AF_UNIX) as listener:
        listener.bind(sock.name)
else:
    sys.exit(2)
''')

    def stub(self, path, body):
        executable = self.root / (Path(path).name + "-stub")
        executable.write_text((body if body.startswith("#!") else "#!/bin/sh\n" + body) + "\n")
        executable.chmod(0o755)
        self.script = self.script.replace(path, str(executable))

    def install(self, **env):
        return subprocess.run(
            ["/bin/sh", "-c", self.script, "installer", str(self.source)],
            env=dict(os.environ, JOB=str(self.job), COMMANDS=str(self.commands),
                     VERIFICATIONS=str(self.verifications), **env),
            capture_output=True, text=True, timeout=20,
        )

    def test_first_install_and_upgrade(self):
        result = self.install()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(self.installed.read_text(), "signed-v1")
        self.assertEqual(self.installed.stat().st_mode & 0o7777, 0o555)
        plist = plistlib.loads(self.plist.read_bytes())
        self.assertEqual(plist["Label"], LABEL)
        self.assertEqual(plist["Program"], str(self.installed))
        self.assertEqual(self.job.read_text().strip(), str(self.plist))
        staged = Path(self.verifications.read_text().splitlines()[0])
        self.assertEqual(staged.parent.parent, self.installed.parent)
        self.assertFalse(staged.parent.exists())
        self.source.write_text("signed-v2")
        result = self.install()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(self.installed.read_text(), "signed-v2")
        self.assertEqual(self.job.read_text().strip(), str(self.plist))

    def test_tampered_update_does_not_disturb_working_service(self):
        self.assertEqual(self.install().returncode, 0)
        self.commands.write_text("")
        self.source.write_text("tampered")
        self.assertNotEqual(self.install().returncode, 0)
        self.assertEqual(self.installed.read_text(), "signed-v1")
        self.assertTrue(self.job.exists())
        self.assertNotIn("bootout", self.commands.read_text())

    def test_disabled_service_remains_disabled(self):
        result = self.install(OVERRIDE="disabled")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("FASTCAT_TUN_APPROVAL", result.stderr)
        self.assertFalse(self.installed.exists())
        self.assertFalse(self.job.exists())
        self.assertNotIn("bootstrap", self.commands.read_text())

    def test_unrelated_service_with_same_label_remains_loaded(self):
        self.job.write_text("/other/service.plist\n")
        self.assertNotEqual(self.install().returncode, 0)
        self.assertEqual(self.job.read_text().strip(), "/other/service.plist")
        self.assertFalse(self.installed.exists())
        self.assertNotIn("bootout", self.commands.read_text())

    def test_refuses_writable_helper_directory(self):
        self.installed.parent.mkdir()
        self.installed.parent.chmod(0o777)
        self.assertNotEqual(self.install().returncode, 0)
        self.assertFalse(self.installed.exists())
        self.assertFalse(self.job.exists())

    def test_interrupted_upgrade_restores_previous_service(self):
        self.assertEqual(self.install().returncode, 0)
        self.source.write_text("signed-v2")
        (self.root / "fail-next-bootstrap").touch()
        result = self.install()
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(self.installed.read_text(), "signed-v1")
        self.assertEqual(self.job.read_text().strip(), str(self.plist))
        self.assertTrue((self.root / "var/run" / (LABEL + ".sock")).is_socket())

    def test_bootstrap_failure_on_fresh_install_is_retryable(self):
        (self.root / "fail-next-bootstrap").touch()
        self.assertNotEqual(self.install().returncode, 0)
        self.assertFalse(self.installed.exists())
        self.assertFalse(self.plist.exists())
        self.assertFalse(self.job.exists())
        self.assertEqual(self.install().returncode, 0)

    @unittest.skipUnless(sys.platform == "darwin", "AppleScript requires macOS")
    def test_cancelled_system_prompt(self):
        request = swift_script("requestScript")
        subprocess.run(
            ["/usr/bin/osacompile", "-o", str(self.root / "authorization.scpt"), "-e", request],
            check=True, capture_output=True, text=True, timeout=10,
        )
        prompt = "do shell script cmd with administrator privileges with prompt (item 3 of argv)"
        self.assertEqual(request.count(prompt), 1)
        cancelled = request.replace(prompt, "error number -128")
        result = subprocess.run(
            ["/usr/bin/osascript", "-e", cancelled, "exit 9", str(self.source), "Test"],
            capture_output=True, text=True, timeout=10,
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout.strip(), "FASTCAT_TUN_CANCELLED")


if __name__ == "__main__":
    unittest.main()
