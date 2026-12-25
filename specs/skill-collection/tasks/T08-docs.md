# T08 重写说明和署名
指派：sonnet　　依赖：T02、T03、T04、T05、T06、T07
背景：读完 README 就知道有什么、怎么装、什么时候用哪个。
范围：
- `README.md`：用途；安装（含三个工具、单装、`--check`、手动复制全局约定）；15 个 Skill 按组列表，每个一句「什么时候用」；常见流程一张图（想法 → `spec` → `run` → `verify` → `pr`）；新建项目；选界面规范。尽量一屏半看完。
- `docs/README.md`：只留维护说明：怎么加或改一个 Skill、怎么装到本机、署名要求。
- 删除 `docs/SKILLS.md`（与 README 重复）。
- `THIRD_PARTY_NOTICES.md`：汇总各 Skill 的来源、作者、许可证，链接到各自的 `NOTICE.md`；`project/` 自带的说明不动。
- 不许碰：`skills/`、`scripts/`、`project/`。
完成标准：
- [ ] `scripts/check.sh` 通过；README 的相对链接都存在。
- [ ] README 里的每条命令都在临时 `HOME` 里跑过。
- [ ] spec 验收标准中的两条 `git grep` 都没有结果。
