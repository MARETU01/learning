"""最小渐进加载器，只支持这两个示例的一行式元数据。"""

from pathlib import Path

ROOT = Path(__file__).parent / "skills"


def catalog():
    items = {}
    for path in sorted(ROOT.glob("*/SKILL.md")):
        with path.open(encoding="utf-8") as f:
            if next(f).strip() != "---":
                raise ValueError(path)
            meta = {}
            for line in f:
                if line.strip() == "---":
                    break
                key, value = line.split(":", 1)
                meta[key] = value.strip()
            items[meta["name"]] = (meta["description"], path)
    return items


def load(name, items):
    # 输入只能选择已发现的名字，不能直接作为文件路径。
    path = items[name][1]
    return path.read_text(encoding="utf-8").split("---", 2)[2].strip()


if __name__ == "__main__":
    items = catalog()
    print("常驻目录", {k: v[0] for k, v in items.items()})
    for question in ("汇总六月消费", "怎么挂失"):
        choice = "monthly-report" if "汇总" in question else "help-center"
        print(question, "→", choice, load(choice, items))
