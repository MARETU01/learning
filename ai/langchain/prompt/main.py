"""把模板和输入组合成消息，发送给模型前先检查内容。"""

from langchain_core.messages import AIMessage, HumanMessage
from langchain_core.prompts import ChatPromptTemplate, MessagesPlaceholder


def main():
    prompt = ChatPromptTemplate.from_messages([
        ("system", "你是客服助手，只根据资料回答。资料：{context}"),
        MessagesPlaceholder("history", optional=True),
        ("human", "{question}"),
    ])
    print("1) 需要填写的变量", prompt.input_variables)
    # partial 固定本节两个请求共用的资料，返回一个新模板。
    ready = prompt.partial(context="电子账单可在账单页下载，邮寄地址下月生效。")
    print("2) 固定资料后剩下", ready.input_variables)
    history = [HumanMessage("我要找电子账单。"), AIMessage("好的。")]
    for previous in ([], history):
        result = ready.invoke({"question": "在哪里下载它？", "history": previous})
        print("3) 仅渲染模板", type(result).__name__)
        for message in result.to_messages():
            print(f"   {message.type} → {message.text}")
    try:
        ready.invoke({})
    except KeyError:
        print("4) 未提供必填变量 question，模板在调用模型前就会报错。")


if __name__ == "__main__":
    main()
