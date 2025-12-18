#!/bin/bash
# 设置基础路径和日志文件（带时间戳）
BIN_DIR="../20_Binning"
LOG_FILE="prodigal_analysis_$(date +%Y%m%d_%H%M%S).log"
TMP_DIR="./tmp_unzip"

# 创建临时目录
mkdir -p $TMP_DIR

# 遍历所有bin压缩文件
for gz_file in $BIN_DIR/*.fa.gz; do
    # 获取文件名（不含路径和后缀）
    base_name=$(basename $gz_file .fa.gz)
    # 记录开始时间
    start_time=$(date +%s)
    echo "开始处理 $base_name : $(date)" >> $LOG_FILE

    # 解压到临时目录
    gunzip -c $gz_file > $TMP_DIR/$base_name.fa 2>> $LOG_FILE

    # 筛选>=1000bp序列
    echo "筛选 $base_name 序列..." >> $LOG_FILE
    seqkit seq -m 1000 $TMP_DIR/$base_name.fa -o ${base_name}_1kb.fa 2>> $LOG_FILE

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

    # 删除临时解压文件
    rm -f $TMP_DIR/$base_name.fa
done

# 删除临时目录
rm -rf $TMP_DIR

echo "所有样本处理完成！总日志：$LOG_FILE" >> $LOG_FILE