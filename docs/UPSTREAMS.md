# 上游清单

本文件由 `scripts/render-upstreams.py` 根据 `skills.json` 和 `skills.lock.json` 生成。不要手改。改清单或锁定提交后运行 `python3 scripts/render-upstreams.py`。`scripts/check.sh` 会核对本文件与这两份 JSON 一致。

## 已同步的上游

这些上游由 `scripts/sync-upstream.py` 写入 `vendor/<category>/<upstream-id>/`。作者、许可证、分类和未收录路径以 `skills.json` 为准，锁定提交以 `skills.lock.json` 为准。

### jakubkrehel/skills

- 清单 id：`jakubkrehel-skills`
- 仓库：https://github.com/jakubkrehel/skills
- 主页：https://jakub.kr/skills
- 作者：Jakub Krehel
- 许可证：MIT（文件 `LICENSE`）
- 安装范围：用户级，安装到 `~/.claude/skills/<name>/`
- 锁定提交：[`f8457b0`](https://github.com/jakubkrehel/skills/commit/f8457b0f6c786ae1342d20ecd85ef8e332d652a2)（`f8457b0f6c786ae1342d20ecd85ef8e332d652a2`）
- 上游提交时间：2026-12-12T17:30:22+01:00
- 同步时间：2026-12-14T01:10:08+00:00

| Skill | 分类 |
| --- | --- |
| `better-colors` | 界面设计（`interface-design`） |
| `better-layout` | 界面设计（`interface-design`） |
| `better-typography` | 界面设计（`interface-design`） |
| `better-ui` | 界面设计（`interface-design`） |
| `better-writing` | 界面设计（`interface-design`） |
| `explain-interface` | 界面设计（`interface-design`） |
| `better-accessibility` | 可访问性（`accessibility`） |
| `better-interface` | 评审与压测（`review`） |
| `interface-review` | 评审与压测（`review`） |
| `break` | 评审与压测（`review`） |
| `variant` | 原型与变体（`prototyping`） |

#### 未收录

| 路径 | 原因 |
| --- | --- |
| `skills/build-design` | 从 Figma 或设计图还原界面。不在安装清单里，不同步。 |
| `skills/state-machine` | 把组件的每个状态铺在临时页上。不在安装清单里，不同步。 |
| `skills/teardown` | 为实物或界面层次做技术插图。不在安装清单里，不同步。 |

### pbakaus/impeccable

- 清单 id：`impeccable`
- 仓库：https://github.com/pbakaus/impeccable
- 主页：https://impeccable.style
- 作者：Paul Bakaus
- 许可证：Apache-2.0（文件 `LICENSE`）
- 安装范围：项目级，安装到目标项目的 `.claude/`
- 锁定提交：[`8bffc9d`](https://github.com/pbakaus/impeccable/commit/8bffc9d223d0f884d443320bd5276353df083354)（`8bffc9d223d0f884d443320bd5276353df083354`）
- 上游提交时间：2026-12-13T15:39:59-08:00
- 同步时间：2026-12-14T01:10:10+00:00

| Skill | 分类 |
| --- | --- |
| `impeccable` | 界面设计（`interface-design`） |

#### 未收录

无。

### vercel-labs/agent-skills

- 清单 id：`vercel-agent-skills`
- 仓库：https://github.com/vercel-labs/agent-skills
- 作者：Vercel
- 许可证：MIT（文件 `README.md`）
- 许可证说明：上游无 LICENSE 文件，许可证声明在 README.md 的 License 小节
- 安装范围：用户级，安装到 `~/.claude/skills/<name>/`
- 锁定提交：[`18e8440`](https://github.com/vercel-labs/agent-skills/commit/18e8440f8e9eebe072fe1617bf19af957e942a97)（`18e8440f8e9eebe072fe1617bf19af957e942a97`）
- 上游提交时间：2026-12-11T13:33:57+01:00
- 同步时间：2026-12-14T01:10:10+00:00

| Skill | 分类 |
| --- | --- |
| `web-design-guidelines` | 评审与压测（`review`） |

#### 未收录

无。

### emilkowalski/skills

- 清单 id：`emilkowalski-skills`
- 仓库：https://github.com/emilkowalski/skills
- 作者：Emil Kowalski
- 许可证：MIT（文件 `LICENSE`）
- 安装范围：用户级，安装到 `~/.claude/skills/<name>/`
- 锁定提交：[`8660ace`](https://github.com/emilkowalski/skills/commit/8660acef2380863cd8a6f40febd208e4f396d0d2)（`8660acef2380863cd8a6f40febd208e4f396d0d2`）
- 上游提交时间：2026-12-13T13:40:03+01:00
- 同步时间：2026-12-14T01:10:10+00:00

| Skill | 分类 |
| --- | --- |
| `emil-design-eng` | 界面设计（`interface-design`） |
| `animate` | 动效（`motion`） |
| `animate-expo` | 动效（`motion`） |
| `animation-performance` | 动效（`motion`） |
| `animation-vocabulary` | 动效（`motion`） |
| `find-animation-opportunities` | 动效（`motion`） |
| `remove-animations` | 动效（`motion`） |
| `improve-animations` | 动效（`motion`） |
| `review-animations` | 动效（`motion`） |
| `apple-design` | 动效（`motion`） |
| `mobile-native` | 移动端（`mobile`） |
| `break-ui` | 评审与压测（`review`） |
| `prototype` | 原型与变体（`prototyping`） |
| `pick-ui-library` | 前端库（`frontend-libraries`） |
| `ask-sonner` | 前端库（`frontend-libraries`） |
| `write-swift` | 语言与工程（`language`） |

#### 未收录

| 路径 | 原因 |
| --- | --- |
| `performance-cheatsheet.md` | 不是 skill。其中的动效性能要点已由 animation-performance 覆盖。 |

### heydamir/unslop

- 清单 id：`heydamir-unslop`
- 仓库：https://github.com/heydamir/unslop
- 主页：https://heydamir.design/unslop
- 作者：Damir Sokolovsky (@heydamir)
- 许可证：CC BY 4.0（文件 `LICENSE`）
- 许可证说明：CC BY 4.0 要求署名 Damir Sokolovsky（@heydamir），并链接回 https://github.com/heydamir/unslop。
- 安装范围：用户级，安装到 `~/.claude/skills/<name>/`
- 锁定提交：[`896748a`](https://github.com/heydamir/unslop/commit/896748a3220f50b16070b065941d9abba9e9b4f3)（`896748a3220f50b16070b065941d9abba9e9b4f3`）
- 上游提交时间：2026-12-11T16:43:37+03:00
- 同步时间：2026-12-14T01:10:11+00:00

| Skill | 分类 |
| --- | --- |
| `unslop` | 界面设计（`interface-design`） |

#### 未收录

| 路径 | 原因 |
| --- | --- |
| `examples` | 示例页面和配图。skill 的 references/ 已包含 SKILL.md 依赖的说明和参考图，examples/ 不进入 vendor/。 |

### shadcn-ui/ui

- 清单 id：`shadcn-ui`
- 仓库：https://github.com/shadcn-ui/ui
- 主页：https://ui.shadcn.com
- 作者：shadcn
- 许可证：MIT（文件 `LICENSE.md`）
- 安装范围：用户级，安装到 `~/.claude/skills/<name>/`
- 锁定提交：[`c666d3c`](https://github.com/shadcn-ui/ui/commit/c666d3cf934de461faf5ebfb24717cf06ab3bbd5)（`c666d3cf934de461faf5ebfb24717cf06ab3bbd5`）
- 上游提交时间：2026-12-08T01:07:39+04:00
- 同步时间：2026-12-14T01:10:12+00:00

| Skill | 分类 |
| --- | --- |
| `shadcn` | 前端库（`frontend-libraries`） |
| `migrate-radix-to-base` | 前端库（`frontend-libraries`） |

#### 未收录

无。

## 参考整理

这些资料不进 `vendor/`，不锁定提交，不由 `scripts/sync-upstream.py` 安装。

### dimensional-drawing

- 仓库：https://github.com/enesozturk/dimensional-drawing
- 作者：Enes Ozturk
- 许可证：MIT
- 本仓库文档：`docs/references/interface-design/dimensional-drawing.md`
- 说明：组件尺寸图的可复用约定。不复制上游源码，不经 scripts/sync-upstream.py 安装，也不锁定提交。
