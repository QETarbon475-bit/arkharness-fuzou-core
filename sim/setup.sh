#!/bin/bash
# 复奏四人联机实验：拉固定版本的代码和权重，打补丁，准备数据，编译。
# 用法：bash setup.sh [工作目录，默认在本文件旁边的 work]
# 需要 git、curl、python3 和 Rust（rustup）。只在 Linux 上试过。V3 站位权重（55 MB）来自 ModelScope，其余都来自 GitHub。
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
W=${1:-$HERE/work}; mkdir -p "$W/weights"; W=$(cd "$W" && pwd)

repo() {  # <目录> <GitHub 仓库> <提交>
  [ -d "$W/$1/.git" ] || git clone -q "https://github.com/$2.git" "$W/$1"
  [ "$(git -C "$W/$1" rev-parse HEAD)" = "$3" ] || git -C "$W/$1" checkout -q "$3"
}
fetch() {  # <文件名> <sha256> <网址>
  local ok="$2  $W/weights/$1"
  if [ -f "$W/weights/$1" ] && echo "$ok" | sha256sum -c --quiet - 2>/dev/null; then return; fi
  curl -fsSL --retry 3 -o "$W/weights/$1" "$3"
  echo "$ok" | sha256sum -c --quiet -
}

echo "1/4 代码"
repo core   ArkStrongholdRL/ArkGuardRL-Core    84f4de1e2e48153ed260bff1a75f79ed2e5dd0bd   # v0.5.2
repo static ArkStrongholdRL/ArkHarness-static  611521ed0aef1ada6a957d8d21f822ac51b541c7
repo alpha  Archettto/alpha-ark                74913c77c39fb62aa1d7f22954b843c08bc1e6d1   # v0.4.0，只用它的联机敌人表和首领规则
[ -f "$W/core/crates/act3/src/coop/lead.rs" ] || git -C "$W/core" apply "$HERE/core_fuzou.patch"

echo "2/4 权重"
R=https://github.com/Archettto/alpha-ark/releases/download
fetch econ-v0.3.1            bb2f8abaf42d01757da0d2415dad76da78fa77188a2cc0dfcc4f9372c853b82d $R/v0.3.1/econ-v0.3.1
fetch econ-v0.3.1.json       b64b91aad4e715c2234b2abe6691124f7758ac757077980a92ee06dbd1fc7de6 $R/v0.3.1/econ-v0.3.1.json
fetch econ-v0.3.0            ada427681431824c859ba67b968232b29745b1d8f49114aec7ba2be34098b131 $R/v0.3.0/econ-v0.3.0
fetch econ-v0.3.0.json       b64b91aad4e715c2234b2abe6691124f7758ac757077980a92ee06dbd1fc7de6 $R/v0.3.0/econ-v0.3.0.json
fetch econ-v0.4.0            fff9ab4cd64867fc10311d0bebe95e0bcd771b8488c649d2595e3241e853af3f $R/v0.4.0/econ-v0.4.0
fetch econ-v0.4.0.json       38fc2d6619bb91cce96203ab951a26ac0dee55e8ebf788a4f21ebe04c718064a $R/v0.4.0/econ-v0.4.0.json
fetch placement-v0.2.0.genrs f97cef538b69e0e194a7924ef482cf2c3ec282c14700ec036704024c09bfa82a $R/v0.3.1/placement-v0.2.0.genrs
fetch formation-v3.genrs     5be2a38e5ebd22924d03be1e7a12504f6ddd730fa5e3942a141ae5612bcccda7 \
  https://modelscope.cn/models/HarcoChen/ark-field/resolve/d331c965cda172627dac0396209c4c3c4def14b2/placement/v3_1_2/formation-v3.genrs

echo "3/4 数据"
python3 - "$W" <<'P'
import json, shutil, sys
w = sys.argv[1]
# 站位权重写的是 V3_1_1，Core 只收 V3_1_2；两版的站位用表相同，ArkHarness 也是这样改标签
s = open(w + '/weights/placement-v0.2.0.genrs', 'rb').read()
a, b = b'"act3autochess@V3_1_1"', b'"act3autochess@V3_1_2"'
assert s.count(a) == 1
open(w + '/weights/placement-v0.2.0-v3_1_2.genrs', 'wb').write(s.replace(a, b))
# Core 自己的数据准备和检查。它还要一份自带的站位权重（在 ModelScope 上），这个实验用不到，拿上面这份顶替，其余检查照旧
import pathlib
sys.path.insert(0, w + '/core/tools')
import prepare_data as P
data = pathlib.Path(w + '/data')
if not data.exists():
    model, tmp = pathlib.Path(w + '/weights/placement-v0.2.0-v3_1_2.genrs'), pathlib.Path(w + '/data.tmp')
    shutil.rmtree(tmp, ignore_errors=True)
    P.PINS['formation_sha256'] = P.digest(model)
    P.build_static(pathlib.Path(w + '/static'), model, tmp)
    P.fingerprint(tmp, static=True)
    tmp.rename(data)
# 首领战计时：1 秒倒计时 = 1.5 秒战斗，120 秒后开始扣血
d = json.load(open(w + '/alpha/data/bossrules_mode_multi_abyss.json'))
d['timeScale'] = 1.5
d['overtimeAfterReal'] = 120
json.dump(d, open(w + '/bossrules.json', 'w'), ensure_ascii=False)
P

echo "4/4 编译"
(cd "$W/core" && RUSTFLAGS="-Ctarget-cpu=native" cargo build --release --locked -p stronghold_rs --features legacy-tools --bin sh_env --target-dir "$W/target" ${JOBS:+-j $JOBS})
cp "$W/target/release/sh_env" "$W/sh_env"
echo "好了：$W/sh_env"
