# -*- mode: python ; coding: utf-8 -*-

import sys
import os

# Detect platform
IS_DARWIN = sys.platform == 'darwin'
IS_WINDOWS = sys.platform == 'win32'

# Platform-specific configurations
if IS_DARWIN:
    # macOS: Build .app bundle (not onefile)
    APP_ICON = 'resources/icons/app.icns'
elif IS_WINDOWS:
    # Windows: Build single executable (onefile)
    APP_ICON = 'resources/icons/app.ico'
else:
    # Fallback for other platforms
    APP_ICON = None

a = Analysis(
    ['labelImg.py'],
    pathex=[],
    binaries=[],
    datas=[
        ('resources', 'resources'),
        ('libs', 'libs'),
        ('resources.py', '.'),
    ],
    hiddenimports=[
        'PyQt5.QtCore',
        'PyQt5.QtGui',
        'PyQt5.QtWidgets',
        'xml.etree',
        'xml.etree.ElementTree',
        'lxml',
        'resources',
    ],
    hookspath=[],
    hooksconfig={},
    runtime_hooks=[],
    excludes=[],
    noarchive=False,
    optimize=0,
)
pyz = PYZ(a.pure)

# Platform-specific build configuration
if IS_DARWIN:
    # macOS: Create .app bundle
    exe = EXE(
        pyz,
        a.scripts,
        [],
        exclude_binaries=True,
        name='labelImg',
        debug=False,
        bootloader_ignore_signals=False,
        strip=False,
        upx=True,
        upx_exclude=[],
        runtime_tmpdir=None,
        console=False,
        disable_windowed_traceback=False,
        argv_emulation=False,
        target_arch=None,
        codesign_identity=None,
        entitlements_file=None,
        icon=[APP_ICON] if APP_ICON else None,
    )
    coll = COLLECT(
        exe,
        a.binaries,
        a.datas,
        strip=False,
        upx=True,
        upx_exclude=[],
        name='labelImg',
    )
    app = BUNDLE(
        coll,
        name='labelImg.app',
        icon=APP_ICON,
        bundle_identifier='labelimg.application',
        info_plist={
            'CFBundleName': 'labelImg',
            'CFBundleDisplayName': 'labelImg',
            'CFBundleVersion': '2.0.0',
            'CFBundleShortVersionString': '2.0.0',
            'CFBundleExecutable': 'labelImg',
            'NSHighResolutionCapable': True,
            'LSMinimumSystemVersion': '10.10',
        }
    )
elif IS_WINDOWS:
    # Windows: Create single executable (onefile)
    exe = EXE(
        pyz,
        a.scripts,
        a.binaries,
        a.datas,
        [],
        name='labelImg',
        debug=False,
        bootloader_ignore_signals=False,
        strip=False,
        upx=True,
        upx_exclude=[],
        runtime_tmpdir=None,
        console=False,
        disable_windowed_traceback=False,
        argv_emulation=False,
        target_arch=None,
        codesign_identity=None,
        entitlements_file=None,
        icon=[APP_ICON] if APP_ICON else None,
    )
else:
    # Other platforms: Build as single executable
    exe = EXE(
        pyz,
        a.scripts,
        a.binaries,
        a.datas,
        [],
        name='labelImg',
        debug=False,
        bootloader_ignore_signals=False,
        strip=False,
        upx=True,
        upx_exclude=[],
        runtime_tmpdir=None,
        console=False,
        disable_windowed_traceback=False,
        argv_emulation=False,
        target_arch=None,
        codesign_identity=None,
        entitlements_file=None,
        icon=[APP_ICON] if APP_ICON else None,
    )
