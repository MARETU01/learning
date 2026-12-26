from banklab.search import DOCS, INDEX

if __name__ == "__main__":
    for query in ("电子账单", "账单如何下载", "卡片不见了", "天气"):
        exact = [k for k, v in DOCS.items() if query in v]
        print(query, "整串匹配", exact, "双字词片", INDEX.search(query))
