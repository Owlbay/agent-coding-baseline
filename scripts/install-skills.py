#!/usr/bin/env python3
"""把 skills/ 和 vendor/ 中的 skill、agent 安装到目标位置。分类只存在于仓库里，安装路径是扁平的。

用法:
  scripts/install-skills.py project <项目目录>   安装 scope=project 的上游（impeccable）：
      skills/agents 拷到 <项目>/.claude/，上游 hooks 改写为项目路径后合并进 .claude/settings.json
  scripts/install-skills.py list                   列出常用组合和全部 skill
  scripts/install-skills.py user [名称 ...] [--all] [--dry-run]
      安装 scope=user 的 skill 到 ~/.claude/skills/<name>。名称可以是组合或单个 skill；
      不写名称时装默认组合，--all 装全部。同名目录会被替换，没选中的不动。
"""
import json
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MANIFEST = json.loads((ROOT / "skills.json").read_text())


def skills_of(up):
    items = up.get("skills", [])
    if not items or not all(isinstance(s, dict) and s.get("name") and s.get("category") for s in items):
        sys.exit(f"{up['id']}: 每个 skill 都要有 name 和 category")
    return items


def vendor_root(up, category: str) -> Path:
    return ROOT / "vendor" / category / up["id"]


def copy_dir(src: Path, dst: Path, dry: bool):
    if not src.is_dir():
        sys.exit(f"缺少 {src}")
    print(f"{'将安装' if dry else '安装'}: {dst}")
    if dry:
        return
    if dst.exists():
        shutil.rmtree(dst)
    shutil.copytree(src, dst)


def install(up, base: Path, dry: bool, only=None):
    roots = []
    for skill in skills_of(up):
        if only is not None and skill["name"] not in only:
            continue
        root = vendor_root(up, skill["category"])
        if root not in roots:
            roots.append(root)
        copy_dir(root / "skills" / skill["name"], base / "skills" / skill["name"], dry)
    for root in roots:
        agents = root / "agents"
        if not agents.is_dir():
            continue
        for f in sorted(agents.glob("*.md")):
            print(f"{'将安装' if dry else '安装'}: {base / 'agents' / f.name}")
            if not dry:
                (base / "agents").mkdir(parents=True, exist_ok=True)
                shutil.copy2(f, base / "agents" / f.name)


def install_own(base: Path, dry: bool, only=None):
    for skill in MANIFEST.get("own", []):
        if only is None or skill["name"] in only:
            copy_dir(ROOT / "skills" / skill["name"], base / "skills" / skill["name"], dry)


def merge_hooks(up, claude_dir: Path):
    seen = set()
    for skill in skills_of(up):
        root = vendor_root(up, skill["category"])
        if root in seen:
            continue
        seen.add(root)
        hooks_file = root / "hooks" / "hooks.json"
        if not hooks_file.exists():
            continue
        raw = hooks_file.read_text()
        text = raw.replace("${CLAUDE_PLUGIN_ROOT}", "${CLAUDE_PROJECT_DIR}/.claude")
        upstream = json.loads(text)["hooks"]
        names = [s["name"] for s in skills_of(up) if vendor_root(up, s["category"]) == root]
        marker_name = next((n for n in names if f"/skills/{n}/" in raw), names[0])
        marker = f"/skills/{marker_name}/"
        settings_path = claude_dir / "settings.json"
        settings = json.loads(settings_path.read_text()) if settings_path.exists() else {}
        hooks = settings.setdefault("hooks", {})
        for event, groups in upstream.items():
            kept = [g for g in hooks.get(event, []) if not any(marker in h.get("command", "") for h in g.get("hooks", []))]
            hooks[event] = kept + groups
        settings_path.write_text(json.dumps(settings, indent=2, ensure_ascii=False) + "\n")
        print(f"合并 hooks: {settings_path}")


def select(names, everything: bool):
    """把组合名和 skill 名展开成要安装的 skill；None 表示全部。"""
    sets = {s["id"]: s for s in MANIFEST.get("sets", [])}
    if everything:
        if names:
            sys.exit("--all 不能和名称一起用")
        return None
    names = names or [s["id"] for s in sets.values() if s.get("default")]
    available = {s["name"] for up in MANIFEST["upstreams"] if up["scope"] == "user" for s in skills_of(up)}
    available |= {s["name"] for s in MANIFEST.get("own", [])}
    chosen = set()
    for name in names:
        if name in sets:
            chosen.update(sets[name]["skills"])
        elif name in available:
            chosen.add(name)
        else:
            sys.exit(f"没有可装到用户级的组合或 skill：{name}（用 list 查看）")
    return chosen


def show_list():
    print("组合：")
    for s in MANIFEST.get("sets", []):
        print(f"  {s['id']}（{s['title']}{'，默认' if s.get('default') else ''}）: {', '.join(s['skills'])}")
    for scope, title in (("user", "用户级 skill"), ("project", "项目级 skill（用 project 安装）")):
        print(f"{title}：")
        if scope == "user":
            print(f"  自己写的: {', '.join(s['name'] for s in MANIFEST.get('own', []))}")
        for up in MANIFEST["upstreams"]:
            if up["scope"] == scope:
                print(f"  {up['id']}: {', '.join(s['name'] for s in skills_of(up))}")


def main():
    args = sys.argv[1:]
    if args == ["list"]:
        return show_list()
    if not args or args[0] not in ("project", "user"):
        sys.exit(__doc__)
    scope = args[0]
    dry = "--dry-run" in args
    only = None
    if scope == "project":
        if len(args) < 2:
            sys.exit(__doc__)
        base = Path(args[1]).expanduser().resolve() / ".claude"
    else:
        flags = [a for a in args[1:] if a.startswith("-")]
        if set(flags) - {"--all", "--dry-run"}:
            sys.exit(__doc__)
        only = select([a for a in args[1:] if not a.startswith("-")], "--all" in flags)
        base = Path.home() / ".claude"
        install_own(base, dry, only)
    for up in MANIFEST["upstreams"]:
        if up["scope"] != scope:
            continue
        install(up, base, dry, only)
        if scope == "project" and not dry:
            merge_hooks(up, base)


if __name__ == "__main__":
    main()
