#!/bin/bash

# 补丁应用脚本 - 按照series文件顺序应用补丁
# 此脚本用于将debian/patches/中的补丁按顺序应用到源码中

set -e

echo "开始应用补丁..."

# 检查是否在正确的目录
if [ ! -f "debian/patches/series" ]; then
    echo "错误: 找不到debian/patches/series文件"
    exit 1
fi

# 检查源码目录是否存在
if [ ! -d "hikptool" ]; then
    echo "错误: 找不到hikptool源码目录"
    echo "请先解压hikptool-1.0.0.tar.gz"
    exit 1
fi

# 进入源码目录
cd hikptool

# 统计补丁数量
patch_count=$(grep -v '^#' ../debian/patches/series | grep -v '^$' | wc -l)
echo "总共需要应用 $patch_count 个补丁"

# 按顺序应用补丁
applied_count=0
while read -r patch_file; do
    # 跳过空行和注释行
    if [ -n "$patch_file" ] && [ ! "${patch_file:0:1}" = "#" ]; then
        applied_count=$((applied_count + 1))
        echo "[$applied_count/$patch_count] 应用补丁: $patch_file"
        
        # 检查补丁文件是否存在
        if [ ! -f "../debian/patches/$patch_file" ]; then
            echo "错误: 补丁文件 $patch_file 不存在"
            exit 1
        fi
        
        # 应用补丁
        if patch -p1 < "../debian/patches/$patch_file"; then
            echo "  ✓ 补丁 $patch_file 应用成功"
        else
            echo "  ✗ 补丁 $patch_file 应用失败"
            echo "请检查补丁文件或源码状态"
            exit 1
        fi
    fi
done < ../debian/patches/series

echo ""
echo "所有补丁应用完成！"
echo "总共应用了 $applied_count 个补丁"

# 返回上级目录
cd ..

echo "补丁应用过程完成。" 