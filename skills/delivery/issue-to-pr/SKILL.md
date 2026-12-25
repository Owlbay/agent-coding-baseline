---
name: issue-to-pr
description: 从 issue 到 PR 的完整流程，issue 和 PR 各需用户审批草稿。仅在用户明确调用 /issue-to-pr（Codex 中为 $issue-to-pr）时使用。
argument-hint: "[需求或方案] [选项]"
---

# 从 Issue 到 PR

用法：`/issue-to-pr [需求或方案] [选项]`，解析 `$ARGUMENTS`。本文件只规定怎么把 `/issue`、`/commit`、`/pr`（原文在 `~/.claude/skills/<命令名>/SKILL.md`）串起来，各步写法见它们和全局约定。它授权本地提交；issue 和 PR 都只授权起草，各自要单独拿到我的同意才能发布。

| 选项                  | 行为                                                           |
| --------------------- | -------------------------------------------------------------- |
| `--lang zh\|en\|both` | 指定 issue 和 PR 的语言，不再询问                              |
| `--issue <N>`         | 使用已有 issue，跳过创建与 issue 审批                          |
| `--base <branch>`     | PR 目标分支，默认全局约定里的主分支（项目规定的集成分支优先） |
| `--final`             | 本 PR 完成该 issue，PR 写 `Closes`；默认 `Refs`                |
| `--draft`             | 创建草稿 PR                                                    |
| `--dry-run`           | 只展示 issue 草稿、提交计划和 PR 草稿，不询问、不做任何写入    |

1. **语言**：开始时只问一次，后面都用这个答案；`--lang` 或项目已规定的不问。issue / PR 选双语、而项目没规定提交语言时，同时问提交用中文还是英文。
2. **Issue**：给了 `--issue` 就读取并核对与需求一致，不一致先问我；否则按 `/issue` 起草。我同意并创建之前，不开分支、不改代码。
3. **实现**：按全局约定开分支。还没做的，按 issue 的方案和验收标准实现，再按 `/verify` 验证；已经做了的，核对与 issue 是否一致，再按 `/verify --check` 验证。方案没定的 issue（`needs-design`）先问我。
4. **提交**：边做边提交，走 SDD 时按 `/run`。正文写 `Refs #N`，关闭 issue 交给 PR。与改动对应的 spec 或设计文档随代码提交，不受「Markdown 默认不暂存」限制。
5. **PR**：按 `/pr` 起草，关联该 issue；我同意后才推送并创建。

任何一步失败或没得到同意，就停在那一步，说明做到哪里，不跳过，不回滚已创建的 issue 或提交。完成后返回 issue 和 PR 链接、提交列表和验证结果。
