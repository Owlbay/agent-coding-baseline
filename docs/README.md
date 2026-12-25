# 维护说明

目录就是清单，没有另外的登记文件。

| 路径 | 内容 |
| --- | --- |
| `skills/<组>/<名称>/` | Skill 原文 |
| `agents/builder.md` | `run` 用的子代理 |
| `conventions/AGENTS.md` | 全局约定 |
| `project/` | 新项目模板；只放能随项目共享的约定 |
| `scripts/` | 安装、新建项目、自检 |

## 加或改一个 Skill

1. 在 `skills/<组>/<名称>/SKILL.md` 开头写 `name`（与目录名相同）和 `description`（写明什么时候用、什么时候改用别的）。名称全局唯一，也不能与组名相同。
2. `SKILL.md` 只放每次都用得上的规则，细节放 `references/`。链接不指到自己目录之外；提到别的 Skill 只写名称。
3. 新增、改名、删除时同步更新根目录 [README](../README.md) 的列表和数量。改名或删除时，把旧名称加进 `scripts/install-skills.py` 的 `OLD_SKILLS`。
4. 行数上限和必须带署名的名单在 `scripts/check.sh` 开头（`LIMITS`、`NEED_NOTICE`）。
5. 运行自检，最后一行应是「检查通过」。只查一个时带上目录：

```bash
scripts/check.sh
scripts/check.sh skills/quality/verify
```

四个界面 Skill 的分工，写 `description` 时不要抢：

| 情况 | 归谁 |
| --- | --- |
| 只看不改 | `ui-review` |
| 动效的加、改、删、查 | `ui-motion` |
| 要几个方案来选，或压测组件 | `ui-lab` |
| 其余的做、改、还原界面 | `frontend-design` |

## 目录检查

本仓库和新项目共用一份脚本，原文只在 `skills/planning/repo-layout/scripts/check-layout.py`；`new-project.sh` 复制给新项目，不在 `project/` 里另存副本。本仓库的源码目录和例外登记在根目录 `.repo-layout.json`，`scripts/check.sh` 会一并检查。单独运行：

```bash
python3 skills/planning/repo-layout/scripts/check-layout.py
```

改了检查规则时，同步改该 Skill 的 `references/layout.md` 和 `scripts/check.sh` 里的用例。

## 装到本机

仓库是原文，不要直接改本机装出来的副本。改动合并后，在 `main` 上重新安装并核对；不用全局约定就去掉 `--conventions`：

```bash
scripts/install-skills.py --conventions
scripts/install-skills.py --conventions --check
```

本机被覆盖的旧内容在 `~/.skill-backup-<时间>/`。

## 发布版本

在 `main` 上打 `v主.次.修订` 标签并建 GitHub Release。删除或改名 Skill 升主版本，新增升次版本，其余升修订号。

## 署名

改写第三方内容的 Skill：

- 自带 `NOTICE.md`，写明来源、作者、取用的提交、许可证和「已改写」，让单独复制这个 Skill 时署名不丢。
- MIT：保留版权声明和许可证全文。CC BY 4.0：写明作者、来源链接、许可证链接，并注明已修改。
- 在 `scripts/check.sh` 的 `NEED_NOTICE` 里加上名称。
- 更新根目录 [THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md) 的汇总。

上游不再自动同步。仓库是公开的：不放凭据、个人信息、内部地址和其他私有项目的名称。
