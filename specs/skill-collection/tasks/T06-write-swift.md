# T06 压缩 write-swift
指派：sonnet　　依赖：T01
背景：唯一保留的语言类 Skill，本机有大型 Swift 项目在用。
范围：
- 只新增 `skills/language/write-swift/`，含 `NOTICE.md`。
- 来源：`git show 1099e0a:vendor/language/emilkowalski-skills/skills/write-swift/SKILL.md`。
- 改写为中文，不超过 150 行。保留 Swift 6 并发、`some` 与 `any`、错误处理、内存、测试中容易做错的规则和必要的短代码；删掉通用编程常识。
完成标准：
- [ ] `scripts/check.sh <本卡的 Skill 目录>` 通过。
- [ ] 文中的 Swift 代码能用本机 `swiftc -typecheck` 通过；片段缺上下文时补在临时文件里检查，不写进正文。
