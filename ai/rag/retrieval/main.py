"""最小检索实验。以关键词匹配代替向量检索，打印交给模型的上下文。"""

DOCUMENTS = {
    "A": ("电子账单", "在账单页选择下载。"),
    "B": ("工单", "在服务记录页查看进度。"),
}


def build_prompt(question):
    hits = [
        f"[{source}] {keyword}：{text}"
        for source, (keyword, text) in DOCUMENTS.items()
        if keyword in question
    ]
    if not hits:
        return "资料不足，转人工核实。"
    return "\n".join(["仅使用以下资料回答并标注来源。", *hits, question])


if __name__ == "__main__":
    for query in ["电子账单怎么下载？", "如何查询工单？", "网点几点开门？"]:
        print(build_prompt(query), end="\n\n")
