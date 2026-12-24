"""真实调用共用的配置。导入本模块不会读取密钥，也不会调用模型。"""

import sys
from pathlib import Path
from urllib.parse import urlsplit

from dotenv import dotenv_values
from langchain_openai import ChatOpenAI

ENV_FILE = Path(__file__).with_name(".env")


class ConfigError(ValueError):
    """只包含可以安全显示给学习者的配置提示。"""


def create_model(path: Path = ENV_FILE) -> ChatOpenAI:
    # 按文件定位，让 PyCharm、仓库根目录、ai/ 三种启动方式读取同一份配置。
    # 不混用系统里的其他服务密钥，不展开密钥中的 ${...}。
    if not path.is_file():
        raise ConfigError("请将 ai/.env.example 复制为 ai/.env 并填写配置。")
    values = dotenv_values(path, encoding="utf-8-sig", interpolate=False)
    required = ("LLM_BASE_URL", "LLM_MODEL", "LLM_API_KEY")
    missing = [name for name in required if not (values.get(name) or "").strip()]
    if missing:
        raise ConfigError("请在 ai/.env 填写 " + "、".join(missing))

    url, model, key = (values[name].strip() for name in required)
    endpoint = urlsplit(url)
    local = endpoint.hostname in {"localhost", "127.0.0.1", "::1"}
    if not endpoint.hostname or not (endpoint.scheme == "https" or (local and endpoint.scheme == "http")):
        raise ConfigError("LLM_BASE_URL 需要 HTTPS 地址，本机服务也可使用 HTTP。")
    if endpoint.username or endpoint.password or endpoint.query or endpoint.fragment:
        raise ConfigError("LLM_BASE_URL 只填 API 根地址，密钥单独填写。")
    if endpoint.path.rstrip("/").endswith("/chat/completions"):
        raise ConfigError("请去掉 LLM_BASE_URL 末尾的 /chat/completions。")

    return ChatOpenAI(
        model=model,
        api_key=key,
        base_url=url,
        use_responses_api=False,
        timeout=60,
        max_retries=0,  # 便于对照示例中的调用次数
    )


def run_lesson(lesson, default_question: str):
    """把命令行问题交给示例。服务端的原始异常可能带有请求详情。"""
    question = " ".join(sys.argv[1:]).strip() or default_question
    try:
        lesson(create_model(), question)
    except ConfigError as error:
        raise SystemExit(str(error)) from None
    except Exception as error:
        status = getattr(error, "status_code", None)
        hint = {
            400: "检查模型是否支持本节使用的功能。",
            401: "检查 LLM_API_KEY 是否与服务地址匹配。",
            403: "检查模型访问权限。",
            404: "检查 LLM_BASE_URL 和 LLM_MODEL。",
            429: "检查配额或稍后重试。",
        }.get(status, "检查服务连接、模型能力和返回格式。")
        code = f"HTTP {status}" if status else type(error).__name__
        raise SystemExit(f"调用失败（{code}）。{hint}") from None
