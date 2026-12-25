# 文档索引

基准仓库自己的文档。这里的内容不进 `project/` 模板，也不会被 `new-project.sh` 拷进新项目。

| 目录 | 内容 |
| --- | --- |
| `references/` | 外部资料的约定摘要。主题目录用和 `vendor/` 相同的分类 id。一篇来源一份文件。写清来源和许可证，不复制上游源码。要安装的 skill 仍走 `vendor/`。 |

分类 id：`interface-design`（界面设计）、`motion`（动效）、`mobile`（移动端）、`accessibility`（可访问性）、`review`（评审与压测）、`prototyping`（原型与变体）、`frontend-libraries`（前端库）、`language`（语言与工程）。目前有资料摘要的是界面设计。

| 主题 | 放什么 |
| --- | --- |
| `references/interface-design/` | 界面设计方面的外部约定，例如尺寸图 |

| 文档 | 内容 |
| --- | --- |
| [SKILLS.md](SKILLS.md) | 每个 skill 的用途和安装范围，按分类排列。手工维护 |
| [UPSTREAMS.md](UPSTREAMS.md) | 上游仓库、作者、许可证、收录 skill 与分类、安装范围、锁定提交、未收录项。由 `scripts/render-upstreams.py` 生成 |
| [references/interface-design/dimensional-drawing.md](references/interface-design/dimensional-drawing.md) | 组件尺寸图：只画结构、代号与公式、不发明数值 |

新增一份资料时：放到对应分类目录（没有目录就按上表的 id 新建），在上表登记，在根目录 `THIRD_PARTY_NOTICES.md` 记下许可证，并在 `skills.json` 的 `references` 里补一条后重新生成 [UPSTREAMS.md](UPSTREAMS.md)。

## 维护

- 提交前跑 `scripts/check.sh`。
- 自己写的 skill 放 `skills/<name>/`，在 `skills.json` 的 `own` 登记，更新 `SKILLS.md`。改完重新运行安装命令才生效。
- `vendor/` 只由 `scripts/sync-upstream.py` 写入，`--check` 只看有没有更新。
- 新增第三方 skill：在 `skills.json` 写明分类和路径，同步后跑 `scripts/render-upstreams.py`，再更新 `SKILLS.md` 和根目录的 `THIRD_PARTY_NOTICES.md`。不收录的路径写进该上游的 `excluded`。
- 常用组合在 `skills.json` 的 `sets` 里改，同时更新根目录 README 的表。
- 每周一 01:00 UTC，`.github/workflows/upstream-update.yml` 有变化时开或更新 `upstream-sync` 上的同一个 PR，新 skill 只在 PR 里提示。
- 个人偏好和命令不放本仓库；`project/` 只放能随项目共享的约定。项目里的 `.claude/skills/`、`.claude/agents/` 不入库，需要时重装。
