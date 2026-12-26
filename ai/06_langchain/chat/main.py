import sys

from banklab.models import chat

if __name__ == "__main__":
    model = chat("--live" in sys.argv, "金额以分记录，可以精确累加。")
    reply = model.invoke(
        [("system", "用中文回答，不超过两句话。"), ("human", "为什么账单金额常用整数分来记录？")]
    )
    print(reply.content)
    print("Token 用量", reply.usage_metadata)
