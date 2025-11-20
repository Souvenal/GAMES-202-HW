#!/bin/bash

# 创建目标根目录（如果不存在）
mkdir -p assets/cubemap

# 遍历 prt/scenes/cubemap 下的所有子目录
for dir in prt/scenes/cubemap/*/; do
    # 检查目录是否存在
    if [ -d "$dir" ]; then
        # 获取目录名（去掉路径）
        dirname=$(basename "$dir")
        
        # 创建目标目录
        mkdir -p "assets/cubemap/$dirname"
        
        # 复制 light.txt 文件（如果存在）
        if [ -f "${dir}light.txt" ]; then
            cp "${dir}light.txt" "assets/cubemap/$dirname/"
            echo "Copied $dir/light.txt to assets/cubemap/$dirname/"
        else
            echo "Warning: ${dir}light.txt not found"
        fi
        
        # 复制 transport.txt 文件（如果存在）
        if [ -f "${dir}transport.txt" ]; then
            cp "${dir}transport.txt" "assets/cubemap/$dirname/"
            echo "Copied $dir/transport.txt to assets/cubemap/$dirname/"
        else
            echo "Warning: ${dir}transport.txt not found"
        fi
    fi
done

echo "Copy operation completed."