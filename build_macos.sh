#!/bin/bash
# 使用 PyInstaller 构建 macOS 应用（更优雅的方式）

# 清理构建目录
rm -rf build dist
rm -rf resources.py
# 使用虚拟环境中的 pyrcc5 编译资源文件 resources.py  由 resources.qrc 编译而来
# 包含:图标资源 (png/icns) 和国际化字符串
.venv/bin/pyrcc5 -o resources.py resources.qrc

# 使用虚拟环境中的 PyInstaller 构建
# --onefile (-F): 打包成单个可执行文件
# --windowed (-w): 不显示控制台窗口（仅 macOS/Windows）
# --clean: 清理缓存
# --noconfirm: 覆盖输出目录而不询问
.venv/bin/pyinstaller labelImg.spec --clean --noconfirm

# 签名应用
if [ -d "dist/labelImg.app" ]; then
    echo "Signing app..."
    codesign --force --deep -s - dist/labelImg.app
    echo "Build completed: dist/labelImg.app"

    # 创建 DMG 文件
    echo "Creating DMG..."
    APP_NAME="labelImg"
    VERSION=$(python -c "import sys; sys.path.insert(0, '.'); from libs.version import __version__; print(__version__)" || echo "2.0.0")
    DMG_NAME="${APP_NAME}-${VERSION}.dmg"

    # 创建临时 DMG 目录
    rm -rf dmg-temp
    mkdir -p dmg-temp

    # 复制应用到临时目录
    cp -R "dist/${APP_NAME}.app" dmg-temp/

    # 创建 Applications 链接
    ln -s /Applications dmg-temp/Applications

    # 创建 DMG
    hdiutil create -volname "${APP_NAME}" \
                   -srcfolder dmg-temp \
                   -ov \
                   -format UDZO \
                   "${DMG_NAME}"

    # 清理临时目录
    rm -rf dmg-temp

    echo "DMG created: ${DMG_NAME}"

    # 获取文件大小信息
    APP_SIZE=$(du -sh "dist/${APP_NAME}.app" | cut -f1)
    DMG_SIZE=$(du -sh "${DMG_NAME}" | cut -f1)
    echo "App size: ${APP_SIZE}, DMG size: ${DMG_SIZE}"
else
    echo "Build completed: dist/labelImg"
fi
