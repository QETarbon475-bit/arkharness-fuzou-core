#!/bin/bash
# 跑一组四人终极模拟。0 号席是复奏，另外三席是 阿米娅、华法琳、小贾斯汀，一直用攻略原来的模型。
# 用法：bash run.sh <方案> <局数> <起始种子> [并行数，默认 4] [工作目录，默认在本文件旁边的 work]
#   base   复奏也用攻略原来的模型（econ-v0.3.1 + placement-v0.2.0）
#   new    只把复奏的经济模型换成 AlphaArk 12 月 30 日发布的 econ-v0.4.0，它要的三项输入一起打开
#   best   new，再加上开打前试打选站位（第 5～13 回合和第 15 回合）。单核 1 分多钟一局
#   下面四个照 ArkHarness 联机时的配置（「AlphaArk 多指挥官」，指挥官复奏，自选带赤刃明霄陈和莫菲丝）：
#   ark070 0.7.0 现在的样子：经济模型 econ-v0.3.0，站位 placement-v0.2.0，开打前不比较
#   ark_v3 站位换成 Core 的 V3，开打前用 Core 自己的 rehearse 比较，首领回合按四人局的打法
#   ark    ark_v3 再把经济模型换成 econ-v0.4.0，也就是 ../arkharness/ 里的安装包。看不到队友的场，和实机一样
#   ark0   ark 不带自选，也就是装好安装包以后，再把游戏里的自选编队清空
#          ArkHarness 里试打限时 5 秒，这里不限。单核约半分钟一局
#   其他名字：只用你自己在环境变量里设的开关，见 说明.md
# 要比较的两组必须用同样的起始种子和局数。结果在 <工作目录>/out/<方案>/
set -euo pipefail
ARM=$1; GAMES=$2; SEED=$3; JOBS=${4:-4}
HERE=$(cd "$(dirname "$0")" && pwd); W=$(cd "${5:-$HERE/work}" && pwd); D=$W/data; OUT=$W/out/$ARM
case $ARM in
  base) ;;
  new)  export ECON_COOP_NETS=band_bonus=$W/weights/econ-v0.4.0 SH_POOL_FEAT=1 ECON_LAYER_FULL=1 ECON_NO_LINK=1 ;;
  best) export ECON_COOP_NETS=band_bonus=$W/weights/econ-v0.4.0 SH_POOL_FEAT=1 ECON_LAYER_FULL=1 ECON_NO_LINK=1 \
          X_NORM=16:16:2:4:6:2 X_NORM_FROM=5 X_LEAD=16:16:2:4:8:3 X_LEAD_LINEUP=2:4:8 X_LEAD_KNOW=mates ;;
  ark070|ark_v3|ark) export X_DIY=char_1050_chen3,char_4152_morphs ;;&
  ark0) export X_DIY=none ;;&
  ark070|ark_v3) export ECON_COOP_NETS=band_bonus=$W/weights/econ-v0.3.0 ;;&
  ark|ark0) export ECON_COOP_NETS=band_bonus=$W/weights/econ-v0.4.0 SH_POOL_FEAT=1 ECON_LAYER_FULL=1 ECON_NO_LINK=1 X_TEAM_BLIND=1 ;;&
  ark|ark0|ark_v3) export X_SEAT0_NORMAL=$W/weights/formation-v3.genrs X_SEAT0_LEADER=$W/weights/formation-v3.genrs X_SOLO_VIEW=live \
                X_SEAT0_REHEARSE=16:6 X_SEAT0_REHEARSE_LEADER=16:6 X_PREVIEW_SIDE=team ;;
esac
export ECON_VERSION=act3autochess@V3_1_2 SH_DATA_DIR=$D/data/stronghold-protocol/act3autochess-v3_1_2 SH_ECON_DIR=$D/training/econ \
  SH_TABLES=$D/engine/tables_v3_1_2.json SH_LOADOUT=$D/data/loadout_v3_1_2.json SH_DIY=$D/engine/diy_v3_1_2.json SH_SIMDATA=$D/data/simdata_v3_1_2_diy_p1.json \
  SH_LOADOUT_ID=0 ECON_DIY=1 ECON_DIY_POOL=$D/data/pool/diy_pool.json ECON_DIY_TIERS=5 ECON_GEN_MODE=b ECON_REAL=1 ECON_REAL_PICK=all ECON_REAL_TB_MODE=linear \
  ECON_REAL_TB_FA=0.5 ECON_REAL_TB_HC=0.5 ECON_REAL_RW=1 ECON_COMP=0 ECON_PHI=0 ECON_SALT=0 ECON_NOHUNT=1 ECON_PICK_METRIC=mean ECON_MORPHFEAT=1 ECON_LINEUP14=1 \
  ECON_POTENTIAL=1 "ECON_CULTIVATE=6=3,*=0" ECON_NO_ITEM_SELL=1 ECON_OFFER_WAIT=1 ECON_ITEM_DESTROY=0 ECON_OFFER_FEAT=1 ECON_MERGE_FEAT=1 SH_MAP_FEAT=1 SH_ITEM_ROW=1 \
  SH_NO_AUTOSELL=1 SH_OFFER_LOCK=1 SH_LIVE_LAYERS=all SH_BOSSES=1 SH_LITE=1 ECON_EVAL_GREEDY=0 SH_EQUIP_BAN=chess_item_5_06:chess_ OMP_NUM_THREADS=1 \
  ECON_MODE=mode_multi_abyss SH_ENEMY_BUFFS=$W/alpha/training/econ/full/enemy_buffs_multi_abyss.json SH_BOSSRULES=$W/bossrules.json SH_REAL_FIXES=all \
  ECON_COOP_BANDS=band_bonus,band_amiya,band_takecare,band_fund ECON_GEN_RS=$W/weights/placement-v0.2.0-v3_1_2.genrs X_PROJECT=0
mkdir -p "$OUT"; cd "$W/alpha/training/econ/full"
env | grep -E '^(X_|ECON_COOP|ECON_GEN_RS|SH_POOL_FEAT|ECON_LAYER_FULL|ECON_NO_LINK)' | sort > "$OUT/switches_$SEED.txt"
"$W/sh_env" "$OUT/run_$SEED" policy "$GAMES" "$SEED" "$W/weights/econ-v0.3.1" 1 "$JOBS" > "$OUT/env_$SEED.log" 2> "$OUT/env_$SEED.err" || { tail -5 "$OUT/env_$SEED.err"; exit 1; }
echo "$ARM：$GAMES 局，种子从 $SEED 起，用时 $SECONDS 秒"
