# agent-coding-baseline

新项目的起步模板、两套界面规范，自己写的界面设计 skill，以及精选的第三方前端 skill。面向 Claude Code。

## 开始使用

```bash
git clone https://github.com/Owlbay/agent-coding-baseline.git
cd agent-coding-baseline
```

需要 Python 3；检查界面规范的脚本需要 Node.js。

### 安装 skill

```bash
scripts/install-skills.py user
```

默认只装 `core`。也可以写组合名或单个 skill 名，几个一起写：

```bash
scripts/install-skills.py user motion mobile-native
```

| 组合 | 什么时候用 | 包含 |
| --- | --- | --- |
| `core`（默认） | 设计、检查、打磨界面 | `frontend-design`（自己写的）、`better-interface`、`interface-review`，以及它们依赖的 6 个 `better-*` |
| `motion` | 加动效、删动效、查掉帧 | `animate`、`animation-performance`、`remove-animations`、`review-animations` |
| `redesign` | 去掉模板感、比较几个方案 | `unslop`、`variant`、`prototype` |

`list` 查看全部名称，`user --all` 装全部，加 `--dry-run` 只预览。同名 skill 会被替换，其他的不动。每个 skill 的用途见 [docs/SKILLS.md](docs/SKILLS.md)。

### 新建项目

```bash
scripts/new-project.sh ~/Projects/my-app
```

把 `project/` 里的模板拷过去，已有的文件不覆盖。加 `--skills` 会同时安装 `impeccable`，它带有编辑界面时自动运行的 hook。

### 选界面规范

| | 适合 |
| --- | --- |
| [Owlbay Quiet](project/docs/design/quiet.md) | 数据多、交互多的应用 |
| [Owlbay Terminal](project/docs/design/terminal.md) | 个人站、作品集、索引页 |

选一套，删掉另一套，步骤见 [visual.md](project/docs/design/visual.md)。间距共用 [spacing.md](project/docs/design/spacing.md)，写死的数值由 `check-design.mjs` 拦截。

## 更新

每周一自动检查上游，有变化就开一个 PR，不自动合并。合并后重新运行安装命令。

## 目录

| 路径 | 内容 |
| --- | --- |
| `project/` | 新项目模板和界面规范 |
| `skills/` | 自己写的 skill，直接改 |
| `vendor/` | 第三方 skill，只由同步脚本写入 |
| `skills.json` | 收录哪些 skill、怎么分组 |
| `scripts/` | 安装、同步、自检 |
| `docs/` | [skill 用途](docs/SKILLS.md)、[上游清单](docs/UPSTREAMS.md)、[维护说明](docs/README.md) |

第三方 skill 归各自作者所有，许可证和署名见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。
