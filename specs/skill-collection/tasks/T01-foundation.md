# T01 换成目录式安装，去掉上游同步
指派：opus　　依赖：无
背景：后面的卡都把内容放进 `skills/<组>/<名称>/`，由本卡的安装脚本和自检按目录发现，不需要登记。
范围：
- 重写 `scripts/install-skills.py`、`scripts/check.sh`，行为见 spec「安装脚本」「自检」。
- `scripts/new-project.sh` 去掉 `--skills`（只为 impeccable 存在）。
- 把 `skills/frontend-design/` 移到 `skills/frontend/frontend-design/`，内容不改。
- 删除 `vendor/`、`skills.json`、`skills.lock.json`、`scripts/sync-upstream.py`、`scripts/upstream-pr.py`、`scripts/render-upstreams.py`、`.github/workflows/upstream-update.yml`、`docs/UPSTREAMS.md`、`docs/references/`。
- 不许碰：`project/` 的其他内容、`README.md`、`docs/README.md`、`docs/SKILLS.md`、`THIRD_PARTY_NOTICES.md`（T08 改）。
- 自检按已存在的 Skill 检查，不要求凑满 15 个。行数上限和「需要 NOTICE」的名单写在一处，预先填好全部 5 个（`frontend-design`、`ui-motion`、`ui-review`、`ui-lab`、`write-swift`），目录不存在时不查。
- 为现有 `frontend-design` 先放一份 `NOTICE.md`，写明目前没有第三方内容，T02 再补。
- `agents/builder.md` 还不存在，相关行为用夹具测试。
- 删掉 `project/.gitignore` 里 `.impeccable/` 那一行。
- 移动软链接、备份、恢复的写法可参照本机 `~/.claude/bin/restore-ai-config`（只读）。
完成标准：
- [ ] `scripts/check.sh` 通过，且包含临时 `HOME` 的安装测试。
- [ ] spec 验收标准中关于安装、`--check`、备份、名称写错的各项，用现有 Skill 和测试夹具通过。
- [ ] 反例：断链、名称不符、重名、组名与 Skill 重名、超过行数、缺 `NOTICE.md`，`check.sh` 都失败并指出位置。
- [ ] 目标里多一个 `.DS_Store` 时，重复安装不产生备份。
