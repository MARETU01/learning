import sys

from banklab.loop import completion, run

if __name__ == "__main__":
    if "--live" in sys.argv:
        from banklab.config import settings
        from openai import OpenAI

        model, options = settings()
        with OpenAI(**options) as client:
            trace = run(completion(client, model))
    else:
        try:
            run(rounds=1)
        except RuntimeError as exc:
            print("只允许一轮时", exc)
        trace = run()
    for message in trace:
        print(message)
