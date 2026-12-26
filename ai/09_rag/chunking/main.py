def chunks(text, width, overlap):
    if not 0 <= overlap < width:
        raise ValueError("重叠长度必须非负且小于块长")
    for start in range(0, len(text), width - overlap):
        end = min(start + width, len(text))
        yield start, end, text[start:end]
        if end == len(text):
            break


if __name__ == "__main__":
    text = "模拟账户指南：电子账单每月生成，出账日可在设置中查询。"
    for overlap in (0, 4):
        parts = list(chunks(text, 9, overlap))
        print(parts, "能否完整搜到电子账单", any("电子账单" in s for _, _, s in parts))
