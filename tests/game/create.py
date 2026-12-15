#!/usr/bin/env python3
"""Build a new, isolated JasperEngine test project with in-process RevenueCat fixtures."""
import argparse
from pathlib import Path
import shutil
import subprocess
import sys
from remote_config import encoded_config

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("destination", type=Path, help="new directory outside the SDK")
    dest = parser.parse_args().destination.resolve()
    if dest.exists() or ROOT in dest.parents:
        parser.error("Use a new directory outside the SDK. Never install test transports into a real game.")
    shutil.copytree(ROOT / 'examples/smoke', dest)
    subprocess.run([sys.executable, str(ROOT / 'tools/install.py'), str(dest)], check=True)
    shutil.copytree(HERE / 'transport', dest / 'plugins/native/RevenueCatFixtures')
    for example in ('wallet.lua', 'store.lua'):
        shutil.copyfile(ROOT / 'examples' / example, dest / 'scripts' / example)
    shutil.copyfile(HERE / 'Smoke.lua', dest / 'scripts/Smoke.lua')
    with (dest / 'scripts/Responses.lua').open('w', encoding='utf-8') as output:
        output.write("return {\n")
        output.write(f'    config = "{encoded_config()}",\n')
        for key in ('customer', 'offerings', 'products', 'currencies', 'reward', 'health', 'unhealthy'):
            text = (HERE.parent / 'fixtures' / (key + '.json')).read_text(encoding='utf-8')
            assert ']===]' not in text
            output.write(f"    {key} = [===[{text}]===],\n")
        output.write("}\n")
    print("Offline smoke project ready. Use a debug emulator or simulator build only.")


if __name__ == '__main__':
    main()
