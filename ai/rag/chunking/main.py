"""固定长度切块。用跨边界的关键词测试召回，再计算重复存储的代价。"""


def split(text: str, size: int, overlap: int):
    if not 0 <= overlap < size:
        raise ValueError("需要 0 ≤ overlap < size")
    for start in range(0, len(text), size - overlap):
        end = min(start + size, len(text))
        yield start, end, text[start:end]
        if end == len(text):
            break


if __name__ == "__main__":
    text = "进入个人中心下载电子账单，选择月份并保存文件。"
    keyword = "电子账单"
    for overlap in (0, 2, 4):
        print(f"=== 每块 10 个字符，重叠 {overlap} 个字符 ===")
        chunks = list(split(text, 10, overlap))
        for start, end, chunk in chunks:
            print(f"[{start:2}, {end:2}) {chunk}", "← 命中" if keyword in chunk else "")
        print("入库字符总数", sum(len(chunk) for _, _, chunk in chunks))
        print("包含完整关键词的块数", sum(keyword in chunk for _, _, chunk in chunks))
