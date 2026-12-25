---
name: issue
description: 起草 GitHub issue，用户审批草稿后才创建。仅在用户明确调用 /issue（Codex 中为 $issue）或明确要求建 issue 时使用。
argument-hint: "[描述] [选项]"
---

# 创建 Issue

用法：`/issue [描述] [选项]`，解析 `$ARGUMENTS`。`/issue` 只授权起草；草稿怎么展示、审批、修改、发布和读回，以及仓库归属和语言建议，都按全局约定。

| 选项                  | 行为                                         |
| --------------------- | -------------------------------------------- |
| `--lang zh\|en\|both` | 指定语言（中文 / 英文 / 中英双语），不再询问 |
| `--repo <owner/name>` | 指定仓库，默认当前仓库                       |
| `--dry-run`           | 只展示草稿，不询问、不创建                   |

1. **准备**：确认仓库归属，读 `.github/ISSUE_TEMPLATE/`（`.md` 和 `.yml`）、CONTRIBUTING、AGENTS / CLAUDE.md 和已有标签；查有没有重复的 issue。描述里提到的讨论、代码位置，先查证再写。
2. **语言**：`--lang` > 项目规定 > 全局约定的建议。用建议语言时，审批时让我一并确认。
3. **小节**：
   - 有 `.md` 模板就按模板。有 `.yml` 表单时，`gh issue create` 会绕过表单，所以把每个字段的 `label` 写成 `### 字段名`，必填的都要有内容，表单的 `labels` 和 `title` 前缀照用。
   - 没有模板时按类型选：
     - 缺陷：现象 / Symptom、复现步骤 / Steps to reproduce、期望行为 / Expected、环境 / Environment、验收 / Acceptance
     - 功能：背景 / Background、目标 / Goal、建议方案 / Proposal、不做范围 / Out of scope、验收 / Acceptance
     - 设计：现状 / Current、目标 / Goal、方案与取舍 / Design and trade-offs、待定问题 / Open questions、验收 / Acceptance
4. **写法**：
   - 标题说清问题本身，不加句号；仓库惯用 `[Bug]` 这类前缀的照用。双语标题写 `中文标题 / English title`；双语正文的小节标题写 `中文 / English`，每节先中文、再英文，意思一致。
   - 验收标准必须可检查：一条命令、一个测试或一个可观察行为。
   - 不写凭据、内部服务器地址、参考项目名称，不写裸的 `@用户名`（用反引号）。不需要的小节删掉，模板必填的除外。
5. **标签**：只用仓库已有的。仓库有 `needs-triage` / `needs-design` / `ready` 流程时：方案未定标 `needs-design`，已定标 `ready`，其余 `needs-triage`。
6. **草稿**：按全局约定展示，另列出可能重复的 issue，最后用中文问一句是否创建。`--dry-run` 只展示。我同意后才创建，返回链接、标题和标签。
