"""ADB helpers shared by the standalone app and the isolated exported game."""
import os
import re
import subprocess
import sys
from xml.etree import ElementTree

serial = os.environ.get('ANDROID_SERIAL', '')
if not re.fullmatch('emulator-[0-9]+', serial):
    sys.exit('Set ANDROID_SERIAL to a dedicated emulator (emulator-PORT)')


def adb(*args):
    return subprocess.check_output(['adb', '-s', serial, *args],
                                   timeout=90 if args and args[0] == 'install' else 30, text=True)


if adb('shell', 'getprop', 'ro.kernel.qemu').strip() != '1':
    sys.exit('Only an Android emulator is supported')


def choose(package, title):
    xml = adb('exec-out', 'uiautomator', 'dump', '/dev/tty')
    if '</hierarchy>' not in xml:
        return False
    tree = ElementTree.fromstring(xml.split('</hierarchy>')[0] + '</hierarchy>')
    nodes = [el.attrib for el in tree.iter('node') if el.get('package') == package]
    if title in {'Close paywall', 'Close center'}:
        if not nodes or any(n.get('text') in {'presentPaywall', 'presentCustomerCenter', 'Test Store Purchase'} for n in nodes):
            return False
        adb('shell', 'input', 'keyevent', 'KEYCODE_BACK')
        return True
    if title in {'Buy on paywall', 'Custom purchase', 'Custom restore', 'Deny purchase', 'Approve purchase'}:
        if package != 'dev.jasper.rcsmoke' or any(n.get('text') == 'Test Store Purchase' for n in nodes):
            return False
        names = {'restore purchases'} if title == 'Custom restore' else {'purchase', 'continue'}
        if title in {'Deny purchase', 'Approve purchase'}:
            names = {'review purchase'}
        for node in nodes:
            if node.get('text', '').lower() in names and node.get('enabled') == 'true':
                left, top, right, bottom = map(int, re.findall('[0-9]+', node['bounds']))
                adb('shell', 'input', 'tap', str((left + right) // 2), str((top + bottom) // 2))
                return True
        return False
    if not any(n.get('text') == 'Test Store Purchase' for n in nodes):
        return False
    for node in nodes:
        if node.get('text', '').lower() == title.lower() and node['clickable'] == 'true':
            left, top, right, bottom = map(int, re.findall('[0-9]+', node['bounds']))
            adb('shell', 'input', 'tap', str((left + right) // 2), str((top + bottom) // 2))
            return True
    return False
