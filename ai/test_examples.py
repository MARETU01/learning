"""在 ai/ 下运行 python -m unittest -v test_examples。"""

import unittest
from contextlib import redirect_stdout
from io import StringIO

from agent_loop.step_limit.main import run
from embeddings.cosine.main import cosine
from evaluation.hit_rate.main import CASES, hit_rate
from harness.confirmation.main import submit
from rag.retrieval.main import build_prompt
from tool_calling.dispatch.main import dispatch


class ExampleTests(unittest.TestCase):
    def test_tool_validation(self):
        self.assertEqual(dispatch("ticket_status", {"ticket": "T01"}), "处理中")
        for args in [{}, {"ticket": 1}, {"ticket": "T01", "extra": True}]:
            with self.subTest(args=args), self.assertRaises(ValueError):
                dispatch("ticket_status", args)

    def test_step_limit(self):
        with redirect_stdout(StringIO()):
            self.assertEqual(run(), "工单状态为处理中")
            with self.assertRaisesRegex(RuntimeError, "步数上限"):
                run(repeat=True, max_steps=2)

    def test_cosine(self):
        self.assertAlmostEqual(cosine((1, 1), (5, 5)), 1)
        with self.assertRaises(ValueError):
            cosine((1, 1), (0, 0))

    def test_retrieval(self):
        self.assertIn("[B]", build_prompt("查询工单"))
        self.assertIn("资料不足", build_prompt("营业时间"))

    def test_hit_rate(self):
        self.assertAlmostEqual(hit_rate(CASES, 1), 1 / 3)
        self.assertAlmostEqual(hit_rate(CASES, 2), 2 / 3)

    def test_confirmation(self):
        submitted = set()
        draft = ("T01", "复核账单")
        self.assertEqual(submit(draft, None, submitted), "等待确认")
        self.assertEqual(submit(("T01", "补发账单"), draft, submitted), "等待确认")
        self.assertFalse(submitted)
        self.assertEqual(submit(draft, draft, submitted), "模拟提交成功")
        self.assertEqual(submit(draft, draft, submitted), "已提交，跳过重复请求")
        self.assertEqual(submitted, {draft})
