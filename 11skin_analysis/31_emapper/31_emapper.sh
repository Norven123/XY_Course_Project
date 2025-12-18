#!/bin/bash
source /home/zhangm/mambaforge/etc/profile.d/conda.sh
conda activate eggnog

# 定义路径和日志
FASTA_DIR1=~/11skin_analysis/22_prokka/prokka_annotation
FASTA_DIR2=~/11skin_analysis/23_prodigal
LOG_FILE=eggnog_mapper_$(date +%Y%m%d_%H%M%S).log

# 遍历样本（以23_prodigal为准，保证样本名一致）
for faa_file in ${FASTA_DIR2}/*.faa; do
    sample=$(basename ${faa_file} .faa)
    echo "===== 处理${sample} - $(date) =====" >> ${LOG_FILE}
    
    # 合并faa文件（临时文件）
    cat ${FASTA_DIR1}/*/*_prokka_out.faa ${faa_file} > tmp_${sample}.faa
    
    # 运行emapper
    emapper.py \
    -i tmp_${sample}.faa \
    -o ${sample} \
    --data_dir /data/database/eggnog \
    --cpu 96 \
    --override >/dev/null 2>>${LOG_FILE}
    
    # 清理临时文件+记录结束
    rm -f tmp_${sample}.faa
    echo "===== 完成${sample} - $(date) =====" >> ${LOG_FILE}
done

echo "全部完成！日志：${LOG_FILE}"