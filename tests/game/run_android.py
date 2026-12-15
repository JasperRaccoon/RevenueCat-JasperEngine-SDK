#!/usr/bin/env python3
"""Exercise the Lua purchase and SaveGame path inside the exported offline game."""
from pathlib import Path
import re
import sys
import time
from zipfile import ZipFile

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'android'))
from avd import adb, choose

if len(sys.argv) != 2:
    sys.exit('Expected the app-debug.apk built from tests/game/create.py')
apk = Path(sys.argv[1]).resolve()
package = 'dev.jasper.rcgame'
with ZipFile(apk) as contents:
    if not any(b'Ldev/jasper/rcsmoke/JasperRCFixture;' in contents.read(entry)
               for entry in contents.namelist() if re.fullmatch('classes[0-9]*.dex', entry)):
        sys.exit('Expected the offline game with its isolated test transport')
adb('install', '-r', str(apk))
adb('shell', 'am', 'force-stop', package)
adb('shell', 'am', 'start', '-n', package + '/com.jaspergameengine.jasperengine.MainActivity')
time.sleep(1)
pid = adb('shell', 'pidof', package).strip()
if not pid:
    sys.exit('Game did not start')
tapped = False
deadline = time.monotonic() + 100
while time.monotonic() < deadline:
    logs = adb('logcat', '--pid=' + pid, '-d')
    if 'OFFLINE FAIL' in logs:
        sys.exit('The offline game reported an assertion failure')
    if tapped and '[JasperRevenueCat] OFFLINE PASS android' in logs:
        print(next(line.split('[JasperRevenueCat] ')[1] for line in logs.splitlines()
                   if '[JasperRevenueCat] OFFLINE PASS android' in line))
        sys.exit(0)
    if not tapped and '[JasperRevenueCat] OFFLINE waiting for Test Store' in logs:
        tapped = choose(package, 'Test valid purchase')
    time.sleep(0.5)
sys.exit('Timed out waiting for offline game')
