import sys

from banklab.models import chat, online
from langchain_core.output_parsers import PydanticOutputParser
from pydantic import BaseModel, ConfigDict, Field


class Receipt(BaseModel):
    model_config = ConfigDict(extra="forbid", strict=True)
    merchant: str
    amount_fen: int = Field(gt=0)


if __name__ == "__main__":
    if "--live" in sys.argv:
        chain = online().with_structured_output(Receipt, method="function_calling")
    else:
        model = chat(False, '{"merchant":"示例面馆","amount_fen":3600}')
        chain = model | PydanticOutputParser(pydantic_object=Receipt)
    print(chain.invoke("示例面馆消费36元。提取商户和支出，金额转换为分。"))
