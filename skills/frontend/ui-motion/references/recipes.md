# 常见组件的写法

曲线令牌见正文。示例用 `data-open` 表示打开，换成项目自己的属性即可；组件库已提供开关状态和触发位置时用它的，例如 Base UI 的 `data-starting-style`、`data-ending-style` 和 `var(--transform-origin)`。

## 按下

```css
.button { transition: transform 100ms var(--ease-out); }
@media (prefers-reduced-motion: no-preference) {
  .button:active { transform: scale(0.97); }
}
```

按下时就要有反应，不等松手。减少动态效果时改变底色。

## 菜单、气泡

```css
.menu {
  transform-origin: top left; /* 靠近触发按钮的那个角；向上弹出时改成 bottom */
  opacity: 0;
  visibility: hidden;
  pointer-events: none;
  /* 写在关闭状态里的是退出时长 */
  transition: opacity 140ms var(--ease-out), transform 140ms var(--ease-out), visibility 0s 140ms;
}
.menu[data-open] {
  opacity: 1;
  visibility: visible;
  pointer-events: auto;
  transition: opacity 180ms var(--ease-out), transform 180ms var(--ease-out), visibility 0s;
}
@media (prefers-reduced-motion: no-preference) {
  .menu:not([data-open]) { transform: scale(0.97); }
}
.menu[data-instant] { transition: none; }
```

- 元素一直留在页面里，才有退出动画；条件渲染会让它直接消失。`visibility` 让关闭后的内容不能被点到、聚焦或读到。
- `visibility` 打开时不能有时长或延迟，否则马上移焦点会失败。
- 键盘打开或关闭（包括按 Esc）时加 `data-instant`，对话框和抽屉也一样。在 `click` 里，`event.detail === 0` 表示来自键盘。

## 文字提示

写法同菜单，时长 120 / 80ms。第一个延迟出现，避免划过就弹；已有一个打开时，旁边的立即显示，不延迟也不放动画。

## 对话框

```css
.dialog {
  opacity: 0;
  transition: opacity 180ms var(--ease-out), transform 180ms var(--ease-out),
    display 180ms allow-discrete, overlay 180ms allow-discrete;
}
.dialog[open] { opacity: 1; transition-duration: 240ms; }
.dialog::backdrop { opacity: 0; transition: inherit; }
.dialog[open]::backdrop { opacity: 1; }
@starting-style {
  .dialog[open], .dialog[open]::backdrop { opacity: 0; }
}
@media (prefers-reduced-motion: no-preference) {
  .dialog:not([open]) { transform: scale(0.97); }
  @starting-style { .dialog[open] { transform: scale(0.97); } }
}
```

用于原生 `<dialog>`。`@starting-style` 要写在 `[open]` 规则后面，优先级相同时后写的生效。不支持的浏览器会直接显示和消失，功能不受影响。

## 抽屉

写法同菜单，换成 `translateX(100%)` 或 `translateY(100%)`，曲线 `--ease-drawer`，时长 320 / 220ms，不变透明度；减少动态效果时改成只变透明度。遮罩同时变透明度。能拖动关闭的见 [gesture.md](gesture.md)。

## 通知

从贴着的那条边进出，写法同对话框的 `@starting-style`，时长 240 / 180ms。用 `transition`：新通知把旧的顶开时，旧的从当前位置继续移动。悬停、聚焦和页面切到后台时暂停倒计时。退出后要移除元素时这样等，没有动画或被打断也不会卡住：

```js
el.removeAttribute('data-open');
await Promise.allSettled(el.getAnimations().map((a) => a.finished));
if (!el.hasAttribute('data-open')) el.remove(); // 等待时可能又打开了
```

## 折叠面板

```css
.panel { display: grid; grid-template-rows: 0fr; visibility: hidden;
  transition: grid-template-rows 140ms var(--ease-out), visibility 0s 140ms; }
.panel[data-open] { grid-template-rows: 1fr; visibility: visible;
  transition: grid-template-rows 180ms var(--ease-out), visibility 0s; }
.panel > * { min-height: 0; overflow: hidden; }
@media (prefers-reduced-motion: reduce) { .panel, .panel[data-open] { transition: none; } }
```

不用量高度。每一帧都要重新布局，所以要短，内容很多时直接切换。唯一的子元素上不要有上下内边距，否则收不到 0。

## 其他

- **内容互换**：两份内容重叠淡入淡出时看得到重影，加 `filter: blur(2px)` 过渡，不超过 20px。
- **选中项的底色和文字一起变**：叠一份选中样式的副本，用 `clip-path: inset()` 只露出当前项并移动它；副本加 `aria-hidden` 和 `inert`。常用的标签切换仍然直接切。
- **切换深浅色**：各处颜色过渡时长不同，会一块一块地变。切换时先给根元素加上关掉所有 `transition` 的类，换完强制计算一次样式再去掉。
- **按住确认**：用户点名要时才做。按住时 `clip-path` 用 2s `linear` 填满，松手 200ms 退回；同时给键盘和读屏另一种确认方式。
- **依次进场、滚动进场**：用户点名要时才做。每项间隔 30–80ms，总共不超过 300ms，只放一次；JS 没运行时内容也要看得见。
- **`element.animate()`**：先把元素设成最终样式，再从旧值播放，不用 `fill: 'forwards'`，它会一直盖住后来的样式。中途改目标时，先用 `getComputedStyle` 读当前值，再取消旧动画。

## 容易说错的词

| 用户的描述 | 名称 | 别混同于 |
|---|---|---|
| 从点的按钮那里长出来 | 从触发点展开（origin-aware） | 放大进入（scale in）：从自身中心 |
| 弹出来，稍微过头再回来 | 弹入（pop in） | 放大进入：不过头 |
| 拉过头有阻力，松手弹回 | 橡皮筋（rubber-banding） | 回弹（bounce）：到达目标时过头 |
| 一个接一个出现 | 依次进场（stagger） | 编排（orchestration）：不同动画的整体配合 |
| 缩略图变成大图 | 共享元素过渡（shared element） | 布局动画（layout）：同一元素换位置或大小 |
| 一个形状变成另一个 | 变形（morph） | 交叉淡化（crossfade）：原地一淡一显 |
| 滚到时才出现 | 滚动进场（scroll reveal） | 滚动驱动（scroll-driven）：进度跟着滚动走 |
| 前后景速度不同 | 视差（parallax） | 滚动驱动：不一定有远近 |
| 慢慢揭开 | 揭示（reveal，`clip-path`） | 遮罩（mask）：边缘可以渐隐 |
| 前进后退方向相反 | 方向感知（direction-aware） | 滑入（slide in）：方向固定 |
| 先快后慢 | `ease-out`，进入也用它 | `ease-in`：先慢后快 |
| 松手后继续滑 | 惯性（momentum） | 弹簧（spring）：被拉向目标 |
