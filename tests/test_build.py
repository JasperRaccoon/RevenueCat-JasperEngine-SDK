"""Exercise the artifact verifier without a signing identity or mobile toolchain."""
from io import BytesIO
from pathlib import Path
import plistlib
import tempfile
import unittest
from zipfile import ZipFile

from tools import check_build


class Build(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.source = check_build.LUA.read_bytes()

    def android(self, ext='apk', *, native=True, source=None, extra=b'', pack='base'):
        base = f'{pack}/assets/' if ext == 'aab' else 'assets/'
        path = self.root / ('sample.' + ext)
        with ZipFile(path, 'w') as archive:
            if native:
                dex = 'base/dex/' if ext == 'aab' else ''
                archive.writestr(dex + 'classes.dex', b'JasperNativeRegistry')
                archive.writestr(dex + 'classes10.dex', b'Ldev/jasper/revenuecat/JasperRevenueCat;\x08dispatch\0')
            archive.writestr(base + 'revenuecat.lua', self.source if source is None else source)
            archive.writestr(base + 'game.json', extra)
        return path

    def ios(self):
        path = self.root / 'Sample.app'
        (path / 'lua').mkdir(parents=True)
        (path / 'lua/revenuecat.lua').write_bytes(self.source)
        (path / 'Info.plist').write_bytes(plistlib.dumps({'CFBundleExecutable': 'Sample'}))
        (path / 'Sample').write_bytes(b'JasperRevenueCat\x00dispatch:call:')
        return path

    def test_android_archives(self):
        for ext in ('apk', 'aab'):
            with self.subTest(ext=ext):
                check_build.check(self.android(ext))

    def test_missing_native(self):
        with self.assertRaisesRegex(ValueError, 'missing native'):
            check_build.check(self.android(native=False))

    def test_asset_pack(self):
        path = self.android('aab', pack='game_content')
        check_build.check(path)
        with ZipFile(path, 'a') as archive:
            archive.writestr('base/assets/revenuecat.lua', self.source)
        with self.assertRaisesRegex(ValueError, 'exactly one'):
            check_build.check(path)

    def test_stale_facade(self):
        with self.assertRaisesRegex(ValueError, 'differs'):
            check_build.check(self.android(source=b'old sdk'))

    def test_game_data(self):
        for marker in check_build.TEST_MARKERS:
            with self.subTest(marker=marker), self.assertRaisesRegex(ValueError, 'test transport'):
                check_build.check(self.android(extra=marker))

    def test_block_boundary(self):
        data = b'.' * (1024 * 1024 - 4) + b'JasperRCFixture'
        with self.assertRaisesRegex(ValueError, 'test transport'):
            check_build.inspect(BytesIO(data), ())

    def test_apple_binary(self):
        path = self.ios()
        check_build.check(path)
        with (path / 'Sample').open('ab') as stream:
            stream.write(b'JasperRCFixture')
        with self.assertRaisesRegex(ValueError, 'test transport'):
            check_build.check(path)

    def test_no_lua(self):
        path = self.ios()
        (path / 'lua/revenuecat.lua').unlink()
        with self.assertRaisesRegex(ValueError, 'unpacked'):
            check_build.check(path)


if __name__ == '__main__':
    unittest.main()
