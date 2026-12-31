#!/bin/bash
# 对照用：在 AlphaArk v0.4.0 自己的引擎里跑四人终极模拟。0 号席是复奏，另外三席是 阿米娅、华法琳、小贾斯汀，一直用攻略原来的经济模型，不搜索。
# 用法：bash run.sh <方案> <局数> <起始种子> [并行数，默认 4] [工作目录，默认在本文件旁边的 work]
#   base    复奏也用攻略原来的经济模型 econ-v0.3.1
#   new     复奏换成 econ-v0.4.0（带叠层方案和换人）
#   search  new，再打开它自带的搜索：第 1～13 回合和两个首领回合，开打前试打很多种站位。单核 2～5 分钟一局
# 四席的站位模型都是 placement-v0.3.0（引擎只收一个）。要比较的两组必须用同样的起始种子和局数。结果在 <工作目录>/out/<方案>/
set -euo pipefail
ARM=$1; GAMES=$2; SEED=$3; JOBS=${4:-4}
HERE=$(cd "$(dirname "$0")" && pwd); W=$(cd "${5:-$HERE/work}" && pwd); A=$W/alpha; OUT=$W/out/$ARM; OLD=$A/models/econ-v0.3.1
TEAM=band_amiya=$OLD,band_takecare=$OLD,band_fund=$OLD
case $ARM in
  base)   TEAM=$TEAM,band_bonus=$OLD ;;
  new)    ;;
  search) export ECON_LAYOUT_SEARCH=80:3:6:16:4 ECON_BOSS_SEARCH=32:3:6:12 ;;
  *) echo "方案只有 base、new、search" >&2; exit 2 ;;
esac
export ECON_MODE=mode_multi_abyss ECON_COOP_BANDS=band_bonus,band_amiya,band_takecare,band_fund ECON_COOP_POOL=$TEAM ECON_COOP_POOL_P=1
set +u; source "$A/env.sh"; source "$A/scripts/plan_env.sh" "$ECON_GEN_RS" "$LAYER_TAB"; set -u
# 实机规则，和它的正式测试脚本一致
export SH_REAL_FIXES=all SH_DEV_FIXES=all SH_LIVE_LAYERS=all SH_COCOON_FIX=1 SH_ITEM_ROW=1 SH_NO_AUTOSELL=1 SH_OFFER_LOCK=1 SH_BOSSES=1 SH_LITE=1 \
  ECON_OFFER_WAIT=1 ECON_ITEM_DESTROY=0 ECON_NO_ITEM_SELL=1 ECON_EVAL_GREEDY=0 OMP_NUM_THREADS=1
grep -qF "$A/engine/" "$A/engine/target/release/sh_env" || { echo "没编译过，或者文件夹搬过家：先跑 bash setup.sh" >&2; exit 1; }
mkdir -p "$OUT"; cd "$A/training/econ/full"
"$A/engine/target/release/sh_env" "$OUT/run_$SEED" policy "$GAMES" "$SEED" "$A/models/econ-v0.4.0" 1 "$JOBS" > "$OUT/env_$SEED.log" 2> "$OUT/env_$SEED.err" || { tail -5 "$OUT/env_$SEED.err"; exit 1; }
echo "$ARM：$GAMES 局，种子从 $SEED 起，用时 $SECONDS 秒"
