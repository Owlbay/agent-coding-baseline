# T07 收录工作流命令、builder 和全局约定
指派：sonnet　　依赖：T01
背景：把本机正在用的 10 个命令收进仓库，规则不变。
范围：
- 新增 `skills/planning/`、`skills/delivery/`、`skills/quality/` 下的 10 个 Skill，分组见 spec「目录」；新增 `agents/builder.md`、`conventions/AGENTS.md`。
- 来源只读：`~/.claude/skills/<命令>/SKILL.md`、`~/.claude/agents/builder.md`、`~/.codex/AGENTS.md`。不许写入这些位置，也不许运行 `~/.claude/bin/` 里的脚本（会写 iCloud）。
- 开工先记下各来源的 sha256。只改 spec「工作流部分」写明的地方，其他一律照抄。
完成标准：
- [ ] `scripts/check.sh` 通过。
- [ ] 8 个命令和 `builder.md` 用 `cmp` 与原文相同；`commit`、`pr`、`AGENTS.md` 的差异全文贴进报告。
- [ ] `git grep -niE '<私有项目名>|/Users/' -- ':!specs'` 没有结果。
