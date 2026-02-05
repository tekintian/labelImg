#!/bin/bash
# 构建 macOS 应用程序的脚本 精简版
# 清理构建目录
rm -rf build
rm -rf dist
rm -rf resources.py
# 使用虚拟环境中的 pyrcc5 编译资源文件 resources.py  由 resources.qrc 编译而来
# 包含:图标资源 (png/icns) 和国际化字符串
.venv/bin/pyrcc5 -o resources.py resources.qrc
# 使用虚拟环境中的 py2app 构建应用程序
.venv/bin/python setup.py py2app

echo "Build completed."
# 签名应用程序
codesign --force --deep -s - dist/labelImg.app

echo "Build and code signing completed."
