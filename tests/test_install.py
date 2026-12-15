import subprocess
import sys
import tempfile
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
PLUGIN = Path('plugins/native/RevenueCat')


class Install(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.root = Path(folder.name) / 'project'
        self.root.mkdir()
        self.manifest = self.root / 'project.yaml'
        self.initial = 'formatVersion: 2\nluaDir: "My scripts" # main\n'
        self.manifest.write_text(self.initial)

    def invoke(self, *args, failure=False):
        result = subprocess.run([sys.executable, str(ROOT / 'tools/install.py'), str(self.root), *args],
                                capture_output=True, text=True)
        self.assertEqual(result.returncode, 2 if failure else 0, result.stderr)

    def test_install_and_recheck(self):
        self.invoke('--check', failure=True)
        self.assertEqual(list(self.root.iterdir()), [self.manifest])
        self.invoke()
        self.invoke('--check')
        facade = self.root / 'My scripts/revenuecat.lua'
        expected = (ROOT / 'lua/revenuecat.lua').read_bytes()
        self.assertEqual(facade.read_bytes(), expected)
        self.assertEqual(self.manifest.read_text(), self.initial)
        for file in (ROOT / PLUGIN).rglob('*'):
            if file.is_file():
                self.assertEqual(file.read_bytes(), (self.root / file.relative_to(ROOT)).read_bytes())
        before = facade.stat().st_mtime_ns
        self.invoke()
        self.assertEqual(before, facade.stat().st_mtime_ns)
        self.assertFalse((self.root / 'settings.json').exists())
        self.assertFalse((self.root / 'tests').exists())

    def test_preflight_then_update(self):
        file = self.root / PLUGIN / 'plugin.yaml'
        file.parent.mkdir(parents=True)
        file.write_text('custom')
        self.invoke(failure=True)
        self.assertFalse((self.root / 'My scripts').exists())
        self.assertEqual(file.read_text(), 'custom')
        self.invoke('--update')
        self.invoke('--check')
        self.assertEqual(file.read_bytes(), (ROOT / PLUGIN / 'plugin.yaml').read_bytes())

    def test_optional_galaxy_module(self):
        desc = self.root / PLUGIN / 'plugin.yaml'
        module = 'com.revenuecat.purchases:purchases-hybrid-common-store-galaxy:21.9.1'
        self.invoke('--galaxy')
        self.assertEqual(desc.read_text().count(module), 1)
        self.assertEqual(self.manifest.read_text(), self.initial)
        self.invoke('--galaxy', '--check')
        self.invoke('--check', failure=True)
        self.invoke(failure=True)
        self.assertIn(module, desc.read_text())
        self.invoke('--update')
        self.assertNotIn(module, desc.read_text())
        self.invoke('--check')
        self.invoke('--update', '--galaxy')
        self.invoke('--check', '--galaxy')

    def test_paths(self):
        self.manifest.write_text('formatVersion: 2\n')
        self.invoke(failure=True)
        self.invoke('--lua-dir', '../outside', failure=True)
        self.invoke('--lua-dir', str(self.root / 'absolute'), failure=True)
        self.invoke('--lua-dir', 'src/lua')
        self.assertTrue((self.root / 'src/lua/revenuecat.lua').is_file())

    def test_symlink_escape(self):
        external = self.root.parent / 'external'
        external.mkdir()
        try:
            (self.root / 'My scripts').symlink_to(external, target_is_directory=True)
        except OSError:
            self.skipTest('No permission to create directory symlinks')
        self.invoke('--update', failure=True)
        self.assertEqual(list(external.iterdir()), [])
        self.assertFalse((self.root / PLUGIN).exists())

    def test_directory_conflict(self):
        (self.root / 'plugins').write_text('custom')
        self.invoke('--update', failure=True)
        self.assertFalse((self.root / 'My scripts').exists())
        self.assertEqual((self.root / 'plugins').read_text(), 'custom')

    def test_isolated_game_only(self):
        create = [sys.executable, str(ROOT / 'tests/game/create.py')]
        project = self.root.parent / 'offline-game'
        made = subprocess.run([*create, str(project)], capture_output=True, text=True)
        self.assertEqual(made.returncode, 0, made.stderr)
        self.assertTrue((project / 'plugins/native/RevenueCatFixtures/plugin.yaml').is_file())
        self.assertTrue((project / 'scripts/Responses.lua').is_file())
        self.assertIn('test_OFFLINE_FIXTURE', (project / 'scripts/Smoke.lua').read_text())
        for path in (project, self.root, ROOT / 'test-tmp'):
            refused = subprocess.run([*create, str(path)], capture_output=True, text=True)
            self.assertEqual(refused.returncode, 2, refused.stderr)
        self.assertEqual(list(self.root.iterdir()), [self.manifest])

    def test_production_excludes_test_transport(self):
        self.invoke()
        for path in self.root.rglob('*'):
            if not path.is_file():
                continue
            for marker in ('test_OFFLINE_FIXTURE', 'JasperRCFixture', 'offline.invalid', 'RevenueCatFixtures',
                           'appl_OFFLINE_SK_FIXTURE', 'JasperLocalStoreKit'):
                self.assertNotIn(marker, path.read_text(), str(path))


if __name__ == '__main__':
    unittest.main()
