"""Verify an APK and compare its signing certificate with the pinned identity."""
import argparse
import base64
import hashlib
from pathlib import Path
import re
import subprocess

ROOT = Path(__file__).resolve().parents[1]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--apksigner', required=True)
    parser.add_argument('--apk', type=Path, default=ROOT / 'build/app/outputs/flutter-apk/app-release.apk')
    parser.add_argument('--expected', type=Path, default=ROOT / 'docs/release-certificate.sha256')
    args = parser.parse_args()
    result = subprocess.run([args.apksigner, 'verify', '--verbose', '--print-certs-pem', str(args.apk)],
                            text=True, capture_output=True)
    if result.returncode:
        raise SystemExit(result.stdout + result.stderr)
    # Hash the certificate bytes, independent of apksigner's human-readable labels.
    certificates = re.findall(r'-----BEGIN CERTIFICATE-----([\s\S]*?)-----END CERTIFICATE-----', result.stdout)
    if len(certificates) != 1:
        raise SystemExit(f'Expected exactly one signing certificate, found {len(certificates)}')
    actual = hashlib.sha256(base64.b64decode(re.sub(r'\s', '', certificates[0]), validate=True)).hexdigest()
    expected = args.expected.read_text().strip().lower()
    if not re.fullmatch(r'[a-f0-9]{64}', expected):
        raise SystemExit('The pinned certificate fingerprint is invalid')
    if actual != expected:
        raise SystemExit(f'APK signing identity mismatch. Expected: {expected}; actual: {actual}')
    print(f'APK signature and release signing identity verified: {actual}')


if __name__ == '__main__':
    main()
