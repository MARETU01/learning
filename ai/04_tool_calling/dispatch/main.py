from banklab.tools import SCHEMA, dispatch

if __name__ == "__main__":
    print("发给模型的工具定义", SCHEMA)
    for name, payload in [
        ("expenses", '{"month":"2026-06"}'),
        ("expenses", '{"month":"2026-06","user":"bob"}'),
        ("expenses", '{"month":6}'),
        ("delete", "{}"),
    ]:
        print(name, payload, "→", dispatch(name, payload, user="alice"))
