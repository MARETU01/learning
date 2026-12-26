from banklab.search import INDEX

if __name__ == "__main__":
    for q in ("账单", "账单提醒", "下载电子账单", "火星"):
        print(q, "归一化查询", INDEX.encode(q))
        print("候选文档", INDEX.search(q))
