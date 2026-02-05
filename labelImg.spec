# -*- mode: python ; coding: utf-8 -*-

block_cipher = None

a = Analysis(
    ['labelImg.py'],
    pathex=['.'],
    binaries=[],
    datas=[
        ('resources', 'resources'),
        ('data/predefined_classes.txt', 'data'),
    ],
    hiddenimports=[
        'PyQt5.QtCore',
        'PyQt5.QtGui',
        'PyQt5.QtWidgets',
        'PyQt5.QtPrintSupport',
        'lxml',
        'lxml.etree',
        'xml',
        'xml.etree',
        'xml.etree.ElementTree',
        'libs',
        'libs.canvas',
        'libs.colorDialog',
        'libs.constants',
        'libs.hashableQListWidgetItem',
        'libs.labelDialog',
        'libs.labelFile',
        'libs.lib',
        'libs.pascal_voc_io',
        'libs.settings',
        'libs.shape',
        'libs.stringBundle',
        'libs.toolBar',
        'libs.ustr',
        'libs.version',
        'libs.zoomWidget',
        'libs.yolo_io',
    ],
    hookspath=[],
    hooksconfig={},
    runtime_hooks=[],
    excludes=[],
    win_no_prefer_redirects=False,
    win_private_assemblies=False,
    cipher=block_cipher,
    noarchive=False,
)

pyz = PYZ(a.pure, a.zipped_data, cipher=block_cipher)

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
    console=False,
    disable_windowed_traceback=False,
    argv_emulation=False,
    target_arch=None,
    codesign_identity=None,
    entitlements_file=None,
)

coll = COLLECT(
    exe,
    a.binaries,
    a.zipfiles,
    a.datas,
    strip=False,
    upx=True,
    upx_exclude=[],
    name='labelImg',
)

# Create .app bundle for macOS
import sys
if sys.platform == 'darwin':
    app = BUNDLE(
        coll,
        name='labelImg.app',
        icon='resources/icons/app.icns',
        bundle_identifier='com.labelimg.app',
        info_plist={
            'CFBundleName': 'labelImg',
            'CFBundleDisplayName': 'labelImg',
            'CFBundleVersion': '1.8.1',
            'CFBundleShortVersionString': '1.8.1',
            'NSHighResolutionCapable': 'True',
            'NSRequiresAquaSystemAppearance': 'False',
        },
    )
