from banklab.math_demo import attend


def project(x):
    # 简化投影。缓存的是 K 和 V，新的 Q 仍要与所有可见 K 做点积。
    return [x, 1], [x * 2, -x]


def decode(sequence, cache):
    keys, values, outputs = [], [], []
    count = 0
    for i, x in enumerate(sequence):
        if not cache:
            keys.clear()
            values.clear()
        for token in sequence[len(keys) : i + 1]:
            k, v = project(token)
            keys.append(k)
            values.append(v)
            count += 1
        outputs.append(attend([x, 1], keys, values)[1])
    return outputs, count


if __name__ == "__main__":
    plain, a = decode([1, 3, 2, 4], False)
    cached, b = decode([1, 3, 2, 4], True)
    print("每步输出一致", plain == cached, "K/V 投影次数", a, "→", b)
