# 目录规则

## 两种形状

```text
单项目                      多子项目
├─ README.md                ├─ README.md
├─ AGENTS.md  CLAUDE.md     ├─ AGENTS.md  CLAUDE.md
├─ Makefile                 ├─ Makefile        只转发到各子项目
├─ go.mod 等清单            ├─ compose.yml
├─ cmd/ internal/ 等源码    ├─ backend/        自带清单、配置、测试
├─ docs/                    ├─ frontend-*/     同上
├─ specs/                   ├─ docs/  specs/
├─ scripts/                 ├─ scripts/
└─ .github/                 └─ .github/
```

多子项目之间不直接引用对方的源码，只通过接口或生成的代码往来。

## 根目录能放什么

| 类别 | 允许 |
| --- | --- |
| 入口文档 | `README*`、`AGENTS.md`、`CLAUDE.md`、`LICENSE*`、`CHANGELOG.md`、`CONTRIBUTING.md`、`SECURITY.md`、`THIRD_PARTY_NOTICES.md` |
| 工具配置 | 依赖清单和锁文件、`Makefile`、`Dockerfile`、`compose.yml`、`.gitignore`、`.editorconfig`、`.env.example`，以及工具规定必须在根目录的配置 |
| 源码 | 单项目按语言惯例，随产品发布的资源和给用户看的示例也算；多子项目只放子项目目录 |
| 固定目录 | `docs/`、`specs/`、`scripts/`、`.github/`、`.claude/`；有部署配置时加 `deploy/` |

不允许：调研、产品说明、设计稿、截图、数据文件、测试报告、编译产物、临时脚本，以及 `misc/`、`temp/`、`old/` 这类说不清用途的目录。

点文件和点目录默认放行。

源码目录和例外登记在根目录的 `.repo-layout.json`，检查脚本读它，`AGENTS.md` 不另写：

```json
{
  "shape": "single",
  "source": ["cmd", "internal", "web"],
  "exceptions": [
    { "path": "legacy-data", "reason": "构建脚本写死了路径，搬移前先保留" }
  ]
}
```

- `shape` 是 `single` 或 `multi`。`source` 在单项目里是源码目录，在多子项目里是子项目目录。
- 项目的主要内容本来就是数据、模板等，或暂时搬不动的，登记到 `exceptions`。没写理由的不生效。
- 例外对该路径及其下级豁免错误和提醒；编译产物和凭据不能登记例外。

## 其他内容放哪

| 内容 | 位置 |
| --- | --- |
| 使用、开发、部署说明 | `docs/guides/` |
| 架构、设计方案、设计稿 | `docs/design/` |
| 接口和数据格式约定 | `docs/contracts/` |
| 调研、竞品分析 | `docs/research/`，开头写日期和结论 |
| 路线图、当前进度 | `docs/status/` |
| 已失效但要留存的 | `docs/history/` |
| 开发、生成、检查脚本 | `scripts/`，多了按用途分子目录 |
| 编译和生成结果 | `build/` 或 `dist/`，不入库 |
| AI 草稿、私有记录 | `.private/`，不入库 |

- 不先生成就无法构建、而构建环境又没有生成工具的代码可以入库，文件头注明「自动生成」和生成命令。
- 数据库迁移、测试数据跟着使用它的代码走。
- `.env`、密钥、证书不入库，只提交 `.env.example`。

## 文档

- `docs/README.md` 是唯一索引，每篇一行说明。
- 新建前先找归属：已有文档容得下就并入；主题独立、会被单独查阅才新建。
- 文件名用小写英文短横线。固定例外：`docs/PRODUCT.md`、`docs/DESIGN.md`、`docs/THREAT-MODEL.md`、`docs/VERIFY.md`，它们由其他 Skill 按这个名字读取，直接放在 `docs/` 下。
- `README.md` 写：是什么、怎么运行、怎么测试、文档入口。
- `AGENTS.md` 是 AI 约定的唯一原文，`CLAUDE.md` 只写一行 `@AGENTS.md`。只写结构、命令、必须遵守的规则和禁区，细节放 `docs/`；超过 200 行要精简。多子项目可在子目录另放一份，只写该子项目特有的。

## specs

- 一个功能一个目录：`specs/<功能名>/spec.md`，进行中可以有 `tasks/`、`reports/`、`refs/`。
- 做完后：长期有效的规则并入 `docs/`，`spec.md` 状态改成「已完成」并保留，其余删除，需要时查 Git 历史。删之前确认它们已提交，且没有代码或文档引用。

## 命令

- 统一入口：`make setup`、`dev`、`check`、`test`、`build`。没有对应步骤的不写；项目已有等价的统一入口（如 `pnpm` 脚本）就沿用，不另套一层。
- CI 和本地运行同一条检查命令。

## 放仓库的总目录

- 文件夹与远端仓库同名；一个产品有多个仓库时才加一层产品目录。
- 总目录不直接放文件。属于某个仓库的资料移进那个仓库；不属于任何仓库的放 `_notes/`，没进 Git 的试验放 `_lab/`。
