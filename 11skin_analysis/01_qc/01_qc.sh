#!/bin/bash

# 手动设置要处理的样本名称列表 (包含后缀)
# 这些名称将直接用于构建输入文件名，".1.fq.gz"前面的所有东西
SAMPLES=("1111525849475849.rm" "DP1808006809_rmHost")

# 循环处理每个样本
for sample_base in "${SAMPLES[@]}"; do
    echo "----------------------------------------"
    echo "开始处理样本: $sample_base"
    echo "----------------------------------------"


    # 构建输出文件路径 (去掉后缀，使文件名更简洁)
    # 根据不同的后缀，提取核心样本名
    if [[ $sample_base == *.rm ]]; then
        sample_name="${sample_base%.rm}"
    elif [[ $sample_base == *_rmHost ]]; then
        sample_name="${sample_base%_rmHost}"
    else
    # 如果没有匹配到已知后缀，则使用原始名称作为样本名
        sample_name="$sample_base"
    fi


    # 构建输入文件路径
    in1="../00_raw_data/${sample_base}.1.fq.gz"
    in2="../00_raw_data/${sample_base}.2.fq.gz"
    # 检查输入文件是否存在
    if [[ ! -f "$in1" || ! -f "$in2" ]]; then
        echo "错误: 样本 $sample_base 的输入文件 $in1 或 $in2 不存在，跳过此样本。"
        continue  # 跳过当前循环，处理下一个样本
    fi


    # 执行 fastp 命令
    fastp \
        -i "../00_raw_data/${sample_base}.1.fq.gz" -o "${sample_name}_R1.clean.fq.gz" \
        -I "../00_raw_data/${sample_base}.2.fq.gz" -O "${sample_name}_R2.clean.fq.gz" \
        -l 36 -q 20 --compression 6 \
        -R "Quality Control Report for Sample: $sample_name" \
        -h "${sample_name}_fastp.html" \
        -j "${sample_name}_fastp.json" \
        -w 16



    # 检查 fastp 命令是否成功执行
    if [[ $? -eq 0 ]]; then
        echo "样本 $sample_base 处理成功。"
    else
        echo "错误: 样本 $sample_base 处理失败!"
    fi

done

echo "所有样本处理完成！"