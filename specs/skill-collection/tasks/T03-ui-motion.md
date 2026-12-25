# T03 合并 ui-motion
指派：opus　　依赖：T01
背景：把 8 份动效 Skill 合成一份，覆盖加、改、删、查。
范围：
- 只新增 `skills/frontend/ui-motion/`，含 `NOTICE.md`。
- 来源从 `git show 1099e0a:<路径>` 读取，清单见 spec。
- 判断顺序只写一次：该不该动 → 为什么动 → 用什么实现 → 曲线和时长 → 能否中途打断 → 减少动态效果。加、删、查三种任务共用它。
- 时长与 `frontend-design` 一致：按下约 100ms，菜单约 180ms，对话框和弹层不超过约 320ms，退出比进入快。
- `animation-vocabulary` 只留容易说错的词，不超过 25 行。
完成标准：
- [ ] `scripts/check.sh <本卡的 Skill 目录>` 通过。
- [ ] 报告里有来源去向表。
