# 掉帧排查

先说出原因，再改代码。“加了 `will-change` 好像顺了”不算找到原因。60Hz 每帧 16.7ms，120Hz 只有约 8ms；自己电脑上流畅不能证明手机上也流畅。

## 按现象找

| 现象 | 多半是 | 改法 |
|---|---|---|
| 一直卡 | 动了要重新布局或重画的属性 | 换成 `transform`、`opacity` |
| 只在切页、加载时卡 | 动画在主线程，和其他脚本抢时间 | 改用 CSS 或 `element.animate()` |
| 内容越多越卡 | 每帧改父元素的 CSS 变量，所有子元素重算样式；或同时动的元素太多 | 直接写目标元素的 `transform`；减少数量 |
| 拖动、滚动时卡 | 每个事件都 `setState`；或刚写完样式就读 `offsetHeight`、`getBoundingClientRect` | 写 `ref.current.style`；先集中读，再集中写 |
| 滚动时卡，没有脚本 | 多个元素带 `backdrop-filter`、大面积模糊或大阴影 | 减少数量和面积 |
| 模糊过渡卡，Safari 更明显 | 模糊半径太大 | 过渡用 2–5px，不超过 20px |
| 动了没打算动的东西 | `transition: all` | 写出属性名 |
| 开始或结束时跳 1px | 元素临时换到独立图层 | 只给它加 `will-change: transform` |

## 属性的代价

| 每帧要做的事 | 属性 |
|---|---|
| 只合成（最便宜） | `transform`、`opacity` |
| 重画 | `box-shadow`、`border-radius`、`color`、`background-color` |
| 重新布局再重画（最贵） | `width`、`height`、`padding`、`margin`、`top`、`left`、`border-width` |

- 移动用 `translate()`，放大缩小用 `scale()`。`scale()` 会连文字和圆角一起变形，且不改变占位；介意时改动结构，或接受直接切换。
- 侧栏推开旁边的内容：动 `margin` 会让整页每帧重新布局。让侧栏用 `transform` 盖上来，或直接切换布局。
- 阴影变化：把深阴影放在伪元素上，只变它的 `opacity`。
- 绝对定位、子元素很少时，动布局属性不一定掉帧。量出来没问题就不必改。

## 在哪个线程跑

- CSS 过渡、CSS 动画和 `element.animate()` 只有动 `transform`、`opacity` 时，才能稳定地脱离主线程；`filter`、`clip-path` 看浏览器。
- `requestAnimationFrame` 循环一直在主线程，页面忙就掉帧。
- 动效库要看具体功能。Motion 的 `layout`、`layoutId`、`onUpdate`、拖动和 `useTransform` 在主线程；`x`、`y`、`scale` 简写从 14.2 起才能脱离主线程，更早的版本写完整的 `transform` 字符串。先查项目锁定的版本。
- 不要为了硬件加速改坏效果。例如尺寸不定的元素仍用百分比位移。

## `will-change`

最后才用：确认看到 1px 跳动，或录制证明有用，才加在正在动的那个元素上。不加在 `*` 或大容器上，每个图层都占显存。

## 步骤

1. 列出同时在动的元素：用什么实现、动哪些属性、什么时候放。把 `all` 和库的简写展开。
2. 按上面的现象表从上往下排除，一次只改一个原因。
3. 用开发者工具的 Performance 面板录改前和改后，看长任务和丢帧。在中档手机上录；电脑上限制 CPU 模拟不了弱显卡。
4. 汇报：元素和 `文件:行号`、原因、改法、依据是代码还是录制。没有录制就写“未验证”。
