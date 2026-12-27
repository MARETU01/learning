#!/bin/bash
# 每课使用新连接，避免会话设置、临时表和未完成的实验互相影响。
set -euo pipefail
cd -- "$(dirname -- "$0")"

if (( $# == 0 )); then
    echo "用法：bash run.sh 00|01..29|all [psql 连接参数...]" >&2
    exit 2
fi
lesson=$1
shift
case "$lesson" in
    all) files=(0[1-9]_*.sql [12][0-9]_*.sql) ;;  # 跳过一次性初始化
    [0-2][0-9]) files=("${lesson}"_*.sql) ;;
    *) echo "请选择 00 到 29 的两位编号，或 all。" >&2; exit 2 ;;
esac

for file in "${files[@]}"; do
    [[ -f "$file" ]] || { echo "未找到 $file" >&2; exit 1; }
    printf '\n=== %s ===\n' "$file"
    psql -X -v ON_ERROR_STOP=1 -P pager=off "$@" < "$file"
done
