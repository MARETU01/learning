"""联网模型与离线测试替身。脚本回复不具备推理能力。"""

from langchain_core.language_models.fake_chat_models import (
    FakeListChatModel,
    FakeMessagesListChatModel,
)
from langchain_core.messages import AIMessage

from .config import settings


def online():
    from langchain_openai import ChatOpenAI

    name, options = settings()
    return ChatOpenAI(model=name, **options)


def chat(live, *answers):
    return online() if live else FakeListChatModel(responses=list(answers))


class ToolReplay(FakeMessagesListChatModel):
    # create_agent 在执行前绑定工具。离线只回放预设的模型消息。
    def bind_tools(self, tools, **kwargs):
        return self


def replay():
    return ToolReplay(
        responses=[
            AIMessage(
                content="",
                tool_calls=[
                    {
                        "name": "expenses",
                        "args": {"month": "2026-06"},
                        "id": "demo-1",
                    }
                ],
            ),
            AIMessage(content="模拟账单共 4000 分。"),
        ]
    )
