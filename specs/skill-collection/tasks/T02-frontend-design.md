# T02 合并 frontend-design
指派：opus　　依赖：T01
背景：前端的主入口。做、改、还原界面都从这里开始。
范围：
- 只改 `skills/frontend/frontend-design/`，含 `NOTICE.md`。
- 重写描述；「只审查」一行指向 `ui-review`；「动效」只留两三条底线并指向 `ui-motion`。
- 来源从 Git 读取：`git show 1099e0a:<路径>`，清单见 spec「前端 4 个 Skill 的边界」。动效内容不写在这里，留给 `ui-motion`。
- 按 spec「合并规则」取舍。现有正文的规则和三套风格表要保留。
- 保留 `references/checks.md`：拼音未上屏、手机键盘、旧请求盖住新选择、44 与 24 的区别，这几类最容易做错。
- 来源中没有被吸收、但可能有用的规则，列在报告里，不要自己加长。
完成标准：
- [ ] `scripts/check.sh <本卡的 Skill 目录>` 通过（含行数、链接、`NOTICE.md`）。
- [ ] 报告里有一张表：每个来源的主要规则去了哪一节，或为什么删掉。
