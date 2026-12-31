#!/bin/bash
# 对照用：AlphaArk v0.4.0 自己的引擎。拉固定版本的代码、数据和权重，打一个小补丁，编译。
# 补丁只管一件事：econ-v0.4.0 的两项新输入只给用它的那一席，用旧模型的席位拿自己练过的输入。原版是全局开关，新旧模型同场时旧的会变弱。
# 用法：bash setup.sh [工作目录，默认在本文件旁边的 work]
# 需要 git、curl 和 Rust（rustup）。只在 Linux 上试过。
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
W=${1:-$HERE/work}; mkdir -p "$W"; W=$(cd "$W" && pwd); A=$W/alpha
COMMIT=74913c77c39fb62aa1d7f22954b843c08bc1e6d1   # v0.4.0

echo "1/3 代码和数据"
[ -d "$A/.git" ] || git clone -q https://github.com/Archettto/alpha-ark.git "$A"
[ "$(git -C "$A" rev-parse HEAD)" = "$COMMIT" ] || git -C "$A" checkout -q "$COMMIT"
bash "$A/scripts/fetch_upstream.sh"
grep -q "fn wide_net" "$A/engine/src/env.rs" || git -C "$A" apply "$HERE/alphaark_fuzou.patch"

echo "2/3 权重"
mkdir -p "$A/models"
fetch() {  # <版本> <文件名> <sha256>
  local f=$A/models/$2 ok
  ok="$3  $f"
  if [ -f "$f" ] && echo "$ok" | sha256sum -c --quiet - 2>/dev/null; then return; fi
  curl -fsSL --retry 3 -o "$f" "https://github.com/Archettto/alpha-ark/releases/download/$1/$2"
  echo "$ok" | sha256sum -c --quiet -
}
fetch v0.3.1 econ-v0.3.1                  bb2f8abaf42d01757da0d2415dad76da78fa77188a2cc0dfcc4f9372c853b82d
fetch v0.3.1 econ-v0.3.1.json             b64b91aad4e715c2234b2abe6691124f7758ac757077980a92ee06dbd1fc7de6
fetch v0.4.0 econ-v0.4.0                  fff9ab4cd64867fc10311d0bebe95e0bcd771b8488c649d2595e3241e853af3f
fetch v0.4.0 econ-v0.4.0.json             38fc2d6619bb91cce96203ab951a26ac0dee55e8ebf788a4f21ebe04c718064a
fetch v0.4.0 placement-v0.3.0.genrs       b3a5b983090815574388e5d53534c6b194c93095cae14b90e76d66c655e1fca6
fetch v0.4.0 layer-table-coop-v0.4.0.json cdf89a7395c4b94a81dde5e4c9d543aff952c3bfc50193d8f436bc100aa7f596

echo "3/3 编译"
# 它的数据路径是编译时写进程序里的：文件夹搬过家，就让它重新编译
B=$A/engine/target/release/sh_env
[ ! -f "$B" ] || grep -qF "$A/engine/" "$B" || touch "$A/engine/src/version.rs"
(cd "$A/engine" && cargo build --release --locked --bin sh_env ${JOBS:+-j $JOBS})
echo "好了：$A/engine/target/release/sh_env"
