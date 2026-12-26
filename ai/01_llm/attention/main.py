from banklab.math_demo import attend

if __name__ == "__main__":
    # 两个维度分别代表“账单”和“挂失”。实际 Q/K/V 来自模型学到的投影。
    keys = [[1, 0], [0, 1], [1, 1]]
    values = [[10, 0], [0, 20], [3, 3]]
    for query in ([3, 0], [0, 3]):
        weights, output = attend(query, keys, values)
        print("查询", query, "注意力", [round(w, 3) for w in weights], "输出", output)
