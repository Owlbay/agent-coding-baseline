# Skill 用途

按功能分类。“安装”一栏是 `scripts/install-skills.py` 的子命令：`user` 装到 `~/.claude/skills/`，`project` 装到目标项目的 `.claude/`。作者、许可证和锁定的提交见 [UPSTREAMS.md](UPSTREAMS.md)。

## 界面设计

布局、配色、排版、表面、文案，以及整页界面的打磨。

| Skill | 来源 | 用途 | 安装 |
| --- | --- | --- | --- |
| frontend-design | [本仓库](../skills/frontend-design/SKILL.md) | 做、改、审界面的总规则：先定范围，再管文字、主次、状态、反悔和验证 | `user` |
| better-colors | [jakubkrehel/skills](https://github.com/jakubkrehel/skills) | 生成调色板、命名语义 token、换算色值并检查对比度 | `user` |
| better-layout | [jakubkrehel/skills](https://github.com/jakubkrehel/skills) | 处理分组、对齐、阅读顺序和响应式结构 | `user` |
| better-typography | [jakubkrehel/skills](https://github.com/jakubkrehel/skills) | 处理字级、字距、字体特性、换行和标点 | `user` |
| better-ui | [jakubkrehel/skills](https://github.com/jakubkrehel/skills) | 给出圆角、阴影、图标状态和界面动效的具体数值 | `user` |
| better-writing | [jakubkrehel/skills](https://github.com/jakubkrehel/skills) | 写并检查标签、错误、空状态和确认文案 | `user` |
| explain-interface | [jakubkrehel/skills](https://github.com/jakubkrehel/skills) | 根据网址或截图说明界面、视觉效果或动效是怎么做出来的 | `user` |
| emil-design-eng | [emilkowalski/skills](https://github.com/emilkowalski/skills) | Emil 的界面打磨、组件取舍和动效判断 | `user` |
| impeccable | [pbakaus/impeccable](https://github.com/pbakaus/impeccable) | 设计、改版、打磨或评审前端界面，并带上 agents 与 hook | `project` |
| unslop | [heydamir/unslop](https://github.com/heydamir/unslop)，Damir Sokolovsky（[@heydamir](https://x.com/heydamir)） | 把看起来像模型生成的界面改成有产品自己性格的设计 | `user` |

`unslop` 以 CC BY 4.0 发布，使用或改编时保留对 Damir Sokolovsky（@heydamir）的署名，并链接回 [heydamir/unslop](https://github.com/heydamir/unslop)。现场网页快照需要 Playwright 和 Chromium，故事视频还需要 ffmpeg。这两项都是可选的，没装时其余改版步骤不受影响。

## 动效

动效的实现、评审、审计、性能、用语，以及手势与弹簧。`animate-expo` 写的是 React Native / Expo 上的动效，和下面「移动端」里让网页少一点浏览器感的 `mobile-native` 各做一件事。

| Skill | 来源 | 用途 | 安装 |
| --- | --- | --- | --- |
| animate | [emilkowalski/skills](https://github.com/emilkowalski/skills) | 从零实现一段 web 动效，并决定要不要动 | `user` |
| animate-expo | [emilkowalski/skills](https://github.com/emilkowalski/skills) | 用 Reanimated 等为 Expo / React Native 实现动效和手势 | `user` |
| animation-performance | [emilkowalski/skills](https://github.com/emilkowalski/skills) | 把掉帧的动效收进帧预算 | `user` |
| animation-vocabulary | [emilkowalski/skills](https://github.com/emilkowalski/skills) | 把口头描述的动效换成准确说法 | `user` |
| find-animation-opportunities | [emilkowalski/skills](https://github.com/emilkowalski/skills) | 找出该加动效的地方，并否掉不该加的 | `user` |
| remove-animations | [emilkowalski/skills](https://github.com/emilkowalski/skills) | 找出不该留下的动效并删掉，只做减法 | `user` |
| improve-animations | [emilkowalski/skills](https://github.com/emilkowalski/skills) | 审计整个代码库的动效，给出可执行的修改计划 | `user` |
| review-animations | [emilkowalski/skills](https://github.com/emilkowalski/skills) | 按严格标准评审已有动效 | `user` |
| apple-design | [emilkowalski/skills](https://github.com/emilkowalski/skills) | 把 Apple 的手势、弹簧和可打断动效原则用到 web | `user` |

## 移动端

| Skill | 来源 | 用途 | 安装 |
| --- | --- | --- | --- |
| mobile-native | [emilkowalski/skills](https://github.com/emilkowalski/skills) | 处理手机网页上的粘滞悬停、点击高亮、100vh、输入框缩放和安全区 | `user` |

## 可访问性

| Skill | 来源 | 用途 | 安装 |
| --- | --- | --- | --- |
| better-accessibility | [jakubkrehel/skills](https://github.com/jakubkrehel/skills) | 按 WCAG 2.2 检查键盘、焦点、ARIA、表单、读屏和缩放 | `user` |

## 评审与压测

`break` 把组件放上临时页，铺开它会遇到的场景。`break-ui` 用真实的最坏数据去压同一块界面。名称不同，两份都收录。

| Skill | 来源 | 用途 | 安装 |
| --- | --- | --- | --- |
| better-interface | [jakubkrehel/skills](https://github.com/jakubkrehel/skills) | 从无障碍、布局、文案、排版、配色和 UI 打磨给出一份排序后的评审 | `user` |
| interface-review | [jakubkrehel/skills](https://github.com/jakubkrehel/skills) | 评审分支或未提交改动引入的界面问题 | `user` |
| web-design-guidelines | [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills) | 按 Vercel Web Interface Guidelines 评审 UI 代码 | `user` |
| break | [jakubkrehel/skills](https://github.com/jakubkrehel/skills) | 在临时页上用组件会遇到的各种场景做压测 | `user` |
| break-ui | [emilkowalski/skills](https://github.com/emilkowalski/skills) | 用真实的最坏数据压测界面，并标出坏掉的地方 | `user` |

## 原型与变体

`variant` 留在真实页面上做变体。`prototype` 在隔离的原型面上发散，选定后再合进产品。名称不同，两份都收录。

| Skill | 来源 | 用途 | 安装 |
| --- | --- | --- | --- |
| variant | [jakubkrehel/skills](https://github.com/jakubkrehel/skills) | 在真实页面上做多个有明确差异的变体，再挑一个 | `user` |
| prototype | [emilkowalski/skills](https://github.com/emilkowalski/skills) | 在隔离的原型面上做几个不同方向，用切换器挑选后再合进产品 | `user` |

## 前端库

| Skill | 来源 | 用途 | 安装 |
| --- | --- | --- | --- |
| pick-ui-library | [emilkowalski/skills](https://github.com/emilkowalski/skills) | 按 Emil 的清单为当前任务选前端库 | `user` |
| ask-sonner | [emilkowalski/skills](https://github.com/emilkowalski/skills) | 安装、样式化和排查 Sonner toast | `user` |
| shadcn | [shadcn-ui/ui](https://github.com/shadcn-ui/ui) | 用 shadcn CLI 添加、查找和组合组件，并接上注册表、预设和设计系统 | `user` |
| migrate-radix-to-base | [shadcn-ui/ui](https://github.com/shadcn-ui/ui) | 把 shadcn 组件和调用方从 Radix UI 迁到 Base UI | `user` |

`shadcn` 和 `migrate-radix-to-base` 只取自该 monorepo 的 `skills/`。`apps/`、`packages/`、`templates/` 不进入 `vendor/`。运行时按项目的包管理器调用 shadcn CLI（`npx shadcn@latest`，或对应的 pnpm / bun），CLI 本身不入库。

## 语言与工程

| Skill | 来源 | 用途 | 安装 |
| --- | --- | --- | --- |
| write-swift | [emilkowalski/skills](https://github.com/emilkowalski/skills) | 写现代 Swift：值类型、Swift 6 并发、泛型、性能和 Swift Testing | `user` |
