"""统一入口。脚本所在的 ai/ 在导入路径中，所有课程共用 banklab。"""

import argparse
import os
import sys
from pathlib import Path
from runpy import run_path

ROOT = Path(__file__).resolve().parent


def lessons():
    return sorted(ROOT.glob("[0-9][0-9]_*/*/main.py"))


def main():
    parser = argparse.ArgumentParser(description="按章节编号或示例名运行，默认只列目录。")
    parser.add_argument("lesson", nargs="?", help="例如 05、tools、all")
    parser.add_argument("--live", action="store_true", help="只允许显式选择单个联网实验")
    parser.add_argument("--serve", action="store_true", help="在回环地址启动 api 示例")
    args = parser.parse_args()
    if not args.lesson:
        for path in lessons():
            print(path.parent.relative_to(ROOT).as_posix())
        return
    selected = [
        p for p in lessons() if args.lesson in ("all", p.parent.name, p.parents[1].name[:2])
    ]
    if not selected:
        parser.error("没有匹配的课程，请先运行 python ai/run.py")
    if args.live and args.lesson not in {
        "messages",
        "step_limit",
        "chat",
        "history",
        "stream",
        "tools",
        "structured",
        "grounded",
        "parallel",
        "hybrid",
    }:
        parser.error("--live 需要指定支持联网的单个示例名，见 ai/README.md")
    if args.serve and args.lesson != "api":
        parser.error("启动服务请用 api --serve")
    # 避免继承外部环境里的自动追踪开关。课程只打印本地日志。
    for key in ("LANGCHAIN_TRACING", "LANGCHAIN_TRACING_V2", "LANGSMITH_TRACING"):
        os.environ[key] = "false"
    sys.argv[1:] = (["--live"] if args.live else []) + (["--serve"] if args.serve else [])
    for path in selected:
        print(f"\n=== {path.parent.relative_to(ROOT).as_posix()} ===", flush=True)
        run_path(str(path), run_name="__main__")


if __name__ == "__main__":
    main()
