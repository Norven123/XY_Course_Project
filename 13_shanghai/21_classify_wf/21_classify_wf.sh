#!/bin/bash

# 定义带时间戳的日志文件，格式：gtdbtk_run_年-月-日_时-分-秒.log
LOG_FILE="gtdbtk_run_$(date '+%Y-%m-%d_%H-%M-%S').log"

# 记录开始时间和激活环境
echo "[$(date '+%Y-%m-%d %H:%M:%S')] 开始运行 GTDB-TK 分析" | tee -a "$LOG_FILE"
echo "[$(date '+%Y-%m-%d %H:%M:%S')] 激活 conda 环境: gtdbtk" | tee -a "$LOG_FILE"
# 1. 手动加载 conda 的环境配置脚本
source /home/zhangm/mambaforge/etc/profile.d/conda.sh|| { echo "[$(date '+%Y-%m-%d %H:%M:%S')] 激活环境失败" | tee -a "$LOG_FILE"; exit 1; }
conda activate gtdbtk || { echo "[$(date '+%Y-%m-%d %H:%M:%S')] 激活环境失败" | tee -a "$LOG_FILE"; exit 1; }

# 定义目录（直接使用已解压的目录）
GENOME_DIR="../20_Binning"
OUT_DIR="./gtdbtk_results"

# 创建输出目录
mkdir -p "$OUT_DIR" || { echo "[$(date '+%Y-%m-%d %H:%M:%S')] 创建输出目录失败" | tee -a "$LOG_FILE"; exit 1; }

# 运行 GTDB-TK 并计时
echo "[$(date '+%Y-%m-%d %H:%M:%S')] 开始 GTDB-TK classify_wf 分析" | tee -a "$LOG_FILE"
classify_start=$(date +%s)
gtdbtk classify_wf \
    --genome_dir "$GENOME_DIR" \
    --out_dir "$OUT_DIR" \
    --cpus 32 \
    --prefix bin \
    --extension fa \
    --skip_ani_screen
classify_exit=$?
classify_end=$(date +%s)
classify_time=$((classify_end - classify_start))

# 记录运行结果和耗时
if [ $classify_exit -eq 0 ]; then
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] GTDB-TK 分析成功，耗时: $classify_time 秒" | tee -a "$LOG_FILE"
else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] GTDB-TK 分析失败，耗时: $classify_time 秒" | tee -a "$LOG_FILE"
    exit 1
fi

echo "[$(date '+%Y-%m-%d %H:%M:%S')] 分析结束" | tee -a "$LOG_FILE"

conda deactivate