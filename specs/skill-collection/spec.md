# skill-collection

状态：已定稿（2026-12-25，开放问题均按默认）

## 目标

给自己（以及想直接拿去用的人）一套少而好用的 Skill 集合。克隆后运行一条命令，就能在 Claude Code、Codex、agy 里用同一份内容。

- 前端：31 个第三方 Skill 加 1 个自己写的，合并成 4 个，中文，只留能改变结果的规则。
- 工作流：收录 iCloud「AI工作约定」里的 10 个命令、`builder` 子代理和全局约定。
- 不再跟踪上游。以后仓库里的内容就是原文，直接改。

现状：`vendor/` 有 219 个文件、约 2.18 万行 Markdown。同一条规则最多出现在 6 处（例如减少动态效果、点击区大小、主按钮只留一个）；`break` 与 `break-ui`、`variant` 与 `prototype` 用途几乎相同；同时装时说不清会触发哪一个。

## 非目标

- 不改动本机 `~/.claude`、`~/.codex`、`~/.gemini` 和 iCloud 里的任何文件。合并后另行征得同意再迁移。
- 不重写 10 个命令的规则，只去掉项目名。它们正在使用，改规则应当单独进行。
- 不改 `project/` 模板里的界面规范内容。只删掉 `project/.gitignore` 里 `.impeccable/` 那一行。
- 不改写 Git 历史。

## 约束

- 仓库是公开的：不出现凭据、个人信息、内部地址和其他项目的名称。`Owlbay`、`lanflow`（公开仓库）除外。
- 第三方内容改写后仍要署名：MIT 保留版权声明和许可证全文；CC BY 4.0（unslop）写明作者、来源链接、许可证链接，并注明已修改。
- 只依赖 Python 3 标准库、bash、git。
- 每个 Skill 装到别处后仍能独立阅读，链接不指向自己目录之外。
- 按需读取：`SKILL.md` 只放每次都用得上的规则，细节放 `references/`。

## 设计

### 目录

目录就是清单，没有另外的登记文件。

```text
skills/
├── frontend/   界面    frontend-design  ui-motion  ui-review  ui-lab
├── planning/   规划    principles  spec  run
├── delivery/   交付    commit  issue  pr  issue-to-pr
├── quality/    质量    verify  optimize  maintain
└── language/   语言    write-swift
agents/builder.md        run 用的子代理
conventions/AGENTS.md    命令里说的「全局约定」
project/                 新项目模板（不变）
scripts/                 install-skills.py  new-project.sh  check.sh
```

共 15 个 Skill。安装后是扁平的，所以名称全局唯一。

### 前端 4 个 Skill 的边界

| Skill | 什么时候用 | 吸收 | 上限 |
|---|---|---|---|
| `frontend-design` | 做、改、还原界面 | 现有 `frontend-design`、`better-colors`、`better-layout`、`better-typography`、`better-ui`、`better-writing`、`better-accessibility`、`emil-design-eng` 和 `apple-design` 中动效以外的部分、`mobile-native`、`unslop`、`explain-interface` | 正文 90 行；参考每份 100 行 |
| `ui-motion` | 加、改、删、查动效 | `animate`、`animation-performance`、`animation-vocabulary`、`find-animation-opportunities`、`remove-animations`、`improve-animations`、`review-animations`，`apple-design` 和 `emil-design-eng` 的动效部分 | 正文 90 行；参考每份 120 行 |
| `ui-review` | 审查整个界面，或审查一次改动带来的界面问题；只读 | `better-interface`、`interface-review`、`web-design-guidelines` | 正文 90 行；参考每份 120 行 |
| `ui-lab` | 在临时页面上压测组件，或做几个方案来选 | `break`、`break-ui`、`variant`、`prototype` | 正文 80 行；参考每份 120 行 |

`frontend-design/references/`：`style.md`（体系、令牌、颜色、去掉模板感）、`type.md`（字体、排版、中英文混排）、`layout.md`（布局、响应式）、`surface.md`（圆角、阴影、图标）、`writing.md`（界面文案）、`accessibility.md`（键盘、焦点、读屏、表单）、`mobile.md`（手机网页）、`reverse.md`（看懂别人的页面怎么做的：读计算样式、分层找效果、看不到的单独列出）、`checks.md`（现有的核对清单，保留）。

`ui-motion/references/`：`recipes.md`（常见组件的写法和数值）、`performance.md`（掉帧排查）、`gesture.md`（手势、弹簧、中途打断）。

`ui-review/references/`：`checklist.md`（检查项）、`scope.md`（确定改动范围、看被删掉的代码、汇报格式）。`ui-lab/references/`：`worst-case.md`（最坏数据和场景）、`picker.md`（切换器）。

不吸收：`unslop` 的截图和视频脚本、参考图（要装 Playwright 和 ffmpeg），以及从右到左文字的内容。

描述里写明分工，避免抢着触发。现有 `frontend-design` 的描述含“加动效、检查界面问题”，要改写；正文“只审查”一行改为指向 `ui-review`，“动效”只留底线并指向 `ui-motion`：只看不改归 `ui-review`；动效归 `ui-motion`；要多个方案或压测归 `ui-lab`；其余归 `frontend-design`。

### 合并规则

1. 以现有 `frontend-design` 的规则为准。上游与它冲突时按它的写，不并列两种说法。
2. 同一个 Skill 内每条规则只写一处。跨 Skill 允许重复必要的数值和检查项，这样单独安装也能用，但取值必须一致；提到对方时只写名称，不写路径。
3. 留下的标准：删掉它，模型会不会做错、漏做或给出不同的数值？不会就删。保留具体数值、容易错的浏览器行为、判断顺序；删掉理念、语气要求、重复举例、开场白。
4. 去掉只适合作者个人品味的绝对禁令。会造成看不清、点不到、误导用户的才写成必须。
5. 可以保留英文的只有代码、标识符、API 名称和专有名词。

### 不收录

| 内容 | 理由 |
|---|---|
| `impeccable` | 每次编辑都运行一个编译好的外部程序，还带 5 个子代理和 5000 多行文档；不跟上游就等于固定在旧引擎上。通用规则已由其他来源覆盖 |
| `shadcn`、`migrate-radix-to-base`、`ask-sonner`、`pick-ui-library` | 讲的是具体库的用法，会随版本变，不更新就会给出过期答案。本机项目也没有使用。需要时用官方版本 |
| `animate-expo` | 本机没有 React Native 项目 |
| `docs/references/interface-design/dimensional-drawing.md` | 没有 Skill 引用它，原文可以在来源仓库看到 |

`write-swift` 保留并压缩到 150 行以内：本机有大型 Swift 项目在用。

### 工作流部分

- 原文取自 `~/.claude/skills/<命令>/SKILL.md`、`~/.claude/agents/builder.md`、`~/.codex/AGENTS.md`（已核对与 iCloud 备份逐字节一致）。实现时只读这些文件，不写。
- 只有三个文件与原文不同，其余 9 个（8 个命令和 `builder.md`）逐字节相同：
  - `commit`：第 26 行的项目名改成「如某项目规定」。
  - `pr`：第 22 行改成「如某项目是 `dev`，另一类是 `next`」。
  - `conventions/AGENTS.md`：项目名改成「某项目」；开头讲原文位置和 iCloud 备份的一段改为指向本仓库。
- 行号以 2026-12-25 的版本为准。开工时把来源的 sha256 记进报告，以那一刻的内容为准。
- iCloud 里的 `check-commands-sync`、`backup-ai-config`、`restore-ai-config` 不收录，它们的作用由安装脚本的安装和 `--check` 代替。合并后、迁移本机之前，两套机制并存：本机现有命令和 iCloud 备份照旧，仓库只是副本。

### 安装脚本

```text
scripts/install-skills.py [组或 Skill 名称 ...] [--dry-run]
scripts/install-skills.py --check [名称 ...]
scripts/install-skills.py --list
```

- 不写名称时装全部 15 个；内容总是写到 `~/.claude/skills/`；本机有 `~/.codex` 或 `~/.gemini` 时再建软链接。
- 仓库是原文。`~/.claude/skills/<名称>` 是复制出来的实体目录；`~/.codex/skills/<名称>` 和 `~/.gemini/config/skills/<名称>` 是指向它的目录软链接，目标写绝对路径、不带尾斜杠（现有的 `check-commands-sync` 按这个写法比对）。
- 装 `run` 时一并装 `~/.claude/agents/builder.md`；仓库里缺这个文件就报错。
- 目标已存在且内容不同：先整个移到 `~/.skill-backup-<时间>/` 下的同一相对路径，再写入，并列出移走了什么。内容相同就跳过。软链接指向别处时同样先移走。备份目录已存在时加序号。
- 「相同」指仓库里的每个文件逐字节相同，且目标没有多余文件；比较和复制都忽略 `.DS_Store`。
- `--check` 只读：列出缺少、内容不同、软链接不对的 Skill 和 `builder.md`，有问题时退出码为 1。另外比对 `~/.codex/AGENTS.md`，并提示仍留在本机的旧 Skill（旧名称写在脚本里），这两项只提示，不影响退出码。
- 全局约定很个人化，脚本不安装，README 给出手动复制的命令。
- 组名和 Skill 名不能重复。名称写错时报错退出，不写任何文件。

```mermaid
flowchart LR
  R[仓库 skills/ 原文] -->|install-skills.py 复制| C[~/.claude/skills]
  C -->|目录软链接| X[~/.codex/skills]
  C -->|目录软链接| G[~/.gemini/config/skills]
  C -.->|内容不同时先移走| B[~/.skill-backup-时间]
  K[--check] -.->|只读比对| C
```

### 自检 `scripts/check.sh`

保留脚本语法和 JSON 检查，去掉与上游有关的部分。可以只查一个：`scripts/check.sh skills/<组>/<名称>`，供并行的卡使用。对每个 `skills/<组>/<名称>/`：

- `SKILL.md` 开头有 `name`（与目录名相同）和 `description`；名称全局唯一。
- 相对链接存在，且不指向自己目录之外。
- 不超过行数上限：前端按上表，`write-swift` 150 行；`NOTICE.md` 不计。
- 名单里的 Skill 有 `NOTICE.md`。名单与行数上限写在脚本同一处。
- 在临时 `HOME` 里跑一遍安装、重复安装和 `--check`。

### 署名

由第三方内容改写的 Skill 各带一份 `NOTICE.md`，写明来源、作者、锁定的提交、许可证全文（CC BY 用链接）和「已改写」。它会随 Skill 一起安装，单独复制时署名也不会丢。提交号取自 `git show 1099e0a:skills.lock.json`。`vercel-agent-skills` 只在 README 里声明 MIT、没有全文，照实写；其中的规则来自 `vercel-labs/web-interface-guidelines`，两个来源都列出。根目录 `THIRD_PARTY_NOTICES.md` 只做汇总。

## 已拍板决策

| # | 决策 | 理由 |
|---|---|---|
| 1 | 用户已定：不再同步上游，删除同步脚本、每周任务、锁定文件和 `vendor/` | 维护一份自己的内容，比每周审一百多个文件的更新省事 |
| 2 | 用户已定：把 iCloud 里的 Skill 收进仓库，按功能划分 | 集中一处，换电脑或给别人用时一条命令装好 |
| 3 | 默认，可改：前端合并为 4 个，不是 1 个 | 动效、只读审查、临时页面各有不同的触发时机和权限；全塞进一个会让每次小改动都读很多无关内容 |
| 4 | 默认，可改：目录就是清单，删掉 `skills.json` | 只剩自己写的内容，登记文件会和目录重复，也容易忘记更新 |
| 5 | 默认，可改：默认装全部 | 只有 15 个，且用途不重叠，不再需要组合 |
| 6 | 默认，可改：复制到 `~/.claude/skills`，不直接链接到仓库 | 直接链接时，仓库一切换分支，正在用的命令就跟着变 |
| 7 | 默认，可改：覆盖前先移到备份目录 | 本机可能有没收进仓库的修改，不能悄悄丢掉 |
| 8 | 默认，可改：旧 `vendor/` 的内容从 Git 提交 `1099e0a` 读取 | 先删后写，过程中不会混用新旧两套 |

## 开放问题

| # | 问题 | 不决定时的默认 |
|---|---|---|
| 1 | 仓库是公开的。工作流命令和全局约定也公开吗？ | 公开，去掉私有项目名。想保密就把仓库改为私有，需要你在 GitHub 上操作 |
| 2 | 以后以哪里为原文？ | 以仓库为准，改完运行安装命令。本机约定里「原文在 `~/.claude/skills`」那段，合并后再征得你同意修改 |
| 3 | 合并后，本机三个 iCloud 脚本怎么办？ | 先照旧运行。迁移时一起改成备份仓库内容；没改之前不在本机运行新安装脚本，否则去掉项目名的版本会被同步进 iCloud |
| 4 | `impeccable`、shadcn 相关 4 个和 `animate-expo` 不收录，可以吗？ | 不收录。仍可从提交 `1099e0a` 找回 |

## 验收标准

- [ ] 运行 `scripts/check.sh`，期望最后一行是「检查通过」。
- [ ] 运行 `find skills -name SKILL.md | wc -l`，期望为 15。
- [ ] 运行 `find skills/frontend -name '*.md' ! -name NOTICE.md | xargs cat | wc -l`，期望不超过 2200。
- [ ] 运行 `git grep -nE 'sync-upstream|upstream-pr|render-upstreams|skills\.lock|vendor/' -- ':!specs'`，期望没有结果；`.github/workflows/` 只剩 `check.yml`。
- [ ] 运行 `git grep -niE '<私有项目名>|/Users/' -- ':!specs'`，期望没有结果。
- [ ] 在临时 `HOME`（含空的 `.claude`、`.codex`、`.gemini`）里运行安装，期望三处都能读到 15 个 `SKILL.md`；再运行一次，期望没有任何改动；`--check` 退出码为 0。
- [ ] 改动临时 `HOME` 里已装的一个 Skill，期望 `--check` 指出它且退出码为 1；重新安装后，旧内容在备份目录里。
- [ ] 运行安装并写一个不存在的名称，期望退出码非 0，临时 `HOME` 里没有新文件。
- [ ] 用 `cmp` 比对本机原文：8 个命令和 `builder.md` 完全相同；`commit`、`pr` 各只差 1 行；`conventions/AGENTS.md` 只差「工作流部分」写明的地方。
- [ ] 触发测试（收尾时由主会话执行）：把 15 条描述和 [evals.md](evals.md) 的 12 句话交给没参与实现的子代理，不给答案，期望至少 11 句正确。
- [ ] 效果对照（收尾时由主会话执行）：按 [evals.md](evals.md) 的 5 道题，让新版和旧版各答一次，由另一个子代理盲评，期望新版没有一题踩中「失败」项，也没有一题被评为明显更差。
