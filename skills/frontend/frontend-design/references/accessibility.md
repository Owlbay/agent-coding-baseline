# 键盘、焦点、读屏和表单

对比度和点击区的数值在 [checks.md](checks.md)。这里讲怎么实现。

## 用原生元素

- 动作用 `<button>`，去别处用 `<a href>`，不用 `<div onClick>`。链接要能用 Cmd / Ctrl 加点击在新标签打开。
- `role` 等于承诺了整套键盘操作。做不到就不写，错的比没有更糟。网站导航用 `<nav>` 加列表，不用 `role="menu"`。
- 非用自定义元素不可时，要有 `role`、`tabindex="0"`，并同时响应回车和空格。`tabindex` 不用正数。

## 焦点

- 样式写在 `:focus-visible` 上。首选浏览器自带的焦点框，加 `outline-offset: 2px`。
- 自定义焦点框用专门的颜色令牌，和它经过的每种颜色都不低于 3:1。没有替代就不能写 `outline: none`。
- 单页应用换页后，更新 `document.title`，把焦点移到新页的 `<h1>` 或 `<main>`（加 `tabindex="-1"`）；后退时恢复滚动位置。
- 能滚动、但里面没有可聚焦内容的区域，加 `tabindex="0"`、`role="region"` 和名称，键盘才滚得动。

## 键盘

| 控件 | 按键 |
|---|---|
| 对话框 | Tab 在里面循环，Esc 关闭 |
| 标签页 | 方向键切换，Home / End 到首尾，Tab 进入内容 |
| 菜单按钮 | 回车、空格、下方向键打开并到第一项；Esc 关闭并回到按钮 |
| 可输入的下拉框 | 焦点留在输入框，用 `aria-activedescendant` 指向当前项 |
| 单选组、列表框、工具栏 | 整组只占一个 Tab 位，方向键在里面移动 |

Esc 只关最后打开的那一层。所有拖动都要有点击的替代，如“上移”“下移”。

## 弹层

- 优先 `<dialog>` 加 `showModal()`，自带隔离背景和 Esc。
- 自己做时：`role="dialog"`、`aria-modal="true"`、有名称，背景加 `inert`。弹层要渲染在加了 `inert` 的容器外面，否则自己也点不了。
- 打开时把焦点移进去。关闭时打开它的元素已经不在，就把焦点放到最近的容器。

## 名称

- 图标按钮用 `aria-label` 写动作（“删除项目”），不写图形（“垃圾桶”）；图标加 `aria-hidden="true"`。
- 有可见文字时，名称里要包含它，否则语音控制喊不到。
- `aria-hidden` 不能加在可聚焦元素或它的上级；`aria-label` 加在普通 `<div>`、`<span>` 上多半无效。
- 图片：纯装饰写 `alt=""`，不能漏写；能点的写去处或动作；图表写一句结论，旁边给数据表。

## 表单

- 每个输入框有 `<label>`。勾选框和它的文字是同一个点击区。
- 自己画错误提示时，`<form>` 加 `novalidate`，否则浏览器先拦下提交。
- 提交时校验，不因为没填完就停用提交按钮。允许随便输入，提交前再去掉首尾空格；边输入边过滤会打断输入法。
- 出错的框加 `aria-invalid="true"`，用 `aria-describedby` 指向错误文字，焦点移到第一个错的；改对后都去掉。
- 提交中用 `aria-disabled="true"` 加代码忽略重复点击。原生 `disabled` 会让焦点掉回页面开头。原来的按钮文字保留，旁边加转圈。
- 原生 `disabled` 的控件上，键盘和触屏打不开悬停提示，停用原因要直接写在旁边。
- 个人信息加 `autocomplete`，如 `email`、`tel`、`current-password`、`new-password`、`one-time-code`。不禁止粘贴。
- 键盘类型：邮箱、网址、电话用对应的 `type`；验证码、卡号用 `type="text" inputmode="numeric"`；金额用 `inputmode="decimal"`；`type="number"` 只给真正的数量。

## 播报和计时

- 焦点会移过去的，不用再播报。和某个控件有关的用 `aria-describedby`；其余不紧急的用 `role="status"`；只有会话过期这类急事用 `role="alert"`。
- `role="status"` 的空容器要先在页面上，再改里面的文字；连容器一起插入，常常不会读。
- 提示出现时不抢焦点。会自动消失的至少停 5 秒，鼠标停留或焦点在上面时暂停；错误提示不自动消失。
- 自动播放、滚动超过 5 秒的内容要能暂停；有声音的不自动播放。

## 扩大点击区

看起来小、点起来大，用伪元素撑开。加在 `<button>` 或 `<label>` 上，不加在 `<input>` 上；相邻的点击区不能重叠。

```css
.icon-button { position: relative; }
.icon-button::after {
  content: ""; position: absolute; top: 50%; left: 50%;
  width: 44px; height: 44px; transform: translate(-50%, -50%);
}
```
