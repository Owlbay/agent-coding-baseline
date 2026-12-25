# T04 合并 ui-review
指派：opus　　依赖：T01
背景：只读审查，分两种：整个界面，或一次改动带来的问题。
范围：
- 只新增 `skills/frontend/ui-review/`，含 `NOTICE.md`。
- 来源从 `git show 1099e0a:<路径>` 读取：`better-interface`、`interface-review`、`web-design-guidelines`，以及 `skills/frontend-design/references/checks.md`。需要的检查项可以与 `frontend-design` 重复，取值要一致。
- 原来依赖 6 个 `better-*` 的地方改为自带检查项，单独安装也能用。
- 必须保留：先定范围；没有改动就问，不编造；看被删掉的代码；每条结论带证据；没有问题就说没有；不把建议写成违规。
- 审查不改文件，也不切换分支或暂存。
完成标准：
- [ ] `scripts/check.sh <本卡的 Skill 目录>` 通过。
- [ ] 报告里有来源去向表。
