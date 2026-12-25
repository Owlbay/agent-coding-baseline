# T01 结构检查脚本

指派：opus　　依赖：无

背景：其他卡都用它。按 spec「检查脚本」「登记文件」两节实现，规则含义以 Skill 的 `references/` 为准。

范围：

- 新增 `skills/planning/repo-layout/scripts/check-layout.py`、根目录 `.repo-layout.json`。
- 改 `scripts/check.sh`：在临时 Git 仓库里跑正例，以及每种错误和提醒的反例；再检查 agent-kit 自己。
- 不碰 `project/`、`scripts/new-project.sh`、各 `SKILL.md`。
- 参照 `scripts/check.sh` 里 `try_install` 的临时目录写法和链接检查。

完成标准：

- [ ] `scripts/check.sh` 通过，spec 检查表里每一行至少有一个用例。
- [ ] `python3 skills/planning/repo-layout/scripts/check-layout.py .` 退出码为 0。
- [ ] 含空格和中文的路径有用例。
- [ ] 登记 `.env` 为例外仍报错，输出不含其内容。
