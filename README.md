# agent-kit

一套少而好用的 Skill（16 个）、`run` 用的子代理、通用工作约定和新项目模板。克隆后运行一条命令，Claude Code、Codex、agy 就能用同一份内容。

## 安装

需要 Git、bash、Python 3。

```bash
git clone https://github.com/Owlbay/agent-kit.git
cd agent-kit
scripts/install-skills.py
```

不用 Git 时，在 [Releases](https://github.com/Owlbay/agent-kit/releases) 下载源码压缩包，解压后在里面运行同一条安装命令。

- 装到 `~/.claude/skills/`；本机有 `~/.codex`、`~/.gemini` 时，再为 Codex 和 agy 建软链接。装 `run` 时一并装 `~/.claude/agents/builder.md`。
- 同名但内容不同的旧文件会先移到 `~/.skill-backup-<时间>/`。
- 仓库是原文，本机的是副本：要改就改仓库，再装一次。

```bash
scripts/install-skills.py frontend commit   # 只装某个组或某个 Skill
scripts/install-skills.py --dry-run         # 预览，不写文件
scripts/install-skills.py --check           # 核对本机与仓库是否一致
scripts/install-skills.py --list            # 列出全部
```

工作流命令里说的「全局约定」是 [conventions/AGENTS.md](conventions/AGENTS.md)。它很个人化，默认不装；看过内容、需要时加 `--conventions`：

```bash
scripts/install-skills.py --conventions
```

它装到 `~/.claude/CLAUDE.md`，Codex 的 `~/.codex/AGENTS.md` 和 agy 的 `~/.gemini/GEMINI.md` 链接到这一份。原有的约定同样先移到备份目录。

更新时拉取最新内容再装一次：

```bash
git pull --ff-only
scripts/install-skills.py
```

## 什么时候用哪个

Claude Code 用 `/名称` 调用，Codex 用 `$名称`。

| 组 | Skill | 什么时候用 |
| --- | --- | --- |
| `frontend` 界面 | [frontend-design](skills/frontend/frontend-design/SKILL.md) | 做、改、还原界面 |
| | [ui-motion](skills/frontend/ui-motion/SKILL.md) | 加、改、删、查动效 |
| | [ui-review](skills/frontend/ui-review/SKILL.md) | 审查整个界面或一次改动，只看不改 |
| | [ui-lab](skills/frontend/ui-lab/SKILL.md) | 在临时页面上压测组件，或做几个方案来选 |
| `planning` 规划 | [principles](skills/planning/principles/SKILL.md) | 建立或核对项目的产品、设计、威胁模型文档 |
| | [repo-layout](skills/planning/repo-layout/SKILL.md) | 新建仓库定目录结构，或检查、整理已有仓库 |
| | [spec](skills/planning/spec/SKILL.md) | 动手前把需求写成 spec 和任务卡 |
| | [run](skills/planning/run/SKILL.md) | spec 定稿后，按任务卡派发、审查、提交 |
| `delivery` 交付 | [commit](skills/delivery/commit/SKILL.md) | 提交改动 |
| | [issue](skills/delivery/issue/SKILL.md) | 起草 issue，批准后才创建 |
| | [pr](skills/delivery/pr/SKILL.md) | 起草、创建 PR，或跟进 CI 和评审 |
| | [issue-to-pr](skills/delivery/issue-to-pr/SKILL.md) | 从 issue 一路做到 PR |
| `quality` 质量 | [verify](skills/quality/verify/SKILL.md) | 实际运行，证明改动可用 |
| | [optimize](skills/quality/optimize/SKILL.md) | 把一个可测量的指标压到目标 |
| | [maintain](skills/quality/maintain/SKILL.md) | 清死代码、修不稳定测试、更新过期文档 |
| `language` 语言 | [write-swift](skills/language/write-swift/SKILL.md) | 写、审查、迁移 Swift 代码 |

## 常见流程

```mermaid
flowchart LR
  I[想法] --> S["spec<br/>写设计和任务卡"]
  S -->|你把状态改成「已定稿」| R["run<br/>逐卡实现并提交"]
  R --> V["verify<br/>实际运行验证"]
  V --> P["pr<br/>批准草稿后推送"]
```

改动点明确的小事不用走 `spec`：直接改，再 `verify`、`commit`。

## 新建项目

```bash
scripts/new-project.sh ~/Projects/my-app                  # 默认单项目
scripts/new-project.sh ~/Projects/my-app --shape multi    # 多子项目：二选一
```

把 [project/](project/) 里的模板拷过去，再写入登记文件 `.repo-layout.json` 和目录检查脚本 `scripts/check-layout.py`，已有的文件不覆盖。然后填写 `AGENTS.md` 和 `README.md` 里的占位。

目录检查只看 Git 已跟踪或已暂存的文件：

```bash
cd ~/Projects/my-app
git init
git add -A
make check
```

生成的 GitHub Actions 工作流运行同一条 `make check`。加了源码目录要登记到 `.repo-layout.json` 的 `source`。已有的仓库用 [repo-layout](skills/planning/repo-layout/SKILL.md) 检查和整理。

## 选界面规范

| 规范 | 适合 |
| --- | --- |
| [Owlbay Quiet](project/docs/design/quiet.md) | 数据多、交互多的应用 |
| [Owlbay Terminal](project/docs/design/terminal.md) | 个人站、作品集、索引页 |

选一套，删掉另一套，步骤见 [visual.md](project/docs/design/visual.md)。间距共用 [spacing.md](project/docs/design/spacing.md)；模板里的 `check-design.mjs`（需要 Node.js）拦截写死的数值。

## 许可证

自己写的部分用 [MIT](LICENSE)。部分 Skill 改写自第三方内容，仍按各自的许可证，作者和来源见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。

维护方法见 [docs/README.md](docs/README.md)。
