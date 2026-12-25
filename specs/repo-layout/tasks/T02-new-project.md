# T02 新项目模板与形状

指派：sonnet　　依赖：T01

背景：让新项目从第一天就带着规则和检查。按 spec「新建项目」一节实现。

范围：

- 改 `scripts/new-project.sh`、`project/.gitignore`、`project/AGENTS.md`（检查命令一行）。
- 新增 `project/README.md`、`project/Makefile`、`project/.github/workflows/check.yml`。
- 改 `scripts/check.sh`：两种形状各建一次并运行 `make check`；确认已有文件不被覆盖。
- 不在 `project/` 里存检查脚本的副本；不碰 `check-layout.py`、各 `SKILL.md`、根目录 `README.md`。
- CI 写法参照 `.github/workflows/check.yml`，Action 固定到提交哈希。

完成标准：

- [ ] `scripts/check.sh` 通过。
- [ ] 两种形状新建后，`git init`、暂存、`make check` 都通过。
- [ ] `--shape` 取值错误时退出码为 2，不写文件。
