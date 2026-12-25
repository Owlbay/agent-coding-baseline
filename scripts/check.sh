#!/usr/bin/env bash
# 自检：脚本语法、JSON、每个 Skill 的内容，以及在临时 HOME 里试装。
# 用法: scripts/check.sh                        检查全部
#       scripts/check.sh skills/<组>/<名称>     只检查并试装这一个 Skill
set -euo pipefail
export PYTHONDONTWRITEBYTECODE=1
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
[ $# -le 1 ] || { echo "用法: $0 [skills/<组>/<名称>]" >&2; exit 2; }
status=0

if [ $# -eq 0 ]; then
  for f in scripts/*.sh; do
    bash -n "$f" || status=1
  done
  while IFS= read -r f; do
    python3 -m json.tool "$f" >/dev/null || { echo "JSON 无效: $f"; status=1; }
  done < <(find . -name '*.json' -not -path './.git/*' -not -path './.worktrees/*')
fi

python3 - "$@" <<'PY' || status=1
import os, re, subprocess, sys, tempfile
from pathlib import Path

# 行数上限：名称 → (SKILL.md, 其他每份 .md)。0 表示不设其他文件。NOTICE.md 不计。
LIMITS = {
    "frontend-design": (90, 100),
    "ui-motion": (90, 120),
    "ui-review": (90, 120),
    "ui-lab": (80, 120),
    "write-swift": (150, 0),
}
# 含第三方改写内容，必须带 NOTICE.md
NEED_NOTICE = {"frontend-design", "ui-motion", "ui-review", "ui-lab", "write-swift"}

ROOT = Path.cwd()
SKILLS = ROOT / "skills"
INSTALLER = ROOT / "scripts" / "install-skills.py"
bad = []


def rel(path):
    return path.relative_to(ROOT)


def is_skill_dir(path):
    return path.is_dir() and any(p.is_file() and p.name != ".DS_Store" for p in path.rglob("*"))


def check_links(root):
    def blank(match):  # 去掉代码，保留换行，行号才对得上
        return "\n" * match[0].count("\n")

    for doc in sorted(root.rglob("*.md")):
        text = doc.read_text(encoding="utf-8")
        text = re.sub(r"^[ \t]*(`{3,}|~{3,}).*?^[ \t]*\1[`~]*[ \t]*$", blank, text, flags=re.S | re.M)
        text = re.sub(r"`[^`\n]+`", "", text)
        for match in re.finditer(r"\]\(\s*<?([^)>\s]+)|^\[[^\]\n]+\]:\s*<?([^>\s]+)", text, re.M):
            link = match[1] or match[2]
            path = link.split("#")[0]
            if not path or re.match(r"[a-zA-Z][a-zA-Z0-9+.-]*:", link):
                continue
            where = f"{rel(doc)}:{text.count(chr(10), 0, match.start()) + 1}"
            target = (doc.parent / path).resolve()
            if target != root.resolve() and root.resolve() not in target.parents:
                bad.append(f"{where}: 链接指到 Skill 目录外（安装后会断）: {link}")
            elif not target.exists():
                bad.append(f"{where}: 链接不存在: {link}")


def check_skill(root):
    name, entry = root.name, root / "SKILL.md"
    if not entry.is_file():
        bad.append(f"{rel(root)}: 缺少 SKILL.md")
        return
    front = re.match(r"---\n(.*?)\n---\n", entry.read_text(encoding="utf-8"), re.S)
    head = front[1] if front else ""
    found = re.search(r"^name:[ \t]*(.*?)[ \t]*$", head, re.M)
    if not found or found[1] != name:
        bad.append(f"{rel(entry)}: name 应为 {name}，实际是 {found[1] if found else '（缺少）'}")
    if not re.search(r"^description:[ \t]*\S", head, re.M):
        bad.append(f"{rel(entry)}: 缺少 description")
    if name in NEED_NOTICE and not (root / "NOTICE.md").is_file():
        bad.append(f"{rel(root)}: 缺少 NOTICE.md")
    if name in LIMITS:
        for doc in sorted(root.rglob("*.md")):
            if doc.name == "NOTICE.md":
                continue
            limit = LIMITS[name][0 if doc == entry else 1]
            lines = len(doc.read_text(encoding="utf-8").splitlines())
            if lines > limit:
                bad.append(f"{rel(doc)}: {lines} 行，上限 {limit} 行")
    check_links(root)


def check_names(skills, only):
    seen = {}
    for root in skills:
        if root.name in seen and only in (None, root, seen[root.name]):
            bad.append(f"Skill 重名: {rel(seen[root.name])} 与 {rel(root)}")
        seen.setdefault(root.name, root)
    for group in sorted({root.parent for root in skills}):
        same = seen.get(group.name)
        if same and only in (None, same):
            bad.append(f"组名与 Skill 重名: {rel(group)} 与 {rel(same)}")


def snapshot(home):
    return {str(p): (p.lstat().st_mtime_ns, os.readlink(p) if p.is_symlink() else None) for p in home.rglob("*")}


def try_install(skills, args):
    """在临时 HOME 里走一遍安装、重复安装、--check、改动后重装、名称写错。"""
    with tempfile.TemporaryDirectory() as tmp:
        home = Path(tmp)
        places = [home / ".claude/skills", home / ".codex/skills", home / ".gemini/config/skills"]
        for tool in (".claude", ".codex", ".gemini"):
            (home / tool).mkdir()

        def run(*extra):
            return subprocess.run([sys.executable, str(INSTALLER), *extra], env={**os.environ, "HOME": tmp},
                                  stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding="utf-8")

        def expect(ok, what, result):
            if not ok:
                bad.append(f"试装失败，{what}:\n{result.stdout.rstrip()}")
            return ok

        before = snapshot(home)
        result = run("no-such-skill")
        expect(result.returncode != 0 and snapshot(home) == before, "名称写错时应报错且不写文件", result)
        result = run(*args, "--dry-run")
        expect(result.returncode == 0 and snapshot(home) == before, "--dry-run 不应写文件", result)

        result = run(*args)
        if not expect(result.returncode == 0, "首次安装", result):
            return
        missing = [str(d / s.name) for d in places for s in skills if not (d / s.name / "SKILL.md").is_file()]
        expect(not missing, f"读不到 {'、'.join(missing)}", result)
        if "--conventions" in args:
            want = (ROOT / "conventions" / "AGENTS.md").read_bytes()
            wrong = [f for f in (".claude/CLAUDE.md", ".codex/AGENTS.md", ".gemini/GEMINI.md")
                     if not (home / f).is_file() or (home / f).read_bytes() != want]
            expect(not wrong, f"全局约定没装好 {'、'.join(wrong)}", result)
        else:
            expect(not (home / ".claude/CLAUDE.md").exists(), "没加 --conventions 时不应装全局约定", result)

        # .DS_Store 不算差异；重复安装不改任何东西
        (places[0] / skills[0].name / ".DS_Store").write_bytes(b"x")
        before = snapshot(home)
        result = run(*args)
        expect(result.returncode == 0 and snapshot(home) == before, "重复安装不应有改动", result)
        result = run("--check", *args)
        expect(result.returncode == 0, "安装后 --check 应通过", result)

        changed = places[0] / skills[0].name / "SKILL.md"
        changed.write_text("本机改动", encoding="utf-8")
        result = run("--check", *args)
        expect(result.returncode == 1 and str(changed.parent) in result.stdout, "--check 应指出被改动的 Skill", result)
        result = run(*args)
        kept = [p.read_text(encoding="utf-8") for p in home.glob(f".skill-backup-*/.claude/skills/{skills[0].name}/SKILL.md")]
        expect(result.returncode == 0 and kept == ["本机改动"], "重装前应把旧内容移到备份目录", result)
        result = run("--check", *args)
        expect(result.returncode == 0, "重装后 --check 应通过", result)


skills = sorted(p for p in SKILLS.glob("*/*") if is_skill_dir(p))
if len(sys.argv) > 1:
    only = (ROOT / sys.argv[1]).resolve()
    if only not in skills:
        sys.exit(f"不是 Skill 目录（应为 skills/<组>/<名称>）: {sys.argv[1]}")
    targets = [only]
else:
    only, targets = None, skills
    for script in sorted((ROOT / "scripts").glob("*.py")):
        try:
            compile(script.read_text(encoding="utf-8"), str(rel(script)), "exec")
        except SyntaxError as error:
            bad.append(f"{rel(script)}:{error.lineno}: {error.msg}")
    for entry in sorted(SKILLS.rglob("SKILL.md")):
        if entry.parent not in skills:
            bad.append(f"{rel(entry)}: 位置不对，应为 skills/<组>/<名称>/SKILL.md")
    if not skills:
        bad.append("skills/ 里没有 Skill")

check_names(skills, only)
for root in targets:
    check_skill(root)
if not bad:  # 内容有问题时先修内容，试装的报错只会重复
    try_install(targets, [only.name] if only else ["--conventions"])

print("\n".join(bad), end="\n" if bad else "")
sys.exit(1 if bad else 0)
PY

[ $status -eq 0 ] && echo "检查通过"
exit $status
