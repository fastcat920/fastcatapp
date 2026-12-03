import importlib.util
from pathlib import Path
import re
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("release_policy", ROOT / "scripts/check_release_readiness.py")
policy = importlib.util.module_from_spec(spec)
spec.loader.exec_module(policy)


class ReleasePolicyTest(unittest.TestCase):
    def test_normal_builds_remain_available_without_signing_secrets(self):
        for platform in ("windows", "macos", "ios", "tvos", "linux", "android"):
            policy.check(platform, {})
            for channel in ("local", "normal"):
                policy.check(platform, {"FASTCAT_BUILD_CHANNEL": channel})

    def test_unsigned_platforms_never_claim_release(self):
        for platform in ("windows", "macos", "ios", "tvos"):
            with self.assertRaises(ValueError):
                policy.check(platform, {"FASTCAT_BUILD_CHANNEL": "signed"})

    def test_android_formal_release_needs_every_signing_secret(self):
        env = {"FASTCAT_BUILD_CHANNEL": "signed", "KEYSTORE_BASE64": "test", "KEYSTORE_PASSWORD": "test",
               "KEY_ALIAS": "test", "KEY_PASSWORD": "test"}
        policy.check("android", env)
        for field in ("KEYSTORE_BASE64", "KEYSTORE_PASSWORD", "KEY_ALIAS", "KEY_PASSWORD"):
            with self.assertRaises(ValueError):
                policy.check("android", {**env, field: ""})

    def test_unknown_channel_fails_instead_of_bypassing_gate(self):
        with self.assertRaises(ValueError):
            policy.check("android", {"FASTCAT_BUILD_CHANNEL": "production"})

    def test_workflow_defaults_to_normal_even_for_tag_builds(self):
        source = (ROOT / ".github/workflows/build-client.yml").read_text()
        self.assertIn("FASTCAT_BUILD_CHANNEL: ${{ inputs.build_channel || 'normal' }}", source)
        self.assertIn("options: [normal, signed]", source)
        self.assertIn("default: normal", source)
        gradle = (ROOT / "android/app/build.gradle.kts").read_text()
        self.assertIn('System.getenv("FASTCAT_BUILD_CHANNEL") != "signed" || isRelease', gradle)

    def test_tvos_versions_share_pubspec_source(self):
        pubspec = (ROOT / "pubspec.yaml").read_text()
        version, number = re.search(r"^version: (\d+\.\d+\.\d+)\+(\d+)$", pubspec, re.M).groups()
        generated = (ROOT / "tvos/Version.xcconfig").read_text()
        self.assertIn(f"FASTCAT_APP_VERSION = {version}\n", generated)
        self.assertIn(f"FASTCAT_BUILD_NUMBER = {number}\n", generated)
        project = (ROOT / "tvos/FastCatTV.xcodeproj/project.pbxproj").read_text()
        self.assertEqual(project.count('MARKETING_VERSION = "$(FASTCAT_APP_VERSION)"'), 4)
        self.assertEqual(project.count('CURRENT_PROJECT_VERSION = "$(FASTCAT_BUILD_NUMBER)"'), 4)
        self.assertIn('include "Version.xcconfig"', (ROOT / "tvos/Build.xcconfig").read_text())

    def test_platform_builds_are_independent_and_linux_is_explicit(self):
        source = (ROOT / ".github/workflows/build-client.yml").read_text()
        self.assertEqual(source.count("    needs:"), 1)
        self.assertIn("needs: [windows, windows_arm64]", source)
        self.assertIn("name: FastCat-windows-universal", source)
        self.assertIn("name: windows-payload-x64", source)
        self.assertIn("name: windows-payload-arm64", source)
        self.assertNotIn("build_windows_arm64:", source)
        self.assertNotIn("matrix.", source)
        self.assertNotIn("  helper_windows_checks:", source)
        for job in ("android", "windows", "windows_arm64", "ios", "tvos", "linux_amd64", "linux_arm64", "macos"):
            self.assertIn(f"  {job}:\n", source)
        self.assertEqual(source.count("name: Helper unit tests and service compile check"), 2)
        self.assertIn("go test -race ./...", source)

    def test_direct_flutter_builds_keep_provenance(self):
        for script in ("package_apk.sh", "package_ipa.sh"):
            source = (ROOT / "scripts" / script).read_text()
            self.assertIn("--dart-define=FASTCAT_BUILD_COMMIT=", source)
            self.assertIn("--dart-define=FASTCAT_BUILD_CHANNEL=", source)
        setup = (ROOT / "setup.dart").read_text()
        shared_defines = re.search(r"List<String> _dartDefineList\(String env\) \{(.*?)\n  \}", setup, re.S)
        self.assertIsNotNone(shared_defines)
        for key in ("FASTCAT_BUILD_COMMIT", "FASTCAT_BUILD_CHANNEL"):
            self.assertIn(f"'{key}',", shared_defines.group(1))
        self.assertIn("result.add('--dart-define=$key=$val')", shared_defines.group(1))
        self.assertRegex(setup, r'"macos",\s*"--release",\s*\.\.\._dartDefineList\(env\)')
        self.assertIn("dartDefinesToMap(_dartDefineList(env))", setup)

    def test_android_mobile_flavor_and_exact_outputs_match(self):
        source = (ROOT / "scripts/package_apk.sh").read_text()
        self.assertIn("--flavor mobile", source)
        self.assertIn('create("mobile")', (ROOT / "android/app/build.gradle.kts").read_text())
        self.assertIn('APK_DIR="build/app/outputs/flutter-apk"', source)
        for abi in ("arm64-v8a", "armeabi-v7a"):
            self.assertIn(f"app-{abi}-mobile-release.apk", source)
        self.assertNotIn("head -1", source)
        self.assertLess(source.index('if [ "$BUILD_EXIT" -ne 0 ]'), source.index('mkdir -p dist'))
        self.assertLess(source.index('if [ ! -s "$apk" ]'), source.index('mkdir -p dist'))

    def test_version_check_rejects_stale_or_missing_file(self):
        with tempfile.TemporaryDirectory(prefix="fastcat-version-test-") as directory:
            fixture = Path(directory)
            (fixture / "tvos").mkdir()
            (fixture / "pubspec.yaml").write_text("name: test\nversion: 4.2.1+19\n")
            script = str(ROOT / "scripts/sync_tvos_version.rb")
            command = ["ruby", "-r", script, "-e", "sync_tvos_version(ARGV[0], check: true)", directory]
            missing = subprocess.run(command, capture_output=True, text=True)
            self.assertNotEqual(missing.returncode, 0)
            generated = subprocess.run(["ruby", "-r", script, "-e", "sync_tvos_version(ARGV[0])", directory], capture_output=True, text=True)
            self.assertEqual(generated.returncode, 0, generated.stderr)
            current = subprocess.run(command, capture_output=True, text=True)
            self.assertEqual(current.returncode, 0, current.stderr)
            (fixture / "pubspec.yaml").write_text("name: test\nversion: 4.2.1+20\n")
            stale = subprocess.run(command, capture_output=True, text=True)
            self.assertNotEqual(stale.returncode, 0)
            self.assertIn("tvOS version is stale", stale.stderr)


if __name__ == "__main__":
    unittest.main()
