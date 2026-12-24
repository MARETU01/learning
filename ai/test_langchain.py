"""用回环地址上的临时 HTTP 服务测试真实 SDK，不读 ai/.env，也不使用外部模型。"""

import json
import sys
import unittest
from collections import deque
from contextlib import redirect_stdout
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from io import StringIO
from pathlib import Path
from tempfile import TemporaryDirectory
from threading import Thread
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from ai.langchain.chat.main import chat
from ai.langchain.history.main import turn
from ai.langchain.rag.main import answer
from ai.langchain.stream.main import explain
from ai.langchain.structured.main import extract
from ai.langchain.tools.main import lookup
from ai.llm_client import ConfigError, create_model, run_lesson


def tool_call(name, args):
    return {"role": "assistant", "content": None, "tool_calls": [{
        "id": "call_1", "type": "function",
        "function": {"name": name, "arguments": json.dumps(args)},
    }]}


class FixtureHandler(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def do_POST(self):
        body = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        self.server.requests.append(body)
        if self.path != "/v1/chat/completions" or self.headers.get("Authorization") != "Bearer test-only":
            self.send_error(401)
            return

        info = {"id": "test", "created": 1, "model": "local-test"}
        if body.get("stream"):
            self.send_response(200)
            self.send_header("Content-Type", "text/event-stream")
            self.end_headers()
            for text in ("第一", "段", ""):
                delta = {"role": "assistant", "content": text}
                choice = {"index": 0, "delta": delta, "finish_reason": None if text else "stop"}
                chunk = dict(info, object="chat.completion.chunk", choices=[choice])
                self.wfile.write(f"data: {json.dumps(chunk)}\n\n".encode())
            self.wfile.write(b"data: [DONE]\n\n")
            return

        reply = self.server.replies.popleft() if self.server.replies else "收到"
        if isinstance(reply, str):
            reply = {"role": "assistant", "content": reply}
        reason = "tool_calls" if "tool_calls" in reply else "stop"
        choice = {"index": 0, "message": reply, "finish_reason": reason}
        usage = {"prompt_tokens": 3, "completion_tokens": 2, "total_tokens": 5}
        response = dict(info, object="chat.completion", choices=[choice], usage=usage)
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.end_headers()
        self.wfile.write(json.dumps(response).encode())


class ClientTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.server = ThreadingHTTPServer(("127.0.0.1", 0), FixtureHandler)
        cls.addClassCleanup(cls.server.server_close)
        Thread(target=cls.server.serve_forever, daemon=True).start()
        cls.addClassCleanup(cls.server.shutdown)
        folder = TemporaryDirectory()
        cls.addClassCleanup(folder.cleanup)
        cls.path = Path(folder.name) / ".env"
        cls.path.write_text(
            f"LLM_BASE_URL=http://127.0.0.1:{cls.server.server_port}/v1\n"
            "LLM_MODEL=local-test\nLLM_API_KEY=test-only\n", encoding="utf-8-sig")
        cls.model = create_model(cls.path)
        cls.addClassCleanup(cls.model.root_client.close)

    def setUp(self):
        self.server.requests = []
        self.server.replies = deque()
        self.enterContext(redirect_stdout(StringIO()))

    def test_chat(self):
        reply = chat(self.model, "例子")
        self.assertEqual(reply.text, "收到")
        self.assertEqual(reply.usage_metadata["total_tokens"], 5)
        body, = self.server.requests
        self.assertEqual(body["model"], "local-test")
        self.assertEqual([m["role"] for m in body["messages"]], ["system", "user"])

    def test_stream_and_invoke(self):
        self.assertEqual(explain(self.model, "例子"), "第一段")
        self.assertEqual(explain(self.model, "例子", streaming=False), "收到")
        self.assertEqual(len(self.server.requests), 2)

    def test_history(self):
        history = deque(maxlen=1)
        for q in ("第一问", "第二问", "第三问"):
            turn(self.model, history, q)
        messages = self.server.requests[-1]["messages"]
        self.assertEqual([m["content"] for m in messages[1:]], ["第二问", "收到", "第三问"])

    def test_structured(self):
        for number in ("T01", "xyz"):
            self.server.replies.append(tool_call("Ticket", {"category": "进度", "ticket": number}))
        self.assertEqual(extract(self.model, "查 T01").ticket, "T01")
        self.assertIsNone(extract(self.model, "查 xyz"))

    def test_tool_round_trip(self):
        self.server.replies.append(tool_call("ticket_status", {"ticket": "T01"}))
        lookup(self.model, "查询 T01")
        first, second = self.server.requests
        self.assertEqual(first["tools"][0]["function"]["name"], "ticket_status")
        self.assertNotIn("tools", second)
        message = second["messages"][-1]
        self.assertEqual(message["role"], "tool")
        self.assertEqual(message["tool_call_id"], "call_1")
        self.assertEqual(message["content"], "处理中")

    def test_tool_rejects_extra_fields(self):
        self.server.replies.append(tool_call("ticket_status", {"ticket": "T01", "extra": 1}))
        lookup(self.model, "查询")
        self.assertIn("不合法", self.server.requests[-1]["messages"][-1]["content"])

    def test_rag(self):
        self.assertIsNone(answer(self.model, "营业时间？"))
        self.assertEqual(self.server.requests, [])
        self.server.replies.extend(["在账单页下载 [A]", "在账单页下载 [Z]"])
        self.assertTrue(answer(self.model, "电子账单"))
        self.assertIsNone(answer(self.model, "电子账单"))
        self.assertIn("[A]", self.server.requests[0]["messages"][-1]["content"])

    def test_config_and_secret_redaction(self):
        path = self.path.with_name("other.env")
        with self.assertRaises(ConfigError):
            create_model(path)
        path.write_text("LLM_API_KEY=test-secret\n", encoding="utf-8")
        with self.assertRaisesRegex(ConfigError, "LLM_MODEL") as error:
            create_model(path)
        self.assertNotIn("test-secret", str(error.exception))
        with patch("ai.llm_client.create_model", side_effect=ValueError("test-secret")):
            with self.assertRaises(SystemExit) as failure:
                run_lesson(chat, "例子")
        self.assertNotIn("test-secret", str(failure.exception))
