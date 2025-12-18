#!/bin/bash

# 定义日志文件
#LOG_FILE="gtdbtk_run.log"
# 定义带时间戳的日志文件，格式：gtdbtk_run_年-月-日_时-分-秒.log
LOG_FILE="gtdbtk_run_$(date '+%Y-%m-%d_%H-%M-%S').log"

# 记录开始时间和激活环境
echo "[$(date '+%Y-%m-%d %H:%M:%S')] 开始运行 GTDB-TK 分析" | tee -a "$LOG_FILE"
echo "[$(date '+%Y-%m-%d %H:%M:%S')] 激活 conda 环境: gtdbtk" | tee -a "$LOG_FILE"
# 1. 手动加载 conda 的环境配置脚本
source /home/zhangm/mambaforge/etc/profile.d/conda.sh|| { echo "[$(date '+%Y-%m-%d %H:%M:%S')] 激活环境失败" | tee -a "$LOG_FILE"; exit 1; }
conda activate gtdbtk || { echo "[$(date '+%Y-%m-%d %H:%M:%S')] 激活环境失败" | tee -a "$LOG_FILE"; exit 1; }
#source /home/zhangm/mambaforge/envs/gtdbtk/bin/activate || { echo "[$(date '+%Y-%m-%d %H:%M:%S')] 激活环境失败" | tee -a "$LOG_FILE"; exit 1; }


# 定义目录
GENOME_DIR="../20_Binning"
OUT_DIR="./gtdbtk_results"
TEMP_DIR="./temp_unzipped"

# 创建目录
mkdir -p "$TEMP_DIR" "$OUT_DIR" || { echo "[$(date '+%Y-%m-%d %H:%M:%S')] 创建目录失败" | tee -a "$LOG_FILE"; exit 1; }

# 解压文件并计时
echo "[$(date '+%Y-%m-%d %H:%M:%S')] 开始解压 .fa.gz 文件" | tee -a "$LOG_FILE"
unzip_start=$(date +%s)
for gz_file in "$GENOME_DIR"/*.fa.gz; do
    [ -f "$gz_file" ] || { echo "[$(date '+%Y-%m-%d %H:%M:%S')] 未找到 .fa.gz 文件" | tee -a "$LOG_FILE"; exit 1; }
    gunzip -c "$gz_file" > "$TEMP_DIR/$(basename "$gz_file" .gz)" || { echo "[$(date '+%Y-%m-%d %H:%M:%S')] 解压失败: $gz_file" | tee -a "$LOG_FILE"; exit 1; }
done
unzip_end=$(date +%s)
unzip_time=$((unzip_end - unzip_start))
echo "[$(date '+%Y-%m-%d %H:%M:%S')] 解压完成，耗时: $unzip_time 秒" | tee -a "$LOG_FILE"

# 运行 GTDB-TK 并计时
echo "[$(date '+%Y-%m-%d %H:%M:%S')] 开始 GTDB-TK classify_wf 分析" | tee -a "$LOG_FILE"
classify_start=$(date +%s)
gtdbtk classify_wf \
    --genome_dir "$TEMP_DIR" \
    --out_dir "$OUT_DIR" \
    --cpus 96 \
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

# 清理临时文件
rm -rf "$TEMP_DIR"
echo "[$(date '+%Y-%m-%d %H:%M:%S')] 临时文件已删除，分析结束" | tee -a "$LOG_FILE"

conda deactivate