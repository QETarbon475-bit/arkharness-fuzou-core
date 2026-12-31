"""比较几组对局：同一个种子配对，只看 0 号席（复奏）。
用法：python3 compare.py <工作目录>/out <基准方案> <方案> [<方案> ...] [--seeds 起-止]

每秒伤害 = 自己在隐秘战打的伤害 ÷ 战斗秒数（1 秒倒计时 = 1.5 秒战斗）。
Core 的记录里没打死的局也有时长，一起算；AlphaArk 的记录只有打死的局才有时长，所以那边只算两组都打死的局。
倍数是两组平均值之比；括号里是按对局重抽样得到的 95% 区间，区间跨过 1（或 0 点）就是分不出差别。"""
import glob, json, random, sys
from statistics import mean, median

args = sys.argv[1:]
rng = None
if '--seeds' in args:
    i = args.index('--seeds')
    a, b = args[i + 1].split('-')
    rng = (int(a), int(b))
    del args[i:i + 2]
if len(args) < 3:
    raise SystemExit(__doc__)
root, base, arms = args[0], args[1], args[2:]
random.seed(1)


def load(arm):
    out = {}
    for p in sorted(glob.glob(f'{root}/{arm}/run_*/games.json')):
        for g in json.load(open(p, encoding='utf8'))['games']:
            if g['band'] != 'band_bonus' or g.get('err') or (rng and not rng[0] <= g['seed'] <= rng[1]):
                continue
            r, c = g['real'], g['real']['coop']
            x = dict(kill=bool(r['hcl']), share=c['hcDmg'])
            sec = c.get('hcDur') or (c.get('hcSec') if r['hcl'] else None)
            if sec:
                x['dur'] = sec * 1.5
                x['dps'] = c['hcHp'] / x['dur']
            out[g['seed']] = x
    if not out:
        raise SystemExit(f'没有找到 {root}/{arm} 的结果')
    return out


def boot(xs, f, n=3000):
    k = len(xs)
    v = sorted(f([xs[random.randrange(k)] for _ in range(k)]) for _ in range(n))
    return v[int(n * .025)], v[int(n * .975)]


B = load(base)
for a in [base] + arms:
    A = B if a == base else load(a)
    h = [x for x in A.values() if 'dps' in x]
    print(f"{a}：{len(A)} 局，隐秘击杀 {mean(x['kill'] for x in A.values()):.1%}，时长中位 {median(x['dur'] for x in h):.0f} 秒，"
          f"自己每秒 {mean(x['dps'] for x in h) / 1e4:.1f} 万，占比 {mean(x['share'] for x in h):.1%}")
    if a == base:
        continue
    s = sorted(set(A) & set(B))
    v = [A[q]['kill'] - B[q]['kill'] for q in s]
    lo, hi = boot(v, mean)
    t = [(B[q], A[q]) for q in s if 'dps' in B[q] and 'dps' in A[q]]
    line = [f"    和 {base} 配对 {len(s)} 局：击杀 {mean(v) * 100:+.1f} 点（{lo * 100:+.1f}～{hi * 100:+.1f}）"]
    for k, n in (('dps', '每秒伤害'), ('dur', '时长'), ('share', '占比')):
        ratio = lambda z: mean(y[k] for _, y in z) / mean(x[k] for x, _ in z)
        lo, hi = boot(t, ratio)
        line.append(f"{n} ×{ratio(t):.2f}（{lo:.2f}～{hi:.2f}）")
    print('，'.join(line))
