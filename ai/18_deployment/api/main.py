"""本地综合实验。固定三类请求，只开放模拟账户，不接收任意指令或身份。"""

import json
import sys
from typing import Literal
from uuid import uuid4

from banklab.loop import run
from banklab.search import extract
from banklab.trace import span
from fastapi import FastAPI
from fastapi.responses import StreamingResponse
from pydantic import BaseModel, ConfigDict

app = FastAPI(title="模拟银行客服", version="1.0")


class Request(BaseModel):
    model_config = ConfigDict(extra="forbid")
    question: Literal["六月支出", "账单下载", "卡片挂失"]


def events(question):
    trace = uuid4().hex
    spans = []
    yield {"event": "start", "trace_id": trace}
    with span(spans, trace, "request") as root:
        if question == "六月支出":
            with span(spans, trace, "agent", root):
                messages = run()
                answer = messages[-1]["content"]
            yield {"event": "tool", "name": "expenses"}
        else:
            with span(spans, trace, "retrieval", root):
                answer = extract(question)
            yield {"event": "retrieval"}
    yield {"event": "answer", "text": answer, "spans": spans}


@app.post("/ask")
def ask(body: Request):
    return list(events(body.question))[-1]


@app.post("/stream")
def stream(body: Request):
    def frames():
        for item in events(body.question):
            # SSE 每个事件用空行分隔。此处推送执行阶段，不模拟逐 token 生成。
            yield f"event: {item['event']}\ndata: {json.dumps(item, ensure_ascii=False)}\n\n"

    return StreamingResponse(frames(), media_type="text/event-stream")


if __name__ == "__main__":
    if "--serve" in sys.argv:
        import uvicorn

        uvicorn.run(app, host="127.0.0.1", port=8000)
    else:
        from fastapi.testclient import TestClient

        with TestClient(app) as client:
            result = client.post("/ask", json={"question": "账单下载"})
            result.raise_for_status()
            print(result.json())
            response = client.post("/stream", json={"question": "六月支出"})
            response.raise_for_status()
            print(response.text)
