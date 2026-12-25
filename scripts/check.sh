#!/usr/bin/env bash
# 基准仓库自检：脚本语法、JSON 合法性、skills/、vendor/ 与清单一致。
set -euo pipefail
export PYTHONDONTWRITEBYTECODE=1
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
status=0

for f in scripts/*.sh; do
  bash -n "$f" || status=1
done
for f in scripts/*.py; do
  python3 -m py_compile "$f" || status=1
done
find scripts -name '__pycache__' -type d -exec rm -rf {} +

while IFS= read -r f; do
  python3 -m json.tool "$f" >/dev/null || { echo "JSON 无效: $f"; status=1; }
done < <(find . -name '*.json' -not -path './.git/*')

python3 - <<'PY' || status=1
import json, re, sys
from pathlib import Path

manifest = json.load(open("skills.json"))
lock = json.load(open("skills.lock.json"))["upstreams"]
bad = []
slug = re.compile(r"^[a-z0-9]+(?:-[a-z0-9]+)*$")
known = []
for cat in manifest.get("categories", []):
    cid = cat.get("id", "")
    if not slug.match(cid):
        bad.append(f"分类 id 不是 kebab-case: {cid!r}")
    known.append(cid)
if len(known) != len(set(known)):
    bad.append("分类 id 重复")
known_set = set(known)

seen = {}
ids = []
for up in manifest["upstreams"]:
    uid = up["id"]
    ids.append(uid)
    if uid not in lock:
        bad.append(f"{uid}: skills.lock.json 缺少记录")
    if up.get("scope") not in ("user", "project"):
        bad.append(f"{uid}: scope 只能是 user 或 project")
    skills = up.get("skills", [])
    names = []
    cats = set()
    for item in skills:
        if not isinstance(item, dict) or not item.get("name") or not item.get("category"):
            bad.append(f"{uid}: skills 项需要 name 和 category")
            continue
        name, cat = item["name"], item["category"]
        names.append(name)
        cats.add(cat)
        if cat not in known_set:
            bad.append(f"{uid}: {name} 的分类 {cat} 不在 categories 里")
        if name in seen:
            bad.append(f"skill 名称冲突: {name}（{seen[name]} 与 {uid}）")
        else:
            seen[name] = uid
        if not Path(f"vendor/{cat}/{uid}/skills/{name}/SKILL.md").is_file():
            bad.append(f"{uid}: vendor 中缺少 {cat}/{name}/SKILL.md")
        if f"skills/{name}" not in up.get("paths", {}):
            bad.append(f"{uid}: paths 缺少 skills/{name}")
    if len(names) != len(set(names)):
        bad.append(f"{uid}: skills 列表有重复名称")
    lic = up.get("licenseFile", "LICENSE")
    for cat in cats:
        root = Path(f"vendor/{cat}/{uid}")
        if not (root / lic).exists():
            bad.append(f"{uid}: vendor/{cat}/{uid} 缺少 {lic}")
        skills_dir = root / "skills"
        found = sorted(p.name for p in skills_dir.iterdir() if p.is_dir()) if skills_dir.is_dir() else []
        expected = sorted(item["name"] for item in skills if isinstance(item, dict) and item.get("category") == cat)
        if found != expected:
            bad.append(f"{uid}: vendor/{cat}/{uid}/skills 与清单不一致")
    for key in up.get("paths", {}):
        if key.startswith("skills/"):
            if key[len("skills/"):] not in names:
                bad.append(f"{uid}: paths 有未列入 skills 的 {key}")
            continue
        for cat in cats:
            if not (Path(f"vendor/{cat}/{uid}") / key).exists():
                bad.append(f"{uid}: vendor/{cat}/{uid} 缺少 {key}")
    if (Path("vendor") / uid).exists():
        bad.append(f"{uid}: 仍留在 vendor/{uid}/，应放到分类目录下")
    path_values = set(up.get("paths", {}).values())
    for item in up.get("excluded", []):
        if not isinstance(item, dict) or not item.get("path") or not item.get("reason"):
            bad.append(f"{uid}: excluded 项需要 path 和 reason")
            continue
        path = item["path"].strip("/")
        if path in up.get("paths", {}) or path in path_values:
            bad.append(f"{uid}: excluded {path} 已在 paths 里")
        if Path(path).name in names:
            bad.append(f"{uid}: excluded {path} 与已收录 skill 重复")

own = []
for item in manifest.get("own", []):
    if not isinstance(item, dict) or not item.get("name") or item.get("category") not in known_set:
        bad.append(f"own 项需要 name 和已登记的 category: {item}")
        continue
    name = item["name"]
    if name in seen:
        bad.append(f"skill 名称冲突: {name}（{seen[name]} 与 own）")
    seen[name] = "own"
    own.append(name)
    root = Path("skills") / name
    entry = root / "SKILL.md"
    front = re.match(r"---\n(.*?)\n---\n", entry.read_text(encoding="utf-8"), re.S) if entry.is_file() else None
    if not front or not re.search(rf"^name: {re.escape(name)}$", front[1], re.M) or not re.search(r"^description: \S", front[1], re.M):
        bad.append(f"skills/{name}/SKILL.md 缺失，或开头的 name、description 不对")
    for doc in root.rglob("*.md"):
        for link in re.findall(r"\]\((?!https?:|#)([^)#\s]+)", doc.read_text(encoding="utf-8")):
            target = (doc.parent / link).resolve()
            if not target.exists() or root.resolve() not in target.parents:
                bad.append(f"{doc}: 链接 {link} 不存在，或指到 skill 目录外（安装后会断）")
found_own = sorted(p.name for p in Path("skills").iterdir() if p.is_dir()) if Path("skills").is_dir() else []
if found_own != sorted(own):
    bad.append("skills/ 与清单 own 不一致")

user_skills = set(own) | {i["name"] for up in manifest["upstreams"] if up.get("scope") == "user" for i in up.get("skills", []) if isinstance(i, dict) and i.get("name")}
set_ids = [s.get("id", "") for s in manifest.get("sets", [])]
if len(set_ids) != len(set(set_ids)):
    bad.append("sets 的 id 重复")
if sum(bool(s.get("default")) for s in manifest.get("sets", [])) != 1:
    bad.append("sets 要有且只有一个 default")
for s in manifest.get("sets", []):
    sid = s.get("id", "")
    if not slug.match(sid) or sid in seen:
        bad.append(f"sets 的 id 不合法或与 skill 重名: {sid!r}")
    if not s.get("title") or not s.get("skills"):
        bad.append(f"sets.{sid} 缺少 title 或 skills")
    for name in s.get("skills", []):
        if name not in user_skills:
            bad.append(f"sets.{sid}: {name} 不是用户级 skill")

for ref in manifest.get("references", []):
    for key in ("name", "repository", "author", "license", "doc", "summary"):
        if not ref.get(key):
            bad.append(f"references.{ref.get('name', '?')} 缺少 {key}")
    doc = ref.get("doc")
    if doc and not Path(doc).is_file():
        bad.append(f"references 文档不存在: {doc}")

vendor = Path("vendor")
if vendor.is_dir():
    for cat_dir in sorted(p for p in vendor.iterdir() if p.is_dir()):
        if cat_dir.name not in known_set:
            bad.append(f"vendor/{cat_dir.name} 不在分类清单里")
            continue
        for up_dir in sorted(p for p in cat_dir.iterdir() if p.is_dir()):
            if up_dir.name not in ids:
                bad.append(f"vendor/{cat_dir.name}/{up_dir.name} 不是已登记上游")

for b in bad:
    print(b)
sys.exit(1 if bad else 0)
PY

python3 scripts/render-upstreams.py --check || status=1
python3 scripts/upstream-pr.py --self-test || status=1

[ $status -eq 0 ] && echo "检查通过"
exit $status
