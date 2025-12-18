#!/bin/bash

# 设置log文件，包含当前时间
log_file="prokka_$(date +'%Y%m%d_%H%M%S').log"

# 记录开始时间
start_time=$(date +'%s')

# 激活conda环境
source /home/zhangm/mambaforge/etc/profile.d/conda.sh
conda activate metawrap

# 临时目录
tmp_dir=$(mktemp -d)

# 处理每个文件
for bin_file in ~/11skin_analysis/20_Binning/*.fa.gz; do
    # 提取文件名（去掉路径和扩展名）
    bin_name=$(basename "$bin_file" .fa.gz)

    sample_outdir="prokka_annotation/$bin_name"
    mkdir -p "$sample_outdir"

    # 解压到临时目录
    gunzip -c "$bin_file" > "$tmp_dir/$bin_name.fa"

    # 执行Prokka注释
    prokka "$tmp_dir/$bin_name.fa" \
    --outdir "$sample_outdir" \
    --prefix "$bin_name"_prokka_out \
    --metagenome \
    --kingdom Bacteria \
    --centre X \
    --compliant \
    --cpus 200 \
    --force \
    >> "$log_file" 2>&1

    # 删除临时解压文件
    rm "$tmp_dir/$bin_name.fa"

done

# 记录结束时间
end_time=$(date +'%s')

# 计算并输出总处理时间
total_time=$((end_time - start_time))
echo "Total processing time: $total_time seconds" >> "$log_file"

# 退出conda环境
conda deactivate

# 清理临时目录
rm -rf "$tmp_dir"