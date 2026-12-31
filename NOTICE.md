# NOTICE

非官方同人作品，与上海鹰角网络科技有限公司（Hypergryph）、Yostar 及其关联方没有任何关系，未获其授权或认可。也不是 ArkHarness、ArkGuardRL-Core 或 AlphaArk 的官方仓库。
《明日方舟》及「卫戍协议」相关的名称、角色、文本与数据，版权归原权利人所有，不适用本仓库的许可证。仅供学习交流与个人非商业使用。

| 内容 | 来源 | 许可 |
|---|---|---|
| `arkharness/arkharness.patch` | 修改自 [ArkHarness](https://github.com/ArkStrongholdRL/ArkHarness) 41b4c06，加上它的分支 `codex/core-formation-v2`（8c67cc3）和 `codex/core-track-actions`（5d3dafa）。里面的 `decision-pool.onnx` 由 AlphaArk v0.4.0 的模型代码导出，不含权重。2026-12-31 修改 | GPL-3.0-or-later |
| `arkharness/core.patch` | 修改自 [ArkGuardRL-Core](https://github.com/ArkStrongholdRL/ArkGuardRL-Core) v0.5.2。终极模拟的首领规则表来自 AlphaArk v0.4.0，是游戏数据。2026-12-31 修改 | 代码 GPL-3.0-or-later，游戏数据版权归原权利人 |
| `arkharness/fuzou-coop-0.7.0.zip` | 打过上面两个补丁的 ArkHarness 文件和 Core 的 Windows 安装文件，安装脚本是本仓库的 | GPL-3.0-or-later，源码就是上面两个补丁加对应的提交 |
| 上面这个 zip 里的 `econ-v0.4.0` | [AlphaArk](https://github.com/Archettto/alpha-ark) v0.4.0 发布的模型，作者 Archettto，原样未改 | [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/)，仅限非商业使用 |
| `sim/core_fuzou.patch` | 修改自 [ArkGuardRL-Core](https://github.com/ArkStrongholdRL/ArkGuardRL-Core) v0.5.2，部分规则和模型输入的写法来自 [AlphaArk](https://github.com/Archettto/alpha-ark) v0.4.0。2026-12-31 修改 | GPL-3.0-or-later |
| `sim/alphaark/alphaark_fuzou.patch` | 修改自 AlphaArk v0.4.0。2026-12-30 修改 | GPL-3.0-or-later |
| `sim/` 里的脚本 | 本仓库 | GPL-3.0-or-later |
| 其他 AlphaArk 模型 | 不在仓库里，`setup.sh` 从 AlphaArk 的 GitHub Releases 下载 | CC BY-NC 4.0，仅限非商业使用 |
| 站位模型 V3（`formation-v3.genrs`）和识别模型 | 不在仓库里，安装程序和 `setup.sh` 从 ArkHarness 在 ModelScope 的 [HarcoChen/ark-field](https://modelscope.cn/models/HarcoChen/ark-field) 下载 | 按发布页的说明，不得商用 |
| 其他游戏数据 | 不在仓库里，`setup.sh` 从 [ArkHarness-static](https://github.com/ArkStrongholdRL/ArkHarness-static)、AlphaArk 和 [Stronghold-Protocol](https://github.com/sganggs/Stronghold-Protocol) 下载 | 版权归原权利人 |

ArkGuardRL-Core 和 AlphaArk 的规则、数据格式和战斗模拟移植自 Stronghold-Protocol（GPL-3.0-or-later）。
