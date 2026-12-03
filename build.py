#!/usr/bin/env python3
"""Build locally. No downloads, device access, bundled keys or vendor APK modification."""
import argparse
import hashlib
from pathlib import Path
import subprocess
import sys
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parent
CN_SHA = 'b54d9c4594a9b586fccbda23d88084f59e5f06e61d44946b604087991c8bb7f2'


def write_zip(path, files):
    path.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(path, 'x', compression=zipfile.ZIP_DEFLATED) as archive:
        for name, data in sorted(files.items()):
            info = zipfile.ZipInfo(name, (2026, 12, 2, 0, 0, 0))
            info.create_system = 3
            info.external_attr = (0o100755 if name.endswith('.sh') else 0o100644) << 16
            info.compress_type = zipfile.ZIP_DEFLATED
            archive.writestr(info, data)


def smart_cards(apk, output):
    data = apk.read_bytes()
    if hashlib.sha256(data).hexdigest() != CN_SHA:
        raise ValueError('Unsupported CN smart-card APK SHA-256')
    files = {p.name: p.read_bytes() for p in (ROOT / 'module').iterdir() if p.is_file()}
    prefix = 'system/product/app/MITSMClientGlobal/'
    files[prefix + 'MITSMClientGlobal.apk'] = data
    with zipfile.ZipFile(apk) as archive:
        for name in ('libentryexpro.so', 'libuptsmaddonmi.so'):
            files[prefix + 'lib/arm64/' + name] = archive.read('lib/arm64-v8a/' + name)
    write_zip(output, files)


def hook(args):
    if args.output.exists():
        raise ValueError('Output exists; choose a new path')
    with tempfile.TemporaryDirectory(prefix='wallet-source-build-') as directory:
        temp = Path(directory)
        subprocess.run([args.java, '-cp', str(args.smali_jar), 'com.android.tools.smali.smali.Main',
                        'assemble', str(ROOT / 'hook/smali'), '-o', str(temp / 'classes.dex')], check=True)
        subprocess.run([sys.executable, str(ROOT / 'tools/manifest.py'), str(temp / 'AndroidManifest.xml')], check=True)
        unsigned = temp / 'unsigned.apk'
        write_zip(unsigned, {'AndroidManifest.xml': (temp / 'AndroidManifest.xml').read_bytes(),
                             'classes.dex': (temp / 'classes.dex').read_bytes(),
                             'assets/xposed_init': b'local.wallet.modelprobe.Entry\n'})
        # Sign to a temporary path first; never overwrite an existing requested output.
        signed = temp / 'signed.apk'
        base = [args.java, '-cp', args.apksigner_classpath, 'com.android.apksigner.ApkSignerTool']
        subprocess.run(base + ['sign', '--ks', str(args.keystore), '--ks-key-alias', args.key_alias,
                               '--ks-pass', 'file:' + str(args.password_file), '--min-sdk-version', '26',
                               '--out', str(signed), str(unsigned)], check=True)
        subprocess.run(base + ['verify', str(signed)], check=True)
        args.output.parent.mkdir(parents=True, exist_ok=True)
        with args.output.open('xb') as output:
            output.write(signed.read_bytes())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest='command', required=True)
    cn = sub.add_parser('smart-cards', help='Wrap an exact unchanged Xiaomi CN APK in a local Magisk ZIP')
    cn.add_argument('--cn-apk', required=True, type=Path)
    cn.add_argument('--output', type=Path, default=Path('build/K80-Wallet-CN-OS4-v1.2-local.zip'))
    compat = sub.add_parser('hook', help='Assemble independent source and sign with your own local key')
    compat.add_argument('--java', default='java')
    compat.add_argument('--smali-jar', required=True, type=Path)
    compat.add_argument('--apksigner-classpath', required=True)
    compat.add_argument('--keystore', required=True, type=Path)
    compat.add_argument('--password-file', required=True, type=Path)
    compat.add_argument('--key-alias', required=True)
    compat.add_argument('--output', type=Path, default=Path('build/wallet-model-compat-1.3-local.apk'))
    args = parser.parse_args()
    try:
        if args.command == 'smart-cards':
            smart_cards(args.cn_apk, args.output)
        else:
            hook(args)
    except (OSError, ValueError, KeyError, zipfile.BadZipFile, subprocess.CalledProcessError) as error:
        parser.exit(1, str(error) + '\n')
    print('Built locally:', args.output)


if __name__ == '__main__':
    main()
