"""Boot safety tests; no Android device, vendor APK or root access required."""
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
STOCK = '16d75f4f7521f33cf02f41a6b1a8f6a68a94a42da785d70f02f8bc520c8b0cdf'
CN = 'b54d9c4594a9b586fccbda23d88084f59e5f06e61d44946b604087991c8bb7f2'


class BootTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.mod = self.root / 'modules/k80_wallet_cn'
        self.mod.mkdir(parents=True)
        self.bin = self.root / 'bin'
        self.bin.mkdir()
        self.env = dict(os.environ, PATH=str(self.bin) + os.pathsep + os.environ['PATH'],
                        TEST_ROM='OS4.0.1.0.XOMMIXM', TEST_ROOT=str(self.root), TEST_STOCK=STOCK)
        self.executable('getprop', '''case "$1" in
ro.product.device) echo miro;; ro.build.version.incremental) echo "$TEST_ROM";; esac
''')
        self.executable('sha256sum', 'case "$1" in */modules/*) echo ' + CN + ';; *) echo "$TEST_STOCK";; esac\n')
        self.executable('resetprop', 'echo "$*" >> "$TEST_ROOT/property_calls"\n')
        self.executable('sync', 'exit 0\n')

    def executable(self, name, content):
        path = self.bin / name
        path.write_text('#!/bin/sh\n' + content)
        path.chmod(0o755)

    def prepare(self, name):
        text = (ROOT / 'module' / name).read_text()
        text = text.replace('/data/adb/modules', str(self.root / 'modules'))
        text = text.replace('/data/system/package_cache', str(self.root / 'package_cache'))
        text = text.replace('/data/adb/post-fs-data.d', str(self.root / 'post-fs-data.d'))
        path = self.mod / name
        path.write_text(text)
        return path

    def run_script(self, name):
        result = subprocess.run(['sh', str(self.prepare(name))], env=self.env,
                                capture_output=True, text=True, timeout=5)
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_valid_boot_applies_only_se_type_and_sets_observation_marker(self):
        self.run_script('post-fs-data.sh')
        self.assertEqual((self.root / 'property_calls').read_text().strip(), '-n ro.vendor.se.type HCE,UICC,eSE')
        self.assertTrue((self.mod / 'pending_boot').exists())
        self.assertFalse((self.mod / 'disable').exists())

    def test_ota_rom_with_matching_apks_loads_overlay(self):
        self.env['TEST_ROM'] = 'OS4.0.3.0.XOMMIXM'
        self.run_script('post-fs-data.sh')
        self.assertTrue((self.mod / 'pending_boot').exists())
        self.assertFalse((self.mod / 'disable').exists())

    def test_wrong_rom_never_sets_property(self):
        self.env['TEST_ROM'] = 'unsupported'
        self.run_script('post-fs-data.sh')
        self.assertTrue((self.mod / 'disable').exists())
        self.assertFalse((self.root / 'property_calls').exists())

    def test_wrong_stock_hash_never_sets_property(self):
        self.env['TEST_STOCK'] = 'unsupported'
        self.run_script('post-fs-data.sh')
        self.assertTrue((self.mod / 'disable').exists())
        self.assertFalse((self.root / 'property_calls').exists())

    def test_incomplete_previous_boot_disables_before_property_change(self):
        (self.mod / 'pending_boot').write_text('different-boot')
        self.run_script('post-fs-data.sh')
        self.assertTrue((self.mod / 'disable').exists())
        self.assertFalse((self.root / 'property_calls').exists())

    def test_disabled_overlay_still_invalidates_only_target_parse_cache(self):
        cache = self.root / 'package_cache/test'
        cache.mkdir(parents=True)
        target = cache / 'MITSMClientGlobal-16-example'
        unrelated = cache / 'OtherApp-16-example'
        target.write_text('stale manifest')
        unrelated.write_text('keep')
        (self.mod / 'disable').touch()
        self.run_script('cache-guard.sh')
        self.assertFalse(target.exists())
        self.assertEqual(unrelated.read_text(), 'keep')


if __name__ == '__main__':
    unittest.main()
