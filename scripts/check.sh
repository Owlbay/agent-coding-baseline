#!/usr/bin/env bash
# 自检：脚本语法、JSON、每个 Skill 的内容、目录检查脚本的用例、新建项目、本仓库的目录，以及在临时 HOME 里试装。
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
import json, os, re, subprocess, sys, tempfile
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
LAYOUT = SKILLS / "planning" / "repo-layout"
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


def layout(directory, env=None):
    return subprocess.run([sys.executable, str(LAYOUT / "scripts" / "check-layout.py"), str(directory)], env=env,
                          stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding="utf-8")


def layout_config(**fields):
    return json.dumps({"shape": "single", "source": ["src"], "exceptions": [], **fields}, ensure_ascii=False)


def exempt(*paths):
    return layout_config(exceptions=[{"path": p, "reason": "测试"} for p in paths])


def try_layout():
    """在临时 Git 仓库里跑 check-layout.py：先是合格的仓库，再逐个改坏。"""
    secret = "SECRET-DO-NOT-PRINT"
    good = {
        ".repo-layout.json": layout_config(),
        ".env.example": "KEY=\n",
        ".github/notes.md": "[点目录不查](gone.md)\n",
        "README.md": "[文档](docs/README.md) [图](<docs/design/界面 稿.png>) [外部](https://example.com/x.md) [锚点](#a)\n",
        "AGENTS.md": "规则\n" * 200,
        "CLAUDE.md": "@AGENTS.md\n",
        "Makefile": "check:\n",
        "docs/README.md": "[指南](guides/使用%20说明.md#开始) [设计](design/)\n\n[约定]: contracts/api(1).md\n",
        "docs/guides/使用 说明.md": "[上级](../README.md) `[代码](gone.md)`\n\n```md\n[代码块](gone.md)\n```\n<!-- [注释](gone.md) -->\n",
        "docs/design/界面 稿.png": "x",
        "docs/design/深/一层.md": "[仓库外](../../../../issues/1)\n",
        "docs/contracts/api(1).md": "x\n",
        "specs/进行中/spec.md": "状态：已定稿\n",
        "specs/进行中/tasks/T01.md": "x\n",
        "specs/做完/spec.md": "状态：已完成\n",
        "src/主 程序.py": "x\n" * 800,
        "src/test_long.py": "x\n" * 801,
        "src/i18n/zh.ts": "x\n" * 801,
        "src/api.gen.go": "// Code generated by x. DO NOT EDIT.\n" + "x\n" * 801,
        "src/build/plan.go": "x\n",
        "src/web/dist/.gitkeep": "",
        **{f"src/many/f{i}.go": "x\n" for i in range(40)},
    }
    long_file, crowd = {"src/long.go": "x\n" * 801}, {"src/many/f40.go": "x\n"}
    # (说明, 在合格仓库上的改动（None 是删除）, 期望的问题, 期望的退出码)
    cases = [
        ("合格的仓库", {}, [], 0),
        ("multi 的子项目", {".repo-layout.json": layout_config(shape="multi", source=["src", "后端 服务"]),
                       "后端 服务/main.go": "x\n", "src/build/plan.go": None}, [], 0),
        ("子项目里的编译产物", {".repo-layout.json": layout_config(shape="multi")}, ["错误 src/build"], 1),
        ("没有登记文件", {".repo-layout.json": None}, ["提醒 .repo-layout.json", "错误 src"], 1),
        ("根目录多余文件", {"调研 笔记.md": "x\n"}, ["错误 调研 笔记.md"], 1),
        ("根目录多余目录", {"旧 数据/a.txt": "x\n"}, ["错误 旧 数据"], 1),
        ("登记例外后放行，含空格和中文", {"旧 数据/a.txt": "x\n", ".repo-layout.json": exempt("旧 数据/")}, [], 0),
        ("例外只管登记的下级", {"旧/a.txt": "x\n", "旧/b.txt": "x\n", ".repo-layout.json": exempt("旧/a.txt")}, ["错误 旧"], 1),
        ("例外没写理由", {"old/a": "x", ".repo-layout.json": layout_config(exceptions=[{"path": "old", "reason": " "}])},
         ["错误 old", "错误 old"], 1),
        ("例外已不存在", {".repo-layout.json": exempt("gone")}, ["错误 gone"], 1),
        ("源码目录已不存在", {".repo-layout.json": layout_config(source=["src", "gone"])}, ["错误 gone"], 1),
        ("CLAUDE.md 另写内容", {"CLAUDE.md": "@AGENTS.md\n另一条\n"}, ["错误 CLAUDE.md"], 1),
        ("文档没进索引", {"docs/guides/漏 掉.md": "x\n"}, ["错误 docs/guides/漏 掉.md"], 1),
        ("只链接 docs 自己不算", {"docs/README.md": "[全部](.) [设计](design/) [约定](<contracts/api(1).md>)\n"},
         ["错误 docs/guides/使用 说明.md"], 1),
        ("没有文档索引", {**{k: None for k in good if k.startswith("docs/")}, "README.md": "x\n", "docs/a.md": "x\n"},
         ["错误 docs/a.md"], 1),
        ("docs 里的链接失效", {"docs/design/a.md": "[x](gone.md)\n"}, ["错误 docs/design/a.md"], 1),
        ("根目录文档的链接失效", {"README.md": '<img src="docs/没有 图.png">\n'}, ["错误 README.md"], 1),
        ("源码里的文档不查链接", {"src/README.md": "[x](gone.md)\n"}, [], 0),
        ("例外豁免链接和提醒", {"docs/design/a.md": "[x](gone.md)\n", **long_file,
                        ".repo-layout.json": exempt("docs/design/a.md", "src/long.go")}, [], 0),
        ("产物入库，每个目录只报一次", {"src/web/dist/a.js": "x", "src/web/dist/b.js": "x", "src/web/build/c.js": "x",
                            "src/web/package.json": "{}", "node_modules/x/i.js": "x"},
         ["错误 node_modules", "错误 src/web/build", "错误 src/web/dist"], 1),
        ("凭据入库", {".env": secret, "src/.env.local": secret, "src/证 书/a.pem": secret, ".ssh/id_ed25519": secret},
         ["错误 .env", "错误 .ssh/id_ed25519", "错误 src/.env.local", "错误 src/证 书/a.pem"], 1),
        ("产物和凭据不能登记例外", {".env": secret, "src/a.key": secret, "dist/a.js": "x",
                          ".repo-layout.json": exempt(".env", "src/a.key", "dist")},
         ["错误 .env", "错误 dist", "错误 src/a.key"], 1),
        ("AGENTS.md 过长", {"AGENTS.md": "x\n" * 201}, ["提醒 AGENTS.md"], 0),
        ("目录里文件过多", crowd, ["提醒 src/many"], 0),
        ("源码文件过长", long_file, ["提醒 src/long.go"], 0),
        ("已完成的 spec 还有过程文件", {f"specs/做完/{d}/a.txt": "x" for d in ("tasks", "reports", "refs")},
         ["提醒 specs/做完"], 0),
        ("登记文件不是 JSON", {".repo-layout.json": "{"}, None, 2),
        ("登记文件有未知字段", {".repo-layout.json": layout_config(exception=[])}, None, 2),
        ("shape 取值不对", {".repo-layout.json": layout_config(shape="mono")}, None, 2),
        ("例外不能是整个仓库", {".repo-layout.json": exempt(".")}, None, 2),
    ]
    # 从 Git 钩子里运行时，别让外层仓库的变量影响临时仓库
    env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}

    def judge(what, result, want, code):
        lines = result.stdout.splitlines()
        got = [line.split(": ")[0] for line in lines if line.startswith(("错误 ", "提醒 "))]
        errors = sum(item.startswith("错误") for item in want or [])
        total = f"合计: {errors} 个错误，{len(want or []) - errors} 个提醒"
        if (result.returncode != code or secret in result.stdout
                or want is not None and (sorted(got) != sorted(want) or lines[-1:] != [total])):
            output = result.stdout.replace(secret, "（泄露了文件内容）").rstrip()
            bad.append(f"目录检查的用例不对，{what}：期望退出码 {code}、{want}，实际退出码 {result.returncode}:\n{output}")

    with tempfile.TemporaryDirectory() as tmp:
        for number, (what, change, want, code) in enumerate(cases):
            repo = Path(tmp) / f"仓库 {number}"
            for name, text in {**good, **change}.items():
                if text is not None:
                    (repo / name).parent.mkdir(parents=True, exist_ok=True)
                    (repo / name).write_text(text, encoding="utf-8")
            subprocess.run(["git", "init", "-q", str(repo)], env=env, check=True)
            subprocess.run(["git", "-C", str(repo), "add", "-Af"], env=env, check=True)
            judge(what, layout(repo, env), want, code)

        repo = Path(tmp) / "仓库 0"
        (repo / "notes.md").write_text("x", encoding="utf-8")
        judge("没加入 Git 的文件不查", layout(repo, env), [], 0)
        judge("不是仓库根目录", layout(repo / "src", env), None, 2)
        judge("不是 Git 仓库", layout(tmp, env), None, 2)
        judge("目录不存在", layout(repo / "gone", env), None, 2)


def try_new_project():
    """两种形状各新建一个项目并运行 make check；参数错误不写文件，已有文件不被覆盖。"""
    env = {k: v for k, v in os.environ.items() if not k.startswith(("GIT_", "MAKE"))}

    def run(*command):
        return subprocess.run([str(part) for part in command], env=env, stdout=subprocess.PIPE,
                              stderr=subprocess.STDOUT, text=True, encoding="utf-8")

    def new(*args):
        return run(ROOT / "scripts" / "new-project.sh", *args)

    def expect(ok, what, result):
        if not ok:
            bad.append(f"新建项目不对，{what}（退出码 {result.returncode}）:\n{result.stdout.rstrip()}")
        return ok

    def contents(folder):
        return {str(p.relative_to(folder)): p.read_bytes() for p in folder.rglob("*") if p.is_file()}

    with tempfile.TemporaryDirectory() as tmp:
        refused = Path(tmp) / "不该生成"
        for args in (["--shape", "mono"], ["--shape"], ["--unknown"], ["另一个目录"]):
            result = new(refused, *args)
            expect(result.returncode == 2 and not refused.exists(), f"{args} 应退出 2 且不写文件", result)

        for shape, options in (("single", []), ("multi", ["--shape", "multi"])):
            project = Path(tmp) / f"新 项目 {shape}"
            result = new(project, *options)
            if not expect(result.returncode == 0, f"{shape} 新建", result):
                continue
            config = json.loads((project / ".repo-layout.json").read_text(encoding="utf-8"))
            expect(config == {"shape": shape, "source": [], "exceptions": []}, f"{shape} 的登记文件", result)
            copied = (project / "scripts" / "check-layout.py").read_bytes()
            expect(copied == (LAYOUT / "scripts" / "check-layout.py").read_bytes(), "检查脚本应与原文一致", result)
            run("git", "init", "-q", project)
            run("git", "-C", project, "add", "-A")
            result = run("make", "-C", project, "check")
            expect(result.returncode == 0 and "合计: 0 个错误，0 个提醒" in result.stdout, f"{shape} 的 make check", result)

        project = Path(tmp) / "已有内容"
        mine = ["README.md", "Makefile", ".repo-layout.json", "scripts/check-layout.py"]
        for name in mine:
            (project / name).parent.mkdir(parents=True, exist_ok=True)
            (project / name).write_text("原有内容\n", encoding="utf-8")
        result = new(project, "--shape", "multi")
        after = contents(project)
        expect(result.returncode == 0 and all(after[name] == "原有内容\n".encode() for name in mine),
               "已有文件不应被覆盖", result)
        result = new(project)
        expect(result.returncode == 0 and contents(project) == after, "重复运行不应有改动", result)


def check_own_layout():
    if not (ROOT / ".git").exists():
        print("不是 Git 仓库（如源码压缩包），跳过本仓库的目录检查")
        return
    result = layout(ROOT)
    if result.returncode:
        bad.append(f"本仓库的目录检查没通过:\n{result.stdout.rstrip()}")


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
if LAYOUT in targets:
    try_layout()
    try_new_project()
if only is None:
    check_own_layout()
if not bad:  # 内容有问题时先修内容，试装的报错只会重复
    try_install(targets, [only.name] if only else ["--conventions"])

print("\n".join(bad), end="\n" if bad else "")
sys.exit(1 if bad else 0)
PY

[ $status -eq 0 ] && echo "检查通过"
exit $status
