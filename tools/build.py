"""Generate MaxiUI, standalone previews and the original UI entry points."""
import argparse
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MODULES = ['AntiAFK', 'Keys', 'FreeCam', 'Movement', 'Aim', 'Render', 'Cursor']
RAW = 'https://raw.githubusercontent.com/kotMa0s1n/MAXI_HUB/maxi-ui/UI/MaxiUI.lua'


def read(path):
    return (ROOT / path).read_text(encoding="utf-8")


def factory(name):
    body = read(f'Universal/{name}.lua')
    return f'local function module{name}()\n{body}\nend\n'


def build():
    common = read('src/Common.lua')
    brand = read('src/Brand.lua')
    bundle = common + read('src/Controls.lua') + brand + read('src/Cat.lua')
    bundle += ''.join(factory(name) for name in MODULES)
    registry = ','.join(f'{name}=module{name}()' for name in MODULES)
    bundle += 'local factories={' + registry + '}\n'
    window = read('src/Window.lua')
    for block in ['Groups', 'Panels']:
        marker = '--[[' + block.upper() + ']]'
        if window.count(marker) != 1:
            raise ValueError(f'Expected one {marker} in src/Window.lua')
        window = window.replace(marker, read(f'src/{block}.lua'))
    bundle += read('src/Tools.lua') + window
    yield 'UI/MaxiUI.lua', bundle
    default = 'local DEFAULT = "Sidebar"'
    if bundle.count(default) != 1:
        raise ValueError('Missing default layout')
    for layout in ['Top', 'Compact']:
        yield f'UI/MaxiUI_{layout}.lua', bundle.replace(default, f'local DEFAULT = "{layout}"')

    for local_name, remote_name in [('Minimal', 'Starter'), ('Starter', 'Example')]:
        first, body = read(f'examples/{local_name}.client.lua').split('\n', 1)
        if 'require(' not in first or 'MaxiUI' not in first:
            raise ValueError('Expected the module import on the first line')
        yield f'UI/{remote_name}.lua', (
            '-- For Studio, use examples/' + local_name + '.client.lua instead.\n'
            + f'local UI = loadstring(game:HttpGet("{RAW}"))()\n' + body)
        if remote_name == 'Example':
            yield 'dist/MAXI_HUB_Test.lua', (
                '-- Self-contained preview. Start this file alone.\nlocal function getUI()\n'
                + bundle + '\nend\nlocal UI=getUI()\n' + body)
    for name in ['AntiAFK', 'FreeCam', 'Keys']:
        entry = read('src/Mini.lua').replace('"FEATURE"', f'"{name}"')
        yield f'dist/{name}_Test.lua', common + brand + factory(name) + f'local factory=module{name}()\n' + entry


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true', help='check files without writing')
    check = parser.parse_args().check
    stale = []
    for path, source in build():
        output = ROOT / path
        data = source.encode('utf-8')
        if check:
            if not output.is_file() or output.read_bytes() != data:
                stale.append(path)
        else:
            output.parent.mkdir(exist_ok=True, parents=True)
            output.write_bytes(data)
    if stale:
        raise SystemExit('Run python3 tools/build.py to update ' + ', '.join(stale))
    print('Generated files verified.' if check else 'Built MaxiUI and previews.')


if __name__ == '__main__':
    main()
