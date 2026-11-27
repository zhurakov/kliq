#!/usr/bin/env python3
"""Regression checks for the offline/input-permission boundary and upstream assets."""
from pathlib import Path
import re
import subprocess

root = Path(__file__).resolve().parents[1]
upstream = '82409b253ab090d150d5d4bcb401ff300a36edba'
source = '\n'.join(p.read_text() for p in (root / 'Sources').rglob('*.swift'))
for pattern in [r'AXIsProcessTrusted', r'AXUIElement', r'URLSession', r'URLRequest',
                r'NWConnection', r'https?://', r'CGEventPost', r'tccutil',
                r'removexattr', r'SecTranslocate', r'addGlobalMonitorForEvents',
                r'onPlayed', r'stats\.', r'AVCaptureSession', r'\.inputNode']:
    assert not re.search(pattern, source), f'Forbidden source pattern: {pattern}'
permission = (root / 'Sources/Kliq/Input/InputPermissionManager.swift').read_text()
assert 'CGPreflightListenEventAccess()' in permission
assert 'CGRequestListenEventAccess()' in permission
monitor = (root / 'Sources/Kliq/Input/InputMonitor.swift').read_text()
assert monitor.count('CGEvent.tapCreate(') == 1
assert 'options: .listenOnly' in monitor
assert 'tap: .cgSessionEventTap' in monitor
assert 'keyboardGetUnicodeString' not in source
for path in ['LICENSE', 'Resources/AppIcon.icns'] + [str(p.relative_to(root)) for p in (root / 'Resources/Sounds').rglob('*') if p.is_file()]:
    original = subprocess.check_output(['git', 'show', f'{upstream}:{path}'], cwd=root)
    assert (root / path).read_bytes() == original, f'Upstream asset changed: {path}'
import plistlib
assert plistlib.loads((root / 'Resources/Kliq.entitlements').read_bytes()) == {}
assert 'dependencies:' not in (root / 'Package.swift').read_text()
print('PASS: passive Input Monitoring only; no network/input analytics APIs; empty entitlements; original MIT, icon and all sounds byte-identical.')
