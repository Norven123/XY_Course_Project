#!/bin/bash

# 脚本功能：解压当前目录下所有.fa.gz文件，并删除原压缩包

for file in *.fa.gz; do
    # 解压文件（-f 强制覆盖，-k 先保留原文件，解压完成后再删）
    gunzip -f "$file"
done