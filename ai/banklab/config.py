import os
from pathlib import Path

from dotenv import dotenv_values


def settings(model_key="OPENAI_MODEL"):
    # 不在导入时读取密钥。进程环境优先，禁止把密钥打印进日志。
    env = dotenv_values(Path(__file__).resolve().parents[1] / ".env")
    key, model, url = [
        os.getenv(k) or env.get(k) for k in ("OPENAI_API_KEY", model_key, "OPENAI_BASE_URL")
    ]
    if not key or not model:
        raise SystemExit(f"请先配置 ai/.env 的 OPENAI_API_KEY 和 {model_key}。")
    options = {"api_key": key, "timeout": 20, "max_retries": 0}
    if url:
        options["base_url"] = url
    return model, options
