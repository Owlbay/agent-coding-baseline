# 检查、搬移与清理

## 取数

在仓库根目录用 bash 运行，都是只读的：

```bash
# 根目录条目
git ls-tree --name-only HEAD
# 直接放了超过 40 个源码文件的目录
git ls-files | grep -E '\.(go|swift|tsx?|jsx?|vue|py|rs|java|kt)$' |
  awk '{ if (!sub(/\/[^\/]*$/, "")) $0 = "."; n[$0]++ } END { for (d in n) if (n[d] > 40) print n[d], d }' | sort -rn
# 超过 800 行的源码文件
git ls-files -z | grep -zE '\.(go|swift|tsx?|jsx?|vue|py|rs|java|kt)$' |
  xargs -0 wc -l | awk '$1 > 800 && $2 != "total"' | sort -rn
# 可能误入库的产物和凭据（只看文件名）
git ls-files | grep -E '(^|/)(build|dist|node_modules|coverage)/|(^|/)\.env($|\.)|\.(pem|p12|key)$' | grep -v '\.env\.example$'
# specs 里的过程文件
git ls-files specs | awk -F/ 'NF > 3 { n[$2 "/" $3]++ } END { for (d in n) print n[d], d }' | sort -rn
```

工作区里没跟踪的根目录条目另用 `git status --short` 看，不擅自处理。依赖方向用语言自带的工具查，如 `go list -deps`；没有工具的抽查 import，并写明是抽查。

## 搬移

1. 确认在本任务的分支上，工作区没有无关改动。先跑一次项目的检查，记下原本就不通过的项。
2. 列清单：`现在位置 → 新位置 → 要同步改的引用`。引用要搜全名、文件名和拼接路径，范围包括 CI、脚本、构建配置、测试、文档、代码注释。
3. 我同意后分批搬，一批一个提交：先文档和调研，再脚本和设计稿，最后源码。
4. 用 `git mv`，同一提交里改好引用。除路径外不改内容。
5. 每批都重跑检查，再搜一次旧路径，应没有残留。构建方式受影响的要真的构建一次。
6. 对外有链接的文档（发布页、网站、其他仓库）搬走会断链，先列出来问我。
7. 暂时搬不动的写进「目录例外」。

删除文件不算搬移：确认能重新生成、或 Git 历史里有，再单独列出来等我同意。

## worktree 清理

```bash
git fetch --quiet
base=<主分支，如 origin/main>
git worktree list --porcelain | sed -n 's/^worktree //p' | tail -n +2 | while IFS= read -r w; do
  git -C "$w" merge-base --is-ancestor HEAD "$base" && m=已合并 || m=未合并
  printf '%s\t未提交 %s\t忽略 %s\t%s\n' "$m" \
    "$(git -C "$w" status --porcelain | wc -l | tr -d ' ')" \
    "$(git -C "$w" status --porcelain --ignored | grep -c '^!!')" "$w"
done
```

| 情况 | 处理 |
| --- | --- |
| 已合并，没有未提交，忽略项只有依赖和编译产物 | 可以清理 |
| 已合并，但有未提交或其他忽略文件（`.env`、`.private/` 等） | 列出是什么，由我决定 |
| 显示已合并，但分支自己没提交过（`git reflog show <分支>` 只有创建记录） | 可能是刚建好还没开工的，保留并问我 |
| 未合并 | 保留；用 squash 合并的分支也会显示未合并，用 PR 状态再核对 |
| 正被其他会话或进程使用 | 保留 |

- 我同意清单后逐个用 `git worktree remove <路径>`，不加 `--force`，不用 `rm -rf`。被拒绝就停下说明原因。
- 分支另外列出，同意后用 `git branch -d`，不用 `-D`。
- 合并后 3 天内清理；一个仓库同时最多留 10 个。
- 磁盘占用用 `du -sh`，那是统计值；文件系统共享数据块时，实际释放的会更少。
