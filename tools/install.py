#!/usr/bin/env python3
"""Install just the native plugin and the Lua facade into a Jasper project."""
import argparse
import os
from pathlib import Path
import re
import tempfile

ROOT = Path(__file__).resolve().parents[1]
PLUGIN = Path('plugins/native/RevenueCat')


def installed_bytes(source, galaxy):
    content = source.read_bytes()
    if galaxy and source == ROOT / PLUGIN / 'plugin.yaml':
        # Keep the optional adapter on exactly the same Hybrid Common version.
        line = re.compile(rb'^( *- "com\.revenuecat\.purchases:purchases-hybrid-common:)([\d.]+)"(\r?\n)', re.M)
        if len(line.findall(content)) != 1:
            raise ValueError('cannot locate the Hybrid Common version in plugin.yaml')
        content = line.sub(lambda m: m[0] + m[0].replace(b'hybrid-common:', b'hybrid-common-store-galaxy:'), content)
    return content


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('project', type=Path)
    parser.add_argument('--lua-dir', help='project-relative Lua folder (otherwise read luaDir)')
    parser.add_argument('--update', action='store_true', help='replace changed SDK files')
    parser.add_argument('--check', action='store_true', help='verify the installed files without writing')
    parser.add_argument('--galaxy', action='store_true', help='include the optional Samsung Galaxy Store adapter')
    args = parser.parse_args()
    project = args.project.resolve()
    manifest = project / 'project.yaml'
    if not manifest.is_file():
        parser.error('expected a JasperEngine project containing project.yaml')
    folder = args.lua_dir
    if not folder:
        entry = re.search(r'^luaDir:[ \t]*([^#\r\n]+)', manifest.read_text(encoding='utf-8'), re.M)
        if not entry:
            parser.error('luaDir unspecified, pass --lua-dir relative/to/project')
        folder = entry.group(1).strip().strip("\"'")
    if not folder or Path(folder).is_absolute() or '..' in Path(folder).parts:
        parser.error('expected a project-relative Lua directory')
    files = [((ROOT / 'lua/revenuecat.lua').read_bytes(), project / folder / 'revenuecat.lua')]
    for source in sorted((ROOT / PLUGIN).rglob('*')):
        if source.is_file() and source.suffix in {'.swift', '.h', '.kt', '.yaml', '.xml'}:
            try:
                files.append((installed_bytes(source, args.galaxy), project / source.relative_to(ROOT)))
            except ValueError as exc:
                parser.error(str(exc))
    for content, dest in files:
        if project not in dest.resolve().parents or dest.is_symlink():
            parser.error('destination escapes project: ' + str(dest))
        if any(path.exists() and not path.is_dir() for path in dest.parents):
            parser.error('a parent of the destination is not a directory: ' + str(dest))
        if dest.exists() and not dest.is_file():
            parser.error('destination is not a regular file: ' + str(dest))
        if args.check and (not dest.exists() or dest.read_bytes() != content):
            parser.error('missing or outdated SDK file: ' + str(dest))
        if dest.exists() and dest.read_bytes() != content and not args.update:
            parser.error(f'{dest} differs. Review it or use --update to replace SDK files.')
    if args.check:
        print(f'Verified {len(files)} SDK files.')
        return
    for content, dest in files:
        dest.parent.mkdir(parents=True, exist_ok=True)
        if not dest.exists() or dest.read_bytes() != content:
            # Replace a complete file even if an editor is watching this project.
            with tempfile.NamedTemporaryFile(dir=dest.parent, delete=False) as handle:
                temp = Path(handle.name)
                try:
                    handle.write(content)
                    handle.close()
                    temp.chmod(0o644)
                    os.replace(temp, dest)
                finally:
                    temp.unlink(missing_ok=True)
    print(f'Installed {len(files)} SDK files. Check Android minSdk >= 24, targetSdk >= 36 and iOS >= 15.0.')


if __name__ == '__main__':
    main()
