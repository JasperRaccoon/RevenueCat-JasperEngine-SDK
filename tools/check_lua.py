#!/usr/bin/env python3
"""Check the installed SDK and Lua examples in an isolated JasperEngine game."""
import argparse
import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--editor', type=Path, help='path to the JasperEngine editor executable')
    parser.add_argument('--server', type=Path, help='path to lua-language-server')
    parser.add_argument('--stubs', type=Path, help='folder with the complete generated JasperEngine Lua library')
    args = parser.parse_args()
    if not (args.editor or args.server):
        parser.error('specify --editor and/or --server')
    if bool(args.server) != bool(args.stubs):
        parser.error('use --server and --stubs together')
    if args.stubs and not (args.stubs / 'Native.lua').is_file():
        parser.error('missing Native.lua in --stubs')
    for exe in (args.server, args.editor):
        if exe and not exe.is_file():
            parser.error('executable not found: ' + str(exe))
    with tempfile.TemporaryDirectory(prefix='jasper-rc-lua-') as tmp:
        base = Path(tmp).resolve()
        game = base / 'game'
        shutil.copytree(ROOT / 'examples/smoke', game)
        scripts = game / 'scripts'
        for name in ('flows', 'store', 'wallet'):
            shutil.copyfile(ROOT / 'examples' / (name + '.lua'), scripts / (name + '.lua'))
        subprocess.run([sys.executable, ROOT / 'tools/install.py', game], check=True)
        if args.editor:
            subprocess.run([args.editor.resolve(), 'check', '--project', game, '--lua'], check=True)
        if args.server:
            config = {'runtime.version': 'Lua 5.4', 'workspace.checkThirdParty': False,
                      'workspace.library': [str(args.stubs.resolve())]}
            (scripts / '.luarc.json').write_text(json.dumps(config), encoding='utf-8')
            report = base / 'check.json'
            checked = subprocess.run([args.server.resolve(), f'--logpath={base / "logs"}',
                                      f'--check={scripts}', '--checklevel=Warning', '--check_format=json',
                                      f'--check_out_path={report}'], cwd=base)
            if not report.is_file():
                raise SystemExit('Missing LuaLS check report')
            issues = json.loads(report.read_text(encoding='utf-8'))
            if issues:
                for name, entries in issues.items():
                    for entry in entries:
                        line = entry['range']['start']['line'] + 1
                        print(f"{Path(name).name}:{line}: {entry['code']}: {entry['message']}", file=sys.stderr)
                raise SystemExit('LuaLS reported diagnostics')
            if issues not in ([], {}) or checked.returncode:
                raise SystemExit('Invalid LuaLS check or result')
            print('PASS LuaLS, no warnings or errors')


if __name__ == '__main__':
    main()
