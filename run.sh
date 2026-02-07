#!/bin/bash
cd "$(dirname "$0")"
if [ ! -f RunRunPlayer ]; then
    echo "⚠️ 首次运行，需要先编译..."
    bash build.sh
fi
./RunRunPlayer
