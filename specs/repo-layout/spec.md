# repo-layout

状态：已定稿

## 目标

让仓库目录规则不只靠自觉。做完后：

- 新项目一条命令得到符合规则的目录，并自带检查和 CI。
- 旧仓库可以先登记现状，之后只拦新增的问题。
- `repo-layout` Skill 的 `--check` 用脚本得到稳定的结果，AI 只判断脚本判断不了的部分。

规则原文在 [layout.md](../../skills/planning/repo-layout/references/layout.md)、[source.md](../../skills/planning/repo-layout/references/source.md)、[tidy.md](../../skills/planning/repo-layout/references/tidy.md)，本文不重复。

## 非目标

- 不自动搬移、删除或改名。
- 不检查依赖方向和单个类型的方法数：各语言差别大，交给语言工具和 Skill 判断。
- 不生成语言脚手架，如 `go.mod`、前端工程。
- 不盘点 worktree：那是本机状态，与 CI 无关。

## 约束

- 只用 Python 3 标准库和 Git，不增加依赖。
- 只读，不联网；只看 Git 已跟踪或已暂存的文件，让本地和 CI 结果一致。
- 仓库公开：样例和测试不出现私有项目名。

## 设计

```mermaid
flowchart LR
  A["Skill 目录里的<br/>check-layout.py（唯一原文）"] -->|new-project.sh 复制| B["新项目的<br/>scripts/check-layout.py"]
  A -->|Skill 直接运行| C[任意旧仓库]
  B --> D[make check]
  D --> E[CI]
  F[".repo-layout.json<br/>形状、源码目录、例外"] --> B
  F --> A
```

### 检查脚本

位置：`skills/planning/repo-layout/scripts/check-layout.py`

用法：`python3 check-layout.py [仓库目录]`，默认当前目录。

| 退出码 | 含义 |
| --- | --- |
| 0 | 没有错误；可以有提醒 |
| 1 | 有错误 |
| 2 | 用法不对、不是 Git 仓库，或配置文件无法解析 |

每个问题一行：`错误 <路径>: <问题>；<建议>` 或 `提醒 <路径>: <问题>`，按路径排序，最后一行是合计。

| 检查 | 级别 |
| --- | --- |
| 根目录出现允许清单、`source`、`exceptions` 之外的条目 | 错误 |
| 例外没写理由，或例外、源码目录已不存在 | 错误 |
| 有 `CLAUDE.md` 但内容不是一行 `@AGENTS.md` | 错误 |
| `docs/` 下的 Markdown 没被 `docs/README.md` 链接，它的上级目录也没被链接 | 错误 |
| `docs/` 和根目录 Markdown 里的仓库内相对链接失效 | 错误 |
| 编译产物目录、`.env`、私钥文件已入库 | 错误；只报路径，不读内容 |
| `AGENTS.md` 超过 200 行 | 提醒 |
| 一个目录直接放了超过 40 个源码文件；非测试源码文件超过 800 行 | 提醒 |
| 状态为「已完成」的 spec 还有 `tasks/`、`reports/`、`refs/` | 提醒 |

根目录的点文件、点目录默认放行，只受「产物和凭据」一项约束。

### 登记文件

根目录的 `.repo-layout.json`：

```json
{
  "shape": "single",
  "source": ["cmd", "internal", "web"],
  "exceptions": [
    { "path": "legacy-data", "reason": "构建脚本写死了路径，搬移前先保留" }
  ]
}
```

- `shape`：`single` 或 `multi`。`source` 在单项目里是源码目录，在多子项目里是子项目目录。
- `exceptions` 对该路径及其下级豁免全部错误和提醒，**产物和凭据除外**。
- 未知字段报错，避免拼错后悄悄失效。
- 没有这个文件时按 `single`、空 `source` 检查，并提示如何登记。

### 新建项目

`scripts/new-project.sh <目标目录> [--shape single|multi]`，默认 `single`。在现有模板之外，还会写入：

| 文件 | 内容 |
| --- | --- |
| `.repo-layout.json` | 所选形状，空 `source` 和 `exceptions` |
| `scripts/check-layout.py` | 从 Skill 目录复制 |
| `README.md` | 是什么、怎么运行、怎么测试、文档入口的占位 |
| `Makefile` | `check` 目标，先只运行结构检查 |
| `.github/workflows/check.yml` | 运行 `make check` |

模板 `.gitignore` 加上 `.private/`。仍然不覆盖已有文件。

### 接入 Skill

- `--check` 先运行脚本，再由 AI 检查归属是否合理、引用影响和依赖方向。
- 「目录例外」改为登记在 `.repo-layout.json`，`AGENTS.md` 不再另写。
- `spec` 的状态增加「已完成」；`run` 收尾时提示把长期规则并入 `docs/` 并清理过程文件，经用户同意才删。

## 已拍板决策

| # | 决策 | 理由 |
| --- | --- | --- |
| 1 | 脚本原文只放在 Skill 目录，新项目得到副本 | Skill 单独安装后也能用；仓库里没有两份要同步 |
| 2 | 例外用独立的 JSON 登记 | 要让脚本读取；标准库能解析；写在 AGENTS.md 里会占用每次对话的上下文 |
| 3 | 错误挡 CI，数量类只提醒 | 归处有明确对错，行数和文件数没有（默认，可改） |
| 4 | 旧仓库靠登记例外放行现状，不另做基线文件 | 每个例外都有理由，整理完就能看出还剩什么 |
| 5 | 已完成的 spec 只留 `spec.md` | 决策有长期价值，过程可从 Git 历史查（默认，可改） |
| 6 | 产物和凭据不能登记例外 | 登记例外不该成为提交密钥的办法 |
| 7 | 形状不自动猜测 | 猜错会让后面的检查全错；写明成本很低 |

## 开放问题

| # | 问题 | 不决定时的默认 |
| --- | --- | --- |
| 1 | 提醒线 40 个文件、800 行、200 行是否合适 | 先用，整理完两个旧仓库后再调 |
| 2 | 已有项目的脚本副本怎么更新 | 由 Skill 的 `--check` 比对并提示，不自动覆盖 |

## 验收标准

- [ ] 运行 `scripts/check.sh`，期望「检查通过」，其中包含检查脚本的正例和每种错误的反例。
- [ ] 在临时目录运行 `scripts/new-project.sh <目录> --shape single`，`git init` 并暂存后运行 `make check`，期望退出码 0；`multi` 同样。
- [ ] 在上面的项目根目录加入并暂存 `notes.md`，期望 `make check` 失败并指出 `notes.md`；登记例外并写理由后通过。
- [ ] 登记 `.env` 为例外并暂存它，期望仍然失败，输出不含文件内容。
- [ ] 对已有文件的目录运行 `new-project.sh`，期望原文件不变。
- [ ] 在 agent-kit 自己的根目录运行检查脚本，期望退出码 0。
- [ ] 用 `scripts/install-skills.py repo-layout` 装到临时 HOME 后，从那里运行脚本，结果与仓库里的一致。
