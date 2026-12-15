#!/usr/bin/env python3
"""Verify and launch the unconfigured example only on a dedicated AVD or booted iOS simulator."""
import argparse
import os
from pathlib import Path
import plistlib
import re
import subprocess
import sys
import tempfile
import time
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / 'tools'))
from check_build import check

PACKAGE = 'dev.jasper.rcgame'
SCENE = (ROOT / 'examples/smoke/scripts/Smoke.lua').read_bytes()


def passed(text, platform):
    marker = re.search(r'\[JasperRevenueCat\] PASS ' + platform + r' [0-9.]+', text)
    if marker:
        print(marker[0])
        return True
    return False


def android(apk):
    with ZipFile(apk) as archive:
        if archive.read('assets/Smoke.lua') != SCENE:
            sys.exit('Expected the unconfigured smoke scene')
    sys.path.insert(0, str(ROOT / 'tests/android'))
    from avd import adb
    adb('install', '-r', str(apk))
    adb('shell', 'am', 'force-stop', PACKAGE)
    adb('shell', 'am', 'start', '-n', PACKAGE + '/com.jaspergameengine.jasperengine.MainActivity')
    time.sleep(1)
    pid = adb('shell', 'pidof', PACKAGE).strip()
    if not pid.isdigit():
        sys.exit('Smoke game did not start')
    for _ in range(40):
        if passed(adb('logcat', '--pid=' + pid, '-d', '-s', 'JasperEngine:I', '*:S'), 'android'):
            return
        time.sleep(0.5)
    sys.exit('No success marker from the unconfigured Android game')


def ios(app):
    device = os.environ.get('SIMULATOR_ID', '')
    if not re.fullmatch('[a-fA-F0-9-]{36}', device):
        sys.exit('Set SIMULATOR_ID to a dedicated iOS simulator UDID')
    simctl = ['xcrun', 'simctl']
    devices = subprocess.check_output([*simctl, 'list', 'devices', 'booted'], text=True)
    if f'({device}) (Booted)' not in devices:
        sys.exit('Only booted simulators are supported')
    with (app / 'Info.plist').open('rb') as stream:
        metadata = plistlib.load(stream)
    if metadata.get('CFBundleIdentifier') != PACKAGE or (app / 'lua/Smoke.lua').read_bytes() != SCENE:
        sys.exit('Expected the unconfigured JasperEngine smoke game')
    # CoreSimulator on macOS may not write --stdout to the per-user TMPDIR.
    # Use an absolute path under the current test workspace.
    with tempfile.TemporaryDirectory(dir=Path.cwd()) as output:
        stdout = Path(output) / 'stdout'
        stderr = Path(output) / 'stderr'
        subprocess.run([*simctl, 'install', device, str(app)], check=True)
        subprocess.run([*simctl, 'launch', '--terminate-running-process', '--stdout=' + str(stdout),
                        '--stderr=' + str(stderr), device, PACKAGE], check=True, stdout=subprocess.DEVNULL)
        try:
            for _ in range(40):
                for file in (stdout, stderr):
                    if file.exists() and passed(file.read_text(errors='replace'), 'ios'):
                        return
                time.sleep(0.5)
        finally:
            subprocess.run([*simctl, 'terminate', device, PACKAGE], check=False, stderr=subprocess.DEVNULL)
    sys.exit('No success marker from the unconfigured iOS game')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('game', type=Path, help='APK or simulator .app from examples/smoke')
    path = parser.parse_args().game.resolve()
    if path.suffix not in ('.app', '.apk'):
        parser.error('Expected an APK or a simulator app')
    check(path)
    if path.suffix == '.apk':
        android(path)
    else:
        ios(path)


if __name__ == '__main__':
    main()
