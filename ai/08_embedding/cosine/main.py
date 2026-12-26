from math import sumprod

from banklab.math_demo import cosine

if __name__ == "__main__":
    # 三维分别是消费、出行、卡片。手工坐标仅用于展示距离度量。
    query = [1, 1, 0]
    for title, vector in {"交通支出": [1, 1, 0], "总消费": [9, 0, 0], "挂失": [0, 0, 1]}.items():
        print(title, "点积", sumprod(query, vector), "余弦", round(cosine(query, vector), 3))
