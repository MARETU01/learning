"""模拟工单提交，确认内容变化时要求重新确认。仅在单进程内去重。"""


def submit(draft, approved, submitted):
    if draft != approved:
        return "等待确认"
    if draft in submitted:
        return "已提交，跳过重复请求"
    submitted.add(draft)
    return "模拟提交成功"


if __name__ == "__main__":
    submitted = set()
    draft = ("T01", "复核账单")
    changed = ("T01", "补发账单")
    print(submit(draft, None, submitted))
    print(submit(changed, draft, submitted))
    print(submit(draft, draft, submitted))
    print(submit(draft, draft, submitted))
