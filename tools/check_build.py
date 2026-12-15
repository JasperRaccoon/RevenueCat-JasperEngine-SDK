#!/usr/bin/env python3
"""Check an exported JasperEngine APK, AAB or iOS .app for the plugin and leaked test support."""
import argparse
from hashlib import sha256
from pathlib import Path
import plistlib
import re
from zipfile import BadZipFile, ZipFile

LUA = Path(__file__).resolve().parents[1] / 'lua/revenuecat.lua'
TEST_MARKERS = (b'JasperRCFixture', b'RevenueCatFixtures', b'test_OFFLINE_FIXTURE', b'offline.invalid',
                b'appl_OFFLINE_SK_FIXTURE', b'JasperLocalStoreKit')
ANDROID = (b'Ldev/jasper/revenuecat/JasperRevenueCat;', b'JasperNativeRegistry', b'\x08dispatch\x00')
IOS = (b'JasperRevenueCat', b'dispatch:call:')


def inspect(stream, markers, *, facade=False):
    """Stream code and Lua assets, retaining matches across block boundaries."""
    digest = sha256() if facade else None
    tail = b''
    overlap = max(map(len, TEST_MARKERS + markers)) - 1
    found = set()
    while block := stream.read(1024 * 1024):
        if facade:
            digest.update(block)
        data = tail + block
        if any(marker in data for marker in TEST_MARKERS):
            raise ValueError('test transport detected in native code or game assets')
        for marker in markers:
            if marker in data:
                found.add(marker)
        tail = data[-overlap:]
    if facade and digest.digest() != sha256(LUA.read_bytes()).digest():
        raise ValueError('packaged revenuecat.lua differs from this SDK')
    return found


def check(path):
    count = 0
    found = set()
    if path.is_file() and path.suffix in ('.apk', '.aab'):
        required = ANDROID
        # A standalone bundle task uses Play Asset Delivery's install-time pack.
        # A combined APK + AAB build puts content in the base module instead.
        prefixes = ('base/assets/', 'game_content/assets/') if path.suffix == '.aab' else ('assets/',)
        with ZipFile(path) as archive:
            for entry in archive.infolist():
                name = entry.filename
                native = re.fullmatch(r'(?:base/dex/)?classes[0-9]*\.dex', name)
                facade = any(name == prefix + 'revenuecat.lua' for prefix in prefixes)
                if native or (name.startswith(prefixes) and name.endswith(('.lua', '/game.json'))):
                    with archive.open(entry) as stream:
                        found |= inspect(stream, required if native else (), facade=facade)
                    count += int(facade)
    elif path.is_dir() and path.suffix == '.app':
        required = IOS
        with (path / 'Info.plist').open('rb') as stream:
            binary = plistlib.load(stream).get('CFBundleExecutable')
        if not binary or Path(binary).name != binary or (path / binary).is_symlink():
            raise ValueError('invalid iOS executable name')
        with (path / binary).open('rb') as stream:
            found |= inspect(stream, required)
        for file in [path / 'game.json', *(path / 'lua').rglob('*.lua')]:
            if file.is_file() and path.resolve() in file.resolve().parents:
                facade = file == path / 'lua/revenuecat.lua'
                with file.open('rb') as stream:
                    inspect(stream, (), facade=facade)
                count += int(facade)
    else:
        raise ValueError('expected an APK, AAB or .app directory')
    if set(required) != found:
        raise ValueError('missing native JasperRevenueCat class, registry or dispatch marker')
    if count != 1:
        raise ValueError('expected exactly one unpacked revenuecat.lua')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('paths', nargs='+', type=Path)
    for path in parser.parse_args().paths:
        try:
            check(path)
        except (ValueError, OSError, BadZipFile, plistlib.InvalidFileException) as exc:
            parser.error(f'{path.name}: {exc}')
        print(f'PASS {path.name} native markers, Lua SHA-256 and no known test markers')


if __name__ == '__main__':
    main()
