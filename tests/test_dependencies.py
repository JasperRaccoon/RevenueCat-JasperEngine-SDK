import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'tools'))
import check


class ResolvedVersions(unittest.TestCase):
    def setUp(self):
        check.PROBLEMS.clear()
        self.addCleanup(check.PROBLEMS.clear)
        self.apple = {'version': 3, 'pins': [
            {'identity': 'unrelated', 'state': {'revision': 'local'}},
            {'identity': 'purchases-hybrid-common', 'state': {'version': '21.9.1'}},
            {'identity': 'purchases-ios-spm', 'state': {'version': '5.110.0'}},
        ]}
        self.android = {'purchases-hybrid-common': '21.9.1', 'purchases-hybrid-common-ui': '21.9.1',
                        'purchases-ui': '11.10.0', 'purchases': '11.10.0', 'purchases-store-amazon': '11.10.0'}

    def report(self, group='com.revenuecat.purchases'):
        return ''.join(f'library {{ maven_library {{\n  groupId: "{group}"\n  artifactId: "{name}"\n'
                       f'  version: "{tag}"\n}}\n}}\n' for name, tag in self.android.items())

    def test_pinned_and_unrelated(self):
        check.check_resolved_versions(swift=self.apple, android=self.report() + self.report('other'))
        self.assertEqual([], check.PROBLEMS)

    def test_swift_drift_and_missing_pin(self):
        self.apple['pins'].pop()
        self.apple['pins'][-1]['state']['version'] = '21.10.0'
        check.check_resolved_versions(swift=self.apple)
        self.assertEqual(2, len(check.PROBLEMS))

    def test_version_conflict_in_graph(self):
        before = self.report()
        self.android['purchases'] = '11.11.0'
        check.check_resolved_versions(android=before + self.report())
        self.assertEqual(1, len(check.PROBLEMS))
        self.assertIn('purchases 11.10.0', check.PROBLEMS[0])

    def test_expect_galaxy(self):
        check.check_resolved_versions(android=self.report(), galaxy=True)
        self.assertEqual(2, len(check.PROBLEMS))
        check.PROBLEMS.clear()
        self.android['purchases-store-galaxy'] = '11.10.0'
        check.check_resolved_versions(android=self.report())
        self.assertEqual(1, len(check.PROBLEMS))
        check.PROBLEMS.clear()
        self.android['purchases-hybrid-common-store-galaxy'] = '21.9.1'
        check.check_resolved_versions(android=self.report(), galaxy=True)
        self.assertEqual([], check.PROBLEMS)

    def test_reject_other_group(self):
        check.check_resolved_versions(android=self.report('other'))
        self.assertEqual(len(self.android), len(check.PROBLEMS))
