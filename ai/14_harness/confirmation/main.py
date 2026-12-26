"""只写本地模拟报告。把确认绑定到用户、草稿编号和预览内容。"""

import sqlite3
from dataclasses import dataclass


@dataclass(frozen=True)
class Draft:
    owner: str
    request_id: str
    body: str


def submit(db, user, draft, approved):
    # approved 模拟来自可信审批通道的快照，不接受模型自报“已批准”。
    if draft.owner != user:
        return "拒绝访问"
    if approved != draft:
        return "请重新确认"
    with db:
        row = db.execute(
            "INSERT INTO reports VALUES(?,?,?) ON CONFLICT(owner,id) DO NOTHING",
            (user, draft.request_id, draft.body),
        )
        if row.rowcount == 1:
            return "已保存"
        saved = db.execute(
            "SELECT body FROM reports WHERE owner=? AND id=?", (user, draft.request_id)
        ).fetchone()[0]
        return "重复请求" if saved == draft.body else "编号冲突"


def init(db):
    db.execute(
        "CREATE TABLE IF NOT EXISTS reports(owner TEXT, id TEXT, body TEXT, PRIMARY KEY(owner,id))"
    )


if __name__ == "__main__":
    from contextlib import closing

    a = Draft("alice", "r1", "六月报表")
    b = Draft("alice", "r1", "五月报表")
    with closing(sqlite3.connect(":memory:")) as db:
        init(db)
        for draft, approved in [(a, None), (b, a), (a, a), (a, a), (b, b)]:
            print(submit(db, "alice", draft, approved))
