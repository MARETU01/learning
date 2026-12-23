# /// script
# requires-python = ">=3.14"
# dependencies = ["langchain-core>=1,<2"]
# ///
"""把模板和输入组合成消息，发送给模型前先检查内容。"""

from langchain_core.prompts import ChatPromptTemplate


def main():
    prompt = ChatPromptTemplate.from_messages([
        ("system", "你是客服助手，只根据给定资料回答。"),
        ("human", "资料：{context}\n问题：{question}"),
    ])
    result = prompt.invoke({
        "context": "模拟业务规则 A：电子账单可在账单页下载。",
        "question": "在哪里下载电子账单？",
    })
    for message in result.to_messages():
        print(message.type, message.content)


if __name__ == "__main__":
    main()
