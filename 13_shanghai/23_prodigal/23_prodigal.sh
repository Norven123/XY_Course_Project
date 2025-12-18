#!/bin/bash
# 设置基础路径和日志文件（带时间戳）
BIN_DIR="../20_Binning"
LOG_FILE="prodigal_analysis_$(date +%Y%m%d_%H%M%S).log"

# 遍历所有bin文件
for fa_file in $BIN_DIR/*.fa; do
    # 获取文件名（不含路径和后缀）
    base_name=$(basename $fa_file .fa)
    # 记录开始时间
    start_time=$(date +%s)
    echo "开始处理 $base_name : $(date)" >> $LOG_FILE

    # 筛选>=1000bp序列
    echo "筛选 $base_name 序列..." >> $LOG_FILE
    seqkit seq -m 1000 $fa_file -o ${base_name}_1kb.fa 2>> $LOG_FILE

    # 调用prodigal预测蛋白
    echo "预测 $base_name 蛋白序列..." >> $LOG_FILE
    source /home/zhangm/mambaforge/etc/profile.d/conda.sh
    conda activate metawrap 2>> $LOG_FILE
    prodigal -i ${base_name}_1kb.fa -a ${base_name}.faa 2>> $LOG_FILE
    conda deactivate

    # 计算耗时
    end_time=$(date +%s)
    cost_time=$((end_time - start_time))
    echo "完成处理 $base_name : 耗时 ${cost_time} 秒" >> $LOG_FILE
    echo "----------------------------------------" >> $LOG_FILE
done

echo "所有样本处理完成！总日志：$LOG_FILE" >> $LOG_FILE