"""Package Flutter web and a signed APK for CMS synchronization (stdlib only)."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import shutil
import subprocess
import zipfile

ROOT = Path(__file__).resolve().parents[1]
WEB_FILES = {'assets', 'icons', 'favicon.png', 'index.html', 'main.dart.js', 'manifest.json',
             'version.json', 'flutter.js', 'flutter_bootstrap.js', 'flutter_service_worker.js'}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--web', type=Path, default=ROOT / 'build/web')
    parser.add_argument('--installer', type=Path, default=ROOT / 'build/app/outputs/flutter-apk/app-release.apk')
    parser.add_argument('--output', type=Path, default=ROOT / 'build/releases')
    parser.add_argument('--revision')
    parser.add_argument('--tag')
    args = parser.parse_args()
    version = re.search(r'^version:\s*(\d+\.\d+\.\d+)\+(\d+)\s*$',
                        (ROOT / 'pubspec.yaml').read_text(), re.M)
    if not version:
        parser.error('pubspec.yaml must contain a version and build number')
    if args.tag and args.tag != 'v' + version[1]:
        parser.error('The release tag must match pubspec.yaml')
    if not (args.web / 'index.html').is_file() or not args.installer.is_file():
        parser.error('Build the web game and signed APK before packaging')
    revision = args.revision or subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=ROOT, text=True).strip()
    full_version = version[1] + '+' + version[2]
    args.output.mkdir(parents=True, exist_ok=True)
    apk = args.output / f'Yoots-{full_version}.apk'
    shutil.copyfile(args.installer, apk)
    digest = hashlib.sha256(apk.read_bytes()).hexdigest()
    (args.output / (apk.name + '.sha256')).write_text(f'{digest}  {apk.name}\n')
    metadata = {'version': version[1], 'buildNumber': int(version[2]), 'commit': revision,
                'applicationId': 'com.example.yoots', 'apk': apk.name, 'sha256': digest}
    (args.output / 'release.json').write_text(json.dumps(metadata, indent=2) + '\n')
    manifest = json.loads((ROOT / 'cms-game.json').read_text())
    manifest.update(version=full_version, revision=revision, web='web', installer='installers/' + apk.name)
    bundle = args.output / 'cms-game-bundle.zip'
    with zipfile.ZipFile(bundle, 'w', compression=zipfile.ZIP_DEFLATED) as archive:
        archive.writestr('cms-game.json', json.dumps(manifest, ensure_ascii=False, indent=2))
        archive.write(ROOT / manifest['readme'], manifest['readme'])
        archive.write(apk, manifest['installer'])
        for path in sorted(args.web.rglob('*')):
            relative = path.relative_to(args.web)
            if (path.is_file() and not path.is_symlink() and relative.parts[0] in WEB_FILES
                    and not any(part.startswith('.') for part in relative.parts)):
                if relative.as_posix() == 'index.html':
                    html = re.sub(r'(<base\s+href=)[\"\']/[\"\']', r'\1"./"', path.read_text())
                    archive.writestr('web/index.html', html)
                else:
                    archive.write(path, 'web/' + relative.as_posix())
    print(f'Packaged {full_version}: {bundle}')


if __name__ == '__main__':
    main()
