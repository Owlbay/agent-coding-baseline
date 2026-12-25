#!/usr/bin/env python3
"""把 skills/<组>/<名称>/ 安装到本机的 Claude Code、Codex 和 agy。

用法:
  scripts/install-skills.py [组或 Skill 名称 ...] [--dry-run]   安装，不写名称时装全部
  scripts/install-skills.py --check [组或 Skill 名称 ...]       只比对，不写任何文件；有问题时退出码为 1
  scripts/install-skills.py --list                              列出全部 Skill
  以上安装和 --check 都可以加 --conventions，一并处理全局约定

内容复制到 ~/.claude/skills/<名称>。有 ~/.codex、~/.gemini 时，再建指向它的目录软链接。
装 run 时一并装 ~/.claude/agents/builder.md。
全局约定很个人化，加了 --conventions 才装：复制到 ~/.claude/CLAUDE.md，再为 Codex、agy 建软链接。
目标已存在且内容不同时，先移到 ~/.skill-backup-<时间>/，不直接删除。
"""
import argparse
import os
import shutil
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
HOME = Path.home().absolute()
CLAUDE_SKILLS = HOME / ".claude" / "skills"
# 工具目录 → 它读取 Skill 的位置
LINK_DIRS = {
    HOME / ".codex": HOME / ".codex" / "skills",
    HOME / ".gemini": HOME / ".gemini" / "config" / "skills",
}
CLAUDE_CONVENTIONS = HOME / ".claude" / "CLAUDE.md"
# 工具目录 → 它读取全局约定的位置
CONVENTION_LINKS = {
    HOME / ".codex": HOME / ".codex" / "AGENTS.md",
    HOME / ".gemini": HOME / ".gemini" / "GEMINI.md",
}
IGNORED = ".DS_Store"

# 以前装过、现在已合并或不再收录的名称，--check 用来提示
OLD_SKILLS = """
better-colors better-layout better-typography better-ui better-writing explain-interface
better-accessibility better-interface interface-review break variant impeccable
web-design-guidelines emil-design-eng animate animate-expo animation-performance
animation-vocabulary find-animation-opportunities remove-animations improve-animations
review-animations apple-design mobile-native break-ui prototype pick-ui-library ask-sonner
unslop shadcn migrate-radix-to-base
""".split()


def discover():
    """返回 {组: {名称: 目录}}。目录就是清单。"""
    groups, seen = {}, {}
    for entry in sorted((ROOT / "skills").glob("*/*/SKILL.md")):
        skill = entry.parent
        if skill.name in seen:
            sys.exit(f"Skill 重名: {seen[skill.name]} 与 {skill}")
        seen[skill.name] = skill
        groups.setdefault(skill.parent.name, {})[skill.name] = skill
    for name in sorted(groups.keys() & seen.keys()):
        sys.exit(f"组名与 Skill 重名: {name}（{seen[name]}）")
    if not seen:
        sys.exit(f"没有找到 Skill: {ROOT / 'skills'}")
    return groups


def select(groups, names):
    everything = {name: path for skills in groups.values() for name, path in skills.items()}
    if not names:
        return everything
    chosen, unknown = {}, []
    for name in names:
        if name in groups:
            chosen.update(groups[name])
        elif name in everything:
            chosen[name] = everything[name]
        else:
            unknown.append(name)
    if unknown:
        sys.exit(f"没有这个组或 Skill: {'、'.join(unknown)}（用 --list 查看）")
    return chosen


def plan(chosen):
    """返回要保证的结果 [(方式, 来源, 目标)]，安装和 --check 共用。"""
    steps = []
    link_dirs = [
        skills_dir for tool, skills_dir in LINK_DIRS.items()
        # 整个 skills 目录已经链到同一处时不用再建，否则会把刚装的内容换成指向自己的链接
        if tool.is_dir() and os.path.realpath(skills_dir) != os.path.realpath(CLAUDE_SKILLS)
    ]
    for name, source in chosen.items():
        steps.append(("copy", source, CLAUDE_SKILLS / name))
        steps += [("link", CLAUDE_SKILLS / name, d / name) for d in link_dirs]
    if "run" in chosen:
        builder = ROOT / "agents" / "builder.md"
        if not builder.is_file():
            sys.exit(f"run 需要的子代理不存在: {builder}")
        steps.append(("copy", builder, HOME / ".claude" / "agents" / "builder.md"))
    return steps


def plan_conventions():
    source = ROOT / "conventions" / "AGENTS.md"
    if not source.is_file():
        sys.exit(f"全局约定不存在: {source}")
    links = [("link", CLAUDE_CONVENTIONS, target) for tool, target in CONVENTION_LINKS.items() if tool.is_dir()]
    return [("copy", source, CLAUDE_CONVENTIONS), *links]


def files_in(directory):
    """{相对路径: 内容}；软链接记它的指向。"""
    found = {}
    for path in directory.rglob("*"):
        if path.name == IGNORED:
            continue
        if path.is_symlink():
            found[path.relative_to(directory)] = os.readlink(path)
        elif path.is_file():
            found[path.relative_to(directory)] = path.read_bytes()
    return found


def problem(kind, source, target):
    """目标与预期不符时返回原因，相符返回 None。"""
    if not os.path.lexists(target):
        return "缺少"
    if kind == "link":
        ok = target.is_symlink() and os.readlink(target) == str(source)
        return None if ok else "软链接不对"
    if target.is_symlink():
        return "应为实体，现在是软链接"
    if source.is_file():
        same = target.is_file() and target.read_bytes() == source.read_bytes()
    else:
        same = target.is_dir() and files_in(target) == files_in(source)
    return None if same else "内容不同"


def new_backup_dir():
    base = HOME / f".skill-backup-{time.strftime('%Y%m%d-%H%M%S')}"
    candidate, number = base, 2
    while os.path.lexists(candidate):
        candidate, number = Path(f"{base}-{number}"), number + 1
    return candidate


def install(steps, dry_run):
    todo = [(step, problem(*step)) for step in steps]
    todo = [(step, reason) for step, reason in todo if reason]
    if not todo:
        print("都已是最新，没有改动")
        return
    backup = new_backup_dir()
    moved = 0
    prefix = "将" if dry_run else ""
    for (kind, source, target), _ in todo:
        if os.path.lexists(target):
            kept = backup / target.relative_to(HOME)
            was = f"（原软链接指向 {os.readlink(target)}）" if target.is_symlink() else ""
            if not dry_run:
                kept.parent.mkdir(parents=True, exist_ok=True)
                shutil.move(target, kept)
            print(f"{prefix}移走: {target} → {kept}{was}")
            moved += 1
        if not dry_run:
            target.parent.mkdir(parents=True, exist_ok=True)
            if kind == "link":
                target.symlink_to(source)
            elif source.is_file():
                shutil.copy2(source, target)
            else:
                shutil.copytree(source, target, symlinks=True, ignore=shutil.ignore_patterns(IGNORED))
        print(f"{prefix}{'链接' if kind == 'link' else '安装'}: {target}")
    if moved:
        print(f"{prefix}移走 {moved} 项，在 {backup}")


def check(steps, with_conventions):
    bad = [(reason, target) for step in steps for reason, target in [(problem(*step), step[2])] if reason]
    for reason, target in bad:
        print(f"{reason}: {target}")

    # 以下只提示，不影响退出码
    if not with_conventions and any(problem(*step) for step in plan_conventions()):
        print("提示: 本机的全局约定与仓库不一致，加 --conventions 查看")
    for directory in [CLAUDE_SKILLS, *LINK_DIRS.values()]:
        for name in OLD_SKILLS:
            if os.path.lexists(directory / name):
                print(f"提示: 旧 Skill 仍在本机，不需要可自行删除: {directory / name}")

    if bad:
        print(f"{len(bad)} 处与仓库不一致，重新安装可修正")
        return 1
    print("与仓库一致")
    return 0


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("names", nargs="*", metavar="名称", help="组或 Skill 名称，不写时是全部")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--dry-run", action="store_true", help="只显示将做什么")
    mode.add_argument("--check", action="store_true", help="只比对本机与仓库")
    mode.add_argument("--list", action="store_true", help="列出全部 Skill")
    parser.add_argument("--conventions", action="store_true", help="一并处理全局约定")
    args = parser.parse_intermixed_args()

    groups = discover()
    if args.list:
        if args.names or args.conventions:
            parser.error("--list 不接受名称和 --conventions")
        for group, skills in groups.items():
            print(f"{group}: {'  '.join(skills)}")
        return 0
    steps = plan(select(groups, args.names))
    if args.conventions:
        steps += plan_conventions()
    if args.check:
        return check(steps, args.conventions)
    install(steps, args.dry_run)
    return 0


if __name__ == "__main__":
    sys.exit(main())
