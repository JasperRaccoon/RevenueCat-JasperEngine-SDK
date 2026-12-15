"""Run against an explicitly named isolated AVD. Click only RevenueCat's Test Store dialog."""
import json
from pathlib import Path
import subprocess
import sys
import time
from avd import adb, choose, serial

root = Path(__file__).resolve().parent
steps = json.loads((root.parent / 'fixtures' / 'cases.json').read_text())
steps.extend(json.loads((root.parent / 'fixtures' / 'android.json').read_text()))
variant = 'release' if '--release' in sys.argv else 'debug'
if variant == 'release':
    steps = json.loads((root.parent / 'fixtures' / 'release.json').read_text())
package = 'dev.jasper.rcsmoke'
if '--resume' not in sys.argv:
    apk, = (root / 'build/outputs/apk' / variant).glob('*.apk')
    adb('install', '-r', str(apk))
    adb('shell', 'pm', 'clear', package)
    adb('shell', 'am', 'start', '-n', package + '/.Smoke')

deadline = time.monotonic() + 180
clicked = set()
paywall_started = set()
previous = ''
pid = None
while time.monotonic() < deadline:
    time.sleep(0.5)
    try:
        current = subprocess.run(['adb', '-s', serial, 'shell', 'pidof', package],
                                 capture_output=True, timeout=20, text=True).stdout.strip()
        if not pid:
            if not current:
                continue
            pid = current
        logs = adb('logcat', '--pid=' + pid, '-d', '-s', 'JasperRCFixture:I', '*:S')
    except subprocess.TimeoutExpired:
        print('ADB status read timed out. Waiting for the same fixture process.', flush=True)
        continue
    records = [line.split('JasperRCFixture: ', 1)[1] for line in logs.splitlines() if 'JasperRCFixture: ' in line]
    if current != pid:
        sys.exit('Fixture process exited. Last record was ' + (records[-1] if records else 'unavailable'))
    if not records:
        continue
    line = records[-1].strip()
    if previous != line:
        print(line, flush=True)
        previous = line
    if line == f'PASS {len(steps)}':
        sys.exit(0)
    if line.startswith('FAIL'):
        sys.exit('Offline fixture failed')
    index = int(line.split(' ')[0])
    step = steps[index]
    if len(step) > 4 and index not in clicked:
        title = step[4]
        if title == 'Buy on paywall':
            if index not in paywall_started:
                if choose(package, title):
                    paywall_started.add(index)
                continue
            title = 'Test valid purchase'
        if choose(package, title):
            clicked.add(index)
sys.exit('Timed out waiting for fixture completion')
