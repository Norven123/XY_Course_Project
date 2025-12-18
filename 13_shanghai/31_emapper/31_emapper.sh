#!/bin/bash
source /home/zhangm/mambaforge/etc/profile.d/conda.sh
conda activate eggnog

# 定义路径和日志（仅保留prodigal目录）
FASTA_DIR=../23_prodigal
LOG_FILE=eggnog_mapper_$(date +%Y%m%d_%H%M%S).log

# 遍历prodigal目录下的faa文件
for faa_file in ${FASTA_DIR}/*.faa; do
    sample=$(basename ${faa_file} .faa)
    echo "===== 处理${sample} - $(date) =====" >> ${LOG_FILE}
    
    # 直接运行emapper（无需合并文件）
    emapper.py \
    -i ${faa_file} \
    -o ${sample} \
    --data_dir /data/database/eggnog \
    --cpu 32 \
    --override >/dev/null 2>>${LOG_FILE}
    
    echo "===== 完成${sample} - $(date) =====" >> ${LOG_FILE}
done

echo "全部完成！日志：${LOG_FILE}"
