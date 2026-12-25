# 手机网页

下面多数问题在桌面浏览器的手机模拟里看不出来。能用 CSS 或 meta 解决的，不写脚本。用 `(hover)`、`(pointer)` 判断能力，不看设备型号和屏幕宽度：平板可能接了触控板，笔记本可能有触屏。

## 起点

```html
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover, interactive-widget=resizes-content">
<meta name="theme-color" media="(prefers-color-scheme: light)" content="#ffffff">
<meta name="theme-color" media="(prefers-color-scheme: dark)" content="#0a0a0a">
```

```css
html { -webkit-tap-highlight-color: transparent; -webkit-text-size-adjust: 100%; }
button, a, [role="button"] { touch-action: manipulation; }
button, [role="button"] { user-select: none; -webkit-user-select: none; }
```

`theme-color` 取页面最顶端的颜色，不是品牌色；应用内手动切换深浅色时，用脚本一起改。

## 现象和写法

| 现象 | 写法 |
|---|---|
| 点过之后一直停在悬停样式 | 悬停样式放进 `@media (hover: hover) and (pointer: fine)`。Tailwind 4 的 `hover:` 已带 `(hover: hover)`，3 要开 `future.hoverOnlyWhenSupported` |
| 点一下闪灰块 | 上面的 `tap-highlight`；去掉后每个能点的都要有自己的 `:active` 样式 |
| 点了反应慢 | `touch-action: manipulation` 去掉双击等待；按下时就变样，不等松手 |
| 点输入框时整页放大 | 把字号改到 [checks.md](checks.md) 里的下限。不写 `maximum-scale=1` 或 `user-scalable=no`，那会禁止用户放大 |
| `100vh` 的底部按钮被地址栏挡住 | 应用外壳用 `100dvh`；宣传页首屏用 `100svh`，滚动时不跳 |
| 下拉时整页刷新或回弹 | 应用型页面在 `html, body` 上加 `overscroll-behavior: none`；普通文章页保留。不用 `touchmove` 加 `preventDefault()` |
| 内容钻到刘海或底部横条下面 | 固定的头部、底栏、提示和弹层加 `env(safe-area-inset-*)`；viewport 没有 `viewport-fit=cover` 时这些值都是 0 |
| 长按选中按钮文字 | 只给控件加 `user-select: none`；用作控件的链接和图片再加 `-webkit-touch-callout: none`。正文、地址、订单号、报错要能复制 |
| 横滑轮播时页面跟着上下动 | 优先用原生横向滚动加 `scroll-snap-type: x mandatory`；自己写手势时用 `touch-action: pan-y` |
| 手指划到自定义手势区就滚不动页面 | `touch-action` 写的是留给浏览器的方向：`pan-y` 是保留竖滑。`none` 只给地图、画板这类真要接管所有方向的 |

## 软键盘

- `interactive-widget=resizes-content` 只在部分浏览器有效，主要是安卓 Chrome：键盘弹出时页面变矮，底部按钮跟着上移。
- iOS Safari 的键盘不改变页面高度，`100dvh` 也不变。底部的提交按钮放进滚动内容里，或用 `visualViewport` 的 `resize` 事件调整位置。
- 回车键用 `enterkeyhint` 写明作用，如 `search`、`send`、`next`。用户名和验证码加 `autocapitalize="none"`、`autocorrect="off"`。

## 上真机

- 用数据线连接：iOS 用 Safari 的“开发”菜单，安卓用 `chrome://inspect`。开发服务器要监听局域网地址，手机才打得开。
- 至少试：键盘弹出、横屏、一台旧手机；要装到主屏幕的，再从主屏幕打开试一次。
- 没条件时，分开写哪些从代码确认了、哪些要用户在手机上看。
