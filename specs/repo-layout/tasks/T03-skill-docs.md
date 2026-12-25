# T03 接入 Skill 与说明

指派：sonnet　　依赖：T01、T02

背景：让 AI 和人都用上脚本。按 spec「接入 Skill」一节改。

范围：

- `skills/planning/repo-layout/SKILL.md`：`--check` 先运行脚本，`--init` 用 `--shape`，副本与原文不同时提示。
- `skills/planning/repo-layout/references/layout.md`、`tidy.md`：例外改为登记在 `.repo-layout.json`；删去脚本已覆盖的取数命令。
- `skills/planning/spec/SKILL.md`、`skills/planning/run/SKILL.md`：加「已完成」状态和收尾提示，各不超过两行。
- 根目录 `README.md`「新建项目」、`docs/README.md`：写新用法。
- 不改任何脚本和 `conventions/`。

完成标准：

- [ ] `scripts/check.sh` 通过。
- [ ] `grep -rn "目录例外" skills` 没有结果。
- [ ] 文档里写到的命令都实际运行过。
