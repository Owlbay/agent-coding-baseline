#!/usr/bin/env bash
# 把 project/ 模板、登记文件和目录检查脚本写进目标目录，已存在的文件一律跳过，不覆盖。
# 用法: scripts/new-project.sh <目标目录> [--shape single|multi]     默认 single
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
usage() { echo "用法: $0 <目标目录> [--shape single|multi]" >&2; exit 2; }

# 参数全部核对完才写文件
TARGET="" SHAPE=single
while [ $# -gt 0 ]; do
  case "$1" in
    --shape) [ $# -ge 2 ] || usage; SHAPE="$2"; shift 2 ;;
    -*) usage ;;
    *) [ -z "$TARGET" ] || usage; TARGET="$1"; shift ;;
  esac
done
[ -n "$TARGET" ] || usage
case "$SHAPE" in single | multi) ;; *) usage ;; esac
mkdir -p "$TARGET"
TARGET="$(cd "$TARGET" && pwd)"

# 目标里还没有这个文件时返回 0，并建好上级目录
wanted() {
  if [ -e "$TARGET/$1" ] || [ -L "$TARGET/$1" ]; then
    echo "跳过（已存在）: $1"
    return 1
  fi
  mkdir -p "$TARGET/$(dirname "$1")"
  echo "新增: $1"
}

cd "$ROOT/project"
find . -type f | sed 's|^\./||' | sort | while read -r rel; do
  if wanted "$rel"; then cp "$rel" "$TARGET/$rel"; fi
done

if wanted .repo-layout.json; then
  printf '{\n  "shape": "%s",\n  "source": [],\n  "exceptions": []\n}\n' "$SHAPE" >"$TARGET/.repo-layout.json"
fi
# 检查脚本的原文只在 Skill 目录里，模板不另存副本
if wanted scripts/check-layout.py; then
  cp "$ROOT/skills/planning/repo-layout/scripts/check-layout.py" "$TARGET/scripts/check-layout.py"
fi

echo "完成。下一步：填写 $TARGET/AGENTS.md 和 README.md 中的 <占位>，按需调整 .claude/launch.json。"
