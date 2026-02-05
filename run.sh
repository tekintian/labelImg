#!/bin/bash
# 简易运行脚本
# 激活虚拟环境
source .venv/bin/activate
# 编译资源文件
.venv/bin/pyrcc5 -o resources.py resources.qrc
# 运行程序
python labelImg.py "$@"
