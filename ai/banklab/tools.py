"""银行只读工具。身份来自服务端，模型只能选月份。"""

from typing import Literal

from pydantic import BaseModel, ConfigDict, ValidationError


class Query(BaseModel):
    model_config = ConfigDict(extra="forbid", strict=True)
    month: Literal["2026-05", "2026-06"]


# 金额统一按分保存，不用浮点数累加。
BOOK = {
    "alice": {"2026-05": [("餐饮", 2500)], "2026-06": [("餐饮", 3600), ("交通", 400)]},
    "bob": {"2026-06": [("交通", 700)]},
}


def expenses(month: str, user: str = "alice") -> dict:
    rows = BOOK[user].get(month, [])
    return {"month": month, "count": len(rows), "total_fen": sum(amount for _, amount in rows)}


def dispatch(name, arguments, *, user):
    if name != "expenses":
        return {"error": "未知工具"}
    if user not in BOOK:
        return {"error": "无访问权限"}
    try:
        query = Query.model_validate_json(arguments)
    except ValidationError:
        return {"error": "只能提供 month，格式参见工具定义"}
    return expenses(query.month, user)


SCHEMA = {
    "type": "function",
    "function": {
        "name": "expenses",
        "description": "查询当前用户指定月份的支出总额，单位为分。",
        "parameters": Query.model_json_schema(),
    },
}
