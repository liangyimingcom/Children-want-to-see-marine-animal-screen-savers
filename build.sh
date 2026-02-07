#!/bin/bash
# 润润要看 - 构建脚本
cd "$(dirname "$0")"
echo "🔨 编译中..."
swiftc src/RunRunPlayer.swift -o RunRunPlayer -framework Speech -framework AVKit -framework AppKit
if [ $? -eq 0 ]; then
    # 复制数据文件到可执行文件同目录
    cp src/underwater.json .
    echo "✅ 编译成功！"
    echo "🚀 运行: ./run.sh"
else
    echo "❌ 编译失败"
    exit 1
fi
