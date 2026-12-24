"""在 ai/ 下运行 python -m unittest -v test_examples。"""

import sys
import unittest
from contextlib import redirect_stdout
from io import StringIO
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from ai.agent_loop.step_limit.main import run
from ai.embeddings.cosine.main import cosine
from ai.evaluation.hit_rate.main import CASES, hit_rate
from ai.evaluation.ranking.main import CASES as RANKING_CASES, evaluate
from ai.harness.confirmation.main import submit
from ai.llm.attention.main import attend
from ai.llm.kv_cache.main import decode
from ai.llm.sampling.main import distribution
from ai.llm.tokenization.main import encode, merge, train
from ai.rag.chunking.main import split
from ai.rag.retrieval.main import build_prompt
from ai.rag.tfidf.main import search
from ai.tool_calling.dispatch.main import dispatch


class ExampleTests(unittest.TestCase):
    def test_bpe(self):
        self.assertEqual(merge(list("aaa"), ("a", "a")), ["aa", "a"])
        with redirect_stdout(StringIO()):
            rules = train(["账单", "电子账单", "账单下载"], 3)
        self.assertEqual(encode("电子账单下载", rules), ["电子账单", "下", "载"])

    def test_mask_future(self):
        _, weights, result = attend([1], [[1], [100]], [[5], [100]], position=0, causal=True)
        self.assertEqual(weights, [1, 0])
        self.assertEqual(result, [5])

    def test_kv_cache(self):
        seq = [[1, 0], [0, 1], [1, 1], [2, 1]]
        with redirect_stdout(StringIO()):
            full, baseline = decode(seq, cached=False)
            incremental, actual = decode(seq, cached=True)
        self.assertEqual(full, incremental)
        self.assertEqual((baseline, actual), (10, 4))

    def test_sampling(self):
        scores = {"a": 1001, "b": 1000, "c": 999}
        self.assertEqual(distribution(scores, temperature=0), {"a": 1})
        self.assertEqual(distribution(scores, top_p=0.5), {"a": 1})
        probs = distribution(scores, top_k=2)
        self.assertEqual(set(probs), {"a", "b"})
        self.assertAlmostEqual(sum(probs.values()), 1)
        with self.assertRaises(ValueError):
            distribution(scores, top_p=0)

    def test_chunking(self):
        self.assertEqual(list(split("12345", 3, 1)), [(0, 3, "123"), (2, 5, "345")])
        with self.assertRaises(ValueError):
            list(split("123", 3, 3))

    def test_ranking(self):
        self.assertFalse(search("营业时间"))
        self.assertEqual([s for s, _, _ in search("电子账单地址怎么改？")], ["A", "D"])
        with redirect_stdout(StringIO()):
            scores = evaluate(RANKING_CASES, 0.15)
        self.assertEqual(scores, {"Hit@1": 4/6, "Hit@2": 5/6, "MRR": 0.75})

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
