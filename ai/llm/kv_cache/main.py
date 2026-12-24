"""同一个前缀逐步增长，比较每次重算 K/V 和缓存历史 K/V 的投影次数。"""

import sys
from pathlib import Path

if __name__ == "__main__":
    sys.path.insert(0, str(Path(__file__).resolve().parents[3]))  # 允许直接运行这个文件

from ai.llm.attention.main import attend


def project(x):
    # 把二维输入乘以固定矩阵，模拟单层中每个位置的 K 和 V 投影。
    a, b = x
    return [a + b, b], [a, a - b]


def decode(inputs, *, cached):
    keys, values = [], []
    projections = 0
    outputs = []
    for i, query in enumerate(inputs):
        if not cached:
            keys.clear()
            values.clear()
        # 演示时直接把当前输入当作 Q。缓存模式下前 i 个位置的 K/V 已经可用。
        for x in inputs[len(keys):i + 1]:
            key, value = project(x)
            keys.append(key)
            values.append(value)
            projections += 1
        _, _, output = attend(query, keys, values, position=i, causal=True)
        outputs.append(output)
        print(f"第 {i + 1} 步，累计投影 {projections} 次，读取 {len(keys)} 对 K/V，输出 {output}")
    return outputs, projections


if __name__ == "__main__":
    sequence = [[1, 0], [0, 1], [1, 1], [2, 1]]
    print("1) 每步重算整个前缀")
    full, baseline = decode(sequence, cached=False)
    print("2) 只投影新增位置")
    incremental, actual = decode(sequence, cached=True)
    print("3) 输出完全一致", full == incremental, "省下的投影次数", baseline - actual)
    print("这里统计单层 K/V 投影次数。计算当前注意力仍要读取历史 K/V。")
