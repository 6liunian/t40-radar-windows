"""Verify all bundled deployment resources without accessing hardware."""
import hashlib
import json
from pathlib import Path


def verify(root):
    errors = []
    manifest = json.loads((root / 'tools/deployment-resources.json').read_text(encoding='utf-8'))
    for entry in manifest:
        path = root / entry['path']
        if not path.is_file():
            errors.append('Missing: ' + entry['path'])
        elif path.stat().st_size != entry['size'] or hashlib.sha256(path.read_bytes()).hexdigest() != entry['sha256']:
            errors.append('Checksum mismatch: ' + entry['path'])
    return manifest, errors


if __name__ == '__main__':
    manifest, errors = verify(Path(__file__).resolve().parents[1])
    print('\n'.join(errors) if errors else f'OK: {len(manifest)} deployment resources verified.')
    raise SystemExit(bool(errors))
