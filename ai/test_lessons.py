"""从仓库根目录运行 python -m unittest discover -s ai -v。"""

import asyncio
import json
import os
import sqlite3
import subprocess
import sys
import unittest
from contextlib import closing
from importlib import import_module
from pathlib import Path
from tempfile import TemporaryDirectory

from banklab.loop import run, scripted
from banklab.math_demo import attend, cosine, softmax
from banklab.search import INDEX, extract
from banklab.tools import dispatch
from fastapi.testclient import TestClient
from run import ROOT, lessons


def lesson(name):
    (path,) = [p for p in lessons() if p.parent.name == name]
    return import_module(".".join(path.relative_to(ROOT).with_suffix("").parts))


class Basics(unittest.TestCase):
    def test_math(self):
        self.assertEqual(softmax([1000, 1000]), [0.5, 0.5])
        self.assertEqual(attend([1], [[1], [1]], [[3], [5]])[1], [4])
        with self.assertRaises(ValueError):
            cosine([0], [1])
        self.assertEqual(lesson("sampling").distribution({"a": 1, "b": 2}, 1, 1, 1), {"b": 1})

    def test_cache(self):
        decode = lesson("kv_cache").decode
        out, n = decode([1, 2, 3, 4], True)
        self.assertEqual(n, 4)
        self.assertEqual(decode([1, 2, 3, 4], False), (out, 10))

    def test_chunks(self):
        chunks = lesson("chunking").chunks
        self.assertEqual(list(chunks("abcde", 3, 1)), [(0, 3, "abc"), (2, 5, "cde")])
        with self.assertRaises(ValueError):
            list(chunks("abc", 3, 3))

    def test_retrieval(self):
        self.assertTrue(extract("电子账单下载").startswith("[D1]"))
        self.assertEqual(INDEX.search("换名字"), [])
        self.assertEqual(INDEX.search(""), [])
        self.assertIn("未找到", extract("火星"))
        self.assertEqual(lesson("hybrid").fuse(["D1", "D4"], ["D4", "D3"])[0][0], "D4")

    def test_metrics(self):
        self.assertEqual(lesson("hit_rate").evaluate(1)["平均 Recall@K"], 0.625)
        metrics = lesson("ranking").evaluate(2, 0)
        self.assertEqual(metrics["MRR@K"], 0.75)
        self.assertGreater(metrics["Hit@K"], metrics["MRR@K"])

    def test_context(self):
        pack = lesson("budget").pack
        self.assertEqual(pack("S", [["123", "456"]], "Q", 7), ["S", "Q"])
        with self.assertRaises(ValueError):
            pack("S", [], "Q", 1)

    def test_memory(self):
        store = lesson("window").Memory(1)
        store.preferences["alice"] = "分"
        store.save("alice", "A", "旧", "一")
        store.save("alice", "A", "新", "二")
        self.assertEqual(store.read("alice", "A"), ("分", [("新", "二")]))
        self.assertEqual(store.read("alice", "B"), ("分", []))
        self.assertEqual(store.read("bob", "A"), (None, []))


class Agent(unittest.TestCase):
    def test_tool_validation(self):
        for payload in ("{", "null", '{"month":1}', '{"month":"2026-06","user":"bob"}'):
            self.assertIn("error", dispatch("expenses", payload, user="alice"))
        self.assertIn("error", dispatch("other", "{}", user="alice"))
        self.assertIn("error", dispatch("expenses", "{}", user="unknown"))

    def test_loop(self):
        self.assertIn("700 分", run(user="bob")[-1]["content"])
        with self.assertRaisesRegex(RuntimeError, "轮数"):
            run(rounds=1)
        with self.assertRaisesRegex(RuntimeError, "工具"):
            run(tool_limit=0)
        with self.assertRaises(ValueError):
            run(lambda _: {"role": "assistant", "content": ""})

    def test_multi_tool(self):
        def decide(messages):
            if messages[-1]["role"] == "tool":
                return {"role": "assistant", "content": "完成"}
            reply = scripted(messages)
            reply["tool_calls"].append(
                {"id": "bad", "function": {"name": "bad", "arguments": "{}"}}
            )
            return reply

        result = run(decide)
        self.assertEqual(
            [m["tool_call_id"] for m in result if m["role"] == "tool"], ["demo-1", "bad"]
        )
        self.assertIn("error", json.loads(result[-2]["content"]))

    def test_trace_grading(self):
        grade = lesson("trajectory").grade
        self.assertTrue(all(grade(run()).values()))
        self.assertFalse(grade([run()[-1]])["正确调用"])

    def test_langchain_tools(self):
        state = lesson("tools").build().invoke({"messages": [("human", "六月支出")]})
        messages = state["messages"]
        self.assertEqual([m.type for m in messages], ["human", "ai", "tool", "ai"])
        self.assertEqual(json.loads(messages[2].content)["total_fen"], 4000)

    def test_resume(self):
        with TemporaryDirectory() as folder:
            for decision, expected in [(False, "已取消"), (True, "已生成模拟报表")]:
                _, status = lesson("checkpoint").demo(Path(folder) / f"{decision}.db", decision)
                self.assertEqual(status, expected)

    def test_idempotency(self):
        c = lesson("confirmation")
        a = c.Draft("alice", "1", "June")
        b = c.Draft("alice", "1", "May")
        with closing(sqlite3.connect(":memory:")) as db:
            c.init(db)
            self.assertEqual(c.submit(db, "bob", a, a), "拒绝访问")
            self.assertEqual(c.submit(db, "alice", b, a), "请重新确认")
            self.assertEqual(c.submit(db, "alice", a, a), "已保存")
            self.assertEqual(c.submit(db, "alice", a, a), "重复请求")
            self.assertEqual(c.submit(db, "alice", b, b), "编号冲突")
            self.assertEqual(db.execute("SELECT body FROM reports").fetchall(), [("June",)])

    def test_retry(self):
        with self.assertRaises(TimeoutError):
            asyncio.run(lesson("retry").retry(lambda: asyncio.sleep(5), 2, 0.01))

    def test_skill(self):
        skills = lesson("router")
        items = skills.catalog()
        self.assertIn("分类求和", skills.load("monthly-report", items))
        with self.assertRaises(KeyError):
            skills.load("../unknown", items)

    def test_spans(self):
        child, parent = lesson("spans").investigate("missing")
        self.assertEqual(child["parent"], parent["span_id"])
        self.assertEqual(parent["status"], "KeyError")
        self.assertNotIn("missing", str(child))


class Integration(unittest.TestCase):
    def test_stdio(self):
        names, data = asyncio.run(lesson("stdio").query("2026-06"))
        self.assertIn("monthly_total", names)
        self.assertEqual(data["total_fen"], 4000)

    def test_api(self):
        with TestClient(lesson("api").app) as client:
            self.assertEqual(client.post("/ask", json={"question": "其他"}).status_code, 422)
            self.assertIn("[D2]", client.post("/ask", json={"question": "卡片挂失"}).json()["text"])
            result = client.post("/stream", json={"question": "六月支出"})
            self.assertIn("text/event-stream", result.headers["content-type"])
            items = [
                json.loads(line[6:])
                for line in result.text.splitlines()
                if line.startswith("data: ")
            ]
            self.assertEqual([i["event"] for i in items], ["start", "tool", "answer"])
            self.assertEqual(items[0]["trace_id"], items[-1]["spans"][0]["trace_id"])
            self.assertIn("4000", items[-1]["text"])

    def test_complete_course(self):
        paths = lessons()
        self.assertEqual({int(p.parents[1].name[:2]) for p in paths}, set(range(1, 19)))
        result = subprocess.run(
            check=False,
            args=[sys.executable, str(ROOT / "run.py"), "all"],
            cwd=ROOT.parent,
            env={**os.environ, "PYTHONIOENCODING": "utf-8"},
            capture_output=True,
            encoding="utf-8",
            timeout=90,
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout.count("=== "), len(paths))
